# Report — ath-pz7.20

Plan: `hg/implementation_plan/ath-pz7.20.md` · Branch: `task/ath-pz7.20-beginn-sperrt`

### Dispatched
- 28.12.2026 storage 1 (0162, 0163)
- 28.12.2026 storage 2 (nächtliches Löschen in 0162), Commit 7bdca47
- 28.12.2026 backend 1, danach frontend 1

### Cross-agent adjustments
- Lead, 28.12.2026: Der Plan sagt „der Branch enthält alle vier“ (ath-a13, yjo.1, 04b, pow). Storage braucht nur die Migrationen und beginnt darum auf einem Branch aus ath-yjo.2 (5da4075, enthält pow und den größten Teil von 04b). Der Rest wird vor dem Backend-Durchgang zusammengeführt. Folge: Merge nach `entwicklung` erst nach ath-yjo.2. Mechanisch geprüft: Die anderen Branches ändern gegenüber ath-yjo.2 nur Dokumentationsdateien doppelt.

- Lead, 28.12.2026: 0162 braucht pg_cron und bricht sonst ganz ab. Bleibt so (wie 0159; HG will, dass jede Nacht gelöscht wird). Ob das Projekt pg_cron anbietet, klärt HGs Abfrage vor dem großen Update.

- Lead, 28.12.2026: Zurücknehmen je Übung des Tages statt über eine Tageskennung (backend 1): angenommen, eine Runde weniger, gleiche Wirkung. Wortlaut von deletePlan, deletePlans und deleteBlock bei nur Begonnenem: wird in dieser Aufgabe mitgemacht, im Durchgang nach critical 1. Ob jeder, der löschen darf, den Beginn auch lesen darf, prüft critical.

- Lead, 28.12.2026: eigener Ref `beginnStand` statt gelockerter Zählung in `test-slot-stand.mjs`: bleibt. Lint: das Repo hat keine ESLint-Konfiguration, `next lint` ist hier keine Prüfung (Befund).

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

## Storage report — ath-pz7.20 (Durchgang 2: Nachtlauf, ath-diw; Stand nach dem Merge)

Did:
- `supabase/migrations/0162_beginn_je_uebung.sql` (Teil von 0162, wie der Plan sagt; 0162 ist noch nirgends außer lokal eingespielt):
  - Neue Funktion `public.training_starts_loeschen() returns integer`, plpgsql, **security invoker**, `set search_path = public`. Rumpf: `delete from public.training_starts where gemeldet_am < (now() at time zone 'Europe/Berlin')::date;`, gibt die Zahl gelöschter Zeilen zurück. Kommentar ohne das Wort `current_date` (die Selbstprüfung des Auslösers sucht danach im Rumpftext).
  - Rechte: `revoke all … from public, anon, authenticated, service_role`; `grant execute … to postgres` (die Rolle des Auftrags; erfüllt zugleich die Regel aus `test-migrations.mjs` Abschnitt 5 b, ohne sie aufzuweichen).
  - `create extension if not exists pg_cron`; Entzug am Schema `cron` (Schema, Funktionen, Tabellen) für public, anon, authenticated, service_role, wörtlich wie 0159.
  - Auftrag: erst `cron.unschedule` jedes Auftrags namens `beginne_loeschen`, dann `cron.schedule('beginne_loeschen', '5 0 * * *', 'select from generate_series(1, public.training_starts_loeschen())')`. Im Protokoll (`cron.job_run_details`) stehen nur Befehl und „<Zahl> rows“.
  - Vorprüfung neu: Bietet das Projekt `pg_cron` nicht an (`pg_available_extensions`), Abbruch ohne Änderung mit eigener Meldung.
  - Selbstprüfung neu (Teile 5 und 6): Funktion da; kein definer, `search_path`, Rückgabe integer; EXECUTE in der ACL nur Eigentümer und postgres; md5 des Rumpfs `bafbe782…` (aus der Datei gerechnet, Gegenprobe am Auslöser `25b45548…` stimmte); anon, authenticated, service_role weder EXECUTE noch USAGE auf `cron` (wirksam, `has_*_privilege`); die einspielende Rolle darf ausführen; die Rolle des Auftrags sieht jede Zeile (`rolsuper or rolbypassrls or (Eigentümer and not force)`); genau ein Auftrag, Zeit, Befehl, aktiv, `username = current_user`. Schlussmeldung nennt die Zeitzone von pg_cron.
  - Kopf: Abschnitte „DER NAECHTLICHE AUFTRAG“ und „OHNE pg_cron“, Rechte der Löschfunktion, Datenschutz (lebt höchstens bis zum Lauf in der Nacht nach seinem Tag; vorher benannte Grenze geschlossen), Leseregel-Satz („nur Zeilen von heute und, bis zum Lauf, von gestern“), Reihenfolge (pg_cron, Verhältnis zu 0159), zweiter Lauf, Rückweg. Zählabfrage um `pg_cron_angeboten`, `pg_cron_installiert`, `zeitzone_cron` erweitert, mit Erwartung.
- `supabase/rueckweg/0162_rueckweg.sql`: entfernt zuerst den Auftrag (nur wenn `cron.job` existiert, dynamisch gezählt), dann Tabelle, Auslöser-Funktion und `training_starts_loeschen`. Die Leser-Vorprüfung nimmt `training_starts_loeschen` aus (sie geht mit diesem Rückweg; sonst hätte der Rückweg sich selbst blockiert). Selbstprüfung: Funktion weg, 0 Aufträge. `pg_cron` bleibt (wie Rückweg 0159; Begründung im Kopf).
- `scripts/sicherheit/angriffe.mjs` (über `ersetze-angriffe-2.mjs` im Scratch, Kopf nie gelesen): am Ende von Abschnitt 13 Block „Naechtliches Loeschen“ mit 12 Proben. Der Befehl des Auftrags wird aus `cron.job` gelesen und als postgres ausgeführt (geprüft wird, was geplant ist, keine Abschrift). Vorbereitung je Probe zurückgerollt: Beginn von A an eA von gestern (Auslöser aus), an eA2 von heute; vorher geprüft, dass genau diese zwei Zeilen da sind (sonst Abbruch „Probe waere wertlos“).
  - P1 Auftrag genau einmal geplant (00:05, aktiv, als postgres).
  - Je Sitzungszeitzone Etc/GMT+12 und Etc/GMT-14: Beginn von gestern bleibt nicht stehen; Beginn von heute bleibt; zweiter Lauf am selben Tag löscht nichts.
  - Unangemeldeter, Athlet, Athletiktrainer der Mannschaft, Admin, Dienstschlüssel rufen `training_starts_loeschen()` auf → gesperrt.
  - Fehlt der Auftrag, sind alle Laufproben rot statt kaputt.
- `docs/grosses-update.md`: Übersicht Zeile 0162 (Auftrag, `pg_cron` als Voraussetzung, Halt ohne pg_cron, `pg_cron` bleibt beim Rückweg); Absatz zur Reihenfolge („Seit ath-pz7.20 braucht auch 0162 pg_cron“) und im 0162-Absatz; „kamen danach dazu“ um die Proben des Nachtlaufs; Schritt 1 Zeile 0162 um `training_starts_loeschen` (und Erläuterung); `schritt-2-struktur` Zeile 0162 um zwei Werte (Funktion da; keine der drei Rollen darf sie ausführen), weiter 18 Zeilen; 2.6 Tabelle Zeile 0162; Abschnitt „0162“: Beschreibung des Auftrags (Zeit, Sommer/Winter, Lebensdauer, Protokoll, Rechte), 0162-A mit drei neuen Spalten und Erwartung, 0162-B Meldungen, neue Abfrage `0162-auftrag` mit Erwartung und „am Tag danach“, Rückweg-Meldungen.
- `docs/datenschutz/gesundheitsdaten.md`, Zeile `training_starts`: „jede Nacht alles vor heute“, lebt höchstens einen Tag (höchstens 26 h 05 min), solange der Auftrag läuft; Protokoll hält nur die Zahl.
- Nicht geändert: `0163`, `scripts/test-migrations.mjs` (siehe Punkt 3 unter Evidence), `scripts/datenschutz/pruefe.mjs`.

Why:
- Plan Storage 5 (HG 28.12.2026, ath-diw): jede Nacht nach Mitternacht (Berlin, Sommer und Winter) alle Beginne vor heute löschen, nach dem Muster von 0159. 00:05 in der Zeitzone von pg_cron ist bei UTC 01:05 MEZ bzw. 02:05 MESZ. Was gelöscht wird, hängt nicht an der Laufzeit, sondern am Berliner Ausdruck im Rumpf (derselbe wie Auslöser und 0156); so bleibt ein Beginn von heute auch bei einem Lauf kurz nach Mitternacht oder unter einer anderen Sitzungszeitzone.
- Funktion statt SQL direkt im Befehl: Der Befehl ist eine Zeichenkette; Abschnitt 7 von `test-migrations.mjs` und die md5-Selbstprüfung sehen nur einen Funktionsrumpf. So prüfen beide den Ausdruck.
- security invoker statt definer: Kein Angemeldeter darf sie rufen; falls doch, löschte sie nur unter seinen Zeilenregeln. Definer hätte eine Ausnahme in `test-migrations.mjs` (EXEMPT) verlangt.
- Ohne pg_cron alles oder nichts (wie 0159): Ein Beginn, der nie gelöscht wird, ist die Lücke, die HG geschlossen haben will; still ohne Auftrag weiterzumachen sähe aus wie erledigt (Satz 2). Folge: Ohne pg_cron kann der Code von ath-pz7.20 nicht live. Siehe Questions.
- Die RLS-Bedingung in der Selbstprüfung: Der Auftrag liefe sonst „succeeded“ und löschte still nichts (Satz 4).

Interface:
- `public.training_starts_loeschen() returns integer`: nicht für die App. EXECUTE nur postgres. Kein Backend- oder Frontend-Weg ruft sie; ein Aufruf mit Dienstschlüssel scheitert (permission denied).
- pg_cron-Auftrag `beginne_loeschen`, `5 0 * * *`, Befehl `select from generate_series(1, public.training_starts_loeschen())`, als postgres.
- Für backend: Das Aufräumen eigener Beginne früherer Tage im Route Handler (Plan Backend 2) bleibt richtig, ist aber nicht mehr die einzige Löschung; ein Beginn von gestern ist nach 01:05/02:05 Berliner Zeit ohnehin weg. Lesen und Sperren unverändert (`gemeldet_am = heuteBerlin()`).
- Tabelle, Regeln, `block_week_cells` unverändert gegenüber Durchgang 1.

Evidence (alles lokal; über die echte Datenbank sagt nichts davon etwas):
- Vorhersage vor jeder Messung: `erwartung-storage-2.md` (08:5x UTC), mit Nachtrag 09:02 UTC nach einer widerlegten Vorhersage (unten).
- **Ohne pg_cron** (`ohne-pgcron.mjs`, `ohne-pgcron.txt`), auf dem Stand ohne 0162, mit der echten Datei und je einer verfälschten Stelle: (a) Vorprüfung sucht eine nicht angebotene Erweiterung, (b) `create extension` auf unbekannten Namen. Je gesendet Zeile für Zeile ohne Abbruch beim ersten Fehler und als EIN Abfragetext (`psql -c`). In allen vier Fällen danach: Tabelle, Auslöser-Funktion, Löschfunktion nicht da, 0 Aufträge `beginne_loeschen`, Auftrag von 0159 unberührt (1). Erster Fehler: (a) „0162 abgebrochen: Das Projekt bietet pg_cron nicht an …“, (b) „extension "pg_cron_gibt_es_nicht" is not available“. Wie der SQL-Editor von Supabase sendet, bleibt ungeprüft.
- Einspielen: `supabase migration up --local --include-all` → 0162 und 0163 angewandt (`migration-up-3.txt`). Danach (`stand-2.sql` über `lauf.mjs`): 164 Migrationen; Aufträge `beginne_loeschen` (`5 0 * * *`, postgres, aktiv) und `vbg_nachweise_loeschen`; `training_starts_loeschen` proacl `{postgres=X/postgres}`, md5 `bafbe782…`; EXECUTE und USAGE auf cron: anon f/f, authenticated f/f, service_role f/f, postgres t/t; Tabelle Eigentümer postgres, RLS an, nicht erzwungen.
- **Zweiter Lauf = No-op** (K7, zurückgerollt, `kette-K7-zweiter-lauf.txt`): Katalog vorher/nachher 386 Objekte, 0 Abweichungen (`kat2-*.sql`: Funktionen samt Rumpf und ACL, Regeln, Tabellen- und Spaltenrechte, Auslöser, Standardrechte, **dazu pg_cron-Aufträge ohne jobid und ACL des Schemas cron**; Zählzeile korrigiert, sie zählte in Durchgang 1 ohne FROM). Meldung „training_starts schon da … zweiter Lauf“ und Schluss ohne Abweichung; danach genau zwei Aufträge.
- **Rückweg** (K8, zurückgerollt, `kette-K8-rueckweg.txt`): Rückweg 0163, Rückweg 0162 („1 Auftraege beginne_loeschen entfernt“; danach nur `vbg_nachweise_loeschen`, pg_cron 1, Löschfunktion weg), Rückweg 0162 zweites Mal („schon weg“, „0 Auftraege“), 0162, 0163 → Katalog 386/386, 0 Abweichungen. K5b: Rückweg 0162 vor dem von 0163 bricht weiter ab und nennt nur `block_week_cells(uuid,date,date)` (`kette-K5b.txt`).
- **Probe** `angriffe.mjs` gesund: **OK – 798 Proben** (786 + 12, wie vorhergesagt; `angriffe-gesund-2.txt`, am Schluss erneut `angriffe-schluss-2.txt`).
- **Mutanten** über `--mutante13`, je ein ganzer Lauf, zurückgerollt (`mutanten-nacht.mjs`, `mut13-M22…M26.sql/.out`, `mutanten13-zusammenfassung-M22-M26.txt`). Gemessen = vorhergesagt, kein Rot außerhalb des Blocks:
  - M22 Rumpf mit `current_date` (gemessen 08:57 UTC = 09:57 Berlin, also h < 11): 1 rot, „Nachtlauf laesst den Beginn von gestern stehen (Sitzung Etc/GMT+12)“. Die Regel für andere Stunden steht in der Vorhersage (h < 11: GMT+12; 11–12: beide; ab 13: „behaelt heute“ unter GMT-14); gemessen habe ich nur die eine Stunde.
  - M23 `grant execute … to authenticated`: 3 rot (Athlet, Athletiktrainer, Admin).
  - M24 `grant execute … to service_role`: 1 rot (Dienstschlüssel).
  - M25 Auftrag entfernt: 7 rot (P1 und die sechs Laufproben).
  - M26 `<=` statt `<`: 2 rot („behaelt heute“, beide Zonen).
- **Mutanten an der Selbstprüfung**, je zurückgerollt (`laufe-s.mjs`, `mutanten-0162-S.txt`): heil → Schluss ohne Abweichung. S2 (`grant execute … to authenticated` vor der Selbstprüfung) → Abbruch, **aber an der ACL-Prüfung** („nicht wie erwartet (… EXECUTE fuer eine fremde Rolle)“), nicht an der `has_function_privilege`-Zeile, die ich vorhergesagt hatte. Das belegt nur die ACL-Prüfung; die Zeile mit den wirksamen Rechten (fängt eine Vergabe über Rollenmitgliedschaft) habe ich nicht einzeln mutiert. S3 (Zeitplan `5 23 * * *`) → „Auftrag beginne_loeschen nicht wie geplant“. S1 (FORCE RLS) → kein Abbruch, wie im Nachtrag vorhergesagt (s. u.).
- **Widerlegte Vorhersage, behobener Fehler in meinem eigenen Entwurf:** Ich hatte vorhergesagt, dass der Auftrag unter `force row level security` nichts löscht, und die Selbstprüfung entsprechend `(Eigentümer or bypassrls or super) and not force` geschrieben. Gemessen (`force-rls-demo.txt`): postgres löscht auch mit FORCE, weil postgres lokal `rolbypassrls = t` hat (`rolsuper = f`). Die Bedingung war also strenger als die Wirklichkeit und hätte einen funktionierenden Auftrag abgewiesen. Korrigiert auf `rolsuper or rolbypassrls or (Eigentümer and not force)`. Nachweis mit einer eigenen Rolle ohne bypassrls als Eigentümerin, zurückgerollt (`force-rls-demo.sql`, `force-rls-demo-3.txt`; Lauf 2 scheiterte an fehlendem CREATE auf `public`, `force-rls-demo-2.txt`):
  - L1 postgres ohne force: bedingung true, gelöscht 1 · L2 postgres mit force: true, 1 · L3 Eigentümerin ohne bypassrls ohne force: true, 1 · L4 dieselbe mit force: **false, 0**. Bedingung und Verhalten stimmen in allen vier Lagen überein; L4 ist der Fall, gegen den die Prüfung steht. Die Rolle ist danach weg (`rest-2.txt`: zz_rollen 0).
  - Die erste Fassung der Demo zählte „übrig“ im selben Satz vor dem Löschen; diese Zahl sagt nichts.
