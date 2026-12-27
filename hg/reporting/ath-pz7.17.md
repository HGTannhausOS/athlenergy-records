# Report — ath-pz7.17

Plan: `hg/implementation_plan/ath-pz7.17.md`. Planprüfung: `evidence/ath-pz7.17/planpruefung-1.md`.

### Dispatched
- critical Planprüfung, 27.12.2026: concerns (10 b, 4 h), eingearbeitet
- storage 1, 27.12.2026: fertig
- critical Diff-Prüfung Runde 1 (deep), 27.12.2026: concerns (3 b, 6 h im Diff; 1 a außerhalb)
- storage 2 (Nacharbeit F2–F6, F9, F10), 27.12.2026: gestartet; F1 geht in den Doku-Durchgang, F7 ans Gerät
- Lead, Blocked tool calls: Secret-Guard hielt einen Brieftext an, der den gesperrten Statusbefehl der Datenbank-CLI wörtlich nannte; nichts ausgeführt, Text umformuliert

### Specialist reports

## Storage report — ath-pz7.17 (Durchgang 1)

Did:
- **`supabase/migrations/0154_leserechte_trainingstabellen.sql`** (neu): Die Leseregeln von topup_runs, warmup_completions, exercise_selections, exercise_settings, training_notes und pain_reports lauten jetzt `player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())` (Namen bleiben: topup_runs_select, warmup_completions_select, sel_select, exset_select, notes_select, pain_reports_select). `topup_runs_write` und `warmup_completions_write` (`for all`) sind in `_insert`, `_update` und `_delete` aufgeteilt; die Bedingung steht wörtlich da: `public.is_admin() and public.can_view_player(player_id)`. pain_reports bekommt keine Löschregel (F11). Aufbau wie 0153:
  - Selbstprüfung lesbare_spieler gegen can_view_player, mit Kontenauswahl wie 0153. Auf einer leeren Datenbank bricht sie nicht ab.
  - Sperren mit `lock_timeout 5s`.
  - Regelvergleich vorher/nachher (19 → 23 Regeln, Text aus pg_policies). Ein zweiter Lauf meldet „schon eingespielt“.
  - Im Kopf: Regeln mit Datei:Zeile, Zählabfrage, gemessene Zahlen.
- **`supabase/rueckweg/0154_rueckweg.sql`** (neu): stellt die 19 Regeln von vorher wörtlich wieder her, auch die beiden `for all`.
- **`supabase/migrations/0155_anon_ohne_rechte.sql`** (neu, F1–F5): eine Transaktion, alles in einem do-Block:
  - (0) Notice mit `current_user` und Superuser-Flag.
  - (1) Sicherung des Ist-Stands in `rechte_sicherung.vor_0155`, mit `on conflict do nothing`: rel, att, proc, defacl von postgres.
  - (2) Wirksame Rechte jeder Rolle außer anon vorher, in einer temporären Tabelle.
  - (3) Ausdrückliche Vergabe an authenticated und service_role nur dort, wo PUBLIC der einzige Weg war. Lokal: 0 Fälle.
  - (4) Entzug:
    - `revoke all on all tables/sequences/routines in schema public from anon, public`;
    - Spaltenrechte einzeln;
    - Standardrechte von postgres in public (Tabellen, Sequenzen, Funktionen, Typen für anon);
    - global (F4): Funktionen `revoke execute … from public`, dazu anon.
  - (5) Selbstprüfung, bricht ohne Änderung ab:
    - (a) keine andere Rolle verliert oder gewinnt etwas, außer den benannten Systemrollen, die EXECUTE nur über PUBLIC hatten;
    - (b) kein Eintrag für anon oder PUBLIC in relacl, attacl, proacl, nspacl (außer USAGE), typacl (außer USAGE), pg_default_acl von postgres (global und public; außer Typ-USAGE für PUBLIC); die globale f-Zeile muss existieren; anon ist Mitglied keiner Rolle;
    - (c) anon darf wirksam nichts.
  - Gemeldet, nicht geändert: Standardrechte von supabase_admin in public und von postgres in storage.
- **`supabase/rueckweg/0155_rueckweg.sql`** (neu, F6): spielt den gesicherten Stand je Objekt zurück. Verglichen wird nach Empfänger, Recht und Weitergaberecht; erst revoke, dann grant, dann eine Prüfschleife. Die Sicherung bleibt stehen.
- **`src/lib/supabase/selectIn.ts`** (F12): `selectIn`, `selectInBetween` und `selectAll` holen zuerst die erste Seite. Gezählt wird nur, wenn sie voll ist, danach kommen die übrigen Seiten gleichzeitig. Bisher lief die Zählung neben der ersten Seite, obwohl der Kopfkommentar schon „erst die erste Seite“ sagte. Die Überschrift im Kopf ist berichtigt.
- **`scripts/test-selectall.mjs`**:
  - Die Attrappe zählt Anfragen und Rückwege (`_anfragen`, `_runden`) und erkennt eine Zählung neben einer offenen Seite (`_zaehlungNebenSeite`). Mit `zaehlFehler` scheitert die Zählabfrage.
  - Die Fälle 0/999/1000/1001/2000/2500 laufen für alle drei Funktionen: alle Zeilen, keine doppelt, Anfragen/Rückwege.
  - 400 Werte unter 1000 Zeilen ergeben 3 Anfragen in Teilabfragen 150/150/100.
  - Ein Fehler der Zählabfrage wird geworfen.
  - Die alten Zeilen 192–194 sind umgestellt („eine Anfrage, ein Rückweg, keine Zählung“), nicht ergänzt.
  - `SELECTIN=<datei>` lässt dieselben Prüfungen gegen eine andere Fassung laufen.
- **`scripts/sicherheit/angriffe.mjs`**: neuer Abschnitt „0. Rechte von anon und PUBLIC“ (F10).
  - Zurückgerollt legt er als postgres eine Probetabelle, -sequenz, -sicht und -funktion an.
  - Er liest relacl, attacl, proacl, nspacl, typacl und pg_default_acl über `aclexplode`, dazu die Mitgliedschaft von anon und die wirksamen Rechte über `has_*_privilege`.
  - Gegenseite („geht“): Die Probe sieht Objekte, authenticated darf die neue Tabelle lesen und `lesbare_spieler()` ausführen.
  - Optionen: `--nur-rechte` und `--zusatz <datei.sql>` (Gegenproben).
- **`scripts/sicherheit/messwerte-rechte.mjs`**: Die sechs Tabellen sind in `TABELLEN` aufgenommen. Für exercise_selections und exercise_settings gibt es einen `nr`-Schlüssel ohne Datum: Jede Saatzeile bekommt einen eigenen Wert aus der Liste, jede angelegte Zeile den Wert dahinter, mit Abbruch, wenn die Liste zu kurz ist. Der Kopf ist angepasst.
- **`scripts/datenschutz/pruefe.mjs`** (F7, eine Zeile plus Kommentar): Die Q3.S-Konstruktion gibt anon in derselben zurückgerollten Transaktion `grant select on public.${tab}`. Den Teil `--bericht` habe ich nicht angefasst.
- **`scripts/test-migrations.mjs`**: neuer Abschnitt 5 „anon ohne Rechte“, mit Selbsttest (11 Fälle, heil und kaputt, jeder mit der erwarteten Meldung).
  - a) In der Übersicht 2.1 (Einspielreihenfolge) steht die Datei mit `revoke all on all tables in schema public from anon` nach jeder Datei, die anon oder PUBLIC etwas gibt (heute 0138 auf main, 0153 im Plan).
  - b) Ab der Nummer nach 0155 braucht jede `create [or replace] function public.X` (ohne Trigger-Funktionen) in derselben Datei `grant execute on function public.X`. Keine Anweisung gibt anon oder PUBLIC etwas, auch nicht über `alter default privileges` oder eine Rollenmitgliedschaft.
- **`docs/grosses-update.md`** (nur Abschnitt 2, nötig, damit `test-migrations` grün wird):
  - zwei Zeilen in 2.1 nach 0153: `| 0154 | Leseregeln der Trainingstabellen | frei, nach 0153 | 0138 | nein | \`0154_rueckweg.sql\` |` und `| 0155 | \`anon\` ohne Rechte | frei, **als letzte**; nach jedem erneuten Einspielen von 0138 oder 0153 noch einmal | 0153, 0154 | nein | \`0155_rueckweg.sql\` |`;
  - zwei Haken in 2.5 nach dem 0153-Haken, mit den Dateinamen, den erwarteten Meldungen und dem Satz zum erneuten Lauf. Den Rest der Doku zeigt der Abschnitt „Für den Docs-Durchgang“ unten.

