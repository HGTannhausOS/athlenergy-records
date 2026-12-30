# Bericht — ath-3ir3: Zustimmung prüft die Rolle

Plan: `../implementation_plan/ath-3ir3.md` · Sprint 2 · Freigabe HG 30.12.2026 bis 31.12. 01:00

## Dispatched
- critical: Plan, Runde 1 · dispatch ctx_a19688099826 · worktree ath-3ir3-zustimmung-rolle → concerns, 5 Befunde, alle in den Plan übernommen
- storage: Durchgang 1, 0176 · dispatch ctx_31c0613be1a5 · worktree ath-3ir3-zustimmung-rolle → fertig
- backend: Durchgang 1 · dispatch ctx_6e40b0302e04 · worktree ath-3ir3-backend → fertig, d874baf (Zusammenführung 391b4a2)
- frontend: Durchgang 1, Port 3128 · dispatch ctx_d86a0f762998 · worktree ath-3ir3-zustimmung-rolle → läuft

## Findings routed
- backend: Muster in `test-zugang-gesperrt.mjs:396` trifft die neue Weiche nicht (h) → in der Aufgabe, Durchgang frontend 1
- storage: Rollenwechsel zu Physio ohne neue Zustimmung (h, Frage an HG) → ath-c07y

## Berichte

## Critical review — ath-3ir3
Reviewing: plan at 63ee8ab, depth standard, round 1
Verdict: concerns
Findings:
  - Plan § Storage, Punkt `profiles` — Problem: „Setzt ein Physio seinen eigenen `consent_accepted_at`“ legt die Bedingung des Triggers nicht fest. Prüft er den Zustand (Rolle physio, Zeitpunkt gesetzt, kein Nachweis) bei jedem UPDATE, oder nur `before update of consent_accepted_at` (feuert, sobald die Spalte im SET steht, auch unverändert), dann sperrt er aus. · Trigger: (1) Ein bestehender Physio mit Zustimmung, aber ohne Nachweis-Zeile ändert sein Passwort: `change-password/actions.ts:184` schreibt `update profiles set must_change_password=false` → Ablehnung, kommt nie an `/change-password` vorbei. (2) Dienstwege mit dem Dienstschlüssel: `scripts/lokal-aufsetzen.mjs:126` setzt `consent_accepted_at` für `testerphysio` (ohne Nachweis, wenn `seed-demo` übersprungen wurde: Zeile 102–115), `hub/actions.ts:620` ändert Rolle/Verein eines Physios. · Fix: Die Bedingung wörtlich in den Plan: nur wenn `auth.uid() = new.id` **und** `new.consent_accepted_at is distinct from old.consent_accepted_at` **und** `new.consent_accepted_at is not null`; dann `raise` (kein RLS-`using`, das still null Zeilen liefert). Dazu „erlaubt“-Proben in `angriffe.mjs`, je mit Gegenprobe: Physio ohne Nachweis, schon zugestimmt, setzt `must_change_password=false`; `service_role` setzt `consent_accepted_at` eines Physios ohne Nachweis; Physio setzt seinen Zeitpunkt auf `null`. · Owner: storage · Class: a — ohne diese Bedingung sperrt 0176 bestehende Physios beim Passwortwechsel aus, sobald HG sie einspielt · In diff: yes (Plan der Aufgabe)
  - Plan § Storage, Punkt `consent_records` — Problem: Die Policy schließt nur Zeilen mit `role_scope = 'physio'`; jede Rolle darf weiter Zeilen mit `role_scope` null oder anderem Wert und `version = 'physio-v2'` anlegen. Was der Trigger als „Physio-Nachweis“ zählt, sagt der Plan nicht: zählt er nach `version`, ist das Loch offen; zählt er nach `role_scope`, sperrt eine solche Zeile das Konto später aus (unique `(profile_id, version)`, `ignoreDuplicates` in `actions.ts:118` macht nichts, `consent_records` hat keine Update-Policy, 0077:28–31). · Trigger: Athlet legt per Schnittstelle `(eigen, 'physio-v2', null)` an; wird er später Physio, scheitert jede Zustimmung. · Fix: eine Definition, an beiden Stellen gleich: Nachweis = Zeile mit `role_scope = 'physio'`, jede Fassung. Insert-Policy enger: `profile_id = auth.uid() and role_scope = 'physio' and <eigene Rolle aus profiles> = 'physio'`. Das geht, weil im Code nur `stimmePhysioZu` mit dem Client des Nutzers in `consent_records` schreibt (grep `src`; `seed-demo.mjs:906` nutzt den Dienstschlüssel). Probe: Spieler legt `role_scope` null mit `physio-v2` an → abgelehnt. · Owner: storage · Class: b — erreichbar nur per Schnittstelle und mit späterem Rollenwechsel, aber genau diese Policy wird in dieser Aufgabe geschrieben · In diff: yes (Plan)
  - Plan § Acceptance criteria 1 und § Context „Grenze“ — Problem: „Kein Weg … gibt einem Physio Zugang ohne [Nachweis]“ stimmt nicht und widerspricht Kriterium 2. Ohne Nachweis hinein kommen bestehende Physios mit altem Zeitpunkt (Kriterium 2 lässt sie bewusst drin), ein Konto mit Zustimmung, das per Dienstweg zum Physio wird, und jeder Dienstweg. Der Satz zur Grenze verschweigt außerdem, dass ein Physio über die Schnittstelle seinen eigenen Nachweis mit einer beliebigen Fassung anlegen kann. Die Datenbank belegt, dass eine Zeile da ist, nicht dass ein Text gezeigt wurde. · Trigger: Abnahme gegen ein Kriterium, das kein Bau erfüllen kann. · Fix: Kriterium 1 streichen und neu fassen: „Kein Konto setzt **sich selbst** die Zustimmung als Physio ohne Nachweis, und kein Nicht-Physio legt einen Nachweis an“. Grenze ergänzen: Fassungstext unbelegt; Rollenwechsel und Altbestand bleiben (Befund, wie § Offen). Zählabfrage für HG (Vermutung über die echte Datenbank, ich kann sie nicht prüfen), ohne Änderung lauffähig: `select p.role::text as rolle, c.role_scope, c.version, count(*) from public.consent_records c join public.profiles p on p.id = c.profile_id group by 1, 2, 3 union all select 'physio ohne Nachweis', null, null, count(*) from public.profiles p where p.role::text = 'physio' and p.consent_accepted_at is not null and not exists (select 1 from public.consent_records c where c.profile_id = p.id and c.role_scope = 'physio');` · Owner: lead · Class: b — das Kriterium ist der Maßstab dieser Aufgabe · In diff: yes (Plan)
  - Plan § Frontend und § Backend „Regel in `lib/`“ — Problem: Woher die Seiten die Rolle lesen, steht nicht im Plan. Beide Seiten haben schon `getClaims()` (`consent/page.tsx:17`, `consent/physio/page.tsx:31`), und die Rolle aus dem Token liegt nahe, weil sie keine Runde zur Datenbank kostet. `user_metadata` kann aber jeder Nutzer selbst ändern (0139:46–47) und weicht von `profiles.role` ab (`hub/actions.ts:620` setzt die Rolle physio erst nachträglich in `profiles`). · Trigger: Physio laut `profiles`, laut Metadaten etwas anderes: `/` → `/consent/physio` → `/consent`, dort lehnt `stimmeZu` ab (Rolle laut `profiles`) → Sackgasse. · Fix: In den Plan schreiben: Die Rolle kommt nur aus `profiles.role` (wie in `app/page.tsx:17` und `lib/auth.ts:29`). Die Regel gibt jeder Rolle genau eine Seite. Eine Zustimmungsseite leitet nur auf die andere Zustimmungsseite, nie auf `/`, und so kann keine Schleife entstehen. Bei `gesperrt` (PT403) geht es auf `/expired` wie in `lib/auth.ts:40`: `/expired` liest kein Profil, also keine Schleife. Bei jedem anderen Lesefehler und bei „keine Zeile“ kommt der Satz. Beide Stellen der Weiche wechseln auf die Regel: `app/page.tsx:38` (frontend) und `lib/auth.ts:86` (backend). · Owner: frontend, backend · Class: b — wird in dieser Aufgabe gebaut · In diff: yes (Plan)
  - Plan § Controls per layer und § Device check — Problem: (1) Für die Aktionen gibt es schon ein Testskript: `scripts/test-konto-der-seite.mjs` (Fälle `stimmeZu`/`stimmePhysioZu` Z. 731–746, Reihenfolge Z. 1175–1198, Attrappe ohne Rolle Z. 315/385–396). Der Plan nennt es nicht. Ein zweites Skript daneben wäre „zweite Antwort“; liest die Aktion die Rolle zuerst, ändern sich dort `clientsVorVergleich` und die Liste `geschrieben`. (2) Device-Schritt 2 trifft den Fehler nicht: `testerphysio` hat seit `seed-demo.mjs:906` schon eine `physio-v2`-Zeile. Die Aktion schreibt mit `ignoreDuplicates` nichts, und der Trigger ist ohnehin erfüllt. Der Schritt würde also auch grün, wenn die Aktion den Nachweis gar nicht mehr schreibt. · Fix: (1) Backend erweitert `test-konto-der-seite.mjs` und nennt das im Plan: Rolle in der Attrappe je Fall, jede Rolle mal jede Fassung, Lesefehler lehnt ab, ohne zu schreiben. (2) Der Lead löscht vor Schritt 2 lokal die Nachweis-Zeile von `testerphysio` und setzt `consent_accepted_at` auf null (Dienstschlüssel), oder die `angriffe.mjs`-Probe „Physio ohne Nachweis setzt Zeitpunkt → abgelehnt; erst Nachweis, dann Zeitpunkt → erlaubt“ trägt den Beleg allein. · Owner: lead, backend · Class: h — Stärke der Kontrolle · In diff: yes (Plan)