- **Lebensdauer gerechnet** (`lebensdauer.mjs`, `lebensdauer.txt`), je Tag über 2026 und 2027 mit der echten Berliner Zeitzone: Tage, die in Winterzeit beginnen (303), immer 25 h 05 min; Tage, die in Sommerzeit beginnen (427), immer 26 h 05 min; auch an den Umstellungstagen. Höchstens 26 h 05 min.
- **Punkt 3, `test-migrations.mjs` nach dem Merge** (ath-yjo.3): Abschnitt 7 ist da, beide Teile laufen (18 Selbsttest-Fälle „Selbsttest Berlin“ und die Prüfung „Kalendertag nur in Berlin ab 0156“), alle grün. Die Gesamtzahl fiel 518 → 467. Mechanisch je Art gezählt, alte Fassung (587ebd7) gegen neue (`zaehle-tm.mjs`): Abschnitte 1, 4, 6, 7 gleich; die 112 Einzelprüfungen je Funktion der alten Abschnitte 2/3 sind in eine Sammelprüfung „Funktionen: Rechtepruefung, search_path und Ausfuehrrecht“ mit 59 Selbsttests aufgegangen, „Selbsttest anon“ 24 → 26. Für 0162 und 0163 sagen die neuen Regeln nichts Falsches: 0162/0163 grün, auch mit der neuen Löschfunktion (kein definer, `grant execute` in derselben Datei, Berliner Ausdruck im Rumpf). Ich habe darum keine Regel geändert. Der Kommentar „keine der 161 Migrationen legt so eine Funktion an“ (Zeile 165) gilt auch für 164 (grep: keine Funktion außerhalb von public); die Zahl ist der Stand von ath-yjo.3, ich habe sie nicht angefasst.
- Abschnitt 7 sieht die Zeichenkette des cron-Befehls nicht (dynamisches SQL, dort als Grenze benannt); der Befehl ruft nur die Funktion, deren Rumpf geprüft wird.
- `node scripts/test-migrations.mjs`: **OK – 467 Prüfungen grün (164 Migrationen)** (`test-migrations-5.txt`). `node scripts/test-sicherheit.mjs`: **OK – 10** (`test-sicherheit-3.txt`). `node scripts/test-cod-tests.mjs` (liest den Fahrplan): ok – 37.
- `scripts/stack-env.sh node scripts/datenschutz/pruefe.mjs`: ohne Fehler, „Fingerabdruck gleich – alle Konstruktionen zurueckgerollt“ (`pruefe-3.txt`, nach der Änderung an `gesundheitsdaten.md`); Q1 `training_starts|person|t|t|f|4|f|f|t|t` wie in Durchgang 1; Q5 `training_starts: training_starts_tag`. Q3 bleibt für die leere Tabelle blind (`moeglich=0`, wie in Durchgang 1 gemeldet).
- Fahrplan-Abfragen lokal, ausgeschnitten aus der Datei (`fahrplan-abfragen.mjs`, `fahrplan-lauf-2.txt`): Zählabfrage 0162 maschinell gleich dem Kopf; 0162-A `t, t, 19188, 7380, 0, 2026-12-28, 1, 1.6.4, GMT`; `0162-auftrag` eine Zeile wie erwartet (`letzter_lauf` leer); 0162-C 4 Zeilen wie bisher; Struktur 18/18 true (Zeile 0162 `true/4/1/true/false/false/true/false`); Schritt 1 32/32 true. Zurückgerollt nach Rückweg 0163 und 0162: Schritt 1 Zeilen 0162 und 0163 false, Strukturzeile 0162 false; alles andere unverändert. `rueckweg-vorher` läuft (`begonnene_uebungen` 0).
- Rückstände (`rest-2.txt`): 164 Migrationen, starts 0, Blöcke 0, zz-Rollen 0, zz-Objekte 0, Aufträge `beginne_loeschen`, `vbg_nachweise_loeschen`, staff_teams 10, Warm-up 7 380, `training_starts` Eigentümer postgres, nicht erzwungen. Außerhalb zurückgerollter Transaktionen habe ich nur `supabase migration up` (0162, 0163) geschrieben. 0162 und 0163 bleiben eingespielt. Die eingespielte 0162 stammt aus der Fassung vor der Korrektur der RLS-Bedingung; die Objekte sind dieselben (Rumpf-md5 gleich, nur der do-Block der Selbstprüfung unterscheidet sich), und die endgültige Datei lief zurückgerollt gegen diesen Stand ohne Abweichung („heil“ in `mutanten-0162-S.txt`).
- Nicht gelaufen (Brief): `check.mjs`, `next build`.

Questions raised:
- **0162 hängt jetzt an pg_cron** (an den Lead, Entscheidung bei HG): Bietet das Projekt pg_cron nicht an, bricht 0162 ganz ab, und der Code von ath-pz7.20 (die Behebung von ath-kay) kann nicht live. Ich habe „alles oder nichts“ gewählt (wie 0159, und weil ein Beginn ohne Löschung die Lücke ist, die HG schließen wollte); 0162-A zeigt die Verfügbarkeit vorher als Halt. Die andere Möglichkeit wäre: Tabelle ohne Auftrag anlegen, mit Warnung und offener Lücke. Vermutung, nicht geprüft: Supabase bietet pg_cron in jedem Projekt an; `select count(*) from pg_available_extensions where name = 'pg_cron';` bestätigt oder widerlegt es.
- **Annahmen über die echte Datenbank** (Vermutungen, nicht prüfbar): `cron.timezone` ist UTC; postgres hat dort wie lokal `bypassrls`. Beides zeigen 0162-A (`zeitzone_cron`) und `0162-auftrag` (`auftrag_ohne_zeilenschutz`); stimmt das zweite nicht, bricht 0162 an ihrer Selbstprüfung ohne Änderung ab.
- **Datenschutz:** `cron.job_run_details` wächst mit jedem Lauf (Befehl und Zahl, keine Personendaten); pg_cron räumt es nicht auf, wie bei 0159. Kein Handlungsbedarf aus meiner Sicht, nur benannt.

Blockers: none

Blocked tool calls: none. (Ein `git show … --output=<datei>` schrieb nicht in die Datei, sondern auf die Ausgabe; das war kein Verbot, sondern meine falsche Annahme über die Option. Die alte Fassung hat danach `zaehle-tm.mjs` über `git show` in einem Kindprozess gelesen.)

Artefakte im Scratch (`/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz720/storage/`):
- `erwartung-storage-2.md` (Vorhersage mit Nachtrag)
- `ohne-pgcron.mjs`, `ohne-pgcron.txt`
- `migration-up-3.txt`, `stand-2.sql`, `md5-0162.mjs`
- `baue-kat2.mjs`, `kat2-vorher.sql`, `kat2-nachher.sql`, `kette-K7-zweiter-lauf.txt`, `kette-K8-rueckweg.txt`, `kette-K5b.txt`
- `nachtlauf13.txt`, `ersetze-angriffe-2.mjs`, `angriffe-gesund-2.txt`, `angriffe-schluss-2.txt`
- `mutanten-nacht.mjs`, `mut13-M22…M26.sql`, `mut13-M22…M26.out`, `mutanten13-zusammenfassung-M22-M26.txt`, `mut0162-S1…S3.sql`, `laufe-s.mjs`, `mutanten-0162-S.txt`
- `force-rls-demo.sql` (zweite Fassung), `force-rls-demo.txt`, `force-rls-demo-2.txt`, `force-rls-demo-3.txt`
- `lebensdauer.mjs`, `lebensdauer.txt`
- `zaehle-tm.mjs`, `tm-alt.mjs` (leer, 0 Bytes, siehe Blocked tool calls; nicht verwenden, darf weg), `tm-zaehl-alt/`, `tm-zaehl-neu/` (Kopien mit Verweisen auf den Worktree)
- `fahrplan-lauf-2.txt`, `abfrage-*.sql` (neu ausgeschnitten, darunter `abfrage-0162-auftrag.sql`)
- `test-migrations-4.txt`, `test-migrations-5.txt`, `test-sicherheit-2.txt`, `test-sicherheit-3.txt`, `pruefe-2.txt`, `pruefe-3.txt`, `rest-2.sql`, `rest-2.txt`

Für den Lead:
- Geänderte Dateien: `supabase/migrations/0162_beginn_je_uebung.sql`, `supabase/rueckweg/0162_rueckweg.sql`, `scripts/sicherheit/angriffe.mjs`, `docs/grosses-update.md`, `docs/datenschutz/gesundheitsdaten.md`.
- Beads: ath-diw nach Gate B als `fixed → ath-pz7.20` schließen (Auftrag in 0162, Proben in Abschnitt 13).
- Mögliche Befunde, class h: (1) `test-migrations.mjs` Abschnitt 7 sieht cron-Befehle als Zeichenkette nicht (heute ruft der einzige neue Befehl nur eine geprüfte Funktion); (2) der Kommentar mit „161 Migrationen“ in `test-migrations.mjs` trägt einen alten Stand.
- `docs/fehlerarchiv.md` (docs-Durchgang, falls gewollt): Meine eigene Selbstprüfung war zuerst strenger als die Wirklichkeit (bypassrls übersehen) und wurde durch die Messung vor der Auslieferung korrigiert; Muster eher „Behauptung statt Rechnung“.
- Die Kette in Fahrplanreihenfolge vor 0155 (K2 aus Durchgang 1) ist mit dem Auftrag nicht wiederholt; der Fahrplan sagt das.

## Backend report — ath-pz7.20

Did:

**Backend 1, Regel „begonnen“** (`src/lib/training/beginn.ts`, neu)
- `begonneneUebungen({ form, notes, basen, uebungen })` → `string[]` (`:59`). Rechnet je Übung über `abweichungenDerUebungen`. Das ist die Rechnung von `traegtEchteEingabe`, aus `src/lib/training/entwuerfe.ts:153` herausgelöst und dort weiter benutzt, ohne Verhaltensänderung. Es gibt also keine zweite Antwort.
  - Warm-up wird übersprungen.
  - Eine Übung, die sich nicht auswerten lässt, gilt als begonnen.
  - Die Reihenfolge folgt `uebungen`.
- `leseBeginnAnfrage(body)` (`:96`): nur UUIDs, ohne Doppelte, höchstens `MAX_BEGINNE = 100`.
- `meldbareUebungen({ gefragt, zeilen, playerId, heute })` (`:121`): Eine Übung ist meldbar, wenn sie zum eigenen Plan gehört, kein Warm-up ist und `heuteTrainierbar` gilt. Alles andere kommt als `abgelehnt` zurück, nicht als Fehler.
- `heuteTrainierbar({ plan, tag, heute })` in `src/lib/training/einheitDatum.ts:108`. **Das ist die eine benannte Stelle für ath-9bs**: `pruefeDatumDerEinheit({ …, logDate: datumDerEinheit(…), wer: "athlet" }) === null`. Die Route fragt nur sie.

**Backend 2, Route** (`src/lib/training/beginnRoute.ts` und `beginnServer.ts`, beide neu)
- `POST`:
  - Content-Type nicht JSON → 415.
  - `requireUser` leitet um → 401; sonstiger Fehler → 502.
  - Rolle nicht `player` → 403.
  - Körper länger als `MAX_KOERPER = 8192` Zeichen → 413.
  - Unlesbar → 400.
  - Danach nur `createClient()` (Cookie des Athleten), kein Dienstschlüssel. Er wird nicht einmal importiert; der Test prüft das statisch und lässt `createAdminClient` werfen.
- Im Protokoll steht nur `[beginn] <art> gescheitert`, ohne Kennung, Namen oder Datenbanktext.
- `meldeBeginne` (`beginnServer.ts:69`) braucht 2 Runden:
  - (1) `selectIn training_exercises` mit Tag und Plan, daneben das Wegräumen eigener früherer Beginne (`lt gemeldet_am heute`, Fehler ohne Folge).
  - (2) Upsert `{training_exercise_id, player_id}` mit `onConflict training_exercise_id`.
  - Das Datum setzt der Trigger aus 0162. Wiederholt oder gleichzeitig aufgerufen schadet es nicht, weil es ein Upsert auf den Primärschlüssel ist.
- `nimmBeginneZurueck` (`:110`) löscht `eq player_id` und `in ids`, eine Runde.
- `loescheBeginne` (`:122`) wirft nie und arbeitet in Stücken zu 150.
- **Abweichung vom Planwortlaut:** „Zurücknehmen des Tages“ geht über die Übungskennungen des Tages (`{art:"zuruecknehmen", uebungen}`), nicht über eine Tageskennung. Das kostet eine Runde statt zwei (Tag → Übungen), und die Seite kennt die Kennungen ohnehin.
- **Eigentum:** `src/app/**/route.ts` gehört laut Team-Karte frontend. Die Logik steht deshalb in lib/. Frontend legt `src/app/training/beginn/route.ts` mit genau einer Zeile an: `export { POST } from "@/lib/training/beginnRoute";`

**Backend 3, Sperre** (`src/lib/blocks/belegung.ts`)
- `beginneVonHeute(sb, ids, heute, {mitAthlet})` ist der **einzige** Leser von `training_starts`. Er filtert nur in der Abfrage (`eq gemeldet_am heute`), damit ein Mutant ohne Filter auffällt.
- `tagesBelegung` liest die Beginne in der vorhandenen zweiten Stufe neben Sätzen und Notizen. Die Zahl der Runden bleibt gleich. `Belegung = {belegt, erfasst, eingetragen, begonnen}`. **`erfasst` heißt weiter „gesperrt“ und enthält die Beginne** (G6-Wortlaut). `eingetragen` und `begonnen` dienen nur dem Wortlaut.
- `uebungsSperre(sb, ids, heute)` gibt `{gesperrt, nurBegonnen}` zurück. `uebungenMitEintraegen` ist `uebungsSperre().gesperrt`.
- `katalogUebungSperre` gibt `"gemacht" | "begonnen" | "frei"` zurück. Ein Beginn trifft über `player_id|training_exercise_id`, also auch eine gewählte Alternative (G5). `katalogUebungErfasst` ist `!== "frei"`.
- `planeMitErfasstenWerten`, `gesperrteWochentage` und `gesperrteEinheiten` nehmen `heute` als Parameter und geben `nurBegonnen` mit.
- `heute` lässt sich überall einspeisen; der Standard ist `heuteBerlin()`.
- Ein Lesefehler der Beginne wirft und wird nie zu „frei“. Das gilt ebenso für eine fehlende Tabelle (`relation does not exist`) und für `permission denied`; geprüft in Abschnitt 15.

**Backend 4, Tausch** (`src/lib/training/e1rmNachTausch.ts:332`)
- `tauschePlanUebung` liest den Beginn neben dem Planeintrag, im selben `Promise.all` (`:342`).
- Bei einem Beginn von heute (`:350`) gibt es `{ok:false, message:"Nicht getauscht: <Name> hat heute mit dieser Übung begonnen …"}` zurück, vor `planeUmzug` und ohne Wurf.
- Ein Lesefehler geht in den vorhandenen catch: „Nicht getauscht“, nichts geändert.

**Backend 5, `coreSave`** (`src/app/training/actions.ts:610-616`)
- Nach dem Schreiben laufen `datumSichern()` und, nur im Athletenweg, `loescheBeginne(supabase, playerId, [...slots.keys()])` parallel. Das ist keine Runde mehr.
- Es läuft mit dem `supabase` des Aufrufs, also dem Client des Athleten.
- Scheitert es, hat das keine Folge für das Speichern. Der Betreuerweg nimmt nichts zurück.

