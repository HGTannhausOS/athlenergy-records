## Storage report — ath-04b (Durchgang 2)

Did:
- `docs/grosses-update.md` (Fahrplan), alles, was Storage 1 unter „NICHT erledigt“ nennt:
  - Abschnitt 2: 20 → **21 Migrationen** (drei Stellen), Reihenfolge „0160 nach dem Code und nach 0158, 0159 zum Schluss“, Absatz „0160 kam danach dazu“ mit den lokalen Läufen aus Durchgang 1 (drei weitere Läufe, Kette 0160 → Rückweg → Rückweg → 0160).
  - 2.1 Übersicht: Zeile **0160** zwischen 0158 und 0159 („nach dem Code, nach 0158, vor 0159; direkt davor 0160-A“; Rückweg „öffnet ath-04b wieder, vor dem alten Code“). Absatz unter der Tabelle: warum nach dem Code, unabhängig von 0158/0159, gibt anon/PUBLIC nichts (kein erneutes 0155), warum vor 0159 (E12), erneutes 0091 → 0160 noch einmal.
  - 2.2 Schritt 1: neue Zeile `('0160', …)` in der Abfrage (keine Schreibregel, kein Tabellen-SELECT, `status` lesbar, `token` nicht); Erwartung **28 Zeilen, 9 true, 19 false**, false bei 0151–0160; Erklärung der Zeile; Tabelle „Was tun“: neue Zeile „0160 steht auf true → Halt“ (alter Code legt dann keinen Link an, kann nicht widerrufen); „eine andere der 21“.
  - 2.5 Schritt 4: Überschrift und Reihenfolge **0133, 0157, 0153, 0154, 0155, 0158, 0160, 0159**, „die Abfrage 0160-A vor 0159“; neuer Haken für 0160 (erst nach Schritt 3, Ergebnis 0160-A an Claude, bevor 0159 läuft, unabhängig davon, ob 0159 durchläuft); „alle 28 auf true“.
  - 2.6 Rückwege: 0160 zu den Ausnahmen, die zu 2.7 gehören und VOR dem alten Code laufen; Tabellenzeile 0160 (Voraussetzung Sicherung, was wieder offen ist, lokal 36 Änderungen = 21 Spaltenrechte weg + 15 Tabellenrechte zurück); Absatz: Rückweg 0160 braucht kein erneutes 0155, unabhängig vom Rückweg 0155 (beide Reihenfolgen geprobt), und **Rückweg 0155 gibt anon auch auf beiden VBG-Tabellen alle Tabellenrechte zurück, auch TRUNCATE**, dann 0160 noch einmal (geprobt).
  - 2.7 Code zurück: neuer Schritt **2b** „Rückweg 0160 vor dem alten Code“, mit Grund (alter Code schreibt mit Nutzerzugang; alte `page.tsx` liest `select("*")` und übergeht den Fehler, f64c2a8 Zeilen 86–94 – aus dem Code gelesen, nicht ausprobiert).
  - Neuer Abschnitt **„## 0160 – VBG-Einwilligung nur über den Link (ath-04b)“** (nach „0159“): was sich ändert, Reihenfolge, Grenzen; **0160-A** mit der Abfrage `<!-- abfrage: 0160-auffaellig -->` **wörtlich**, ohne Platzhalter (Zeichen für Zeichen gleich `auffaellig.sql` aus Durchgang 1, 6111/6111 Zeichen, maschinell verglichen); Erwartung und Deutung („Grund hinzusehen, kein Beweis“, „überall 0 ist kein Freispruch“, Fall „0159 lief schon“, Fall „Spalte fehlt“); Tabelle **E01–E24 je mit der wörtlichen Codezeile** (consent-actions.ts Stand ath-04b, vbgConsent.ts:116, 0091:39, 0093:85) und der Feststellung, dass die schreibenden Zeilen in v1.24.0 (ba43649) gleich standen (mit `git grep` verglichen); „Was die Abfrage nicht sieht“ (gelöschter Widerruf des Vereins, teilweise unterschriebene auf erteilt, sorgfältig nachgebaut, offene ohne Unterschrift nur über E12 und nur vor 0159, Export nicht sichtbar); „Fehlalarme“ (Zeilen von HG, E19 bei gescheiterter Nachweiszeile – Zeilen 577–578/584, E12 ohne Kopfzeilen, Uhren-Spielraum 10 min = Konvention, UTF-16 gegen Zeichen); lokale Belege aus Durchgang 1; **0160-B** Rechte vorher (neue Abfrage `0160-rechte`, wirksame Rechte je Rolle, Tabelle und Spalte, plus Regeln); **0160-C** Einspielen (erwartete Meldungen, Abbruchfälle, zweiter Lauf); **0160-D** Prüfen (dieselbe Abfrage, erwartete 8 Zeilen als Tabelle, Schritt 1 Zeile 0160; ausdrücklich KEIN Probe-Anfordern/-Widerruf in der echten App); Rückweg mit erwarteten Meldungen und Ausnahmen („keine Sicherung“, „Regeln nicht wie in 0091“ wegen Suchpfad, nach Rückweg 0155).
