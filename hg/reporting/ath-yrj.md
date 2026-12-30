# Report — ath-yrj

## Task: ath-yrj
Bead: ath-yrj · Branch: task/ath-yrj-freigaben-enden
Plan: hg/implementation_plan/ath-yrj.md — Deaktivieren beendet Zyklus- und VBG-Freigaben. Review depth: deep.

### Dispatched
- storage 1 · ctx_b32fd53a34d0 · worktree ath-yrj-freigaben-enden → fertig, Commit be6b54c
- storage 2 (Betreuer-Richtung) · ctx_3fd5f36ba8ec → gestartet
- storage 2 → fertig
- backend 1 → fertig, 0e68054
- critical 1 (tief) → concerns, 10 h
- storage 3 · ctx_3e924c853869 → cf0192e
- `entwicklung` (a49c9bb) hineingeholt: 35098e4
- critical 2 · ctx_544821b17393 (35098e4) → pass, 5 h
- device 1 · ctx_a9c481403135 (35098e4, Port 3122) → match, 9 von 9
- docs 1 · ctx_343564b1da81 → f086a7a

### Cross-agent adjustments
- Lead: eigener Protokollwert `auto_revoke_deactivated` angenommen, 0172 direkt nach 0133.
- HG 30.12.2026, Dialog: Freigaben AN einen Betreuer enden auch, wenn dieser deaktiviert wird, einmalig auch für schon deaktivierte. Aufgenommen in 0172.
- **Über den Plan hinaus:** `getEligibleCycleStaff` bietet nur noch aktive Konten zur Freigabe an. Grund: Sonst könnte die Athletin nach dem Deaktivieren sofort wieder an das gesperrte Konto freigeben.
- device 1: Schritt 6 lief in Handybreite statt breit, iPad nur hochkant; volle Bäume nur für Schritt 1. Der Lead hat das Protokoll der Demo-Datenbank gelesen: 3 Einträge `auto_revoke_deactivated`, 1 `grant`, passend zu den Schritten. Demo-Freigaben danach zurückgesetzt.
- docs 1: Die Zahlen von 0155 (37, 32, N = 32) sind abgeleitet, nicht gemessen.

### Blocked tool calls
- storage 1: viermal Hinweis des Geheimnis-Wächters (lokale Stack-Adresse in `angriffe.mjs`) → Audit-Log gelesen (3b9676f9): nur Hinweise, keine Ablehnung; nichts verwendet
- storage 2: zweimal Hinweis des Geheimnis-Wächters auf die Ausgabe von Edit (`angriffe.mjs`, lokale Stack-Adresse) → Audit-Log gelesen: nur Hinweise; danach über ein Skript geändert, das die Datei nicht ausgibt
- storage 3, backend 1, critical 1, 2, device 1, docs 1: none → Audit-Log gelesen: keine Ablehnung

### Review
Diff r1: concerns, 10 h → F3–F5, F8–F10 behoben (r2: geschlossen), F1 ist eine Frage an HG. r2: pass; N1, N2 hat docs behoben, N3 → ath-x0eu, N4 → ath-0l67, N5: Die Belege der Gegenproben kamen mit dem Records-Commit 1e377b9.

### Findings routed
- ath-wal6, ath-othp, ath-rm6y, ath-x0eu, ath-0l67 (h).
- Frage an HG: Scheitert das Beenden der Freigaben, wird auch die Anmeldesperre zurückgenommen. Soll sie stehen bleiben?

### Autopilot decisions
not under autopilot

### CI
- GitHub gesperrt (ath-ruq). Lokal an f086a7a: tsc, 155 von 155 Testskripten, `next build` exit 0, `angriffe.mjs` 1239 Proben, 0 rot. Belege: evidence/ath-yrj/lead.
- Gate B: offen. Die Nachtfreigabe gilt nicht, weil sich mehr geändert hat als geplant (siehe Cross-agent adjustments).

### Documentation
- docs 1; Geräteergebnis vom Lead nachgetragen.

### Specialist reports

## Storage report — ath-yrj

Did:
- `supabase/migrations/0172_freigaben_enden_beim_deaktivieren.sql` (neu, eine Transaktion, zweimal ausführbar):
  - Vorprüfung: bricht ohne Änderung ab, solange 0133 fehlt (Auslöser `cycle_freigaben_staff_teams`).
  - Prüfregel `cycle_access_log_action_check` neu mit `'grant', 'revoke', 'auto_revoke', 'auto_revoke_deactivated'`.
  - Funktion `public.cycle_freigaben_deaktiviert()`: Auslöser, security definer, `search_path = public`. `execute` ist PUBLIC, anon und authenticated entzogen. Sie löscht alle `cycle_access_grants` mit `player_id = NEW.id` und schreibt je gelöschter Zeile einen Eintrag (`player_id`, `staff_id`, `category`, `action = 'auto_revoke_deactivated'`). Sie setzt `cycle_settings.vbg_export_ok = false, vbg_export_at = null, updated_at = now()`, nur dort, wo es true war (wie `vbgZuruecknehmen`).
  - Bei jedem Fehler: `raise exception` mit demselben SQLSTATE und der Meldung „Freigaben nicht beendet, Konto nicht deaktiviert: <Ursache>“. Damit bricht das ganze UPDATE auf `profiles` ab.
  - Auslöser `cycle_freigaben_deaktiviert`: `after update of active on public.profiles for each row when (old.active is distinct from false and new.active = false)`.
  - Einmaliger Teil: dasselbe für jedes Konto mit `active = false`, mit derselben Bedingung wie die Zählabfrage.
  - Selbstprüfung von Katalog und Bestand.
  - Im Kopf: Regel aus `lib/cycle/zuruecknehmen.ts` wörtlich, Zählabfrage, Reihenfolge, Grenzen.
- `supabase/rueckweg/0172_rueckweg.sql` (neu): entfernt Auslöser und Funktion. Prüfregel und Protokollzeilen bleiben. Zweimal ausführbar, `lock_timeout` 5 s, Selbstprüfung.
- `scripts/sicherheit/angriffe.mjs`: neuer Abschnitt 15, 13 Proben (3 Katalog, 7 Verhalten, 3 Angriffe; im Quelltext gezählt).
  - Katalog: Auslöser, Funktion, Rechte.
  - Verhalten als service_role und als postgres:
    - beendet alles von P und nichts von Q;
    - Reaktivieren gibt nichts zurück;
    - andere Änderungen lösen nichts aus;
    - von false auf false passiert nichts;
    - zwei Konten in einer Anweisung werden beide behandelt;
    - wirft der Auslöser, scheitert das Deaktivieren, und nichts ist geändert.
  - Direktaufruf durch Athletin und anon, Selbstdeaktivierung.
  - Neuer Schalter `--mutante-deaktiviert <datei>` für Gegenproben.
- `scripts/test-migrations.mjs`: EXEMPT-Eintrag `cycle_freigaben_deaktiviert` mit Grund, wie `cycle_freigaben_aufraeumen`. Ohne ihn war der Test rot („security definer ohne Prüfname“).
- `docs/grosses-update.md`:
  - Zeile 0172 in 2.1 (nach 0133);
  - Zeile `'0172'` in der Abfrage von Schritt 1;
  - Reihenfolge „0172 direkt nach 0133“ in 2. und 2.5 (Überschrift, Reihenfolge, Checkliste);
  - Zeile in der Rückweg-Tabelle 2.6 und in der Liste „brauchen keinen bestimmten Code“;
  - neuer Abschnitt „## 0172“ mit 0172-A (Zählabfrage), 0172-B (Einspielen), 0172-C (Prüfabfrage) und Rückweg.
  - Die Summen (31 Migrationen; „38 Zeilen, 9 true, 29 false … 0151–0170“; „alle 38 auf true“) habe ich wie verlangt **nicht** angefasst. Mit 0171 und 0172 werden sie an der Zusammenführung zu 33 Migrationen und 40 Zeilen (gezählt aus 31+2 bzw. 38+2, vorausgesetzt, 0171 bringt genau eine Zeile für Schritt 1).
- Lokal eingespielt: 0172 per psql im Container (`docker exec supabase_db_athlenergy psql -U postgres -f …`), zweimal, jeweils mit COMMIT, dazu die Fassung mit Vorprüfung ein drittes Mal. **Nicht** in `supabase_migrations.schema_migrations` vermerkt: So kommt `supabase migration up` für 0171 (ath-9t7) nicht in Konflikt mit der Reihenfolge. Ein späteres `migration up` spielt 0172 noch einmal ein, und das ist geprobt unschädlich.

Why:
- **Auslöser statt App-Code:** Deaktiviert wird an drei Stellen (`toggleActive`, `setPlayerActiveAsAT`, `setPhysioActiveAsAT`), alle über `admin.from("profiles").update({ active })`. Der Auslöser fängt diese drei, jeden künftigen Weg und SQL im Editor.
- **Je Zeile mit WHEN** statt je Anweisung wie 0133: Nur die Person, deren `active` wechselt, wird behandelt. Andere Spalten lösen ihn wegen `update of active` gar nicht aus.
- **Security definer wie 0133:** Wer deaktiviert, ist nicht die Athletin. Mit fremden Zeilenrechten ließen sich ihre Freigaben und `cycle_settings` nicht ändern.
- **Eigener Protokollwert `auto_revoke_deactivated` statt `auto_revoke`:** Die Fahrplan-Abfrage „0133-zurueckholen“ holt jede Freigabe zurück, deren letzter Eintrag `auto_revoke` ist. Mit demselben Wert hätte ein Rückweg 0133 die Freigaben deaktivierter Athletinnen zurückgebracht, also genau das, was HG ausgeschlossen hat. Die Form ist dieselbe wie in der App (dieselben vier Spalten), und der Eintrag ist als automatisch erkennbar. authenticated kann den Wert nicht schreiben (Einfügeregel 0167: nur grant und revoke). Die App liest das Protokoll nirgends (grep in `src`: nur das Einfügen). **Entscheidung von mir, zur Prüfung:** Soll es doch `auto_revoke` sein, sind das zwei Stellen in der Migration plus die Proben. Dann entfällt die Kopplung an 0133 (siehe nächster Punkt), aber „0133-zurueckholen“ müsste angepasst werden.
- **Reihenfolge nach 0133:** 0133 schreibt die Prüfregel ohne den neuen Wert neu. Liefe 0133 nach 0172, scheiterte danach jedes Deaktivieren, oder 0133 bräche ab. Beides habe ich lokal gemessen. Darum die Vorprüfung, und 0172 steht in Schritt 4 direkt nach 0133, also nach dem Code. Was zwischen Schritt 3 und 0172 deaktiviert wird, beendet der einmalige Teil von 0172.
- **Fehler mit Satz und unverändertem SQLSTATE:** Die Meldung sagt der Oberfläche, was passiert ist. PostgREST wählt den HTTP-Status weiter nach der Ursache.

Interface:
- Tabelle `cycle_access_log`, Spalte `action`: neuer Wert `'auto_revoke_deactivated'`, nur vom Auslöser geschrieben.
- Auslöser `cycle_freigaben_deaktiviert` auf `public.profiles` mit Funktion `public.cycle_freigaben_deaktiviert()`. Für niemanden aufrufbar, nur als Auslöser. Kein neuer Endpunkt, keine neue Spalte, kein neues Leserecht.
- **Was die beiden Aktionen bei einem Fehler des Auslösers bekommen** (gemessen über HTTP am lokalen Stack, Wegwerfkonto, `lib/staff/aktivSchalten` aus dem Repo kompiliert und mit genau den Zugriffen der Aktionen gerufen; Fehler erzwungen durch eine Prüfregel nur für dieses Konto):
  - `profilSetzen` (`admin.from("profiles").update({ active: false }).eq("id", …)`) → `status 400`, `error.code "23514"`, `error.message "Freigaben nicht beendet, Konto nicht deaktiviert: new row for relation "cycle_access_log" violates check constraint "zz_ath_yrj_probe""`.
  - `aktivSchalten` → `{ ok: false, message: "Nicht gespeichert. Anzeige aktualisieren fehlgeschlagen: Freigaben nicht beendet, Konto nicht deaktiviert: new row for relation \"cycle_access_log\" violates check constraint \"zz_ath_yrj_probe\". Die Anmeldung ist wieder wie vorher." }`, gleich für `toggleActive` und `setPlayerActiveAsAT`.
  - Danach gemessen: Profil aktiv, Anmeldesperre zurückgenommen, alle 3 Freigaben und die VBG-Freigabe stehen.
  - Allgemein: Der SQLSTATE ist der der Ursache. Eine Ursache mit 4xx oder 500 wird in `aktivSchalten` zu „abgelehnt“, also „Nicht gespeichert … wieder wie vorher“. 502, 503, 504 oder keine Antwort wird zu „offen“, beim Deaktivieren „Anmeldung gesperrt; ob die Anzeige ‚inaktiv‘ zeigt, ist unbekannt …“. Das folgt aus `ohneAntwort` (`OHNE_ANTWORT_STATUS`). Gemessen habe ich nur den 400-Fall.
  - Erkennungsmerkmal für das Backend: Die Meldung beginnt mit „Freigaben nicht beendet, Konto nicht deaktiviert:“.
- **Wie viele Freigaben endeten, erfahren die Aktionen aus der Antwort nicht.** Das UPDATE meldet nur die Profilzeile, der Auslöser ist für PostgREST unsichtbar. Möglich wären zwei Wege, beide mit Lücke:
  - (a) vor dem UPDATE mit dem Dienstzugang zählen (`cycle_access_grants` mit `player_id`, `cycle_settings.vbg_export_ok`). Eine Freigabe, die zwischen Lesen und UPDATE entsteht oder endet, fehlt in der Zahl.
  - (b) danach die Einträge `cycle_access_log` mit `player_id` und `action = 'auto_revoke_deactivated'` lesen, die nach einem vorher genommenen Zeitpunkt entstanden sind. Das hängt an der Uhr von App und Datenbank.
  - Mein Rat: eine Meldung ohne Zahl („Zyklus-Freigaben und VBG-Freigabe sind beendet“). Wird eine genaue Zahl gebraucht, ginge das nur mit einer eigenen RPC, und die steht nicht im Plan.
- Heutige Erfolgsmeldungen: `toggleActive` und `setPlayerActiveAsAT` geben kein `erfolg` mit, Meldung `""`. `setPhysioActiveAsAT` meldet „Deaktiviert.“.

Evidence:
- **Zählabfrage lokal vor 0172** (Demo-Daten): zyklus_freigaben 0 / 12, vbg_freigaben 0 / 0, konten_mit_freigabe 0 / 6, protokoll 0. Die lokale Datenbank hat kein deaktiviertes Konto mit Freigabe.
- **Probe Bestand** (vor 0172, zurückgerollt): Alina Krause (3 Freigaben) und Nele Hartmann (1) deaktiviert, beide plus Anna Frei (aktiv) mit VBG-Freigabe.
  - Zählabfrage vorher: 4 / 8, 2 / 1, 2 / 4, 0.
  - Nach 0172: 0 / 8, 0 / 1, 0 / 4, 4. Vier Einträge mit genau den gelöschten (`player_id`, `staff_id`, `category`). VBG aus und Zeitpunkt leer bei den beiden, Anna Frei unverändert t.
  - Zweiter Lauf in derselben Transaktion: `INSERT 0 0`, `UPDATE 0`, unverändert.
  - Nebenbefund: Innerhalb einer Transaktion, die schon Protokollzeilen geschrieben hat, verweigert ALTER TABLE auf `cycle_access_log` („pending trigger events“, aufgeschobene Schlüssel aus 0167). Für einen echten zweiten Lauf (neue Transaktion) spielt das keine Rolle; in der Probe steht deshalb `set constraints all immediate`.