**Backend 6, Absagen** (gemeinsame Sätze in `belegung.ts`)
- `beginnSatz(name, "uebung"|"tag")` und `BEGONNEN_SPERRT_BIS`.
- `nichtGeaendertBei(namen, was, nurBegonnen)` und `nichtGeaendertAn(tage, nurBegonnen)`. Bei `nurBegonnen` tragen sie den Zusatz „… oder heute begonnen und noch nicht gespeichert. Heute Begonnenes ist gesperrt, … Übungen, die noch nicht begonnen sind, lassen sich einzeln ändern.“
- Kein „gerade“.
- `loescheEintraegeDerUebung` (`src/app/admin/live/actions.ts:150`) sagt „lässt sich jetzt entfernen“ nur, wenn sicher kein Beginn von heute besteht. Bei einem Beginn folgt der Beginn-Satz. Ist der Beginn nicht lesbar, wird nichts zugesagt.
- **Vorher/Nachher** (sichtbar, Beispiel Anna):
  - Übung vorher: „Nicht entfernt: Erst die Einträge löschen …“. Übung nachher, bei nur begonnener Übung: „Nicht entfernt: Anna hat heute mit dieser Übung begonnen und noch nicht gespeichert. Gesperrt, bis Anna speichert oder verwirft, sonst bis Mitternacht.“
  - Tag nachher: „Nicht geleert: Anna hat heute mit diesem Training begonnen und noch nicht gespeichert. Gesperrt, bis Anna speichert oder verwirft, sonst bis Mitternacht. Übungen, die noch nicht begonnen sind, lassen sich einzeln ändern.“
  - Katalog nachher: „Nicht gelöscht: Ein Athlet hat heute mit dieser Übung begonnen und noch nicht gespeichert. Heute Begonnenes ist gesperrt, bis der Athlet speichert oder verwirft, sonst bis Mitternacht.“
  - Mit Satz **und** Beginn bleibt der alte Satz-Wortlaut, denn dort hilft „Einträge löschen“.
  - Die exakten Texte stehen als Erwartung in `scripts/test-belegung.mjs` Abschnitt 14b.

**Backend 7, Block** (`src/app/admin/blocks/actions.ts`)
- `loadBlock` liest `error` von `block_week_cells`. Bei einem Fehler setzt es `BlockDetail.zellenFehler` (`:334`, Typ in `src/lib/blocks/types.ts`) und baut keine Zellen statt leerer.
- `begonnen: first?.begonnen === true` (`:363`, `:381`). Eine fehlende Spalte (vor 0163) gilt also als `false`.
- `MatrixCell.begonnen` geht in `gesperrteDaten` ein (`src/lib/blocks/matrix.ts:122`, `state === "logged" || begonnen === true`). Damit sehen `vorlagenwahl.vorschauZahlen` (`src/lib/blocks/vorlagenwahl.ts:634`) und `BlockMatrix` (`src/components/blocks/BlockMatrix.tsx:481`) die Sperre ohne eigene Änderung.
- „Erledigt“ und ✓ zählen weiter nur `state === "logged"`, nach Regel 4.

**Backend 8, Tests** (siehe Evidence)
- `scripts/test-beginn.mjs` ist neu, mit 90 Prüfungen.
- Erweitert: `test-belegung.mjs` (Abschnitte 14b und 15, Runden, Kaskade, Regelliste), `test-e1rm-tausch.mjs` (5 Fälle), `test-einheit-datum.mjs` (Zurücknehmen nur im Athletenweg, 2 Gegenproben) und `test-block-matrix.mjs` (4 Prüfungen).

**G6, jeder Leser der Sperre einzeln** (Zeilen von heute, mit `grep -rnE` über `src` gesucht):

| Leser | Datei:Zeile | sieht Beginn | Wortlaut |
|---|---|---|---|
| deletePlan | `src/app/admin/plans/actions.ts:300` (`planeMitErfasstenWerten`) | ja, über `erfasst` | unverändert `PLAN_MIT_EINTRAEGEN` (h, siehe Questions) |
| deletePlans | `plans/actions.ts:363` | ja | unverändert („stehen schon Einträge“, h) |
| archivePlans (künftige Wochen bleiben) | `plans/actions.ts:454` | ja | keine Absage, die Woche bleibt einfach |
| removeUnit | `plans/actions.ts:820-822` | ja | Beginn-Satz (`nurBegonnenUnter`) |
| removeWarmupFromPlanDay | `plans/actions.ts:943` | ja (`uebungenMitEintraegen`) | unverändert: Warm-ups tragen keinen Beginn (0162-Regel, `begonneneUebungen` überspringt) |
| removeTrainingExercise | `plans/actions.ts:1042` | ja (`uebungsSperre`) | Beginn-Satz, geprüft |
| changeTrainingExercise | `plans/actions.ts:1214` → `tauschePlanUebung` | ja | „Nicht getauscht: …“, geprüft |
| clearDay | `plans/actions.ts:1270-1272` | ja | Beginn-Satz, geprüft |
| clearDayForRoster | `plans/actions.ts:1357` (`gesperrteWochentage`) | ja | `nurBegonnen` weitergegeben |
| applyDayTemplateForRoster | `plans/actions.ts:1490` | ja | `nurBegonnen` weitergegeben |
| kopiereTage (copyDay, copyWeekForRoster, copyWeek, copyWeekToFollowing) | `plans/actions.ts:1745` | ja | `nurBegonnen` weitergegeben; copyWeek geprüft |
| setBlockWeeks | `src/app/admin/blocks/actions.ts:1120` | ja | `eingetragenOderBegonnen` |
| setBlockWeekdays | `blocks/actions.ts:1247` | ja | `eingetragenOderBegonnen` |
| deleteBlock | `blocks/actions.ts:1598` (`planeMitErfasstenWerten`) | ja | unverändert („kept“-Namen, h) |
| vorlageAnwenden / applyTemplateToCells (`zieleSchreibenSchritte`) | `blocks/actions.ts:2071` | ja | `nurBegonnen` |
| clearCells | `blocks/actions.ts:2427` | ja | `nurBegonnen` |
| warmupAnwenden / warmupLoeschen (`zielTageOhneErfasste`) | `blocks/actions.ts:2534` | ja | `nurBegonnen` |
| copyBlockWeek (`lockedDayIds`) | `src/app/admin/blocks/week-actions.ts:87-95` | ja | **in diesem Durchgang nachgezogen**: `lockedDayIds` gibt `{gesperrt, nurBegonnen}` zurück, die Meldung `:276` nennt den Beginn; geprüft (14b copyBlockWeek) |
| dayHasLogs (applyTemplateDay, Rennschutz zwischen Prüfen und Schreiben) | `src/lib/plans/applyTemplate.ts:130` | ja, über `erfasst` | keine eigene Absage (gibt `false`, Aufrufer zählt „übersprungen“) |
| loadDayTemplate | `src/app/admin/templates/actions.ts:1123` (`gesperrteEinheiten`) | ja | `tagGesperrt(…, nurBegonnen)` |
| loadWeekTemplate | `templates/actions.ts:1196` | ja | ebenso |
| applyTemplateToAthletes | `templates/actions.ts:1320` | ja | `nurBegonnen` |
| insertWarmupIntoPlanDay | `templates/actions.ts:1507` (`uebungenMitEintraegen`) | ja | unverändert, Warm-ups (s. o.) |
| deleteExercise | `src/app/admin/exercises/actions.ts:215` (`katalogUebungSperre`) | ja, auch gewählte Alternative | eigener Satz, geprüft |
| changeExercise (Live) | `src/app/admin/live/actions.ts:54` → `tauschePlanUebung` | ja | „Nicht getauscht“ |
| removeExerciseFromDay (Live) | `live/actions.ts:93` | ja | Beginn-Satz, geprüft |
| loescheEintraegeDerUebung | `live/actions.ts:150` | liest Beginn für den Wortlaut | geprüft |
| belegung intern: `planeMitErfasstenWerten` `:580`, `gesperrtNach` `:701` | `src/lib/blocks/belegung.ts` | ja | – |
| Block-Matrix: `gesperrteDaten` | `src/lib/blocks/matrix.ts:122`; Aufrufer `vorlagenwahl.ts:634`, `BlockMatrix.tsx:481`, `matrix.ts:162/188` | ja, über `cell.begonnen` | – |
| `planZugang.ts` | – | liest keine Sperre | – |

Why:
- Eine Antwort je Frage. „Begonnen“ ist dieselbe Rechnung wie „ungespeichert“ beim Abmelden. Die Sperre bleibt die eine Menge `erfasst`, Beginne eingeschlossen. Darum sieht jeder vorhandene Leser den Beginn ohne eigene Änderung, und ein vergessener Leser kann den Tag nicht als frei sehen. Geändert wurde je Leser nur der Wortlaut.
- Das Datum wird nur in der Abfrage gefiltert und nie im Code nachgerechnet. Gezählt wird `gemeldet_am` (Berliner Tag durch den Trigger), nicht das Datum der Einheit (Regel 2). In `belegung`, `beginnServer` und `beginnRoute` gibt es kein `current_date` und keinen UTC-Tag; das prüft ein statischer Test mit Gegenprobe.
- Ein Lesefehler wirft immer, nie „frei“ (Brief). Er wird abgefangen nur dort, wo nichts entschieden wird: im Wortlaut von `loescheEintraegeDerUebung` (dann keine Zusage) und im Wegräumen alter Beginne.
- Ladezeit:
  - Je Sperrprüfung eine Lesung mehr, aber **in derselben Runde**. In der Attrappe gezählt: 16 Runden `training_starts` neben den Sätzen, höchstens 3×GLEICHZEITIG Anfragen je Runde.
  - `coreSave` ohne neue Runde (parallel zu `datumSichern`), `tauschePlanUebung` ohne neue Runde (parallel zum Planeintrag).
  - Die Route braucht `requireUser` plus 2 Runden.
  - Neue sequentielle Runden gibt es nur in `removeExerciseFromDay`/`removeTrainingExercise`/`removeUnit` und Ähnlichem, wenn bei einer Absage der Name nachgeladen wird; das war vorher genauso.
  - Keine Seite mit Budget bekommt eine Runde dazu: `loadBlock` liest `begonnen` aus derselben Zeile von `block_week_cells`.
- Route statt Server-Aktion folgt dem Plan (Aktionen einer Seite warten hintereinander). Die Logik in lib folgt aus Eigentum und Prüfbarkeit.

Evidence:
- `node scripts/check.mjs -q` → `GRUEN – tsc und 137 Testskripte (317.0 s)`. Das ist der letzte Lauf nach allen Änderungen; ein früherer Lauf mit 255.8 s war ebenfalls grün.
- `npx tsc --noEmit` → keine Ausgabe (sauber), letzter Lauf nach der Größengrenze.
- Einzelläufe:
  - `test-beginn.mjs` → „beginn: 90 Prüfungen bestanden“
  - `test-belegung.mjs` → „belegung: 314/314 Prüfungen bestanden“; die Zeile „Server-Action fehlgeschlagen: copyWeek lesen“ ist ein gewollter Fehlerfall, schon vorher da
  - `test-e1rm-tausch.mjs` → 179 grün
  - `test-einheit-datum.mjs` → 346 bestanden
  - `test-block-matrix.mjs` → 63 OK
- **Mutanten**: 34, je einer nacheinander. Jeder Mutant ändert genau eine Stelle, lässt das Testskript laufen und stellt danach wieder her; die Wiederherstellung wird geprüft. Gelesen wird, ob genau die vorhergesagte FAIL-Zeile rot wird, nicht nur der Exitcode.
  - Ergebnis: „33 Mutanten, 0 anders als vorhergesagt“ und „1 Mutanten, 0 anders als vorhergesagt“ (Größengrenze), überall „wiederhergestellt true“. Danach war `check.mjs` grün.
  - Läufer und Liste liegen in `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz720/backend/` (`mutanten.mjs`, `mutanten.json`, `mutanten-2.json`).
  - Mutant → rote Prüfung:
    - Datumsfilter weg → „15 tagesBelegung: heute sperrt, gestern (UTC-Datum) nicht“ (11 FAIL) und „Beginn gestern: getauscht“
    - `erfasst` ohne Beginne → „14b clearDay: Tag mit Beginn“
    - `uebungsSperreAus` ohne Beginne → „14b removeExerciseFromDay: begonnen“
    - Katalog ohne Beginne → „14b deleteExercise: begonnen“
    - Katalog-Treffer ohne Athlet → „15 Katalog: Beginn des Wählenden“
    - Lesung ohne `player_id` → „15 katalogUebungSperre: gewählt und begonnen“
    - Lesefehler verschluckt → „15 Lesefehler: tagesBelegung wirft“
    - Tausch ohne Prüfung → „Beginn heute: nicht getauscht“
    - Tausch verschluckt Lesefehler → „Beginne nicht lesbar“
    - Warm-up gezählt → „1 Warm-up mit Satz: übersprungen“
    - meldbar ohne Athlet, ohne `heuteTrainierbar` oder ohne Warm-up-Regel → „4 abgelehnt…“
    - ohne Obergrenze → „2 101: abgewiesen“
    - ohne UUID-Prüfung → „2 abgewiesen: keine UUID“
    - `heuteTrainierbar` mit heute statt Datum der Einheit → „3 Wochentags-Plan, gestern“
    - Zurücknehmen fremder Beginne → „5 zurücknehmen: nur eigene“
    - Wegräumen fremder Beginne → „5 melden: wegräumen nur eigene“
    - Wegräumen nacheinander → „5 melden: zwei Runden“
    - Route ohne Rolle → „6 Betreuer → 403“
    - Route ohne JSON-Prüfung → „6 kein JSON → 415“
    - Route ohne Größengrenze → „6 Körper zu groß → 413“
    - Kennung im Protokoll → „6 Protokoll“
    - Korrekturweg sagt trotz Beginn zu → „14b loescheEintraegeDerUebung mit Beginn:“
    - Wortlaut ohne Beginn in copyWeek, clearDay, removeTrainingExercise, deleteExercise, copyBlockWeek (2×) → die jeweilige 14b-Prüfung
    - Matrix ohne `begonnen` → „Begonnen: gesperrt wie erfasst“
    - loadBlock ohne `begonnen` → „14b loadBlock: begonnen“
    - loadBlock ohne Fehler → „14b loadBlock: Lesefehler“
- `git diff --stat`: 17 geänderte Dateien. Neu: `src/lib/training/beginn.ts`, `beginnServer.ts`, `beginnRoute.ts` und `scripts/test-beginn.mjs`.
- Nicht gelaufen (laut Brief): `next build`, `next dev`, die lokale Datenbank, `angriffe.mjs`, `pruefe.mjs`.
- **Bewusst nicht abgedeckt:**
  - Ob `coreSave` den Client des Athleten benutzt, unterscheidet die Attrappe nicht; das sieht man nur am Code.
  - Die Zeilenregeln (RLS) von `training_starts` kennt die Attrappe nicht. Wer den Beginn lesen darf, entscheidet die Datenbank (storage, Probe).
  - Der Route Handler läuft gegen Stubs von `next/server`, `supabase/server` und `auth`, nicht im echten Next.
  - Die Verdrahtung in der Seite (Effekt, Warteschlange) ist Sache von frontend und dem Gerätedurchgang.

**Schnittstelle für frontend**
1. **Route anlegen:** `src/app/training/beginn/route.ts` mit einer Zeile, `export { POST } from "@/lib/training/beginnRoute";`.
   - Achtung Middleware: Ohne Anmeldung leitet `src/lib/supabase/middleware.ts:107` **vor** der Route auf `/login` um (307), es kommt also nicht 401 zurück.
   - Mit `fetch(…, { redirect: "manual" })` kommt dann `opaqueredirect`. Das wie ein Scheitern behandeln (wie `components/entwuerfe/ablauf.ts`), nicht als Erfolg.
2. **Anfrage:** `POST /training/beginn`, `Content-Type: application/json`, Körper `{ "art": "melden" | "zuruecknehmen", "uebungen": [<training_exercise_id als UUID>, …] }`.
   - Höchstens 100 Kennungen (`MAX_BEGINNE` aus `@/lib/training/beginn`) und höchstens 8 192 Zeichen.
   - Doppelte schaden nicht.
3. **Antworten**, immer JSON mit `Cache-Control: no-store`:
   - `200 {ok:true, gemeldet:string[], abgelehnt:string[]}` für melden. `abgelehnt` sind Warm-ups, fremde oder unbekannte Übungen und Tage, die heute nicht trainierbar sind. Sie nicht wieder melden und nichts anzeigen.
   - `200 {ok:true}` für zuruecknehmen.
   - 400, 401, 403, 413, 415 und 502 je mit `{ok:false}`.
   - Nur `ok:true` mit Status 2xx gilt als gemeldet. Alles andere legt die Übungen als ungemeldet zurück, ohne eigene Wiederholung (Plan Frontend 2).
4. **Regel im Browser:** `begonneneUebungen({ form, notes, basen, uebungen })` aus `@/lib/training/beginn`.
   - `form` und `notes` wie in `TrainingDayView` je `training_exercise_id`.
   - `basen` ist die Basis aus `slotStand` (`null` = keine).
   - `uebungen` ist die Liste `{training_exercise_id, is_warmup}` des Tages.
   - Ergebnis: begonnene Kennungen ohne Warm-up. Die Datei importiert nur `entwuerfe`, `einheitDatum` und `validate`, nichts Serverseitiges.
