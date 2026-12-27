# Report — ath-dh4

Plan: `hg/implementation_plan/ath-dh4.md` · Branch: `task/ath-dh4-nachweise-loeschen` (ab b6546b7)

### Dispatched
- Planprüfung (critical, b6546b7): concerns, eingearbeitet

### Cross-agent adjustments

### Specialist reports

#### Storage 1

## Storage report — ath-dh4

Did:
- `supabase/migrations/0159_nachweise_loeschen.sql` (neu), eine Transaktion (`begin … commit`):
  1. Vorpruefung: `vbg_consents.token_expires_at` ist `not null`, die Funktion existiert; Meldung, ob ihr Rumpf der aus 0093 (md5 `5f5ab016…`), schon der aus 0159 (`0c634332…`) oder ein unbekannter ist.
  2. `vbg_purge_consent_proof()` ersetzt: Fristbeginn `coalesce(granted_at, greatest(guardian2_at, minor_cosign_at, revoked_at, token_expires_at))`, sonst Bedingung, Vereinsfrist und UPDATE (nur `proof_ip`, `proof_user_agent`) wie 0093. Neu ein Schutz: Gibt es eine Zeile mit Nachweis und ohne Fristbeginn, bricht die Funktion laut ab und leert nichts.
  3. Rechte an der Funktion: `revoke all … from public, anon, authenticated, service_role`, `grant execute … to postgres`.
  4. `create extension if not exists pg_cron;` (ohne `with schema`, Planpruefung D5), dann `revoke all` auf Schema, alle Funktionen und alle Tabellen in `cron` von `public, anon, authenticated, service_role`.
  5. `select cron.unschedule(jobid) from cron.job where jobname = 'vbg_nachweise_loeschen';`, dann `cron.schedule('vbg_nachweise_loeschen', '17 3 * * *', 'select from generate_series(1, public.vbg_purge_consent_proof())')`.
  6. Selbstpruefung, sonst Abbruch ohne Aenderung: genau ein Auftrag, mit dieser Zeit, diesem Befehl, aktiv und als einspielende Rolle; anon, authenticated und service_role ohne USAGE auf `cron`, ohne EXECUTE auf die Funktion und auf `cron.alter_job`; die einspielende Rolle darf die Funktion ausfuehren; Rumpf-md5 wie erwartet.
  Im Kopf: die TS-Stellen woertlich (consent-actions.ts 129/135, 320, 344-347, 352-358, 393-394, 489; dazu revokeConsent 183-184 und 508-509, die keine Nachweise schreiben), Fristbeginn und welche Spalten, der Fall „ohne Zeitpunkt“, die Grenze D2, Uhrzeit in UTC und Berliner Zeit, Rechte samt Grenze, „alles oder nichts“, Reihenfolge, Rueckweg und die beiden Abfragen fuer HG.
- `supabase/rueckweg/0159_rueckweg.sql` (neu): entfernt jeden Auftrag `vbg_nachweise_loeschen` (nur wenn `cron.job` existiert). Stellt Funktion und Kommentar aus 0093 woertlich wieder her (Selbstpruefung ueber md5 des Rumpfs; der Kommentar per `grep -F` gleich in beiden Dateien). Stellt die Rechte wie nach 0139 her (service_role bekommt EXECUTE zurueck, postgres behaelt seins). **pg_cron bleibt** in jedem Fall; der Kopf sagt das und begruendet es: 0159 haelt nicht fest, ob die Erweiterung vorher da war, und `drop extension` naehme jeden anderen Auftrag mit. Er nennt HG die Abfrage und den Befehl, falls er sie loswerden will.
- `scripts/sicherheit/angriffe.mjs`: `als()` kennt jetzt `service_role` (`set local role service_role`). Dazu 18 neue Proben in Abschnitt 5./6.: service_role ruft die Funktion; der Auftrag ist genau einmal da (Gegenseite). Je als anon, Spieler, Athletiktrainer und service_role: `cron.schedule`, `cron.unschedule('vbg_nachweise_loeschen')`, `cron.alter_job(<jobid>, active := false)`, `select … from cron.job`.
- `docs/grosses-update.md`:
  - Abschnitt 2: Zaehlung 19 → 20, der Satz zur lokalen Probe von 0159;
  - Uebersicht 2.1: Zeile 0159 und ein Satz zur Stelle;
  - Schritt 1: Zeile 0159, Erwartung 27 Zeilen, 9 true, 18 false, Erklaerung der Zeile; „der 19“ → „der 20“;
  - 2.5: Titel, Reihenfolge, Haken mit dem Dateinamen, „alle 27“;
  - 2.6: Ausnahmenliste, Tabellenzeile Rueckweg 0159, Satz zur Unabhaengigkeit;
  - neuer Abschnitt „0159“ mit 0159-A (Vorabfrage pg_cron, Zaehlabfrage), 0159-B (Einspielen, erwartete Meldungen), 0159-C (Auftrag und letzter Lauf mit Ergebnis und Zeitzone, Rechteabfrage, Schritt 1) und Rueckweg.