Why:
- 0154 ist das Muster aus 0138/0153 für die sechs Tabellen, die noch je Zeile `can_view_player` fragen. Beide `for all`-Regeln mussten geteilt werden, sonst gälte die Prüfung je Zeile beim Lesen weiter. Die Schreibbedingung liegt in der Lesebedingung, also verliert niemand das Lesen; der Mengenvergleich zeigt 0 Abweichungen.
- 0155: Kein Weg der App braucht anon (Planprüfung). Das habe ich nachgeprüft:
  - Anmeldung: `loginToEmail` rechnet nur, `signInWithPassword` geht über die Auth-API.
  - Tokenseiten: Dienstschlüssel.
  - Neue Konten: Trigger, für den EXECUTE nicht geprüft wird.
  - Die Konten-Probe unten belegt alle drei Wege.
- Nummern: 0154 sind die Leseregeln, 0155 der Entzug, weil der Entzug nach 0153 als letzte Migration laufen muss (F1).
- selectIn: Unter 1000 Zeilen fällt die zweite Anfrage weg. Der Preis ist ein Rückweg mehr bei voller erster Seite (Zahlen unter Evidence).

Interface:
- **Leseregeln (0154):** topup_runs_select, warmup_completions_select, sel_select, exset_select, notes_select, pain_reports_select = `player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())`. Schreibregeln: `topup_runs_insert/_update/_delete`, `warmup_completions_insert/_update/_delete` = `public.is_admin() and public.can_view_player(player_id)`. Wer was sieht oder schreibt, bleibt gleich; Spalten und Tabellen auch.
- **Rechte (0155):**
  - anon hat in `public` kein Recht auf Tabellen, Sichten, Sequenzen, Spalten oder Funktionen. Ein Aufruf ohne Sitzung bekommt 42501, keine leere Liste.
  - PUBLIC führt in `public` nichts mehr aus.
  - **Neue Funktionen von postgres haben kein PUBLIC EXECUTE mehr (global, alle Schemata):** Jede neue Funktion braucht `grant execute on function public.X(...) to authenticated[, service_role]` in ihrer Migration; `test-migrations` prüft das ab 0156.
  - Neue Tabellen von postgres in public bekommen weiter die Standardrechte für authenticated und service_role (von der Probe belegt).
  - Neu: Schema `rechte_sicherung`, Tabelle `vor_0155(art, objekt, teil, acl aclitem[], gesichert_am)` als Sicherung für den Rückweg. RLS ist an, und anon, authenticated, service_role und authenticator haben kein Recht darauf.
- **selectIn/selectInBetween/selectAll:** gleiche Signatur und gleiche Zeilen. Unter 1000 Treffern je Teilabfrage (150 Werte) ist es 1 Anfrage statt 2.
- **Prüfwerkzeuge:**
  - `angriffe.mjs [--nur-rechte] [--zusatz <datei.sql>]`;
  - `test-selectall.mjs` mit `SELECTIN=<datei>`;
  - `messwerte-rechte.mjs` mit 15 Tabellen.
- **Reihenfolge zum Code:** 0154 frei, 0155 frei. Der Code braucht keine der beiden, und keine entfernt etwas, das der alte Code liest; die selectIn-Änderung ist unabhängig. Im Fahrplan: 0154 nach 0153, 0155 als letzte, nach jedem erneuten 0138/0153 noch einmal.

Evidence (alles lokal, Demo-Daten, Postgres 17.6, eingespielt als postgres, Superuser f):

- **0155 lokal** (nach 0153, vor 0154):
  - Lauf: COMMIT. „0 Rechte ausdruecklich gegeben“.
  - Benannte Ausnahmen: 25 Rollen verlieren je 33 Funktionen in public, die sie nur über PUBLIC hatten: authenticator, dashboard_user, pgbouncer, supabase_auth_admin, supabase_etl_admin, supabase_functions_admin, supabase_privileged_role, supabase_read_only_user, supabase_replication_admin, supabase_storage_admin und 15 pg_-Rollen.
  - Gemeldet, nicht geändert: „Standardrecht von postgres in storage“ und „von supabase_admin in public, Arten f,r,S, gibt anon oder PUBLIC Rechte“. Schluss: „anon und PUBLIC ohne Rechte in public; Selbstpruefung ohne Abweichung.“
  - Rechte-Abzug aller Rollen (eine Zeile je Recht), vorher → nachher: weg 5 539, neu 1 (`postgres * f postgres EXECUTE`, die globale Zeile). Bei authenticated, service_role, postgres und supabase_admin ändert sich nichts. anon behält nur USAGE auf das Schema public und auf Typen.
  - Ein zweiter und ein dritter Lauf (nach Rückweg und neu): gleiche Meldungen; der Abzug ist byte-gleich (`cmp` leer).
  - Gegenproben gegen die Selbstprüfung, jede brach ohne Änderung ab (Abzug danach byte-gleich zum Ausgangsstand):
    - M1, Entzug auf Routinen weggelassen → „71 Rechte von anon oder PUBLIC bleiben stehen“ (38 anon + 33 PUBLIC);
    - M2, nebenbei `grant select on profiles to dashboard_user` plus `revoke execute on can_view_player from authenticated` → „31 Rechte anderer Rollen haetten sich geaendert“, mit beiden Fällen in der Liste;
    - M3, globales Funktions-Standardrecht weggelassen → „Standardrecht postgres global f: keine Zeile, also PUBLIC EXECUTE eingebaut“.
- **Rückweg 0155:** „747 Rechte zurueckgestellt“. Mit node nachgerechnet: 83·8−1 + 38 + 33 + 12 + 1 = 747. „alle gesicherten Objekte wieder wie vor 0155“. Abzug danach gegen vorher: 31 295 gegen 31 295 Zeilen, weg 0, neu 0. Ein zweiter Lauf: „0 Rechte zurueckgestellt“. Danach ist 0155 erneut einspielbar.
- **0154:**
  - Lauf: „Selbstpruefung, 28 Konten geprueft, keine Abweichung“, „Regeln der sechs Tabellen umgestellt“. Ein zweiter Lauf: „0154 ist schon eingespielt: Regeln wie nach 0154, nichts geaendert“.
  - Zählabfrage aus dem Kopf: vorher `1 | 19 | 2 | 0 | 0`, nachher `1 | 23 | 0 | 0 | 6` (beides gemessen, das Vorher nach dem Rückweg).
  - Dauer eines ganzen Laufs: 467, 433 und 454 ms (mit docker exec).
- **Mengenvergleich `messwerte-rechte.mjs`**, aufgenommen nach 0155 und vor 0154 (F7):
  - Umfang: 14 Rollen, 15 Tabellen, 15 870 Proben, GRUEN.
  - Nach 0154 von Hand: „Regeln: anders (55 → 59 Policies) · Verglichen: 210 Lesemengen, 15660 Schreibproben; 0 Abweichungen · GRUEN“.
  - Mit allen Zugängen abgelaufen und inaktiv (`--zusatz`, zurückgerollt): Aufnahme vor 0154, Vergleich nach 0154: 0 Abweichungen.
  - Gegenprobe mit absichtlich zu weiter Leseregel auf topup_runs (`or player_id = <athlet_ohne>`): „ROT … 10 Abweichungen“, jede in der Form `<konto>|topup_runs|lesen: +1 {"athlet_ohne":1}` (Admins sahen die Zeile schon). Ein erster Gegenproben-Versuch mit einer Unterabfrage auf profiles blieb grün, weil die Unterabfrage selbst unter RLS läuft; das steht im Kommentar der Scratch-Datei.
  - Rückweg 0154 zweimal (NOTICE „does not exist, skipping“ beim zweiten Lauf), dann: „Regeln: gleich wie bei der Aufnahme … 0 Abweichungen“.