5. **Wann melden oder zurücknehmen:**
   - Ein Effekt auf `form`/`notes` meldet neu Begonnenes.
   - Ein wiederhergestellter Entwurf meldet nur, wenn der Tag heute trainierbar ist (`heuteTrainierbar` aus `@/lib/training/einheitDatum`, Datum über den Serverzeit-Versatz) und nicht im Betreuer-Modus (`targetPlayerId`).
   - Nach erfolgreichem Speichern und nach Verwerfen `zuruecknehmen` mit allen Übungskennungen des Tages, danach noch Begonnenes sofort neu melden (Regel 5, G4).
   - `coreSave` nimmt im Athletenweg serverseitig ohnehin alle Beginne der gesendeten Übungen zurück. Die Neumeldung muss also **nach** der Antwort des Speicherns hinausgehen.
6. **Block:** `BlockDetail.zellenFehler: string | null`. Ist er gesetzt, ist die Matrix leer, weil die Zellen nicht lesbar waren. Die Seite muss das sagen und darf nicht „leer“ zeigen.
   - `BlockCellRow`/`MatrixCell.begonnen?: boolean`. Eine begonnene Zelle sieht aus wie „belegt“ (`filled`, Regel 4).
   - `gesperrteDaten` zählt sie schon als gesperrt.

**Für docs** (backend darf `ARCHITEKTUR.md` nicht ändern)
- Eine neue Zeile „Welche Übung ist begonnen, was darf das Gerät melden?“ → `lib/training/beginn` (`begonneneUebungen`, `leseBeginnAnfrage`, `meldbareUebungen`), `beginnServer` und `beginnRoute`; Test `test-beginn.mjs`.
- Ergänzungen:
  - Zeile `:138` (`belegung`): Beginne von heute zählen in `erfasst`; `uebungsSperre`/`katalogUebungSperre`; `beginneVonHeute` ist der einzige Leser.
  - Zeile `:84` (`einheitDatum`): `heuteTrainierbar` ist die eine Frage für Route und ath-9bs.
  - Zeile `:135` (matrix): `begonnen`.
  - Zeile `:46` (`tauschePlanUebung`): lehnt bei Beginn ab.
  - Zeile `:80`: `abweichungenDerUebungen`.

Questions raised:
- **Wer sieht den Beginn** (Datenschutz und Sperre, an storage oder critical)? `training_starts` ist laut 0162 lesbar für den eigenen Athleten und `can_manage_player`.
  - Die Sperre liest mit dem Client des Betreuers. Wer `can_manage_player` nicht hat, aber trotzdem löschen darf, läse „frei“.
  - Löschen dürfen laut 0138/0158 dieselben Rollen (`can_plan_team`). Die Invariante „wer löschen darf, darf alle Quellen lesen“ (ARCHITEKTUR `:138`) gilt also, wenn `can_manage_player ⊇ can_plan_team` gilt.
  - Das ist Vermutung, ungeprüft. Belegen soll es eine Probe in `angriffe.mjs` Abschnitt 8 je Rolle (storage).
  - Für `deleteExercise` (Admin, Katalog) gilt dieselbe Frage.
- **Datenschutz:** In `training_starts` stehen nur Kennung, Athlet und Datum, kein Gesundheitswert. Löschung: nachts (pg_cron, 0162) plus Wegräumen beim nächsten Melden. Die Route protokolliert nichts Personenbezogenes. Der Eintrag in `docs/datenschutz/gesundheitsdaten.md` ist Sache von docs laut Plan.
- **Zurücknehmen je Übung statt je Tag:** Das weicht vom Planwortlaut Backend 2 ab (Begründung oben). Bitte bestätigen oder ablehnen.
- **Wortlaut, nicht nachgezogen (h-Befunde für den Lead):**
  - `deletePlan` (`PLAN_MIT_EINTRAEGEN`), `deletePlans` und `deleteBlock` sagen bei nur begonnenem Training weiter „stehen schon Einträge … archivieren“. Gesperrt wird richtig, aber der Satz nennt den Ausweg „bis Mitternacht“ nicht.
  - Vorschlag: Befund h, `Files: src/app/admin/plans/actions.ts, src/app/admin/blocks/actions.ts`, Größe S, `group:sperre-wortlaut`.
- **Richtung der Abhängigkeit:** `lib/training/beginn` → `entwuerfe` → `components/training/slotStand`. Die falsche Richtung war schon als Befund-Vorschlag bekannt (ARCHITEKTUR `:81`), jetzt hat sie einen Nutzer mehr.

Blockers: none

Blocked tool calls: none. Kein Aufruf wurde abgewiesen. Ein Hinweis zur Form: Einmal lief ein Befehl mit Pipe (`node scripts/test-einheit-datum.mjs 2>&1 | grep -v …`), entgegen der Regel „ein einfacher Befehl je Aufruf“. Er wurde nicht abgewiesen; danach habe ich keine Pipe mehr benutzt. Mehrere Aufrufe waren `python3 - <<'PY'`-Heredocs für Textersetzungen in eigenen Dateien; auch sie wurden nicht abgewiesen. Liegen geblieben ist nur, was ich selbst im Scratch-Ordner angelegt habe (`mutanten.mjs`, `mutanten.json`, `mutanten-2.json`). Im Worktree liegt nichts außer den gemeldeten Änderungen.

## Frontend report — ath-pz7.20 (Durchgang 1)

### Did

Neu:
- `src/app/training/beginn/route.ts`: eine Zeile, `export { POST } from "@/lib/training/beginnRoute";` (die Logik hat backend in `lib/`).
- `src/components/training/beginnWarteschlange.ts`: die Warteschlange, ohne React und ohne Browser (rein, mit Umgebung als Argument), plus `sendenPerFetch`. Kopfkommentar nennt Regeln und Grenzen.
- `src/components/training/beginnUmgebung.ts`: die echte Umgebung. Berliner Tag aus der Serverzeit (Versatz aus ath-a13: `serverZeit`, `versatzMessen(ladeMessung())`, nicht `logDate`), „abgemeldet“ aus `istAbgemeldet()` des Entwurfsspeichers (keine zweite Antwort).
- `scripts/test-beginn-warteschlange.mjs`: 120 Prüfungen (Verhalten T1–T22, Verdrahtung V1–V10, 24 Mutanten der Schlange und der Umgebung, 11 des Quelltexts (gezählt in den Listen `MUTANTEN` und `QUELLEN`)).

Geändert:
- `src/components/training/TrainingDayView.tsx` (Wiederherstellen-Effekt **nicht** angefasst, ath-9bs bleibt klein):
  - Ref auf die Schlange, `beginnMeldet = !coachMode && startAb == null`.
  - EIN Effekt auf `[form, notes, beginnMeldet]` ruft `begonneneUebungen(...)` und gibt das Ergebnis an `begonnen(...)`. Das deckt auch den wiederhergestellten Entwurf ab (er setzt form/notes).
  - Ein Effekt für `visibilitychange(hidden)`, `pagehide` und Abbau: `verlassen()`.
  - `discardDraft()`: am Ende `zuruecknehmen(alle Übungen ohne Warm-up, [])`.
  - `handleSave()`: im Zweig `if (r.ok)` direkt nach der neuen Basis `zuruecknehmen(alle, begonneneUebungen(Stand von jetzt, neue Basis))`.
  - Neuer Ref `beginnStand` (form, notes von JETZT), siehe „Why“.
  - Kein `await`, kein `fetch`, keine Meldung an den Athleten.
- `src/components/blocks/BlockMatrix.tsx`: bei `detail.zellenFehler !== null` statt der Tabelle `<div role="alert"><Feedback type="error" message={ZELLEN_NICHT_LESBAR} /></div>` mit dem **einen neuen Satz**: „Die Einheiten dieser Woche konnten nicht gelesen werden. Bitte die Seite neu laden.“ Der Datenbanktext wird nie gezeigt. Import um `Feedback` ergänzt (neben dem vorhandenen `SchliessbareMeldung`); `ZELLEN_NICHT_LESBAR` ist exportiert, damit der Test den Satz findet.

Block-Zelle nach Regel 4: **keine Änderung nötig**. Backend liefert eine begonnene Zelle als `state: "filled"` mit `begonnen: true`, sie zählt über `gesperrteDaten` als gesperrt, ist nicht „logged“/✓ und nicht in „erledigt“. Die Matrix zeigt sie deshalb schon wie jede gesperrte Zelle.

### Why

- Ein Effekt statt Stellen an Eingabe, Vollbild, Versuchen und Notizen: jeder Schreibweg landet in `form`/`notes`. „Halb umgestellt“ wird so unmöglich.
- Die Rechnung „was ist begonnen“ bleibt in `lib/training/beginn` (backend, `begonneneUebungen`), die Warteschlange rechnet nichts davon nach (Satz 1).
- Nach dem Speichern wird trotz serverseitiger Rücknahme in `coreSave` zurückgenommen: eine Meldung, die beim Speichern noch unterwegs war, kann sonst nach der Rücknahme beim Server ankommen und die Übung wieder sperren. Die Schlange schickt das Zurücknehmen erst NACH der laufenden Meldung und trägt deren Antwort nicht in die Merkliste ein (Zähler `gen`).
- **Eigener Ref `beginnStand` statt `eingabenJetzt`**: mein erster Entwurf las in `handleSave` zweimal `eingabenJetzt.current`; `scripts/test-slot-stand.mjs` zählt dessen Leser (genau 2) und wurde rot („nach dem Speichern bleibt Getipptes ungespeichert“, einzige rote Prüfung im ersten Gesamtlauf). Ich habe die Zählung **nicht** angefasst, sondern einen eigenen Ref geschrieben, der im Render denselben Stand trägt. Folge: zwei Refs mit ähnlichem Inhalt. Wenn der Lead das lieber über eine Anpassung der Zählung in `test-slot-stand.mjs` löst, ist das eine Zeile (Frage unten).
- Warteschlange (Zahlen sind Werte im Quelltext, nicht gemessen): Sammelfrist 500 ms, Antwortfrist 10 s mit Abbruch, Pause je Übung 5 s nach Fehlschlag, höchstens 100 Ids je Anfrage (`MAX_JE_ANFRAGE`, vom Test gegen `MAX_BEGINNE` aus `lib/training/beginn` geprüft). Höchstens eine Anfrage unterwegs, Reihenfolge erhalten. Ein Zurücknehmen entfernt noch nicht gesendete Meldungen derselben Übungen. Ein gescheitertes Zurücknehmen wird der nächsten Anfrage vorangestellt (`nachholen`). Nach dem Abmelden wird alles verworfen und nichts mehr angenommen. Der Tag der Merkliste ist der Tag des **Absendens**, nicht der Antwort (Mitternacht). Nur vom Server bestätigte Ids kommen in die Merkliste; „abgelehnt“ wird je Tag gemerkt und nicht wiederholt.

### Benannte Grenzen (nichts hiervon ist „gelöst“)

1. Eine per Zeitablauf abgebrochene Meldung kann den Server trotzdem erreichen und NACH einem späteren Zurücknehmen ankommen (der Abbruch bricht nur unser Warten ab). Die Merkliste vergisst sie, der Server nicht; frei wird die Übung erst durch Speichern, Verwerfen oder Mitternacht (Regel 7).
2. Beim Verlassen der Seite geht nur die **erste** wartende Anfrage mit `keepalive` hinaus; weitere bleiben liegen, wenn die Seite danach weg ist. Browser-Grenze von `keepalive` (64 KiB gemeinsam) und Seitenlebensdauer: nicht gemessen, ob ein iPhone sie bei `pagehide` ausliefert.
3. Ohne Netz gibt es keinen Schutz: gemeldet wird erst, wenn eine Anfrage durchgeht. Ein Betreuer kann in dieser Zeit entfernen.
4. Ein zweites Gerät desselben Athleten wird durch Speichern oder Verwerfen auf dem ersten frei (Plan Regel 7), nicht durch das zweite.
5. Auf Abgelehnte (z. B. Tag nicht heute trainierbar) wird je Übung und Tag nicht erneut gefragt; stellt sich später heraus, dass der Tag doch trainierbar war (Serveruhr), meldet erst der nächste Tag oder Speichern/Verwerfen neu.

### Evidence

Befehle und Ausgaben (jeweils einzeln, ohne Ketten):

- `node scripts/test-beginn-warteschlange.mjs` → `GRUEN test-beginn-warteschlange: 120/120`. Erster Lauf war 114/118 (vier rote Zeilen, alle Ursachen im Test, nicht in der Schlange; Einzelheiten in der Messung unten).
- `npx tsc --noEmit` → keine Ausgabe (grün), zuletzt nach der letzten Änderung am Speichern-Zweig.
- `node scripts/check.mjs -q` → `GRUEN – tsc und 138 Testskripte (285.9 s)`. Der Lauf davor, mit meiner ersten Fassung des Speichern-Zweigs, war `ROT – 1 von 139`: `test-slot-stand.mjs`, „Ansicht: nach dem Speichern bleibt Getipptes ungespeichert …“ (Leser von `eingabenJetzt.current` waren 4, nicht 2). Behoben wie oben beschrieben, dann grün. Das umfasst `test-entwurf-verdrahtung.mjs` (R1–R10), `test-design.mjs` (Ratsche) und `test-ladezeit.mjs`.
- `scripts/stack-env.sh npx next build` → Exit ohne Fehler, „Compiled successfully“, 72 Seiten; die Zeile `ƒ /training/beginn 0 B 0 B` (Route-Handler) und `ƒ /training/[dayId] 203 B 144 kB`. Eine Warnung der Edge-Laufzeit zu `@supabase/supabase-js` (`process.version`, Middleware) – nicht von mir, nicht verändert. Zum Vergleich der First-Load-JS von `/training/[dayId]` habe ich **keinen** Vorher-Stand gemessen: ob die Seite durch die Warteschlange wächst, ist offen (die Schlange hat 363 Zeilen, gezählt mit `wc -l`, und keine neue Bibliothek; ob das First-Load-JS wächst, ist geschätzt, ungeprüft). `scripts/ladezeit/zaehle.mjs` ist das Werkzeug von critical, nicht von mir gelaufen.
- `npx next lint` → **fragt interaktiv nach einer ESLint-Konfiguration** („How would you like to configure ESLint?“); im Repo gibt es keine. Ich habe nichts gewählt, abgebrochen, `git status` zeigt keine neue Datei. Lint ist damit **nicht gelaufen**; `next build` meldet „Skipping linting“. Mein `// eslint-disable-next-line react-hooks/exhaustive-deps` am Effekt steht wie an vier weiteren Stellen derselben Datei.

Mutationen (Vorhersage vorher geschrieben nach `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz720/frontend/erwartung-frontend-1.md`, Messung dort angehängt). Die Mutante wird im Speicher geladen, kein Quelltext wurde verändert, nichts zurückzunehmen:

| Mutante | rot (gemessen = vorhergesagt) |
|---|---|
| M1 keine Doppelten in der Schlange | T3, T5 |
| M2 Antwort nach Zurücknehmen trägt in die Merkliste ein | T6, T8 |
| M3 Zurücknehmen wartet auf die Sammelfrist | T6b, T7, T9, T14, T16, T18 |
| M4 „höchstens eine unterwegs“ entfernt | T3, T6, T7, T8 |
| M5 Zurücknehmen verwirft Wartendes nicht | T9 |
| M6 Tag bei Antwort statt beim Absenden | T12b |
| M7 keine Pause nach Fehlschlag | T13, T17, T19 |
| M8 Zurücknehmen wird nicht nachgeholt | T14 |
| M9 keine Antwortfrist | T15 |
| M10 / M10b Abmelden nicht beachtet (senden, weiter / begonnen) | T11b, T11c / T11a |
| M11 Verlassen ohne `keepalive` | T10 |
| M12 keine Stücke zu 100 | T18 |
| M14 erste Antwort gewinnt nicht | T15 |
| M15 abgelehnt zählt nicht | T16 |
| M16 alle Ids der Anfrage gelten als gemeldet | T17 |
| M17 Zurücknehmen leert die Merkliste nicht | T6b |
| M18 Merkliste ohne Tag | T12a, T12b |
| M19 Verlassen ohne eigene Prüfung „unterwegs“ | **keine, äquivalent** (`senden` prüft dasselbe; vor dem Lauf so vorhergesagt) |
| M20 `!res.ok` entfernt (Fehlerstatus mit `{ ok: true }`) | T21 |
| M21 `{ ok: true }` im Körper nicht verlangt | T21 |
| M22 Umgebung rechnet mit der Geräteuhr | T22 |
| M23 Umgebung mit eigenem „abgemeldet“ | T22 |
| M25 nach einer Antwort geht die nächste nicht weiter | T3, T6, T7, T8, T10, T14, T18 |

