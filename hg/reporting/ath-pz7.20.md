# Report — ath-pz7.20

Plan: `hg/implementation_plan/ath-pz7.20.md` · Branch: `task/ath-pz7.20-beginn-sperrt`

### Dispatched
- 28.12.2026 storage 1 (0162, 0163)

### Cross-agent adjustments
- Lead, 28.12.2026: Der Plan sagt „der Branch enthält alle vier“ (ath-a13, yjo.1, 04b, pow). Storage braucht nur die Migrationen und beginnt darum auf einem Branch aus ath-yjo.2 (5da4075, enthält pow und den größten Teil von 04b). Der Rest wird vor dem Backend-Durchgang zusammengeführt. Folge: Merge nach `entwicklung` erst nach ath-yjo.2. Mechanisch geprüft: Die anderen Branches ändern gegenüber ath-yjo.2 nur Dokumentationsdateien doppelt.

### Specialist reports

## Storage report — ath-pz7.20

Did:
- `supabase/migrations/0162_beginn_je_uebung.sql` (neu): Tabelle `public.training_starts` (`training_exercise_id` uuid Primärschlüssel, Verweis mit Kaskade auf `training_exercises`; `player_id` uuid not null, Verweis mit Kaskade auf `profiles`; `gemeldet_am date not null`), dazu ein Index auf `player_id`. RLS ist an.
  - Auslöser `training_starts_tag` (before insert or update, je Zeile) setzt `gemeldet_am := (now() at time zone 'Europe/Berlin')::date`. Die Auslöser-Funktion `training_starts_tag()` hat kein EXECUTE für irgendwen außer dem Eigentümer.
  - Vier Regeln, alle `to authenticated`:
    - select: `player_id = uid or can_manage_player(player_id)`.
    - insert (with check) und update (using **und** with check): `player_id = uid` und die Übung ist keine Warm-up-Zeile eines Tages aus einem Plan mit `player_id = uid`.
    - delete: `player_id = uid`.
  - Rechte: `revoke all … from public, anon, authenticated, service_role`, danach `grant select, insert, update, delete … to authenticated` und `grant all … to service_role`.
  - Kopf mit WARUM, Warm-up-Regel wörtlich aus `TrainingDayView.tsx:1739` (`.filter((ex) => !ex.is_warmup)`), Zeilenrechten, Datenschutz, Reihenfolge und Zählabfrage ohne Platzhalter.
  - Vorprüfung: Abhängigkeiten da; die Tabelle fehlt oder hat genau diese Spalten.
  - Selbstprüfung: Spalten; Schlüssel und Verweise als Text; RLS an; die vier Regeltexte wörtlich, genau 4; der Auslöser wörtlich; Merkmale und md5 der Funktion (`25b45548…`); wirksame Rechte je Rolle über `has_table_privilege` (anon nichts, authenticated genau die vier, service_role alles, MAINTAIN ab PG 17); PUBLIC nicht in der ACL; keine Spaltenrechte.
  - `set local search_path = public`, siehe Evidence K2.
- `supabase/migrations/0163_block_zeigt_beginn.sql` (neu): `block_week_cells` mit dem Rumpf aus 0157 wörtlich und einer neuen letzten Spalte `begonnen boolean = coalesce(bool_or(exists training_starts st where st.training_exercise_id = e.id and st.gemeldet_am = Berliner Tag), false)`. Die Änderung steht zwischen den Marken „NEU (0163)“.
  - Weil sich die Rückgabe ändert: `drop function` und `create function`, danach `revoke all … from public, anon` und `grant execute … to authenticated, service_role`.
  - Vorprüfung: md5 von 0157 (`bbde40ef…`) oder von 0163 (`7a511276…`); bei md5 von 0127 Abbruch mit „0157 fehlt“; `training_starts.gemeldet_am` muss da sein.
  - Vor dem Entfernen hält sie die acht alten Spalten aller Blöcke fest (`-infinity`…`infinity`).
  - Selbstprüfung: Merkmale gleich; md5 wie im Repo; Rückgabetext; Ausführrechte; alte Spalten je Zelle gleich (`except all` in beide Richtungen).