- **explain (analyze)** vor und nach 0154. Die Zeilen sind erzeugt und zurückgerollt: topup_runs 15 006, warmup_completions 29 930, exercise_selections 16 400, exercise_settings 1 804, training_notes 20 500, pain_reports 14 906. Median aus 5 Läufen, ms; die Formen stammen aus den Aufrufstellen.

  | Abfrageform | vorher | nachher | can_ im Plan vorher → nachher |
  |---|---|---|---|
  | topup loadData.ts:174 (Mannschaft, AT, 1000 Zeilen) | 456,5 | 6,4 | JA → nein |
  | topup loadData (Trainer) | 174,7 | 4,1 | JA → nein |
  | topup briefing/load.ts:139 (Athlet) | 1,1 | 0,0 | JA → nein |
  | warmup trainingDay.ts:110 (Athlet) | 0,2 | 0,0 | JA → nein |
  | exercise_selections trainingDay.ts:179 (Athlet) | 1,4 | 0,0 | JA → nein |
  | training_notes trainingDay.ts:191 (Athlet, ohne player_id) | 1,1 | 0,2 | JA → nein |
  | exercise_settings trainingDay.ts:279 (Athlet) | 1,4 | 0,0 | JA → nein |
  | pain_reports briefing/load.ts:412 (Athlet) | 0,1 | 0,0 | JA → nein |
  | pain_reports akteData.ts:233 (Physio) | 31,8 | 1,5 | JA → nein |
  | `select *` je Tabelle × AT/Trainer/Athlet (18 Formen) | 253,5 … 4 737,8 | 1,3 … 5,3 | JA → nein, in allen 18 |

  Zeilenzahlen je Form vorher und nachher gleich. Lokale Zeiten vergleichen zwei Stände und sagen nichts über die echte Datenbank.
- **selectIn:**
  - `node scripts/test-selectall.mjs` → „OK – 114 Pruefungen gruen“.
  - Gegenprobe mit der Fassung aus HEAD (`SELECTIN=<scratch>/selectIn-alt.ts`) → „42 von 114 fehlgeschlagen“. Rot sind genau Anfragen/Rückwege und „keine Zählung neben einer offenen Seite“; die Vollständigkeitsprüfungen bleiben bei beiden Fassungen grün, wie gewollt. Beispiele:
    - `selectAll 999: Anfragen/Rueckwege erwartet [1,1] erhalten [2,1]`;
    - `selectAll 1000: erwartet [2,2] erhalten [2,1]`;
    - `2500: erwartet [4,3] erhalten [4,2]`;
    - `400 Werte: drei Anfragen, keine Zaehlung erwartet [3,0] erhalten [6,3]`.
  - Abtausch (aus der Attrappe, Anfragen/Rückwege alt → neu):

    | Treffer je Teilabfrage | alt | neu |
    |---|---|---|
    | 0 | 2/1 | 1/1 |
    | 999 | 2/1 | 1/1 |
    | 1000 | 2/1 | 2/2 |
    | 1001 | 3/2 | 3/3 |
    | 2000 | 3/2 | 3/3 |
    | 2500 | 4/2 | 4/3 |
    | 10 096 (load_entries) | – | 12 Anfragen in 3 Rückwegen |

    Die Dauer eines Rückwegs habe ich nicht gemessen (lokal ohne Netzstrecke).
- **Rechteprobe `angriffe.mjs --nur-rechte`:** 4× abgewehrt, 3× geht, „OK – 7 Proben“. Gegenproben einzeln, jede mit der roten Zeile:
  1. `grant select (id) on public.profiles to anon` → `!!! OFFEN anon/PUBLIC in Rechtelisten … att|profiles.id|anon|SELECT` und wirksam `att|profiles.id|SELECT`.
  2. neue Sequenz plus `grant usage … to anon` → `rel|zz_gegen_seq|anon|USAGE`, wirksam `seq|zz_gegen_seq|USAGE`.
  3. `grant execute on function public.lesbare_spieler() to public` → `proc|lesbare_spieler()|PUBLIC|EXECUTE`, wirksam `proc|lesbare_spieler()|EXECUTE`.
  4. `alter default privileges for role postgres in schema public grant select on tables to anon`, dann die Probetabelle → `rel|zz_rechte_probe|anon|SELECT`, `rel|zz_rechte_probe_v|anon|SELECT`, `defacl|postgres public r|anon|SELECT`, wirksam 4 Zeilen.
  5. (zusätzlich) `grant authenticated to anon` → `mitglied|authenticated|anon|MEMBER`, wirksam 3 920 Zeilen.
  6. (zusätzlich) `alter default privileges for role postgres grant execute on functions to public` → `defacl|postgres * f|PUBLIC|EXECUTE (keine Zeile, also eingebauter Standard)` und `proc|zz_rechte_probe_f()|PUBLIC|EXECUTE`.

  Erster Lauf: 2 rote „geht“-Zeilen, weil die Probe selbst falsch verglich (`boolean || text` ergibt „true“, nicht „t“). Korrigiert, mit Kommentar im Code.
- **Konten-Probe (F8)**, `scripts/stack-env.sh node <scratch>/konto-probe.mjs`, über die Auth-API und supabase-js, Passwörter zufällig und nie ausgegeben, nach 0155: alle 18 Punkte ok, GRUEN.
  - Konto anlegen (Admin-API); das Profil legt handle_new_user an (Rolle player).
  - Anmelden; eigenes Profil lesen.
  - Passwort selbst ändern (`updateUser`), neu anmelden; Passwort durch Admin setzen, neu anmelden; das alte Passwort geht nicht mehr.
  - anon ohne Sitzung: profiles, wellness_entries, topup_runs und pain_reports → 42501; `rpc lesbare_spieler` und `rpc vbg_purge_consent_proof` → 42501.
  - Der Dienstschlüssel liest vbg_consents.
  - Konto löschen; das Profil ist weg (0 Zeilen).
- **`pruefe.mjs` (F7):** Ohne die neue Zeile lässt die Konstruktion anon nach 0155 nichts lesen. Belegt mit psql: RLS aus auf wellness_entries, `set local role anon`, `select count(*)` → `ERROR: permission denied for table wellness_entries`. Mit der Zeile, nach dem Reset: „Q3.S Selbstprobe ok: mit RLS aus sieht anon 3006 fremde Zeilen in wellness_entries.“, „… 36 fremde Zeilen in injury_phases.“, „Q0.4 Fingerabdruck gleich – alle Konstruktionen zurueckgerollt.“, Exitcode 0.
- **test-migrations:**
  - `node scripts/test-migrations.mjs` → „OK – 435 Pruefungen gruen (155 Migrationen)“; die 11 Selbsttestfälle des neuen Abschnitts sind darin.
  - Vor den Fahrplanzeilen rot mit genau den zwei erwarteten Meldungen (0154/0155 weder in Marke noch Übersicht; „0155_anon_ohne_rechte.sql fehlt in der Übersicht, 0153_leserechte_messwerte.sql gibt anon oder PUBLIC ein Recht“).
  - Gegenprobe am echten Fahrplan (Kopie mit 0155 vor 0153, `FAHRPLAN=…`) → „0155_anon_ohne_rechte.sql steht in der Übersicht vor 0153_leserechte_messwerte.sql, das anon oder PUBLIC ein Recht gibt – 0155 muss danach laufen“, 1 von 435 rot.
- **Von null an:** `supabase db reset` (Ausgabe in eine Datei im Scratch):
  - Alle 155 Migrationen liefen durch; „0154: keine Profile, die Selbstpruefung hat nichts zu pruefen.“; 0155 mit denselben Meldungen wie oben; „Finished supabase db reset“.
  - Danach `scripts/stack-env.sh node scripts/lokal-aufsetzen.mjs`, Ausgabe in eine Datei.
  - Stand am Ende: 155 Migrationen (max 0155), 86 Profile, 82 Spieler, 5 Mannschaften, 0154 und 0155 eingespielt. Nach dem Reset liefen Rückweg 0154 und 0154 noch einmal (Zählabfrage, siehe oben).
- **Schritt-1-Vorschläge lokal geprüft:** `m0154` und `m0155` (Text unten) beide `t`.
- **Gelaufene Prüfungen** (nach dem Reset, außer wo genannt):
  - `npx tsc --noEmit`: ohne Ausgabe, Exitcode 0.
  - `node scripts/check.mjs migrations`: GRUEN (auch nach der letzten Kopfänderung an 0154).
  - `node scripts/check.mjs selectall`: GRUEN.
  - `node scripts/check.mjs`: „GRUEN – tsc und 118 Testskripte (187.9 s)“.
  - `scripts/stack-env.sh node scripts/sicherheit/angriffe.mjs`: „OK – 114 Proben“.
  - `scripts/stack-env.sh node scripts/datenschutz/pruefe.mjs`: Exitcode 0, siehe oben.