Quelltext-Mutanten S1–S10 (Route-Datei, Betreuer-Modus, Verwerfen/Speichern ohne Zurücknehmen, `await` im Verwerfen, Block ohne Hinweis, React-Import, Effekt ohne form/notes, Neumeldung mit alter Basis, `pagehide` entfernt): je die vorgesehene V-Prüfung rot. **S11** (Neumeldung liest den Stand vor dem `await`) kam erst **nach** dem ersten Lauf dazu und ist nicht vorhergesagt; Messung: V4 rot.

Zwei Dinge, die die Zahl „120/120“ nicht sagt:
- M3: die erste rote Meldung von T14 ist eine **Ausnahme** (`sendungen[0]` fehlt), keine Gleichheitsprüfung. Rot ist es aus dem gemeinten Grund, aber ich habe nicht jede der sechs Prüfungen in M3 einzeln auf Ausnahme oder Gleichheit durchgesehen.
- M12 wurde im ersten Lauf nur über eine Ausnahme rot; T18 umgeschrieben, jetzt rot an „und hat höchstens 100“.
- Die Quelltext-Prüfungen V* lesen Text mit regulären Ausdrücken. Sie sagen, dass die Verdrahtung dasteht, nicht dass sie im Browser läuft („Findable is not visible“). Ob ein echter Tastendruck am Ende eine Anfrage auslöst, zeigt erst der Geräteabschnitt.

Nicht gelaufen / nicht abgedeckt: App im Browser (Vorgabe: der Lead misst); `ladezeit/zaehle.mjs`; ob `keepalive` bei `pagehide` auf dem iPhone ausliefert; ob die Middleware die Route mit Cookie erreicht (die Schlange behandelt `opaqueredirect` als Fehlschlag, der Test prüft die Form der Anfrage gegen eine Attrappe, nicht gegen den echten Server).

### Questions raised

1. **`eingabenJetzt` zählen oder eigenen Ref halten?** `test-slot-stand.mjs` zählt die Leser von `eingabenJetzt.current` (genau 2). Ich habe einen eigenen Ref `beginnStand` gebaut statt die Zählung zu lockern. Wollen wir stattdessen die Zählung auf 4 setzen und `beginnStand` streichen? → Entscheidung beim Lead, nichts blockiert.
2. **Lint**: im Repo ist keine ESLint-Konfiguration; `npx next lint` fragt interaktiv. Heißt das, Lint gehört gar nicht zu den Prüfungen dieses Repos (dann im Profil streichen), oder fehlt die Konfiguration? Befund-Bead, Klasse h (Lint ist weder in `check.mjs` noch in CI).
3. Sensible Daten: **keine** Gesundheitswerte in Test oder Bericht (Ids sind Buchstaben, kein Wert). Eine Beobachtung: `begonneneUebungen` läuft bei jeder Formularänderung; ein falsch-positives „begonnen“ (z. B. Vorbelegung der Basis nicht erkannt) würde eine Übung für Betreuer sperren, ohne dass der Athlet etwas getippt hat. Das ist die Frage, die backend in `beginn.ts` und deren Test beantwortet; ich habe sie nicht nachgerechnet. Als Befund vorgeschlagen für critical: bei einer Basis, die der Server nach dem Laden ändert (Nachladen der Sitzung), ob `basis.current` rechtzeitig nachzieht.

### Vorschläge für docs / Tracker (der Lead schreibt, ich nicht)

- `ARCHITEKTUR.md`: eine Zeile „Wann und in welcher Reihenfolge ‚begonnen‘ gemeldet und zurückgenommen wird → `components/training/beginnWarteschlange.ts` (Regel in `lib/training/beginn`, Route `lib/training/beginnRoute`)“, mit Verweis auf `scripts/test-beginn-warteschlange.mjs`.
- `docs/fehlerarchiv.md`: kein Vorfall, aber eine Lehre aus diesem Durchgang als Beobachtung: ein Zähltest über Leser (`test-slot-stand.mjs`) hat eine zweite Leseweise abgewiesen; gut so, nicht umgehen.
- Tracker: Befund-Beads für (a) Lint-Konfiguration (h), (b) benannte Grenze 1 (abgebrochene Meldung kommt nach Zurücknehmen an), Klasse nach Entscheidung des Leads, ich schlage h vor, weil Speichern/Verwerfen/Mitternacht die Übung freigeben.

### Blockers

none

### Blocked tool calls

none. (`npx next lint` fragte interaktiv nach einer Konfiguration; das war keine Sperre, ich habe nichts bestätigt und nichts angelegt.)

### Review

Runde 1 (28.12.2026, an b8ec1ca, deep): **concerns**, 7 h, keine Klasse a. Voll: `evidence/ath-pz7.20/critical-1.md`. Ohne Datenbankteil (die Datenbank gehörte noch ath-6k8): Rollenprobe, `angriffe.mjs` und `test-migrations.mjs` gehen in Runde 2.

Entscheidungen des Leads:
- F1 (`verlassen` schickt nichts, solange eine Anfrage unterwegs ist): beheben, frontend 2.
- F2 (Regel 7, Weitertippen meldet nicht neu): beheben, der Merkeintrag verfällt nach 5 Minuten, frontend 2.
- F3 (Zeile, die der Server nicht speichert, z. B. nur Gewicht „0“): benannte Grenze. Eine Änderung träfe auch die Frage beim Abmelden, und dort soll Getipptes zählen.
- F4 (Wortlaut „Einträge“ bei nur Begonnenem) und F7 (Größe vor dem Lesen): backend 2.
- F5 (Warm-up: Block gegen Plan): Befund ath-cbe.
- F6 (Zeilenangabe 0162, Leserecht vor 0158): Lead, erledigt.
- Lint ohne Konfiguration (Frage 2 von frontend 1): Befund ath-0fy.

Runde 2 (28.12.2026, an 7f37311, standard): **concerns**, 4 h, keine Klasse a; F1 und F2 aus Runde 1 bestätigt. Voll: `evidence/ath-pz7.20/critical-2.md`. Alle vier werden in einem kleinen Durchgang behoben (frontend 3: Befunde 1 bis 3; backend 3: Befund 4), geprüft vom Lead, keine Runde 3.

#### backend 2 (28.12.2026, critical 1 F4 und F7)

## Backend report — ath-pz7.20 (Durchgang 2: critical 1, F4 und F7)

Did:

**1. Wortlaut bei nur Begonnenem (F4).** Mechanisch gesucht: alle Zeichenketten mit „Einträg“/„eingetragen“ in `src/app` und `src/lib`, dazu jeder Aufrufer von `applyTemplateDay`, `dayHasLogs`, `planeMitErfasstenWerten`, `nichtGeaendertBei`. Neben den sechs genannten Stellen gab es **eine weitere**: `applyTemplateToAthletes` (`src/app/admin/templates/actions.ts`). Ein Tag, der erst innen gesperrt ist (zwischen Prüfen und Schreiben, `dayHasLogs`), stand dort als „eingetragen“ in der Meldung, auch wenn ihn nur ein Beginn hielt.

Neue Bausteine, keine zweite Wortlaut-Familie:
- `src/lib/blocks/belegung.ts`: `planSperreAus(tage, belegung)` und `planSperre(sb, planIds, heute)` geben `{gesperrt, nurBegonnen}` je **Plan**. `nurBegonnen` heißt: gesperrt, aber an keinem Tag etwas eingetragen. `planeMitErfasstenWerten` ist jetzt `planSperre().gesperrt`, mit denselben Lesungen.
- `nichtGeaendertBei(namen, was, nurBegonnen, einzeln = true)`: Mit `einzeln = false` entfällt „Übungen, die noch nicht begonnen sind, lassen sich einzeln ändern.“ Gebraucht wird das bei Warm-up und ganzen Plänen. `nichtGeaendertAn` bleibt unverändert.
- `src/lib/plans/applyTemplate.ts`: `dayHasLogs` gibt den Grund zurück: `"eingetragen" | "begonnen" | null` (`Sperrgrund`). Eine Wahrheitsprüfung bleibt damit richtig. `applyTemplateDay`, `applyTemplateDayAtDate` und `applyTemplateToDayId` geben `TagLaden = "geladen" | Sperrgrund` statt `boolean` zurück. Die drei Aufrufer fragen ausdrücklich `=== "geladen"` (siehe Evidence M17, M19, M20).
- `src/lib/auth/planZugang.ts`: `deleteBlockMeldung` bekommt das Pflichtfeld `behaltenNurBegonnen`. Es ist Pflicht, damit `tsc` einen vergessenen Aufrufer meldet.
- Die Sätze kommen aus `eingetragenOderBegonnen`, `BEGONNEN_SPERRT_BIS` (über `dortSteht`) und `beginnSatz`. Neue Hilfen nur als Zusammensetzung: `imPlanSteht` in `plans/actions.ts` und `uebersprungen` in `templates/actions.ts`.

Alt und neu (Beispiele aus den Tests, Anna und Ben, Ausweg-Satz B = „Heute Begonnenes ist gesperrt, bis der Athlet speichert oder verwirft, sonst bis Mitternacht.“):

| Stelle | Alt (bei nur Begonnenem) | Neu |
|---|---|---|
| `deletePlan` | „Nicht gelöscht: In diesem Plan stehen schon Einträge. Du kannst ihn archivieren.“ | „Nicht gelöscht: In diesem Plan ist schon etwas eingetragen oder heute begonnen. B Du kannst ihn archivieren.“ |
| `deletePlans`, ein Plan | „Nicht gelöscht: Im Plan von Anna stehen schon Einträge. Du kannst ihn archivieren.“ | „Nicht gelöscht: Im Plan von Anna ist schon etwas eingetragen oder heute begonnen. B Du kannst ihn archivieren.“ |
| `deletePlans`, mehrere (Anna eingetragen, Ben begonnen) | „Nicht gelöscht: In den Plänen von Anna und Ben stehen schon Einträge. Du kannst sie archivieren.“ | „Nicht gelöscht: In den Plänen von Anna und Ben ist schon etwas eingetragen oder heute begonnen. B Du kannst sie archivieren.“ |
| `deletePlans`, Teilerfolg | „1 Plan gelöscht. Nicht gelöscht bei: Anna – dort ist schon etwas eingetragen. Dieser Plan lässt sich archivieren.“ | „1 Plan gelöscht. Nicht gelöscht bei: Anna – dort ist schon etwas eingetragen oder heute begonnen und noch nicht gespeichert. B Dieser Plan lässt sich archivieren.“ |
| `archivePlans` (künftige Woche) | „2 Pläne archiviert. Künftige Wochen mit Einträgen bleiben stehen bei: Anna.“ | „2 Pläne archiviert. Künftige Wochen, in denen schon etwas eingetragen oder heute begonnen ist, bleiben stehen bei: Anna.“ (ohne B: Die Woche bleibt im archivierten Plan auch nach Mitternacht.) |
| `deleteBlock` | „Block gelöscht · 1 Plan entfernt. Nicht gelöscht bei: Anna – dort ist schon etwas eingetragen. Dieser Plan läuft als Einzelplan weiter.“ | „… Nicht gelöscht bei: Anna – dort ist schon etwas eingetragen oder heute begonnen und noch nicht gespeichert. B Dieser Plan läuft als Einzelplan weiter.“ |
| `loadDayTemplate`, alles innen gesperrt | „Nicht überschrieben: Ben hat an diesem Tag schon etwas eingetragen.“ | „Nicht überschrieben: Ben hat heute mit diesem Training begonnen und noch nicht gespeichert. Gesperrt, bis Ben speichert oder verwirft, sonst bis Mitternacht. Übungen, die noch nicht begonnen sind, lassen sich einzeln ändern.“ (`beginnSatz`, wie die Vorprüfung derselben Aktion) |
| `loadDayTemplate`, Teil | „Tag-Template geladen. 1 Einheit(en) mit Einträgen übersprungen.“ | „Tag-Template geladen. 1 Einheit(en) übersprungen, dort ist schon etwas eingetragen oder heute begonnen. B“ |
| `loadWeekTemplate` | „Wochen-Template in Woche 2 geladen. 1 Tag(e) mit bestehenden Einträgen übersprungen.“ | „Wochen-Template in Woche 2 geladen. 1 Tag(e) übersprungen, dort ist schon etwas eingetragen oder heute begonnen. B“ (ebenso „Nichts geladen. 2 Tag(e) übersprungen, …“) |
| `applyTemplateToAthletes` (neu gefunden, innen) | „2 Athleten aktualisiert. Nicht geändert bei: Ben – dort ist schon etwas eingetragen.“ | „… Nicht geändert bei: Ben – dort ist schon etwas eingetragen oder heute begonnen und noch nicht gespeichert. B Übungen, die noch nicht begonnen sind, lassen sich einzeln ändern.“ |

- **Wann ein Satz umschaltet:** Bei Plänen (`deletePlan`, `deletePlans`, `deleteBlock`) wird **je Plan** entschieden. Hat ein genannter Plan einen Eintrag und dazu einen Beginn an einem anderen Tag, bleibt für ihn der alte Satz Wort für Wort, denn dort ist er wahr. Umgeschaltet wird nur, wenn mindestens ein genannter Plan **nur** begonnen ist. Bei den Tagesstellen gilt die bisherige Regel „mindestens ein Tag nur begonnen“ (`nurBegonnenUnter`, Grund `"begonnen"`).
- **Mehrere Athleten:** „eingetragen oder heute begonnen“ ist für jeden Genannten wahr. Die alte Form „stehen schon Einträge“ war es für den nur begonnenen nicht.
- **Ein Satz über Einträge allein bleibt Wort für Wort:** Alle vorhandenen Proben mit dem alten Wortlaut liefen unverändert grün (Abschnitte 9, 12, 14, „innere Sperre“).
- **`archivePlans`:** Ein Beginn kann eine künftige Woche halten. Das ist erreichbar, wenn ein Plan schon zu Ende ist und Tage hinter `weeks_count` trägt (im Planeditor über `updatePlanMeta` gekürzt; die Tage bleiben stehen). Deren Datum liegt zurück, und `heuteTrainierbar` nimmt einen Beginn an. Bei einem laufenden Plan geht das nicht: Woche w+1 beginnt frühestens am Montag nach heute (aus `dateForDay` und `aktuelleWoche` hergeleitet, nicht als Probe gerechnet). Die Probe 14c spielt genau den erreichbaren Fall: Start vor 21 Tagen, `weeks_count` 2, Beginn in Woche 3.

**2. Warm-up im Block (`warmupAnwenden`, `warmupLoeschen`):** Alle vier Absagen rufen `nichtGeaendertBei(…, nurBegonnen, false)`, also ohne den Einzel-Ausweg.
- Alt: „… Nicht geändert bei: Anna (Mi 13.01.) – dort ist schon etwas eingetragen oder heute begonnen und noch nicht gespeichert. B Übungen, die noch nicht begonnen sind, lassen sich einzeln ändern.“
- Neu: derselbe Satz ohne den letzten Satz. Das gilt ebenso für „Nichts geschrieben.“ und „Nichts entfernt.“
- Was sperrt, ist unverändert: `zielTageOhneErfasste` sperrt weiter auf Tagesebene (eigener Befund 5 von critical).

**3. `src/lib/training/beginnRoute.ts` (F7):** Es gibt jetzt zwei Prüfungen, und der Kopf der Datei sagt, was jede deckt.
- Prüfung 1, **vor** der Anmeldung und vor dem Lesen: Sagt `content-length` mehr als `MAX_KOERPER` an, kommt 413 (`kopfZuGross`), und der Körper wird nie gelesen. Nur eine reine Ziffernfolge zählt. „viel“ und „1e9“ werden übergangen, dann gilt Prüfung 2.
- Prüfung 2, **nach** dem Lesen, unverändert: Sie fängt den fehlenden Kopf (chunked) und den, der zu wenig ansagt.
- Der Kopf zählt Bytes, die Grenze danach Zeichen. Eine gültige Anfrage ist reines ASCII; dort sind beide Zahlen gleich.
- Benannte Grenze: Gegen einen großen Körper ohne ehrlichen Kopf schützt nur die Grenze der Plattform (4,5 MB laut Vercel-Doku, ungeprüft).

**4. Tests:**
- `scripts/test-belegung.mjs`:
  - Abschnitt 6: `dayHasLogs` gibt den Grund zurück, mit drei neuen Fällen (Beginn heute, gestern, Satz und Beginn).
  - Abschnitt 8: `deleteBlock` ruft `planSperre`; Gegenprobe K1 nachgezogen.
  - Abschnitt 10: `planSperre` steht in der Regelliste.
  - Neu 9b: `deleteBlock` in 3 Fällen, `warmupLoeschen` und `warmupAnwenden` je Teil und „Nichts …“.
  - Neu 14c: `deletePlan` (2), `deletePlans` (4), `archivePlans`, `loadDayTemplate` (2), `loadWeekTemplate` (2), `applyTemplateToAthletes`.
  - Abschnitt 15: `planSperreAus`, `planSperre`, `nichtGeaendertBei(…, false)`.