- **0172 lokal mit COMMIT:** zweimal ohne Fehler, dazu einmal die Fassung mit Vorprüfung. Schlussmeldung „… insgesamt: 0“. Prüfabfrage 0172-C: t, t, f, t, 0, 0, 0.
- **HTTP-Probe** (`scratch/probe-http.mjs`, `scripts/stack-env.sh`, Wegwerfkonto, danach gelöscht): `OK – 26 Proben`.
  - toggleActive: deaktiviert → ok, Profil inaktiv, gesperrt, 3 → 0 Freigaben, 3 Einträge, VBG aus. Reaktiviert → ok, nichts zurück, kein weiterer Eintrag.
  - Name, Verletzungsstatus, active von true auf true, Mannschaft (gleich): Freigaben bleiben.
  - setPlayerActiveAsAT: gleich.
  - false auf false: nichts.
  - Scheitern: siehe Interface.
  - Freigaben aller anderen Konten unverändert (Zahl und md5 der Kennungen). Probe-Prüfregel entfernt, Auslöser eingeschaltet.
- **Reihenfolge-Probe** (`scratch/probe-reihenfolge.mjs`, alles zurückgerollt), 8 von 8 ok:
  - ohne 0133: 0172 bricht ab;
  - Rückweg zweimal: weg, danach endet nichts mehr;
  - Rückweg, dann 0172: wirkt wieder;
  - 0167 nach 0172 bricht ab („Funktionen schreiben in cycle_access_log: cycle_freigaben_deaktiviert()“);
  - Rückweg, dann 0167: läuft durch;
  - 0133 nach 0172 ohne Eintrag: Deaktivieren scheitert danach an `cycle_access_log_action_check`;
  - 0133 mit Eintrag: bricht ab;
  - Ausweg 0172 noch einmal: wirkt wieder.
- **Gegenproben an Abschnitt 15** (Erwartung vorher festgehalten in `scratch/erwartung-mutanten.md`, Läufe mit `scratch/mutanten-lauf.mjs`). Jede Mutante endet mit Exitcode 1, vor Abschnitt 15 jeweils 1206 Proben, 0 rot:
  - M1 ohne Auslöser: K1, B1, B2, B3, B5, B6, B7 rot, wie erwartet.
  - M2 feuert bei jeder Änderung: K1, B4, B5 rot, wie erwartet.
  - M3 löscht alle Freigaben: B1, B2, B3, B5 rot wie erwartet, **dazu B7**. Ursache: Meine Mutante ließ auch die Fehlerhülle weg, und B7 prüft den Satz. Das liegt an der Mutante, nicht an der Probe. Es zeigt nebenbei, dass B7 eine fehlende Hülle fängt.
  - M4 schluckt Fehler: nur B7 rot, wie erwartet.
  - M5 auch false auf false: K1, B5 rot, wie erwartet.
  - M6 authenticated darf ausführen: nur K3 rot, wie erwartet. Der Direktaufruf bleibt abgewehrt, weil Postgres Trigger-Funktionen nie direkt ruft.
- **Pflichtprüfungen am Ende, nacheinander:**
  - `node scripts/check.mjs migrations`: erst ROT (EXEMPT fehlte), nach dem Eintrag GRÜN. Direkt danach `node scripts/test-migrations.mjs`: „OK – 536 Pruefungen gruen (171 Migrationen)“.
  - `scripts/stack-env.sh node scripts/sicherheit/angriffe.mjs`: „OK – 1230 Proben“, Exitcode 0. Das ist der Stand mit 0172 eingespielt, Abschnitt 15 eingeschlossen. Einen Lauf ohne Abschnitt 15 habe ich nicht gemacht, die Zahl davor ist also nicht gemessen. Die Angabe „1206 Proben vor Abschnitt 15“ aus dem Mutantenlauf zählt nur Zeilen, die mit geht/abgewehrt/!!! beginnen.
  - `scripts/stack-env.sh node scripts/datenschutz/pruefe.mjs`: Exitcode 0, „Q0.4 Fingerabdruck gleich – alle Konstruktionen zurueckgerollt“. Die Zeilen Q2.1/Q2.2 („nicht deklariert“) standen schon vorher so da, 0172 berührt sie nicht.
- Nicht gelaufen: `tsc`/`next build` außerhalb von `check.mjs migrations`, das volle `check.mjs`, Gerät. Die echte Datenbank habe ich nicht berührt.

Questions raised:
- An den Lead, zur Entscheidung (siehe Why): Protokollwert `auto_revoke_deactivated` statt `auto_revoke`, und damit 0172 fest nach 0133 (Schritt 4, nach dem Code) statt „frei“. Der Plan sagt „0172 und Code sind unabhängig voneinander einspielbar“. Das gilt weiter für den Code, aber nicht für 0133.
- Für backend/frontend: Die Erfolgsmeldung „Freigaben beendet“ stimmt erst, wenn 0172 eingespielt ist. Im Fahrplan sind das wenige Minuten zwischen Schritt 3 und Schritt 4, und der einmalige Teil holt sie nach.
- Datenschutz, außerhalb meines Auftrags, festgehalten:
  - (1) Freigaben **an** ein deaktiviertes Betreuerkonto bleiben stehen und wirken nach dessen Reaktivierung wieder. HG hat nur die Athletin entschieden.
  - (2) Eine Freigabe, die der Dienstzugang einem schon deaktivierten Konto neu anlegt, beendet 0172 nicht (kein Übergang; Probe B5). Die App bietet das nicht an, denn die Athletin ist gesperrt.
  - Vorschlag: beides als Befund-Bead, Klasse h, außer HG sieht (1) als Lücke.
- Für docs: `docs/datenschutz/gesundheitsdaten.md` braucht den neuen Protokollwert. ARCHITEKTUR-Zeile, Vorschlag: „**Was endet, wenn ein Konto deaktiviert wird?** 0172: Auslöser `cycle_freigaben_deaktiviert` auf `profiles` löscht die Zyklus-Freigaben der Person, protokolliert `auto_revoke_deactivated`, setzt `vbg_export_ok` false; Reaktivieren gibt nichts zurück. Zurücknehmen durch die Athletin selbst: `lib/cycle/zuruecknehmen`.“

Blockers: none

Blocked tool calls:
- Read `scripts/sicherheit/angriffe.mjs` (Zeilen 1–280) → Ausgabe enthielt einen Zugangswert (Verbindungs-URL mit Passwort, die lokale Stack-URL in Zeile 21; secret guard Hinweis) → nicht wiederholt, danach nur noch Bereiche ohne diese Zeile gelesen.
- Drei Edit-Aufrufe auf `scripts/sicherheit/angriffe.mjs` (Abschnitt 15 einfügen, Direktaufruf-Probe, Selbstdeaktivierung) → secret guard meldete nach jedem, die Ausgabe enthalte einen Zugangswert (Verbindungs-URL mit Passwort) → nicht wiederholt, nichts davon verwendet. Meine Änderungen berühren diese Zeile nicht.
- Sonst nichts abgelehnt.
- Liegengelassen außerhalb des Worktrees: zwei von mir angelegte tsc-Ausgabeordner `$TMPDIR/ath-yrj-aktiv-*` (kompiliertes `aktivSchalten`, aus `probe-http.mjs`). Meine SQL-Kopien in `/tmp` des Datenbank-Containers sind gelöscht. Im Worktree nichts außer den genannten Dateien.

## Storage report — ath-yrj (Durchgang 2)

Did:
- `supabase/migrations/0172_freigaben_enden_beim_deaktivieren.sql` (dieselbe Datei, keine 0173; HG 30.12.2026):
  - Auslöser-Funktion `cycle_freigaben_deaktiviert()`: Sie löscht jetzt `cycle_access_grants` mit `player_id = NEW.id or staff_id = NEW.id`, in **einem** delete. Je gelöschter Zeile schreibt sie einen Eintrag aus dessen `returning`: `player_id` (Athletin), `staff_id` (Betreuer), `category`, `action = 'auto_revoke_deactivated'`. Die Form ist in beiden Richtungen gleich.
  - VBG-Teil unverändert: nur `cycle_settings` der Person selbst (`player_id = NEW.id`). Die Athletinnen eines deaktivierten Betreuers behalten ihre VBG-Freigabe.
  - Auslöser, Bedingung, Rechte, Fehlerhülle und Vorprüfung auf 0133: unverändert.
  - Einmaliger Teil: ein delete mit `exists (… p.active = false and (p.id = g.player_id or p.id = g.staff_id))`, protokolliert aus `returning`. Der VBG-Teil ist unverändert.
  - Selbstprüfung: neue Zeile „Zyklus-Freigaben an deaktivierte Betreuerkonten stehen noch“ neben der Zeile für Athletinnen. Die Schlussmeldung nennt beide Richtungen.
  - Kopf:
    - neuer Abschnitt „DIE ANDERE RICHTUNG“;
    - `setPhysioActiveAsAT` ist jetzt wirksam (Freigaben AN die Physio enden);
    - Regel und Protokollform für beide Richtungen;
    - neue Zählabfrage.
  - Grenzen: Die Grenze „Freigaben an ein deaktiviertes Betreuerkonto bleiben“ ist gestrichen. Neu sind zwei:
    - eine Freigabe, die nach dem Deaktivieren neu entsteht (siehe Questions raised);
    - die Einträge der Betreuerseite stehen im Protokoll der aktiven Athletin.
- `supabase/rueckweg/0172_rueckweg.sql`: Nur der Text ist neu (beide Richtungen, „beendete Freigaben auch an Betreuer kommen nicht zurück“), die Anweisungen sind gleich.
- `scripts/sicherheit/angriffe.mjs` Abschnitt 15:
  - zweiter Betreuer S2 (Physio, mit Zuordnung);
  - Aufbau: P→S detail, P→S contraceptive, P→S2 detail, Q→S detail, Q→S2 contraceptive; VBG P und Q;
  - Zählung mit 14 Feldern: von P, von Q, an S, an S2, Protokoll mit P, mit Q, mit S, doppelt protokollierte Freigaben, VBG P, VBG-Zeit P leer, VBG Q, active P, active S, Fehler;
  - die 7 Erwartungen der Athletin-Proben auf den neuen Aufbau umgerechnet;
  - **7 neue Proben C1–C7** für die Betreuerseite:
    - C1 S deaktiviert durch den Dienstschlüssel: genau die 3 Freigaben an S enden, die an S2 bleiben, VBG von P und Q bleibt;
    - C2 dasselbe als postgres;
    - C3 Reaktivieren gibt nichts zurück;
    - C4 S false auf false: Freigaben, die danach neu gegeben werden, bleiben (benannte Grenze);
    - C5 Physio S2 deaktiviert: nur die an S2 enden;
    - C6 P und S in einer Anweisung: jede Freigabe einmal beendet und einmal protokolliert;
    - C7 der Auslöser wirft beim Betreuer: S bleibt aktiv, alles steht.
  - Die Datei-Änderungen liefen über ein Ersetzungsskript (`scratch/edit-angriffe2.mjs`, 9 eindeutige Ersetzungen) statt über Edit, siehe Blocked tool calls.
- `docs/grosses-update.md`:
  - Zeile 0172 in 2.1 und in der Rückweg-Tabelle 2.6;
  - Abschnitt „## 0172“: Einleitung, 0172-A (neue Abfrage, Lesehilfe, lokale Zahlen), 0172-B (neue Schlussmeldung, neuer Punkt „abgebrochen mit Zahl → an mich“), 0172-C (zwei getrennte Spalten für Athletinnen und Betreuer, neue Spalte `betreuerseite`), Rückweg.
  - Summen und Schritt 1 (Zeile `'0172'`) nicht angefasst, siehe Questions raised.
- Lokal eingespielt: die neue Fassung zweimal per psql im Container (stdin, `scratch/psql2.mjs`), jeweils mit COMMIT. Wie in Durchgang 1 nicht in `schema_migrations` vermerkt. Kein `db reset`.

Why:
- **Ein delete mit `or`** statt zwei Löschungen: Eine Zeile, die beide Seiten trifft, kommt einmal aus `returning` und wird einmal protokolliert. Gemessen:
  - Im einmaligen Teil macht ein Join (`delete … using profiles`) das genauso (Messung E2).
  - Doppelt würde es erst, wenn man je Seite getrennt protokolliert (Gegenprobe E3).
  - Im Auslöser laufen zwei Konten einer Anweisung nacheinander; der zweite findet die Zeile nicht mehr (C6).
- **Protokollform gleich in beiden Richtungen**: Die App kennt nur das Zurücknehmen durch die Athletin (`player_id` Athletin, `staff_id` Betreuer). Der Wert `auto_revoke_deactivated` sagt, dass es automatisch war; welches Konto deaktiviert wurde, steht in `profiles`.
- **VBG nur die eigene**: so in der Anweisung. Die VBG-Freigabe ist eine Erklärung der Athletin zum Export ihres Ampelstatus und hängt an keinem Betreuer. M9 zeigt, dass die Proben ein Mitlöschen fangen.
- **Zählabfrage mit CTE `f`**: Alle fünf Freigabe-Zeilen zählen über denselben Join, also über dieselbe Menge wie der einmalige Teil. `davon_athletin_aktiv_betreuer_deaktiviert` ist die Zahl, die HG verlangt hat: Freigaben aktiver Athletinnen, die enden.

Interface:
- Keine neue Tabelle, Spalte, Funktion oder Recht. Auslöser `cycle_freigaben_deaktiviert` auf `public.profiles` wie in Durchgang 1.
- Verhalten neu: Deaktivieren eines **Betreuerkontos** (jede Rolle über `toggleActive`; Physio über `setPhysioActiveAsAT`) löscht alle `cycle_access_grants` mit `staff_id` = dieses Konto. Je Zeile entsteht ein `cycle_access_log`-Eintrag (`player_id` Athletin, `staff_id` Betreuer, `action 'auto_revoke_deactivated'`). `cycle_settings` der Athletinnen bleibt.
- Für backend/frontend: Die Meldung nach dem Deaktivieren eines Betreuer- oder Physio-Kontos kann jetzt sagen, dass die Zyklus-Freigaben **an** dieses Konto beendet sind. Heute sagt `setPhysioActiveAsAT` „Deaktiviert.“. Das Fehlerverhalten ist dasselbe wie in Durchgang 1 (gleiche Hülle, gleicher Anfang der Meldung, SQLSTATE der Ursache); für die Betreuerseite gemessen in der DB (C7), nicht über HTTP.