- **Nicht gelaufen (nicht meine Schritte):** `next build`, device und Ladezeit im Browser. `messwerte-rechte.mjs` habe ich nach dem Reset nicht erneut aufgenommen: Die Demodaten haben neue IDs, die Aufnahme von vorher passt nicht mehr.

**Für den Docs-Durchgang (`docs/grosses-update.md`), fertig zum Einfügen:**
- Text in Abschnitt 2: „14 Migrationen“ wird zu 16 (Zeilen 24, 38, 50). 2.5 heißt dann „0133, dann 0153, 0154, 0155“ oder wird nach F1 zu einem eigenen Schritt nach 2.5. Meine zwei Haken bleiben dabei, wie sie sind, nur innerhalb von Abschnitt 2 und nach dem 0153-Haken von 2.5; `test-migrations` prüft die Reihenfolge in der Übersicht 2.1, nicht die Stelle der Haken.
- Schritt 1 (Abfrage `schritt-1`), zwei Zeilen, lokal beide `t` nach dem Einspielen:
  - `(select count(*) from pg_policies where schemaname = 'public' and position('lesbare_spieler' in qual) > 0 and tablename in ('topup_runs', 'warmup_completions', 'exercise_selections', 'exercise_settings', 'training_notes', 'pain_reports')) = 6 as "0154"`
  - `(not has_function_privilege('anon', 'public.lesbare_spieler()', 'execute') and not has_table_privilege('anon', 'public.profiles', 'select') and exists (select 1 from pg_default_acl where defaclrole = 'postgres'::regrole and defaclnamespace = 0 and defaclobjtype = 'f')) as "0155"`

  Vorher ist beides f (vor 0155 hatte anon EXECUTE auf lesbare_spieler aus 0138, lokal im Abzug gesehen; vor 0154 ist regeln_je_abfrage 0). Danach heißt es in 2.5 „alle 23 auf true“ statt 21.
- 0153-a2 bekommt einen Satz: „Vor 0155 `anon_exec t`; nach 0155 `f` (0155 entzieht es). Läuft 0153 nach 0155 noch einmal, danach 0155 noch einmal.“
- Zählabfragen: 0154: Abfrage im Kopf der Datei (Zeilen 70–88), Soll vorher `1 | 19 | 2 | 0 | 0`, nachher `1 | 23 | 0 | 0 | 6`. 0155: Abfragen a) und b) im Kopf der Datei (Rechte von anon/PUBLIC je Objekt mit Vergeber und Eigentümer; pg_default_acl; Erweiterungsobjekte in public), mit lokalen Erwartungswerten.

  Auf der echten Datenbank sind andere Werte möglich (Vermutung, nicht geprüft): andere Standardrechte, Erweiterungsobjekte in public, eine andere einspielende Rolle. Die Abfragen zeigen das vorher.
- Rückwege für 2.6:
  - `| 0154 | – | nichts; die Leseregeln fragen wieder je Zeile |`
  - `| 0155 | – | nichts; anon und PUBLIC haben ihre Rechte von vorher wieder (aus rechte_sicherung.vor_0155). **Nur mit 0155 vorher eingespielt**; bricht ohne Sicherung ab |`
  - Reihenfolge: Erst Rückweg 0155, dann Rückweg 0154 ist nicht nötig (unabhängig). Rückweg 0153 oder ein erneutes 0138/0153 → danach 0155 noch einmal.

Questions raised:
- **Standardrechte außerhalb von 0155** (gemeldet, nicht geändert, wie im Plan): supabase_admin gibt neuen Tabellen, Sequenzen und Funktionen in public Rechte für anon/PUBLIC, und postgres tut das im Schema storage. Ein Objekt, das supabase_admin in public anlegt (etwa über das Dashboard, Vermutung, ungeprüft), hätte wieder anon-Rechte. Die Probe in `angriffe.mjs` sieht das lokal (sie prüft jede Relation und Funktion in public, gleich welcher Eigentümer), die echte Datenbank aber nicht. Vorschlag: ein Befund-Bead, Klasse h (heute nicht erreichbar; kein geplanter Schritt legt dort Objekte an).
- **Datenschutz:** 0155 nimmt anon die Rechte auf alle Gesundheitstabellen. Bisher hielt allein RLS; das ist jetzt eine zweite Sperre. Die Konten-Probe und `pruefe.mjs` zeigen, dass dabei niemand etwas verliert, der es braucht. Eine Frage dazu ist offen geblieben: Läuft auf der echten Datenbank irgendetwas als anon, das ich lokal nicht sehe (Edge Functions oder Auth-Hooks im Dashboard)? Lokal ist beides aus; HG kann das im Dashboard prüfen. Vermutung: nein.
- **Für den Lead:** Skill `migration` §3 bekommt nach F4 die Regel: jede neue Funktion mit `grant execute on function public.X(...) to authenticated[, service_role]` in derselben Migration, ohne anon und PUBLIC, auch nicht über Standardrechte. `test-migrations` prüft das jetzt ab 0156. Zudem ist F13 (Prüfung 2 von test-migrations sucht `grant execute` über alle Dateien, `block_week_cells`) weiter offen; nach 0155 fällt ein solcher Fall erst live auf. Vorschlag: Befund-Bead, Klasse b, wenn die nächste Migration eine Funktion neu anlegt.
- Kriterium 5 (selectIn) gilt je Teilabfrage (150 Werte). Belegt: 400 Werte unter 1000 Zeilen = 3 Anfragen.

Blockers: none

Blocked tool calls:
- Drei Edit-Aufrufe an `scripts/sicherheit/angriffe.mjs` (Import von `readFileSync`, neuer Abschnitt 0, Korrektur des true/t-Vergleichs) → ihre Ausgabe enthielt laut Secret-Guard eine Zugangsangabe (eine Verbindungs-URL mit Passwort, die lokale aus Zeile 20 der Datei) → nicht wiederholt, nicht benutzt. Danach habe ich die Datei nicht mehr bearbeitet.
- `git show HEAD:src/lib/supabase/selectIn.ts --output=<scratch>/selectIn-alt.ts` hat eine leere Datei hinterlassen und den Inhalt auf die Konsole geschrieben. Das war keine Sperre. Ich habe die Datei mit einer Umleitung in denselben festen Dateinamen neu geschrieben.
- Sonst keine Sperren, auch vor der Kontextverdichtung keine festgehalten.

Leftovers:
- Lokale Datenbank: Schema `rechte_sicherung` mit `vor_0155`. Das ist gewollt, 0155 legt es an.
- `.lokal/konten.json` im Worktree hat `lokal-aufsetzen.mjs` neu geschrieben (nicht im Repo, nicht geöffnet).
- `selall-*`-Ordner in `$TMPDIR` von den Testläufen (so verhält sich `test-selectall` schon immer).
- Scratch-Dateien unter `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz717/storage/`:
  - Abzüge `abzug-1…6`, `messwerte-vor-0154*.json`;
  - Proben und Gegenproben: `gegen-*.sql`, `zusatz-abgelaufen.sql`, `konto-probe.mjs`, `messung.mjs`, `m1–m3.sql`, `selectIn-alt.ts`, `fahrplan-0155-vor-0153.md`, `zaehl-0154.sql`;
  - Logs: `reset.log`, `aufsetzen.log`, `pruefe-nach-reset.txt`.


### Review

## Critical review — ath-pz7.17
Reviewing: diff at 96cff9bceb1bbfe20e875f9857ee96028f52e9f3 (`git diff a58282d..HEAD`), depth deep, round 1
Verdict: concerns

Kurzfassung: Kein Fehler, den heute jemand erreicht, und keiner, der Rechte öffnet. Ich habe gegen den lokalen Katalog gelesen, und die Logik hält: 0154 ist gleichwertig (Regeln, Funktionen, Fremdschlüssel). 0155 lässt anon in `public` nichts, und der Rückweg stellt den Stand davor wieder her. Offen sind drei b-Punkte, die alle das große Update auf der echten Datenbank betreffen:
- Der Fahrplan-Schritt für 0155 ist dort so nicht abzuarbeiten.
- Der Zweig in 0155, der live am ehesten gebraucht wird (Schritt 3, ausdrücklich geben), ist lokal nie gelaufen.
- Die Selbstprüfung nimmt jedem Nicht-App-Konto stillschweigend jede Funktion, auch `supabase_auth_admin`.

Dazu Lücken in den Prüfungen (h), per Mutation belegt, und ein schon bestehender Fehler außerhalb des Diffs.