- `supabase/rueckweg/0163_rueckweg.sql` (neu): `block_week_cells` wieder mit dem Rumpf aus 0157 wörtlich (drop/create, gleiche Rechte). Vorprüfung auf md5 0163 oder 0157, Selbstprüfung auf md5 `bbde40ef…`.
- `supabase/rueckweg/0162_rueckweg.sql` (neu): Er bricht ab, solange eine Funktion in public (außer dem Auslöser) oder eine Sicht `training_starts` liest. Ein SQL-Rumpf hat keine Abhängigkeit auf die Tabelle; ohne diese Prüfung liefe er durch, und die Blockansicht scheiterte danach. Danach entfernt er Tabelle und Funktion und meldet die Zahl verlorener Zeilen. Ein zweiter Lauf ist ein No-op.
- `scripts/sicherheit/angriffe.mjs` (über `ersetze-angriffe.mjs` im Scratch geändert, der Kopf wurde nie gelesen):
  - Abschnitt 8 hat eine vierte Quelle „Beginn“ (Variable `drei` heißt jetzt `quellen`).
  - Neuer Abschnitt 13 mit 60 Proben und der Option `--mutante13 <datei>`:
    - Matrix aus 6 fremden Konten × 5 Befehlen: Trainer, Physio, Athletiktrainer, Admin der Mannschaft, Athlet einer anderen Mannschaft, Athletiktrainer einer anderen Mannschaft; Befehle lesen, für den Athleten melden, als eigene melden, ändern, löschen.
    - 18 Proben für den Athleten selbst, darunter Upsert von zwei Geräten, Umhängen auf eine fremde Übung, einen anderen Athleten oder eine Warm-up-Zeile, Übung inzwischen Warm-up, TRUNCATE, anon, Dienstschlüssel.
    - 4 Datumsproben unter den Sitzungszeitzonen UTC−12 und UTC+14, dazu Update und erneutes Melden eines Beginns von gestern.
    - 8 Proben auf `block_week_cells`: begonnen heute, nicht erfasst, gestern nicht, Trainer sieht `begonnen` nicht, zwei Zeitzonen.
    - Jede Abwehrprobe hat ihre Zeile (`daten()`).
- `scripts/datenschutz/pruefe.mjs`: Schlüsselspalte je Tabelle über eine Liste (`cycle_settings` → `player_id`, `training_starts` → `training_exercise_id`). Ohne sie hätte die Probe auf `x.id` zugegriffen, das gibt es dort nicht.
- `docs/datenschutz/gesundheitsdaten.md`: eine Zeile `training_starts | player_id | …` im Abschnitt „Personenbezogen“. Nötig, damit `pruefe.mjs` die Tabelle prüft. Das ist ein Pfad von docs; der Wortlaut darf vom docs-Durchgang überarbeitet werden.
- `scripts/test-migrations.mjs`: neuer Abschnitt 7 „Der Kalendertag kommt aus Berlin (ab 0156)“. Verboten sind `current_date`, `localtimestamp`, `localtime`, eine Uhr mit `::date`, `cast(… as date)`, `date(…)` oder `date_trunc(…, …)`; bei `at time zone` muss die Zone `'Europe/Berlin'` sein (auch doppelt gequotet in einer Zeichenkette). Dazu 18 Selbsttest-Fälle, heil und kaputt.
- `docs/grosses-update.md`:
  - 23 → 25 Migrationen, Reihenfolge-Satz, Absatz „0162 und 0163 kamen danach dazu“, „Jede der 25“.
  - Übersicht: 0162 nach 0152, 0163 nach 0157; Zeile 0157 mit „nach dem von 0163“; Erklärabsatz.
  - Schritt 1: zwei Zeilen (0162: RLS, Auslöser, 4 Regeln; 0163: md5); 32 Zeilen, 9 true, 23 false; Erläuterung beider Zeilen; „eine andere der 25“.
  - Schritt 2: vierzehn Migrationen, Haken für 0162, Strukturzeile 0162 (18 Zeilen, an zwei Stellen).
  - Schritt 4: Überschrift und Reihenfolge mit 0163, Regel für ein erneutes 0157, Haken für 0163, 32 von 32.
  - 2.6: 0163 ohne bestimmten Code, Rückweg 0162 nach dem alten Code; zehn statt acht Paare, sechs statt vier im ersten Fall; zwei neue Paare; Tabellenzeilen 0162 und 0163; Zeile 0157 ergänzt; Sätze zu 0155 und zum Rückweg 0155 nach 0163; Spalte `begonnene_uebungen` in `rueckweg-vorher`.
  - Abschnitt 0157: was nach 0163 geschieht.
  - Neue Abschnitte „0162“ und „0163“ mit A/B/C, Rückweg und lokalen Zahlen.