- `scripts/datenschutz/pruefe.mjs` Q1: `has_table_privilege` → `has_any_column_privilege` für anon/authenticated SELECT/INSERT (4 Ausdrücke) und ein Kommentar mit Anlass. Befund aus Durchgang 1 (Klasse h) damit gebaut, mit Gegenprobe (unten).
- 0160, Rückweg, angriffe.mjs: **nicht geändert**. Keine Prüfung zeigte einen Defekt, der eine Änderung verlangt (zum Rückweg siehe Befund unten, nicht geändert).

Why:
- Der Fahrplan ist die Stelle, von der HG kopiert: Die Abfrage steht dort selbst, und weil jede Abweichung den Beleg aus Durchgang 1 ungültig machte, ist sie maschinell gegen die geprüfte Datei verglichen statt abgetippt.
- 0160-A direkt vor 0160 (und damit vor 0159): spätester Zeitpunkt, an dem noch über die Schnittstelle gefälscht werden konnte, und vor dem ersten Lauf, der IP/Browser leert (Planprüfung F2).
- Die Schritt-1-Zeile prüft vier Merkmale statt eines, damit ein halb eingespielter Stand (Regeln weg, Rechte nicht) false bleibt; ob alle Rechte stimmen, sagt 0160-D.
- Den Satz „unabhängig vom Rückweg 0155, beide Reihenfolgen“ (Kopf des Rückwegs) habe ich nicht übernommen, ohne ihn zu prüfen; die Prüfung fand dabei, dass Rückweg 0155 anon auf den VBG-Tabellen alles zurückgibt (steht jetzt im Fahrplan).
- pruefe.mjs: Seit 0160 gibt es eine Tabelle mit Spaltenrecht ohne Tabellenrecht; Q1 hätte sie als „liest nicht“ gezeigt (Prüfwerkzeug, das freundlicher antwortet als die Wirklichkeit). Die Docs-Rolle dieses Plans fasst `docs/datenschutz/gesundheitsdaten.md` an; deklariert sie `vbg_consents`, stimmt Q1 jetzt.

Interface: unverändert gegenüber Durchgang 1. `vbg_consents`: `authenticated` liest nur id, player_id, scope, status, token_expires_at, granted_at, signer_name, signer_relation, revoked_at, revoked_note, created_by, created_at, text_id, guardian2_name, guardian2_relation, guardian2_at, sole_custody, minor_cosign_name, minor_cosign_at, purposes, revoked_by (Zeilen nach `vbg_consents_select`); `select *` und token, revoke_token, proof_ip, proof_user_agent: permission denied; kein INSERT/UPDATE/DELETE/TRUNCATE für PUBLIC, anon, authenticated. `vbg_export_log`: authenticated nur SELECT (Zeilen nach `vbg_export_log_select`). service_role und postgres unverändert. Neue Fahrplan-Abfragen: `0160-auffaellig`, `0160-rechte`, Schritt-1-Zeile `0160`. `pruefe.mjs` Q1: Spalten `anon_select|anon_insert|auth_select|auth_insert` heißen gleich, bedeuten jetzt „Recht auf die Tabelle oder wenigstens eine Spalte“.

Evidence (alle Dateien in /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-04b/storage/):