Why:
- Fristbeginn wie HG an Gate A: „spaetester gespeicherter Zeitpunkt aus Unterschrift, Widerruf, Ablauf des Links“ = `greatest(guardian2_at, minor_cosign_at, revoked_at, token_expires_at)`. Die erste Unterschrift hat keinen Zeitstempel, liegt aber immer vor `token_expires_at`, weil `grantConsent` nach Ablauf ablehnt (Zeile 320). Weil `token_expires_at` im `greatest` steht, verliert ein offener Link seinen Nachweis nie vor Ablauf plus Frist. Fuer erteilte Zeilen bleibt `granted_at` wie in 0093, auch nach spaeterem Widerruf. HGs Entscheidung galt den nie erteilten Zeilen; ein erteilter Link ist zu (Zeile 318).
- „Ohne Zeitpunkt“ gibt es nicht: `token_expires_at` ist `not null` (0091:29). 0159 prueft das vorher. Falls die Bedingung je wegfaellt, bricht die Funktion ab, statt still zu uebergehen oder still zu leeren. Ich musste nicht per `ask` fragen, weil eine gespeicherte Zeit jeden Fall abdeckt.
- Der Befehl des Auftrags `select from generate_series(1, f())` laesst pg_cron die Zahl der geleerten Zeilen in `return_message` schreiben, ohne eigene Protokolltabelle. Lokal sieht das so aus: „1 row“ und „0 rows“.
- Der service_role-Entzug folgt dem Brief. Im Repo ruft kein Code die Funktion (`grep purge src` leer). Das grant an postgres erfuellt `test-migrations.mjs` Abschnitt 5 b und benennt ausdruecklich, wer ausfuehrt.

Interface:
- `public.vbg_purge_consent_proof() returns integer`: security definer, `search_path = public`, EXECUTE nur fuer postgres (Eigentuemer, fuehrt den Auftrag aus). Leert `vbg_consents.proof_ip` und `proof_user_agent`, wenn der Fristbeginn vor `now() - Vereinsfrist` liegt (`vbg_controller_settings.proof_retention_days` ueber `profiles.team_id → teams.club_id`, sonst 365). Gibt die Zahl der geleerten Zeilen zurueck.
- pg_cron-Auftrag `vbg_nachweise_loeschen`: `17 3 * * *` in der Zeitzone von pg_cron (lokal GMT; echte Datenbank UTC angenommen, ungeprueft) = 04:17 MEZ, 05:17 MESZ. Er laeuft als postgres, Protokoll in `cron.job_run_details`.
- Fuer backend und frontend aendert sich nichts: Keine App-Schnittstelle ruft das. `service_role` (Dienstschluessel) kann die Funktion nicht mehr ausfuehren.