- `scripts/test-plan-zugang.mjs`: `deleteBlockMeldung` mit `nurBegonnen`.
- `scripts/test-beginn.mjs`, Abschnitt 6: sechs Fälle zum Kopf. Die Attrappe zählt dabei, ob der Körper gelesen wurde.
- `scripts/test-actionguard.mjs`: Die statische Prüfung „kein stiller Erfolg nach fehlgeschlagenem Einfuegen“ suchte `return true;\n}` und wurde im ersten vollen Lauf rot. Sie sucht jetzt `return "geladen";\n}`. Dazu habe ich eine alte Lücke geschlossen: Fehlte `if (insErr)` ganz, gab `indexOf` −1, und die Prüfung blieb grün. Jetzt verlangt sie beide Stellen (Mutanten A1, A2).

Why:
- Eine Antwort je Frage. Die Sperre bleibt `erfasst`; nur der Wortlaut fragt nach dem Grund. Der Grund kommt aus derselben Belegung (`eingetragen` ⊆ `erfasst`), ohne neue Lesung.
- `TagLaden` ist eine Zeichenkette statt eines booleschen Werts, weil die Aufrufer den Grund brauchen. Das Risiko, dass ein Aufrufer weiter auf Wahrheit prüft (`if (ok)`), sieht `tsc` nicht. Deshalb gibt es je Aufrufer eine Verhaltensprobe, die mit einem Wahrheitswert-Mutanten rot wird.
- Kein Name nachgeladen: `deletePlan` hätte für einen `beginnSatz` eine Lesung mehr gebraucht. `imPlanSteht` mit `eingetragenOderBegonnen` braucht keine. „Ladezeit deletePlan: 6 Lesungen, 3 Runden“ ist unverändert grün.

Evidence:
- `npx tsc --noEmit` → keine Ausgabe.
- `node scripts/check.mjs belegung` → „GRUEN – tsc und 1 Testskripte (6.6 s)“; `… beginn` → „GRUEN – tsc und 2 Testskripte (3.5 s)“; `… plan-zugang` → „GRUEN – tsc und 2 Testskripte (5.9 s)“; `… actionguard` → „GRUEN – tsc und 1 Testskripte (2.4 s)“; `… ladezeit` → „GRUEN – tsc und 1 Testskripte (4.2 s)“.
- Einzeln: „belegung: 347/347 Prüfungen bestanden“ (vorher 314; die Zeile „Server-Action fehlgeschlagen: copyWeek lesen“ ist der gewollte, schon vorhandene Fehlerfall), „beginn: 105 Prüfungen bestanden“ (vorher 90), test-plan-zugang „OK – 136 Pruefungen gruen.“, test-actionguard „OK – 109 Pruefungen gruen“.
- **Vorhersage vor dem ersten Lauf:**
  - Vorhergesagt: rot in Abschnitt 6 (4 Prüfungen), 8 und 10; alles andere grün.
  - Eingetreten: genau diese, dazu die Folge-Gegenproben K1 bis K4 von Abschnitt 8. „belegung: 302/314“.
  - Nicht vorhergesagt: `test-actionguard` (statische Textsuche), erst im vollen Lauf gesehen.
- `node scripts/check.mjs -q`:
  - 1. Lauf: „ROT – 1 von 139 Pruefungen fehlgeschlagen (269.1 s)“, `test-actionguard`, „FAIL kein stiller Erfolg nach fehlgeschlagenem Einfuegen“.
  - Nach der Berichtigung, 2. Lauf: **„GRUEN – tsc und 138 Testskripte (269.2 s)“**.
- **Mutanten, 31 Stück, nacheinander, nur auf einer Kopie im Scratch** (`kopie-2/`: Kopie von `src`, `scripts`, `supabase`, `package.json`, `tsconfig.json`; `node_modules` verlinkt). Der Läufer bricht ab, wenn der Pfad nicht unter dem Scratch liegt. Vorher läuft je Testskript ein Grundlauf, der grün sein muss. Gezählt wird, ob die vorhergesagte FAIL-Zeile kommt, nicht der Exitcode. Danach wird die Datei wiederhergestellt und verglichen.
  - Ergebnis: „29 Mutanten, 0 anders als vorhergesagt (Grundläufe eingeschlossen)“ und „2 Mutanten, 0 anders als vorhergesagt“, überall „wiederhergestellt true“.
  - Mutante → rote Prüfung:
    - M1 `planSperreAus`: jeder gesperrte gilt als nur begonnen → „15 planSperreAus: nur begonnen ist nur P1“
    - M2 nie nur begonnen → „14c deletePlan, nur begonnen“
    - M3 `deletePlan` ohne → dieselbe
    - M4 `deletePlans` ohne → „14c deletePlans, ein Plan nur begonnen“
    - M5 Teilerfolg mit „einzeln“ → „14c deletePlans, Teilerfolg“
    - M6 `imPlanSteht` immer „Einträge“ → „14c deletePlans, Anna eingetragen, Ben begonnen“
    - M7 `archivePlans` ohne → „14c archivePlans“
    - M8 `deleteBlock` ohne → „9b deleteBlock, Annas Plan nur begonnen“
    - M9 `deleteBlockMeldung` mit „einzeln“ → „Meldung deleteBlock mit: 1 gesperrt, nur begonnen“
    - M10a–d je Warm-up-Absage mit „einzeln“ → die jeweilige 9b-Prüfung
    - M11 `dortSteht` immer mit „einzeln“ → „15 nichtGeaendertBei mit Beginn, ohne „einzeln““
    - M12 `dayHasLogs`: Beginn heißt eingetragen → „dayHasLogs: nur ein Beginn von heute → begonnen“
    - M13 Eintrag nicht zuerst → „dayHasLogs: Satz“
    - M14 `loadDayTemplate` innen ohne Grund → „14c loadDayTemplate, innen nur begonnen“
    - M15/M16 begonnen nicht gemerkt → 14c `loadDayTemplate` Teil / `loadWeekTemplate` Mo
    - M17 `loadWeekTemplate` mit Wahrheitswert statt `=== "geladen"` → „14c loadWeekTemplate, alles innen begonnen“
    - M18/M19 `applyTemplateToAthletes` ohne Merken bzw. mit Wahrheitswert → „14c applyTemplateToAthletes“
    - M20 `loadDayTemplate` mit `!ergebnis` → „14c loadDayTemplate, innen nur begonnen“
    - M21 `uebersprungen` immer „mit Einträgen“ → „14c loadWeekTemplate, Mo innen begonnen“
    - M22 Route ohne Kopfprüfung → „6 Kopf content-length MAX_KOERPER + 1 → 413“
    - M23 `>=` statt `>` → „6 Kopf content-length genau MAX_KOERPER“
    - M24 ohne Prüfung nach dem Lesen → „6 Kopf sagt 10, Körper MAX_KOERPER + 1 → 413“
    - M25 Kopfprüfung erst nach dem Lesen → „6 Kopf zu groß: der Körper wurde nicht gelesen“
    - M26 ohne Ziffernprüfung → „6 Kopf content-length „1e9““
    - A1 Erfolgsrückgabe wieder `true` und A2 `if (insErr)` entfernt → „kein stiller Erfolg nach fehlgeschlagenem Einfuegen“
- **Ladezeit:** `node scripts/test-ladezeit.mjs --liste` → „88 Seiten, davon 77 mit Datenbankzugriff. Summe: 274 Runden, 742 Abfragen, 336 ohne Riegel.“
  - `/training/[dayId]` 2/17/7, `/admin/blocks/[blockId]` 8/25/13, `/admin/plans/[planId]` 8/28/12, `/admin/live/[dayId]` 4/23/9.
  - Das sind dieselben Zahlen, die critical 1 am Branch gemessen hat. Keine Abfrage mehr.
- Mechanische Suche nach Lesern und Aufrufern (`grep -rnE` über `src`):
  - `planSperre`: `blocks/actions.ts:1599`, `plans/actions.ts:312`, `:379`. `planeMitErfasstenWerten` hat in `src` keinen Aufrufer mehr (siehe Questions).
  - `applyTemplateDay`: `templates/actions.ts:1135`, `:1227`, `:1389`, alle umgestellt. `applyTemplateDayAtDate`: kein Aufrufer, schon vorher.
  - `dayHasLogs`: nur `applyTemplateToDayId`. `deleteBlockMeldung`: nur `deleteBlock`.
  - In `src/components` und `src/app` wertet keine Komponente den Text dieser Meldungen aus.
- Bewusst nicht abgedeckt: der echte Next-Request (die Route läuft gegen Stubs), echte Zeilenrechte, die Anzeige der Meldungen (device). `next build` und die lokale Datenbank liefen laut Brief nicht.
- Stand des Worktrees: 11 geänderte Dateien, nichts Unverfolgtes (`git status --short --untracked-files=all`). `src/components/**` und `supabase/**` sind nicht angefasst.

Questions raised:
- **Bestätigungstexte im Frontend** (nächster Durchgang, frontend): `src/components/plans/PlanEditor.tsx:320`, `RosterWeekCopy.tsx:145` und `RosterDayClear.tsx:185` sagen vor dem Vorgang „Tage mit Einträgen bleiben unverändert.“ Heute bleiben auch nur begonnene Tage unverändert. Vorschlag: h, `group:sperre-wortlaut`, oder im Frontend-Durchgang mitnehmen.
- **`planeMitErfasstenWerten`** hat in `src` keinen Aufrufer mehr. Es bleibt als dünne Hülle um `planSperre`, weil die Tests (Grenze 1 000/1 001, Runden) und die ARCHITEKTUR-Zeile `:138` es nennen.
  - Für docs: In die Zeile `:138` gehören `planSperre` (Sperre je Plan, mit „nur begonnen“), `dayHasLogs` mit Grund (`Sperrgrund`) und `nichtGeaendertBei(…, einzeln)`.
  - Ob die Hülle entfallen soll: h, Größe S.
- **`deletePlan` bei einem einzelnen, nur begonnenen Plan:** Ich habe „eingetragen oder heute begonnen“ gewählt, nicht einen genaueren `beginnSatz` mit Namen. Der genauere Satz kostete eine Namenslesung mehr. Wenn HG den genaueren Satz will, wäre das eine neue `beginnSatz`-Variante „mit einem Training dieses Plans“.
- **Reihenfolge in der Route:** Ein angesagter übergroßer Körper bekommt jetzt 413 vor 401 (auch ohne Anmeldung). Das ist gewollt: Es verrät nichts über das Konto, und die Anmeldung kostet eine Lesung. Die Middleware leitet ohne Cookie ohnehin vorher um.
- Datenschutz: keine neue Lesung, kein neues Protokoll, keine Gesundheitswerte in Meldungen (nur Namen, wie vorher).

Blockers: none

Blocked tool calls: none. Kein Aufruf wurde abgewiesen. Ein Befehl scheiterte an meinem eigenen Fehler: `test-actionguard` lief mit einem doppelt vergebenen Variablennamen (`SyntaxError`). Das war keine Sperre; ich habe die Variable umbenannt.
- Liegen geblieben ist nur, was ich im Scratch-Ordner angelegt habe:
  - `kopie-2/` (Kopie mit Symlink `node_modules`, ohne env-Datei, mit `find` geprüft)
  - `mutanten-b2.mjs`, `mutanten-b2.json`, `mutanten-b2-actionguard.json`
  - `check-voll-2.txt` (der rote Lauf), `check-voll-2b.txt` (der grüne)
  - diesen Bericht.

Für den Tracker (der Lead schreibt): F4 und F7 aus critical 1 sind in dieser Aufgabe behoben. Neuer Befund-Vorschlag: Bestätigungstexte im Frontend (siehe oben), h, `Files: src/components/plans/PlanEditor.tsx, src/components/plans/RosterWeekCopy.tsx, src/components/plans/RosterDayClear.tsx`, Size S, `group:sperre-wortlaut`.

#### frontend 2 (28.12.2026, critical 1 F1, F2, F3)

## Frontend report — ath-pz7.20 (Durchgang 2: critical 1 F1, F2, F3 und Wortlaut)

Did:
- `src/components/training/beginnWarteschlange.ts`
  - **F1:** `verlassen()` schickt bei einer Anfrage unterwegs (oder einem eiligen Zurücknehmen, das noch offen ist) jetzt alle wartenden Zurücknehmen und die gescheiterten (`nachholen`) sofort, mit `keepalive`, in Stücken zu 100, parallel (`rueckSofort`, `schickeEilig`). Wartende Meldungen gehen nicht mit. Das Geschickte verlässt die Reihe. Jedes eilige Zurücknehmen hat eine eigene Antwortfrist (`ANTWORT_FRIST_MS`, Abbruch). `senden` und `planen` halten, solange `eilig > 0`: Eine NEUE Meldung geht erst hinaus, wenn das Zurücknehmen beantwortet oder abgebrochen ist. `stand()` meldet zusätzlich `eilig`.
  - **F2:** Ein Merkeintrag ist jetzt `{ tag, um }`; eine Konstante `MERKEN_MS = 5 * 60_000` (Grund im Kommentar der Konstante), gerechnet ab dem Absenden nach Geräteuhr. Verfällt ein Eintrag, gehen die frischen begonnenen Übungen in derselben Anfrage mit, damit alle Einträge gleich alt bleiben: höchstens EINE zusätzliche Anfrage je 5 Minuten Tippen, nicht eine je Übung (neu begonnene Übungen zählen nicht als zusätzlich). Kein Zeitgeber, ohne Tastendruck geht nichts hinaus. Abgelehnte verfallen nicht.
  - **Kopf der Datei:** Die Grenzen sind neu geschrieben, sechs statt drei, und stimmen mit dem Code überein (Einzelheiten unter Why). Der Punkt „Was sie hält“ 3 und 7 nennt Verfall und eiliges Zurücknehmen.
- `scripts/test-beginn-warteschlange.mjs`: 8 neue T-Fälle (T23–T30), V11, 11 neue Mutanten der Schlange (M26–M36) und 5 des Quelltexts (S12–S16); M19 neu gefasst, M4, M6, M15, M16, M18 an den neuen Quelltext angepasst (gleiche Absicht). Ausgabe: 170/170.
- **Wortlaut (Punkt 5):** `src/components/plans/begonnenHinweis.ts` (neu) hält den einen Satz „Das gilt auch für Tage, die der Athlet heute begonnen und noch nicht gespeichert hat.“ (`BEGONNEN_BLEIBT`). Er steht hinter „… bleiben unverändert.“ in den drei Bestätigungen `PlanEditor.tsx:321`, `RosterWeekCopy.tsx:146`, `RosterDayClear.tsx:186` (PlanEditor trägt dort „Tage mit Einträgen des Athleten bleiben unverändert.“). Gesucht (`grep -rnE "Einträgen|eingetragen hat|etwas eingetragen|mit Eintr"` über `src/components` und `src/app`) und dazugenommen, weil sie denselben Satz in einer Beschreibung über dem Knopf tragen: `RosterWeekCopy.tsx:84` und `RosterDayClear.tsx:87` (Absatz über dem Formular) und `TemplateEditor.tsx:595` (Absatz zum Einfügen in Athleten-Pläne). V11 prüft, dass jede der vier Dateien den Satz importiert und genau so oft benutzt (1, 2, 2, 1).

Why:
- Zu F1, was geschieht, wenn die Seite weiterlebt (iPhone: Hintergrund, dann zurück), im Test T23 bis T27 nachgespielt:
  - Die ältere Meldung antwortet später: `e.gen !== gen`, sie trägt A nicht in die Merkliste ein (M2 → T23 rot). Das nächste Tippen an A meldet neu.
  - Eine neue Meldung wartet auf die Antwort des eiligen Zurücknehmens (M4/M28/M32 → rot).
  - Scheitert das eilige Zurücknehmen, kommt es mit der nächsten Anfrage VORAN mit (T24); ohne Antwort wird es nach der Frist abgebrochen und gilt als gescheitert (T26).
  - Die Schlange geht danach weiter: Jede Antwort ruft `weiter()` (M25/M32 rot).
  - Verlassen mehrfach (pagehide, visibilitychange, Abbau): schickt nichts doppelt, weil das Geschickte die Reihe verlässt (M30 → T23 rot). Ein zweimal geschicktes Zurücknehmen wäre harmlos, ein zu spätes Zurücknehmen nicht.