1. `node scripts/test-migrations.mjs` (nach allen Fahrplan-Änderungen), `lauf-test-migrations.txt`, Exit 0:
   ```
   OK – 485 Pruefungen gruen (160 Migrationen)
   ```
   Gegenprobe (Fahrplan-Kopie ohne die zwei `| 0160 |`-Zeilen, `FAHRPLAN=…/fahrplan-ohne-0160.md`), Exit 1, rote Zusicherung ist die gemeinte:
   ```
   FAIL Fahrplan: jede Migration auf main oder mit Schritt
     0160_einwilligung_nur_ueber_link.sql steht weder in der Marke „auf main“ noch in der Übersicht
   1 von 485 Pruefungen fehlgeschlagen
   ```
   Durchgang 1 erwartete hier ohne Fahrplanzeile Rot („voraussichtlich ROT, ungeprüft“): bestätigt.

2. `node scripts/test-sicherheit.mjs`, `lauf-test-sicherheit.txt`, Exit 0:
   ```
   OK – 10 Pruefungen gruen
   ```

3. `scripts/stack-env.sh node scripts/sicherheit/angriffe.mjs`, `lauf-angriffe.txt` (383 Zeilen), Exit 0. Schluss: `OK – 382 Proben`. Abschnitt VBG wörtlich:
   ```
   abgewehrt  Kind liest den Einwilligungslink der Eltern
   geht       Volljaehriger liest die eigene Einwilligung
   geht       Athletiktrainer liest Einwilligungen
   abgewehrt  Kind liest den Stand der Eltern-Einwilligung
   abgewehrt  Unangemeldeter legt eine erteilte Einwilligung an
   abgewehrt  Unangemeldeter setzt eine offene Einwilligung auf erteilt
   abgewehrt  Unangemeldeter loescht den Widerruf des Vereins
   abgewehrt  Unangemeldeter leert vbg_consents (TRUNCATE)
   abgewehrt  Unangemeldeter liest token
   abgewehrt  Unangemeldeter liest revoke_token
   abgewehrt  Unangemeldeter liest proof_ip
   abgewehrt  Unangemeldeter liest proof_user_agent
   abgewehrt  Unangemeldeter erfindet einen Exporteintrag
   abgewehrt  Unangemeldeter leert vbg_export_log (TRUNCATE)
   abgewehrt  Unangemeldeter liest den Stand
   ```
   Für jede der Rollen „Athlet (eigene Zeile)“, „Trainer“, „Athletiktrainer“, „Athletiktrainer nur ueber profiles.team_id“, „Physio“, „Admin“ dieselben zehn Zeilen, jede `abgewehrt` (anlegen als erteilt, offen auf erteilt, Widerruf des Vereins löschen, TRUNCATE vbg_consents, token, revoke_token, proof_ip, proof_user_agent lesen, Exporteintrag erfinden, TRUNCATE vbg_export_log), dazu `wie bisher <Rolle> liest Stand und Datum (2)` – beim Athletiktrainer nur über profiles.team_id `(0)`, wie vorher (Planprüfung F4). Danach:
   ```
   wie bisher Athletiktrainer liest die 11 Sicht-Spalten der VBG-Seite (2)
   geht       service_role liest den Link
   geht       service_role legt eine Anfrage an
   geht       service_role traegt die Unterschrift ein
   geht       service_role loescht eine Einwilligung
   geht       service_role schreibt einen Exporteintrag
   abgewehrt  Athletiktrainer liest eine spaeter angelegte Spalte
   geht       Rechte auf vbg_consents und vbg_export_log wie 0160
   ```