Evidence:
- **Zählabfrage lokal vor dem Einspielen dieser Fassung** (Durchgang 1 stand schon; 3 Demo-Freigaben, kein deaktiviertes Konto): `0 / 3`, fünfmal 0, `vbg_freigaben 0 / 0`, Protokoll 0. Die lokale Demo-Datenbank hat heute 3 Freigaben, nicht 12 wie in Durchgang 1; jemand hat sie dazwischen neu aufgesetzt (Vermutung, Ursache nicht geprüft).
- **Bestandsprobe** (`scratch/probe-bestand2.mjs`, Erwartung vorher in `scratch/erwartung-bestand-2.md`; Probekonten, zurückgerollt, Deaktivieren ohne Auslöser per `session_replication_role = replica`):
  - Aufbau: P und Athletiktrainer S deaktiviert; Freigaben P→S, P→Physio, Q→S zweimal, Q→Physio, R→Physio; VBG P, Q, R.
  - Heile Fassung **20 von 20 ok**:
    - vorher 4/5, 2, 2, 1, 1, 1, 1/2, 0;
    - nachher 0/5, fünfmal 0, 0/2, 4;
    - Protokoll genau `P>S detail, P>Physio detail, Q>S contraceptive, Q>S detail`, je ×1 (P→S einmal, obwohl beide Seiten deaktiviert);
    - VBG: P false mit leerem Zeitpunkt, Q und R true;
    - zweiter Lauf in derselben Transaktion: Zählung und Protokoll unverändert.
  - E1 (einmaliger Teil nur Athletin-Seite): Die Selbstprüfung bricht ab mit „2 Zyklus-Freigaben an deaktivierte Betreuerkonten stehen noch“, psql-Exitcode 3.
  - E1b (dasselbe, Selbstprüfung aus): **6 rot**. Werden_beendet 2 statt 0; die Zeilen für aktive Athletinnen und deaktivierte Betreuer je 1 bzw. 2 statt 0; Protokoll 2 statt 4.
  - E3 (je Seite getrennt protokolliert): Die Selbstprüfung bleibt grün, die Probe hat **2 rot**: Protokoll 5 statt 4, `P>S detail x2`.
  - E2 (Join statt exists, nur gemessen): 20 von 20 ok. Daraufhin habe ich den Kommentar im einmaligen Teil berichtigt; er deutete an, ein Join protokolliere doppelt.
- **Zweimal eingespielt** mit COMMIT: beide Läufe `INSERT 0 0`, `UPDATE 0`, Schlussmeldung „… insgesamt: 0“. Danach ist der Rumpf live: `position('g.staff_id = new.id' in prosrc) > 0` = t.
- **0172-C lokal danach**: t, t, f, t, 0, 0, 0, 0, t. Die Zählabfrage danach ist unverändert.
- **Kopf und Fahrplan**: Die Zählabfrage im Kopf und der Block `0172-a` sind gleich (`scratch/abfragen2.mjs`, Leerraum normalisiert, je 43 Zeilen). Vor dem Nachziehen des Fahrplans war der Vergleich rot.
- **`scripts/stack-env.sh node scripts/sicherheit/angriffe.mjs`** (über `scratch/lauf-heil2.mjs`): Exitcode 0, „OK – 1237 Proben“, 0 rot. Das sind 1230 aus Durchgang 1 plus 7 neue; alle 20 Zeilen von Abschnitt 15 sind „geht“ oder „abgewehrt“.
- **Gegenproben an Abschnitt 15** (Erwartung vorher in `scratch/erwartung-mutanten-2.md`, nacheinander mit `scratch/mutanten-lauf2.mjs`). Jede endet mit Exitcode 1; vor Abschnitt 15 jeweils 1206 Proben, 0 rot. Rot war genau das Erwartete:
  - M1 ohne Auslöser: K1, B1–B3, B5–B7, C1–C7 (14).
  - M2 feuert bei jeder Änderung: K1, B4, B5, C4 (4).
  - M5 auch false auf false: K1, B5, C4 (3).
  - M6 authenticated darf ausführen: K3 (1).
  - M3 löscht alle Freigaben und VBG: B1–B3, B5, C1–C6 (10).
  - M4 schluckt Fehler: B7, C7 (2).
  - **M7 nur Athletin-Seite (Fassung Durchgang 1): C1–C7 (7)**.
  - **M8 löscht auch die anderen Freigaben der Athletinnen eines Betreuers: C1–C6 (6)**.
  - **M9 setzt auch die VBG der Athletinnen eines Betreuers aus: C1–C6 (6)**.
  - Die rote Probe habe ich jeweils an ihrer Zeile gelesen, nicht nur am Exitcode. Beispiel M7 bei C6: Zählung `0|2|1|1|3|0|2|0|…` statt `0|1|0|1|3|1|3|0|…`, also blieb Q→S stehen.
- **`node scripts/check.mjs migrations`**: „GRUEN – tsc und 1 Testskripte“. Direkt danach `node scripts/test-migrations.mjs`: „OK – 536 Pruefungen gruen (171 Migrationen)“.
- **`scripts/stack-env.sh node scripts/datenschutz/pruefe.mjs`**: Exitcode 0, „Q0.4 Fingerabdruck gleich – alle Konstruktionen zurueckgerollt“. Die Zeilen Q2.1/Q2.2 standen schon in Durchgang 1 so da.
- Nicht wiederholt, weil unverändert durch diesen Durchgang:
  - die Reihenfolge-Probe aus Durchgang 1 (0133/0167/Rückweg; Prüfregel, Vorprüfung und Rückweg-Anweisungen sind gleich geblieben);
  - die HTTP-Probe der App-Aktionen (auch nicht für die Betreuerseite).
- Nicht gelaufen: das volle `check.mjs`, `next build`, Gerät. Die echte Datenbank habe ich nicht berührt.

Questions raised:
- **Lücke, an den Lead, Befund-Vorschlag:** Eine **aktive** Athletin kann einem **schon deaktivierten** Betreuerkonto neu freigeben.
  - Ursache: `getEligibleCycleStaff` (`src/lib/cycleFlagsServer.ts:23–53`) wählt nach `staff_teams`/`team_id` und Rolle, nicht nach `active`. `setCycleAccess` prüft nur gegen diese Liste.
  - Folge: 0172 beendet diese Freigabe nicht (kein Übergang; Probe C4 hält das als Grenze fest). Sie wirkt nach dem Reaktivieren, und genau das hat HG für Freigaben an Betreuer ausgeschlossen.
  - Nachgesehen habe ich nur, dass die Liste nicht nach `active` filtert, nicht, ob die Seite deaktivierte Betreuer anzeigt.
  - Vorschlag: Klasse a, wenn die Seite sie zeigt. Behebung durch backend: `.eq("active", true)` in `getEligibleCycleStaff`. Eine Datenbankregel bräuchte eine Prüfung im Einfügeweg (`cycle_grants_player`, `for all`); das wäre eine neue Migration und ist hier nicht gebaut.
- An backend/frontend: Die Meldung beim Deaktivieren eines Betreuer-/Physio-Kontos kann die beendeten Freigaben **an** dieses Konto nennen (siehe Interface). Ob und wie, entscheidet der Plan.
- An den Lead, klein:
  - Schritt 1 des Fahrplans (Zeile `'0172'`) erkennt die Fassung nicht. Er fragt nur Auslöser und Prüfregel ab, also wäre auch die Fassung aus Durchgang 1 „da“. Sie war nie in der echten Datenbank, darum habe ich die Zeile nicht angefasst.
  - Wer es eindeutig will: `and position('g.staff_id = new.id' in (select prosrc from pg_proc where oid = to_regprocedure('public.cycle_freigaben_deaktiviert()'))) > 0` ergänzen. 0172-C hat dafür jetzt die Spalte `betreuerseite`.
- Für docs:
  - `docs/datenschutz/gesundheitsdaten.md`: Protokollwert `auto_revoke_deactivated` in beiden Richtungen.
  - ARCHITEKTUR-Zeile, Vorschlag aus Durchgang 1 angepasst: „**Was endet, wenn ein Konto deaktiviert wird?** 0172: Auslöser `cycle_freigaben_deaktiviert` auf `profiles` löscht die Zyklus-Freigaben der Person als Athletin und die an sie als Betreuer, protokolliert je Freigabe `auto_revoke_deactivated`, setzt ihre eigene `vbg_export_ok` false; Reaktivieren gibt nichts zurück.“
  - Die Summen im Fahrplan wie verlangt nicht angefasst.

Blockers: none

Blocked tool calls:
- Edit auf `scripts/sicherheit/angriffe.mjs` (zwei Aufrufe: Kopfkommentar von Abschnitt 15, Zeile mit den Probekonten) → der secret guard meldete nach jedem, die Ausgabe enthalte einen Zugangswert (Verbindungs-URL mit Passwort; die lokale Stack-URL in Zeile 21 der Datei) → nicht wiederholt, nichts davon verwendet. Die übrigen Änderungen an der Datei liefen über `scratch/edit-angriffe2.mjs`, das die Datei liest und schreibt, ohne sie auszugeben. Meine Änderungen berühren Zeile 21 nicht.
- Sonst nichts abgelehnt.
- Liegengelassen:
  - im Worktree nur die vier geänderten Dateien;
  - in scratch die neuen Dateien von Durchgang 2: `psql2.mjs`, `abfragen2.mjs`, `zaehl-0172-v2.sql`, `pruef-0172-c-v2.sql`, `probe-bestand2.mjs`, `erwartung-bestand-2.md`, `erwartung-mutanten-2.md`, `p2-m3…p2-m9` (5 Dateien), `mutanten-lauf2.mjs`, `lauf-heil2.mjs`, `edit-angriffe2.mjs`;
  - keine Dateien im Datenbank-Container. Alle Probe-Transaktionen sind zurückgerollt; es läuft nichts mehr.

## Storage report — ath-yrj (Durchgang 3)

Did:
- **F9**, `scripts/sicherheit/angriffe.mjs`, Abschnitt 15:
  - Neue Abfrage `liste`. Sie gibt die Protokolleinträge `auto_revoke_deactivated` der Probekonten Zeile für Zeile aus, als sortierte Liste `Athletin>Betreuer Kategorie`. Die Kurznamen sind P, Q, S und S2, sortiert wird mit `collate "C"`.
  - `lauf` heißt jetzt `laufMitListe` und gibt Zählung und Liste zurück. `lauf` ist eine kurze Hülle, die nur die Zählung liefert, darum bleiben alle anderen Proben gleich.
  - B1 und C1 haben je eine **eigene neue Probezeile** „… Protokoll Zeile fuer Zeile“:
    - B1 erwartet `P>S contraceptive,P>S detail,P>S2 detail`;
    - C1 erwartet `P>S contraceptive,P>S detail,Q>S detail`.
  - Der Kopf von B und C nennt die neue Probe.
  - Die Datei habe ich über `scratch/edit-angriffe3.mjs` geändert: 6 Ersetzungen, jede musste genau einmal passen. Das Skript gibt die Datei nicht aus (Zeile 21). Zeile 21 habe ich nicht angefasst.
- **F10**: Der Kommentar in Abschnitt 15 verweist jetzt auf `../athlenergy-records/hg/reporting/evidence/ath-yrj/` statt auf `erwartung-mutanten.md` in scratch.
- **F8**, `scripts/test-aktiv-schalten.mjs` (Datei von backend, vom Lead für diesen Durchgang zugewiesen):
  - Neuer Fall „toggleActive Rolle lesen wirft: deaktiviert, gesperrt, Satz beide Seiten“. Die Attrappe wirft dabei bei `profiles:select` (`"wurf"`). Erwartet werden: Erfolg mit `BEIDE_DANACH` und `hinweis`, das Profil inaktiv und genau `sperre:gesperrt`.
  - Neue Gegenprobe G15 „toggleActive ohne try/catch um das Lesen der Rolle“. Sie entfernt den try/catch aus dem echten Text von `src/app/admin/players/actions.ts` und verlangt Rot an diesem Fall.
- **F3, F4, F5**, `docs/grosses-update.md`:
  - Schritt 4 (2.5), Zeile 0172 (F3): Zwischen Schritt 3 und 0172 niemanden deaktivieren, auch wenn 0133 stockt, dann bis 0172. Muss doch jemand gesperrt werden, geht das: Die Anmeldung ist sofort gesperrt, und die Freigaben beendet 0172 später einmalig.
  - Abschnitt „0172“, Absatz Reihenfolge (F3): dasselbe ausführlicher. Es gilt auch über Stunden oder Tage, und bis 0172 sehen Betreuer die Zyklusdaten einer deaktivierten Athletin weiter.
  - 0172-A, neuer Punkt (F5): Was 0172 beendet, ist endgültig, auch der Rückweg bringt es nicht zurück. Die App sagt den betroffenen Athletinnen nichts, weder den aktiven mit deaktiviertem Betreuerkonto noch den deaktivierten. Nach dem Reaktivieren gibt die Athletin selbst neu frei.
  - 0172-B (F4):
    - neuer erster Punkt: 0172-A direkt vorher laufen lassen;
    - neuer Punkt „N weicht von `werden_beendet` ab“: Ursache ist eine Änderung zwischen A und B. Dann weiter mit 0172-C. Stehen dort die drei Zählspalten auf 0, ist alles beendet, und beide Zahlen gehen an mich. Sonst geht die Ausgabe an mich.
  - 0172-C: „`protokoll` = N aus 0172-B (und damit `werden_beendet` aus 0172-A, wenn dazwischen nichts geändert wurde)“, sonst unverändert. Diese Änderung gehört zu F4: Mit dem neuen Punkt in 0172-B wäre die alte Erwartung dort falsch gewesen.
  - SQL-Blöcke und Summen habe ich nicht angefasst.
- Migration 0172, Rückweg und alle anderen Dateien: unverändert. Am lokalen Stack ist nichts eingespielt und nichts dauerhaft geändert.

Why:
- F9: Die Zählung je P, Q, S und „doppelt“ ist blind für vertauschte Kategorien. Das habe ich vor der Änderung gemessen, nicht nur begründet: Die Gegenprobe p3-m10 blieb ganz grün (Exitcode 0, „OK – 1237 Proben“). Die Liste vergleicht jede Zeile mit Athletin, Betreuer und Kategorie. Als eigene Probezeile zeigt sie im Lauf, welche Prüfung rot wird, und vermischt sich nicht mit der Zählung.
- `collate "C"`: Die Reihenfolge darf nicht von der Sortierregel der Datenbank abhängen. In C steht das Leerzeichen vor der `2`, daher steht `P>S …` vor `P>S2 …`.
- F8: Ohne try/catch bricht ein Wurf beim Lesen der Rolle `toggleActive` ab, bevor `aktivSchalten` die Sperre setzt (gelesen in `actions.ts:383-391`). Der neue Fall prüft deshalb auch die Sperre und nicht nur den Satz.

Interface:
- Keine Änderung an Schema, Rechten, Funktionen oder Code unter `src/`.
- `angriffe.mjs` hat jetzt 1239 Proben statt 1237, Abschnitt 15 hat 22 Zeilen statt 20.
- `test-aktiv-schalten.mjs` hat jetzt 120 Prüfungen statt 117 (1 neuer Fall, 2 für G15).

Evidence:
- **Erwartung vor der Messung**: `scratch/erwartung-mutanten-3.md`. **Ergebnisse**: `scratch/ergebnis-mutanten-3.md`.
- **Vor der Änderung**, angriffe.mjs wie in 0e68054, mit `scratch/mutanten-lauf3.mjs`:
  - p3-m10 (Kategorien vertauscht): Exitcode 0, alle 20 Zeilen von Abschnitt 15 geht/abgewehrt, „OK – 1237 Proben“. Die Mutante überlebt, damit ist F9 bestätigt.
  - p3-m11 (feste Kategorie `detail`): Exitcode 1, „10 von 1237“. Rot sind B1, B2, B3, B5, B6, C1, C2, C3, C4 und C6, jeweils mit Feld „doppelt“ 1 statt 0.