Class closed: n/a
Evidence: Gelesen: `src/app/consent/actions.ts` (ganz), `consent/page.tsx`, `consent/physio/page.tsx` (lesen kein Profil, nur `getClaims`), `app/page.tsx` (Weiche, Z. 36–38), `lib/auth.ts:1–92` (Weiche Z. 82–86, `/expired`-Zweige), `0077_physio_foundation.sql:14–31`, `0139_sicherheit.sql:1–65` (Spaltengrant `must_change_password, consent_accepted_at`). Wer `consent_accepted_at`/`consent_records` schreibt (`grep -rn` über `src scripts supabase`): `consent/actions.ts` (Nutzer-Client, beide Aktionen); `scripts/lokal-aufsetzen.mjs:126,133` (Dienstschlüssel, setzt die Zeit für alle Betreuer, auch `testerphysio`, ohne Nachweis); `scripts/seed-demo.mjs:906` (Dienstschlüssel, Nachweis `physio-v2` für `testerphysio`); `angriffe.mjs:437` (Probe Spieler); `test-konto-der-seite.mjs` (Attrappe); Migrationen 0018, 0077, 0139, 0167 (nur Kommentar). Kein anderer Ort in `src` schreibt eins von beiden. Kontoanlage und Rollenwechsel (`hub/actions.ts:620`, `admin/players/import-actions.ts:186`, `admin/progress/diagnostics-actions.ts:237`) setzen nur `must_change_password`, nie den Zeitpunkt. `change-password/actions.ts:184` schreibt nur `must_change_password`. Die alte Physio-Seite (`git show 78f7e31`) schrieb immer `role_scope: 'physio'`, Fassung `physio-v1`: Altzeilen mit `role_scope` null aus der App sind unwahrscheinlich, Zeilen `physio-v1` gibt es vermutlich (Vermutung, nicht geprüft). Darum zählt der Nachweis jede Fassung. Reihenfolge: Mit der Bedingung aus Befund 1 ist jede Zwischenlage brauchbar. Erst 0176, dann neuer Code: Die alte Physio-Aktion schreibt erst den Nachweis und dann den Zeitpunkt, das geht durch. Ein alter Athlet auf `/consent/physio` scheitert mit dem Satz, ein alter Physio auf `/consent` scheitert am `raise` mit dem Satz. Erst neuer Code, dann 0176: Die App prüft schon. Ohne Befund 1 zerbricht „0176 zuerst“ den Passwortwechsel bestehender Physios. Weiterleitungen: `/consent` und `/consent/physio` leiten heute nie auf `/`. `/change-password` und `/expired` leiten nicht auf die Zustimmung (grep `consent` dort: nichts). Kommt die Rolle wie in Befund 4 aus `profiles.role`, ist keine Schleife möglich. Keine Tests, keine App, keine Datenbank gelaufen (laut Auftrag).
Not checked: Rückweg und Zählabfrage, die storage schreibt (gibt es noch nicht). Ob 0168 (Sperre PT403) im Trigger etwas ändert. Ob die echte Datenbank Physios ohne Nachweis hat: Vermutung, die Abfrage in Befund 3 klärt es. Ladezeit der zusätzlichen Profil-Runde auf beiden Zustimmungsseiten (eine Runde je Seite, Budget nicht gegengerechnet). Rollenwechsel zu Physio mit alter Zustimmung (§ Offen, schon benannt).
Blocked tool calls: none

## Storage report — ath-3ir3