4. `scripts/stack-env.sh node scripts/datenschutz/pruefe.mjs` (vor der Q1-Änderung), `lauf-pruefe.txt` (617 Zeilen), Exit 0. `vbg_consents` ist in `docs/datenschutz/gesundheitsdaten.md` nicht deklariert und steht darum nicht in Q1/Q3. Auszug:
   ```
   Q0.2 vorher: staff_teams=10 clubs=1 teams=5 profiles_team=de5d27aa… grants=f691f7d5… rls=7fbd8d79…
   Q1   (32 Zeilen; jede deklarierte Tabelle rls t, anon_select f, anon_insert f, auth_select t, auth_insert t)
   Q2.1 tabelle nicht deklariert: anamnesis_templates | physio_availability_exceptions | physio_availability_rules | rehab_test_defs
   Q2.2 (12 Spalten ausserhalb der Deklaration, dieselben wie vorher: clubs.physio_booking_enabled … training_logs.weight_right)
   Q3   fremd>0 in 92 Zeilen: 74 davon KONTROLLE/SELBSTPROBE (gewollt), 18 im Szenario
        „admin [KONSTRUIERT: Athlet+Athletin im fremden Verein]“ (Admin sieht die
        Zeilen des verschobenen Athleten; in beiden Laeufen gleich, nicht Gegenstand
        von ath-04b, hier nicht bewertet); alle anderen Rollen fremd=0; Selbstproben ok
   Q0.3 nachher: (gleich Q0.2)
   Q0.4 Fingerabdruck gleich – alle Konstruktionen zurueckgerollt.
   ```
   Nach der Q1-Änderung erneut: `lauf-pruefe-nach-q1.txt`, Exit 0; ganze Ausgabe ohne die Zeitstempelzeile Q0.1 **gleich** (616/616 Zeilen, maschinell verglichen) – für die deklarierten Tabellen ändert die neue Funktion nichts.

5. Gegenprobe Q1 (Skript-Kopie in `q1probe/scripts/datenschutz/`, daneben Deklarations-Kopie in `q1probe/docs/datenschutz/` mit zusätzlicher Zeile `vbg_consents | player_id`; App-Repo und Datenbank unverändert):
   ```
   alte Fassung (q1probe-alt.txt): Q1   vbg_consents|person|t|t|f|1|f|f|f|f
   neue Fassung (q1probe-neu.txt): Q1   vbg_consents|person|t|t|f|1|f|f|t|f
   ```
   Alt: `auth_select f`, obwohl authenticated 21 Spalten liest (rot = Defekt sichtbar); neu `t`; `auth_insert` bleibt `f` (stimmt: kein Schreibrecht), anon `f f`. Beide Läufe „Fingerabdruck gleich“. Grenze: Die Gegenprobe zeigt den SELECT-Fall; den INSERT-Fall mit reinem Spalten-INSERT-Recht hat keine Tabelle, er ist nicht geprobt.

6. Fahrplan-Abfragen gegen die lokale Datenbank (`trocken.mjs`, je eine Transaktion, zurückgerollt):
   - Schritt 1 so, wie er im Fahrplan steht (maschinell herausgeschnitten, `fahrplan-schritt-1.sql`): 28 Zeilen, alle `t` (lokal ist alles eingespielt).
   - Zeile 0160 nach Rückweg 0160: `0160|f`; mit 0160: `0160|t`.
   - `0160-rechte` mit 0160 (= Erwartung in 0160-D):
     ```
     public.vbg_consents|anon|f|f|f|f|f|vbg_consents_select:SELECT
     public.vbg_consents|authenticated|f|f|f|t|f|vbg_consents_select:SELECT
     public.vbg_consents|public|f|f|f|f|f|vbg_consents_select:SELECT
     public.vbg_consents|service_role|t|t|t|t|t|vbg_consents_select:SELECT
     public.vbg_export_log|anon|f|f|f|||vbg_export_log_select:SELECT
     public.vbg_export_log|authenticated|t|f|f|||vbg_export_log_select:SELECT
     public.vbg_export_log|public|f|f|f|||vbg_export_log_select:SELECT
     public.vbg_export_log|service_role|t|t|t|||vbg_export_log_select:SELECT
     ```
     nach Rückweg 0160: authenticated und service_role überall `t`, public/anon `f`, Regeln mit `vbg_consents_write:ALL` und `vbg_export_log_insert:INSERT` (= Erwartung in 0160-B).
   - `0160-auffaellig` lokal (keine Einwilligungen): 25 Zeilen, alle Zahlen 0. Gegenprobe mit echten und veränderten Zeilen: Durchgang 1 (`beweis-auffaellig.txt`, 24/24); die Abfrage ist unverändert, der Beleg gilt.
   - Rückweg 0155 → Rückweg 0160 und Rückweg 0160 → Rückweg 0155 (mit `reset search_path` zwischen den Dateien, weil im echten Ablauf jede Datei ihre eigene Transaktion hat): beide ohne Abbruch, Katalog am Ende gleich (anon und authenticated `arwdDxtm` auf beiden Tabellen, vier Regeln wie 0091). Rückweg 0155 → 0160 erneut: anon wieder überall `f`.
   - Ohne das Zurücksetzen bricht der Rückweg 0160 nach dem Rückweg 0155 in derselben Transaktion ab („Regeln nicht wie in 0091“), siehe Befund.