- **Nach der Änderung**:
  - Heil (`scratch/lauf-heil2.mjs`): Exitcode 0, 0 rot, „OK – 1239 Proben“, beide neuen Zeilen „geht“.
  - p3-m10: Exitcode 1, „2 von 1239“. Rot sind **genau die beiden neuen Zeilen-Proben**, gelesen an der Zeile: B1 `Protokoll P>S contraceptive,P>S detail,P>S2 contraceptive`, C1 `Protokoll P>S contraceptive,P>S detail,Q>S contraceptive`.
  - p3-m11: Exitcode 1, „12 von 1239“. Rot sind die 10 von vorher und die beiden Zeilen-Proben: B1 `P>S detail,P>S detail,P>S2 detail`, C1 `P>S detail,P>S detail,Q>S detail`.
  - Vor Abschnitt 15 jeweils 1206 Proben, 0 rot. Alles traf ein wie vorher festgelegt.
  - Zum Schluss lief `scripts/stack-env.sh node scripts/sicherheit/angriffe.mjs` noch einmal direkt: 0 Zeilen „FALSCH“, Schlusszeile „OK – 1239 Proben“. Die Mutanten-Läufe haben also nichts hinterlassen; jede Probe läuft in `begin … rollback`.
- **F8**: `ZEIGE=1 node scripts/test-aktiv-schalten.mjs` ergab „OK – 120 Pruefungen gruen“. Die Zeile von G15 lautet: „rot: toggleActive Rolle lesen wirft: deaktiviert, gesperrt, Satz beide Seiten“, das ist **die einzige** rote Prüfung von G15. G1, G2, G4 und G7 werden jetzt zusätzlich an diesem Fall rot; das sind Gegenproben auf den Satz, und es ist folgerichtig.
- `npx tsc --noEmit`: keine Ausgabe, Exitcode 0.
- `node scripts/check.mjs aktiv`: „GRUEN – tsc und 1 Testskripte (12.7 s)“.
- `node scripts/check.mjs migrations`: „GRUEN – tsc und 1 Testskripte (12.9 s)“. test-migrations liest `grosses-update.md`.
- `node scripts/check.mjs zugang-gesperrt`: „GRUEN – tsc und 1 Testskripte (7.1 s)“. Das zweite Testskript, das `grosses-update.md` liest.
- `node scripts/check.mjs -q` (voll, nicht verlangt): „GRUEN – tsc und 150 Testskripte (845.9 s)“, Exitcode 0.
- Kein `db reset` und nichts eingespielt.
- Nicht gelaufen: `next build`, Gerät, `datenschutz/pruefe.mjs`. Rechte und Schema sind unverändert, deshalb gibt es keine neue Rechteprobe.
- Was die Doku-Sätze behaupten, habe ich so geprüft:
  - „Anmeldung sofort gesperrt“: der Test zeigt `sperre:gesperrt` beim Deaktivieren.
  - „Betreuer sehen die Zyklusdaten einer deaktivierten Athletin weiter“: gelesen in `cycle_can_see` (0141) und `cycle_staff_zustaendig` (0133). Keine von beiden prüft `active` der Athletin. Das ist eine Aussage über den Code, nicht über die echte Datenbank.

Questions raised: none.

Blockers: none.

Blocked tool calls: none. Kein Aufruf wurde abgelehnt, und keine Ausgabe wurde als Zugangswert gemeldet. `angriffe.mjs` habe ich bewusst nur über das Ersetzungsskript geändert und nur ab Zeile 2140 gelesen, um die Meldung aus Durchgang 2 nicht zu wiederholen.

Leftovers:
- Im Worktree die drei geänderten Dateien: `docs/grosses-update.md`, `scripts/sicherheit/angriffe.mjs`, `scripts/test-aktiv-schalten.mjs`. Nichts ist unversioniert, und es läuft nichts mehr.
- Nichts gelöscht.

Evidenz in scratch (`/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-yrj-freigaben-enden/storage/`), neu in diesem Durchgang:
- `erwartung-mutanten-3.md`: Erwartung, vor der Messung geschrieben
- `ergebnis-mutanten-3.md`: abgelesene Ergebnisse vorher und nachher
- `p3-m10-kategorien-vertauscht.sql`, `p3-m11-kategorie-fest.sql`: die Mutanten
- `mutanten-lauf3.mjs`: der Läufer
- `edit-angriffe3.mjs`: das Ersetzungsskript für angriffe.mjs

Für F10 kommen die Dateien der Durchgänge 1 und 2 dazu (Liste in critical-1 F10). Damit der Verweis in `angriffe.mjs` stimmt, gehören mindestens diese nach `../athlenergy-records/hg/reporting/evidence/ath-yrj/`:
- `erwartung-mutanten.md`, `erwartung-mutanten-2.md`, `erwartung-mutanten-3.md`, `ergebnis-mutanten-3.md`;
- `m1`–`m6`, `p2-m3`…`p2-m9`, `p3-m10`, `p3-m11`;
- `mutanten-lauf*.mjs`, `lauf-heil2.mjs`, `probe-http.mjs`, `probe-bestand2.mjs`, `erwartung-bestand-2.md`, `zaehl-0172-v2.sql`, `pruef-0172-c-v2.sql`.

Vorschlag für den Tracker: keiner neu. F8, F9 und F10 (Verweis) sowie F3 bis F5 sind in diesem Diff behoben.

## Backend report — ath-yrj (Durchgang 1)

Did:
- `src/lib/staff/aktivSchalten.ts`:
  - neu `freigabenBeendetSatz(rolle, wann = "danach")`, **die eine Stelle** für den Satz:
    - `player` → „Zyklus- und VBG-Freigaben sind beendet, falls es welche gab.“
    - jede andere Rolle (AT, Trainer, Physio, Admin) → „Zyklus-Freigaben an dieses Konto sind beendet, falls es welche gab.“
    - Rolle nicht gelesen (`null`/leer) → „Zyklus- und VBG-Freigaben von und an dieses Konto sind beendet, falls es welche gab.“
    - `"vorher"` gibt dieselben drei Sätze als „… enden dabei, falls es welche gibt.“
  - `AktivZugriffe` hat das **Pflichtfeld** `rolle: string | null`. Damit meldet `tsc` jeden Aufrufer, der es vergisst.
  - Nach gelungenem **Deaktivieren**: `{ ok: true, message: [erfolg, Satz].join(" "), hinweis: true }`. Beim **Aktivieren** bleibt es wie vorher: `erfolg ?? ""`, ohne `hinweis`. Bei Misserfolg kommt nie ein Satz.
  - Fall „Profil abgelehnt, Sperre zurückgenommen“ (dahin führt der Fehler von 0172): Das Etikett „Anzeige aktualisieren fehlgeschlagen:“ ist gestrichen. Neu: „Nicht gespeichert. <Meldung der Datenbank>. Die Anmeldung ist wieder wie vorher.“ Mit 0172 heißt das: „Nicht gespeichert. Freigaben nicht beendet, Konto nicht deaktiviert: <Ursache>. Die Anmeldung ist wieder wie vorher.“
  - Kopfkommentar „Was das Deaktivieren sonst noch beendet“.
- `src/app/admin/players/actions.ts` `toggleActive`:
  - liest beim Deaktivieren `profiles.role` (eine Abfrage, nur bei `active = false`);
  - ein Lesefehler oder Wurf ergibt `rolle: null` und deaktiviert trotzdem.
- `src/app/hub/actions.ts`:
  - `setPlayerActiveAsAT`: Die vorhandene Abfrage liest jetzt `team_id, role` und gibt `rolle` weiter. Das ist keine zweite Runde.
  - `setPhysioActiveAsAT`: `rolle: prof.role` (schon gelesen, immer `physio`). Die Meldung lautet jetzt „Deaktiviert. Zyklus-Freigaben an dieses Konto sind beendet, falls es welche gab.“
- `src/components/hub/KaderStatusTable.tsx` (eine Zeile plus Import; Freigabe des Leads für diesen Durchgang). Die Rückfrage lautet jetzt: „Der Athlet wird deaktiviert und verschwindet aus deiner Ansicht. Zyklus- und VBG-Freigaben enden dabei, falls es welche gibt. Ein Admin kann ihn bei Bedarf wieder aktivieren.“ Der Text kommt aus `freigabenBeendetSatz("player", "vorher")`.
- `src/lib/cycleFlagsServer.ts` `getEligibleCycleStaff`: nur in der letzten Abfrage `.eq("active", true)` plus zwei Kommentarzeilen. Sonst ist nichts an der Datei geändert (ath-kks).
- `src/app/training/zyklus/actions.ts`: nur der Kommentar über `eligibleStaffIds`. Er behauptete „dieselbe Regel wie die Datenbank (`cycle_staff_zustaendig`)“. Das stimmt jetzt nicht mehr, siehe Questions raised.
- `src/lib/actionGuard.ts`: Die Doku von `ActionResult.hinweis` nennt den zweiten Gebrauch („Folge, die gelesen werden muss“). Bisher hieß das Feld nur „Nebenschritt gescheitert“.
- `scripts/test-aktiv-schalten.mjs`:
  - Teil A: Die Erwartung „Deaktivieren: Erfolg ist still“ ist bewusst geändert in „Deaktivieren: Satz beide Seiten mit `hinweis`“ (`lauf` gibt `rolle: null`). Sonst ist Teil A unverändert.
  - neu Teil B: die drei **echten** Aktionen gegen eine Attrappe mit Ersatz für Supabase, Auth, Next und `lib/hub`. Geprüft wird:
    - der Satz je Rolle und Aktion als `{ ok, message, hinweis }`;
    - die Bedingung des stillen Hooks (`ok && hinweis && message`);
    - Profil inaktiv und gesperrt;
    - Rolle nicht lesbar → trotzdem deaktiviert, Satz für beide Seiten;
    - Aktivieren ohne Satz und ohne `hinweis`, `toggleActive` liest dabei keine Rolle;
    - 0172 scheitert (Meldung aus storage-1, 23514) → genaue Meldung, Sperre gesetzt und zurückgenommen, Profil aktiv.
  - neu Teil C:
    - `getEligibleCycleStaff` echt: nur aktive AT, Physio und Trainer;
    - `setCycleAccess` echt: Freigeben an ein deaktiviertes Physio-Konto wird abgelehnt, nichts geschrieben; Kontrolle: an ein aktives freigegeben; Zurücknehmen an das deaktivierte Konto geht und ist als `revoke` protokolliert.
  - neu Teil G: 14 Gegenproben aus dem echten Text (Regel, beide Aktionsdateien, `cycleFlagsServer`, Zyklus-Aktionen). Jede verlangt Rot an namentlich genannten Prüfungen. `ZEIGE=1` zeigt die roten.
- `ARCHITEKTUR.md`:
  - neue Zeile „Was endet, wenn ein Konto deaktiviert wird, und was sagt die App dazu?“: 0172 beide Richtungen, nur eigene VBG, Reaktivieren gibt nichts zurück, der Satz, `getEligibleCycleStaff`, Prüfung, Grenzen;
  - die `aktivSchalten`-Zeile nennt `rolle`;
  - die Prüfzeile nennt Teil B und C.

Why:
- **Rolle statt eines Satzes für alle:** `toggleActive` schaltet jede Rolle (die Admin-Liste zeigt Spieler und Betreuer). Ein Satz nur für die Athletin wäre beim Physio falsch („VBG-Freigaben“), einer für beide zu lang. Die Rolle kommt aus `profiles.role` der Zielzeile, nie aus dem Browser. Bei `setPlayerActiveAsAT` aus der vorhandenen Abfrage. Liest die Aktion trotz Kader-Prüfung einen Trainer, bekommt er den Betreuersatz, und der stimmt.
- **`hinweis`:** Der stille Hook zeigt einen Erfolg nur mit `hinweis && message` (`useActionResult.ts:128`). So erscheint der Satz in `PlayersManager`, `KadersettingManager` und `KaderStatusTable` ohne Änderung an den Komponenten, bernsteinfarben, bis jemand × tippt. `PhysioManager` (eigenes `tu`) zeigt jede Meldung, also auch diese, grün; `hinweis` liest er nicht.
- **„falls es welche gab“:** Der Satz muss auch ohne Freigabe stimmen, und eine Zahl kennt die Aktion nicht (storage-1, Interface).
- **Zeitform in der Rückfrage:** Wörtlich „sind beendet“ in einer Frage vor dem Deaktivieren hieße, es sei schon geschehen. Darum zwei Zeitformen aus derselben Funktion, gleicher Inhalt.
- **Meldung bei Fehler:** „Anzeige aktualisieren fehlgeschlagen“ las sich wie „Konto ist aus, nur die Anzeige hängt“. Seit 0168 sperrt `profiles.active` selbst, und es ist nichts geändert. Die kleinste Änderung ist das Etikett zu streichen. Die Meldung der Datenbank bleibt, ebenso der Satz „wieder wie vorher“. Das gilt für jede Ablehnung dieses Schritts, nicht nur für 0172: Dort war das Etikett genauso irreführend, und eine Weiche am Text der Migration wollte ich nicht einbauen.
- **`active`:** Die Spalte ist `boolean not null default true` (`0001_init.sql:18`, so auch zitiert in 0168). `null` kommt also nicht vor. Die Listen der App filtern überall `.eq("active", true)` (rund 50 Stellen, per grep). Die Sperre liest `active === false`. Bei `not null` ist beides dieselbe Menge. Ich habe die Listenform genommen.

`setCycleAccess`, wie es sich verhält (gelesen in `src/app/training/zyklus/actions.ts:66–143`, gemessen in Teil C):
- Freigeben (`on: true`) prüft gegen `getEligibleCycleStaff`. Ein deaktiviertes Konto steht dort nicht mehr, die Antwort ist „Unbekanntes Staff-Mitglied.“, und es wird nichts geschrieben.
- Zurücknehmen (`on: false`) prüft die Liste nicht („ZURUECKNEHMEN immer“, B-02) und geht über `zyklusFreigabeZuruecknehmen`. Die Freigabe ist weg, `revoke` steht im Protokoll.
- Die Zyklus-Seite (`page.tsx:84–96`) zeigt Freigaben an Konten außerhalb der Liste unter „fremde“ (`freigabenAusserhalb`). Eine Freigabe an ein deaktiviertes Konto bleibt also sichtbar und lässt sich zurücknehmen. Das habe ich aus dem Quelltext gelesen; die Seite ist nicht gerendert, weil die Skripte kein JSX kompilieren.

Evidence (nacheinander gelaufen):
- `npx tsc --noEmit`: keine Ausgabe, Exitcode 0.
- `node scripts/check.mjs aktiv` → „GRUEN – tsc und 1 Testskripte (11.3 s)“.
- `node scripts/check.mjs zuruecknehmen` → „GRUEN – tsc und 2 Testskripte (11.0 s)“.
- `node scripts/check.mjs konto` → „GRUEN – tsc und 1 Testskripte (14.5 s)“.
- `node scripts/check.mjs belege` → „GRUEN – tsc und 1 Testskripte (5.1 s)“.
- `node scripts/check.mjs tote-namen` → „GRUEN – tsc und 1 Testskripte (59.2 s)“.
- zusätzlich `node scripts/check.mjs schreibpruefung` (liest alle `*actions*.ts`, drei davon habe ich geändert) → „GRUEN – tsc und 1 Testskripte (7.1 s)“.
- `node scripts/test-aktiv-schalten.mjs` → „OK – 117 Pruefungen gruen“.
- Mit `ZEIGE=1` habe ich die roten Prüfungen jeder Gegenprobe an der Zeile gelesen, nicht am Exitcode:
  - G1 (Deaktivieren still wie vorher) und G2 (Satz ohne `hinweis`): rot an „… Satz mit hinweis“ und „… zeigt der stille Hook“, je in allen vier Fällen, dazu „Rolle nicht lesbar“.
  - G3 (Satz auch beim Aktivieren): rot an den drei „aktiviert: kein Satz, kein hinweis“.
  - G4 (Rolle übersehen): rot an den Betreuer- und unbekannt-Sätzen, „toggleActive Physio“ und „setPhysioActiveAsAT“.
  - G5 (alte Meldung „Anzeige aktualisieren“) und G6 (Satz auch nach Misserfolg): rot an allen vier „0172 scheitert: Meldung“.
  - G7 (unbekannte Rolle bekommt den Betreuersatz): rot an „Satz unbekannt“, „Satz vorher“ und „Rolle nicht lesbar“.
  - G8 (Satz vorher in der Vergangenheit): rot an „Satz vorher“.
  - G9 (`toggleActive` gibt die Rolle nicht weiter): rot an „toggleActive Athletin/Physio“.
  - G10 (Abbruch, wenn die Rolle nicht lesbar ist): rot an „Rolle nicht lesbar“.
  - G11 (`setPlayerActiveAsAT` ohne Rolle) und G12 (`setPhysioActiveAsAT` ohne Rolle): rot je an ihrem Fall.
  - G13 (Liste ohne `active`, der Stand vor diesem Durchgang): rot an „getEligibleCycleStaff: nur aktive Betreuer“, „an deaktiviertes Konto: abgelehnt“ und „nichts geschrieben“.
  - G14 (Zurücknehmen nur an zuständige Betreuer): rot an beiden Zurücknehmen-Prüfungen.