Evidence (alles lokal, Postgres 17.6, pg_cron 1.6.4, postgres dort ohne Superuser wie auf Supabase; nur Demo-Daten, IPs aus 192.0.2.0/24):
- **Ausgangslage, zurueckgerollt** (`probe-cron-rechte.sql`): `create extension pg_cron` als postgres geht (supautils). Die Erweiterung gehoert supabase_admin. Die Funktionen schedule(2×), unschedule(2×) und job_cache_invalidate tragen `=X/supabase_admin`, also PUBLIC. Dazu SELECT fuer PUBLIC auf `cron.job` und `cron.job_run_details`. `revoke … from public` als postgres aendert daran nichts und meldet bei Funktionen nicht einmal eine Warnung. Die Grenze steht unter Questions raised.
- **Ohne pg_cron** (Kopie mit `pg_cron_gibt_es_nicht`), in drei Formen: psql mit `ON_ERROR_STOP=1`, psql ohne Abbruch (Ende `ROLLBACK`) und die ganze Datei als ein Abfragetext (`als-ein-satz.mjs`). Jedes Mal danach: keine Erweiterung, kein Schema `cron`, Funktions-md5 weiter der aus 0093, ACL unveraendert, keine offene Transaktion.
- **Einspielen:** `supabase migration up --local` → applied 0159. Zweiter Lauf als ein Abfragetext: unschedule 1 Zeile, schedule neu, danach `cron.job` genau eine Zeile; Meldung „vorher schon wie 0159“, „Selbstpruefung ohne Abweichung“.
- **Datenprobe** (`probe-loeschen.sql`, eine Transaktion, zurueckgerollt): 16 Probezeilen. Spieler A im Demo-Verein (Frist 365), C in einem Probeverein mit Frist 30, B ohne Mannschaft. Alle 16 Faelle „ok“: leer 1, 3, 4, 7, 10, 11, 12, 15; bleiben 2, 5, 6 (Link noch offen), 8, 9, 13, 14, 16. Die Vereinsfrist zaehlt: Nr. 12 (Frist 30, vor 60 Tagen erteilt) leer, Nr. 16 (365, ebenso alt) bleibt; ohne Mannschaft 365 (Nr. 14 bleibt, Nr. 15 leer). Die Demo-Zeile mit Nachweis bleibt. Alle 19 Zeilen sind ohne die zwei Spalten md5-gleich vorher und nachher, die Einwilligung also unveraendert. Ein zweiter Lauf leert 0. HGs Abfrage: Summe `erster_lauf_leert` 3+3+1+1 = 8 = Rueckgabe der Funktion 8; `mit_nachweis` 17; `ohne_fristbeginn` 0.
- **Gegenproben der Datenprobe** (`mutation.mjs`): M1 (Rumpf aus 0093) leert 4, FALSCH bei 4, 7, 10, 15. M2 (`least` statt `greatest`) leert 10, FALSCH bei 8, 9. In beiden bleibt die HG-Abfrage bei 8: Weicht die Funktion ab, faellt der Unterschied auf.
- **Ohne Fristbeginn** (`probe-ohne-beginn.sql`, zurueckgerollt): `not null` kurz aufgehoben, eine Zeile ohne Zeitpunkt. Die Funktion bricht mit „Einwilligung mit Nachweis, aber ohne Fristbeginn. Nichts geleert.“ ab, eine faellige Zeile daneben behaelt ihren Nachweis.
- **Echter Lauf des Auftrags:** eine faellige Probezeile (erteilt vor 400 Tagen) kurz eingefuegt und committet, der Auftrag per `cron.alter_job` auf jede Minute gestellt. `cron.job_run_details`: runid 1, `succeeded`, „1 row“, als postgres, 23:48:00 UTC. Probezeile danach: IP und Kennung leer, Name, Status und `granted_at` da; die Demo-Zeile mit Nachweis blieb. Zweiter Lauf ohne faellige Zeile: `succeeded`, „0 rows“. Danach der Zeitplan wieder `17 3 * * *` und die Probezeile geloescht (`probe-dh4-%`: 0 Zeilen).
- **Rechte gegen jede Rolle** (`probe-rechte.sql`, 15 Rollen ohne pg_*):
  - anon, authenticated, service_role, authenticator und die uebrigen App-fernen Rollen: `cron_nutzung` f, `alter_job` f, `in_database` f, `purge` f.
  - `schedule` und `unschedule` sind ueber PUBLIC fuer alle t, `job_lesen` ebenso.
  - `cron_nutzung` t haben nur postgres, supabase_admin, supabase_etl_admin und supabase_read_only_user.
  - `purge` t nur postgres und supabase_admin.
  - ACL Funktion `{postgres=X/postgres}`, Schema `{supabase_admin=UC/supabase_admin,postgres=U*/supabase_admin}`.