7. Lokale Datenbank am Ende (`zaehle-reste.sql`, zurückgerollt gelesen): vbg_consents 0, vbg_export_log 0, vbg_controller_settings 0 Zeilen; vbg_consents 25 Spalten; Sicherung `rechte_sicherung.vor_0160` 35 Einträge; 0160 in `supabase_migrations.schema_migrations` eingetragen. Keine Zeile geändert, kein Reset; 0160 bleibt eingespielt.
8. Zahlen im Fahrplan gerechnet (node): base64url von 32 Byte 10 000 Stichproben, jede 43 Zeichen, keine mit Doppelpunkt; 30 Tage = 2 592 000 s; „😀😀“ hat in JS die Länge 4, als Zeichen 2.

Nicht gelaufen (Brief): `check.mjs`, `tsc`, `next build`, Browser-Durchgang. Der Fahrplan ist nicht von einer zweiten Person gegen den Code gelesen (critical).

Questions raised:
- Befund (Klasse h, Größe S, Datei `supabase/rueckweg/0160_rueckweg.sql`): Die Selbstprüfung des Rückwegs vergleicht `pg_policies.qual` mit dem Text `can_coach_player(player_id)`. Postgres schreibt diesen Text je nach Suchpfad der Sitzung mit oder ohne `public.`; ohne `public` im Suchpfad bricht der Rückweg ab, ohne etwas zu ändern (lokal gesehen, nur in einer zusammengeketteten Probetransaktion). Folge: schlimmstenfalls ein Abbruch, kein falscher Stand. Steht im Fahrplan als Ausnahme. Abhilfe wäre `set local search_path = public, pg_temp` im Rückweg oder ein Vergleich, der beide Schreibweisen nimmt; nicht gebaut (Rückweg nur bei Defekt ändern).
- Befund (Klasse h, Datei `supabase/rueckweg/0155_rueckweg.sql`, Fahrplan 2.6): Ein Rückweg 0155 gibt anon auf `vbg_consents` und `vbg_export_log` alle Tabellenrechte von vor 0155 zurück, auch wenn 0160 eingespielt ist, darunter TRUNCATE (Zeilen schützt weiter RLS). Gilt sinngemäß für jede Tabelle; steht im Fahrplan mit „dann 0160 noch einmal“. Nur relevant nach einem Rückweg, den niemand plant.
- Für die Docs-Rolle (Art.-9-Umfeld): `vbg_consents` ist in `docs/datenschutz/gesundheitsdaten.md` nicht deklariert, und die Namenssuche von `pruefe.mjs` Q2 findet sie nicht (kein Treffer im Wortmuster). Sie hält Namen und Unterschriften der Eltern minderjähriger Athleten sowie IP/Browserkennung. Ob und in welchem Abschnitt sie deklariert wird, entscheidet der Docs-Durchgang/HG; Q1 zeigt sie seit dieser Änderung richtig.
- Vermutungen (unverändert aus Durchgang 1, stehen jetzt im Fahrplan): alle 25 Spalten in der echten Datenbank; Vercel setzt `x-forwarded-for`; Uhren-Spielraum 10 min.

Blockers: none

Blocked tool calls: none

Leftovers (Scratch, aus diesem Durchgang, nicht gelöscht): schritt1-0160.sql, 0160-rechte.sql, reset-pfad.sql, zaehle-reste.sql, vergleiche-fahrplan.mjs, fahrplan-schritt-1.sql, fahrplan-0160-auffaellig.sql, fahrplan-0160-rechte.sql, fahrplan-ohne-0160.md, lauf-test-migrations.txt, lauf-test-sicherheit.txt, lauf-angriffe.txt, lauf-pruefe.txt, lauf-pruefe-nach-q1.txt, q1probe/ (Skript- und Deklarationskopie), q1probe-alt.txt, q1probe-neu.txt, storage-2.md. Geänderte Repo-Dateien (nicht committet): `docs/grosses-update.md`, `scripts/datenschutz/pruefe.mjs`.