- Mitgelaufene Kontrollen: Der Rechteweg von `setPhysioActiveAsAT` (Verein, Mannschaft) läuft in der Attrappe durch, sonst wären die Physio-Fälle rot. „Freigeben an aktives Konto“ ist grün, die Liste lehnt also nicht alles ab.
- Aufrufer, mechanisch gesucht:
  - `aktivSchalten`: 3 Aufrufer, alle mit `rolle`; `tsc` verlangt das Feld.
  - Die drei Aktionen werden aufgerufen von `PlayersManager` (still), `KadersettingManager` (still), `KaderStatusTable` (still) und `PhysioManager` (`tu`, zeigt jede Meldung).
  - `getEligibleCycleStaff`: `training/zyklus/page.tsx` und `setCycleAccess`.
  - „Anzeige aktualisieren“ kommt sonst in `src`, `scripts`, `docs` und `ARCHITEKTUR.md` nicht vor.
- Nicht gelaufen: das volle `check.mjs` (laut Auftrag), `next build`, Gerät. Der Hook selbst ist nicht gelaufen: geprüft ist seine Bedingung, nicht das Bild (Gerät Schritt 1). Die echte Datenbank habe ich nicht berührt.

Questions raised:
- **Datenschutz, Lücke in der Datenbank (Befund-Vorschlag, Klasse b oder h, Entscheidung beim Lead/HG):**
  - `cycle_staff_zustaendig` (0141), die Einfügeregel für `cycle_access_grants`, prüft `active` nicht.
  - Folge: Eine aktive Athletin kann über die Schnittstelle direkt (ohne die App) einem schon deaktivierten Konto freigeben. 0172 beendet das nicht, und die Freigabe wirkt nach dem Reaktivieren.
  - Die App bietet das seit diesem Durchgang nicht mehr an. App und Datenbank geben damit **zwei Antworten** auf „an wen darf sie freigeben“; der Kommentar in `zyklus/actions.ts` sagt das jetzt.
  - Behebung wäre eine Migration (storage): `and pr.active` in `cycle_staff_zustaendig`.
  - Erreichen kann es nur die Athletin selbst, mit ihren eigenen Daten und mit Absicht.
- **Zeitfenster:** Der Satz „… sind beendet“ stimmt erst mit 0172. Wird der Code vor 0172 eingespielt (Fahrplan Schritt 3 vor Schritt 4, wenige Minuten), sagt er in diesem Fenster etwas Falsches. Der einmalige Teil von 0172 holt das Beenden nach, der Satz war dann aber schon gezeigt. Entweder wird das hingenommen, oder 0172 kommt vor den Code. Das entscheidet der Lead/HG; storage-1 hat 0172 fest nach 0133 gesetzt.
- **Fall „offen“ beim Deaktivieren** (Profil ohne Antwort): Die Meldung sagt „Anmeldung gesperrt; ob die Anzeige ‚inaktiv‘ zeigt, ist unbekannt …“. Ab 0172 ist dann auch offen, ob die Freigaben endeten (dieselbe Transaktion). Nicht geändert, weil der Auftrag nur die Meldung bei Fehler nennt. In `ARCHITEKTUR.md` steht es unter Grenzen. Vorschlag: Befund, Klasse h.
- **`hinweis` hat jetzt zwei Bedeutungen:** „Nebenschritt gescheitert“ und „Folge, die gelesen werden muss“. Den Kommentar in `src/components/useActionResult.ts:29–32` (Frontend-Pfad) habe ich nicht angefasst; er nennt nur die erste. Vorschlag: Befund, Klasse h, für frontend.
- **Für docs:**
  - `ARCHITEKTUR.md`, Zeile „Wie nimmt ein gesperrtes … Konto seine Freigaben zurück?“, Grenze „eine deaktivierte Athletin kann nur zurücknehmen, solange ihr Zugangstoken gilt (… ath-yrj)“: Mit 0172 gibt es nach dem Deaktivieren nichts mehr zurückzunehmen. Die Grenze gilt noch für abgelaufene Konten.
  - `docs/aenderungen.md`: der neue Satz nach dem Deaktivieren und die geänderte Fehlermeldung.
- **Gleichzeitig mit ath-kks:** In `src/lib/cycleFlagsServer.ts` stehen nur 3 neue Zeilen, zwischen `.in("role", …)` und `.order("name")` der letzten Abfrage von `getEligibleCycleStaff`. Ändert ath-kks dieselbe Abfrage, gibt es dort einen Konflikt beim Zusammenführen.

Blockers: none

Blocked tool calls:
- Ein Bash-Aufruf `grep -o -E ".{0,120}(…)…"` auf `ARCHITEKTUR.md` → ugrep brach ab („exceeds complexity limits“, Exitcode 2). Das war keine Sperre, nur ein zu komplexer Ausdruck. Danach habe ich mit einfacheren `grep`/`sed`-Aufrufen gelesen.
- Sonst nichts abgelehnt.
- Liegengelassen: keine eigenen Dateien außerhalb des Worktrees. `test-aktiv-schalten.mjs` legt wie schon vorher bei jedem Lauf einen tsc-Ausgabeordner `$TMPDIR/aktiv-*` an (Teil A, unverändertes Verhalten; drei Läufe in diesem Durchgang: zweimal direkt, einmal über `check.mjs aktiv`). Im Worktree sind nur die 9 genannten Dateien geändert; es läuft nichts mehr.

## Documentation report — ath-yrj (Durchgang 1)

Did:
- `ARCHITEKTUR.md`: Zeile „Wie nimmt ein gesperrtes oder abgelaufenes Konto seine Freigaben zurück?“, Abschnitt Grenzen: Die Grenze „nur solange das Token gilt“ gilt jetzt für **abgelaufene** Konten; für deaktivierte verweist sie auf 0172 (beide Richtungen) und darauf, dass `getEligibleCycleStaff` nur aktive Konten anbietet. In der Zeile „Was endet, wenn ein Konto deaktiviert wird“ (von backend/storage angelegt) „G1–G14“ zu „G1–G15“ (mit G15) und die Grenzen um 0133-Kopplung, ath-wal6/ath-othp und die offene Frage zur Anmeldesperre ergänzt.
- `docs/datenschutz/gesundheitsdaten.md`: Zeile `cycle_access_log`: neuer Wert `auto_revoke_deactivated` (nur Auslöser aus 0172, beide Richtungen) in Text und Spalte. Dazu der Absatz „Fenster für Deaktivierte“ (Widerruf ath-e3y) berichtigt: gilt jetzt nur für Abgelaufene.
- `docs/aenderungen.md`: eine Zeile am Ende (ca. 1 200 Zeichen), mit „Gerät: folgt.“ als Lücke für den Lead, offenen Punkten und Migration 0172.
- `docs/fehlerarchiv.md`: drei Zeilen am Ende (Prüfwerkzeug ohne Zähne: F8/F9; Halb umgestellt: eine Richtung und zwei Antworten App/Datenbank; Behauptung statt Rechnung: N im Fahrplan).
- `docs/grosses-update.md` (Text und erwartete Zahlen, kein SQL):
  - Summen gezählt: Migrationen seit v2.0.0 **33** (war 32; Ordner: 33 Dateien von 0133–0172 außerhalb der Marke „auf main“, Übersicht 2.1: 33 Nummern-Zeilen plus ath-3uw); „Jede der 33“; Schritt-1-Abfrage hat **39** Zeilen (0133–0170 und 0172, 0171 hat dort keine Zeile): erwartet 39 / 9 true / 30 false, false-Liste um 0172 ergänzt, „eine andere der 27“ (war 25, schon vorher veraltet), Schluss „alle 39 auf true“ (lokale Historie unverändert, 0172-Zeile als nicht gelaufen gekennzeichnet). „Sechzehn Migrationen“ (Schritt 2) und „20 Zeilen“ (Strukturabfrage) stimmen mit der Zählung überein, unverändert.
  - ath-9t7-Reste: (1) „0171 nach 0170“ — im Text schon bereinigt (Schritt 2 nach 0167, vor 0162, in Übersicht, Reihenfolge und Abschnitt); die Stelle „lokal auf dem Stand nach 0170 eingespielt“ ist eine Aussage über die lokale Probe, kein Fehler, unverändert. (2) 0155-Zahlen: 37 / 32 / N = 32 mit Hinweis „abgeleitet, nicht gelaufen“, alte Werte 38/33 als Stand vor 0171 genannt (Zeile 1651, Abfrage a, Meldungen 0155-B). (3) `0171-vorher` und `0155-rollen` als neuer Haken in Abschnitt 1 „Vor dem Tag des Updates“, Überschrift ath-9t7-A und Hinweis in 0155-A angepasst. (4) Punkt „Wann `ohne_eigenen_eintrag` harmlos ist“ neu unter ath-9t7-A; die „lokal 25“ für 0171 als nicht gemessen gekennzeichnet.
  - 0172 (Abschnitt von storage), nur N1/N2 aus critical-2: N = `werden_beendet` + `protokoll_auto_revoke_deactivated` in 0172-B und 0172-C, Halbsatz „`protokoll` größer als N und drei Nullen: in Ordnung“, „letzte Zeile vor dem ersten Lauf 0“; Halbsatz zu Athletiktrainern im Hub bei Schritt 4 und im Abschnitt „0172“. N3–N5 sind nicht Sache der Dokumente.

Why:
- Diff und Reports: 0172 in beide Richtungen (storage-2), Rückfragesatz und Satz nach dem Deaktivieren, geänderte Fehlermeldung ohne „Anzeige aktualisieren fehlgeschlagen“ (backend-1), G15 und F8/F9 (storage-3, critical-1), N1/N2 (critical-2). 0172 hat nach der Vorprüfung nur einen einzigen Platz im Ablauf (direkt nach 0133), das war schon im Fahrplan.
- Zahlen mit Node aus den Dateien gezählt (Migrationen im Ordner, Zeilen der Übersicht, Zeilen der Abfragen in Schritt 1 und der Strukturabfrage, Zeichenzahl der Zeile in `aenderungen.md`).

Left for the lead:
- „Gerät: folgt.“ in der Zeile von `docs/aenderungen.md` (Lücke, ausfüllen nach dem Gerätedurchgang). Nichts über Gerät, CI oder Freigabe als erledigt geschrieben.
- Die 0155-Zahlen (37 / 32 / N = 32) sind gelesen, nicht gelaufen: Wer will, lässt sie einmal auf dem lokalen Stack nach 0171 messen (`0155-a`, zweiter Teil, und die Meldungen von 0155-B).

Task summary (draft for the user):
- Wer deaktiviert wird, verliert seine Zyklus-Freigaben (als Athletin und an ihn als Betreuer) und die VBG-Freigabe der Athletin; Reaktivieren gibt nichts zurück, die Athletin gibt selbst neu frei. Jede beendete Freigabe steht im Protokoll als `auto_revoke_deactivated`.
- Sichtbar: Nach dem Deaktivieren steht „Zyklus- und VBG-Freigaben sind beendet, falls es welche gab.“ (bei Betreuerkonten: „Zyklus-Freigaben an dieses Konto …“). Die Rückfrage in der Kaderliste sagt vorher, dass sie enden. Scheitert das Beenden, bleibt das Konto aktiv („Nicht gespeichert. Freigaben nicht beendet, Konto nicht deaktiviert: …“). Neue Freigaben gehen nur an aktive Konten.
- Migration 0172: direkt nach 0133 (also nach dem Code); 0133 danach nie erneut einspielen. Zählabfrage 0172-A direkt vorher, Prüfung 0172-C danach.
- Fahrplan: 33 Migrationen, Schritt 1 hat 39 Zeilen; `0171-vorher` und `0155-rollen` bitte schon vor dem Tag des Updates laufen lassen.
- Offen: ath-wal6, ath-othp; Frage an HG: Soll die Anmeldesperre stehen bleiben, wenn das Beenden der Freigaben scheitert (heute wird sie zurückgenommen, das Konto bleibt offen)?
- Geprüft: `check.mjs migrations`, `belege`, `zugang-gesperrt`, `aktiv` grün. Gerät und GitHub-Lauf (ath-ruq): nicht gelaufen.

Questions raised:
- An HG (Frage aus dem Brief): Was soll mit der Anmeldesperre geschehen, wenn das Beenden der Freigaben scheitert? Heute (aktivSchalten Regel 2) nimmt die Aktion die Sperre zurück, das Konto bleibt offen (critical-1 F1, Möglichkeiten 1–3).
- `docs/befunde.md` / `ideen.md` nicht angefasst; keine Statusspalte geschrieben. Die offenen Punkte sind nur als Verweis auf Beads genannt.
- Die 0155-Zahlen 37/32/N = 32 sind abgeleitet (0171 nimmt `cycle_can_see` PUBLIC und `anon`), nicht gelaufen.
- `docs/grosses-update.md` nennt in 2.5 Schritt 4 jetzt die Reihenfolge samt 0172; die Zeile „eine andere der 25“ war schon vor 0172 um eins zu klein (26), jetzt 27 — Ursache nicht untersucht.
- Nicht übernommen (nicht Sache der Dokumente): N3 (KaderStatusTable leere Liste), N4 (PhysioManager `aktionsAntwort`) als Befunde für frontend; N5 (Commit 1e377b9 der Evidenz im `done`-Commit nennen) für den Lead.

Blocked tool calls: none.

## Critical review — ath-yrj
Reviewing: diff `git diff entwicklung...HEAD` at 0e6805417f6c11ea3596fd3ae53049d0692d745e, depth deep, round 1
Verdict: concerns. Ich habe nur Befunde der Klasse h gefunden, keinen der Klassen a, b oder c. Dazu kommt eine Frage an HG zur Fehlerhülle (F1).