Findings:

  - F1 · `docs/grosses-update.md:311-328` (2.5), `:79-119` (Schritt 1), `:330-363` (2.6), `:24/38/50`, `:602-652` (0153-a2)
    Problem: Die neuen Zeilen zu 0154 und 0155 reichen für die echte Datenbank nicht aus. (1) Im 0155-Schritt fehlen die Vorher-Abfragen a) und b) mit ihren Erwartungen. Es fehlt die Halt-Regel „ich ≠ postgres oder ich_superuser t → nicht einspielen“. Es fehlt die Nachher-Abfrage (a, zweiter Teil: 0 Zeilen; b: globale f-Zeile `{postgres=X/postgres}`). All das steht nur im Kopf der SQL-Datei, und HG kopiert laut Fahrplan „Inhalt komplett“. Gerade hier sind andere Standardrechte, Eigentümer oder Vergeber auf der echten Datenbank möglich. (2) Als Erwartung nennt der Schritt nur die Schlussmeldung. 0155 meldet aber auch:
    - „N Rechte ausdrücklich gegeben“; lokal 0, live wahrscheinlich mehr, siehe F2;
    - je Systemrolle eine Zeile „Ausnahme: … führt N Funktionen nicht mehr aus“ (lokal 25 Zeilen);
    - „nicht geändert (außerhalb)“ für supabase_admin/public und postgres/storage.

    HG weiß nicht, welche davon in Ordnung sind. Ob der SQL-Editor NOTICE-Meldungen überhaupt anzeigt, ist ungeprüft (Vermutung: nicht verlässlich). Dann bleibt die Nachher-Abfrage die einzige Bestätigung. (3) Für 0154 fehlen die Zählabfrage (Soll vorher `1|19|2|0|0`, nachher `1|23|0|0|6`) und eine Dauerabschätzung wie bei 0153-a3: Die Selbstprüfung wächst mit Konten mal Profilen. (4) Der Widerspruch auf dem vorgesehenen Wiederholungsweg: 2.5 sagt „Läuft 0138 oder 0153 später noch einmal (Rückweg und erneut), danach 0155 noch einmal“. Die Vorab-Abfrage 0153-a2 erwartet aber `anon_exec t` und sagt sonst „nicht einspielen“ (Zeilen 628-629, 652). Nach 0155 ist der Wert f, und HG hält vor dem erneuten 0153 an. (5) Schritt 1 hat keine Zeilen für 0154 und 0155 („alle 21“). In 2.6 fehlen die Rückwege 0154 und 0155. Zeilen 24/38/50 sagen „14 Migrationen“, die Überschrift 2.5 lautet „0133, dann 0153“.
    Trigger: HG arbeitet 2.5 auf der echten Datenbank ab, oder er spielt 0153 nach 0155 noch einmal ein.
    Fix: Docs-Durchgang. Die Vorschläge im Storage-Bericht („Für den Docs-Durchgang“) für Schritt 1, 0153-a2, 2.6 und die Zahl 16 übernehmen. Zusätzlich: in 2.5 die Abfragen a)/b) aus dem Kopf von 0155 als `<!-- abfrage -->`-Blöcke mit Vorher- und Nachher-Erwartung, die Liste der erwarteten Meldungen (Schritt-3-Zeilen live möglich; Ausnahme-Zeilen; außerhalb-Zeilen), die Zählabfrage von 0154 mit Soll und eine Dauerformel für 0154.
    Owner: docs (Lead leitet weiter) · Class: b — der nächste geplante Schritt, das große Update, folgt diesem Fahrplan; ohne Vorher- und Nachher-Abfrage bleibt ein Rest bei anon auf der echten Datenbank unbemerkt, falls NOTICE nicht angezeigt wird, und der Wiederholungsweg hält an 0153-a2 an · In diff: yes (Zeilen 72-73, 317-327 sind neu; der Rest gehört in den Docs-Durchgang)

  - F2 · `supabase/migrations/0155_anon_ohne_rechte.sql:232-284` (Schritt 3, ausdrücklich geben)
    Problem: Der Zweig ist lokal kein einziges Mal gelaufen („0 Rechte ausdrücklich gegeben“; kein M1–M3 erreicht ihn). Lokal hat authenticated jedes Recht ausdrücklich, über das Standardrecht von postgres in public (`{…authenticated=X/postgres…}`). Auf der echten Datenbank ist das ungeprüft (Skill `migration` §3: Umstellung Oktober 2026). Kandidaten, die ohne eigenes `grant` angelegt wurden (per Node gezählt, `fn-grants.mjs`): `block_week_cells` (0127, drop + create), `block_day_fill` (0127), `cycle_staff_zustaendig` (0133/0141), `are_friends` (0139), `cycle_can_see` (0141). Hängen sie live nur an PUBLIC, muss genau dieser Zweig richtig sein. Sonst gilt: Ein Syntax- oder Logikfehler bricht 0155 als letzten Schritt des Updates ab (sicher, aber Stillstand), oder 5a meldet „authenticated … vorher t, nachher f“. Gelesen sieht die Syntax gültig aus (`grant execute on routine`, `grant X (spalte) on table`, `grant USAGE on sequence`). Ausgeführt hat sie niemand. Nebenbei: Kommt das Tabellenrecht nur über PUBLIC, erzeugt der Spaltenzweig für jede Spalte zusätzlich ein überflüssiges Spaltenrecht. Diese Spalten fehlen in der Sicherung (nur `attacl is not null`), also bleiben sie nach dem Rückweg stehen (wirksam gleich).
    Trigger: echte Datenbank ohne Standardrecht für authenticated auf Funktionen in public.
    Fix: eine lokale, zurückgerollte Probe (Storage). Vor 0155 per `--zusatz`-artiger Konstruktion entziehen: authenticated das ausdrückliche EXECUTE auf eine Funktion (z. B. `are_friends(uuid,uuid)`), ein Tabellenrecht, ein Spaltenrecht (eine der zwei Spalten mit `attacl`), USAGE auf eine Sequenz; dazu das Standardrecht von postgres in public für authenticated. Dann 0155: Erwartet „4 Rechte ausdrücklich gegeben“ (bzw. die genannte Zahl), 5a ohne Abweichung; danach Rückweg mit Abzug gleich dem Ausgangsstand. Ausgabe im Bericht. Den Spaltenzweig auf Spalten beschränken, deren Tabelle das Recht nicht schon bekommt.
    Owner: storage · Class: b — das große Update führt diesen Zweig auf der echten Datenbank wahrscheinlich zum ersten Mal aus · In diff: yes

  - F3 · `supabase/migrations/0155_anon_ohne_rechte.sql:318-340` (5a, Ausnahme)
    Problem: Die Ausnahme duldet JEDEN Verlust von EXECUTE bei jeder Rolle außer authenticated, service_role und postgres. Ob die Rolle das Recht wirklich nur über PUBLIC hatte (oder über anon), prüft sie nicht, und gemeldet wird je Rolle nur die Zahl, kein Funktionsname. Lokal zeigt die Liste `supabase_auth_admin` mit 33 von 48 Funktionen. Gibt es auf der echten Datenbank einen Auth-Hook in `public` (Dashboard → Authentication → Hooks; lokal keiner, `config.toml:285-293` auskommentiert), den GoTrue als `supabase_auth_admin` nur über PUBLIC ausführt, dann läuft 0155 grün durch, und danach scheitert jede Anmeldung. Vermutung: Es gibt keinen solchen Hook, ich kann es nicht prüfen. Diese Abfrage bestätigt oder widerlegt es, vor 0155 laufen lassen: `select p.oid::regprocedure from pg_proc p where p.pronamespace = 'public'::regnamespace and has_function_privilege('supabase_auth_admin', p.oid, 'EXECUTE') and not exists (select 1 from aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a where a.grantee = 'supabase_auth_admin'::regrole);` Dazu den Hook im Dashboard ansehen. Storage hat das als Frage an HG gestellt („Questions raised“), im Fahrplan steht es nicht.
    Trigger: echte Datenbank mit Postgres-Hook ohne ausdrückliches `grant … to supabase_auth_admin`.
    Fix: (a) In 5a für `supabase_auth_admin`, `supabase_storage_admin` und `authenticator` die verlorenen Funktionen mit Namen melden. Die Ausnahme auf Verluste beschränken, bei denen die Rolle vorher in keiner Rechteliste stand (wie im Ausdruck von Schritt 3). (b) Abfrage und Dashboard-Blick als Haken in 2.5, vor 0155 (F1).
    Owner: storage (a), docs (b) · Class: b — das große Update baut auf der Annahme „kein Hook hängt an PUBLIC“ auf, und die Selbstprüfung würde einen solchen Fall stillschweigend durchlassen · In diff: yes

  - F4 · `supabase/rueckweg/0155_rueckweg.sql:108-139, 147-188`
    Problem: Der Rückweg stellt die ganze Rechteliste jedes gesicherten Objekts zurück, alle Empfänger. Er beschränkt sich nicht auf anon, PUBLIC und das, was 0155 selbst gegeben hat. Ändert eine spätere Migration das Recht einer anderen Rolle auf ein gesichertes Objekt (z. B. 0156 entzieht authenticated eine Funktion), dann macht ein späterer Rückweg 0155 das still rückgängig, und seine Schlussprüfung verlangt es sogar. Dasselbe gilt für die Standardrechte von postgres. Für die Fälle aus dem Auftrag gilt: neue Objekte nach 0155 bleiben unberührt (richtig), ein zweiter Lauf von 0155 behält die Sicherung vor dem ersten Lauf (richtig), ohne Sicherung bricht der Rückweg ab (richtig). Gelöschte und neu angelegte Objekte gleicher Signatur bekommen die alte Liste. Für die heutigen Fälle (0145, 0153) ist das der Stand vor 0155, also gewollt.
    Trigger: eine Migration ab 0156 ändert ein Recht auf ein Objekt, das es vor 0155 gab, und danach läuft der Rückweg 0155.
    Fix: im Unterschied nur `grantee in (0, 'anon')` zurückstellen, dazu die Vergaben aus Schritt 3 (in der Sicherung mitschreiben und gezielt entziehen). Die Schlussprüfung entsprechend nur für diese Empfänger.
    Owner: storage · Class: h — braucht eine spätere Rechteänderung plus einen Rückweg; keine geplante Migration ändert heute solche Rechte · In diff: yes

  - F5 · `scripts/test-migrations.mjs:378-410` (Abschnitt 5)
    Problem: Die Prüfung hat drei Lücken, zwei davon per Mutation belegt. (a) Sie schaltet sich still ab: `entzug` sucht wörtlich `revoke all on all tables in schema public from anon`. Schreibt jemand in 0155 „from public, anon“, dann ist `entzug.length === 0`, `pruefeAnon` gibt `[]` zurück, und die Prüfung ist grün, ohne etwas geprüft zu haben. Der Selbsttest bleibt grün, weil er sein eigenes `R` mitbringt (gelesen). (b) Eine Funktion ohne Schemapräfix (`create or replace function probe_ohne_schema()`, ohne `grant`) wird nicht erkannt. Mutation V1 auf der Kopie: „OK“, Exitcode 0. (c) Eine Vergabe an `"anon"` in Anführungszeichen wird nicht erkannt. Mutation V2 (`grant select on public.profiles to "anon";`) auf der Kopie: Exitcode 0. Dynamisches SQL ist im Kopf benannt, das ist in Ordnung.
    Trigger: Umformulierung von 0155; eine Migration ab 0156 mit unqualifiziertem oder gequotetem Namen.
    Fix: den Entzug über den Dateinamen `0155_` finden und rot werden, wenn es ihn nicht gibt. Vor dem Vergleich `"` entfernen. `create function` ohne `public.` auch als Fund werten (oder ablehnen). Je ein Selbsttestfall für (a)–(c).
    Owner: storage · Class: h — Kontrolle könnte stärker sein; Rechte für anon fängt zusätzlich `angriffe.mjs` Abschnitt 0 im CI-Job `datenbank` · In diff: yes

  - F6 · `scripts/test-selectall.mjs:276-281`, `src/lib/supabase/selectIn.ts:162-164, 272-274, 363-365`
    Problem: Kein Test deckt einen Fehler auf einer späteren Seite ab (Zweig `Promise.all` nach der Zählung). Der vorhandene Fehlertest (`boom`) scheitert nur auf der ersten Seite von `selectAll`. Mutation M1: In allen drei Funktionen bekommen die späteren Seiten `.catch(() => [] as T[])`. Ergebnis: „OK – 114 Pruefungen gruen“, Exitcode 0. Eine halbe Menge käme also unbemerkt zurück, genau der Fehler aus v1.83.0. Der Code selbst wirft heute richtig (gelesen: `seite` wirft, `Promise.all` verwirft).
    Trigger: eine künftige Änderung, die Fehler auf Seite ≥ 2 verschluckt.
    Fix: Die Attrappe bekommt eine Option `seitenFehlerAb: 1000` (Fehler bei `from >= 1000`), und je Funktion wird geprüft, dass mit 2500 Zeilen geworfen wird.
    Owner: storage · Class: h — Testlücke, heute ohne Folge · In diff: yes

  - F7 · Plan „Änderungen nach der Planprüfung“ F12; Storage-Bericht „selectIn … Die Dauer eines Rückwegs habe ich nicht gemessen“
    Problem: Der Plan nimmt die zusätzliche Runde bei großen Abfragen nur hin, „wenn die Messung keine Seite deutlich langsamer zeigt“. Gemessen sind nur Anfragen und Rückwege an der Attrappe, keine Seite. Seiten, deren erste Teilabfrage voll ist (`load_entries` in `weekBoardServer.ts:343/403`, `trackerLoad.ts:230`; `estimated_1rm` in `compare/page.tsx:110`), warten jetzt Seite → Zählung → Rest statt (Seite ∥ Zählung) → Rest. Wie viel das ausmacht, ist ungeprüft. `zaehle.mjs` sieht Runden innerhalb von `selectIn` nicht, deshalb habe ich ihn nicht laufen lassen.
    Trigger: Gate B gegen die Bedingung aus F12.
    Fix: Gerät: `messe-browser.mjs` auf der Wochenansicht des Trackers mit Demodaten. Gibt es dort keine volle erste Seite, sagt der Bericht das, und die Bedingung gilt als nicht gemessen (HG entscheidet).
    Owner: lead (Gerät) · Class: h — nur Tempo · In diff: yes

  - F8 · `src/app/admin/progress/report-actions.ts:79-83`, `src/app/admin/progress/page.tsx:103-105` (outside the list, schon vorher so)
    Problem: Diese beiden Aufrufe von `selectAll` blättern über `diagnostics` mit `orderBy: "test_date"`, und das ist kein eindeutiger Schlüssel (viele Messungen je Testtag). Sind mehr als 1000 Zeilen sichtbar, sortiert Postgres gleiche Daten von Seite zu Seite beliebig. Eine Messung kann doppelt kommen oder fehlen, ohne Fehlermeldung. `selectAll` selbst warnt im Kopf davor („Ohne feste Reihenfolge …“, `selectIn.ts:307-311`). Der Diff ändert das nicht.
    Trigger: Admin oder Athletiktrainer mit mehr als 1000 sichtbaren Diagnostikzeilen öffnet die Analyse oder den Bericht. Vermutung, ich kann sie nicht prüfen; diese Abfrage bestätigt oder widerlegt sie: `select count(*) as zeilen, count(distinct test_date) as tage from public.diagnostics;` (mehr als 1000 Zeilen: erreichbar für einen Admin).
    Fix: `orderBy: "id"`, nach dem Laden nach `test_date` sortieren, falls ein Aufrufer die Reihenfolge braucht.
    Owner: frontend (`page.tsx`), backend (`report-actions.ts`) · Class: a — erreichbar, sobald ein Betreuer mehr als 1000 Diagnostikzeilen sieht (Kommentar in `selectIn.ts:285-296` hält das für realistisch); ob das heute so ist, ist die Vermutung oben · In diff: no

  - F9 · `src/lib/supabase/selectIn.ts:141-165` (und in beiden anderen Funktionen gleich; schon vorher so)
    Problem: Ändern sich Zeilen zwischen den Anfragen, kann eine Zeile fehlen oder doppelt kommen. Geblättert wird über Offset, sortiert über zufällige UUIDs (`["id"]`). Eine neue Zeile vor dem schon geholten Bereich schiebt eine Zeile auf die nächste Seite (doppelt), eine gelöschte zieht eine zurück (fehlt). Wird zwischen Zählung und letzter Seite gelöscht, antwortet PostgREST mit 416 und wirft. Das war vorher genauso. Neu ist nur, dass das Fenster eine Runde länger offen ist (Zählung jetzt nach der ersten Seite). Für 999, 1000, 1001 und 2000 ohne Änderung zwischendurch habe ich nachgerechnet und den Test gelesen: nichts fehlt, nichts doppelt, keine Anfrage hinter das Ende.
    Trigger: GPS-Import oder Erfassung während eine große Übersicht lädt.
    Fix: im Kopf von `selectIn.ts` benennen. Für die Tabellen mit Import gibt es eine Abhilfe, eine Abfrage oder RPC mit `jsonb` (Skill `migration` §4).
    Owner: storage · Class: h — selten, schon vorher so, und der Diff verschlimmert es nur um eine Runde · In diff: no

  - F10 · `scripts/sicherheit/angriffe.mjs` Abschnitt 0 (Zeilen 137, 149-153, 171), `0155_anon_ohne_rechte.sql:79, 294`, `0155_rueckweg.sql:127, 135`
    Problem: Kleinigkeiten. (a) Die Probe prüft, dass authenticated eine neue Tabelle lesen darf, aber nicht, dass authenticated eine NEUE Funktion ausführen darf. Seit 0155 ist das Standardrecht von postgres in public dafür der einzige Weg außer einem ausdrücklichen `grant`. (b) Der W-Teil kennt MAINTAIN nicht; der V-Teil fängt es über die Rechteliste ab. (c) Die Meldung nennt „4 Probeobjekte“, gezählt werden 3 Relationen (die Funktion steckt nicht in der Prüfung). (d) `quote_ident(grantee::regrole::text)` quotet ein zweites Mal, wenn ein Rollenname schon Anführungszeichen braucht (heute nicht der Fall). (e) Der Kopf von 0155 sagt „Ausgabe an Lukas“. Sonst heißt es im Fahrplan „an mich“.
    Trigger: —
    Fix: (a) `has_function_privilege('authenticated', 'public.zz_rechte_probe_f()', 'EXECUTE')` als „geht“-Fall; (b) MAINTAIN ab PG 17 aufnehmen; (c) Text oder Zählung angleichen; (d) `case when grantee = 0 then 'public' else grantee::regrole::text end`; (e) einheitlich formulieren.
    Owner: storage · Class: h — Kontrolle und Wortlaut · In diff: yes