Did:
- `supabase/migrations/0176_zustimmung_je_rolle.sql` (neu). In einer Transaktion, `lock_timeout` 5 s, zweimal ausführbar, ändert keine Daten:
  1. `consent_records_insert` neu: `profile_id = (select auth.uid()) and role_scope = 'physio' and exists (select 1 from public.profiles p where p.id = (select auth.uid()) and p.role::text = 'physio')`. Die Rolle kommt aus `profiles`, nie aus dem Token.
  2. Funktion `public.zustimmung_physio_nachweis()` (security definer, `search_path = public`, execute für public, anon und authenticated entzogen) und Auslöser `zustimmung_physio_nachweis` (`before update on public.profiles for each row`). Er lehnt **nur** ab, wenn alles gilt: `auth.uid() = new.id`, `new.consent_accepted_at is distinct from old.consent_accepted_at`, `new.consent_accepted_at is not null`, `new.role::text = 'physio'`, kein Nachweis. Er wirft `raise sqlstate 'PT409' using message = 'consent_ohne_nachweis'`, ohne detail und hint (so mit backend festgelegt, Nachricht des Leads).
  3. „Nachweis“ heißt an beiden Stellen dasselbe: eine Zeile in `consent_records` mit `role_scope = 'physio'`, jede Fassung.
  4. Selbstprüfung (nur Katalog): Regeltext, genau eine Einfügeregel auf `consent_records`, Auslöser und Funktion wie oben. Sonst bricht sie ab, ohne etwas zu ändern.
  5. Im Kopf: was falsch war, die App-Stellen wörtlich (`consent/actions.ts:112-119, 129-133`), was durchgeht, benannte Grenzen, die Zählabfrage und die Reihenfolge zum Code.
- `supabase/rueckweg/0176_rueckweg.sql` (neu): Auslöser und Funktion weg, `consent_records_insert` wörtlich wie 0077 (`profile_id = auth.uid()`), mit Selbstprüfung. Er ändert keine Daten und darf zweimal laufen.
- `scripts/sicherheit/angriffe.mjs`: neuer **Abschnitt 18** „Zustimmung je Rolle (ath-3ir3, 0176)“ mit 33 Proben. Dazu kommt die Option `--mutante-zustimmung <datei>` für Gegenproben; nach dem Abschnitt endet der Lauf. Die Probe arbeitet mit eigenen Probekonten in der Transaktion, alles wird zurückgerollt: Physio ALT (Zeitpunkt 2026-01-01, kein Nachweis), Physio NEU, Spieler, Trainer, Athletiktrainer, Admin. Jeder Schritt läuft als eigene „Anfrage“ (Token-Angaben und Rolle gesetzt, danach zurück) in einem do-Block. Verglichen werden SQLSTATE und Meldung **genau** und der Stand danach (Zeitpunkt, Nachweise, Zeilen, `must_change_password`).
  Ich hatte den Abschnitt zuerst als 17 gebaut und dann auf 18 umnummeriert: In `entwicklung` (Hauptcheckout) belegt ath-pz7.12 schon „17. Gruppen ganzer Tage (0175)“. Beim Zusammenführen kommen beide Blöcke vor die Schlusszeile.
- `scripts/test-migrations.mjs`: EXEMPT-Eintrag `zustimmung_physio_nachweis` mit Grund. Das ist eine Trigger-Funktion mit security definer, wie `cycle_freigaben_deaktiviert`.
- Lokaler Stack: 0176 eingespielt (über eine Kopie von `supabase/` plus der 0175-Datei aus dem Hauptcheckout im Scratch, `--workdir`; siehe Blocked tool calls). 0175 und 0176 stehen, es gab keinen Reset. Die Demo-Konten sind unverändert, die Zählabfrage liefert vorher und nachher dasselbe, es sind 0 Probekonten übrig.
- Nachträglich habe ich in den Kommentaren von 0176 „Abschnitt 17“ zu „18“ geändert. Lokal eingespielt ist also die Fassung mit „17“ in zwei Kommentarzeilen; SQL und Verhalten sind gleich.

Why:
- Die Bedingung des Auslösers steht wörtlich im Plan (critical Plan-Runde 1, Befund 1, Klasse a). Ein Auslöser, der den Zustand prüft, hätte jeden bestehenden Physio ohne Nachweis beim Passwortwechsel ausgesperrt (`must_change_password = false`). Die Gegenprobe M1 zeigt genau das.
- Der Auslöser hängt an jedem UPDATE und nicht an `update of consent_accepted_at`. Die Spaltenbedingung steht nur einmal, im Rumpf, und vergleicht alt gegen neu. So bleibt ein Zeitpunkt, der unverändert im SET steht, erlaubt (Probe 2).
- security definer im Auslöser: Unter den Rechten des Aufrufers hinge „Nachweis da?“ an der Leseregel von `consent_records`. Würde die enger, wären Physios still ausgesperrt. Die Einfügeregel liest die eigene Rolle dagegen unter RLS: Sieht ein Konto seine eigene Zeile nicht, wird abgelehnt, nicht durchgelassen.
- Die Einfügeregel verlangt `role_scope = 'physio'`. Damit kann keine Zeile mit `role_scope` null und `physio-v2` mehr entstehen, die ein Konto nach einem späteren Rollenwechsel aussperren würde (unique `(profile_id, version)`, ohne Update-Regel; critical Befund 2).

Interface:
- `consent_records`, Einfügen als Nutzer (`authenticated`): geht nur mit `profile_id` = eigene Kennung **und** `role_scope = 'physio'` **und** eigene `profiles.role` = `physio`. Sonst SQLSTATE `42501`, Meldung `new row violates row-level security policy for table "consent_records"`. Das gilt auch für `upsert(..., { onConflict: "profile_id,version", ignoreDuplicates: true })`; der zweite Klick eines Physios mit vorhandenem Nachweis geht weiter ohne Fehler (Probe 8). Über HTTP kommt nach PostgREST-Regel HTTP 403 (nicht über HTTP gemessen).
- `profiles.consent_accepted_at`, eigene Zeile: Ein Physio ohne Nachweis, der einen neuen, nicht leeren Zeitpunkt setzt, bekommt SQLSTATE `PT409`, Meldung `consent_ohne_nachweis`, ohne detail und hint. Das ganze UPDATE scheitert, auch andere Spalten in derselben Anweisung (Probe 18). postgrest-js liefert `error.code === "PT409"`. HTTP 409 folgt aus der PostgREST-Regel für `PTxyz`, **nicht über HTTP gemessen**. Alle anderen Rollen und alle anderen Änderungen laufen wie vorher.
- Wiederverwendbar für den Lead und HG: Erkennungszeile und Prüfabfrage, unten unter Doku.
- Keine neuen Tabellen, Spalten oder RPCs. Generierte Typen: keine (das Projekt hat keine).

Evidence:
Lokaler Stack, Postgres wie `supabase/config.toml`, 30.12.2026. Die Läufe liefen nacheinander, nie parallel. Erwartungen und Mutanten standen **vor** der Messung fest: `erwartung-1.md`; bei der ersten Fassung habe ich mich verrechnet (38/17 statt 33/16) und vor jedem Lauf korrigiert, das steht in der Datei. Ergebnis gegen Erwartung: `ergebnis-1.md`. Alle Dateien im Scratch-Ordner.
- **Gegenprobe ohne 0176** (G0, Stand vor dem Einspielen, ganzer `angriffe.mjs`): Exitcode 1, „16 von 1332 Proben schlagen fehl“, alle 16 in diesem Abschnitt, genau die erwarteten:
  - Physio ohne Nachweis setzt seinen Zeitpunkt; mit altem Zeitpunkt einen neuen; mit `role_scope` null; mit dem Nachweis eines anderen Kontos; Zeitpunkt und Passwortschalter in einer Anweisung (danach `must_change_password` false);
  - Spieler, Trainer, Athletiktrainer und Admin legen je eine Zeile `role_scope physio` und eine `role_scope null` an (8); Spieler mit `role_scope 'player'`; Physio mit `role_scope null`;
  - Katalog „fehlt“.
  Grün blieben die 13 Erlaubt-Proben, „Physio für ein anderes Konto“, „Admin für einen Physio“, anon (das hielten schon 0077 und 0155) und „Dienstweg zum Physio“. Vor dem Abschnitt: 0 rot.