- **Benannte Grenze (Reihenfolge, die möglich bleibt):** Die ÄLTERE Meldung, die beim Verlassen schon unterwegs war, kann nach dem eiligen Zurücknehmen beim Server ankommen. Es laufen zwei Anfragen zugleich, und welche zuerst ankommt, ist nicht festgelegt (dieselbe Wirkung wie die abgebrochene Meldung, Grenze 1a). Die Übung ist dann bis Speichern, Verwerfen oder Mitternacht gesperrt. Nicht mehr möglich: Eine NEUE Meldung überholt ein Zurücknehmen. Das steht als Grenze 1 im Kopf der Datei. Ich habe es nicht geschlossen (z. B. ein erneutes Zurücknehmen nach der späten Antwort der alten Meldung): Der Brief wollte die Grenze benannt, und der Fall braucht ein Seitenleben nach dem Verlassen und eine Meldung, die später ankommt als das Zurücknehmen.
- **Grenze 2 des ersten Berichts war falsch** („nur die erste wartende Anfrage geht mit keepalive“). Jetzt im Kopf: ist nichts unterwegs, geht nur die erste wartende Anfrage mit keepalive hinaus (`senden(true)` nimmt eine Anfrage); ist etwas unterwegs, gehen alle wartenden Zurücknehmen mit, Meldungen nur, wenn die Seite lebt. Ob ein iPhone sie bei `pagehide` ausliefert und ob die gemeinsame Grenze von keepalive (64 KiB, aus dem Gedächtnis, nicht belegt) reicht, ist ungeprüft.
- **Grenzen 4 bis 6 des Kopfes (die ehemaligen 4 und 5 des ersten Berichts plus F3):** (4) zweites Gerät: bis `MERKEN_MS` frei, danach meldet der nächste Tastendruck, nur nach Geräteuhr; (5) Abgelehnte werden nicht erneut gefragt und verfallen nicht; (6) F3, wörtlich: eine Zeile, die der Server nicht speichert (`satzTraegtEtwas` falsch: nur Gewicht „0“, nur Wdh. „0“, Distanz „0“, einseitig nur ein Gewicht), steht nach dem Speichern nicht in der Basis, die Übung bleibt „begonnen“, wird sofort neu gemeldet und bleibt bis Mitternacht gesperrt (das nächtliche Löschen räumt sie weg); gewollt, weil dieselbe Rechnung beim Abmelden entscheidet.
- Zu F2: Die Verfallszeit ab dem Absenden, nicht ab der Antwort: Der Server setzt den Zustand beim Eintreffen, das liegt zwischen beiden. Ab dem Absenden verfällt der Eintrag nie später als 5 Minuten nach dem Eintreffen. „Alle frischen mit“ habe ich eingebaut, weil sonst gestaffelte Meldungen (A um 0 min, B um 2 min) zu zwei zusätzlichen Anfragen im selben Fenster geführt hätten; der Brief verlangte höchstens eine.
- Die vier Texte benutzen eine Konstante, nicht vier Abschriften: ein Satz an einer Stelle, geprüft von V11.

Evidence:
- Die Vorhersage steht vor dem ersten Lauf in `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz720/frontend/erwartung-frontend-2.md`, mit einer Berichtigung, die vor dem ersten Lauf nach dem Bau von T30 und dem Verfalls-Umbau eingetragen wurde (M18, M26, M27 und M36 betroffen).
- `node scripts/test-beginn-warteschlange.mjs` → `GRUEN test-beginn-warteschlange: 170/170`. Alle Gegenproben liefen mit der Messung gleich der Vorhersage, beim ersten Lauf, ohne Abweichung (das Testskript scheitert sonst und nennt beide Listen). Nach der Umbenennung von T10 ein zweiter Lauf: gleich.
- `node scripts/check.mjs beginn` → `GRUEN – tsc und 2 Testskripte (7.5 s)`. `npx tsc --noEmit` → keine Ausgabe. Zusätzlich `node scripts/check.mjs design` → `GRUEN – tsc und 2 Testskripte (4.4 s)` (die Ratsche liest Komponenten; ich habe vier davon angefasst).
- Mutanten der Schlange, Vorhersage = Messung (rot):
  - alte, mit neuen Fällen: M1 T3,T5 · M2 T6,T8,T23 · M3 T6b,T7,T9,T14,T16,T18 (unverändert) · M4 T3,T6,T7,T8,T23,T24,T25,T26,T27 · M5 T9 · M6 T12b · M7 T13,T17,T19 · M8 T14 · M9 T15,T26 · M10 T11b,T11c · M10b T11a · M11 T10 · M12 T18 · M14 T15 · M15 T16 · M16 T17 · M17 T6b · M18 T12a,T12b · M20/M21 T21 · M22/M23 T22 · M25 T3,T6,T7,T8,T10,T14,T18,T23,T24.
  - M19 war äquivalent („Verlassen ohne eigene Prüfung ‚unterwegs‘“): Jetzt ist es „Verlassen prüft nur ‚unterwegs‘, nicht ‚eilig‘“ → T27.
  - neu: M26 kein Verfall T28,T29,T30 · M27 `<=` T28,T30 · M36 frische gehen nicht mit T30 · M28 der ursprüngliche Fehler (Verlassen schickt nichts) T23,T24,T25,T26,T27 · M29 nimmt auch Meldungen mit T10,T25 · M30 bleibt in der Reihe T23,T25,T26 · M31 nicht nachgeholt T24,T26 · M32 `eilig` nie gezählt T23,T24,T26 · M33 ohne keepalive T23,T25,T26,T27 · M34 ohne Antwortfrist T26 · M35 ohne Stücke T25.
  - Quelltext: S12 bis S16 je V11 rot (mit Zähler und Importprüfung); S1 bis S11 wie vorher rot.
- Was ich gelesen habe: `M3` wird in der ersten roten Prüfung (T14) über eine **Ausnahme** rot (`sendungen[0]` fehlt), nicht über eine Gleichheit; so war es schon in Durchgang 1. Die neuen Fälle prüfen mit `chk`-Gleichheiten die Liste der Anfragen, keepalive und `stand()`.
- Die Probe von critical (`probe-schlange.mjs`, P1 und P2) habe ich nicht gegen die neue Datei laufen lassen; P1 entspricht T23 (dort mit `keepalive`, Gegenprobe M28 ist der alte Zustand), P2 entspricht T28.
- Bewusst nicht abgedeckt: kein echtes `fetch`, kein Browser (device), also auch nicht, ob `keepalive` auf dem iPhone ausliefert; die Verdrahtung in `TrainingDayView` (pagehide, visibilitychange, Abbau) ist unverändert und von V10 geprüft. Die Texte der vier Plankomponenten: V11 prüft den Satz im Quelltext, nicht wie er am Bildschirm steht („Findable is not visible“): device.
- Nicht gelaufen (Brief): die ganze Suite, `next build`, die lokale Datenbank.

Weitere Texte mit demselben Anspruch, die ich NICHT geändert habe (anderer Wortlaut, Entscheidung beim Lead):
- `PlanEditor.tsx:547` (Plan löschen: „Hat der Athlet schon etwas eingetragen, wird der Plan nicht gelöscht – dann lässt er sich archivieren.“), `:886` und `:902` (Einheit/Übungen entfernen: „Hat der Athlet an diesem Tag schon etwas eingetragen, bleibt sie stehen / bleibt der Tag unverändert“).
- `PlanList.tsx:192`, `:232` (Pläne löschen/archivieren: „schon etwas eingetragen“).
- `BlockDeleteButton.tsx:102`; `BlockMatrix.tsx:1265`, `:1338` (dynamisch: „… hat der Athlet schon etwas eingetragen“), `:1462`, `:1800`.
- Vorschlag: eigene Aufgabe oder `group:sperre-wortlaut`, Größe S bis M, weil bei jedem der Wortlaut anders ist (Plan, Einheit, Zelle, Block) und `BlockMatrix:1338` zusammengesetzt wird.

Questions raised:
- Die Beschreibungen (`RosterWeekCopy:84`, `RosterDayClear:87`, `TemplateEditor:595`) habe ich zu den drei Bestätigungen dazugenommen („suche weitere“); der Brief sagte zugleich „nichts anderes Sichtbares ändert sich“. Wenn der Lead nur die drei Bestätigungen will: je eine Zeile zurück, und in `HINWEIS_STELLEN` des Tests die Zahlen 2, 2, 1 auf 1, 1, 0 (TemplateEditor dann ganz heraus).
- Sensible Daten: keine Gesundheitswerte, keine Kennungen in Tests oder Bericht (Buchstaben).

Blockers: none

Blocked tool calls: none. (Ein `Write` mit einem falschen Parameternamen wurde vom Werkzeug abgewiesen; das war mein Fehler, kein Wächter, die Datei wurde danach richtig geschrieben. Ein einzelner `Edit`, dessen Suchtext wegen anderer Anführungszeichen nicht passte, schlug fehl; ich habe die Ankerzeile gekürzt.)

Dateien dieses Durchgangs: `src/components/training/beginnWarteschlange.ts`, `scripts/test-beginn-warteschlange.mjs`, `src/components/plans/begonnenHinweis.ts` (neu), `src/components/plans/PlanEditor.tsx`, `src/components/plans/RosterWeekCopy.tsx`, `src/components/plans/RosterDayClear.tsx`, `src/components/templates/TemplateEditor.tsx`. Im Scratch: `erwartung-frontend-2.md`, dieser Bericht. Im Worktree liegt nichts außer diesen Änderungen.

Für den Tracker (der Lead schreibt): F1 und F2 sind in dieser Aufgabe behoben, F3 als Grenze im Kopf benannt. Neuer Befund-Vorschlag: die oben genannten weiteren Texte, h, `group:sperre-wortlaut`, Size M.

Lead: Befund ath-dek für die übrigen Texte. Beschreibungen über dem Knopf bleiben mit drin.

### Documentation

## Documentation report — ath-pz7.20

Did:
- `ARCHITEKTUR.md`:
  - Neue Zeile „Welche Übung hat der Athlet heute begonnen … und was darf das Gerät melden?“ (nach der Zeile zur Sperre): `lib/training/beginn`, Tabelle `training_starts`, `beginnServer`, `beginnRoute`, `components/training/beginnWarteschlange` (Zeitpunkte, Reihenfolge, Verfall nach 5 Minuten, Verlassen mit `keepalive`), nächtliches Löschen (`training_starts_loeschen`, pg_cron-Auftrag `beginne_loeschen`), `block_week_cells.begonnen`, Tests, benannte Grenzen.
  - Zeile `lib/blocks/belegung`: Beginn als vierte Quelle in `erfasst`, `beginneVonHeute` als einziger Leser, `planSperre`/`planSperreAus`, `uebungsSperre`, `katalogUebungSperre`, `nichtGeaendertBei(…, nurBegonnen, einzeln)`, `beginnSatz`, `dayHasLogs` mit Grund (`Sperrgrund`), Grenzen (ohne Netz keine Sperre; Zeile, die der Server nicht speichert, sperrt bis Mitternacht), Invariante auf vier Quellen.
  - Zeile `einheitDatum` (`heuteTrainierbar`), Zeile `tauschePlanUebung`, Zeile Zelle/Matrix (`begonnen`), Zeile `lib/training/entwuerfe` (`abweichungenDerUebungen`).
- `docs/aenderungen.md`: eine Zeile (28.12., schließt ath-kay und ath-diw) mit Wirkung, Wortlaut der Absagen, was frei bleibt, Grenzen, Migrationen 0162 (vor dem Code, bricht ohne pg_cron ab) und 0163 (nach dem Code).
- `docs/datenschutz/gesundheitsdaten.md`: Zeile `training_starts` (storage hatte sie angelegt) in der Lebensdauer geschärft: kürzer als zwei Tage, höchstens 26 h 05 min.
- `docs/training-funktionen.md`: ein Absatz nach dem Entwurf im Gerät (melden, zurücknehmen, ohne Netz keine Sperre).
- `docs/fehlerarchiv.md`: keine Zeile. Die Berichte zeigen keine Panne in ausgelieferten Fassungen: Der search_path-Befund und die zu strenge Selbstprüfung (bypassrls) wurden vor der Auslieferung durch Messung gefunden; passende Zeile wäre sonst „Behauptung statt Rechnung“.
- `docs/grosses-update.md`: nicht angefasst.

Why:
- Diff und Berichte; Namen mit `grep` gegen `src/lib`, `src/components` geprüft (alle genannten Funktionen und Konstanten existieren). Zahlen aus den Berichten: 500 ms, 5 min (300 000 ms), 10 s, 5 s, 100, 8 192, 26 h 05 min (storage 2, gerechnet), 798 Proben (786 + 12), 726 vorher, 1 476 Zellen. Aussagen zur echten Datenbank nur als Vermutung mit Abfrage (pg_cron, Zeitzone).

Checks:
- `node scripts/test-migrations.mjs`: OK – 467 Prüfungen grün (164 Migrationen).
- `node scripts/test-belege.mjs`: ok – unbelegt 0 von 61 Quellenangaben.

Left for the lead:
- Beads: ath-kay und ath-diw nach Gate B als `fixed → ath-pz7.20` schließen; Befunde laut Berichten (Laufzeit der Leseregel, Wortlaut ath-dek, Lint ath-0fy, ath-cbe).
- Nichts weiter markiert (kein Statuswort geschrieben).

Task summary (draft for the user):
- Sobald ein Athlet bei einer Übung etwas einträgt, können Betreuer diese Übung nicht mehr entfernen oder tauschen und ihren Tag nicht leeren, bis gespeichert oder verworfen wird, spätestens bis Mitternacht.
- Absagen nennen Grund und Ausweg; der Block zeigt begonnene Zellen als belegt. Nicht begonnene Übungen bleiben änderbar.
- Zum Klicken: Athlet am iPhone in `/training` etwas eintippen, Athletiktrainer am iPad quer in `/admin/plans` Übung entfernen versuchen; dann speichern oder verwerfen und erneut.
- Grenzen: ohne Netz keine Sperre; Eintrag, den der Server nicht speichert (nur Gewicht „0“), sperrt bis Mitternacht.
- Migrationen: 0162 vor dem Code (braucht pg_cron, sonst Abbruch), 0163 nach dem Code.

Questions raised:
- Keine Widersprüche zu Architekturdokumenten. `docs/grosses-update.md` habe ich nicht Satz für Satz geprüft; ein falscher Satz ist mir nicht aufgefallen. Zeile 90 („lokal auf dem Stand nach 0164 ohne 0162 eingespielt“) ist beim Überfliegen schwer lesbar, nicht als falsch erkannt.
- `ARCHITEKTUR.md` nennt in der neuen Zeile, dass das Gerät an einem heute nicht trainierbaren Tag nicht meldet; durchgesetzt wird das serverseitig (`meldbareUebungen` → `abgelehnt`), die Seite fragt es nur beim wiederhergestellten Entwurf.

Blocked tool calls: none

#### frontend 3 (28.12.2026, critical 2, Befunde 1 bis 3)

Lead: Diff gelesen, passt zum Befund.

## Frontend report — ath-pz7.20 (critical 2, Befunde 1 bis 3)

Did:
- `src/components/training/beginnWarteschlange.ts`:
  - `senden` schickt jedes Zurücknehmen mit `keepalive: keepalive || e.op.art === "zuruecknehmen"` (der vorgeschlagene Fix). Damit trägt auch das Zurücknehmen, das sofort oder nach einer Meldung hinausgeht, `keepalive`; `verlassen` muss ein unterwegs befindliches nicht noch einmal schicken.
  - Kopf, Punkt 7: der Satz dazu, mit dem Fall „Verwerfen, nichts unterwegs“.
  - Kopf, Grenze 2 neu gefasst: jedes Zurücknehmen mit `keepalive`; die Regel „nur die erste wartende Anfrage“ gilt jetzt für Meldungen; die gemeinsame 64-KiB-Grenze bleibt ungeprüft, jetzt „für viele Stücke zugleich“. Ich habe keine Zahl zur Stückgröße in den Kopf geschrieben (die 3 929 Zeichen der Prüferin habe ich nicht nachgerechnet).
  - Kopf, Grenze 1 (c): ein abgebrochenes Zurücknehmen (das eilige wie das gewöhnliche) kann nach einer neuen Meldung derselben Übung beim Server ankommen und löscht deren Beginn; die Übung ist frei, bis ein Tastendruck nach `MERKEN_MS` neu meldet. Der Satz „Nicht mehr möglich …“ gilt jetzt ausdrücklich „auf dem Gerät“.