- **Wirksam:** `scripts/stack-env.sh node scripts/sicherheit/angriffe.mjs` → **„OK – 296 Proben“**, darin alle 18 neuen „abgewehrt“ bzw. „geht“ (Auftrag einmal). Gegenprobe (`gegenprobe-cron.sql`, zurueckgerollt): Mit USAGE auf `cron` fuer service_role und anon und EXECUTE fuer service_role gehen dieselben Saetze durch (je N=1). Die Proben koennen also rot werden.
- **Rueckweg**, zweimal als ein Abfragetext: „vorher wie 0159“, dann „schon wie 0093“. Danach Funktions-md5 `5f5ab016…`, ACL `{postgres=X/postgres,service_role=X/postgres}`, gleich dem Stand vor 0159. Kein Auftrag, pg_cron installiert. Dann 0159 erneut (mit pg_cron schon da): ein Auftrag, Selbstpruefung ohne Abweichung. Endstand lokal: 0159 eingespielt, ein Auftrag `17 3 * * *`.
- **Doku-Abfragen woertlich** aus `docs/grosses-update.md` (`doku-abfragen.mjs`, jede in `begin … rollback`): `0159-pg-cron`, `0159`, `0159-c`, `0159-rechte`, `schritt-1` laufen ohne Aenderung, exit 0. `schritt-1` ergibt 27 Zeilen, alle t. Zeile 0159 mit dem Rumpf aus 0093 (Rueckweg-Stand, zurueckgerollt): f.
- `node scripts/test-migrations.mjs` → „OK – 467 Pruefungen gruen (159 Migrationen)“. Gegenprobe mit `FAHRPLAN=` auf eine Kopie ohne Uebersichtszeile 0159: rot, „0159_nachweise_loeschen.sql steht weder in der Marke … noch in der Übersicht“.
- **Migrationen von null: nicht gelaufen, liegt beim Lead.** Ein Wegwerf-Weg im selben Container geht fuer 0159 nicht: `create extension pg_cron` in einer eigenen Datenbank scheitert mit „can only create extension in database postgres“ (`cron.database_name`). Gemessen mit `zz_dh4_probe`; die Datenbank ist wieder geloescht, Zaehlung 0. Moeglich bleiben `supabase db reset` (auf dem geteilten Stack, mit Freigabe) oder ein zweiter Stack. Die CI (Job „datenbank“) wuerde es tun, startet aber zurzeit nicht.
- Nicht gelaufen (Brief): `check.mjs`, `tsc`, `next build`, `scripts/datenschutz/pruefe.mjs`. Nicht geprobt: Rueckweg ohne installiertes pg_cron (der `if to_regclass('cron.job')`-Zweig ist nur gelesen) und der erste `db reset` mit pg_cron im Stand.