- **Heil** (ganzer Lauf mit 0176): Exitcode 0, `OK – 1332 Proben`, alle 33 Proben dieses Abschnitts „geht“. Datei `lauf-heil-und-r0.txt`. Der erste heile Lauf hatte 1 Rot: Bei „anon legt einen Nachweis an“ blieb der Stand unverändert, aber die Meldung lautete `42501 permission denied for function current_team` statt `… for table consent_records`. Die neue Unterabfrage auf `profiles` bindet deren Leseregel mit `current_team()` ein, und anon hat darauf seit 0155 kein Recht. Das ist dieselbe Ablehnung, nur meldet Postgres ein anderes fehlendes Recht zuerst. Die Erwartung war zu eng: Die Probe verlangt jetzt Stand `-|0|0|true|` und `42501 permission denied for (table consent_records|function <name>)`. Eine angelegte Zeile ergäbe `-|1|1|…` und wäre rot.
- **Rückweg als Mutante** (R0, ohne begin/commit, im ganzen Lauf und im Abschnitts-Läufer): dieselben 16 rot wie G0. Der Rückweg führt also genau auf den Stand vor 0176 zurück.
- **Mutanten** (`nur17.mjs`: Kopf und dieser Abschnitt wörtlich aus `angriffe.mjs` ausgeschnitten, im Speicher ausgeführt; ohne Mutante `OK – 33 Proben`). Jede ist rot genau an den vorher genannten Proben:
  - M1 ohne „Zeitpunkt ändert sich“ → 2: Passwortwechsel und unverändert im SET, je `PT409`.
  - M2 ohne `auth.uid() = new.id` → 3: Dienstschlüssel, postgres und Admin am fremden Profil.
  - M3 ohne „nicht null“ → 1: auf null.
  - M4 Nachweis nach `version like 'physio%'` → 1: Zeile `role_scope null, physio-v2` gilt als Nachweis.
  - M5 Regel ohne Rolle → 4: Nicht-Physios legen einen Nachweis an.
  - M6 Regel ohne `role_scope` → 1: Physio mit `role_scope null`.
  - M7 Rolle aus dem Token → 3: erst Nachweis, dann Zeitpunkt; zweiter Klick; Dienstweg zum Physio.
  - M8 execute für authenticated → 1: Katalog.
  Nach dem Umbenennen auf Abschnitt 18: `node --check` für beide Skripte und `nur17.mjs --ohne` → `OK – 33 Proben`.
- **Zweimal ausführbar** (`test-zweimal.sql`, zurückgerollt): Ich habe 0176 auf einem Stand mit 0176 zweimal laufen lassen, dann den Rückweg zweimal, dann 0176 noch einmal. Die Erkennungszeile ergab t, dann f, dann t. Die Schlussmeldungen waren „0176: consent_records_insert nur eigene Zeile, role_scope physio, eigene Rolle physio; Ausloeser zustimmung_physio_nachweis lehnt den eigenen neuen Zeitpunkt eines Physios ohne Nachweis ab (PT409). Keine Daten geaendert.“ und „0176-Rueckweg: consent_records_insert wieder wie 0077, Ausloeser zustimmung_physio_nachweis und Funktion entfernt; keine Daten geaendert.“
- **Erkennungszeile und Prüfabfrage 0176-C** (`test-erkennung.sql`): Mit 0176: `t` bzw. `t | t | f | 1 | <Regel mit role_scope und profiles>`. Nach dem Rückweg (zurückgerollt): `f` bzw. `f | f | f | 1 | (profile_id = auth.uid())`.
- **Zählabfrage** lokal, vor und nach dem Einspielen gleich:
  - `nachweise | physio | physio | physio-v2 | 1`
  - `physio mit Zustimmung ohne Nachweis | physio | | | 1`
  - `physio ohne Zustimmung | physio | | | 0`
  Lokal ist `testerphysio2` genau der Altbestand-Fall (Zeitpunkt da, kein Nachweis). Er bleibt drin; Probe 1 belegt den Passwortwechsel.
- `node scripts/check.mjs migrations`: Typen ok. test-migrations: **1 von 544 rot**, und zwar „Fahrplan: jede Migration auf main oder mit Schritt — 0176_zustimmung_je_rolle.sql steht weder in der Marke ‚auf main‘ noch in der Übersicht“. Das erwarte ich, bis der Docs-Durchgang die Zeilen unten einträgt. Alle übrigen 543 sind grün, auch die Trigger-Regel mit dem neuen EXEMPT-Eintrag. Den Lauf habe ich vor der Umnummerierung gemacht; danach habe ich nur eine Zeichenkette in EXEMPT geändert und mit `node --check` geprüft.
- `scripts/stack-env.sh node scripts/datenschutz/pruefe.mjs`: lief durch, „Fingerabdruck gleich – alle Konstruktionen zurueckgerollt“. `consent_records` ist dort nicht als Gesundheitstabelle deklariert, der Lauf sagt zu 0176 also nichts.
- **Nicht gelaufen:** der volle `node scripts/check.mjs` (Auftrag: nur gefiltert); `next build`; eine Probe über HTTP (Status 403/409 und dass PostgREST `PT409` als Code durchreicht). Gesperrte Konten (0168/0169) blockt `zugang_pruefen` nur vor PostgREST-Anfragen; die psql-Probe sieht das nicht. Ich habe `angriffe.mjs` mit ath-pz7.12s Abschnitt 17 nicht laufen lassen, der steht nicht in diesem Worktree.

Reihenfolge zum Code: **frei**, jede Zwischenlage funktioniert. Empfohlen: Schritt 4 (nach dem Code), weil nur der neue Code `PT409` in einen eigenen Satz übersetzt.
- 0176 vor dem neuen Code: Der alte Physio-Weg schreibt erst den Nachweis, dann den Zeitpunkt, das geht durch (Proben 7 und 8). Ein Athlet auf `/consent/physio` scheitert mit 42501, ein Physio auf `/consent` mit PT409; der alte Code zeigt in beiden Fällen „Konnte nicht gespeichert werden“. Die alte Weiche schickt aber niemanden dorthin.
- Neuer Code vor 0176: Die App prüft schon, nur die Schnittstelle bleibt bis 0176 offen.

Für den Docs-Durchgang, `docs/grosses-update.md` (einfügefertig; Zählung „Seit v2.0.0 sind N Migrationen“, die Sätze zur Reihenfolge in Abschnitt 2 und die Liste in 2.6 „brauchen keinen bestimmten Code“ bitte mitführen):