- `scripts/test-beginn-warteschlange.mjs`:
  - T31: jedes Zurücknehmen trägt `keepalive`: (a) Verwerfen, nichts unterwegs, zweimal Verlassen schickt es nicht noch einmal; (b) es wartet hinter einer Meldung und geht nach deren Antwort mit `keepalive` hinaus; (c) 250 Kennungen: jedes Stück, auch die späteren, und alle 250 gehen hinaus.
  - T32: eine Meldung unterwegs, Verwerfen, erstes Verlassen (eilig 1), das eilige scheitert, zweites Verlassen: es geht noch einmal hinaus (`[M:A, Z:A,B, Z:A,B]`), mit `keepalive`, `eilig 1`, nichts wartet, danach nichts mehr.
  - Mutanten M37 (nur beim Verlassen `keepalive`, wie vor dieser Runde) und M38 (= X3 der Prüferin, beide Teile). Listen von M25, M28, M30, M31, M32, M33 um T31 bzw. T32 erweitert, die von M4 geändert (siehe Evidence). Kopf des Skripts um T31, T32 und den Verweis auf die zweite Vorhersagedatei ergänzt.

Why:
- Befund 1: ein Zurücknehmen, das selbst schon unterwegs ist, wenn die Seite stirbt, brach ohne `keepalive` ab; die Sperre stünde bis Mitternacht, obwohl nichts ungespeichert ist. Der Fix an einer Stelle (`senden`) deckt auch die Stücke über 100 und das Nachholen vorn in der Reihe.
- Befund 2 ist ein Wortlaut der Grenzen, nicht zu schließen (die Seite weiß nicht, ob das abgebrochene Zurücknehmen ankam).
- Befund 3: `rueckSofort` nahm `nachholen` mit, aber kein Fall verlangte es; X3 blieb grün.

Evidence:
- Vorhersage vor dem ersten Lauf: `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz720/frontend/erwartung-frontend-3.md` (mit Korrektur, siehe unten).
- Erster Lauf, `node scripts/test-beginn-warteschlange.mjs`: ROT 183/184, genau eine Abweichung von der Vorhersage, M4 („beide Schutzbedingungen weg“): gemessen rot T3 T6 T7 T8 T23 T24 T25 T27 T31 T32, vorhergesagt ohne T31 und T32, mit T26. Ich habe zuerst die Vorhersage angezweifelt, nicht den Code:
  - T31 und T32 sind zu Recht rot: Ohne die Schutzbedingung geht ein Zurücknehmen hinter einer Meldung schon über `planen(true)` → `senden` sofort hinaus (T31b „es wartet auf die Meldung“; in T32 steht dann `eilig 0` statt 1). Das hatte ich übersehen.
  - T26 ist unter M4 nicht mehr rot: Es wurde unter M4 nur über `keepalive` rot (das Zurücknehmen ging ohne hinaus); seit dem Fix trägt jedes Zurücknehmen `keepalive`, und die übrigen Werte von T26 ergeben unter M4 dieselben. M4 fangen weiterhin acht andere Fälle. T26 prüft weiter Frist und Abbruch des eiligen Zurücknehmens (M34).
  - Die Liste von M4 im Skript ist entsprechend geändert; die Korrektur steht in der Vorhersagedatei.
- Zweiter Lauf: „GRUEN test-beginn-warteschlange: 184/184“ (vorher 170/170). Gemessen wie vorhergesagt:
  - M37 → nur T31 (erste Meldung: „a: das Zurücknehmen ging hinaus, mit keepalive“);
  - M38 (X3) → nur T32 („das zweite Verlassen schickt es noch einmal, mit keepalive“); T24 bleibt unter X3 grün, wie die Prüferin sagte, weil es kein zweites Verlassen hat;
  - M25 → mit T31; M28, M30, M31, M32, M33 → mit T32;
  - alle früheren Mutanten (M1 bis M36 ohne die vom Skript nie geführten Nummern, S1 bis S16, S7) liefen noch einmal und trafen ihre Listen.
- `node scripts/check.mjs beginn` → „GRUEN – tsc und 2 Testskripte (7.1 s)“.
- Probe der Prüferin, eine Kopie in meinem Scratch (`probe-schlange-2.mjs`, unverändert, Aufruf mit meinem Worktree, `LAEUFE=20000`): P1 bis P8 laufen; P3 zeigt jetzt `Z:A,B(k)` (vorher ohne `k`), P4 `Z:A(k)` beide, P5b `[M:A, Z:A,B(k), Z:A,B(k)]` mit `eilig 1`, P6b und P7b unverändert; „FUZZ echt: 20000 Laeufe, Verletzungen {I1:0, I1b:0, I1c:0, I2:0, I3a:0, I3:0}“. Mutanten der Probe lief ich nicht.
- Nicht gelaufen (laut Brief): die ganze Suite, `next build`, Datenbank, Browser. Ob ein iPhone ein `keepalive` bei `pagehide` ausliefert, ist weiter ungeprüft (device).

Questions raised: none

Blockers: none

Blocked tool calls: none. Eigene Fehler: ein `Edit` mit gleichem alten und neuen Text und ein Fehlgriff beim Ersetzen von Kopfzeilen (Text passte nicht, ohne Folge); keine Sperre.

Leftovers: nur `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz720/frontend/` mit `erwartung-frontend-3.md`, `probe-schlange-2.mjs` und diesem Bericht. Geändert im Worktree: `scripts/test-beginn-warteschlange.mjs`, `src/components/training/beginnWarteschlange.ts` (nicht committet).

#### backend 3 (28.12.2026, critical 2, Befund 4)

Lead: Diff gelesen, passt. Zwei Kommentare berichtigt: Nach dem Speichern sperren die gespeicherten Werte weiter; frei wird der Tag nur nach dem Verwerfen.

## Backend report — ath-pz7.20 (Durchgang 3: critical 2, Befund 4)

Did:
- `src/lib/blocks/belegung.ts`: Die Regel steht jetzt hier, als reine Funktion (Wortlaut der Absage ist eine prüfbare Regel, und `belegung` beantwortet schon `nurBegonnenUnter` und `beginnSatz`). Neu sind `SperrArt` = `"eingetragen" | "begonnen" | "gemischt"`, `sperrArtAus(gruende)` und `sperrArtDerTage(b, tage)`. Den Grund je Tag bestimmt `sperrArtDerTage` wie `dayHasLogs`: Ein Eintrag geht vor, ein Tag mit Eintrag und Beginn zählt also als „eingetragen“. „gemischt“ heißt: ein Tag nur begonnen, ein anderer mit Eintrag. `GesperrtNach` (von `gesperrteEinheiten` und `gesperrteWochentage`) hat das neue Feld `art`; `nurBegonnen` ist geblieben.
- `src/app/admin/templates/actions.ts`, `loadDayTemplate` und `tagGesperrt`: `tagGesperrt` nimmt jetzt `art: SperrArt | null` statt `nurBegonnen`.
  - „begonnen“ → `beginnSatz(name, "tag")`, wie bisher.
  - „gemischt“ → „Nicht überschrieben: Ben hat an diesem Tag schon etwas eingetragen oder heute begonnen. Heute Begonnenes ist gesperrt, bis der Athlet speichert oder verwirft, sonst bis Mitternacht.“ (über `eingetragenOderBegonnen(true)`).
  - sonst der alte Satz, Zeichen für Zeichen gleich (`eingetragenOderBegonnen(false)` gibt `"eingetragen"` und `""`).
  - Die Vorprüfung nimmt `art` aus `gesperrteEinheiten`. Der innere Fall sammelt den `Sperrgrund` jeder übersprungenen Einheit und ruft `sperrArtAus(gruende)`. `skippedNurBegonnen` bleibt nur für den Sammelsatz bei einem Teilerfolg (`uebersprungen`); den hat critical als richtig bestätigt.
- `scripts/test-belegung.mjs`: Kopf ergänzt. In Abschnitt 15 sechs reine Prüfungen (nur begonnen, Eintrag und Beginn am selben Tag, gemischt, ein freier Tag zählt nicht, zwei Tage nur begonnen, `sperrArtAus`). In 14c vier Prüfungen an der echten Aktion gegen die Attrappe, an Bens Montag in Woche 2, Vorlage `tpl` mit zwei Einheiten:
  - außen: Einheit 1 gespeichert (Satz), Einheit 2 begonnen → der Satz „gemischt“, der Tag bleibt, der Satz bleibt;
  - außen, Gegenprobe: beide nur begonnen → Beginn-Satz;
  - innen (beide Tage ohne `week`, sie entgehen der Vorprüfung, `applyTemplateDay` findet sie über das Datum): gespeichert und begonnen → der Satz „gemischt“;
  - innen, Gegenprobe: beide nur begonnen → Beginn-Satz.
- Die anderen Aufrufer von `beginnSatz(…, "tag")`, mechanisch gesucht (`grep -rn "beginnSatz\|tagGesperrt" src`): nur `tagGesperrt` in `src/app/admin/plans/actions.ts:824`. Dessen drei Aufrufer betreffen je genau einen Tag, ein zweiter kann nicht gemischt hinzukommen. Darum dort nichts geändert.
  - `removeUnit:849`: `tagesBelegung(supabase, [dayId])`, eine Kennung.
  - `clearDay:1299`: ein Tag über `.limit(1).maybeSingle()`.
  - `copyDay:1853`: `kopiereTage(…, "einheit")` → `zielTage` gibt höchstens `[tagDerEinheit(…)]` zurück (`:1765-1767`), einen Tag.
  - Sonst ruft nur `live/actions.ts` und `lib/training/e1rmNachTausch.ts` `beginnSatz`, beide mit `"uebung"`.

Why: Der Beginn-Satz sagt „Gesperrt, bis Ben speichert oder verwirft“. Das stimmt für den Tag nur, wenn keine gesperrte Einheit einen Eintrag trägt. Bisher reichte eine nur begonnene Einheit (`nurBegonnenUnter`, „mindestens einer“). Die Unterscheidung gehört in `belegung` neben `nurBegonnenUnter`; die Aktion wählt nur noch den Satz.

Evidence:
- Vorhersage vor dem Lauf: alle neuen Prüfungen grün, 10 mehr (6 rein, 4 Aktion).
- `node scripts/check.mjs belegung` → „GRUEN – tsc und 1 Testskripte (10.8 s)“. `node scripts/test-belegung.mjs` → „belegung: 357/357 Prüfungen bestanden“.
- Das Testskript aus HEAD gegen den neuen Code (Kopie im Scratch) → „belegung: 347/347 Prüfungen bestanden“. Also genau 10 mehr, und alle alten Erwartungen, auch jeder alte Wortlaut, halten unverändert.
- `node scripts/check.mjs plan-zugang` → „GRUEN – tsc und 2 Testskripte (5.3 s)“.
- Mutanten auf der Kopie `kopie-3/` im Scratch, mit dem Läufer `mutanten-b2.mjs` aus Durchgang 2. Er zählt, ob genau die vorhergesagte FAIL-Zeile kommt, stellt danach die Datei wieder her und vergleicht sie. Liste: `mutanten-b3.json`, Ausgabe: `mutanten-b3.txt`. Grundlauf exit 0. Danach alle 7 Mutanten rot an der vorhergesagten Prüfung, jede wiederhergestellt; „7 Mutanten, 0 anders als vorhergesagt“:
  - M1: außen die alte Regel (`nurBegonnen ? "begonnen" : …`) → rot „14c …, außen: Einheit 1 gespeichert, Einheit 2 begonnen“ (1 FAIL);
  - M2: innen die alte Regel (`skippedNurBegonnen ? …`) → rot „14c …, innen: Einheit 1 gespeichert, Einheit 2 begonnen“ (1 FAIL);
  - M3: in der lib heißt gemischt „begonnen“ → rot „15 sperrArtDerTage: … → gemischt“ (4 FAIL);
  - M4: in der lib heißt gemischt „eingetragen“ → rot „14c …, außen: …“ (4 FAIL);
  - M5: `eingetragenOderBegonnen(false)` in `tagGesperrt` → rot „14c …, außen: …“ (2 FAIL);
  - M6: `gruende.push` fehlt → rot „14c …, innen: beide Einheiten nur begonnen“ (3 FAIL);
  - M7: in `sperrArtDerTage` geht der Beginn vor dem Eintrag → rot „15 sperrArtDerTage: Satz und Beginn am selben Tag → eingetragen“ (2 FAIL).
  - M1 und M2 zusammen sind der Stand vor diesem Durchgang.
- Nicht gelaufen (laut Brief): die ganze Suite, `next build`, die lokale Datenbank, der Bildschirm.

Questions raised:
- Für docs: Die Zeile in `ARCHITEKTUR.md` (Frage „Steht an diesem Tag … schon etwas vom Athleten?“) nennt `nurBegonnen`, aber noch nicht `sperrArtAus`, `sperrArtDerTage` und `GesperrtNach.art`. Die Datei liegt außerhalb meiner drei Dateien.
- Beobachtung, nicht bearbeitet: „Gesperrt, bis Ben speichert“ heißt wörtlich gelesen „danach frei“. Speichert Ben aber Werte, trägt dieselbe Einheit danach einen Eintrag und bleibt gesperrt, auch an einem Tag mit einer Einheit. Der Satz beschreibt also, wie lange der **Beginn** sperrt, nicht wann der Tag frei ist. Der Wortlaut ist eine frühere Entscheidung (Plan Backend 6, G7). Ob er so bleibt, entscheidet HG oder der Lead.

Blockers: none

Blocked tool calls: none. Ein eigener Fehler ohne Sperre: `git show HEAD:… --output=<datei>` schrieb bei einem Blob nichts in die Datei, sondern auf die Standardausgabe. Die leere Datei ließ ich in der Kopie stehen. Danach habe ich mit einer Umleitung auf denselben Dateinamen im Scratch neu geschrieben.

Scratch (bleibt liegen, der Lead räumt auf): `kopie-3/` (Kopie von `src`, `scripts`, `supabase`, `package.json`, `tsconfig.json`, `node_modules` verlinkt, ohne env-Datei; dazu `scripts/test-belegung-head.mjs`), `mutanten-b3.json`, `mutanten-b3.txt`, dieser Bericht. Im Worktree geändert sind nur die drei Dateien oben (`git status --short`); nichts committet.

### CI (lokal, GitHub startet keine Läufe)

28.12.2026, 13:03, an 1b782c8: `tsc` Exit 0, 138 Testskripte 0 rot, `next build` Exit 0. Datenbankteil und Browser folgen.

#### Datenbankteil, Rollenprobe und Browser (Lead, 28.12.2026, an 1b782c8)

- Datenbank von null: 164 Dateien, 164 angewandt; Demodaten Exit 0; `angriffe.mjs` „OK – 798 Proben“; `pruefe.mjs` Exit 0, „Fingerabdruck gleich“.
- Rollenprobe (`evidence/ath-pz7.20/rollen-beginn.mjs`, 8 Fälle, zurückgerollt): Wer eine Übung löschen darf, liest auch ihren Beginn (2 Fälle); die anderen 6 löschen nicht. 0 rot.
- Browser (`evidence/ath-pz7.20/browser-beginn.mjs`, `next start`, Athlet am Handy-Fenster, Betreuer am iPad-Fenster), alle 5 Fälle wie erwartet:
  1. Öffnen und Starten ohne Eingabe meldet nichts.
  2. Ein Satz sperrt die Übung (gemeldet nach 653 ms). Betreuer kann sie weder entfernen noch tauschen und liest den Beginn-Satz; eine nicht begonnene Übung lässt sich entfernen; Verwerfen gibt frei.
  3. Speichern löscht den Beginn, 1 Satz gespeichert.
  4. Ohne Netz zur Meldung bleibt der Entwurf da, nach dem Neuladen wird gemeldet.
  5. Sofort in den Hintergrund: Die Meldung geht noch hinaus.
- Der erste Lauf hatte 3 rote Stellen, alle im Messskript: Es wählte die Zeile nach einer anderen Sortierung und verlangte in Fall 3 ein Feld „Dauer“, das der Bildschirm dort nicht zeigte. Skript berichtigt, zweiter Lauf ohne Rot. Code unverändert.
- Nicht geprüft: ein echtes iPhone (Meldung beim Wechsel in den Hintergrund); steht in ath-pz7.22. GitHub-CI läuft nicht.

### Gate B und Abschluss (28.12.2026)

- HG: „Freigeben (Recommended)“; Warm-up (ath-cbe): „Nur das Warm-up selbst (Recommended)“; übrige Befunde „In der Liste lassen (Recommended)“.
- Zusammengeführt als 931d15c. Endlauf an diesem Stand: 165 von 165 Migrationen, `angriffe.mjs` „OK – 813 Proben“, `pruefe.mjs` Exit 0, Schritt-1-Abfrage 33 von 33 true, `tsc` Exit 0, 138 Testskripte 0 rot, `next build` Exit 0.
- `entwicklung` auf GitHub: 931d15c (über die API gelesen).