Findings:
  - src/lib/staff/aktivSchalten.ts:134-152 mit supabase/migrations/0172_freigaben_enden_beim_deaktivieren.sql:245-250 — Problem (F1, Fehlerhülle): Wirft der Auslöser, kommt der Fehler als „abgelehnt“ an (PostgREST 400/500, kein Status aus `OHNE_ANTWORT_STATUS`). `aktivSchalten` nimmt dann die Anmeldesperre zurück (Regel 2). Das Konto ist danach ganz offen: `profiles.active` bleibt true, die Sperre aus 0168 greift also nicht, und die Sperre in Auth ist aufgehoben. Ein Fehler beim Beenden der Freigaben, also bei Nebenpflichten wie dem Protokoll, verhindert damit die Aussperrung selbst. Der Plan verlangt „scheitert das Deaktivieren“. Dass dabei auch die Anmeldesperre zurückgeht, sagt er nicht. · Trigger: jeder Fehler im Auslöser. Benannt ist bisher nur ein Fall: 0133 läuft nach 0172 noch einmal, ohne dass es schon einen Eintrag gibt. Danach scheitert jedes Deaktivieren eines Kontos mit Freigaben. Denkbar sind auch ein Deadlock oder eine Sperrwartezeit. · Fix: Das entscheidet HG. Möglichkeit 1: Bei abgelehntem Profil bleibt beim Deaktivieren die Sperre in Auth stehen (wie Regel 3 „im Zweifel gesperrt“), und die Meldung sagt „Anmeldung gesperrt, Konto nicht deaktiviert, Freigaben stehen“. Möglichkeit 2: Es bleibt, wie es ist, mit einer Zeile in `docs/grosses-update.md`, dass ein solcher Fehler die Aussperrung verhindert. Möglichkeit 3: Die Hauptursache entfällt (F2). · Owner: backend (Entscheidung HG) · Class: h — heute erreicht das niemand ohne einen weiteren Fehlgriff (0133 erneut eingespielt). Kein geplantes Feature baut darauf. · In diff: yes
  - supabase/migrations/0172_freigaben_enden_beim_deaktivieren.sql:186-197, 208-215; docs/grosses-update.md Abschnitt „0172“ — Problem (F2): An zwei Stellen hängt alles daran, dass 0133 die Prüfregel ohne `auto_revoke_deactivated` neu schreibt: an „0172 nur direkt nach 0133“ und an „0133 nach 0172 nie erneut“. Die Folge ist das Zeitfenster aus F3. Dazu kommt eine Falle, die jedes Deaktivieren sperrt (F1). · Trigger: Fahrplan Schritt 4. Ein erneutes 0133 nach 0172 ohne vorhandenen Eintrag läuft still durch. · Fix: storage prüft, ob die Prüfregel in 0133 den Wert schon mitführen darf. Laut Fahrplan wartet 0133 noch auf Schritt 4. Ob 0133 in der echten Datenbank fehlt, ist eine Vermutung, die ich nicht prüfen kann; Schritt 1 des Fahrplans, Zeile 0133, bestätigt oder widerlegt sie. Dann könnte 0172 ohne Vorprüfung auf 0133 laufen, auch vor dem Code, und Falle und Zeitfenster entfielen. Ob eine noch nicht eingespielte Migrationsdatei geändert werden darf, entscheidet der Lead mit HG. · Owner: storage · Class: h — eine bessere Form für eine Falle, die benannt ist. Kein Feature baut darauf. · In diff: yes (0172 und Fahrplan; 0133 selbst nicht)
  - docs/grosses-update.md Schritt 4, Zeile 0172; backend-1 „Zeitfenster“ — Problem (F3): Die „wenigen Minuten“, in denen der Satz „sind beendet“ noch nicht stimmt, sind geschätzt, nicht geprüft. Das Fenster reicht von Schritt 3 (Code) bis 0172. 0172 darf erst nach 0133 laufen (Vorprüfung). Bricht 0133 ab oder wartet es auf eine Zählabfrage, bleibt der Satz Stunden oder Tage falsch. Meine Bewertung: Der Endzustand stimmt, denn der einmalige Teil beendet nachträglich, was im Fenster deaktiviert wurde. Falsch ist nur der Satz, den die deaktivierende Person sieht, und in der Zeit deaktiviert praktisch nur HG selbst. Hinnehmbar, wenn es im Fahrplan als Anweisung steht. · Trigger: ein Deaktivieren zwischen Schritt 3 und 0172, oder Schritt 4 stockt bei 0133. · Fix: Eine Zeile in Schritt 4: „Zwischen Schritt 3 und 0172 niemanden deaktivieren. Stockt 0133, gilt das bis 0172.“ Oder F2. · Owner: docs/storage · Class: h — Wortlaut im Fahrplan, nicht erreichbar außer durch HG während des großen Updates. · In diff: yes
  - docs/grosses-update.md Schritt 0172-B („mit N = `werden_beendet` … aus 0172-A“) — Problem (F4): Die Gleichheit gilt nur, wenn zwischen 0172-A und 0172-B niemand deaktiviert wird und keine Athletin freigibt oder zurücknimmt. Nach Schritt 3 läuft die App, und der neue Code deaktiviert ohne Auslöser. HG könnte dann ein N ≠ werden_beendet für einen Fehler halten. · Trigger: Deaktivieren oder Freigabeänderung zwischen A und B. · Fix: „0172-A direkt vor 0172-B laufen lassen. Weicht N ab, 0172-A noch einmal; stimmt es dann mit dem `werden_beendet` von vorher plus den inzwischen Deaktivierten, ist alles gut, sonst Ausgabe an mich.“ · Owner: storage/docs · Class: h — Lesehilfe im Fahrplan. · In diff: yes
  - docs/grosses-update.md Schritte 0172-A/0172-B — Problem (F5): Was verloren geht, steht nicht dort, wo HG entscheidet. „Beendete Freigaben kommen nicht zurück“ steht nur in der Rückweg-Spalte von 2.6 und im Abschnitt „Rückweg“. 0172-A sagt, was endet, aber nicht, dass es endgültig ist. Es sagt auch nicht, dass die betroffenen aktiven Athletinnen (Zeile `davon_athletin_aktiv_betreuer_deaktiviert`) nicht benachrichtigt werden und nach dem Reaktivieren des Betreuers selbst neu freigeben müssen. Technisch ließen sich die Zeilen aus dem Protokoll wiederherstellen, denn Athletin, Betreuer und Kategorie stehen dort, wie bei „0133-zurueckholen“. „Kommen nicht zurück“ ist also eine Entscheidung, keine technische Grenze. · Trigger: HG liest 0172-A und spielt ein. · Fix: Ein Satz unter 0172-A: „Diese Freigaben enden endgültig, auch der Rückweg bringt sie nicht zurück. Betroffene Athletinnen erfahren es nicht von der App; sie geben nach Reaktivieren selbst neu.“ · Owner: docs/storage · Class: h — Wortlaut. · In diff: yes
  - supabase/migrations/0172_freigaben_enden_beim_deaktivieren.sql:230-236 (Gleichzeitigkeit) — Problem (F6): Eine Freigabe, die im selben Moment entsteht, überlebt das Deaktivieren. Der delete im Auslöser sieht unter READ COMMITTED kein noch nicht bestätigtes Einfügen. Der Fremdschlüssel von `cycle_access_grants` sperrt die Profilzeile nur FOR KEY SHARE, das UPDATE von `active` (keine Schlüsselspalte) nimmt FOR NO KEY UPDATE. Beides verträgt sich, also wartet keine der beiden Seiten auf die andere. Betreuerseite: `setCycleAccess` liest `getEligibleCycleStaff` (S noch aktiv), dann bestätigt das Deaktivieren, dann das Einfügen. Ergebnis: eine Freigabe an ein deaktiviertes Konto, die nach dem Reaktivieren wirkt. Athletinnenseite: Die Athletin gibt frei, während sie deaktiviert wird; `zugang_pruefen` liest `active` aus dem Schnappschuss vor dem Commit. Das habe ich nur gelesen und begründet, nicht gemessen; nebenläufige Proben am Stack waren mir nicht erlaubt. · Trigger: Freigeben und Deaktivieren im Abstand von Millisekunden. · Fix: Nicht in dieser Aufgabe. Wichtig für den Fix von ath-wal6: Ein bloßes `and pr.active` in `cycle_staff_zustaendig` schließt dieses Rennen nicht. Nötig ist eine Sperre, etwa ein BEFORE-INSERT-Auslöser auf `cycle_access_grants`, der beide Profile `for share` liest und `active` prüft. Als Notiz an ath-wal6, kein neuer Bead. · Owner: storage · Class: h — das Zeitfenster liegt im Millisekundenbereich, und die erreichbare Form ohne Rennen ist schon ath-wal6. · In diff: yes (der Auslöser), die Abhilfe gehört zu ath-wal6
  - src/lib/cycleFlagsServer.ts:53-55 mit src/components/cycle/CycleAccessManager.tsx:163-169 (outside the list für die Komponente) — Problem (F7): Seit dem Filter auf `active` fällt eine Freigabe an ein deaktiviertes, aber weiter zugeordnetes Konto in `fremde`. Dort steht „Nicht mehr in deiner Mannschaft – Diese Personen betreuen dich nicht mehr“. Der Grund stimmt nicht, die Person ist nur deaktiviert. Zurücknehmen bleibt möglich (G14 und Teil C, im Test grün). Der Name kommt über den Dienstschlüssel (page.tsx:58-63), er fehlt also nicht. · Trigger: Nach 0172 nur noch über ath-wal6 oder das Rennen aus F6. Bis 0172 läuft (Fenster aus F3), gilt es für jede bestehende Freigabe an ein deaktiviertes Konto. · Fix: Text in CycleAccessManager allgemeiner fassen („betreuen dich nicht mehr oder sind deaktiviert“), oder Fall belassen und benennen. Ob das sichtbar ist, entscheidet ein Gerätedurchgang: Athletin mit Freigabe an ein deaktiviertes Konto, Seite /training/zyklus. · Owner: frontend · Class: h — Wortlaut, nach 0172 kaum erreichbar. · In diff: yes (Ursache), Komponente no
  - scripts/test-aktiv-schalten.mjs:375-379 gegen src/app/admin/players/actions.ts:384-389 — Problem (F8): Der Weg „Rolle lesen wirft“ (catch) ist nicht geprüft. Gemessen: Ich habe in einer Kopie den try/catch um das Lesen der Rolle entfernt, sodass ein Wurf die Aktion vor der Sperre abbricht. Der Test blieb mit „OK – 117 Pruefungen gruen“ grün. Geprüft ist nur der Fehler als Antwort (`code 57014`). In der Praxis gibt postgrest-js einen Netzfehler als `error` zurück und wirft nicht. Das Risiko ist klein, aber der Kommentar „Scheitert das Lesen, deaktiviert die Aktion trotzdem“ ist für den Wurf nicht belegt. · Trigger: `maybeSingle()` wirft. · Fix: ein Fall mit `{ "profiles:select": "wurf" }` (die Attrappe kann das schon, Zeile 251), dazu eine Gegenprobe „G15 ohne try/catch“. · Owner: backend · Class: h — eine Prüfung, die stärker sein könnte. · In diff: yes
  - scripts/sicherheit/angriffe.mjs Abschnitt 15, Zählung `zaehl` — Problem (F9): Das Protokoll wird je Athletin und Betreuer gezählt, nicht Zeile für Zeile. Eine Mutante, die im Auslöser die Kategorien vertauscht (detail ↔ contraceptive), bliebe grün: P hat (S,detail), (S,contraceptive), (S2,detail); daraus würden (S,contraceptive), (S,detail), (S2,contraceptive). Die Zählungen je P, je S und „doppelt“ bleiben gleich. Eine feste Kategorie fiele nur über „doppelt“ auf. Das ist begründet, nicht gelaufen: `angriffe.mjs` braucht den Stack, und Schreiben in die lokale Datenbank war mir verboten. Die zeilengenaue Prüfung („P>S detail …“) steht nur in storages Bestandsprobe in scratch, und nur für den einmaligen Teil. · Trigger: falsche Kategorie im Protokoll. · Fix: In B1 und C1 die Protokollzeilen als sortierte Liste `player>staff category` mit der erwarteten Liste vergleichen. · Owner: storage · Class: h — ein Kontrollwerkzeug, das stärker sein könnte. Was das Protokoll im Fehlerfall sagt, beeinflusst keine Rechte. · In diff: yes
  - scratch von storage (m1–m6, p2-m3…p2-m9, mutanten-lauf*.mjs, erwartung-mutanten*.md, probe-http.mjs, probe-bestand2.mjs, erwartung-bestand-2.md, zaehl-0172-v2.sql, pruef-0172-c-v2.sql) — Problem (F10, Evidenz D): Der Plan nennt als Sicherheitsargument Gegenproben (M1–M9), die HTTP-Probe des Fehlerwegs und die Bestandsprobe, die zeilengenau prüft. Alle drei liegen nur in scratch. Der Kommentar in `angriffe.mjs` verweist auf „erwartung-mutanten.md“, eine Datei, die in keinem Repo steht. · Trigger: scratch wird aufgeräumt; danach kann niemand die Zähne von Abschnitt 15 nachprüfen. · Fix: Der Lead legt diese Dateien in den Probes-Ordner der Records (athlenergy-records, hg/…/ath-yrj) und passt den Verweis in `angriffe.mjs` an. · Owner: lead · Class: h — es geht um die Ablage der Evidenz. · In diff: yes (der Verweis)

Class closed: n/a

Evidence:
- **Punkt 1, 0172 beide Teile.** Gelesen habe ich die ganze Migration, den Rückweg und den Fahrplan, Abschnitt „0172“, dazu 2.1, 2.5 und 2.6.
  - Auslöser: `after update of active … for each row when (old.active is distinct from false and new.active = false)`. `active` ist `not null` (0001:18). Er löscht nur Zeilen mit `player_id = new.id or staff_id = new.id` und setzt VBG nur für `player_id = new.id`. Eine Freigabe einer anderen Athletin an einen anderen Betreuer berührt er nicht. Ein Konto, das aktiv bleibt, verliert nur Freigaben an die deaktivierte Person oder von ihr; HG hat das so entschieden.
  - Abgelaufener Zugang: keine Spalte außer `active`. `grep` über die Migrationen findet kein Schreiben von `active = false` außer in 0172. 0168, 0169 und 0170 lesen `active` nur.
  - Wege, auf denen `active` falsch wird, gesucht mit `grep "from(\"profiles\")…update"` über `src`: nur die drei Aktionen (admin/players/actions.ts:399, hub/actions.ts:763 und :884). `authenticated` hat seit 0139 kein UPDATE auf `active` (nur `must_change_password` und `consent_accepted_at`), und Abschnitt 15 prüft das („Athletin deaktiviert sich selbst“). Kein BEFORE-Auslöser auf `profiles` setzt `new.active`. Ein Auslöser „update of active“ verpasst also keinen Weg, und Dienstschlüssel und SQL-Editor sind in B1, B2, C1 und C2 geprobt.
  - Löschen: `cycle_access_grants` hängt mit cascade an beiden Profilen (0086:15-16). Die Freigaben verschwinden also ohne Protokoll, wie bisher; keine neue Lücke.
  - Fehlerhülle: `exception when others … raise … errcode = sqlstate`. Abbruch und Rücknahme sind in B7 und C7 geprobt (Bericht storage) und laut storage-1 über HTTP gemessen (400, 23514). Zur Rücknahme der Anmeldesperre siehe F1.
  - Gleichzeitigkeit: siehe F6.