1) Übersicht 2.1, eine Zeile (Spalten wie 0172):
```
| 0176 | Jede Rolle stimmt nur ihrer Fassung zu, auch an der App vorbei (ath-3ir3): Einfügeregel `consent_records_insert` nur eigene Zeile **und** `role_scope = 'physio'` **und** eigene Rolle laut `profiles` physio; Auslöser `zustimmung_physio_nachweis` auf `profiles` (before update, security definer, ohne Ausführrecht für `authenticated`, `anon`, PUBLIC) lehnt mit `PT409` ab, nur wenn ein Physio **selbst** seinen Zeitpunkt `consent_accepted_at` neu und nicht leer setzt und keinen Nachweis (`consent_records`, `role_scope = 'physio'`, jede Fassung) hat. Bestehende Zustimmungen bleiben gültig, Passwortwechsel, Dienstschlüssel und Admin wie bisher | zum Code **frei**; empfohlen Schritt 4 nach 0170, vor 0159 (nur der neue Code übersetzt `PT409` in einen eigenen Satz) | 0077, 0139 (auf `main`) | nein | `0176_rueckweg.sql` (Abschnitt „0176“), jederzeit, nach Rücksprache (danach ist die Lücke an der Schnittstelle wieder offen) |
```
2) Schritt 1 (2.2), eine Zeile in die values-Liste:
```
  ('0176', exists (select 1 from pg_trigger where tgname = 'zustimmung_physio_nachweis' and tgrelid = 'public.profiles'::regclass and tgenabled = 'O') and exists (select 1 from pg_policies where schemaname = 'public' and tablename = 'consent_records' and policyname = 'consent_records_insert' and position('role_scope' in with_check) > 0 and position('physio' in with_check) > 0))
```
   Lokal belegt: nach 0176 true, nach Rückweg 0176 (zurückgerollt) false, nach 0176 erneut true.
3) Schritt 4 (2.5), ein Punkt (falls die Empfehlung gilt; sonst sinngemäß in Schritt 2):
```
- [ ] 0176 nach Abschnitt „0176“ unten, Schritte 0176-A bis 0176-C:
      `supabase/migrations/0176_zustimmung_je_rolle.sql`. Zum Code frei;
      hier, weil erst der neue Code von ath-3ir3 die Ablehnung in einen
      eigenen Satz übersetzt.
```
4) Rückwege 2.6, eine Zeile in die Tabelle:
```
| 0176 | – (Abschnitt „0176“); jederzeit, ohne bestimmten Code, nach Rücksprache | nichts, keine Daten: alle Zeilen in `consent_records` und alle Zeitpunkte bleiben. Aber **ath-3ir3 ist an der Schnittstelle wieder offen**: Jedes Konto darf sich wieder einen Physio-Nachweis anlegen, ein Physio wieder seinen Zeitpunkt ohne Nachweis setzen (die App des neuen Codes prüft weiter). `consent_records_insert` danach wörtlich wie 0077 (lokal belegt, zurückgerollt; zweiter Lauf ändert nichts; 0176 danach erneut einspielbar) |
```
5) Eigener Abschnitt:
````
## 0176 – Jede Rolle stimmt nur ihrer Fassung zu (ath-3ir3)

Die Datenbank erzwingt, was die App seit ath-3ir3 prüft: Einen
Physio-Nachweis (`consent_records`, `role_scope = 'physio'`, jede Fassung)
legt nur ein Physio für sich selbst an, und ein Physio setzt seinen Zeitpunkt
`consent_accepted_at` nur dann selbst neu, wenn ein Nachweis da ist (sonst
`PT409`, „consent_ohne_nachweis“). Wer schon zugestimmt hat, bleibt drin, auch
ohne Nachweis (Altbestand), und kann sein Passwort wechseln. Dienstschlüssel,
SQL-Editor und Admin am fremden Profil laufen wie bisher. Ändert keine Daten.
Zum Code frei. Rückweg: `supabase/rueckweg/0176_rueckweg.sql`.

Grenzen, benannt: Für sein eigenes Konto kann jeder an der Schnittstelle
behaupten, die allgemeinen Bedingungen gelesen zu haben; ein Physio kann
seinen eigenen Nachweis selbst anlegen (die Datenbank belegt, dass er da ist,
nicht dass ein Text gezeigt wurde); wer nach seiner Zustimmung per Dienstweg
zum Physio wird, bleibt ohne Nachweis drin.

### Schritt 0176-A – Zählabfrage vor dem Einspielen (HG, ändert nichts)

<!-- abfrage: 0176-a -->
```sql
select 'nachweise' as was, p.role::text as rolle, c.role_scope, c.version, count(*) as anzahl
from public.consent_records c join public.profiles p on p.id = c.profile_id
group by p.role::text, c.role_scope, c.version
union all
select 'physio mit Zustimmung ohne Nachweis', 'physio', null, null, count(*)
from public.profiles p
where p.role::text = 'physio' and p.consent_accepted_at is not null
  and not exists (select 1 from public.consent_records c
                  where c.profile_id = p.id and c.role_scope = 'physio')
union all
select 'physio ohne Zustimmung', 'physio', null, null, count(*)
from public.profiles p
where p.role::text = 'physio' and p.consent_accepted_at is null
order by 1, 2, 3, 4;
```

- [ ] Ergebnis an mich. Zeilen `nachweise` mit `rolle` nicht physio und
      `role_scope` physio sind Nachweise von Konten, die heute keine Physios
      sind; sie bleiben. `physio mit Zustimmung ohne Nachweis` sind Konten,
      die 0176 bewusst drin lässt. Setzt so ein Konto seinen Zeitpunkt neu,
      braucht es vorher einen Nachweis (die App schreibt ihn auf
      `/consent/physio` zuerst). Lokal (30.12.2026, vor und nach 0176 gleich):
      nachweise | physio | physio | physio-v2 | 1; physio mit Zustimmung ohne
      Nachweis 1; physio ohne Zustimmung 0.

### Schritt 0176-B – Einspielen (HG)

- [ ] Inhalt von `supabase/migrations/0176_zustimmung_je_rolle.sql` komplett
      in den SQL-Editor. Erwartete Meldung am Schluss (lokal): „0176:
      consent_records_insert nur eigene Zeile, role_scope physio, eigene
      Rolle physio; Ausloeser zustimmung_physio_nachweis lehnt den eigenen
      neuen Zeitpunkt eines Physios ohne Nachweis ab (PT409). Keine Daten
      geaendert.“ Ein zweiter Lauf meldet dasselbe. **Fehlt der Schluss:**
      „0176 abgebrochen, nichts geaendert: …“, Meldung an mich. „lock
      timeout“: nichts geändert, noch einmal.

### Schritt 0176-C – Prüfen (HG, direkt danach)

<!-- abfrage: 0176-c -->
```sql
select exists (select 1 from pg_trigger where tgname = 'zustimmung_physio_nachweis' and tgrelid = 'public.profiles'::regclass and tgenabled = 'O') as ausloeser,
       coalesce((select prosecdef from pg_proc where oid = to_regprocedure('public.zustimmung_physio_nachweis()')), false) as definer,
       coalesce(has_function_privilege('authenticated', to_regprocedure('public.zustimmung_physio_nachweis()'), 'execute'), false) as authenticated_darf_aufrufen,
       (select count(*) from pg_policies where schemaname = 'public' and tablename = 'consent_records' and cmd in ('INSERT', 'ALL')) as einfuegeregeln,
       (select with_check from pg_policies where schemaname = 'public' and tablename = 'consent_records' and policyname = 'consent_records_insert') as einfuegeregel;
```