Why:
- Planregel 2: Das Datum setzt die Datenbank, nie das Gerät und nie das Datum der Einheit (F1). Darum der Auslöser, der bei jedem Anlegen und Ändern läuft. Auch das erneute Melden (Upsert) hebt einen alten Beginn auf heute. Der Berliner Ausdruck ist derselbe wie in 0156. Keine Uhrzeit, kein `day_id` (F12/G5).
- Die Leseregel fragt `can_manage_player` und nicht `lesbare_spieler()` (F8 b): Wer den Tag löschen darf, muss sehen, was ihn sperrt (Abschnitt 8); Trainer, Physio und Freunde brauchen den Zeitpunkt eines teils minderjährigen Athleten nicht.
- Löschen nur der Athlet (F8 c): Kein Betreuer entsperrt über die Schnittstelle.
- Die Prüfung auf eigene Übung ohne Warm-up steht in insert **und** in update, using und with check: Ein Update, das die Zeile auf eine fremde Übung, eine Warm-up-Zeile oder einen anderen Athleten umhängt, scheitert (Brief).
- 0163 ist eine eigene Datei mit einer eigenen Spalte neben `has_logs` (Regel 4, F2/F3): Begonnen ist nicht erledigt, die alten Spalten bleiben gleich. Kein Warm-up-Filter in `begonnen`, weil die Schreibregel keinen Beginn an einer Warm-up-Zeile zulässt; die App liest die Tabelle ebenso ungefiltert (eine Antwort).
- Abschnitt 7 von `test-migrations.mjs` (F10): Eine Probe sieht den Tag in UTC nur in der Stunde, in der beide Tage verschieden sind. Darum zusätzlich eine Textregel, und die Proben laufen unter zwei Sitzungszeitzonen, die 26 Stunden auseinanderliegen, sodass mindestens eine immer abweicht.

Interface:
- Tabelle `public.training_starts`:
  - `training_exercise_id uuid` PK → `training_exercises(id)` on delete cascade.
  - `player_id uuid not null` → `profiles(id)` on delete cascade.
  - `gemeldet_am date not null`: setzt immer die Datenbank. Das Gerät schickt es nicht; ein mitgeschickter Wert wird überschrieben.
- Melden (Athlet, **mit dem Zugang des Athleten**, nicht mit dem Dienstschlüssel): `upsert({ training_exercise_id, player_id: <eigene id> }, { onConflict: "training_exercise_id" })`. Der zweite Aufruf von einem zweiten Gerät gelingt und hebt `gemeldet_am` auf heute (Probe grün).
  - Nur Übungen ohne Warm-up des eigenen Plans melden; sonst RLS-Fehler („row-level security“).
  - Fehler, den der Code als nicht schlimm behandeln muss: Ist eine schon gemeldete Übung inzwischen Warm-up, scheitert der Upsert an der using-Bedingung (Probe „umhängen, dessen Übung inzwischen Warm-up ist“ abgewehrt).
  - Mit dem Dienstschlüssel gilt keine Regel; dann müsste der Route Handler Spieler, Plan und Warm-up selbst prüfen.