Class closed: n/a

Evidence:
  - Punkt 1, 0154 (gelesen und gegen den lokalen Katalog abgefragt, nur `select` in zurückgerollter Transaktion):
    - Die Funktionsrümpfe `can_view_player`, `lesbare_spieler`, `coaches_team`, `is_admin`, `can_manage_player`, `can_treat_player`, `betreute_spieler`, `lesbare_spieler_kraft` habe ich aus `pg_get_functiondef` gelesen. `can_view_player` hängt außer an „selbst“ und `is_strict_admin` nur an `pl.team_id` (Trainerzweig über `me.team_id`, sonst `coaches_team(pl.team_id)` über `staff_teams`, bei NULL nur Admin). Kein Zweig prüft `access_until` oder `active`. Abgelaufener oder inaktiver Zugang kann sich also zwischen alt und neu nicht unterscheiden; Storage hat das zusätzlich mit allen Zugängen abgelaufen verglichen, 0 Abweichungen. `lesbare_spieler` fragt `can_view_player` einmal je Mannschaft (Vertreter ohne das eigene Konto, NULL eingeschlossen über `is not distinct from`) und nimmt das eigene Konto dazu. Für Admin, Trainer, AT, Physio, Athlet mit und ohne Mannschaft kommt dieselbe Menge heraus.
    - Alle sechs Tabellen haben `player_id not null` mit Fremdschlüssel auf `profiles(id) on delete cascade`. Es gibt also keine Zeile außerhalb von `profiles`, die ein Admin früher über `is_strict_admin()` sah und über `lesbare_spieler()` jetzt nicht mehr.
    - `pg_policies` nach 0154 (lokal): Die drei Teilregeln von `topup_runs` und `warmup_completions` haben wörtlich `(is_admin() AND can_view_player(player_id))`: insert als with check, update als using und with check, delete als using. Das ist dieselbe Bedingung wie die alte `for all`, und sie liegt in der Leseregel. Einen Weg, auf dem eine Rolle früher eine Zeile über eine Regel erreichte und heute nicht mehr, gibt es nicht: Lesen = alt `can_view` ∪ (`is_admin` ∧ `can_view`) = `can_view` = neu; Schreiben unverändert; `on conflict do update` braucht SELECT-, INSERT- und UPDATE-Regeln, alle gleichwertig. `pain_reports` hat weiter keine Löschregel. RLS ist auf allen sechs an.
    - Selbstprüfung: Ihre Kontenauswahl ist dieselbe wie in 0153 (dort mutationsgeprüft, Skill `migration` §3). Zusammen mit dem Regelvergleich (Stand vor ODER nach, sonst Abbruch) fängt sie eine falsche `lesbare_spieler()` und abweichende Regeln auf der echten Datenbank. Den Vergleich der Zeilenmengen leistet `messwerte-rechte.mjs` (Gegenprobe mit zu weiter Regel rot, laut Bericht).
  - Punkt 2, 0155 (gelesen und lokal abgefragt):
    - Wege ohne Anmeldung, im Code nachgelesen: Middleware fragt nur `getClaims()` (`lib/supabase/middleware.ts:75`); `/login` nur `signInWithPassword` (`login/page.tsx:22`); `layout.tsx` ohne Supabase. `src/app/page.tsx` fragt `profiles` erst nach `getUser()`. Route-Handler gibt es nur zwei: `auth/signout` (nur Auth) und `einwilligung/[token]/beleg` (Dienstschlüssel). Trigger auf `auth.users` gibt es nur einen (0001:150-152 → `handle_new_user`, security definer). In den Migrationen kein `cron.`, kein `pg_net`, kein `create extension`, keine Erweiterungsfunktion (nur `gen_random_uuid`, eingebaut in `pg_catalog`). In `supabase/` kein Edge-Functions-Ordner. Ergebnis: Nichts im Repo läuft als anon oder braucht EXECUTE über PUBLIC. Echte Hooks oder Edge Functions im Dashboard sind ungeprüft (F3).
    - Katalog lokal: Abfrage a) aus dem Kopf von 0155, Rest-Teil → 0 Zeilen. `pg_default_acl`: `postgres|*|f|{postgres=X/postgres}` vorhanden. `postgres|public|r,S,f` nur postgres, authenticated, service_role. supabase_admin gibt anon in public, graphql, graphql_public, supabase_functions weiter alles (gemeldet, nicht geändert). postgres/storage gibt anon alles (gemeldet). Ereignis-Trigger: nur die sechs von supabase_admin (graphql, pgrst, pg_cron, pg_net), keiner vergibt Rechte an neue Tabellen in public. `supabase_auth_admin` führt 0 von 48 Funktionen in public aus.
    - Folgen der globalen Rücknahme für postgres, nach Lesart: (1) Erweiterungen: Eine künftige Erweiterung, deren Funktionen postgres anlegt (auch über `ALTER EXTENSION … UPDATE`), hat kein PUBLIC-EXECUTE mehr. Auf der gehosteten Supabase legt supautils privilegierte Erweiterungen vermutlich als supabase_admin an, dann wirkt die Rücknahme dort nicht; ungeprüft. Im Kopf von 0155 ist das benannt. (2) auth und storage: Deren Funktionen legen supabase_auth_admin und supabase_storage_admin mit eigenen Standardrechten an, also unberührt. (3) Eine spätere Funktion von postgres in public: EXECUTE für authenticated nur noch über das Standardrecht in public (lokal vorhanden, live ungeprüft) oder ein ausdrückliches `grant`. Das verlangt `test-migrations` ab 0156 (Lücken F5).
    - Wenn die echte Datenbank anders ist: Andere Standardrechte von postgres in public oder global werden entzogen und in 5b geprüft. Standardrechte anderer Rollen oder Schemata werden nur gemeldet, und 0155 läuft weiter. Ein Objekt eines anderen Eigentümers oder Vergebers mit anon/PUBLIC (z. B. supabase_admin): REVOKE wirkt nicht (WARNING), dann bricht 5b ab → Halt, nichts geändert. anon als Mitglied einer Rolle → 5b bricht ab. PG < 17: MAINTAIN ist abgefangen. Alles steht in einem `do`-Block innerhalb von `begin … commit`; ein Abbruch in der Mitte lässt nichts zurück, auch nicht Schema und Sicherung.
  - Punkt 3, Rückwege: `0154_rueckweg.sql` gelesen. Er stellt die 19 Regeln wörtlich wieder her (Text gegen `soll_vorher` in 0154 verglichen) und darf zweimal laufen. `0155_rueckweg.sql` gelesen (F4). Die Sicherung lokal: `rechte_sicherung.vor_0155` mit `relacl {postgres=arwdDxtm/postgres}`, RLS an, Schema nur postgres. `has_table_privilege` und `has_schema_privilege` sind f für anon, authenticated, service_role, authenticator und dashboard_user; t für `supabase_read_only_user` (Mitglied von pg_read_all_data). Inhalt sind Rechtelisten, die ohnehin in `pg_catalog` für jeden lesbar sind, also kein Befund. Zeilen: rel 83, proc 48, att 2, defacl 9. Ihr Nachrechnen „747“ habe ich mit Node bestätigt (663 + 38 + 33 + 12 + 1).
  - Punkt 4, selectIn: Code gelesen. Anfragen und Runden nachgerechnet: 0 → 1/1; 999 → 1/1; 1000 → 2/2 (Zählung = 1000, `seiten−1` = 0); 1001 → 3/3; 2000 → 3/3; 2500 → 4/3. Die Zählung startet erst nach `await seite(0)` und nur bei voller Seite; das stimmt mit dem Kopfkommentar. Fehler der Zählung: `anzahl` wirft mit Präfix `table: `, das `catch` reicht ihn weiter; nur Nicht-Datenbankfehler fallen auf das Blättern nacheinander zurück, das trotzdem vollständig ist. Fehler späterer Seiten werfen (F6: ungetestet). Eigenes `limit` können Aufrufer nicht übergeben (Signatur). Die Sortierung `load_entries` enthält überall `session_no` (seit 0152). `selectAll` auf `diagnostics` sortiert nach `test_date` → F8.
    Mutationen auf Kopien von `selectIn.ts` im Scratch-Ordner, über `SELECTIN=<datei> node scripts/test-selectall.mjs`, je ein Lauf:
    - M1 (spätere Seiten verschlucken Fehler): „OK – 114 Pruefungen gruen“, Exitcode 0 → F6.
    - M2 (`Math.floor` statt `Math.ceil`): Exitcode 1, rot bei „alle 2350 Zeilen kommen an (erwartet 2350, erhalten 2000)“ und „eine Seite, eine Zaehlung, zwei weitere Seiten (erwartet 4, erhalten 3)“. Danach brach das Skript mit `TypeError … log[3].n` in Zeile 174 ab, die späteren Prüfungen liefen also nicht. Rot ist es trotzdem über den Exitcode, und `check.mjs` liest den.
  - Punkt 5, Prüfungen:
    - `angriffe.mjs` Abschnitt 0 maskiert gelesen (`sed` mit ausgeblendeten URLs). Er liest relacl, attacl, proacl, nspacl, typacl und `pg_default_acl` von postgres, dazu Mitgliedschaften und wirksame Rechte, und legt neue Objekte an; die Gegenseite „geht“ ist da. Die sechs Gegenproben laut Bericht habe ich nicht selbst laufen lassen (Auftrag). Lücken: F10. Zu grün, obwohl falsch: Standardrechte von supabase_admin in public sieht er nicht (benannt). Ein Objekt, das supabase_admin in public anlegt, fiele lokal auf, live nicht.
    - `messwerte-rechte.mjs`-Diff gelesen. Die `nr`-Schlüssel für exercise_selections und exercise_settings vermeiden 23505 beim Anlegen und beim Verschieben (Verschieben setzt `player_id` auf ein Subjekt mit anderem Listenindex). Abbruch, wenn eine Liste zu kurz ist. Aufnahme nach 0155, deshalb keine erwarteten Abweichungen bei anon (F7 der Planprüfung erledigt).
    - `test-migrations.mjs` Abschnitt 5: Kopie des Worktrees im Scratch-Ordner (`kopie/`). Dort im Fahrplan der Kopie Zeile und Haken für eine Probe `0156_probe.sql`. Basislauf mit heiler 0156 (Funktion mit `grant`): Exitcode 0. V1 (Funktion ohne Schema, ohne `grant`): Exitcode 0. V2 (`to "anon"`): Exitcode 0 → F5. Die Gegenprobe zur Reihenfolge (0155 vor 0153) hat Storage gemacht; nicht wiederholt.
    - `test-selectall.mjs`: siehe Punkt 4.
    - `pruefe.mjs` Q3.S: Die Konstruktion gibt anon in derselben zurückgerollten Transaktion `select`. Gemessen wird weiter der Zeilendurchgriff bei abgeschaltetem RLS; die Probe hat Zähne (f = 0 → FAIL). Nur 42501 zählt als „verweigert“ (`pruefe.mjs:190`).
    - `konto-probe.mjs` (Storage-Scratch) gelesen: Die Probe läuft über die Auth-API (`auth.admin.createUser`, `updateUser`, `updateUserById`, `deleteUser`). anon wird auf 42501 geprüft (genauer Code), nicht nur auf „irgendein Fehler“. Sie liegt nur im Scratch; als Beleg zu Kriterium 3 gehört sie in den Belegordner (Konvention D; sie enthält keine Zugangsdaten, die Passwörter sind zufällig).
  - Punkt 6, Fahrplan: gelesen. Reihenfolge in 2.1 und 2.5: 0153 → 0154 → 0155 → Schritt 1. Die Regel „nach erneutem 0138/0153 noch einmal 0155“ steht in 2.1 und 2.5. Die Rückwege der übrigen Migrationen legen keine Funktion ohne eigenes `grant` an (grep in `supabase/rueckweg/`: nur 0152 legt neu an, mit `revoke … from public, anon` und `grant … to authenticated`), und keiner gibt anon etwas. Lücken: F1.
  - Funktionen mit und ohne `grant` in 0127 und 0133–0155: `fn-grants.mjs` im Scratch-Ordner, Ausgabe im Verlauf (F2).
  - Repo unverändert. `git diff --exit-code` ohne Ausgabe, Exitcode 0; `git status --untracked-files=all --short` ohne Ausgabe. Geschrieben habe ich nur im Scratch-Ordner.