- **Punkt 2, Zählabfrage.** Der Block `0172-a` und der Kopf der Migration sind gleich (storage hat das mechanisch verglichen, ich nur mit dem Auge). Die Menge ist dieselbe: `not athletin_aktiv or not betreuer_aktiv` über zwei innere Joins, gegenüber `exists (p.active = false and p.id in (player_id, staff_id))`. Beide Profile existieren, der Fremdschlüssel ist cascade und `active` ist not null. VBG `p.active = false and vbg_export_ok` ist in Zählung und Update gleich. Keine Platzhalter. Die Selbstprüfung bricht mit Zahlen ab („%s Zyklus-Freigaben … stehen noch“, `raise exception`) und meldet am Ende die Zahl der Protokolleinträge. Reihenfolge: Die Vorprüfung verlangt den Auslöser aus 0133; 0167 steht in Schritt 2 vor dem Code, also davor. „0133-zurueckholen“ holt keine Freigabe zurück, deren letzter Eintrag `auto_revoke_deactivated` ist (`not exists … s.created_at >= l.created_at`), gelesen in grosses-update.md:1226-1235. Zeitfenster und Verlust: siehe F3 bis F5.
- **Punkt 3, Protokoll.** Ein delete mit `returning` ergibt einen Eintrag je Freigabe, immer mit `player_id` = Athletin und `staff_id` = Betreuer. Die Spalten sind `player_id, staff_id, category, action`, also kein Gesundheitswert; die Kategorie stand dort schon immer. Lesen dürfen die Athletin ihre eigenen Zeilen (`cycle_access_log_select`, 0167) und der Dienstzugang, Betreuer nicht. `authenticated` kann den Wert nicht schreiben (Einfügeregel 0167: nur grant und revoke). Leser in `src`: `grep cycle_access_log` findet nur das Einfügen in `lib/cycle/zuruecknehmen.ts:108`, also gibt es keinen Leser, der den neuen Wert kennen muss. In `scripts` lesen `sicherheit/zuruecknehmen.mjs` und `loeschregeln.mjs` das Protokoll mit eigenen Probekonten ohne Deaktivieren; der neue Wert berührt sie nicht. Offen für docs: `docs/datenschutz/gesundheitsdaten.md:51` nennt nur grant, revoke und auto_revoke (im Plan unter Documentation, Durchgang steht aus).
- **Punkt 4, Aktionen.** `freigabenBeendetSatz` und die drei Aufrufer habe ich gelesen. Die Rolle kommt in allen drei Aktionen aus `profiles.role` der Zielzeile über den Dienstschlüssel. Keine Aktion hat einen Rollenparameter, nichts kommt aus dem Browser. Der Satz steht nur in `s2.art === "ok" && !aktiv`, also weder beim Aktivieren noch bei „abgelehnt“ oder „offen“. Eine nicht lesbare Rolle ergibt `null`, und das Deaktivieren läuft weiter: Für den Fehler als Antwort ist das geprüft, für den Wurf nicht (F8). `KaderStatusTable` importiert aus `lib/staff/aktivSchalten` → `actionGuard` → `db/schreiben`. Keine dieser Dateien hat einen Import nur für den Server, und `actionGuard` wird schon von Client-Komponenten benutzt (`useActionResult`, `PhysioManager`). `setPlayerActiveAsAT` prüft weiter nicht `role = 'player'`. Das gab es schon vorher; der Satz für Betreuer stimmt dann trotzdem.
- **Punkt 5, `getEligibleCycleStaff`.** Die Seite /training/zyklus hat weder eine zusätzliche Runde noch eine zusätzliche Abfrage, nur einen Filter mehr. Deaktivierte Betreuer verschwinden aus der Hauptliste; eine Freigabe an sie fällt in `fremde` mit falschem Grund (F7). Zurücknehmen geht an jedes Konto (`setCycleAccess`: Liste nur bei `on`, Teil C und G14).
- **Punkt 6, Abschnitt 15.** Gelesen habe ich alle 20 Proben. Die Vorbereitung prüft sich selbst (`leer`, sonst Exitcode 2). Mutanten laufen vor `basis` in derselben Transaktion; der Lauf endet nach dem Abschnitt mit Exitcode 1 bei Rot. Storage hat abgelesen, welche Mutante an welcher Probe rot wird (M1–M9, storage-2); ich konnte das nicht wiederholen (Stack, Schreiben verboten). Blind sind die Proben für:
  - den einmaligen Teil (nur Selbstprüfung und scratch-Probe);
  - den HTTP-Weg (nur scratch, storage-1);
  - die Kategorie im Protokoll (F9);
  - Gleichzeitigkeit (F6);
  - die Frage, ob „security definer“ nötig ist: Dienstschlüssel und postgres umgehen RLS, eine Invoker-Fassung bestünde B und C. Nur der Katalog (K2) fängt sie. Das genügt, weil kein Konto unter RLS `active` schreiben kann (0139).
- **Gelaufen:**
  - `node scripts/check.mjs aktiv` → „GRUEN – tsc und 1 Testskripte (22.9 s)“.
  - `node scripts/check.mjs migrations` → „GRUEN – tsc und 1 Testskripte (3.8 s)“.
- **Mutation** (F8): Kopie per rsync nach `…/ath-yrj-r1/critical/kopie/` (ohne node_modules, .git, .next), node_modules als Symlink. In `src/app/admin/players/actions.ts` habe ich try/catch um das Lesen der Rolle entfernt. Dann `node …/kopie/scripts/test-aktiv-schalten.mjs`; das Skript liest `root` aus seinem eigenen Ort (Zeile 44), lief also an der Kopie. Ergebnis „OK – 117 Pruefungen gruen“: Die Mutante überlebt.
- **Repo unberührt:** `git diff --exit-code` ergab keine Ausgabe, Exitcode 0. `git status --untracked-files=all --short` ergab keine Ausgabe.

Not checked:
- Ich habe nichts am lokalen Stack ausgeführt: weder `angriffe.mjs` noch Mutanten von Abschnitt 15, keine Gleichzeitigkeit, keine HTTP-Probe. Das verbietet der Auftrag (nichts schreibt in die lokale Datenbank), und es steht nicht unter den Prüfungen meiner Rolle.
- Ebenfalls nicht gelaufen: das volle `check.mjs`, `next build` und die Ladezeit (`zaehle.mjs`). Die einzige Seite, die sich ändert, hat nur einen zusätzlichen Filter und keine Runde mehr.
- Nicht geprüft habe ich: das Aussehen von Meldung und Rückfrage (Gerätedurchgang, Plan Schritt 1–3, dazu F7); Dokumente, deren docs-Durchgang noch aussteht (`gesundheitsdaten.md`, `aenderungen.md`, `fehlerarchiv.md`); den Stand der echten Datenbank (Vermutung zu 0133 in F2).

Blocked tool calls: none. Liegengelassen: `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-yrj-r1/critical/kopie/`, die Kopie des Worktrees mit der Mutante aus F8 und einem Symlink auf node_modules des Worktrees. Ich habe nichts gelöscht.

## Critical review — ath-yrj
Reviewing: diff at 35098e4 (neu seit Runde 1: cf0192e; Merge von ath-0ntu und ath-qlq nur dort, wo er ath-yrj berührt), depth deep, round 2
Verdict: pass. Ich habe nur Befunde der Klasse h gefunden, keinen der Klassen a, b oder c. Die Befunde aus Runde 1 sind geschlossen (Tabelle unter Evidence).

Findings:
  - docs/grosses-update.md Schritt 0172-B (Zeilen 4966-4974) und 0172-C (4998-5000) — Problem (N1): Die Erwartung „N = `werden_beendet` aus 0172-A“ stimmt nur beim ersten Lauf. N in der Schlussmeldung ist die Gesamtzahl aller `auto_revoke_deactivated` (Migration Zeile 326 f.), nicht die Zahl dieses Laufs. Der Fahrplan selbst nennt zwei Wege zu einem zweiten Lauf: „Ausweg in beiden Fällen: 0172 noch einmal“ (nach erneutem 0133) und „vorher Rückweg 0172, danach 0172 noch einmal“ (nach erneutem 0167). Dabei ist die letzte Zeile von 0172-A (`protokoll_auto_revoke_deactivated`) nicht 0, der Satz „Die letzte Zeile ist vorher 0“ trifft dann nicht zu, und N weicht ab. HG geht dann zu 0172-C, sieht die drei Nullen und schickt „beide Zahlen an mich“. Er gerät also nicht in einen falschen Zustand, meldet aber ohne Not. Ähnlich bei 0172-C: Wird zwischen B und C jemand deaktiviert, ist `protokoll` größer als N. Für diesen Fall sagt der Fahrplan nichts. Er sagt nur „direkt danach“. · Trigger: 0172 läuft ein zweites Mal, auf einem der beiden Auswege des Fahrplans; oder jemand deaktiviert zwischen B und C. · Fix: In 0172-B und 0172-C „N = `werden_beendet` + `protokoll_auto_revoke_deactivated` aus 0172-A“. Beim ersten Lauf ist der zweite Summand 0, die Zahl bleibt also dieselbe. In 0172-C dazu ein Halbsatz: „`protokoll` größer als N und die drei Zählspalten 0: Inzwischen wurde jemand deaktiviert, in Ordnung.“ · Owner: storage/docs · Class: h — Lesehilfe im Fahrplan: Der Endzustand stimmt in jedem Zweig, und es meldet nur jemand ohne Not. · In diff: yes
  - docs/grosses-update.md Zeile 794-799 und 4872-4879 — Problem (N2): „Zwischen Schritt 3 und 0172 niemanden deaktivieren“ richtet sich an HG, deaktivieren können aber auch Athletiktrainer im Hub (`setPlayerActiveAsAT` und `setPhysioActiveAsAT`, src/app/hub/actions.ts:716 und :857). Ob es in der echten Datenbank Athletiktrainer gibt, ist eine Vermutung, die ich nicht prüfen kann. Die Notiz `echte-db-abfrage-28-12-2026` (HGs Abfrage vom 28.12.) nennt drei Konten in `staff_teams`. Diese Abfrage bestätigt oder widerlegt es: `select role, count(*) from public.profiles where active and role in ('admin','athletic_trainer') group by role;`. Folge: Wer im Fenster deaktiviert, sieht „beendet“ zu früh; den Endzustand stellt der einmalige Teil von 0172 richtig. Der Fall „Muss doch jemand gesperrt werden“ ist schon beschrieben. · Trigger: Ein Athletiktrainer nimmt zwischen Schritt 3 und 0172 eine Athletin aus dem Kader. · Fix: Ein Halbsatz: „gilt auch für Athletiktrainer (Hub); erreicht HG sie nicht, ist nur der Satz zu früh, 0172 beendet es danach“. Oder Schritt 3 und 0172 zeitlich eng legen. · Owner: docs · Class: h — Wortlaut; der Endzustand stimmt, falsch ist nur ein Satz in einem Fenster, das HG selbst klein hält. · In diff: yes
  - src/components/hub/KaderStatusTable.tsx:43-49 mit :53 (outside the list) — Problem (N3): Nimmt ein Athletiktrainer die letzte aktive Athletin aus dem Kader, ist nach `router.refresh()` (Zeile 40) `rows` leer. Die Komponente kehrt dann in Zeile 43 früh zurück und zeichnet `meldung` (Zeile 53) nicht. Der neue Satz nach dem Deaktivieren („… Freigaben sind beendet …“) erscheint deshalb nicht. Vor dem Klick hat die Rückfrage den Satz in der Form „vorher“ gezeigt; die Bestätigung danach fehlt. Ein Misserfolg ist nicht betroffen, denn dann bleibt die Athletin aktiv und `rows` ist nicht leer. Der frühe Rücksprung ist älter als ath-yrj. Erst mit ath-yrj gibt es hier einen Erfolg, der gemeldet werden muss. · Trigger: Kader mit genau einer aktiven Athletin, „Entfernen“, bestätigen. · Fix: `meldung` auch im leeren Zweig zeichnen. Ein Gerätedurchgang entscheidet: /hub, Mannschaft mit einer Athletin, entfernen. · Owner: frontend · Class: h — eine Bestätigung fehlt nur im Grenzfall; die Rückfrage vorher hat dieselbe Folge schon genannt. · In diff: no (der Satz ja, der Rücksprung nein)
  - src/components/hub/PhysioManager.tsx:220-231 (outside the list) — Problem (N4): `tu` ruft `setPhysioActiveAsAT` ohne `aktionsAntwort` (src/lib/aktionsAntwort.ts, ath-qlq). Endet die Sitzung, gibt Next `undefined` zurück (Kopf von aktionsAntwort.ts). Dann wirft `r.ok` in Zeile 229 einen TypeError, die Ablehnung bleibt unbehandelt, und `busy` bleibt gesetzt. Gleich darauf wechselt der Browser über `x-action-redirect` hart auf `/login?sitzung=beendet`. Sichtbar ist also die Anmeldeseite mit dem richtigen Satz, und nichts ist deaktiviert. Neu ist das nicht: Vor ath-qlq kam an derselben Stelle ebenfalls `undefined` an. Es gehört zum halben Umstellen von ath-qlq („jedes Bauteil, das eine Aktion ohne den Hook aufruft“), nicht zu ath-yrj; `scripts/test-aktions-antwort.mjs` nennt PhysioManager nicht. · Trigger: Die Sitzung des Athletiktrainers endet, dann tippt er auf „Deaktivieren“ bei einem Physio. · Fix: `r = aktionsAntwort(await f())` in `tu`. · Owner: frontend · Class: h — der Fehler wird nicht sichtbar, weil der harte Seitenwechsel ihn überdeckt, und es geht keine Daten an. · In diff: no
  - ../athlenergy-records, Commit 1e377b9 — Problem (N5): Die Evidenz zu F10 liegt jetzt in `hg/reporting/evidence/ath-yrj/storage/` (26 Dateien). Sie kam aber mit dem Commit „[ath-kks] report: fertig bis auf Gate B (ath-4ul4)“ ins Repo. `git log --grep ath-yrj` im Records-Repo findet sie deshalb nicht, gegen die Commit-Grammatik („the whole story“). · Trigger: Jemand sucht die Gegenproben von Abschnitt 15 über die Bead-ID. · Fix: Kein Umschreiben der Geschichte. Im Bericht oder im `done`-Commit von ath-yrj den Commit 1e377b9 nennen. · Owner: lead · Class: h — es geht nur um das Auffinden; die Dateien liegen versioniert vor. · In diff: no

Class closed: yes, für die Kontrollen aus F8 und F9 an der Stelle, die sie prüfen: das Lesen der Rolle in `toggleActive` (Wurf) und der Auslöser über den Dienstschlüssel in beide Richtungen (Kategorie je Zeile). Eine Achse bleibt offen, und sie ist nicht neu: Für den einmaligen Teil von 0172 und für den Weg über postgres im Auslöser prüft Abschnitt 15 die Kategorie nur über die Zählung. Zeilengenau steht der einmalige Teil nur in `probe-bestand2.mjs` (jetzt in den Records), nicht in `angriffe.mjs`. Class h; ein eigener Bead lohnt sich nicht, die Achse kann mit N1 in den Hygiene-Ledger.