- Aufräumen (Athlet): `delete … where player_id = <eigene id> and gemeldet_am < <heuteBerlin()>`. Nach dem Speichern und beim Verwerfen: `delete … where training_exercise_id in (…)`. Löschen geht auch an einer inzwischen zur Warm-up-Zeile gewordenen Übung.
- Sperre (`belegung.ts`, mit dem Zugang des Betreuers): `select training_exercise_id … where training_exercise_id in (…) and gemeldet_am = <heuteBerlin()>`. Admin und Athletiktrainer mit `staff_teams`-Zeile sehen die Zeilen (Abschnitt 8: wer löschen darf, sieht den Beginn). Trainer und Physio sehen 0 Zeilen; sie dürfen den Tag auch nicht löschen. Ein Lesefehler muss sperren, nicht „frei“ heißen.
- `block_week_cells(p_block, p_from, p_to)` liefert nach 0163 als letzte Spalte `begonnen boolean`, nie null. Sie ist unabhängig von `has_logs`; beide können true sein. Zwischen Schritt 3 und 4 (Code live, 0163 noch nicht) fehlt die Spalte: Der Code muss `begonnen` als fehlend = false lesen (`row.begonnen === true`). Dasselbe gilt nach dem Rückweg 0163.
- Reihenfolge: 0162 **vor** dem Code (Schritt 2, als letzte), 0163 **nach** dem Code (Schritt 4, direkt nach 0157).

Evidence (alles lokal; über die echte Datenbank sagt nichts davon etwas):
- Einspielen: `supabase migration up --local` lehnte ab („Found local migration files to be inserted before the last migration“, `migration-up-1.txt`). Danach lief `--include-all`, lokal: 0162 und 0163 angewandt (`migration-up-2.txt`). Stand am Schluss: 164 Migrationen in `schema_migrations`, darunter 0162 und 0163 (`rest.sql`). 0162 lief danach noch zweimal mit `--commit` als zweiter Lauf: nach M19 und mit der endgültigen Fassung.
- `angriffe.mjs` am Schluss: **OK – 786 Proben** (vorher 726; Abschnitt 13 hat 60, gezählt im Quelltext und an den Ausgabezeilen 727–786). `angriffe-schluss.txt`.
- Vorhersage vor der Messung in `erwartung-storage-1.md` (04:57 UTC). Gemessen mit `--mutante13`, je ein ganzer Lauf, zurückgerollt (`mutanten13-zusammenfassung-M1-M21.txt`). Rot je Mutante:
  - M1 3 · M2 1 · M3 8 · M4 2 · M5 1 · M6 2 · M7 4 · M8 2 · M9 1 · M10 1 · M11 1 · M12 1 · M13 1 · M14 1 · M15 1 · M16 5 · M17 2 · M18 4 · M20 2: jeweils die vorhergesagten Proben.
  - **M21: vorhergesagt 12, gemessen 11.** Die Probe „über den Beginn eines anderen Athleten hinweg (upsert)“ blieb grün. Meine Vorhersage übersah, dass Postgres beim Konfliktweg die **Leseregel** auf die vorhandene Zeile anwendet; die Probe ist also dreifach gedeckt (Leseregel, using, with check). Eine Mutante, die sie allein rot macht, habe ich nicht gebaut.
  - M16 bestätigt die Annahme, dass die Anlegeregel auch auf dem Konfliktweg am vorgeschlagenen Satz geprüft wird.