- [ ] Erwartet: t, t, f, 1, und die Regel nennt `role_scope = 'physio'` und
      `profiles` (lokal: `((profile_id = ( SELECT auth.uid() AS uid)) AND
      (role_scope = 'physio'::text) AND (EXISTS ( SELECT 1 FROM profiles p
      WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND ((p.role)::text =
      'physio'::text)))))`). 0176-A noch einmal: dieselben Zahlen.
- [ ] Schritt 1, Zeile 0176: true.

Rückweg: `supabase/rueckweg/0176_rueckweg.sql` komplett in den SQL-Editor,
jederzeit, nach Rücksprache. Erwartete Meldung (lokal): „0176-Rueckweg:
consent_records_insert wieder wie 0077, Ausloeser zustimmung_physio_nachweis
und Funktion entfernt; keine Daten geaendert.“ Danach Schritt 1, Zeile 0176:
false; 0176-C: f, f, f, 1, `(profile_id = auth.uid())`. Ein zweiter Lauf
meldet dasselbe. 0176 ist danach erneut einspielbar.
````

Questions raised:
- Fehlercode des Auslösers → Lead (Nachricht msg_16a4faaefcad): `PT409`, Meldung `consent_ohne_nachweis`, ohne Nutzerwert; die Einfügeregel lehnt mit 42501 ab. Ist so gebaut.
- Sensitive data (Einwilligung, Art. 9), zur Weitergabe an critical: Wird ein Konto **nach** seiner Zustimmung per Dienstweg zum Physio (Rolle in `profiles` vom Server gesetzt, z. B. `hub/actions.ts`), bleibt sein alter Zeitpunkt gültig, und es kommt ohne Physio-Nachweis hinein. 0176 erfasst das bewusst nicht (Plan „Offen“: benennen, als Befund ablegen, falls es so ist). **Es ist so**, in der Datenbank. Die Probe „Spieler, per Dienstweg zum Physio gemacht, legt danach einen Nachweis an“ zeigt, dass so ein Konto danach zwar einen Nachweis anlegen *kann*; der Zeitpunkt verlangt es aber nicht. Vorschlag: Befund-Bead, Files `supabase/migrations/0176_zustimmung_je_rolle.sql`, `src/app/hub/actions.ts`, Klasse h. Grund: Erreichbar ist es nur über einen Rollenwechsel durch Betreuer oder Admin, und kein geplantes Feature baut darauf. Ob die Physio-Einwilligung beim Rollenwechsel neu gegeben werden muss, entscheidet HG; dann wäre es b oder a. Size S–M (Zeitpunkt beim Rollenwechsel zu physio leeren oder die Weiche prüfen).
- Nicht gemessen und für backend oder critical relevant: dass PostgREST `PT409` als `error.code` durchreicht und mit HTTP 409 antwortet. Das ist die PostgREST-Regel für `PTxyz`, für 0168 mit `PT403` lokal gemessen, für `PT409` nicht.

Blockers: none

Blocked tool calls:
- `git branch -a --list "*pz7.12*" "*entwicklung*"` → Hook `git_lead_only` (team-Plugin): git ist dem Lead vorbehalten → nicht wiederholt. Stattdessen habe ich die Dateien im Hauptcheckout und im Worktree von ath-pz7.12 mit `grep` gelesen; so kam die Umnummerierung auf Abschnitt 18 zustande.
- `supabase migration up --local` → von der Supabase-CLI verweigert (`LegacyMigrationMissingLocalError`: Version 0175 in der Datenbank, aber nicht im Worktree) → wie im Auftrag vorgesehen: Kopie von `supabase/config.toml` und `supabase/migrations/` nach `<scratch>/stack/supabase/`, dazu `0175_gruppen_tage_setzen.sql` aus dem Hauptcheckout (byte-gleich mit dem Worktree von ath-pz7.12, `cmp`), dann `supabase migration up --local --workdir <scratch>/stack`. Es wurde nur 0176 eingespielt; keine Reparatur der Migrationsliste, kein Reset.
- Read von `scripts/sicherheit/angriffe.mjs` (Zeilen 1–160) → die Ausgabe enthielt einen Zugangswert (Verbindungs-URL mit Passwort, die lokale Stack-Verbindung) → nicht wiederholt. Ebenso meldete der secret-guard das nach drei Edit-Aufrufen auf dieselbe Datei → nicht wiederholt. Für eigene SQL-Aufrufe liest `<scratch>/sql.mjs` den Wert danach aus der Quelle (`angriffe.mjs`), statt ihn in einen Befehl oder eine Datei zu schreiben.

Übrig und Dateien:
- Geändert im Worktree: `scripts/sicherheit/angriffe.mjs`, `scripts/test-migrations.mjs`.
- Neu im Worktree: `supabase/migrations/0176_zustimmung_je_rolle.sql`, `supabase/rueckweg/0176_rueckweg.sql`.
- Nicht angefasst: `src/`.
- Im Scratch (`/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-3ir3-zustimmung-rolle/storage/`): `erwartung-1.md`, `ergebnis-1.md`, `lauf-heil-und-r0.txt`, Mutanten `m1`–`m8`, `r0-rueckweg.sql`, Läufer `lauf.mjs` und `nur17.mjs`, `sql.mjs`, `zaehl-0176.sql`, `pruef-0176-c.sql`, `erkennung-0176.sql`, `test-erkennung.sql`, `test-zweimal.sql`, `stand.sql`, `rest.sql`, `stack/` (Kopie mit 0175 für die CLI). Er enthält keinen Zugangswert.
- Nichts läuft mehr.

Vorschlag Tracker (Lead): der Befund oben (Rollenwechsel zu Physio).