Evidence:
- **Punkt 1, Befunde aus Runde 1:**
  - F3 geschlossen. Schritt 4 (Zeilen 794-799) und Abschnitt „0172“ (4872-4879) sagen jetzt „niemanden deaktivieren“, auch wenn 0133 stockt, und nennen die Folge: Betreuer lesen weiter, die Anmeldung ist sofort gesperrt. Was für Athletiktrainer gilt, steht in N2.
  - F4 geschlossen. 0172-B: „direkt vorher“ und ein eigener Punkt, falls N abweicht, mit den drei Spaltennamen aus 0172-C. Ich habe gegen die Abfrage verglichen: `freigaben_deaktivierter_athletinnen`, `freigaben_an_deaktivierte_betreuer` und `vbg_deaktivierter` stehen dort wörtlich (Zeilen 4991-4993). Was beim zweiten Lauf übrig bleibt, steht in N1.
  - F5 geschlossen. Der neue Punkt unter 0172-A sagt, dass das Beendete endgültig ist, nennt die Zeile `davon_athletin_aktiv_betreuer_deaktiviert` (es gibt sie, Zeile 4900) und sagt, dass die Athletin selbst neu freigibt.
  - F8 geschlossen. Neuer Fall mit `"profiles:select": "wurf"`. Er prüft das Ergebnis, `active` und genau `["sperre:gesperrt"]`, also auch die Sperre. Die Gegenprobe G15 ersetzt den try/catch-Block. Ihr Suchtext steht in src/app/admin/players/actions.ts:384-389 so, wie ich ihn gelesen habe, Einrückung eingeschlossen. Die Mutation habe ich nicht wiederholt. storage-3 nennt G15 rot an genau diesem Fall, und `check.mjs aktiv` (unten) lässt die Gegenproben mitlaufen und ist grün.
  - F9 geschlossen in der engsten Form: B1 und C1 vergleichen das Protokoll Zeile für Zeile, über `pruefD` (Zeile 2184, zählt `fail`). Gelesen in `git show cf0192e -- scripts/sicherheit/angriffe.mjs`. Die Erwartungen sind `P>S contraceptive,P>S detail,P>S2 detail` und `P>S contraceptive,P>S detail,Q>S detail`. Sie passen zu den Zählungen der Nachbarzeilen: 3 Einträge, P zweimal an S, einmal an S2, bei C Q einmal an S. Laut storage-3 werden bei p3-m10 genau diese beiden Zeilen rot. Ich habe das nicht laufen lassen, der Stack war tabu. Offen bleibt die Achse unter „Class closed“.
  - F10 geschlossen. Der Kommentar verweist auf `../athlenergy-records/hg/reporting/evidence/ath-yrj/`. Dort liegen in `storage/` 26 Dateien, alle von critical-1 F10 verlangten: `erwartung-mutanten*.md`, m1–m6, p2-m3…p2-m9, p3-m10 und p3-m11, die `mutanten-lauf*.mjs`, `probe-http.mjs`, `probe-bestand2.mjs`, `zaehl-0172-v2.sql` und `pruef-0172-c-v2.sql`. Sie sind versioniert: `git status` ist leer, Commit 1e377b9, dazu N5. `grep` nach einem scratch-Pfad in diesen Dateien findet nichts.
- **Punkt 2, Fahrplan zu 0172:**
  - Die Meldungen der Migration stimmen mit dem Fahrplan überein: „0172 abgebrochen, nichts geaendert: erst 0133 …“ (Zeile 212), „0172 abgebrochen, nichts geaendert:%“ mit Zahlen (Zeile 323), die Schlussmeldung mit „insgesamt: %“ (Zeile 327) und `lock_timeout` 5s (Zeile 206). Alles läuft in `begin … commit`, ein Abbruch ändert also nichts.
  - In 0172-C stehen 9 Spalten und 9 erwartete Werte (t, t, f, t, 0, 0, 0, N, t).
  - Jede Zeile, die der Text aus 0172-A nennt, gibt es in der Abfrage: `zyklus_freigaben` mit `werden_beendet`/`bleiben`, beide `davon`-Zeilen, `aktive_athletinnen_die_freigaben_verlieren`, `deaktivierte_betreuer_mit_freigaben`, `vbg_freigaben` und `protokoll_auto_revoke_deactivated`.
  - Die Beispielzahlen „4 / 5, 2, 2, 1, 1“ habe ich mit Node nachgerechnet (6 Probefreigaben und die 3 aus den Demo-Daten): 4, 5, 2, 2, 1, 1, die Summe der beiden `davon`-Zeilen ist 4.
  - Nicht nachgerechnet habe ich die drei Folgewerte `deaktivierte_athletinnen_mit_freigabe` 1, `vbg` 1 / 2 und Protokoll 0. Sie hängen davon ab, dass die Demo-Daten weder deaktivierte Konten mit Freigabe noch VBG-Freigaben haben. Das steht als Lokalwert im Fahrplan, und ich habe es nicht gemessen.
  - Einen falschen Endzustand habe ich nicht gefunden. Wo jemand ohne Not stoppt oder meldet: N1. Den Abbruch „mit einer Zahl dahinter“ kann nur eine Freigabe an ein deaktiviertes Konto auslösen, die im Millisekundenfenster zwischen Löschen und Selbstprüfung bestätigt wird (die Grenze, die ath-wal6 schon führt). „Nicht noch einmal, Ausgabe an mich“ ist dafür sicher.
- **Punkt 3, Treffpunkt:**
  - Alle drei Aufrufer der Deaktivierung mit Satz laufen über `useActionResult({ still: true })`: PlayersManager:221/460/468 (`toggleActive`), KaderStatusTable:31/40 und KadersettingManager:62/227 (`setPlayerActiveAsAT`). Im Zweig `still` gibt `rueckmeldung` (aktionsAntwort.ts) für `{ ok: true, message, hinweis: true }` dieselbe Meldung mit `hinweis` zurück wie der alte Hook (`res.hinweis && res.message`). `istErgebnis` lässt das Ergebnis durch, denn `ok` ist ein Boolean und `message` ein String. Der Satz wird also nicht verschluckt. Den Grenzfall der leeren Liste beschreibt N3, und der ist älter als ath-qlq.
  - Ein Misserfolg läuft wie vorher: Meldung, Fehler zählen, `router.refresh()`.
  - Sitzung beendet (ath-qlq): Die Middleware antwortet mit 401 und `x-action-redirect`, die Aktion läuft nicht, nichts wird deaktiviert. Danach folgen „Ergebnis unbekannt“ und `/login?sitzung=beendet`. Vorher stand an dieser Stelle ein stiller Erfolg, obwohl nichts deaktiviert war. Die Admin-Ansicht ist also ehrlicher geworden, nicht schlechter.
  - Bei einer Störung von Auth lässt die Middleware den Aufruf durch. `requireAdmin` (actions.ts:374) steht vor jedem Schreiben, eine Umleitung von dort wird über `aktionsAntwort` zu „unbekannt“.
  - Das Konto des Tabs (ath-0ntu, `kontoDerSeitePasst` und `kontoDesTabs`) gilt nur für Seiten von Athleten und für /nickname. `grep` findet es in keinem Pfad unter /admin oder /hub, die Aktionen des Personals bleiben also unberührt.
  - Der Filter `.eq("active", true)` in `getEligibleCycleStaff` hat den Merge überstanden (cycleFlagsServer.ts:56, `git diff entwicklung...HEAD`).
- **Gelaufen:** `node scripts/check.mjs aktiv` → „GRUEN – tsc und 1 Testskripte (46.5 s)“.
- **Repo unberührt:** `git status --untracked-files=all --short` ergab keine Ausgabe. Ich habe nichts mutiert und nichts geschrieben außer diesem Bericht.

Not checked:
- Ich habe nichts am lokalen Stack ausgeführt (Auftrag): weder `angriffe.mjs` noch p3-m10/p3-m11. F9 stütze ich darauf, dass ich den Diff gelesen habe, und auf die Messung in storage-3.
- G15 habe ich nicht selbst mutiert, sondern nur über `check.mjs aktiv`.
- Den übrigen Merge (`git diff cf0192e HEAD`, 76 Dateien) habe ich nur an den Stellen gelesen, an denen er ath-yrj trifft: useActionResult, aktionsAntwort, Middleware, sitzungBeendet, kontoDerSeite und cycleFlagsServer.
- Nicht gelaufen: `next build`, das volle `check.mjs` und die Ladezeit.
- Ebenfalls nicht geprüft: das Aussehen (N3 braucht einen Gerätedurchgang) und den Stand der echten Datenbank (N2: Vermutung, Abfrage angegeben).

Blocked tool calls: none. `scripts/sicherheit/angriffe.mjs` habe ich nur über `git show cf0192e -- scripts/sicherheit/angriffe.mjs` und über `grep` nach Zeilen jenseits von 2000 gelesen, nicht über Zeile 21. Keine Ausgabe wurde als Zugangswert gemeldet. Liegengelassen habe ich nichts Neues; die Kopie aus Runde 1 (`…/ath-yrj-r1/critical/kopie/`) liegt weiter dort.

## Device check — ath-yrj
Checking: 35098e4 (merge entwicklung hinein), round 1, lanes web on Browser-Tab headless (Profil ath-yrj-device, Port 3122) — Telefon: iPhone 14 (390×844), breit: iPad Pro (1024×1366, Hochformat)
Verdict: match

Steps:
  - web 1. Athletin, Telefon, /training/zyklus: Freigaben vorher: Athletiktrainer „Detaildaten“ an, Physio „Insights“ an; VBG „freigegeben“. · saw Lokal Athletiktrainer: Detaildaten an, Kontrazeptiva aus, Insights aus; Lokal Physio: Insights an, Detaildaten und Kontrazeptiva aus; VBG „freigegeben“ · match (Lesestand) · scratch device-web-1.ax.txt (screenshot device-web-1.png, device-web-1b.png, device-web-1c.png, scratch only)
  - web 2. Admin, breit, Liste Athleten: Alina deaktivieren → Meldung „Zyklus- und VBG-Freigaben sind beendet, falls es welche gab.“ · saw Alina Krause „deaktiviert“ mit „Aktivieren“; Meldung unten (status, Schließen „×“), Wortlaut: „Zyklus- und VBG-Freigaben sind beendet, falls es welche gab.“ — blieb sichtbar · match · device-web-2.ax.txt (Meldungsausschnitt; voller Seitenbaum nicht gespeichert) (screenshot device-web-2.png, device-web-2b.png, device-web-2c.png, scratch only)
  - web 3. Physio, breit, Akte Alina: erreichbar? · saw Alina ist in der Squad-Liste „U21 Frauen“ nicht zu finden (13 Karten plus „Alle anderen · 7“, ohne Alina; Textsuche „absent“). Keine Zyklusdaten sichtbar. · match (nicht erreichbar, nichts zu beurteilen) · device-web-3.ax.txt (screenshot device-web-3.png, scratch only)
  - web 4. Admin, Alina aktivieren → keine Meldung zu Freigaben · saw Zeile „Deaktivieren“ wieder da, keine Meldung ([role=status] leer) · match · device-web-4.ax.txt (screenshot device-web-4.png, scratch only)
  - web 5. Athletin, Telefon: alle Freigaben und VBG aus; Insights an den Physio → geht · saw nach Anmelden: Athletiktrainer, Physio ohne Freigabe; VBG „nicht freigegeben“; nach Tipp auf „Insights“ beim Physio: an (hervorgehoben), Schaltfläche kurz deaktiviert während des Speicherns · match · device-web-5.ax.txt (screenshot device-web-5.png, device-web-5b.png, scratch only)
  - web 6. Athletiktrainer, breit, Kader U21 Frauen: Alina „entfernen“ antippen, Frage lesen, Abbrechen; Alina bleibt aktiv · saw Frage (JavaScript-confirm): „Alina Krause aus dem Kader entfernen? Der Athlet wird deaktiviert und verschwindet aus deiner Ansicht. Zyklus- und VBG-Freigaben enden dabei, falls es welche gibt. Ein Admin kann ihn bei Bedarf wieder aktivieren.“ · Abbrechen (dismiss, accepted false); Alina bleibt in der Kaderliste · match · device-web-6.ax.txt (screenshot device-web-6.png, scratch only). Abweichung: dieser Schritt lief im Telefon-Format (iPhone 14), nicht breit; ich habe die Breite erst für Schritt 7 umgestellt.
  - web 7. Admin, Staff-/Kontenliste: Physio-Konto deaktivieren → Meldung „Zyklus-Freigaben an dieses Konto sind beendet, falls es welche gab.“ · saw Lokal Physio „deaktiviert“, Schaltfläche „Aktivieren“; Meldung unten: „Zyklus-Freigaben an dieses Konto sind beendet, falls es welche gab.“ · match · device-web-7.ax.txt (screenshot device-web-7.png, device-web-7b.png, scratch only)
  - web 8. Athletin, Telefon, /training/zyklus: Physio nicht mehr angeboten, keine Freigabe an den Physio, kein falscher Name, kein falscher Satz · saw Freigaben nur noch „Lokal Athletiktrainer / Athletiktrainer“ mit Detaildaten, Kontrazeptiva, Insights (alle aus); keine Zeile Physio; VBG „nicht freigegeben“; keine Meldung · match · device-web-8.ax.txt (screenshot device-web-8.png, scratch only)
  - web 9. Admin, Physio aktivieren; Athletin: Physio wieder angeboten, alle Freigaben an den Physio aus · saw Physio „Deaktivieren“ wieder, keine Meldung; Athletin: Lokal Physio angeboten, Detaildaten, Kontrazeptiva, Insights aus; VBG „nicht freigegeben“ · match · device-web-9.png (scratch only; Baum für diesen Schritt nicht als eigene Datei, Ausschnitt per Abfrage im Lauf)

Endstand: Alina Krause aktiv (Athletin angemeldet, Zyklus-Seite lesbar); Lokal Physio aktiv; Lokal Admin, Athletiktrainer und Athletin abgemeldet über die App (Abmelden).

Notizen (keine Befunde, Aufzeichnung):
  - Änderungen durch dieses Gerät: Alina deaktiviert und wieder aktiviert (Schritte 2, 4); Physio-Konto deaktiviert und wieder aktiviert (7, 9); Alinas Insights-Freigabe an den Physio neu gesetzt (5, wie vom Brief verlangt; Schritt 8 zeigt sie vorher als beendet). Athletiktrainer-Freigabe (Detaildaten) und VBG-Freigabe wurden nicht wieder gesetzt, sie sind nach dem Deaktivieren aus. Im Kader-Schritt (6) habe ich abgebrochen, es wurde nichts geändert.
  - Vollständige Seitenbäume (Schritt 2, 4, 6, 7, 8, 9) wurden nicht als komplette Datei gespeichert; die Dateien enthalten die Ausschnitte, die ich abgefragt habe, und Verweise auf die Screenshots. Die Schaltzustände (an/aus) stehen im Baum nicht; sie stammen aus den Screenshots.
  - Der Breiten-Viewport „iPad Pro“ ist im Werkzeug Hochformat (1024×1366); eine Querformat-Voreinstellung habe ich nicht gefunden.
  - Schritt 6 nennt die Schaltfläche „entfernen“ (Kader), nicht „deaktivieren“; die Frage bestätigt dieselbe Deaktivierung.
  - Gesamtwert: alle Erwartungen aus dem Brief trafen zu; keine Abweichung im Inhalt.

Pending lanes: android — kein Emulator auf diesem Lauf, nicht im Brief; ios — nur macOS-Simulator, nicht im Brief. Keine weiteren Lanes offen.
Blocked tool calls: none (kein Befehl wurde abgelehnt; sign-in-Helfer, Profil-Anlage und -Löschung liefen durch).

Aufräumen: Dev-Server (Task b6vp3wmxp, scripts/stack-env.sh npm run dev -- -p 3122) gestoppt; Tab geschlossen; Browser-Profil ath-yrj-device (12ef2554-c6d2-401d-906a-be2338360ad8) gelöscht. Scratch-Dateien in /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-yrj-r1/device/ bleiben liegen.

Tracker: keine Beads-Änderung durch mich; vorgeschlagen wird nichts.

## Nachtrag 30.12.2026: Gate B

HG hat den Merge am 30.12.2026 freigegeben („Ja“), samt der genannten Zusätze. Gemergt nach `entwicklung` als ce5ca5f; Endstand a7ac00d hat denselben Baum wie die gemeinsame Probe (evidence/sprint-2912/probe-zusammen.md).