Not checked:
  - Keine Schreibprobe auf der lokalen Datenbank (Auftrag). Deshalb keine eigene Mutation der Selbstprüfungen von 0154 und 0155 und kein Lauf von Schritt 3 (F2). Für M1–M3, die sechs Gegenproben und die Konten-Probe gelten die Angaben im Storage-Bericht; die Skripte habe ich gelesen, nicht wiederholt. `angriffe.mjs`, `messwerte-rechte.mjs` und `pruefe.mjs` nicht laufen lassen (Auftrag).
  - Die echte Datenbank: Standardrechte, Eigentümer, Vergeber, Hooks, Edge Functions, Postgres-Version, Rolle des SQL-Editors, ob er NOTICE anzeigt.
  - `next build`, Gerät, Ladezeit im Browser (F7). `zaehle.mjs` nicht gelaufen (sieht keine Runden in `selectIn`).
  - `storage/gegen-*.sql`, `messwerte-vor-0154*.json` und die Abzüge im Storage-Scratch nicht einzeln geöffnet.
  - Alle übrigen Aufrufstellen von `selectIn`/`selectInBetween` auf eindeutige Sortierung: nur die großen (`load_entries`, `estimated_1rm`, `loadData.ts`, VBG-Export) und alle drei `selectAll` gelesen.
  - Statistik, Compliance-Register: nicht Gegenstand.

Blocked tool calls: none. Kein Aufruf wurde verweigert, und keine Ausgabe enthielt laut Guard eine Zugangsangabe. `angriffe.mjs` habe ich nur mit `sed` gelesen, das jede URL ausblendet.

Leftovers (alle im Scratch-Ordner `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz717-crit/critical/`): `kopie/` (Kopie des Worktrees ohne `node_modules`, `.git`, `.next`, `.lokal`; darin `supabase/migrations/0156_probe.sql` als V2 und die zwei Probe-Zeilen in `docs/grosses-update.md`), `selectIn_m1.ts`, `selectIn_m2.ts`, `m1.txt`, `m2.txt`, `tm-basis.txt`, `tm-v1.txt`, `tm-v2.txt`, `fn-grants.mjs`. Außerdem zwei `selall-*`-Ordner in `$TMPDIR` von den beiden Läufen von `test-selectall.mjs` (so verhält sich das Skript immer).