- M19 (Leseregel nur `player_id = uid`) war **echt eingespielt** (commit), für die Quelle „Beginn“ in Abschnitt 8. Rot 8, wie vorhergesagt: Abschnitt 8 „Athletiktrainer“ und „Admin … (sieht nicht: Beginn)“, dazu 6 in Abschnitt 13 (`angriffe-M19-echt.txt`). Zurückgesetzt durch einen zweiten Lauf von 0162. Katalog vorher und nachher (382 Objekte: Funktionen samt Rumpf und ACL, Regeln, Tabellen- und Spaltenrechte, Auslöser, Standardrechte) zeichengleich (`kat-vor-m19.txt`, `kat-nach-m19.txt`).
- Abschnitt 7 von `test-migrations.mjs`, Mutanten an Kopien der echten Dateien (`mutante-tm7.mjs`):
  - 0162 mit `current_date` im Auslöser → 1 rot: „0162_beginn_je_uebung.sql: current_date“.
  - 0163 mit `at time zone 'UTC'` → 1 rot: „… Uhr at time zone 'UTC' statt 'Europe/Berlin'“.
  - Heile Kopie: 518 grün.
  - Die Vorhersage dafür stand **nicht** vorher schriftlich fest.
  - Der erste Lauf der Regel traf 0156 fälschlich, weil dort der Ausdruck in einer Zeichenkette mit `''Europe/Berlin''` steht. Ich habe das behoben und einen Selbsttest-Fall dafür ergänzt.
- `node scripts/test-migrations.mjs`: **OK – 518 Prüfungen grün (164 Migrationen)**. `node scripts/test-sicherheit.mjs`: **OK – 10 Prüfungen grün**.
- `scripts/stack-env.sh node scripts/datenschutz/pruefe.mjs`: Lauf ohne Fehler, Fingerabdruck vorher gleich nachher.
  - Q1 `training_starts|person|t|t|f|4|f|f|t|t`: RLS an, nicht erzwungen, 4 Regeln, anon weder select noch insert, authenticated beides.
  - Q2 nennt die Tabelle nicht.
  - Q3 sagt für diese Tabelle **nichts**: Sie ist leer (`moeglich=0` für jede Rolle). Die Rechteproben mit Zeilen stehen in `angriffe.mjs`, Abschnitt 13.
- Vergleich 0157 gegen 0163, unabhängig von der Selbstprüfung (`vergleich-0163.sql`): Testblock mit allen Demoplänen, 8 Wochen, 1 476 Zellen; `pg_temp.bwc_0157` mit md5 `bbde40ef…`. Ergebnis je Fall (alt ohne neu / neu ohne alt / begonnen / Abweichung zur Referenz):
  - ohne Beginn: 0 / 0 / 0 / 0;
  - mit 1 968 Beginnen von heute: 0 / 0 / 246 / 0 in beide Richtungen;
  - dieselben auf gestern gesetzt: 0 / 0 / 0.
  - `has_logs` ist in allen drei Fällen 1 091; `begonnen` ist nie null.