## Backend report — ath-3ir3
Did:
- **Neu `src/lib/auth/zustimmungsseite.ts`**: die eine Regel „welche Rolle, welche Fassung“. Rein, einziger Import `./zugangGesperrt`. Rolle nur aus `profiles.role`.
- **`src/app/consent/actions.ts`**: `stimmeZu` und `stimmePhysioZu` lesen nach `kontoDerSeitePasst` und vor dem ersten Schreiben `profiles.select("role").eq("id", user.id).single()` (Nutzer-Client, eine Runde). Sie fragen `zustimmungErlaubt` (neuer Helfer `rolleAbsage`). Bei falscher Fassung, Lesefehler, fehlendem Profil oder unbekannter Rolle kommt ein Satz, und es wird nichts geschrieben. PT403 beim Lesen gibt den bisherigen Sperr-Satz. Ablehnung durch 0176 (PT409) beim Schalter: `stimmeZu` antwortet mit `FALSCHE_FASSUNG_SATZ` (neu laden bringt die Physio-Seite), `stimmePhysioZu` mit `OHNE_NACHWEIS_SATZ`. Ausgewertet wird nur der Code. Alle anderen Zweige sagen dieselben Sätze wie vorher.
- **`src/lib/auth.ts`**: Zeile 87 `if (!p.consent_accepted_at) redirect(weicheZurZustimmung(p.role));` und dazu die Importzeile. Die Importzeile liegt über dem einen Satz des Briefs, ohne sie geht es aber nicht.
- **`scripts/test-konto-der-seite.mjs`** erweitert, kein zweites Skript:
  - Neuer Teil Z.
  - Die Attrappe gibt `user_metadata` aus `ICH` mit.
  - `mitRolle`, `PHYSIO_WELT`: Im Fall `stimmePhysioZu` sind SIE und ANDERE Physios. Teil B nimmt dafür je Fall `f.welt`.
  - Teil P: Physio-Läufe in `PHYSIO_WELT`, Gegenprobe P5 auf den neuen Text.
  - Textprüfung DZ.
  - Zwölf neue Gegenproben ZR1–ZR6 und ZA1–ZA6.

**Für den frontend-Durchgang** (alle aus `@/lib/auth/zustimmungsseite`):
- `type Zustimmungsseite = "/consent" | "/consent/physio"`
- `zustimmungsseiteFuer(rolle: unknown): Zustimmungsseite | null`: physio → `/consent/physio`; admin, trainer, athletic_trainer, player → `/consent`; alles andere → `null`.
- `weicheZurZustimmung(rolle: unknown): Zustimmungsseite`: für `app/page.tsx:38` als `redirect(weicheZurZustimmung(profile.role))`. Eine unbekannte Rolle geht auf `/consent`, dort steht dann ein Satz.
- **Seite**: `zustimmungsseiteEntscheiden({ seite, antwort }): SeitenEntscheid`.
  - `seite` ist die eigene Adresse.
  - `antwort` ist die ganze Antwort von `createClient().from("profiles").select("role").eq("id", sub).single()`, mit `error`, `status` und `data`, nicht nur `error`.
  - `sub` kommt aus `getClaims()`. Nur die Kennung kommt aus dem Token, nie die Rolle.
  - Ergebnisse:
    - `{ art: "zeigen" }`: Bedingungen zeigen.
    - `{ art: "weiter", ziel }`: `redirect(ziel)`, das ist immer die andere Zustimmungsseite.
    - `{ art: "gesperrt", ziel: "/expired" }`: `redirect("/expired")`.
    - `{ art: "satz", satz }`: nur den Satz zeigen, ohne Bedingungen und ohne Weiterleitung. Gilt bei Lesefehler (auch PT403 ohne Status 403), bei keiner Zeile oder PGRST116 und bei unbekannter oder fehlender Rolle.
  - Nie `/`. Die Weiche schickt jede bekannte Rolle direkt auf ihre Seite. Teil Z prüft „endet, höchstens eine Weiterleitung, nie auf /“ für jede Rolle und jedes Leseergebnis.
- **Aktion**: `zustimmungErlaubt({ seite, antwort }): { darf: true } | { darf: false; gesperrt: true } | { darf: false; gesperrt: false; satz }`. Gemeinsamer Kern beider ist `zustimmungsLage(...)` mit den Werten `"passt" | "andere-seite" | "gesperrt" | "nicht-lesbar" | "keine-zeile" | "rolle-unbekannt"`.
- Sätze als Konstanten:
  - Seite: `PROFIL_NICHT_LESBAR_SEITE`, `KEIN_PROFIL_SEITE`, `ROLLE_UNBEKANNT_SEITE`.
  - Aktion: `FALSCHE_FASSUNG_SATZ`, `PROFIL_NICHT_LESBAR_AKTION`, `KEIN_PROFIL_AKTION`, `ROLLE_UNBEKANNT_AKTION`, `OHNE_NACHWEIS_SATZ`.
  - `ZUSTIMMUNG_OHNE_NACHWEIS_CODE = "PT409"` und `ohneNachweisAbgelehnt(antwort)`.
- Ladezeit: Beide Seiten brauchen eine zusätzliche Runde für `profiles` (nicht gegen das Budget gerechnet, das ist critical).

**Zeile für `ARCHITEKTUR.md`** (docs), einfügen neben der Zeile zu `lib/auth/zugangGesperrt`:

| **Welche Rolle stimmt welcher Fassung zu, und was tut eine Zustimmungsseite mit dem gelesenen eigenen Profil?** (ath-3ir3) | `lib/auth/zustimmungsseite` — `zustimmungsseiteFuer(rolle)` (physio → `/consent/physio`, admin/trainer/athletic_trainer/player → `/consent`, sonst `null`; Rolle nur aus `profiles.role`, nie aus dem Token), `weicheZurZustimmung(rolle)` (Weiche in `lib/auth` und `app/page.tsx`; unbekannte Rolle → `/consent`, dort ein Satz), `zustimmungsLage({ seite, antwort })` (Kern über `eigenesProfil`: `passt`, `andere-seite`, `gesperrt`, `nicht-lesbar`, `keine-zeile`, `rolle-unbekannt`), `zustimmungsseiteEntscheiden` (Seite: zeigen, weiter nur auf die andere Zustimmungsseite, `/expired` bei PT403, sonst ein Satz; nie `/`, also keine Schleife), `zustimmungErlaubt` (Aktionen `stimmeZu`/`stimmePhysioZu`: lesen die Rolle nach dem Kontovergleich und vor dem ersten Schreiben, falsche Fassung oder Lesefehler → Satz, nichts geschrieben), `ohneNachweisAbgelehnt` (Ablehnung von 0176, nur Code `PT409`: „Physio ohne Nachweis setzt den Zeitpunkt“). Test `test-konto-der-seite.mjs` Teil Z (jede Rolle mal jede Fassung, jedes Leseergebnis, Token gegen `profiles`, PT409; Gegenproben ZR1–ZR6, ZA1–ZA6). **Grenzen:** Wer die Schnittstelle selbst bedient, kann für sein eigenes Konto die allgemeinen Bedingungen behaupten. Ohne 0176 schaltet eine alte Zeile gleicher Fassung ohne `role_scope = 'physio'` den Physio frei wie vorher. Die Seiten prüft nur device. |

Why:
- **Eine Regel für Weiche, Seiten und Aktionen**, damit es keine zweite Antwort gibt.
- **Die Rolle wird gelesen, nicht aus dem Token genommen** (critical Plan, Befund 4). Ohne das endet ein Konto, dessen Token und Profil sich widersprechen, in einer Sackgasse.
- **Die Rollenprüfung steht vor dem Nachweis**, also gibt es keinen Physio-Nachweis für eine andere Rolle, auch ohne 0176.
- **Mit und ohne 0176:**
  - Ohne 0176 kommt PT409 nie, und die Aktionen arbeiten mit Rollenprüfung, sonst wie vorher.
  - Mit 0176 macht die Prüfung den Trigger im Normalfall unerreichbar. Erreichbar bleibt er nur durch einen Rollenwechsel zwischen Lesen und Schreiben oder durch eine alte Zeile, an der `ignoreDuplicates` vorbeigeht (critical Plan, Befund 2). Dort ist „erneut versuchen“ falsch, daher eigene Sätze.