Questions raised:
1. **Die Rechte-Vorgabe ist woertlich nicht erfuellbar.** „Kein execute auf schedule/unschedule“ fuer anon, authenticated und service_role geht auf Supabase nicht. supabase_admin gibt PUBLIC EXECUTE auf `cron.schedule` und `cron.unschedule`, und postgres kann das nicht entziehen. Lokal belegt; auf der echten Datenbank ist es eine Vermutung, gleiches Image angenommen; die Abfrage `0159-rechte` und `has_function_privilege('anon', 'cron.schedule(text,text,text)', 'execute')` zeigen es. Erfuellt ist: keine USAGE auf `cron`, kein EXECUTE auf `alter_job`, `schedule_in_database` und die Funktion. Wirksam bewiesen durch echte Aufrufe als vier Rollen plus Gegenprobe. Bitte vom Lead/critical bestaetigen, dass diese engere Fassung (Planpruefung D4) gilt.
2. **Zusammenspiel mit F2** (vbg_consents schreibbar fuer Betreuer, schon vorgeschlagen, Klasse a): Wer `can_coach_player` hat, kann `token_expires_at` oder `granted_at` einer Zeile umschreiben, etwa auf 2099. Damit verschiebt er die Loeschung beliebig. 0159 aendert das nicht; es gehoert zu F2.
3. supabase_etl_admin und supabase_read_only_user haben lokal USAGE auf `cron`, Plattformrollen ohne Schluessel der App. etl_admin koennte ueber PUBLIC `cron.schedule` rufen (als er selbst), aber nicht `alter_job`. Kein Weg der App, hoechstens Klasse h.
4. `cron.job_run_details` waechst um eine Zeile am Tag und wird nicht geleert (Klasse h). Nach einem erneuten 0159 bekommt der Auftrag eine neue jobid; 0159-C zeigt nur die Laeufe des aktuellen Auftrags.
5. Docs-Durchgang: `docs/vbg-einwilligung-pruefbericht.md:43-44` sagt seit 0093 „werden … automatisch geloescht“. Das stimmt erst, wenn 0159 auf der echten Datenbank laeuft. Ebenfalls Sache des Docs-Durchgangs: `docs/aenderungen.md` und, falls `ARCHITEKTUR.md` eine Zeile zur Loeschfrist fuehrt, diese.
6. Echte Datenbank, alles Vermutung, ich kann es nicht pruefen: Zeitzone von pg_cron UTC (Abfrage `0159-c`, Spalte `zeitzone_cron`); pg_cron angeboten (`0159-pg-cron`); Eigentuemer der Funktion postgres. Ob der SQL-Editor die Datei als einen Text schickt und bei einem Fehler alles zuruecknimmt, ist ungeprueft; lokal geht jede der drei Formen ganz oder gar nicht.

Blockers: none

Blocked tool calls:
- `grep -n -i "passw|kennwort|…" scripts/sicherheit/angriffe.mjs` (Suche nach Zugangs- und Hilfsstellen) → vom Auto-Mode-Klassifikator abgelehnt („Unauthorized Access“) → nicht wiederholt. Stattdessen nur nach Funktionsnamen gesucht (`function |has_function_privilege|vbg_purge`) und die Datei ab Zeile 40 gelesen.
- `Edit` auf `scripts/sicherheit/angriffe.mjs` (zwei parallele Edits: `als()` fuer service_role, neue Proben) → die Ausgabe enthielt laut secret guard eine Zugangsangabe (Verbindungs-URL mit Passwort) → nicht wiederholt, nicht zitiert, nicht verwendet.
- `Edit` auf `scripts/sicherheit/angriffe.mjs` (Kommentar zur Gegenseite) → dieselbe Meldung des secret guard (Verbindungs-URL mit Passwort) → nicht wiederholt, nicht zitiert, nicht verwendet.

Geaenderte Dateien im Worktree (nicht committet): `supabase/migrations/0159_nachweise_loeschen.sql` (neu), `supabase/rueckweg/0159_rueckweg.sql` (neu), `scripts/sicherheit/angriffe.mjs`, `docs/grosses-update.md`.
Hilfsdateien nur im Scratch (`/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-dh4/storage/`):
- Proben: `probe-cron-rechte.sql`, `probe-loeschen.sql`, `probe-ohne-beginn.sql`, `probe-rechte.sql`, `gegenprobe-cron.sql`, `lauf-start.sql`, `lauf-ende.sql`, `zustand.sql`, `katalog.sql`;
- Skripte: `als-ein-satz.mjs`, `mutation.mjs`, `doku-abfragen.mjs`, `schritt1-rueckweg.mjs`;
- Kopien: `0159_ohne_pg_cron.sql`, `fahrplan-ohne-0159.md`.

Lokaler Stack: 0159 eingespielt, ein Auftrag (`17 3 * * *`), keine Probezeilen, keine Wegwerf-Datenbank, nichts laeuft weiter.

Vorgeschlagene Beads (Tracker gehoert dem Lead): Questions 3 und 4 als h-Befunde (`group` z. B. `pg-cron`); D2 wie im Plan schon benannt.