- Laufzeit (Testblock, als Athletiktrainer, 15 Läufe abwechselnd alt/neu, Median): ohne Beginn 26,97 gegen 27,35 ms; 30 Beginne 27,61 gegen 31,38 ms; 1 968 Beginne 30,22 gegen 210,77 ms. Gerechnet: (210,77 − 30,22) / 1 968 = 0,0917 ms je gefundenem Beginn, das ist die Leseregel mit `can_manage_player` je Zeile. Siehe Questions.
- Ketten, je eine Transaktion, zurückgerollt (`kette-*.txt`):
  - K1 mit den endgültigen Dateien, auf einem Testblock: 0162 und 0163 als zweiter Lauf, Rückweg 0163 zweimal, Rückweg 0162 zweimal, 0162 und 0163 wieder; Katalog danach ohne Abweichung (except in beide Richtungen 0).
  - K3: 0157 nach 0163 meldet „unbekannter Rumpf 7a511276…“, dann `cannot change return type`, Abbruch.
  - K4: Rückweg 0157 nach 0163 bricht ab („weder der aus 0157 noch der aus 0127“).
  - K5: Rückweg 0162 vor dem Rückweg 0163 bricht ab („Erst Rueckweg 0163“).
  - K2, Reihenfolge des Fahrplans auf einem Stand vor 0155: Rückwege 0163, 0162, 0164, 0158, 0155 (danach Standardrechte Tabellen für anon: 8), dann 0162 (Tabelle ohne anon trotz Standardrecht), 0157, 0163 (anon und PUBLIC auf `block_week_cells` weg), 0155, 0158, 0160, 0161, 0164, 0159. Katalog danach gleich vorher (Abweichung 0). Die Zeile „KAT nachher: 1 Objekte“ ist ein Fehler meiner Abfrage (`count(*)` ohne FROM). Maßgeblich ist der Mengenvergleich: 0 Abweichungen in beide Richtungen, gegen 382 Objekte vorher.
  - **Befund aus K2, behoben:** Im ersten Lauf brach 0162 ohne Änderung ab. Der Rückweg 0155 setzt `set local search_path = pg_catalog, pg_temp`; in derselben Transaktion schrieb Postgres die Verweise dann mit `public.`, und die Textvergleiche schlugen fehl. Im SQL-Editor läuft jede Datei für sich (so nicht betroffen), aber die Prüfung hing von der Sitzung ab. 0162 setzt den Pfad jetzt selbst. Für die übrigen Dateien der Kette habe ich nach 0155 und ihrem Rückweg `reset search_path` eingefügt (sonst brach 0161 aus demselben Grund ab).
  - K6: Rückweg 0155 nach 0163 gibt `anon` und PUBLIC EXECUTE auf `block_week_cells` zurück; `training_starts` bleibt ohne anon. Ein erneutes 0155 nimmt es wieder. Im Fahrplan steht das als „lokal belegt“.
- Fahrplan-Abfragen lokal (aus der Datei ausgeschnitten, `fahrplan-abfragen.mjs`):
  - Zählabfragen 0162 und 0163 maschinell gleich dem Kopf der Migration.
  - Schritt 1: 32 Zeilen, alle true.
  - `schritt-2-struktur`: 18 Zeilen, alle ok.
  - 0162-A: t, t, 19 188, 7 380, 0, 2026-12-28.
  - 0162-C: 4 Zeilen wie im Fahrplan.
  - 0163-A und 0163-C wie im Fahrplan.
  - `rueckweg-vorher` läuft mit `begonnene_uebungen` 0.
- Rückstände am Schluss (`rest.sql`): starts 0, Blöcke 0, zz-Objekte, -Funktionen und -Regeln 0, staff_teams 10, Warm-up 7 380. Außerhalb zurückgerollter Transaktionen habe ich nur die Migrationen (0162, 0163, zwei zweite Läufe von 0162) und die Mutante M19 geschrieben; M19 ist zurückgesetzt und am Katalog belegt.
- Nicht gelaufen (Brief): `check.mjs`, `next build`.

Questions raised:
- **Laufzeit der Leseregel** (an den Lead, für critical): Sie wertet `can_manage_player` je gefundener Zeile aus, nicht einmal je Abfrage (Hausregel, Skill `migration` §3: gilt für Tabellen mit vielen Zeilen). Lokal kostet das 0,09 ms je Beginn: 30 Beginne +3,8 ms für einen ganzen Block, 1 968 Beginne +181 ms. Die Tabelle hält nur ungespeicherte Beginne, also im Alltag vermutlich wenige Zeilen. Das ist eine Vermutung über die echte Datenbank; die Abfrage `select gemeldet_am, count(*) from public.training_starts group by 1 order by 1;` zeigt es nach dem Update.
  - Ein Umbau auf eine Mengenform (z. B. `player_id in (select … where can_plan_team(team_id))` je Mannschaft) wäre möglich, hätte aber eine zweite Antwort neben `can_manage_player` gebaut. Ich habe ihn nicht gemacht.
  - Vorschlag: Befund class h, außer critical sieht es anders.