- **Eine Ablehnung der Insert-Policy (42501) am Nachweis** bleibt „Konnte nicht gespeichert werden …“ wie bisher. Für einen Physio ist sie nur durch einen Rollenwechsel im selben Moment erreichbar.
- **Leseergebnis „keine Zeile“** ergibt nach Plan einen Satz, nicht `/expired` wie in `lib/auth`.

Evidence:
- `node scripts/check.mjs konto`: „GRUEN – tsc und 1 Testskripte (191.0 s)“.
- `node scripts/check.mjs auth`: „Typen … ok“, dann „Kein Testskript enthaelt "auth".“, Exit 2. Der Filter trifft kein Skript.
  - Als Ersatz `node scripts/check.mjs zugang` (die Skripte, die `lib/auth.ts` lesen): „GRUEN – tsc und 5 Testskripte (37.3 s)“.
- `npx tsc --noEmit`: Exit 0, ohne Ausgabe.
- `node scripts/test-konto-der-seite.mjs` (mit `ZEIGE=1`): „OK – 2649 Pruefungen gruen“, vorher 2394.
- **Jede neue Zusage einmal gebrochen** (Gegenproben im Skript, Ausgabe von `ZEIGE=1`). Jede wird an den genannten Prüfungen rot:
  - ZR1 physio → `/consent`: rot an „Z Regel: physio → /consent/physio“, „stimmePhysioZu richtige Kennung: Antwort wie vorher“ und 26 weiteren.
  - ZR2 unbekannte Rolle → allgemein: „Z Regel: Rolle unbekannt → keine Seite“, „Z stimmeZu Profil Rolle unbekannt: …“ (41 rot).
  - ZR3 falsche Rolle sieht die Seite: „Z Seite /consent/physio, player: weiter auf /consent“ und die übrigen „weiter“ (5).
  - ZR4 Lesefehler leitet weiter: „Z Seite /consent, Zeitüberschreitung“, „Z keine Schleife (Zeitüberschreitung): …“ (12).
  - ZR5 Lesefehler gilt als passt: „Z Aktion /consent, Zeitüberschreitung“, „Z stimmeZu/stimmePhysioZu Profil Zeitüberschreitung: …“ (32).
  - ZR6 PT409 auch nach dem Text: „Z stimmePhysioZu: Meldung consent_ohne_nachweis ohne PT409 → gewöhnlicher Fehler“ (1).
  - ZA1 `stimmeZu` ohne Rollenprüfung: „Z stimmeZu als physio: Satz falsche Fassung“ (18).
  - ZA2 `stimmePhysioZu` ohne Rollenprüfung: „Z stimmePhysioZu als player: Satz falsche Fassung“ (21).
  - ZA3 Rollenprüfung erst nach dem Nachweis: „Z stimmePhysioZu als player: nur die eigene Rolle gelesen, nichts geschrieben …“ und „… als physio: erst die Rolle gelesen …“ (17).
  - ZA4/ZA5 PT409 als gewöhnlicher Fehler: je „… PT409 mit 409 …“ und „… PT409, andere Meldung …“ (2).
  - ZA6 Rolle aus dem Token: die vier Token-Prüfungen (4).
  - P5 (angepasst): „P Zustimmung PT403: Satz wie vorher, Seite bleibt“.
- **Vorher rot, wie erwartet**: Vor der Anpassung des Tests wurde der neue Code an 18 Prüfungen rot, alle Physio-Fälle mit SIE als Spielerin plus P5 „Stelle genau einmal im Text“.
- **Aufrufer, mechanisch gesucht** (`grep consent_accepted_at`, `"/consent`):
  - Geschrieben wird der Zeitpunkt nur von den beiden Aktionen.
  - Die Weiche steht in `lib/auth.ts` (umgestellt) und in `app/page.tsx:37–38` (frontend, noch alt).
  - Die Seiten lesen keine Rolle (frontend).
- **Laufzeit, je ein Lauf auf ausgelastetem Rechner** (Echtzeit 198–444 s):
  - Alter Stand des Skripts (HEAD, Kopie im Scratchpad): 129 s Rechenzeit.
  - Neuer Stand: 140–146 s Rechenzeit.
  - Ein Zwischenstand filterte Teil Z in den Gegenproben, nachdem ich ein falsches „78 s → 146 s“ für eine Verdopplung hielt. Der Filter brachte nichts Messbares und ist wieder entfernt, samt der falschen Zahl im Kommentar.
- Nicht gelaufen: kein voller `check.mjs`, kein `next build`, keine Datenbank, keine App (laut Auftrag).

Questions raised:
- **SQLSTATE der Ablehnung in 0176** → Lead: `PT409`, Meldung `consent_ohne_nachweis`, nur den Code auswerten. Die Insert-Policy bleibt 42501. Eingebaut so. Die erste Antwort der Koordination lautete „entscheide selbst“; die zweite legte PT409 fest.
- **Befund (Klasse h) für den Lead**: `scripts/test-zugang-gesperrt.mjs:396` sucht für „Sperre vor jeder anderen Weiterleitung“ noch `redirect(p.role === "physio" ? "/consent/physio"`. Diese Alternative trifft seit der Umstellung nichts mehr. Die Prüfung bleibt grün, weil `redirect("/change-password")` davor steht. Rückt jemand die Zustimmungs-Weiterleitung vor die Sperre, sähe die Prüfung es nicht.
  - Fix: Muster auf `redirect\(weicheZurZustimmung\(`.
  - Datei: `scripts/test-zugang-gesperrt.mjs`, nicht in meiner Liste, darum nicht geändert. Size S.
- **Datenschutz**: Kein neuer Gesundheitswert, keine neue Spalte. Gelesen wird nur `profiles.role` des eigenen Kontos. Die Seiten lesen künftig `role` mit dem Nutzer-Client; die Leseberechtigung für das eigene Profil besteht schon (`app/page.tsx` liest dieselbe Spalte).
- **Hinweis an critical**: `app/page.tsx` und beide Seiten prüft Teil DZ nicht, nur `lib/auth` und die Aktionen. Ob page.tsx und die Seiten die Regel rufen und keine eigene Rolle vergleichen, gehört in die Diff-Prüfung des frontend-Durchgangs.

Blockers: none

Blocked tool calls:
- `git stash list --format='%H %gs' -n 1` → Hook `git_lead_only.py` (team-Plugin) hat abgelehnt. Der Aufruf war unnötig, er sollte nichts beiseitelegen. Nicht wiederholt, ohne ihn weitergearbeitet.
- Keine weiteren. Übrig geblieben ist nur `/private/tmp/claude-501/s/854098581840/scratchpad/alt-konto.mjs` (Kopie des alten Skripts für die Zeitmessung), außerhalb des Worktrees.

### Lead: Rechte-Proben am zusammengeführten Stand 5308e08
`angriffe.mjs`: OK, 1 417 Proben (Abschnitte 17 und 18).