- **Liegengebliebene Beginne** (Datenschutz): Ein Athlet, der nie wieder meldet oder speichert, behält seine letzten Zeilen (Tag und Übung) unbegrenzt. Ein Löschauftrag (wie 0159 mit `pg_cron`) fehlt. Die Löschfristen sind Frage im `ledger.md`, darum nichts gebaut; im Kopf von 0162 und in `gesundheitsdaten.md` als Grenze benannt. Zur Entscheidung durch HG.
- **Direkt über die Schnittstelle** kann ein Athlet jede eigene Übung ohne Warm-up sperren, auch an künftigen Tagen; die Sperre endet um Mitternacht. Ob der Tag heute trainierbar ist, prüft nur der Route Handler (`pruefeDatumDerEinheit`). Das ist die benannte Grenze aus dem Plan (F8 e, G5); im Kopf von 0162 festgehalten.
- **`pruefe.mjs` Q3** ist für leere Tabellen blind (`moeglich=0`). Das ist nicht neu; für `training_starts` decken die Proben mit Zeilen in `angriffe.mjs` ab. Ein Befund-Bead (class h) wäre angemessen, falls es ihn nicht schon gibt.

Blockers: none

Blocked tool calls:
- Vor der Kontextverdichtung: Bash, Gliederungs-grep über `scripts/sicherheit/angriffe.mjs` → die Ausgabe enthielt eine Zugangsangabe (Verbindungs-URL mit Passwort, Zeile 21) → nicht wiederholt, nicht verwendet. Danach habe ich die Datei nur ab Zeile 41 gelesen und nur über ein Ersetz-Skript geändert.
- Bash `node -e "…"` (ein Inline-Skript, das `vergleich-0163.sql` im Scratch erzeugen sollte) → `worker_guard.py` des Team-Plugins lehnte ab: „redirect to a target that cannot be resolved (`select)“. Er las die `=>` und `>` im Skripttext als Umleitung. Den Befehl habe ich nicht wiederholt. Die SQL-Datei habe ich stattdessen mit dem Write-Werkzeug geschrieben. Das ist keine andere Form derselben Umleitung (keine Shell-Umleitung, kein Ziel unter `.claude/`), aber ich nenne es, damit der Lead es gegen das Prüfprotokoll hält.
- Keine weiteren. `supabase migration up --local` scheiterte mit einem Fehler der CLI, nicht mit einer Sperre; die Option `--include-all` erlaubte der Brief.

Artefakte im Scratch (`/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz720/storage/`):
- `erwartung-storage-1.md`
- `ersetze-angriffe.mjs`, `abschnitt13.txt`
- `mutanten13.mjs`, `mut13-M*.sql`, `mut13-M*.out`, `mutanten13-zusammenfassung-M1-M21.txt`, `angriffe-M19-echt.txt`
- `angriffe-gesund-1.txt`, `angriffe-schluss.txt`
- `kette-K1b.txt`, `kette-K2*.txt`, `kette-K6.txt`
- `kat-*.sql`, `kat-*.txt`
- `vergleich-0163.sql`, `laufzeit-0163*.sql`, `laufzeit-0163*.txt`
- `mutante-tm7.mjs` (Kopien in `tm7-a`, `tm7-b`, `tm7-heil`; darin ein Symlink `src` auf den Worktree)
- `pruefe-1.txt`, `test-*.txt`, `migration-up-*.txt`, `fahrplan-abfragen.mjs`, `abfrage-*.sql`
- `lauf.mjs`, `testblock.sql`, `rest.sql`

Für den Lead:
- Ein Beads-Eintrag zur Laufzeit der Leseregel und einer zu den liegengebliebenen Beginnen (Löschfrist), wie unter Questions vorgeschlagen.
- `docs/fehlerarchiv.md`: Zeile zum search_path-Befund (Muster „Prüfwerkzeug ohne Zähne“ passt nicht; eher „Flüchtigkeit“ oder ein neues Muster) — Entscheidung beim docs-Durchgang.
