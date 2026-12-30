# Report — ath-pz7.7

## Task: ath-pz7.7
Bead: ath-pz7.7 · Branch: task/ath-pz7.7-zeichen-je-einheit
Plan: hg/implementation_plan/ath-pz7.7.md — Zeichen je Vorlage und Einheit. Review depth: standard.

### Dispatched
- critical (Plan, Runde 1): Entwurf gegen den Code a7ac00d · dispatch ctx_12d32fc21ca6 → concerns, 14 Befunde, eingearbeitet. Bericht: evidence/ath-pz7.7/critical-plan-1.md
- storage: Durchgang 1: Migrationen 0173 und 0174, Lebendprobe · dispatch ctx_95b42b660d4f · worktree /Users/lukaslue/orca/workspaces/athlenergy/ath-pz7-7-zeichen-je-einheit → fertig; 0171 bis 0174 lokal eingespielt; test-migrations rot bis zu den Fahrplan-Zeilen (evidence/ath-pz7.7/fahrplan-teile.md)
- backend: Durchgang 1: Regeln, 14 Kopierwege, 3 Leer-Wege, Setz-Aktionen, Lader · dispatch ctx_14cb3bbd8269 · derselbe Worktree → fertig; alle Kopierwege gegen die lokale Datenbank grün (38), check.mjs rot nur test-migrations (Fahrplan-Zeilen, docs)
- frontend: Durchgang 1: Zeichen, Auswahl, beide Editoren · dispatch ctx_b0b65c9dcbed · derselbe Worktree → fertig; tsc, check zeichen/ladezeit/design und next build grün, eigener Blick iPad hoch und Handy
- critical: Diff, Runde 1, an 74de093 · dispatch ctx_205119f115d3 · worktree /Users/lukaslue/orca/workspaces/athlenergy/ath-pz7-7-diff-r1 → concerns, 7 Befunde (1× a, 1× b, 5× h). Bericht: evidence/ath-pz7.7/critical-diff-1.md
- backend: Durchgang 2: Befunde F2, F3, F5, F6 · dispatch ctx_6feb5dd6880d · worktree ath-pz7-7-zeichen-je-einheit → fertig (d452643)
- frontend: Durchgang 2: Befunde F1, F4, F7 · dispatch ctx_226c3fddb520 · derselbe Worktree → fertig (bf53287), Build grün
- critical: Diff, Runde 2, nur 74de093..bf53287 · dispatch ctx_b68789431bd7 · worktree ath-pz7-7-diff-r2 → **pass**, 3× h
- docs: Durchgang 1 (parallel zu Runde 2) · dispatch ctx_fe5f04a7e87c · worktree ath-pz7-7-zeichen-je-einheit → fertig (8a5a466; Regeln im Skill `design-system` vom Lead)
- device: Runde 1, an 8a5a466, Port 3107 · dispatch ctx_3fc1d371532d · worktree ath-pz7-7-device-r1 → mismatch in Schritt 4 (Ursache nicht die Zeichen, sondern Demo-Startdatum: ath-up2a, ath-r3nh), Schritt 5 offen, sonst match (Startdaten: evidence/ath-pz7.7/device-startdaten.mjs)
- frontend: Durchgang 3: ath-6m0u mitgenommen (HG 30.12.: „ja“) · dispatch ctx_9fc93f10aa47 · worktree ath-pz7-7-zeichen-je-einheit → fertig (4920655), Build grün
- critical: ath-6m0u, 8a5a466..4920655 · dispatch ctx_5bf80d11d722 · worktree ath-pz7-7-diff-r2 → **concerns**: 1× a im Diff → frontend 4, 3× h (ath-q7hp; Name getrimmt → frontend 4). Bericht: evidence/ath-pz7.7/critical-diff-3.md
- device: Runde 2, an 4920655, Port 3107 · dispatch ctx_0344f688b78e · worktree ath-pz7-7-device-r1 → A1 bis C9 wie erwartet, auch B7: Der Name „Vormittag“ ist gespeichert (vom Lead in der lokalen Datenbank gelesen), nur die Überschrift zeigt ihn nicht → ath-ad35 (h) (Startdaten neu gesetzt, Plan-Start Finn Ott und Jost Böhm lokal auf Montag 23.11.2026)
- frontend: Durchgang 4: Befund a der Prüfung, Name getrimmt, Fokus beim Wochenwechsel · dispatch ctx_c83130fa5327 · worktree ath-pz7-7-zeichen-je-einheit → fertig (15f92dd), Build grün
- critical: nur der Fix, 4920655..15f92dd · dispatch ctx_64df1ba6270f · worktree ath-pz7-7-diff-r2 → **pass**, 2× h → ath-q7hp. Bericht: evidence/ath-pz7.7/critical-diff-4.md
- device: Runde 3, vier Schritte an 15f92dd, Port 3107 · dispatch ctx_0eaa82d1bbb3 · worktree ath-pz7-7-device-r1 → fertig, alle vier Schritte wie erwartet; Startdaten zurückgesetzt
- docs: Durchgang 2, nach dem Einmischen von `entwicklung` dbba1cd (25c3030) · dispatch ctx_56da677843c0 · worktree ath-pz7-7-zeichen-je-einheit → fertig

### Cross-agent adjustments
- Gate A am 30.12.2026 durch HG (Dialog); Antworten stehen im Plan. Die überarbeitete Fassung wurde nicht erneut geprüft.
- backend 1 fragte nach der Datenbank für den Lauf je Kopierweg (eigene Probedaten, räumt selbst auf). Entscheidung Lead: ja, aber erst, wenn ath-pz7.12 storage 1 fertig ist.
- frontend 1, Entscheidungen Lead: Warm-up-Vorlagen tragen kein Zeichen (keine Einheit). Device-Schritt 6 läuft an der Vorlage, weil ein geleerter Tag im Wochentagsplan zur Zeile „Ruhetag“ wird; die Zeile bleibt ohne Zeichen.

### Blocked tool calls
- storage 1: zwei Ausgaben (Suche und Bearbeiten in `angriffe.mjs`) enthielten die Zugangsangabe des lokalen Stacks; nicht wiederholt, nur Demodaten.
- critical Diff 1: `git archive` in den Scratch → critical-readonly-Hook → nicht umgangen, stattdessen gegen `budget.json` verglichen.

### Review
Runde 1 an 74de093: **concerns**. Bericht: evidence/ath-pz7.7/critical-diff-1.md. Alle sieben Befunde liegen im Diff und werden in der Aufgabe behoben.
- F1 (a): Die Auswahl zeigt nach dem Wochenwechsel eine nicht gespeicherte Wahl → frontend 2.
- F2 (h), F3 (b), F5 (h), F6 (h) → backend 2. Zu F5 entscheidet der Lead: beim Leeren auf „Vorschlag“, die neue Wahl erst nach den Übungen.
- F4 (h), F7 (h) → frontend 2.
- Begonnene Einheit: Das Zeichen bleibt änderbar (berührt keinen Eintrag des Athleten), critical und Lead einig.

### Findings routed
- device r1 Schritt 4 → ath-r3nh (a, vorbestehend, auch main: Vorlage auf Tag ohne Datum) und ath-up2a (h, Demo-Pläne beginnen sonntags).
- critical Diff r2: N1, N2, N3 (h) → Notiz an ath-xrmd.
- ath-6m0u (a, vorbestehend): Tageskarte behält Notiz, Uhrzeit und Namen beim Wochenwechsel; HG gefragt, ob gleich mit.
- ath-f8ie (a, vorbestehend): Editoren lesen ab 1 000 Übungszeilen abgeschnitten.
- ath-xrmd (h): Wahl vor den Übungen bei neuen Zeilen und in copyBlockWeek, .rpc im Scan; Hygiene-Ledger.

### Autopilot decisions
not under autopilot

### CI
GitHub Actions ruht bis Januar 2027 (Kontingent aufgebraucht); lokale Prüfungen zählen (HG 30.12.2026).

### Documentation

### Specialist reports

## Storage report — ath-pz7.7

Did:
- `supabase/migrations/0173_zeichen_je_einheit.sql` (neu): Spalte `unit_symbol text` (leer erlaubt, ohne Vorgabe) an `public.training_days` und `public.template_days`; Prüfregeln `training_days_unit_symbol_check` und `template_days_unit_symbol_check` (null oder einer der acht Werte); Spaltenkommentare. Vorprüfung (Tabellen da, Spalte nicht schon mit anderem Typ, keine Spaltenrechte auf den Tabellen), Selbstprüfung (Typ, leer erlaubt, keine Vorgabe, kein eigenes Spaltenrecht, Prüfregel wörtlich, `authenticated` darf select/insert/update, `service_role` select, `anon` weder select noch update, Zeilenschutz an). Kopf mit Reihenfolge (vor dem Code), Zählabfragen 0173-A (Stand) und 0173-B (Kraftübungen je `body_region` in Plan und Vorlage, leer eingeschlossen), Rechte, Rückweg. Darf zweimal laufen.
- `supabase/migrations/0174_block_zeigt_zeichen.sql` (neu): `block_week_cells` drop/create wie 0163 mit zwei neuen letzten Rückgabespalten `unit_symbol text` und `exercise_ids uuid[]`; Rumpf sonst wörtlich 0163 (bis auf das Komma hinter `begonnen`), `unit_symbol` ins `group by`. Vorprüfung: Rumpf aus 0163 (`7a511276…`) oder schon 0174 (`85829d8f6453f46e702667d2a67440cc`, zweiter Lauf), sonst Abbruch mit Hinweis (0157-Rumpf: „Erst 0163“); `training_days.unit_symbol` da (sonst „Erst 0173“). Selbstprüfung: Merkmale, md5 des Rumpfs, Rückgabe wörtlich, EXECUTE nur `authenticated` und `service_role` (nichts für PUBLIC, anon), die neun alten Spalten jedes Blocks Zeile für Zeile wie vorher (`except all` in beide Richtungen), neue Spalten: `exercise_ids` nie null, ohne null-Element, `cardinality = exercise_count`, `unit_symbol` nur die acht Werte. Zählabfrage im Kopf ohne Platzhalter (Rumpf, Spalte 0173, Tage in Blöcken, `mehrfach_zellen`, Abhängige, Rechte vorher).
- `supabase/rueckweg/0174_rueckweg.sql` (neu): `block_week_cells` wörtlich wie 0163 (Rumpf, Rückgabe mit Marken, Kommentar), Vorprüfung Rumpf 0174 oder 0163 und `training_starts` da; Selbstprüfung Merkmale, md5 0163, Rückgabe, Rechte. Bewusst ohne Zellvergleich (siehe Why).
- `supabase/rueckweg/0173_rueckweg.sql` (neu): bricht ab, solange irgendeine Funktion in `public` `unit_symbol` nennt („Erst Rueckweg 0174“); meldet vorher, in wie vielen Plan- und Vorlagen-Einheiten eine Wahl verloren geht (liest über `to_jsonb`, läuft auch ohne Spalte); entfernt Prüfregeln und Spalten; Selbstprüfung.
- `scripts/sicherheit/angriffe.mjs`: neuer Abschnitt 16 „Zeichen je Einheit: lesen und setzen (ath-pz7.7, 0173/0174)“ mit 60 Proben und Schalter `--mutante-zeichen <datei>` (Gegenproben, Lauf endet nach dem Abschnitt). Eigene Probedaten in der Transaktion (Probe-Athletiktrainer O als Besitzer einer Vereinsvorlage im Verein der Mannschaft, Probeblock, Einheit D des Athleten mit 'sprint'); kein Demo-Konto verändert.
- Lokal eingespielt mit `scripts/stack-env.sh supabase migration up`: **0171, 0172, 0173, 0174**. Der Stack stand bei **0170**, nicht bei 0172 wie im Brief (`supabase_migrations.schema_migrations`, höchste Version 0170); `migration up` hat 0171 und 0172 (beide schon auf `entwicklung`) mitgenommen. 0173 und 0174 bleiben eingespielt. Kein Reset.

Why:
- Zwei Migrationen statt einer (Planprüfung F1): Die Spalten müssen vor dem Code stehen (jeder Kopierweg schreibt sie), die Funktion setzt den Rumpf aus 0163 voraus, der erst in Schritt 4 nach dem Code kommt.
- SQL liefert nur Rohdaten (F3): `exercise_ids` statt einer Zählung je Art; Kategorie und Region holt die App selbst (`exercises` liest jeder Angemeldete, 0001). So ändert ath-pz7.11 die Regel nur in `lib/`, und 0174 bleibt. Gefiltert wird nur nach der Platzierung `is_warmup`, wie `exercise_count` seit 0127; `category = 'warmup'` im Hauptteil steht in `exercise_ids` und wird in `lib/` gewertet (Plan Backend: „Warm-up (Kategorie oder is_warmup) zählt nicht“).
- `'{}'` statt null für „keine zählende Übung“: Null bleibt für „nicht geladen“ frei (Planprüfung F7; Plan Backend: fehlende Daten → Zeichen `null`, nie neutral).
- `unit_symbol` im `group by` wie `template_id` und `unit_label`: Eine Zelle fasst mehrere Plantage nur zusammen, wenn ein Athlet im selben Block zwei Pläne mit demselben Datum und derselben Einheit hat (je Plan ist `(plan_id, date, coalesce(unit_no,1))` eindeutig, `uq_training_days_plan_date_unit`). Tragen solche Tage verschiedene Wahlen, würde die Zelle geteilt; die Selbstprüfung bricht dann ab, statt still eine Wahl zu raten. `mehrfach_zellen` in der Zählabfrage zeigt das vorher. Der Rückweg 0174 vergleicht die Zellen bewusst nicht: Er führt zum Rumpf aus 0163, der solche Tage wieder zusammenfasst; das darf einen Rückweg nicht aufhalten.
- Wertnamen englisch und kurz wie `exercises.category` und `body_region` (`lower`/`upper` heißen wie die Regionswerte), Spaltenname wie die übrigen Spalten der Tabelle (`unit_label`, `unit_no`). Die Werte des Entwurfs (`u`, `o`, `g`, `s`, `p`, `c`, `m`) sind Abkürzungen des Prototyps; Abbildung: u→lower, o→upper, g→full, s→power, p→sprint, c→conditioning, m→mobility; „neutral“ gibt es im Entwurf nicht.
- Keine neuen Rechte (Prüfung des Plans F1/F8): keine Spaltenrechte auf beiden Tabellen (lokal: 0 Spalten mit `attacl`), die neuen Spalten folgen Tabellenrechten und Zeilenregeln. Die Lebendprobe belegt das je Rolle.

Interface:
- **`public.training_days.unit_symbol text null`** und **`public.template_days.unit_symbol text null`**. Erlaubte Werte, genau diese acht Zeichenketten: `'lower'` (Unterkörper), `'upper'` (Oberkörper), `'full'` (Ganzkörper), `'power'` (Schnellkraft), `'sprint'`, `'conditioning'`, `'mobility'`, `'neutral'` (vom Trainer gewählt). `null` = keine Wahl → die App schlägt vor. Kein Standardwert; jede bestehende Zeile ist null. Ein anderer Wert (auch `''`) scheitert mit SQLSTATE 23514 an `training_days_unit_symbol_check` bzw. `template_days_unit_symbol_check`: Die Aktion prüft den Wert vorher gegen dieselbe Liste und meldet verständlich.
- **Wer schreibt** (unverändert, Zeilenregeln): `training_days` insert/update nur mit `can_manage_player(player)` = Admin oder Athletiktrainer mit `staff_teams`-Zeile der Mannschaft (lokal; auf der echten DB Physio/Trainer erst ab 0158 gesperrt). `template_days` schreiben nur `can_write_template` = Besitzer oder strenger Admin; ein Athletiktrainer desselben Vereins **liest** eine Vereinsvorlage, sein Update trifft **0 Zeilen ohne Fehler** → die Setz-Aktion muss Zeilen zählen (`count: "exact"`, 0 → Absage) und den Besitzer vorher prüfen (Planprüfung F8). Lesen: der Athlet liest `unit_symbol` seiner Plantage (über `days_select`); private Vorlagen liest er nicht (deshalb die Spalte an `training_days`).
- **Keine RPC zum Setzen**: Backend schreibt über PostgREST (`.update({ unit_symbol })`, in Kopierwegen in den Insert-/Update-Zeilen). Ohne 0173 (zwischen einem Rückweg und einem erneuten Einspielen) scheitert ein solcher Schreibzugriff mit „column … does not exist“.
- **`public.block_week_cells(p_block uuid, p_from date, p_to date)`**, neue Rückgabe (wörtlich `pg_get_function_result`):
  `TABLE(player_id uuid, day_date date, unit_no integer, exercise_count integer, warmup_count integer, has_logs boolean, template_id uuid, unit_label text, begonnen boolean, unit_symbol text, exercise_ids uuid[])`.
  - `unit_symbol`: Wahl der Zelle (einer der acht Werte oder null).
  - `exercise_ids`: `training_exercises.exercise_id` jeder Zeile der Zelle mit `is_warmup = false`; eine Übung zweimal am Tag steht zweimal; Reihenfolge `sort_order`, dann `training_exercises.id`; ohne solche Zeile `[]` (PostgREST: JSON-Array von UUID-Strings), **nie null**. `exercise_ids.length === exercise_count` in jeder Zelle (Selbstprüfung). Zeilen mit `category = 'warmup'` im Hauptteil sind enthalten; Kategorie und Region (`exercises.id, category, body_region`) holt `lib/` selbst. Fehlt das Feld ganz (Antwort einer Funktion vor 0174 oder nach Rückweg 0174, zwischen Schritt 3 und 4 des großen Updates), ist das Zeichen `null` = „nicht geladen“, nie neutral.
  - Alle anderen Spalten unverändert; EXECUTE nur `authenticated`, `service_role`; weiter security invoker.
- Kein neuer Lader in `src/lib/supabase/**` oder `src/lib/db/**`; es gibt keine generierten Datenbanktypen im Repo (Typen stehen bei backend in `lib/`).

Evidence:
- **Einspielen:** `scripts/stack-env.sh supabase migration up` → „Applying migration 0171… 0172… 0173_zeichen_je_einheit.sql… 0174_block_zeigt_zeichen.sql… Migrations applied“.
- **Lebendprobe je Rolle** (`scripts/stack-env.sh node scripts/sicherheit/angriffe.mjs`, exit 0, „OK – 1299 Proben“; Abschnitt 16, 60 Proben, alle wie erwartet). Auszug Abschnitt 16:
  - geht: Athlet liest das Zeichen seiner Einheit; Athletiktrainer der Mannschaft liest; AT der Mannschaft setzt / nimmt zurück / legt Plan-Einheit mit Zeichen an; Admin setzt; AT setzt jeden der acht Werte; Besitzer setzt / legt Einheit mit Zeichen in seiner Vereinsvorlage an; Admin setzt in der Vereinsvorlage; AT im selben Verein **liest** die Einheit der Vereinsvorlage; AT der Mannschaft und Athlet lesen Wahl und Übungen in der Blockansicht (`unit_symbol='sprint'`, `exercise_count>0`, `cardinality(exercise_ids)=exercise_count`).
  - abgewehrt: anon liest; je setzen, zurücknehmen, mit Zeichen anlegen (Plan): Athlet (eigener Plan), Trainer der Mannschaft, Physio der Mannschaft, Athlet einer anderen Mannschaft, Athletiktrainer einer anderen Mannschaft, anon; neunter Wert und leerer Text (Prüfregel); je setzen, zurücknehmen, anlegen (Vereinsvorlage): AT im selben Verein (nicht Besitzer), Athlet, Trainer, Physio, anon; neunter Wert in der Vorlage; Blockansicht: AT einer anderen Mannschaft, Athlet einer anderen Mannschaft sehen keine Zelle, anon ruft sie nicht auf.
  - Volle Ausgabe: Scratch `angriffe-1.txt` (Zeilen 1242–1302).
- **Gegenproben mit Mutanten** (Erwartung vor der Messung festgehalten: Scratch `mutanten/erwartung.md`; je ein voller Lauf, nacheinander):
  - m1 Prüfregel `training_days_unit_symbol_check` entfernt → exit 1, „2 von 1299“: genau „neunter Wert“ und „leerer Text“ OFFEN.
  - m2 Update-Regel `using (true)` auf `training_days` → exit 1, „6 von 1299“: Athlet (eigener Plan), Trainer, Physio der Mannschaft je setzen und zurücknehmen OFFEN (Athlet MUSS, Trainer/Physio KANN laut Erwartung; Anlegen und anon blieben abgewehrt).
  - m3 Update-Regel „wer liest, schreibt“ auf `template_days` → exit 1, „2 von 1299“: genau AT im selben Verein setzt / nimmt zurück OFFEN.
  - m4 einschränkende Leseregel gegen eigene Pläne → exit 1, „2 von 1299“: genau „Athlet liest das Zeichen“ und „Athlet liest Wahl und Übungen … Blockansicht“ KAPUTT.
  - m5 `block_week_cells` mit `unit_symbol` immer null → exit 1, „2 von 1299“: genau die beiden Blockansicht-„liest“-Proben KAPUTT.
- **Migrationen, zurückgerollt geprobt** (Scratch `szenarien.mjs`; jede Datei ohne ihr eigenes begin/commit in einer äußeren Transaktion, die zurückrollt):
  - zweiter Lauf 0173 und 0174: „vorher schon da (zweiter Lauf)“, „vorher schon wie 0174 (zweiter Lauf)“, beide Schlüsse ohne Abweichung; Rumpf danach `85829d8f…`.
  - Testblock (alle Pläne der Trainer-Mannschaft im Block, Daten gesetzt, eine Wahl, eine Warm-up-Zeile, eine Übung doppelt, eine Einheit ohne Übung), Rückweg 0174, dann 0174: „289 Zellen in 1 Bloecken festgehalten“, Schluss „alte Spalten in 289 Zellen unveraendert … Selbstpruefung ohne Abweichung“; danach `ZELLEN=289 MITWAHL=1 LEER=1 UNGLEICH=0 MITWARMUP=288 DOPPELT=1`.
  - Zwei Pläne eines Athleten im Block, gleiche Einheit, **verschiedene** Wahl → „0174 abgebrochen: 1 Zellen weichen in den alten Spalten … ab“ (Schritt 4); **gleiche** (keine) Wahl → läuft durch, 289 Zellen.
  - Mutanten der Selbstprüfung: verstümmelter Rumpf ohne angepassten md5 → „Der neue Rumpf weicht vom Repo ab“ (Schritt 2); `exercise_ids` ohne Warm-up-Filter, md5 angepasst → „289 Zellen mit exercise_ids … nicht so lang wie exercise_count …“ (Schritt 5); `exercise_count` zählt Warm-up, md5 angepasst → „576 Zellen weichen in den alten Spalten … ab“ (Schritt 4).
  - Abbrüche ohne Änderung nach 0174: erneutes 0163, Rückweg 0163, Rückweg 0157 (je „md5 85829d8f… ist weder …“), Rückweg 0162 („Diese Funktionen lesen training_starts noch: block_week_cells … Erst Rueckweg 0163“), Rückweg 0173 („nennt unit_symbol noch. Erst Rueckweg 0174“); Rückweg 0174 + Rückweg 0173, dann 0174 → „unit_symbol fehlt. Erst 0173“; Rückweg 0174 + Rückweg 0163, dann 0174 → „Rumpf aus 0157, 0163 fehlt“.
  - Kette: Katalog-md5 (Funktion samt Rumpf, Rückgabe, Rechte, Kommentar; Spalten beider Tabellen; Prüfregeln; Tabellenrechte; Spaltenkommentare) `847d02ca…`; Wahl in 3 Plan-Einheiten gesetzt; Rückweg 0174 zweimal (zweiter: „schon wie 0163“), danach Rumpf `7a511276…`; Rückweg 0173 zweimal („Wahl gesetzt in 3 Plan-Einheiten …; sie geht verloren“, dann 0); Spalten danach 0; 0173, 0174; Katalog-md5 wieder `847d02ca…`; Wahl danach 0. Vorlagen-Einheiten gibt es lokal keine (0 Vorlagen), die Zahl für Vorlagen ist darum lokal nur als 0 belegt.
  - Rückweg 0174, Rückweg 0163, 0163, 0174 (Weg für ein erneutes 0163) läuft durch.
  - Schritt-1-Zeilen (Entwurf): nach 0174 0163/0173/0174 = t/t/t; nach Rückweg 0174 t/t/f; dazu Rückweg 0173 t/f/f; dazu Rückweg 0163 f/f/f.
- **Laufzeit** (Scratch `laufzeit.mjs`, zurückgerollt): Testblock 289 Zellen, als Athletiktrainer der Mannschaft, je 15 Läufe abwechselnd, `explain (analyze, timing off)`, Median Execution Time: 0163 29,4 ms, 0174 32,3 ms. Ein Lauf auf diesem Rechner; über die echte Datenbank sagt das nichts.
- **Abfragen für den Fahrplan lokal gelaufen** (Scratch `fahrplan-abfragen.sql`, Stand nach 0174): 0173-A `2 | 1476 | 0 | 0`; 0173-B eine Zeile `plan | (leer) | 5904 | 8`; 0173-C zwei Zeilen `text | YES | (leer) | CHECK (… acht Werte …) | t | f`; 0174-A `85829d8f… | t | 0 | 0 | 0 | {postgres=X/postgres,authenticated=X/postgres,service_role=X/postgres}`; 0174-C `t t t f t f {postgres=X/postgres,authenticated=X/postgres,service_role=X/postgres}`; Struktur-Zeilen beide 2/2 ok.
- **Checks:**
  - `node scripts/check.mjs migrations` (vor den Fahrplan-Zeilen): Typen ok, „1 von 542 Pruefungen fehlgeschlagen — FAIL Fahrplan: … 0173_zeichen_je_einheit.sql steht weder in der Marke „auf main“ noch in der Übersicht; … 0174_block_zeigt_zeichen.sql ebenso“. Alle anderen Abschnitte (Rechte, Ausführrecht in derselben Datei, Berliner Tag, …) grün. Das Rot bleibt, bis der Docs-Durchgang die Zeilen einträgt.
  - `FAHRPLAN=<Kopie mit den vier Teilen uebersicht-0173, uebersicht-0174, haken-0173, haken-0174> node scripts/test-migrations.mjs` → „OK – 542 Pruefungen gruen (174 Migrationen)“.
  - `node scripts/check.mjs -q` (voller Lauf, einmal, 676,6 s): „ROT – 1 von 161 Pruefungen fehlgeschlagen“; die eine ist `test-migrations.mjs` mit genau dem Fahrplan-Befund oben (0173/0174 ohne Zeile), alle anderen 160 grün (Typen eingeschlossen). Mit den Fahrplan-Zeilen des Docs-Durchgangs wird sie grün (Kopie-Lauf oben).
  - Nicht gelaufen: `scripts/datenschutz/pruefe.mjs` (`training_days`/`template_days` sind keine deklarierten Gesundheitstabellen, `docs/datenschutz/gesundheitsdaten.md` nennt sie nicht; `unit_symbol` ist keine Gesundheitsangabe); `next build` (keine Code-Änderung in `src/`).
- **Fahrplan-Teile zum Einfügen** (für den Docs-Durchgang, wörtlich, mit Stellenangabe): `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz7-7-zeichen-je-einheit/storage/fahrplan-teile.md` — Übersicht 2.1 (zwei neue Zeilen, Änderungen an 0163/0162), Schritt 1 (Zeile 0163 ersetzt, 0173 und 0174 neu, Erwartung 41 Zeilen / 9 true / 32 false), Schritt 2 (Haken 0173 vor 0162, zwei Struktur-Zeilen, „siebzehn“), Schritt 4 (0174 direkt nach 0163, Haken), 2.6 (drei neue Paare, zwei Tabellenzeilen), Abschnitte „## 0173“ und „## 0174“ mit A/B/C und Rückweg, Satz in „## 0163“. Die Haken- und Übersichtsteile sind die, mit denen die Kopie grün war.

Questions raised:
- Brief: „Der Stack steht bei 0172“ → tatsächlich 0170; `migration up` hat 0171 und 0172 mit eingespielt. Nur zur Kenntnis; kein Reset.
- Für den Docs-Durchgang: Die Meldung des Rückwegs 0162 sagt nach 0174 weiter „Erst Rueckweg 0163“; richtig ist dann „erst Rückweg 0174, dann Rückweg 0163“. Steht so im Teil `rueckweg-paare`; die Datei 0162_rueckweg.sql habe ich nicht geändert (nicht Teil des Plans). Vorschlag: h-Befund, falls der Lead die Meldung ändern will.
- Fahrplan Abschnitt 2, Zeile 61 „Die 32 kommen nicht in Nummernfolge an“ steht neben „33 Migrationen“ (Zeile 45): Widerspruch schon vor dieser Aufgabe, nicht von mir nachgezählt. Vorschlag: der Docs-Durchgang zählt nach, sonst h-Befund.
- Gesundheitsdaten: keine Sorge. `unit_symbol` ist eine Planangabe, keine Gesundheitsangabe; die Leserechte folgen `training_days` (der Athlet liest seine eigenen Pläne, Betreuer nach `lesbare_plaene`).

Blockers: none

Blocked tool calls:
- `grep -n "psql\|55322\|PG" scripts/sicherheit/angriffe.mjs` → seine Ausgabe enthielt eine Zugangsangabe (eine Verbindungs-URL mit Passwort, lokaler Stack) → nicht wiederholt; danach liest mein Helfer `q.mjs` die Verbindung aus der Datei, ohne sie zu drucken.
- `Edit` an `scripts/sicherheit/angriffe.mjs` (Abschnitt 16 eingefügt) → seine Ausgabe enthielt eine Zugangsangabe (eine Verbindungs-URL mit Passwort, lokaler Stack) → nicht wiederholt.
- Sonst nichts verweigert. Ein `cd` in den Scratch-Ordner hat das Arbeitsverzeichnis kurz verschoben; ich bin zurückgegangen, ohne dass dort etwas lief.

Leftovers: In der Worktree nur die vier neuen SQL-Dateien und die Änderung an `angriffe.mjs` (`git status`: ` M scripts/sicherheit/angriffe.mjs`, `?? supabase/migrations/0173_…`, `?? supabase/migrations/0174_…`, `?? supabase/rueckweg/0173_…`, `?? supabase/rueckweg/0174_…`). Lokale DB: 0171–0174 eingespielt, keine Probedaten zurückgelassen (alles zurückgerollt). Scratch: `q.mjs`, `rumpf.mjs`, `rumpf.sql`, `szenarien.mjs`, `laufzeit.mjs`, `fahrplan-abfragen.sql`, `fahrplan-kopie.mjs`, `fahrplan-teile.md`, `grosses-update-kopie.md`, `angriffe-1.txt`, `check-voll.txt`, `mutanten/` (Erwartung, fünf Mutanten, `baue-m5.mjs`, fünf Ausgaben).

## Backend report — ath-pz7.7

Did:

**Regel (neu) – `src/lib/plans/zeichen.ts`** (rein, ohne Datenbank)
- `ZEICHEN` (die acht Werte wie die Prüfregel 0173), `Zeichen`, `ZEICHEN_NAME` (Unterkörper, Oberkörper, Ganzkörper, Schnellkraft, Sprint, Conditioning, Mobility, Neutral), `istZeichen`.
- `artDerUebung` (Kategorie + Körperregion → Art; Warm-up zählt nicht; Kraft ohne Region → `kraft_unbekannt`; nicht lesbare Übung oder unbekannte Kategorie → `unbekannt`, nie Kraft), `MOEGLICHE_ARTEN`.
- `vorschlagAusZaehlung` (Schwellen aus `vor_kern.js:18`, Neutral bei Gleichstand), `vorschlag(bekannt, kraftUnbekannt, unbekannt)` (Neutral, wenn eine mögliche Verteilung der Unbekannten das Ergebnis kippen kann).
- `zeichenDerEinheit({ wahl, uebungen })` → `{ zeichen, gewaehlt } | null`: Wahl gewinnt; Einheit ohne jede Übungszeile → neutral als Vorschlag (nie eine Wahl); `wahl === undefined` (Spalte fehlt) oder `uebungen == null` (nicht geladen) → `null`; ungültige Wahl → `null`.
- `uebungenAusKatalog(zeilen, katalog)`, `kopierteWahl(wahl, anzahlUebungen)` (Kopierregel: Wahl der Quelle, `null` ohne Übungen oder bei ungültigem Wert), `nachWahl`, `wahlAbsage`, `ZEICHEN_KEIN_RECHT`.

**Lader (neu) – `src/lib/plans/zeichenServer.ts`**; keiner wirft, Fehler stehen in `fehler`, die Einheiten sind dann `null` („kein Zeichen“, nie neutral):
- `ladeZeichenDesPlans(supabase, { planId, wochen })` – Startseite des Athleten. EINE Abfrage (`training_days` mit eingebetteten `training_exercises(… exercises(category, body_region))`), Riegel 1000 mit Fehler statt stillem Abschneiden.
- `ladeZeichenDerPlantage(supabase, dayIds)` – Planungs-Hub (ath-pz7.5) und jeder Leser mit Tageskennungen; eine Runde, beide Abfragen über `selectIn`.
- `ladeZeichenDerVorlagen(supabase, templateIds)` – Vorlagenliste (ath-pz7.9); liefert zusätzlich `vorlageJeEinheit`. Zwei Abfragen nacheinander (Einheiten, dann Übungen), beide `selectIn`.
- `ladeUebungsKatalog(supabase)` – ganzer Katalog über `selectAll`, sortiert nach `id`; für die Blockansicht.
- `schreibeWahlen(s, supabase, tabelle, ziele, was?)` – gruppiertes Schreiben (ein `update … in(id)` je Wert, in Stücken von 150).

**Kopierwege – alle 14 tragen die Wahl** (Kopierregel `kopierteWahl`; Quelle ohne Wahl → Ziel zurück auf Vorschlag; gesperrtes Ziel, „nur Lücken“, fehlende Quelle → Ziel unberührt):
1. `applyTemplateToDayId` (`src/lib/plans/applyTemplate.ts`) – trägt `loadDayTemplate`, `loadWeekTemplate`, `applyTemplateToAthletes` und `applyTemplateDay*`.
2. `applyDayTemplateForRoster` (`src/app/admin/plans/actions.ts`)
3. `kopiereTage` (dort; trägt `copyDay`, `copyWeek`, `copyWeekToFollowing`, `copyWeekForRoster`)
4. `createDayTemplateFromPlanDay` (dort)
5. `copyTemplateDay` (`src/app/admin/templates/actions.ts`)
6. `doCopyWeek` (dort, über `copyDayExercises(…, quellWahl)`)
7. `duplicateTemplate` (dort, ebenso)
8. `createPlansFromWeekTemplate` (dort)
9. `createPlansFromBlockTemplate` (dort)
10. `savePlanAsBlockTemplate` (dort)
11. `ensureRollingWeeks` (`src/lib/rollingPlan.ts`)
12. `zieleSchreibenSchritte` (`src/app/admin/blocks/actions.ts`; trägt `vorlageAnwenden` und `applyTemplateToCells`)
13. `copyBlockWeek` (`src/app/admin/blocks/week-actions.ts`)
14. `uebernehmenSchritte` (`src/app/admin/blocks/actions.ts`; Pläne in den Block übernehmen)

**Leerwege – alle 3 setzen die Wahl auf `null`** (gesperrte Einheiten bleiben): `clearDay`, `clearDayForRoster` (`plans/actions.ts`), `clearCells` (`blocks/actions.ts`).

**Setzen – zwei neue Server-Aktionen**
- `setUnitSymbol(planId, week, weekday, unitNo, wahl: string | null)` (`src/app/admin/plans/actions.ts`): Wert vorab geprüft; `pruefePlanZugang` (Rolle und Mannschaft); legt keine Einheit an (fehlt sie: `null` → still ok, sonst Absage); Wahl nur an einer Einheit mit Übung; `update` mit `count: "exact"`, 0 Zeilen → `ZEICHEN_KEIN_RECHT`.
- `setTemplateUnitSymbol(templateId, weekday, unitNo, wahl: string | null, week = 1)` (`src/app/admin/templates/actions.ts`): ebenso, die Rechtsregel ist der Eigentümer (`darfVorlageSchreiben`, wie `can_write_template` 0042: Eigentümer oder Admin).
- Neu in `src/lib/auth/teamZugang.ts`: `darfVorlageSchreiben(profil, ownerId)`, `VORLAGE_ABSAGE`.
- Fold F14: `setTemplateUnitLabel` prüft jetzt den Eigentümer und zählt die geänderten Zeilen (vorher: fremde Vorlage → 0 Zeilen, Erfolgsmeldung).

**Blockansicht** – `loadBlock` (`src/app/admin/blocks/actions.ts`): Katalog im selben `Promise.all` wie `block_week_cells`; je Zelle `zeichen` aus `unit_symbol` + `exercise_ids` (0174) + `warmup_count`. Fehlen die 0174-Felder oder der Katalog → `zeichen: null`. Feld `zeichen?: ZeichenDerEinheit | null` in `BlockCellRow` (`src/lib/blocks/types.ts`) und `MatrixCell` (`src/lib/blocks/matrix.ts`).

**Wochen der Startseite** – `planwochenZwischen(startDate, von, bis)` in `src/lib/week.ts` (Umkehrung von `dateForDay`, über UTC).

**Tests**
- Neu `scripts/test-zeichen.mjs` (Regel; ganzer Wertebereich: 9 408 Zählungen gegen eine unabhängige Erwartung, 2 160 Verteilungen von Unbekannten gegen Brute-Force; `ZEICHEN_MUTANTE=<datei>` tauscht die Quelle für Mutationsläufe).
- Neu `scripts/test-zeichen-kopierwege.mjs`: Teil A – Scan aller insert/update/upsert-Ketten auf `training_days`/`template_days` in `src/`, jede Funktion in genau einer Liste (Kopierweg mit Muster, Leerweg, Setzen, Ausnahme mit Grund); Selbsttest heil/kaputt. Teil B – jeder der 14 Wege, 3 Leerwege und beide Setz-Aktionen als echte Aktion gegen eine PostgREST-Attrappe (mit Prüfregel 0173).
- Geändert: `test-block-matrix.mjs` (`--rootDir`, siehe Evidence).
- Erweitert: `test-belegung.mjs` (14b: `loadBlock` ohne 0174-Felder → `null`; mit Katalog Vorschlag/Wahl/reines Warm-up), `test-team-zugang.mjs` (`darfVorlageSchreiben`, 9 Prüfungen), `test-week.mjs` (`planwochenZwischen`, 7 Prüfungen, darin 2 170 Fälle gegen `dateForDay`), `test-plan-zugang-aufrufe.mjs` (`setTemplateUnitSymbol` in die Vorlagen-Ausnahmen, Grund: Eigentümerregel).

**Für frontend – die genauen Aufrufe**
- Zeichen-Komponente: `import { ZEICHEN, ZEICHEN_NAME, type Zeichen, type ZeichenDerEinheit } from "@/lib/plans/zeichen"`. Eingabe `ZeichenDerEinheit | null`: `null` = kein Zeichen zeigen (nicht geladen), `gewaehlt` unterscheidet Wahl und Vorschlag.
- Auswahl im Plan-Editor (`src/app/admin/plans/[planId]/page.tsx`): `setUnitSymbol(planId, week, weekday, unitNo, wahl)` aus `@/app/admin/plans/actions`; `wahl = null` nimmt zurück. Die Seite muss `unit_symbol` in ihre beiden `training_days`-Selects aufnehmen (Zeilen 114 und 155: `"id, week, weekday, note, unit_no, unit_label, rest_hint, start_time"`) und rechnet je Einheit `zeichenDerEinheit({ wahl: day.unit_symbol, uebungen: uebungenAusKatalog(uebungenDerEinheit, katalog) })` – `katalog` als `Map(id → { category, body_region })` aus der Übungsliste, die die Seite schon lädt (`exercises select("*")`, Zeile 116). Keine neue Abfrage.
- Auswahl im Vorlagen-Editor (`src/app/admin/templates/[templateId]/page.tsx`): `setTemplateUnitSymbol(templateId, weekday, unitNo, wahl, week)` aus `@/app/admin/templates/actions`; `unit_symbol` in den `template_days`-Select aufnehmen (`"id, week, weekday, unit_no, unit_label"`), Katalog aus `exercises select("*")` (Zeile 84), sonst wie oben.
- Startseite des Athleten (`src/app/training/page.tsx`): `ladeZeichenDesPlans(supabase, { planId, wochen })` aus `@/lib/plans/zeichenServer`, **im selben `Promise.all` wie Runde 2** (Budget 7 von 7 Runden). `wochen = planwochenZwischen(plan.start_date, mondayOfWeek(heute), sundayOfWeek(heute))` aus `@/lib/week`; bei rollenden Einheitenplänen die Woche, die die Seite schon wählt (`nurWoche`). Ergebnis `zeichen.get(day.id) ?? null`.
- Blockansicht: `cell.zeichen` (schon in `BlockCellRow`/`MatrixCell`); keine eigene Abfrage.
- Vorlagenliste (ath-pz7.9): `ladeZeichenDerVorlagen(supabase, templateIds)`; Planungs-Hub (ath-pz7.5): `ladeZeichenDerPlantage(supabase, dayIds)`.

Why:
- Eine Regel, ein Modul: Jeder Leser ruft `zeichenDerEinheit`; die Art einer Übung kennt nur `artDerUebung` (0174 liefert deshalb nur Kennungen, kein SQL-Nachbau der Regel; Planprüfung F3).
- `null` statt neutral, wann immer etwas nicht gelesen ist (Satz 2; Planprüfung F7): Zwischen den Schritten 3 und 4 des großen Updates kann `block_week_cells` ohne die neuen Felder antworten.
- Kopierregel an einer Stelle (`kopierteWahl`) und ein Scan, der jede neue Schreibstelle an den Tagestabellen rot macht, bis sie eingeordnet ist (Familie „halb umgestellt“; Planprüfung F2 zählte 14 + 3 Wege, drei fehlten im Entwurf).
- Die Setz-Aktionen sind HTTP-Endpunkte: Rolle und Zugehörigkeit (Plan) bzw. Eigentümer (Vorlage) vor dem Schreiben, und die Zahl der geänderten Zeilen, weil RLS eine Änderung an 0 Zeilen still mit Erfolg beantwortet.
- Startseite ohne neue Runde: Lader ohne Kennungen vorab (nach Plan und Wochen) und als eine Abfrage mit eingebetteten Übungen, damit er im `Promise.all` von Runde 2 auch keine zweite Wartezeit hinzufügt.

Evidence:
- `npx tsc --noEmit -p .` – ohne Ausgabe (zuletzt nach allen Änderungen).
- `node scripts/test-zeichen.mjs` – „OK – 11659 Pruefungen gruen (9408 Zaehlungen, 2160 Verteilungen gegen Brute-Force)“.
- Mutationen der Regel (Quellen und Läufer: `<scratch>/backend/mutanten/`, Ergebnis `mutanten/ergebnis.txt`), je eine nach der anderen, alle rot, heil grün:
  - m1 Gleichstand → erste Art: exit 1, „FAIL Plan: Sprint+Conditioning → neutral“
  - m2 Kraft = stärkste Nicht-Kraft gewinnt: exit 1, „FAIL Plan: Unterkörper+Sprint → neutral“
  - m3 Kraft ohne Region → Unterkörper: exit 1, „FAIL Plan: Unter + eine unbekannte Kraft → neutral“
  - m4 nicht geladen → neutral: exit 1, „FAIL Übungen nicht geladen → null“
  - m5 nicht lesbare Übung → Kraft: exit 1, „FAIL nicht lesbar → unbekannt, nie Kraft“
  - m6 Ganzkörper-Schwelle `>` statt `>=`: exit 1, „FAIL Zählung {lower:0, upper:1, full:1, …}“
  - m7 Unbekannte ohne „zählt nicht“: exit 1, „FAIL Mögliche Arten einer nicht lesbaren Übung“
  - heil: exit 0, 11659 grün.
- `node scripts/test-zeichen-kopierwege.mjs` – „OK – 51 Pruefungen gruen“. Gegenproben (je eine, danach zurückgesetzt, dann wieder grün):
  - `copyBlockWeek` mit `kopierteWahl(null, …)` (Scan bleibt grün, Muster vorhanden): rot, „FAIL copyBlockWeek: Ben Mo sprint … erhalten [true,null,null,"lower"]“.
  - `uebernehmenSchritte` ohne `wahlen.push(…)`: rot, „FAIL uebernehmenSchritte: übertragene Einheit trägt die Wahl … erhalten [true,"upper"]“.
  - Selbsttest im Skript: `kopiereTage` ohne `kopierteWahl`, neue Schreibstelle ohne Eintrag, `clearDay` ohne `null` → je genau der erwartete Befund.
- `node scripts/test-belegung.mjs` – „belegung: 359/359 Prüfungen bestanden“. Gegenprobe: `loadBlock` mit „fehlt → neutral“ → „FAIL 14b loadBlock: Antwort ohne 0174-Felder → Zeichen null, nicht neutral“, 358/359; zurückgesetzt → 359/359.
- `node scripts/test-week.mjs` in TZ Europe/Berlin, UTC, Pacific/Auckland – je „38 Tests OK“.
- `node scripts/check.mjs zugang` – „GRUEN – tsc und 5 Testskripte“ (davor rot mit genau `setTemplateUnitSymbol: kein Aufruf einer Prüfung`, behoben durch den Eintrag mit Grund).
- `node scripts/check.mjs ladezeit` – „GRUEN – tsc und 1 Testskripte“. `analysiereSeite`: `/training` 7 Runden / 29 Abfragen (Budget 7, unverändert – der Lader ist noch nicht eingebaut, das macht frontend); `/admin/blocks/[blockId]` 8 Runden / 26 Abfragen / 13 ohne Riegel (`budget.json`: 8/25/13). Runden und „ohne Riegel“ – die beiden Größen, die die Ratsche in `test-ladezeit.mjs` vergleicht – sind unverändert; die Abfragen steigen um eine (der Katalog, im selben `Promise.all` wie `block_week_cells`). Die Abfragenzahl prüft die Ratsche nicht; in `budget.json` steht sie weiter mit 25 (nicht meine Datei, Frage unten).
- Voller Lauf `node scripts/check.mjs -q` (713.9 s): „ROT – 2 von 163 Pruefungen fehlgeschlagen“.
  - `test-migrations`: „0173_zeichen_je_einheit.sql / 0174_block_zeigt_zeichen.sql steht weder in der Marke „auf main“ noch in der Übersicht“ – erwartet, die Fahrplanzeilen schreibt der docs-Durchgang.
  - `test-block-matrix`: Kompilierfehler, von mir verursacht. Das Skript kompiliert `matrix.ts` einzeln, ohne `@/`-Pfade; mein neuer Typ-Import scheiterte. Behoben: Import relativ (`../plans/zeichen`) und im Test `--rootDir src/lib` mit Ausgabe `blocks/matrix.js` (sonst wandert die Ausgabe mit den Importen). Danach `node scripts/test-block-matrix.mjs` → „63 Tests OK.“
  - Nach dem vollen Lauf geändert: `matrix.ts` (Import), `test-block-matrix.mjs`, `zeichenServer.ts` (`ladeZeichenDesPlans` als eine Abfrage, Cast über `unknown`). Danach gelaufen: `npx tsc --noEmit -p .` ohne Ausgabe, `node scripts/check.mjs zeichen` „GRUEN – tsc und 2 Testskripte“, `test-block-matrix` grün. Danach der volle Lauf am Endstand (nach dem Stack-Lauf, keine Codeänderung mehr dazwischen; nur der Läufer im Scratch wurde geändert): `node scripts/check.mjs -q` → „ROT – 1 von 163 Pruefungen fehlgeschlagen (521.8 s)“, einzig `test-migrations` „Fahrplan: jede Migration auf main oder mit Schritt – 0173_zeichen_je_einheit.sql / 0174_block_zeigt_zeichen.sql steht weder in der Marke „auf main“ noch in der Übersicht“ (erwartet, docs-Durchgang).
- Stack (lokal, 0171–0175 eingespielt; Lead 30.12. „Datenbank ist frei“). Läufer `<scratch>/backend/stack/lauf.mjs`, Aufruf `scripts/stack-env.sh node <läufer> <worktree>`. Er legt 3 Probe-Konten (Zufallspasswort, nie ausgegeben), eine Probe-Mannschaft (Pflichtspalten einer vorhandenen kopiert) und eine Probe-Übung an, fährt alles mit eigenen Plänen/Vorlagen/Block, löscht am Ende alles (auch bei Abbruch), zählt Reste und vergleicht 14 berührte Tabellen und die gesetzten `unit_symbol` vorher/nachher. Drei Läufe:
  - Lauf 1: Abbruch vor dem ersten Schreiben eines Kopierwegs – der lokale Katalog hat keine Kraftübung mit Körperregion Unterkörper. Aufgeräumt, vorher = nachher. Behoben: eigene Probe-Übung `ZEICHEN-PROBE Kniebeuge`, am Ende gelöscht und nachgezählt.
  - Lauf 2: 8 von 38 rot, alle mit „erhalten "(fehlt)"“ statt `null`. Fehler im Läufer, nicht im Code: `?.unit_symbol ?? "(fehlt)"` machte aus der Wahl `null` „(fehlt)“. Behoben (Zeile fehlt / Wahl null getrennt). Aufgeräumt, vorher = nachher.
  - Lauf 3: „OK – 38 Pruefungen gruen“. Je eine Zeile: 0173 lehnt einen neunten Wert ab (Code 23514) an `training_days` und `template_days`; `ladeZeichenDesPlans` (eingebettete Abfrage, Übung kommt als Objekt), `ladeZeichenDerPlantage`, `ladeZeichenDerVorlagen`, `ladeUebungsKatalog`; `applyTemplateToDayId` (trägt, setzt zurück, gesperrt behält), `loadDayTemplate`, `applyDayTemplateForRoster`, `kopiereTage` (`copyDay` drei Fälle, `copyWeekForRoster` mit fehlender Quelle), `createDayTemplateFromPlanDay`, `copyTemplateDay` (trägt, setzt zurück), `duplicateTemplate`, `doCopyWeek`, `createPlansFromWeekTemplate`, `createPlansFromBlockTemplate`, `savePlanAsBlockTemplate`, `ensureRollingWeeks`, `vorlageAnwenden` (gesperrt, „nur Lücken“), `copyBlockWeek`, `loadBlock` über 0174, `block_week_cells` liefert `unit_symbol` und `exercise_ids` (Länge = `exercise_count`), `uebernehmenSchritte`, `clearDay` (zwei Fälle), `clearDayForRoster`, `clearCells`, `setUnitSymbol` (setzt, nimmt zurück, neunter Wert), `setTemplateUnitSymbol`.
  - Reste nach dem Aufräumen (Lauf 3): profiles 0, training_plans 0, templates 0, training_blocks 0, teams 0, Vorlagen mit Präfix 0, Übungen mit Präfix 0.
  - Vorher = nachher (Lauf 3): profiles 86, teams 5, training_plans 82, training_days 1476, training_exercises 19188, training_logs 0, training_sessions 1080, training_blocks 0, templates 0, template_days 0, template_exercises 0, template_exercise_alternatives 0, training_exercise_alternatives 0, exercises 22, gesetzte `unit_symbol` an training_days 0 und template_days 0.
  - Nicht im Lauf: `setTemplateUnitSymbol`/`setTemplateUnitLabel` an fremder Vorlage und `setUnitSymbol` an einer Einheit ohne Übung (nur gegen die Attrappe, `test-zeichen-kopierwege`).
- **Was der Stack-Lauf nicht belegt:** Er läuft mit dem Dienstschlüssel, also ohne Zeilenregeln (RLS). Die Rechte je Rolle sind damit NICHT belegt – das belegt nur die Lebendprobe von storage (`angriffe.mjs`). Die Prüfungen in den Aktionen selbst (`pruefePlanZugang`, `darfVorlageSchreiben`) sind gegen die Attrappe getestet, nicht gegen echte Rollen.

Benannte Grenzen (nicht behoben, im Plan-Umfang nicht vorgesehen):
- Sammelwege (`applyDayTemplateForRoster`, `zieleSchreibenSchritte`, `uebernehmenSchritte`, `clearDayForRoster`, `clearCells`) schreiben die Wahlen gesammelt nach den Übungen. Scheitert ein Schritt mittendrin, behalten schon kopierte Einheiten ihre alte Wahl (der Vorschlag ist dann nicht sichtbar, die alte Wahl schon). Ohne Transaktion über PostgREST nicht ganz zu schließen.
- `savePlanAsBlockTemplate` liest die Übungen des Plans ohne Zeilenriegel (vorher schon so); bei über 1 000 Übungszeilen fehlen Übungen und damit kann eine Wahl wegfallen (Kopierregel: 0 Übungen → keine Wahl). Gehört zu ath-srtz/den h-Befunden, nicht angefasst.
- Wird die letzte Übung einer Einheit einzeln entfernt, bleibt die Wahl in der Spalte; die Regel zeigt an einer leeren Einheit trotzdem neutral (Vorschlag), nie die Wahl.
- `applyTemplateDay` mit `skip`, der alle Übungen streicht: Ziel ohne Übungen → keine Wahl (Kopierregel).
- Die Editoren laden den Katalog mit `select("*").order("name")` ohne Riegel (vorher schon so); über 1 000 Übungen hätten die übrigen kein Zeichen-Merkmal → `unbekannt`. Vermutung zur Größe des echten Katalogs, ich kann sie nicht prüfen: `select count(*) from exercises;`

ARCHITEKTUR.md – Zeilen zum Einfügen (docs-Durchgang):
| Welches Zeichen hat eine Einheit (Wahl oder Vorschlag), welche Art hat eine Übung? | `lib/plans/zeichen` (`zeichenDerEinheit`, `artDerUebung`, `vorschlag`) |
| Was wird beim Kopieren aus der Wahl? | `lib/plans/zeichen.kopierteWahl`; jeder Kopierweg ruft sie, `scripts/test-zeichen-kopierwege.mjs` hält die Liste |
| Zeichen laden (Startseite, Hub, Vorlagenliste, Katalog) | `lib/plans/zeichenServer` (`ladeZeichenDesPlans`, `ladeZeichenDerPlantage`, `ladeZeichenDerVorlagen`, `ladeUebungsKatalog`) |
| Darf jemand eine Vorlage ändern? | `lib/auth/teamZugang.darfVorlageSchreiben` (wie `can_write_template`, 0042) |
| Welche Planwochen fallen in einen Kalenderzeitraum? | `lib/week.planwochenZwischen` |

Leftovers: keine Dateien außerhalb des Scratch-Ordners angelegt außer den genannten Tests. Im Scratch: `schreibstellen.mjs` (erste Fundliste, braucht `typescript` aus dem Worktree, lief nicht – ersetzt durch `--liste` im Testskript), `mutanten/`, `stack/`.

Questions raised:
- Stack-Lauf → Lead 30.12.: erst „Noch nicht“ (Gegenproben ath-pz7.12), dann „Datenbank ist frei“; Bedingungen (eigene Probedaten, kein Reset, Vorher/Nachher aller berührten Tabellen, Reste 0, Satz zu RLS) erfüllt. Abweichung vom Plan des Laufs: eine eigene Probe-Übung im Katalog, weil lokal keine passende Kraftübung existiert; gelöscht und nachgezählt.
- `/admin/blocks/[blockId]`: 26 statt 25 Abfragen bei gleichen Runden; die Ratsche bleibt grün, `budget.json` nennt weiter 25. Beim nächsten `--budget`-Lauf nachziehen? Die Abfrage ist der Preis dafür, dass die Regel nicht in SQL nachgebaut wird (F3).
- Datenschutz: keine Gesundheitsdaten berührt (Plan- und Vorlagenspalten, Übungskatalog).

Blockers: none

Blocked tool calls: none

## Frontend report — ath-pz7.7 (Durchgang 1: Zeichen und Auswahl)

Did:
- **Zeichen-Bild (neu)** `src/components/zeichen/ZeichenBild.tsx`: der abgenommene Satz „bilder“ (`sym.js`, Sprint = Blitz, Conditioning = Lunge) als echtes JSX, keine Zufallskennungen, kein `innerHTML` (Server und Browser zeichnen dasselbe). Zwei Größen: `klein` (die Piktogramme für Unterkörper, Oberkörper, Ganzkörper) und `gross` (Körperfigur mit hervorgehobenen Teilen, 22 % Deckkraft für den Rest). Neutral = Kreis mit durchgezogener Linie. Farbe ist `currentColor`, also hell und dunkel vom Umfeld.
  - `ZeichenBild({ zeichen: ZeichenDerEinheit | null })`: `null` zeichnet nichts (nie Neutral). Name für Vorleseprogramme aus `ZEICHEN_NAME`, bei einem Vorschlag „…, Vorschlag der App“.
  - `ZeichenForm({ art })`: dieselbe Zeichnung ohne Zustand, für die Auswahl.
- **Auswahl (neu)** `src/components/zeichen/ZeichenWahl.tsx`: Knopf in der Kopfzeile der Einheit (Zeichen, bei einem Vorschlag dazu das Wort „Vorschlag“); Antippen öffnet die Auswahl: Kopf mit großem Zeichen und Satz („Von dir gewählt“ / „Vorschlag aus den Übungen“), die sieben, „Neutral“, darunter „Aus den Übungen vorschlagen“.
  - Wahl und Vorschlag sind nicht nur an Farbe zu erkennen: gewählte Kachel hat Rahmen, Haken und `aria-pressed`; die Kachel, die die App vorschlagen würde, trägt das Wort „Vorschlag“; „Aus den Übungen vorschlagen“ ist nur anwählbar, wenn eine Wahl besteht, sonst steht dort „Das Zeichen folgt schon den Übungen.“
  - Speichern: Das Getippte steht sofort da. Scheitert es, springt die Anzeige zurück und die feste Meldung des Editors (`melde` aus `useActionResult`, `still`) sagt es; nur die jeweils letzte Wahl rollt zurück.
  - Einheit ohne Übung: Die Auswahl öffnet, sagt „Noch keine Übung in dieser Einheit … Bis dahin steht Neutral.“, alle Kacheln sind gesperrt.
  - Tippflächen: Kacheln mindestens 48 px hoch, „Aus den Übungen vorschlagen“ 44 px; der Knopf in der Kopfzeile ist 24 px hoch, die Tippfläche reicht per `::before` auf 48 px. Druckzustand `active:scale-[0.97]` mit `transition-transform` 150 ms (keine neue Bewegung sonst). Tastatur: Fokus geht beim Öffnen in die Auswahl (auf das Gewählte, sonst das Erste, sonst die Gruppe), Escape schließt und gibt den Fokus an den Knopf zurück, sichtbarer Fokusrahmen.
  - Auf dem Handy rückt die Auswahl nach links, wenn sie rechts aus dem Bild liefe (`useLayoutEffect`, beim Öffnen gemessen).
- **Plan-Editor** `src/app/admin/plans/[planId]/page.tsx`, `src/components/plans/PlanEditor.tsx`: `unit_symbol` in beide `training_days`-Selects; `DayData` bekommt `zeichen` und `vorschlag`; Aufruf `setUnitSymbol(planId, week, weekday, unitNo, wahl)` im Kopf jeder Tageskarte.
- **Vorlagen-Editor** `src/app/admin/templates/[templateId]/page.tsx`, `src/components/templates/TemplateEditor.tsx`: `unit_symbol` in den `template_days`-Select; `TemplateDayData` bekommt `zeichen` und `vorschlag`; Aufruf `setTemplateUnitSymbol(templateId, weekday, unitNo, wahl, week)`. Fremde Vorlage (`editable=false`): nur das Zeichen, keine Auswahl.
- Keine neue Abfrage. Die Regel (`zeichenDerEinheit`) rufen die Seiten, die Komponenten rechnen nichts.
- Nicht angefasst: Blockansicht, Startseite des Athleten, Vorlagenliste, `lib/`, `scripts/`, `*actions*.ts`.

Why:
- **Übungen aus dem Join, nicht aus der Bibliothek:** Der Backend-Bericht schlug vor, den Katalog aus `library` (`exercises select("*")`) zu bauen. Ich habe stattdessen `body_region` in den schon vorhandenen Join `exercises(…)` der Übungsabfrage aufgenommen: dieselbe Abfrage, eine Spalte mehr, und die Zeichenregel sieht genau die Übung, die in der Zeile steht. Die Bibliothek ist ohne Riegel (über 1 000 Übungen wären die übrigen „unbekannt“, Backend-Bericht, Grenze 5); der Join hat das Problem nicht. Eine nicht lesbare Übung (`exercises` = null) geht als `uebung: null` in die Regel, also „unbekannt“, nie Kraft.
- **Nie still neutral (Satz 2):** Beide Seiten lasen die Übungen bisher ohne Fehlerprüfung. Ein Lesefehler oder eine bei 1 000 Zeilen abgeschnittene Antwort sah wie „Einheiten ohne Übungen“ aus, also wie neutrale Zeichen. Jetzt: Fehler oder 1 000 oder mehr Zeilen → `uebungen = null` → Zeichen `null` → kein Bild und keine Auswahl. `unit_symbol` wird ohne `?? null` gelesen, damit eine fehlende Spalte (`undefined`) ebenfalls `null` ergibt und nicht der Vorschlag.
- **Karte ohne Tageszeile** (Einheit 1 ohne Zeile): Neutral als Vorschlag aus der Regel (`zeichenDerEinheit` mit `[]`, einmal als Konstante `EINHEIT_OHNE_TAG`), nicht von Hand; eine feste Konstante, damit der Vergleich mit dem Stand der Seite nicht jedes Mal anders ausfällt.
- **„Vorschlag“ als Wort** neben dem Bild in der Kopfzeile: erkennbar auch im Graustufenbild und im Vorlesen. Die gestrichelte Linie bleibt der leeren Woche vorbehalten.
- **Gesperrte (begonnene) Einheit:** Beide Editoren haben auf der Tageskarte keine Sperre und keinen Hinweis für begonnene Tage (die Sperre greift erst in den Kopier- und Ladeaktionen, `BEGONNEN_BLEIBT`); `setUnitSymbol` lehnt sie ebenfalls nicht ab. Das Zeichen folgt damit der Regel des Editors für `unit_label`, Notiz und Uhrzeit: änderbar. Wenn HG das anders will, ist es eine Entscheidung für Backend und Frontend zusammen.

Visible difference (vorher/nachher):
- **Kopfzeile der Einheit:** vorher nur die Beschriftung („Montag 13“) und der Zähler. Nachher links davon das Zeichen (24 px) und, bei einem Vorschlag, das Wort „Vorschlag“. **Höhe der Kopfzeile: nachher gemessen 24 px** (iPad 1024 und iPhone 393, Plan und Vorlage); die Überschrift allein ist 24 px hoch und war vorher die höchste Zeile, also vorher 24 px (aus den Klassen, nicht eigens gemessen).
- **JS, `next build` gegen den Stand `626484c` (per `git archive`, dasselbe Werkzeug):**

  | Seite | eigen vorher → nachher | First Load JS vorher → nachher |
  |---|---|---|
  | `/admin/plans/[planId]` | 9,73 → 9,85 kB | 111 → 114 kB |
  | `/admin/templates/[templateId]` | 6,5 → 6,62 kB | 107 → 110 kB |

  Die +3 kB sind ein gemeinsamer Brocken (Auswahl, Zeichnungen, die Zeichen-Regel), den beide Seiten laden; „First Load JS shared by all“ bleibt 87,8 kB. Alle anderen Seiten unverändert bis auf Rundung (±0,01 kB).
- **Ladezeit:** keine neue Abfrage, keine neue Runde (`check.mjs ladezeit` grün; die beiden Selects sind um eine Spalte bzw. um `body_region` im Join länger).

Evidence:
- `npx tsc --noEmit`: ohne Ausgabe. `node scripts/check.mjs zeichen`: „GRUEN – tsc und 2 Testskripte“. `node scripts/check.mjs ladezeit`: „GRUEN – tsc und 1 Testskripte“. Zusätzlich `node scripts/check.mjs design` (die Ratsche `test-design.mjs`, keine neue `text-[…px]`-Größe): „GRUEN – tsc und 2 Testskripte“. Alle drei nach der letzten Codeänderung wiederholt.
- `scripts/stack-env.sh npx next build`: Exit 0, Zahlen oben (nach der letzten Änderung gebaut).
- **Eigener Blick** (App auf Port 3107, eigenes Browserprofil, Anmeldung über `scripts/device-sign-in.sh`, Konto `lokal.at`; Server beendet, Tabs geschlossen, Profil gelöscht). Ich habe dabei **gesehen**:
  - Plan-Editor (Demo-Plan „U17 – Kraft & Athletik“, Wochentagsplan, nicht fortlaufend), iPad-Emulation 1024 px, dunkel: Zeichen Neutral + „Vorschlag“ im Kopf der Tageskarte (die Demo-Übungen haben keine `body_region`, daher unbekannte Kraft → Neutral, so wie die Regel es will); Auswahl offen, Namen vollständig lesbar. An den Plänen der Demo-Spieler habe ich nichts gespeichert.
  - Vorlagen-Editor an `ZEICHEN-BLICK` (eine eigene Tagesvorlage, am Ende über die Oberfläche gelöscht, Liste danach wieder „Noch keine Templates“): leere Einheit (Auswahl erklärt, warum nichts wählbar ist, alles gesperrt); Übung „Medizinball-Stoß“ hinzugefügt → Zeichen springt auf „Schnellkraft, Vorschlag“; Sprint gewählt → „Sprint, gewählt“ (kein Wort „Vorschlag“); nach Neuladen steht Sprint noch da; „Aus den Übungen vorschlagen“ → wieder Schnellkraft als Vorschlag.
  - Handy 393 px, dunkel und hell (Theme per `data-theme` umgeschaltet, nicht über das Menü): Auswahl liegt im Bild, beide lesbar. Das Handy-Bild habe ich nur an der Vorlage gesehen, an der Plan-Karte nur die Kopfzeile (kein Überlauf, 24 px).
  - **Scheitern beim Speichern:** Ich habe das Speichern über zwei Tabs scheitern lassen (in Tab B die letzte Übung entfernt, in Tab A mit altem Stand „Mobility“ gewählt): Die Aktion lehnte ab, die Anzeige sprang auf Neutral zurück, unten stand „Nicht gespeichert: Eine Einheit ohne Übungen bekommt kein Zeichen. Erst eine Übung eintragen.“
  - Tastatur: Escape schließt die Auswahl und der Fokus liegt danach wieder auf dem Knopf (ein Fehler, den ich erst beim Blick fand: Bei einer Einheit ohne Übung hatte nichts den Fokus, Escape tat nichts; behoben, erneut gesehen).
- Zwei Fehler, die erst der Blick gezeigt hat, sind behoben und nach der Behebung wieder angesehen: (1) Namen in der Auswahl abgeschnitten („Unterkör…“) → Breite 20 rem, Kachel-Zeichen 24 px; (2) Auswahl lief auf dem Handy rechts aus dem Bild → Messung beim Öffnen und Versatz nach links.
- **Was kein Testskript prüft:** Die Skripte kompilieren kein JSX. Eine Komponente, die `return null` liefert, würde `check.mjs` nicht rot machen. Die Regel dahinter (`lib/plans/zeichen`) ist durch Backend getestet; die Komponenten belegt nur der Blick oben und danach das Device.
- **Was niemand gesehen hat:** iPad **quer** 1180×820 (die Orca-Emulation kennt nur „iPad“ und „iPad Pro“ im Hochformat; ich sah 1024×1366), Android, die Hell-Ansicht der Plan-Karte, das Zeichen im Plan-Editor eines **Einheiten-Plans** (`mode = unit`, lokal gibt es nur Wochentagspläne; im Code läuft derselbe `DayCard`), einen **fortlaufenden** Plan, den Vorlagen-Editor an einer **fremden** Vorlage (Anzeige ohne Auswahl, `editable=false`), ein Warm-up-Template (kein Zeichen), eine Vorlage mit Wochen/Block, Kopieren mit mitgewandertem Zeichen (Device-Schritte 4 bis 6).

Questions raised:
- Frage an den Lead (Konten): beantwortet, Kontendatei und Rahmen wie im Auftrag.
- Zu Device-Schritt 6 („Tag leeren → neutrales Zeichen“): In einem **Wochentagsplan** klappt eine geleerte Karte ohne Notiz zur schmalen Zeile „Ruhetag“ zusammen (bestehendes Verhalten, `isRestDay`), und die trägt kein Zeichen. Das neutrale Zeichen steht dort erst, wenn man „+ Training“ aufklappt. In einem Einheiten-Plan und in der Vorlage bleibt die Karte und zeigt Neutral. Entscheidung Lead: Schritt 6 an einer Vorlage oder einem Einheiten-Plan ansetzen, oder soll auch die Ruhetag-Zeile ein Zeichen tragen? (Ich habe nichts geändert.)
- Entscheidung von mir, bitte bestätigen oder kippen: **Warm-up-Templates** bekommen kein Zeichen (`mitZeichen={template.kind !== "warmup"}`, Seite setzt `null`): Ein Warm-up-Block ist keine Einheit, Hub und Liste zeigen sie nicht.
- Zu `ZeichenWahl` in der Kopfzeile: Links vom Titel steht „[Bild] Vorschlag Montag 13“; das Wort liest sich unmittelbar vor dem Titel leicht als dessen Teil. Ob HG die Stelle (rechts vom Titel, unter dem Bild) anders will, zeigt der Device-Durchgang; kein neuer Entwurf, die Einordnung ist meine.
- Datenschutz: nichts berührt (Zeichen sind Plan- und Vorlagenangaben, keine Gesundheitsdaten); die Demo-Daten sind synthetisch, es wurden keine echten Werte gesehen oder gespeichert.
- Beobachtung außerhalb meines Umfangs: Beide Seiten lesen `training_exercises` bzw. `template_exercises` ohne Zeilenriegel (schon vorher); ich lasse das Zeichen bei 1 000 oder mehr Zeilen weg, die Übungen selbst werden weiter still abgeschnitten (gehört zu den h-Befunden, nicht angefasst). Im Plan-Editor ragt außerdem die Auswahl „Warm-up-Übung…“ auf dem Handy rechts leicht über den Kartenrand (schon vorher, nicht von mir).
- Tracker-Vorschlag (ich schreibe nichts): keiner nötig; die beiden Beobachtungen oben könnten als h-Befund laufen, wenn der Lead es will.

Blockers: none

Blocked tool calls:
- `orca exec --command "set viewport 1180 820"` (iPad quer) → Orca: „exec does not run `set viewport`“ → ich habe die Voreinstellung „iPad Pro“ (1024×1366) und „iPhone 15“ (393) benutzt; 1180×820 bleibt ungesehen (oben).
- `orca set device --name "iPad Pro 11 landscape"` → „Unknown device“ (kein Zugriff verweigert, nur falscher Name) → „iPad Pro“.
- Sonst nichts verweigert. Kein Passwort gelesen oder getippt (nur über `scripts/device-sign-in.sh`; den Benutzernamen `lokal.at` hat der Helfer ausgegeben). `.lokal/konten.json` nicht geöffnet. Keine `.env`-Datei gelesen.

Leftovers:
- Im Worktree (ungeschrieben in git, für den Lead): geändert `src/app/admin/plans/[planId]/page.tsx`, `src/app/admin/templates/[templateId]/page.tsx`, `src/components/plans/PlanEditor.tsx`, `src/components/templates/TemplateEditor.tsx`; neu `src/components/zeichen/ZeichenBild.tsx`, `src/components/zeichen/ZeichenWahl.tsx`. `.next/` ist vom Build erzeugt (nicht von mir zu entfernen). `.lokal/` stammt vom Lead.
- Scratch (nicht gelöscht): `vorher/` (Stand `626484c` per `git archive`, mit Link auf `node_modules` und eigenem `.next`), `vorher.tar`, `plaene.mjs` (nur lesende Abfrage der Plan-Arten über `stack-env.sh`, gab keine Schlüssel aus), dieser Bericht.
- Lokale Datenbank: eine Vorlage (`ZEICHEN-BLICK`, samt Einheit und einer Übung) angelegt und über die Oberfläche wieder gelöscht, Liste danach leer; an den Plänen der Demo-Spieler nichts geändert. Die Demo-Pläne habe ich nur geöffnet; der Plan war nicht fortlaufend, `ensureRollingWeeks` hat nichts angelegt (Woche 6 stand schon).
- Dev-Server auf 3107 beendet (nichts lauscht mehr), Orca-Tabs geschlossen, Profil „zeichen-blick“ gelöscht.

## Backend report — ath-pz7.7 (Pass 2: Befunde F2, F3, F5, F6 aus critical-diff-1)

Did:

**F5 – Reihenfolge bei einem Abbruch.** Regel des Leads umgesetzt: Die Wahl am Ziel geht vor dem Leeren auf `null`, die neue Wahl wird erst geschrieben, wenn die Übungen stehen.
- `src/app/admin/plans/actions.ts`
  - `clearDay`: `unit_symbol: null` jetzt vor dem Löschen der Übungen.
  - `clearDayForRoster`: `schreibeWahlen(…null)` vor der Lösch-Schleife.
  - `applyDayTemplateForRoster`: Vor der Schleife je Athlet setzt ein gesammeltes Update (je 150 Kennungen) alle vorhandenen, nicht gesperrten Zieltage auf `null`, deren Einheit die Vorlage hat. Die Tage kommen aus `gesperrteWochentage(...).tage`, das schon gelesen wurde, also ohne neue Lesung. Neu angelegte Tage haben ohnehin `null`. Am Ende werden nur noch die Wahlen ungleich `null` geschrieben. Den teureren Weg „je Ziel direkt nach den Übungen“ brauchte es also nicht.
  - `kopiereTage`: Das Update von Notiz und Wahl steht jetzt vor dem Leeren, mit `unit_symbol: null`. Die neue Wahl kommt je Ziel direkt nach dessen Übungen, nur wenn sie nicht `null` ist.
- `src/app/admin/templates/actions.ts` `copyTemplateDay`: Notiz zusammen mit `null` vor dem Leeren, die neue Wahl nach Übungen und Alternativen.
- `src/app/admin/blocks/actions.ts`
  - `uebernehmenSchritte`: in drei Phasen umgestellt. Erst werden die Ziele ermittelt (anlegen bzw. finden, „belegt“ prüfen), dann ein `null`-Update je 150, dann die Übungen eingefügt, zuletzt die Wahlen ungleich `null`. Eingebaut ist ein Schutz gegen zwei Quelltage mit gleichem Datum und gleicher Einheit: Vorher zählte der zweite als „belegt“, weil der erste schon eingefügt war. Jetzt prüft `ziele.some(z => z.destId === destId)` das selbst, sonst stünden beide Übungsreihen im selben Ziel.
  - `zieleSchreibenSchritte`: `null` für `writableDayIds` vor dem Leeren. Die neuen Wahlen (nur ungleich `null`) kommen nach den Alternativen und vor „Herkunft der Tage speichern“.
  - `clearCells`: `null` vor dem Löschen.
- **Dieselbe Form, mitbehoben:** `src/lib/plans/applyTemplate.ts` `applyTemplateToDayId` (Vorlage laden, auf Athleten anwenden). Vorher konnte die alte Wahl bei einem gescheiterten Einfügen an einer leeren Einheit stehen bleiben, und bei einem gescheiterten Schreiben der Wahl auf den neuen Übungen. Jetzt `null` vor dem Löschen, die neue Wahl nach dem Einfügen (nur ungleich `null`). Es gibt hier nur ein Ziel, also gilt die Hauptregel des Leads.
- Nicht geändert, aber dieselbe Familie:
  - `copyBlockWeek` (`week-actions.ts`): schreibt die Wahl schon je Ziel direkt nach dessen Übungen, entspricht also der Ausweichregel des Leads für Schleifen. Eine Lücke bleibt: Scheitert das Einfügen nach dem Leeren, steht die alte Wahl an der leeren Einheit.
  - Neue Zeilen mit der Wahl vor den Übungen: `createPlansFromWeekTemplate`, `createPlansFromBlockTemplate`, `savePlanAsBlockTemplate`, `ensureRollingWeeks`. Scheitert das Einfügen, trägt die neue Einheit eine Wahl ohne Übungen. Das ist keine fremde Wahl. `ensureRollingWeeks` liest dazu seine Fehler gar nicht, das war schon vor dieser Aufgabe so.
  - Beides liegt außerhalb der Liste von F5, darum nur hier genannt (Vorschlag: h-Befund).

**F6 – `s.geaendert` statt eigener Zählung.**
- `setUnitSymbol` (`plans/actions.ts`), `setTemplateUnitSymbol` und `setTemplateUnitLabel` (`templates/actions.ts`) rufen jetzt `s.geaendert(antwort, "Zeichen" | "Name der Einheit", "gespeichert" | "zurückgenommen")`.
- Damit führt 0 Zeilen zu: „Zeichen wurde nicht gespeichert: schon weg oder keine Berechtigung. Bitte die Seite neu laden und prüfen.“ Eine fehlende Anzahl führt zu „Ergebnis unbekannt …“. Vorher meldete die Aktion bei fehlender Anzahl Erfolg, das hat die Gegenprobe unten bestätigt.
- `ZEICHEN_KEIN_RECHT` in `src/lib/plans/zeichen.ts` entfernt. Es hat keinen Leser mehr; `grep` in `src`, `scripts`, `ARCHITEKTUR.md` und `docs` war leer.

**F2 – Scan mit Zähnen** (`scripts/test-zeichen-kopierwege.mjs`, Teil A).
- Jedes insert/upsert an `training_exercises`/`template_exercises` wird seiner Funktion zugeordnet. Die Funktion muss als Kopierweg (`KOPIERWEGE`/`KOPIERWEGE_UEBER`, mit Muster) oder in der neuen Liste `UEBUNG_AUSNAHMEN` mit Grund stehen. Dort stehen fünf Ausnahmen: `addExercise`, `addExerciseToDay` (live), `addTemplateExercise`, `insertWarmupIntoTemplateDay`, `warmupSetzen`.
- `KOPIERWEGE_UEBER` braucht jetzt selbst eine Einfügestelle; ohne sie gilt die Liste als veraltet.
- `.from(<kein Literal>)` in **allen** Dateien unter `src/` ist rot, außer in `FROM_VARIABEL` mit Grund. Dort stehen `selectIn.ts` (4 Lesehelfer), `zeichenServer.schreibeWahlen`, `startseiteBetreuerLaden.ladeLetzterTest`, `rpe-actions.setTageswert` und `e1rmNachTausch.loescheEintraegeMitUmzug`. `Array.from`, `Buffer.from` und die typisierten Arrays sind ausgenommen.
- Die Muster prüfen den Rumpf **ohne Kommentare** (`ohneKommentare`: Kommentar-Trivia vor jedem Token wird durch Leerzeichen ersetzt, die Zeilennummern bleiben).
- Mitgefunden: Der Scan las jede `.ts` als TSX. Deshalb fehlte `e1rmNachTausch.ts` ganz in der Fundliste, weil eine `<T>wert`-Umwandlung den Baum zerbricht. Jetzt wird die Art nach der Endung gewählt. Die Fundliste der Tagestabellen ist danach unverändert, siehe `--liste`.
- Neue Selbsttests:
  - Wahl nur im Kommentar, als Zeilen- und als Blockkommentar;
  - m1 der Kritik wörtlich;
  - m1 als Kopierweg eingetragen, aber mit `kopierteWahl(` nur im Kommentar;
  - `.from(t)` neben `Array.from`;
  - Übungs-Ausnahme ohne Einfügestelle.

**F3 – Lesefehler des Katalogs.**
- `loadBlock` (`blocks/actions.ts`) gibt das neue Feld `katalogFehler` zurück. Bei einem Lesefehler (oder ohne Katalog) ist das der feste Satz `ZEICHEN_KATALOG_FEHLT` aus `lib/plans/zeichen.ts`: „Zeichen nicht geladen: Die Übungsliste ließ sich nicht lesen. Bitte die Seite neu laden.“ Er enthält keinen Text der Datenbank. Sonst ist das Feld `null`.
- Typ in `src/lib/blocks/types.ts` (`BlockDetail.katalogFehler`).
- Test in `scripts/test-belegung.mjs` 14b.

**Teil B (Lauf gegen die Attrappe), neu.**
- Die Attrappe kann einen Schreibaufruf scheitern lassen (`scheitert(table, op, werte, nr)`), 0 Zeilen liefern (`leer`) oder ohne Anzahl antworten (`ohneAnzahl`).
- Neu sind 13 Abbruchfälle (F5) und 5 Fälle mit 0 Zeilen bzw. ohne Anzahl (F6). Das Skript prüft jetzt 77 statt 51 Punkte.

**Was nach einem Abbruch am Ziel steht** ([Wahl, Zahl der Übungen]; nachgewiesen mit der Attrappe, nicht gegen die Datenbank):

| Weg | Abbruch | neu | vorher (HEAD) |
|---|---|---|---|
| applyDayTemplateForRoster | Einfügen beim 2. freien Athleten (Cem) | Ben [null,1], Cem [null,0], Anna gesperrt ["lower",1] | Ben ["lower",1] (alte Wahl auf neuen Übungen), Cem ["lower",0] |
| vorlageAnwenden (zieleSchreibenSchritte) | Einfügen | Ben [null,0], Anna ["lower",1] | Ben ["lower",0] |
| vorlageAnwenden | „Herkunft der Tage speichern“ | Ben ["power",1] | Ben ["lower",1] |
| vorlageAnwenden „nur Lücken“ | Einfügen | Ziel unberührt ["lower",1] | gleich |
| adoptPlansIntoBlock (uebernehmenSchritte) | 2. Übertragung | [null,1] und [null,0] | ["upper",1] und ["upper",0] |
| copyDay (kopiereTage) | Einfügen | [null,0] | ["sprint",0] (neue Wahl an leerer Einheit) |
| copyWeekForRoster (kopiereTage) | Einfügen am Dienstag | Mo ["sprint",1], Di [null,0] | gleich (Quelle Di ohne Wahl, unterscheidet nicht) |
| copyTemplateDay | Einfügen | [null,0] | ["power",0] |
| applyTemplateDay (applyTemplateToDayId) | Einfügen | [null,0] | ["lower",0] |
| applyTemplateDay | Schreiben der neuen Wahl | [null,1] | ["lower",1] |
| clearDay | Zurücksetzen der Wahl | ["sprint",1] (nichts geleert) | ["sprint",0] |
| clearDay | Leeren nach dem Zurücksetzen | [null,1] | ["sprint",1] |
| clearDayForRoster | Zurücksetzen | Ben, Cem je ["lower",1] | je ["lower",0] |
| clearCells | Zurücksetzen | ["lower",1] | ["lower",0] |

Why:
- F5: Ein Abbruch hinterlässt jetzt nur „Vorschlag aus den Übungen“ oder die neue Wahl, nie eine fremde. Die Ziele, die unberührt bleiben müssen (gesperrt, „nur Lücken“, fehlende Quelle), stehen in keiner der `null`-Listen; die bestehenden Fälle (3) laufen weiter grün.
- Der Preis bei den Leerwegen: Scheitert das Leeren **nach** dem Zurücksetzen, verliert eine noch volle Einheit ihre Wahl und zeigt den Vorschlag (Zeile „clearDay, Leeren scheitert“). Vorher war es umgekehrt: Die alte Wahl blieb an einer leeren Einheit und tauchte beim nächsten Eintragen auf fremden Übungen wieder auf. Das folgt der Entscheidung des Leads.
- Zusätzliche Aufrufe, aus dem Code abgeleitet (nicht gemessen):
  - applyDayTemplateForRoster, uebernehmenSchritte (je Plan), zieleSchreibenSchritte: je 150 Ziele ein Update mehr. Am Ende werden nur noch die Wahlen ungleich `null` geschrieben.
  - kopiereTage, copyTemplateDay, applyTemplateToDayId: ein Update mehr je Ziel, nur wenn die Quelle eine Wahl hat.
  - Leerwege: gleich viele Aufrufe, nur in anderer Reihenfolge.
  - Die Seitenlader sind nicht betroffen (`check.mjs ladezeit` grün).
- F6: eine Antwort statt zwei. `geaendert` unterscheidet „0 Zeilen“ von „keine Anzahl“; der Nachbau tat das nicht.
- F2: Der Scan folgt jetzt dem Code statt der eigenen Liste. Ein Kopierweg, der das Ziel über einen Helfer holt, wird über seine Einfügestelle gefunden.
- F3: Satz 2, „null und ein Satz dazu“. Den Text der Datenbank bekommt der Trainer nicht zu sehen.

Evidence:
- `npx tsc --noEmit` → keine Ausgabe, Exit 0.
- `node scripts/check.mjs zeichen` → „GRUEN – tsc und 2 Testskripte (10.7 s)“ (letzter Lauf nach der Kopfzeilen-Änderung).
- `node scripts/check.mjs belegung` → „GRUEN – tsc und 1 Testskripte (8.0 s)“.
- `node scripts/check.mjs zugang` → „GRUEN – tsc und 5 Testskripte (7.9 s)“.
- `node scripts/check.mjs ladezeit` → „GRUEN – tsc und 1 Testskripte (6.1 s)“.
- `node scripts/test-zeichen-kopierwege.mjs` → „OK – 77 Pruefungen gruen“. Die Zeilen „Server-Action fehlgeschlagen: … XX000 / 0-zeilen / ohne-anzahl“ auf stderr sind das Protokoll von `guard` in den gewollten Abbruchfällen; Exit 0.
- **Gegenproben (welche Prüfung rot wurde):**
  - **Alter Code (HEAD) mit dem neuen Testskript.** Kopie unter `backend/kopie-alt`: `src` und `scripts` aus dem Worktree, darin die 6 geänderten `src`-Dateien per `git show HEAD:<pfad>` ersetzt, `node_modules` als Link. Ergebnis: „ROT – 21 von 77“.
    - Rot wurde jeder F5-Fall mit Unterscheidungskraft (12 Zeilen, Werte wie in der Spalte „vorher“): applyDayTemplateForRoster, vorlageAnwenden (Einfügen, Herkunft), uebernehmenSchritte, copyDay, copyTemplateDay, applyTemplateToDayId (zwei Fälle), clearDay (zwei Fälle), clearDayForRoster, clearCells.
    - Rot wurden alle 5 F6-Fälle. Darunter „setUnitSymbol ohne Anzahl“: erhalten `[true,false]`, also Erfolg ohne Anzahl, wie die Kritik vermutet hatte.
    - Dazu 4 Selbsttest-Zeilen, weil die gesuchte `kopiereTage`-Zeile im alten Code anders lautet. Das ist kein Beleg.
    - Nicht rot: copyWeekForRoster (Quelle ohne Wahl) und „nur Lücken“. Beide beschreiben nur, was am Ziel steht.
    - Der Scan selbst war am alten Code grün: Auch dort fehlt kein Weg.
  - **m2** (Kopie `backend/kopie-m2`, `s.geaendert` → `s.muss` in `setUnitSymbol`) → „ROT – 3 von 77“: „F6 setUnitSymbol, Update trifft 0 Zeilen → Absage, Wahl unverändert“ (erhalten `{"ok":true,"message":""}`), „F6 setUnitSymbol zurücknehmen, 0 Zeilen → Absage“, „F6 setUnitSymbol ohne Anzahl …“.
    - Einzeln dieselbe Mutation in `setTemplateUnitSymbol` → „ROT – 1 von 77“: „F6 setTemplateUnitSymbol, Update trifft 0 Zeilen …“.
    - In `setTemplateUnitLabel` → „ROT – 1 von 77“: „F6 setTemplateUnitLabel, Update trifft 0 Zeilen …“.
    - Jeweils eine Mutante pro Lauf, die vorige zurückgesetzt.
  - **m1** der Kritik (`m1-anhang.ts.txt` an `kopie-m2/src/app/admin/plans/actions.ts` angehängt, ganzes Skript) → rot an „Scan: jede Schreibstelle steht in einer Liste, jeder Kopierweg trägt die Wahl“ mit „neue Uebungs-Einfuegestelle ohne Eintrag: src/app/admin/plans/actions.ts:2196 kopiereEinheitOhneWahl (training_exercises.insert)“. Die übrigen 8 roten Zeilen sind Selbsttests, die die mutierte Datei als „heil“ nehmen; das ist die Folge, kein eigener Beleg. Zusätzlich steht m1 jetzt im Selbsttest und ist dort grün, also erkannt.
  - **Kommentar-Mutante** (Selbsttest im Skript): Ohne `ohneKommentare` würde „Selbsttest: kopierteWahl( nur im Kommentar → rot“ fehlschlagen. Sie besteht, das heißt, der Scan meldet „Kopierweg ohne Wahl: … kopiereTage“. Ebenso besteht „Selbsttest m1 gelistet, Wahl nur im Kommentar → rot“.
  - **F3, im Worktree, je Mutante ein Lauf von `node scripts/test-belegung.mjs`, danach mit Edit zurückgesetzt:**
    - Die Zeile `katalogFehler = …` außer Kraft gesetzt → „belegung: 361/362“, rot „14b loadBlock: Katalog scheitert → katalogFehler ist der Satz …“, erhalten `[null,null,null,"filled",null]`.
    - `katalogFehler = katalogLesefehler` (Datenbanktext) → dieselbe Prüfung rot, erhalten `["exercises: permission denied for table exercises (Attrappe)",true,…]`.
    - Danach `grep -n katalogLesefehler` → die Zeile steht wieder auf `ZEICHEN_KATALOG_FEHLT`. Der grüne Lauf `check.mjs belegung` oben lief vor den Mutanten; `check.mjs zeichen`, `zugang` und `ladezeit` liefen nach dem Zurücksetzen.
- **Leser und Aufrufer** (`grep`):
  - `ZEICHEN_KEIN_RECHT`: kein Leser mehr.
  - `setUnitSymbol`, `setTemplateUnitSymbol`, `setTemplateUnitLabel`: Signatur unverändert, nur die Absage lautet anders.
  - `katalogFehler`: einziger Erzeuger `loadBlock`. `BlockDetail` wird sonst nirgends gebaut; `tsc` ist grün. Die Seite zeigt das Feld noch nicht, die Blockansicht zeigt heute ja auch kein Zeichen (Kritik, Evidence 0174).
  - `schreibeWahlen`: alle Aufrufer in den Listen des Scans.
- Der Abschnitt Teil A stützt sich auf `node scripts/test-zeichen-kopierwege.mjs --liste` (Fundliste mit `tag`/`uebung`/`from`).

Questions raised:
- Für frontend (nach mir, zusammen mit F4): `BlockDetail.katalogFehler` ist da. Zeigt die Blockansicht einmal Zeichen (ath-pz7.5), gehört der Satz über die Matrix. Heute braucht es keine Anzeige.
- Für docs: In der Zeile für `lib/plans/zeichen` in `ARCHITEKTUR.md` können `ZEICHEN_KATALOG_FEHLT` und der Wegfall von `ZEICHEN_KEIN_RECHT` stehen. Die 0-Zeilen-Absage beantwortet `Schritte.geaendert`.
- Für den Lead, Tracker-Vorschlag (ich schreibe nichts):
  - h-Befund „Wahl vor den Übungen bei neuen Zeilen und in `copyBlockWeek`“. Files: `src/app/admin/templates/actions.ts`, `src/lib/rollingPlan.ts`, `src/app/admin/blocks/week-actions.ts`.
  - Offene Achsen von F2 als h: `.rpc(…)` sieht der Scan weiterhin nicht. Ein Muster deckt nur eine von mehreren Schreibstellen eines Rumpfs. Die Prüfung „14 Kopierwege und 3 Leerwege“ zählt weiter die eigene Liste. Die erste Lücke ist jetzt dadurch eingegrenzt, dass jede Einfügestelle von Übungen eine Zuordnung braucht.
- Gesundheitsdaten: keine berührt.

Blockers: none

Blocked tool calls: none. Kein Aufruf wurde abgewiesen. Ein Lauf von `node <kopie-alt>/scripts/test-belegung.mjs` hing über 300 s ohne Ausgabe, vermutlich an der eingebauten Gegenprobe gegen git: Die Kopie hat kein `.git`. Das Harness hat ihn in den Hintergrund geschoben, ich habe ihn mit TaskStop beendet und die F3-Gegenprobe stattdessen im Worktree gemacht (oben).

Leftovers (im Scratch, nicht gelöscht):
- `backend/kopie-alt/`: Stand HEAD für die 6 `src`-Dateien, neue Testskripte, `supabase/` kopiert, `node_modules` als Link.
- `backend/kopie-m2/`: neuer Stand. `plans/actions.ts` trägt m1 angehängt, die drei Setz-Aktionen sind zurück auf `geaendert`.
- Im Worktree: nur die 8 geänderten Dateien (`git status --short`), keine neuen.

## Frontend report — ath-pz7.7 (Pass 2: F1, F4, F7)

Did:

**F1 · Anzeige gehört zu einer Einheit und fällt weg, sobald der Server geantwortet hat** (`src/components/zeichen/ZeichenWahl.tsx`)
- Neue Pflicht-Prop `einheitKey` (Woche-Wochentag-Einheit). Die exportierte `ZeichenWahl` ist jetzt nur noch ein Mantel, der `ZeichenWahlEinheit` mit `key={einheitKey}` mountet. Der Zustand (Getipptes, offene Auswahl, laufende Speicherungen) beginnt mit jeder Einheit neu; ein Aufrufer kann den Schlüssel nicht vergessen. Eingesetzt in `PlanEditor.tsx` (`${week}-${weekday}-${unitNo}`) und `TemplateEditor.tsx` (`${week}-${weekday}-${unitNo}`). Der Schlüssel ist die Position, nicht `day.id`: Er bleibt gleich, wenn die erste Wahl die Tageszeile erst anlegt.
- `lokal` ist jetzt `{ wert, erwartet, fertig, zeichenBei }` statt `{ basis, wert }`. Der alte Vergleich „Stand wie vor dem Tippen“ ist weg. Das Getippte wird verworfen, wenn alle Speicherungen durch sind **und** die Seite entweder den erwarteten Stand (`stand === erwartet`) oder irgendein neues `zeichen`-Objekt geliefert hat (`useEffect`). In der Zwischenzeit gilt es im Render schon nicht mehr (`lokalGilt`), es gibt keinen Frame mit dem falschen Wert.
- Zwei schnelle Tipps: Die Speicherungen laufen der Reihe nach (`kette`, die zweite wartet auf die Antwort der ersten). Nur die letzte ruft `onChange()`. Eine frühere Antwort liest die Seite nicht neu und bringt keinen alten Stand ins Bild; ohne die Kette hätte die erste Anfrage zuletzt am Server ankommen und gewinnen können.
- Scheitern: Scheitert das letzte Tippen und ein früheres der Folge gelang (`bestaetigt`), zeigt die Anzeige dessen Wert (der gespeicherte Stand) und liest neu. Gelang keins, geht die Anzeige auf den Stand der Seite zurück. Die Meldung („Ergebnis unbekannt. Bitte prüfen.“) kommt von `melde`, unverändert.

Wie jeder geforderte Fall jetzt läuft (und was ich dazu gesehen habe, Plan *Aaron Mayer*, Woche 1–6 haben je Montag/Mittwoch/Freitag gleiche Übungen, alle „Neutral, Vorschlag“ = derselbe Stand `neutral:v`, der F1-Trigger):

| Fall | Behandlung im Code | Beobachtet |
|---|---|---|
| Wochenwechsel | `key` nach Woche: neue Auswahl, kein Getipptes | W1 Montag Sprint (gespeichert, neu geladen) → Reiter 2: Montag „Neutral, Vorschlag der App“; zurück auf 1: „Sprint, gewählt“. Das ist genau der Ablauf, der vorher „Sprint“ in Woche 2 zeigte. Auch während das Speichern noch lief gilt: andere Woche = andere Auswahl. |
| Wahl auf anderem Weg zurückgenommen, Vorschlag gleich | Getipptes ist nach der Antwort weg; es kann nie wieder auftauchen | Tab A: Mittwoch → Conditioning (gespeichert). Tab B (frisch geladen): „Aus den Übungen vorschlagen“. Tab A: Freitag speichern (löst Neulesen aus) → Mittwoch in A: „Neutral, Vorschlag der App“. Vorher: „Conditioning“. |
| Zwei schnelle Tipps | Kette + ein Neulesen | Mittwoch Sprint, 120 ms später Oberkörper: Verlauf der Anzeige Neutral → Sprint → Oberkörper, kein Zurück auf Sprint; Endstand Oberkörper. Zweite Messung (Oberkörper, nach 120 ms Unterkörper, Anfrage 1 dauerte 254 ms): Sprint → Oberkörper → Unterkörper, Endstand Unterkörper, genau ein Neulesen. |
| Speichern scheitert | siehe oben | `fetch` für Server-Aktionen im Seitenkontext gesperrt (`Failed to fetch`). Einzeltipp: Anzeige bleibt auf dem gespeicherten Stand (Oberkörper), Meldung steht. Zwei Tipps, der zweite scheitert: Verlauf Oberkörper → Sprint → Unterkörper (Tipp 2 sofort) → Sprint, also zurück auf den gespeicherten Stand des ersten Tipps, plus Meldung. |

**F4 · Satz über den Karten** (`src/components/zeichen/ZeichenHinweis.tsx` neu; eingebaut in `PlanEditor.tsx` an beiden Rückgabezweigen (Einheiten- und Wochentagsplan) und in `TemplateEditor.tsx`; gespeist in `plans/[planId]/page.tsx` und `templates/[templateId]/page.tsx`)
- Aus der bestehenden `uebungenGelesen`-Prüfung wurde `zeichenProblem: "lesefehler" | "zu_viele" | null` (`uebungenGelesen = zeichenProblem === null` bleibt für die Rechnung). Keine neue Abfrage. Die Grenze steht einmal als `UEBUNGEN_LESEGRENZE = 1000` in `ZeichenHinweis.tsx`, beide Seiten nehmen sie dort.
- Lesefehler: „Zeichen nicht geladen: Die Übungen wurden nicht vollständig gelesen. Bitte die Seite neu laden.“ (Wortlaut aus dem Auftrag).
- 1 000 Zeilen: Neuladen kann nichts ändern, darum ein zweiter Satz ohne Versprechen: „Zeichen nicht geladen: Hier liegen 1 000 oder mehr Übungszeilen, so viele liest die Seite nicht auf einmal. Neu laden hilft nicht.“ Das ist eine bewusste Abweichung vom vorgeschlagenen Wortlaut.
- Warm-up-Vorlage: kein Satz (sie bekommt kein Zeichen).
- Gesehen (die Ursache auf dem Weg dorthin kurz erzwungen, danach zurückgenommen, `grep TEMPORAER src` leer): beide Sätze stehen zwischen Wochenleiste/„Diese Woche fortlaufend übernehmen“ und den Karten, grau 14 px, kein Zeichen-Knopf mehr auf den Karten (Zählung 0).

**F7 · Auszeichnung der geöffneten Auswahl** (`ZeichenWahl.tsx`)
- Knopf: `aria-haspopup="dialog"`, `aria-controls` mit `useId`, nur gesetzt, solange sie offen ist (ein Verweis auf ein nicht vorhandenes Element wäre ungültig). `aria-expanded` wie bisher.
- Auswahl: `role="dialog"` (nicht modal) mit `aria-label`, `id` aus `useId`.
- Schließen beim Fokusverlust: `onBlur` an der Wurzel, schließt **nur**, wenn `relatedTarget` ein Element außerhalb ist. Bei `null` schließt sie nicht: Safari gibt einem angetippten Knopf keinen Fokus, ein Schließen bei `null` würde die Auswahl auf dem iPad vor dem Klick auf ihren eigenen Knopf zumachen. (Das iPad-Verhalten habe ich nicht gesehen, nur aus dem Wissen über Safari geschlossen: ungeprüft.) Fenster verlassen schließt ebenfalls nicht; Escape und die Klickfläche tun es weiterhin.
- Gesehen: `aria-haspopup=dialog`, `aria-controls` = `id` der Auswahl (`:r2:`), Fokus beim Öffnen auf dem gewählten Zeichen. Fokus auf anderen Knopf **in** der Auswahl: bleibt offen; Fokus auf Knopf außerhalb (programmgesteuert, kein echtes Tab): schließt, `aria-expanded=false`, `aria-controls` weg. Escape: schließt, Fokus zurück auf den Knopf.
- **Portal: nicht gebaut.** Gesehen auf der untersten Karte (Freitag, Wochentagsplan) bei 1024×1366 (Zwei-Spalten-Raster, `lg`) und bei 502×1088 (schmal, mit Seitenleiste): Die Auswahl liegt vollständig im Bild, über dem Kartenrest darunter, nichts abgeschnitten, keine klebende Kopfzeile, die untere runde „nach oben“-Taste liegt daneben. Nicht gesehen: 1180×820 quer (die Emulation kennt nur „iPad“/„iPad Pro“, beides hochkant) und der rechte Rand der rechten Spalte. Dort steht die Auswahl links am Knopf (`left-0`), und der vorhandene `versatz` schiebt sie in den Bildschirm; die Klickfläche (`fixed inset-0 z-10`) lag nirgends unter etwas.

Why: F1/F4/F7 aus `critical-diff-1.md`; die Wahl gehört zu einer Einheit (Plan: „Dieselbe Einheit zeigt überall dasselbe Zeichen“), eine Anzeige ohne Satz ist ein stiller Leerwert (Satz 2), ein Versprechen „neu laden“ bei der Abschneidegrenze wäre falsch.

Entscheidung zu `lib/`: Ich habe nichts nach `lib/` gelegt und nicht gefragt. Die Anzeige-Logik ist Zustandsverwaltung an React-Ereignissen (Reihenfolge der Antworten, Neulesen der Seite), keine Domänenregel; ein reiner Teil davon wäre nur „zeigt `lokal` oder `zeichen`“, und ihn zu testen würde den Ablauf nicht prüfen. Die beiden Sätze sind Oberflächentext. Wenn der Lead die Kette als Regel in `lib/` sehen will, sagen.

Evidence:
- `npx tsc --noEmit`: ohne Ausgabe, Exit 0 (nach den Änderungen).
- `node scripts/check.mjs zeichen`: „GRUEN – tsc und 2 Testskripte (4.1 s)“. `ladezeit`: „GRUEN – tsc und 1 Testskripte (3.4 s)“ (nach dem Zurücknehmen der Probe wiederholt). `design`: „GRUEN – tsc und 2 Testskripte (3.6 s)“ (wiederholt).
- `scripts/stack-env.sh npx next build`: Exit 0, „Compiled successfully“, 72/72 Seiten. `/admin/plans/[planId]` 9.89 kB / First Load 115 kB, `/admin/templates/[templateId]` 6.68 kB / 111 kB. Einen Vorher-Wert für den Vergleich habe ich nicht gemessen.
- Eigener Blick Port 3107, Konto `athletic_trainer`, Plan *Aaron Mayer*; Messungen oben. Alle Mess-Skripte waren Eval-Läufe im Seitenkontext (Klicks per `.click()`, Anzeige alle 10–30 ms gelesen), kein echtes Antippen und keine Tabulatortaste: **das ist nicht die Evidenz des device-Durchgangs.**
- Geänderte Zeichen: Montag W1 Sprint, Mittwoch W1 Conditioning/Oberkörper/Unterkörper, Freitag W1 Mobility/Unterkörper, in Tab A und B. Am Ende alle Einheiten der Wochen 1–6 auf „Aus den Übungen vorschlagen“; nach `location.reload()` alle 18 Karten „Neutral, Vorschlag der App“ (gelesen, nicht nur die UI-Anzeige).
- Server gestoppt (Task beendet), beide Browser-Tabs geschlossen, Port 3107 frei (der eine Treffer von `lsof` war Orcas eigener Netzwerkdienst). `git status`: nur meine fünf Dateien geändert, eine neu (`ZeichenHinweis.tsx`); nichts committet.

**Blockvorlage mit zwei Wochen (nach Freigabe des Leads nachgeholt).** Die lokale Datenbank hatte keine Vorlage. Auf Anweisung des Leads aus dem Plan *Aaron Mayer* über „Als Block-Template speichern“ eine Vorlage „Probe Zeichen“ angelegt (6 Wochen, Montag/Mittwoch/Freitag je Woche mit Übungen, alle „Neutral, Vorschlag“ = gleicher Stand), den Gang gemacht, danach **genau diese Vorlage über die Oberfläche („Löschen“, Rückfrage bestätigt) wieder gelöscht**.
- Woche 1 Montag → Sprint (gespeichert, neu gelesen); Reiter 2: Montag „Neutral, Vorschlag der App“, auch nach 3 s; zurück auf 1: „Sprint, gewählt“.
- Woche 1 Mittwoch → Mobility und nur 30 ms später Reiter 2: Woche 2 Mittwoch „Neutral, Vorschlag der App“ (direkt danach und nach 3,5 s); zurück auf 1: „Mobility, gewählt“. Das ist die Wahl-Dann-sofort-Wochenwechsel-Reihenfolge.
- Satz F4 im Vorlagen-Editor (Ursache kurz erzwungen, wieder zurückgenommen, `grep TEMPORAER src` leer): „Zeichen nicht geladen: Die Übungen wurden nicht vollständig gelesen. Bitte die Seite neu laden.“; auf den drei Karten mit Übungen kein Zeichen-Knopf, die vier Einheiten ohne Tageszeile zeigen weiter Neutral (Einheit ohne Zeile = ohne Übung, richtig).
- **Aufräumen:** Nach dem Löschen steht auf dem Reiter „Vorlagen“ wieder „Alle 0 – Noch keine Templates erstellt.“ Die Liste ist wieder leer. Server (Task beendet) und Tab geschlossen. Die Wahl in der Vorlage verschwand mit ihr; am Plan *Aaron Mayer* habe ich in diesem Durchgang nichts verändert (Zeichen weiter alle auf Vorschlag).

Nicht gesehen / offen:
- Einheiten-Plan (`mode = unit`): nicht durchgegangen (der Demo-Plan ist ein Wochentagsplan).
- 1180×820 quer, echtes VoiceOver, echte Tabulatortaste (device).

Beobachtet, nicht angefasst (Umfang):
1. **Auswahl, Beschriftung bricht.** Im Zwei-Spalten-Raster steht bei gewähltem „Unterkörper“ das Wort „Unterkörp/er“ in zwei Zeilen (Zelle: Bild + Text + Häkchen in ~73 px Textbreite, `break-words`). Ein Vorschlag, ohne Messung: Breite `w-80` → ca. `w-[22.5rem]`. Das ist Gestaltung, also `varianten`/HG; als Befund führen.
2. **Wochentagsplan, `DayCard` behält bei Wochenwechsel andere Felder.** Die Karte hat den Schlüssel nur nach Wochentag und Einheit; `note`, `startZeit`, `unitName` stehen in `useState(day?.… ?? "")` und werden beim Wochenwechsel nicht neu aus `day` gelesen. Ich habe nicht nachgesehen, ob das in der Oberfläche auffällt (kein Blick auf die Notiz), nur gelesen (`PlanEditor.tsx:663-667`). Wenn es zutrifft: dieselbe Familie wie F1, Befund für frontend; Lösung wäre `key` mit der Woche an `DayCard`, was mehr als nur die Zeichen berührt.
3. **Die 1 000-Zeilen-Grenze an den Editoren.** `training_exercises`/`template_exercises` werden mit `.in()` ohne `selectAll` gelesen; bei ≥ 1 000 Zeilen schneidet PostgREST die **Übungen selbst** (Kontext: critical F4 „war schon vorher so“). Mein Satz sagt das nicht, weil ich nicht prüfen kann, ob die Obergrenze der lokalen/echten Datenbank 1 000 ist (`tex.length < 1000` ist die Konvention der Seite). Gehört backend/storage (`selectIn`/`selectAll`).

Questions raised: Blockvorlage mit zwei Wochen fehlte in der lokalen Datenbank; darf ich eine aus dem Plan anlegen? → Ja, „Probe Zeichen“, danach über die Oberfläche löschen und festhalten, dass die Liste leer ist (erledigt, siehe oben).

Blockers: none.

Blocked tool calls:
- `orca set offline --state on` (Orca, nicht gesperrt): Die Seite navigierte beim Neulesen im Offline-Modus weg, die Messung brach ab (`Inspected target navigated or closed`). Nicht umgangen mit einem Skript; stattdessen `window.fetch` im Seitenkontext für Server-Aktionen kurz gesperrt und danach zurückgesetzt. Sonst: keine Aufrufe von Hooks oder Berechtigungen verweigert.
- Verfahrenshinweis: Ein Befehl mit Heredoc (`python3 - <<EOF`) zum Ändern des Kommentarkopfs in `ZeichenWahl.tsx` lief durch, widerspricht aber der Regel „ein einfacher Befehl je Aufruf“ des Session-Hooks; danach nur noch Edit-Werkzeug.

## Documentation report — ath-pz7.7 (Durchgang 1)

Did:
- `docs/grosses-update.md`: 0173 und 0174 aus den Teilen von storage eingetragen. Einleitung (35 statt 33 Migrationen, „Die 34“ statt „Die 32“, Reihenfolge, Probe-Absatz), Übersicht 2.1 (zwei neue Zeilen; Spalten „Wann“ und „Rückweg“ von 0163 und 0162 angepasst), Schritt 1 (Zeile 0163 mit beiden Rümpfen, Zeilen 0173 und 0174, „41 Zeilen, 9 true, 32 false“, „29 statt 27“, Absatz zu 0163/0173/0174, Schlusszeile „alle 41“), Schritt 2 („siebzehn“, Haken 0173 vor 0162, zwei Strukturzeilen, „22 Zeilen“ in Prüfung und Rückfall-Absatz), Schritt 4 (Überschrift, Reihenfolge, Haken 0174, Satz zum erneuten 0157), 2.6 (Satz zu den Rückwegen ohne bestimmten Code, „Die Rückwege 0162 und 0173 brauchen den alten Code“, „Siebzehn Paare“, „zwölf Paare“, drei neue Paare, zwei Tabellenzeilen), Abschnitte „0173“ und „0174“ mit Abfragen A bis C und Rückweg, ein Satz im Abschnitt „0163“. Die Nummern 0171, 0172 und 0175 sind nicht angefasst.
- `ARCHITEKTUR.md` (Abschnitt „Trainingsblock und Vorlagen“, nach der Zeile zu `copyDayExercises`): sechs Zeilen. Welches Zeichen zeigt eine Einheit und welche Art hat eine Übung (`lib/plans/zeichen`); wer schreibt die Wahl (`setUnitSymbol`, `setTemplateUnitSymbol`, `darfVorlageSchreiben`, `Schritte.geaendert`); was wird beim Kopieren und Leeren daraus (`kopierteWahl`, `schreibeWahlen`, `nachWahl`, Scan `test-zeichen-kopierwege.mjs`, Reihenfolge bei Abbruch); Zeichen laden (`lib/plans/zeichenServer`); Blockansicht (`loadBlock`, `MatrixCell.zeichen`, `BlockDetail.katalogFehler`); `lib/week.planwochenZwischen`. Die Komponenten stehen in der ersten Zeile. Es steht dort ausdrücklich, dass nur Plan- und Vorlagen-Editor das Zeichen zeigen.
- `docs/aenderungen.md`: eine Zeile (`task/ath-pz7.7-zeichen-je-einheit`, 30.12.), mit der Lücke „Gerät: folgt“.
- `docs/fehlerarchiv.md`: zwei Zeilen am Ende: Scan der Kopierwege ohne Zähne (Muster „Prüfwerkzeug ohne Zähne“) und Setz-Aktionen mit eigener Zeilenzählung neben `Schritte.geaendert` (Muster „Zweite Antwort auf dieselbe Frage“). Beide Vorfälle sind aus `critical-diff-1.md` (F2, F6) und dem Backend-Bericht Durchgang 2 gelesen.

Why:
- Fahrplan: Die Teile von storage (`fahrplan-teile.md`) waren gegen eine Kopie des Fahrplans grün; ich habe sie an die Stellen gesetzt, die der Brief nennt. Der Absatz zu Zeile 0163 stand bei storage als „ersetzt“: Er steht in Schritt 1 einmal (dort geändert), nicht doppelt.
- ARCHITEKTUR: Wörter aus dem Code (`git grep` für `zeichenDerEinheit`, `artDerUebung`, `kopierteWahl`, `schreibeWahlen`, `nachWahl`, `ladeZeichenDesPlans`, `ladeZeichenDerPlantage`, `ladeZeichenDerVorlagen`, `ladeUebungsKatalog`, `planwochenZwischen`, `darfVorlageSchreiben`, `ZEICHEN_KATALOG_FEHLT`, `UEBUNGEN_LESEGRENZE`, `setUnitSymbol`, `setTemplateUnitSymbol`, `Schritte.geaendert`: alle da). `ZEICHEN_KEIN_RECHT` gibt es nicht mehr und steht nirgends. `ladeZeichenDesPlans`, `ladeZeichenDerPlantage` und `ladeZeichenDerVorlagen` haben noch keinen Aufrufer (nur `ladeUebungsKatalog` in `loadBlock`); die Zeile sagt es.
- Fehlerarchiv: beide Vorfälle sind in keiner vorhandenen Zeile erfasst.

Checks:
- `node scripts/check.mjs migrations`: GRUEN (davor rot an 0173 und 0174, laut storage).
- `node scripts/check.mjs belege`: GRUEN.
- Zahlen: 35 = 0133–0174 (42 Nummern) minus sieben von `main`; 22 Strukturzeilen und 41 Schritt-1-Zeilen aus der Datei gezählt (22 per `awk`; die 41 aus dem Teil von storage und der Arithmetik 39 + 2, nicht eigens aus der Datei gezählt); 29 = 41 − 12; 17 = 13 + 4; 12 = 8 + 4. 11 659, 77 und 1 299 stammen aus den Berichten von backend und storage, nicht neu gelaufen.

Left for the lead:
- `docs/aenderungen.md`, Zeile ath-pz7.7: **„Gerät: folgt“** nach dem Gerätedurchgang ausfüllen (Port 3107, Schritte 1 bis 6, Schritt 6 an der Vorlage). Wenn die zweite Prüfrunde etwas ändert, die Zeile und die Zeilen in `ARCHITEKTUR.md` nachziehen.
- Die Zeile nennt „Lokal grün“ nur mit den Zahlen aus den Berichten; wenn der Lead vor dem Merge neu läuft, die Zahlen angleichen.

Skill `design-system` (nicht meiner; Vorschlag, in Worten aus Plan und Frontend-Bericht, nichts davon gemessen von mir):
- „**Zeichen je Einheit** (ath-pz7.7): sieben Zeichen für die Art der Einheit (Unterkörper, Oberkörper, Ganzkörper, Schnellkraft, Sprint, Conditioning, Mobility) und **Neutral**. Neutral ist ein Kreis mit **durchgezogener** Linie bedeutet: nicht eindeutig oder keine Übung; der **gestrichelte** Kreis bleibt für ‚leere Woche‘ (HG 30.12.2026). Zeichen tragen Farbe nur über `currentColor`, nie eine eigene Farbe.“
- „Ein **Vorschlag** der App und eine **Wahl** des Trainers sehen im Bild gleich aus; erkennbar sind sie am **Wort ‚Vorschlag‘** neben dem Zeichen (nicht nur an Farbe) und im Vorlesen („…, Vorschlag der App“). Gewählt: Rahmen, Haken und `aria-pressed` an der Kachel.“
- „Zwei Größen: **klein** (24 px in der Kopfzeile der Einheit, Tippfläche per `::before` auf 48 px) und **groß** (Körperfigur, hervorgehobene Teile, 22 % Deckkraft für den Rest). Auswahl: Kacheln mindestens 48 px hoch, ‚Aus den Übungen vorschlagen‘ 44 px; Escape schließt und gibt den Fokus zurück.“
- „Fehlen die Daten, wird **kein** Zeichen gezeichnet und ein Satz sagt warum (Satz 2); nie Neutral als Ersatz.“
- „Mobility und Ganzkörper je Übung gibt es bis ath-pz7.11 nicht: Mobility nur von Hand, Ganzkörper aus der Mischung (HG 30.12.2026).“

Task summary (draft for HG):
- Jede Einheit in Plan und Vorlage hat jetzt ein Zeichen. Die App schlägt es aus den Übungen vor („Vorschlag“ steht dabei), du kannst ein anderes der sieben oder Neutral wählen und mit „Aus den Übungen vorschlagen“ zurückgehen. Ist der Vorschlag nicht eindeutig, steht Neutral.
- Die Wahl wandert bei jedem Kopieren mit (14 Wege); ohne Wahl wird auch das Ziel wieder auf „Vorschlag“ gesetzt, Leeren löscht sie; gesperrte Ziele bleiben unverändert.
- Zu sehen nur im Plan-Editor und im Vorlagen-Editor (iPad quer, Desktop; Athletiktrainer). Blockansicht, Vorlagenliste und Startseite des Athleten kommen später.
- Zwei Migrationen: 0173 **vor** dem Code (zwei leere Spalten), 0174 **nach** dem Code direkt nach 0163 (Blockansicht liefert Wahl und Übungen). Zählabfragen und Rückwege stehen im Fahrplan; der Rückweg 0173 löscht jede Wahl.
- Lokal grün (Berichte): `check.mjs zeichen`, `angriffe.mjs` 1 299 Proben, `next build`. Gerät: folgt. Kein GitHub-Lauf bis Januar 2027.
- Offen: ath-xrmd (Wahl vor den Übungen bei neuen Zeilen und in `copyBlockWeek`, `.rpc` im Scan), ath-6m0u (Tageskarte behält beim Wochenwechsel Notiz, Uhrzeit, Namen; Klasse a), ath-f8ie (Editoren lesen ab 1 000 Übungszeilen abgeschnitten; Klasse a).

Questions raised:
- Fahrplan, Einleitung: „Die 32 kommen nicht in Nummernfolge an“ stand neben „33 Migrationen“. Ich habe es als „alle außer 0133“ gedeutet und auf **34** gesetzt (35 − 0133). Nicht anhand der Liste nachgezählt; wenn die Deutung falsch ist, die Zahl streichen.
- Der Rückweg 0162 meldet nach 0174 weiter „Erst Rueckweg 0163“ (storage); richtig wäre „erst 0174, dann 0163“. Im Fahrplan steht der richtige Weg. Ob die Meldung geändert wird, ist ein Befund (h), nicht meiner.
- `budget.json` nennt für `/admin/blocks/[blockId]` weiter 25 Abfragen, der Code hat 26 (Backend-Frage), die Ratsche prüft die Abfragenzahl nicht. Ich habe die Datei nicht angefasst (nicht meine).
- Zwei Beschriftungen aus den Berichten sind noch offen und stehen nicht in den Dokumenten: der Satz „Vorschlag“ vor dem Titel in der Kopfzeile (Frontend, Frage ans Gerät) und die Warm-up-Vorlagen ohne Zeichen (Entscheidung des Leads, Frontend bat um Bestätigung). Ich habe die Warm-up-Entscheidung als Tatsache in `aenderungen.md` und `design-system`-Vorschlag verwendet, weil sie im Code steht (`mitZeichen={template.kind !== "warmup"}`).
- Die Plan-Zeile „Block-Ansicht, Vorlagenliste, Startseite“ habe ich nirgends als gebaut beschrieben (Punkt 4 im Brief).
- Keine Gesundheitsdaten berührt.

Blocked tool calls: none

## Critical review — ath-pz7.7
Reviewing: diff 74de093..bf53287 (d452643 backend, bf53287 frontend), depth standard, round 2
Verdict: pass (kein Befund der Klasse a; drei h)

Findings:

  - N1 · `scripts/test-zeichen-kopierwege.mjs:110-118, 150-162` (Scan Teil A) — Problem: Ein Abfrage-Builder in einer Variablen ist für den Scan unsichtbar. `kette(n)` steigt nur über die Elternkette von `.from(…)` auf. Bei `const u = supabase.from("training_exercises"); await u.insert(…)` hat `.from` keine Kette, und die Einfügestelle fehlt in `uebungStellen`. Ebenso unsichtbar bleibt ein dritter Aufrufer von `copyDayExercises(…, wahl)`, der `null` übergibt: Die Wahl ist dort ein Parameter, und der Aufrufer hat selbst keine Einfügestelle. · Trigger: Mutation m3 (unten): ein neuer Kopierweg `kopiereEinheitUeberVariable` holt das Ziel über `getOrCreateDay` und fügt über eine Builder-Variable ein, ohne Wahl. Ergebnis „OK – 77 Pruefungen gruen“, und `--liste` nennt die Funktion nicht. · Fix: In `schreibstellen` auch `.from("<Übungs- oder Tagestabelle>")` ohne Schreibkette melden, wenn das Ergebnis einer Variablen zugewiesen wird (oder jede `.from(<Tabelle>)` ohne Kette in einer Liste verlangen), dazu m3 als Selbsttest. Aufrufer von `copyDayExercises` aufzählen und ihre Zahl prüfen. · Owner: backend · Class: h — heute schreibt kein Weg so (die `--liste` der Kopie zeigt alle Einfügestellen mit Kette); wird b, falls der Plan von ath-pz7.5 einen neuen Kopierweg bringt. · In diff: yes

  - N2 · `src/app/admin/plans/actions.ts:1918-1923` (`kopiereTage`) — Problem: Durch die Umstellung steht die Notiz der Quelle jetzt VOR dem Leeren am Ziel (vorher danach). Scheitert „Zieltag leeren“, trägt das Ziel seine alten Übungen und die Notiz der Quelle. Die Meldung sagt das ehrlich („Teilweise gespeichert: Notiz des Zieltages schreiben. Nicht: Zieltag leeren“). Es ist trotzdem ein neuer Mischzustand. `copyTemplateDay` schrieb die Notiz schon vorher vor dem Leeren, dort ist nichts neu. · Trigger: Datenbankfehler beim Löschen in „Tag kopieren“ oder „Woche kopieren“. · Fix: Im ersten Update nur `unit_symbol: null` setzen und die Notiz mit der neuen Wahl nach den Übungen schreiben. Oder es so lassen und den Mischzustand im Kommentar nennen. · Owner: backend · Class: h — tritt nur nach einem Datenbankfehler auf, die Meldung stimmt, und keine Wahl ist falsch. · In diff: yes

  - N3 · `src/app/admin/blocks/actions.ts:1079-1082` (`uebernehmenSchritte`) — Problem: Den Schutz „zwei Quelltage mit gleichem Datum und gleicher Einheit“ erreicht kein Lauf. Die Quelle ist ein einziger Plan, und `uq_training_days_plan_date_unit` (0102:41-43, `(plan_id, date, coalesce(unit_no,1)) where date is not null`) verbietet genau diese zwei Zeilen. Der Kommentar beschreibt einen Fall, den das Schema ausschließt. Ein Test dafür fehlt, aber er wäre auch nur gegen die Attrappe möglich. · Trigger: keiner im heutigen Schema. · Fix: Im Kommentar den Index nennen („vom Schema ausgeschlossen, Schutz für den Fall ohne 0102“). Die Bedingung kann stehen bleiben. · Owner: backend · Class: h — Wortlaut, nichts erreichbar. · In diff: yes

Class closed:
- F1 (Anzeige der Auswahl): **closed**.
- F2 (Scan): **nicht geschlossen**. Offen sind diese Achsen:
  1. `.rpc(…)`, bereits ath-xrmd;
  2. ein Builder in einer Variablen und die Wahl als Parameter eines Helfers (N1);
  3. ein Muster deckt nur eine von mehreren Schreibstellen eines Rumpfs. Seit diesem Pass erfüllt auch der neue `schreibeWahlen(…null…)`-Aufruf das Muster `WAHL`. Mutation m4 zeigt, dass Teil B diese Lücke für die gelisteten Wege fängt;
  4. „14 Kopierwege und 3 Leerwege“ zählt weiter die eigene Liste.
  Geschlossen ist die Achse aus Runde 1 (Kopierweg über einen Helfer mit Einfügestelle, m1), ebenso Kommentare im Muster und `.from(<Variable>)`.
- F6 (Zählung der Setz-Aktionen): **closed** (die Gegenproben m2 von backend wurden je genau an der erwarteten Prüfung rot).

Evidence:
- **F1, `ZeichenWahl.tsx` ganz gelesen.**
  - Wochenwechsel: `key={einheitKey}` (`:110`), in beiden Editoren `${week}-${weekday}-${unitNo}` (`PlanEditor.tsx:796`, `TemplateEditor.tsx:865`). Die Woche ist Komponentenzustand (`PlanEditor.tsx:98`, `TemplateEditor.tsx:456`), keine Navigation.
  - Gleicher Stand kommt zurück: `lokal` wird nach dem letzten Speichern verworfen (`:149-151`). Danach holt ihn kein späterer gleicher Stand zurück, weil er nicht mehr existiert.
  - Die Seite antwortet vor oder nach dem Speichern: `zeichen` kommt vom Server (`page.tsx`) und ist zwischen zwei Lieferungen dasselbe Objekt. Der Client baut es nicht neu, `grep zeichen` in beiden Editoren findet nur die Weitergabe. Jede Lieferung nach `fertig` beendet das Getippte (`:143`). Ob eine Lieferung vor dem Schreiben gestartet sein und nach der Antwort ankommen kann, habe ich in Next 14.2.35 nachgelesen (`node_modules/next/dist/shared/lib/router/action-queue.js:111-143`): Server-Aktionen und `router.refresh` laufen in einer Warteschlange, eins nach dem anderen. Ein vor der Aktion eingereihtes Neulesen endet vor ihr, ein späteres liest den geschriebenen Stand.
  - Abbau während eines Speicherns: Das alte Exemplar ruft noch `onChange`, `setLokal` am abgebauten Exemplar tut nichts, und das neue zeigt den Stand der Seite.
  - Eine Speicherung, die nie antwortet: Next löst eine Aktion nicht auf, die eine Navigation verworfen hat (`action-queue.js:60-63`, `:121-135`). Das passiert nur beim Verlassen der Seite, also mit Abbau, und danach folgt ein Neulesen (`needsRefresh`). Eine hängende Aktion blockiert ohnehin die ganze Warteschlange von Next; die eigene `kette` sperrt nichts zusätzlich. Bis zur Zeitgrenze des Servers steht das Getippte, das ist die gewollte optimistische Anzeige. `melde` wirft nur Next-Steuerfluss weiter (`useActionResult.ts:144-161`), sonst liefert es `ok:false`.
  - Kein Weg zeigt dauerhaft eine nicht gespeicherte Wahl.
- **F5, je Weg die `null`-Menge gegen die Menge verglichen, die geleert bzw. beschrieben wird:**
  - `applyDayTemplateForRoster` (`:1614-1620` gegen die Schleife `:1622-1655`): freie Wochentage × Einheiten der Vorlage. Das ist genau die Menge, die die Schleife leert. `tage` kommt aus `tageDerPlaene`, also alle Tage, nicht nur belegte (`belegung.ts:760`).
  - `zieleSchreibenSchritte`: `writableDayIds` für `null` und Löschen; „nur Lücken“ und gesperrte stehen nicht in `writable` (`:2264-2269`).
  - `uebernehmenSchritte`: nur Ziele mit 0 Übungen; belegte und Ziele außerhalb des Blocks bleiben unberührt.
  - `kopiereTage`: fehlende Quelle und Sperre mit `continue` vor jedem Schreiben (`:1902-1909`).
  - `copyTemplateDay`: fehlende Quelle mit `return` vor `schreibAktion` (`:516`).
  - `applyTemplateToDayId`: `null` erst nach allen Lesungen, unmittelbar vor dem Löschen.
  - Leerwege: `null` und Löschen auf derselben Menge.
  - Kein Ziel, das unberührt bleiben muss, verliert seine Wahl. Den Preis bei den Leerwegen (eine volle Einheit verliert die Wahl, wenn das Löschen danach scheitert) hat backend benannt; er folgt der Entscheidung des Leads.
  - Dritte Phase in `uebernehmenSchritte`: `ziele` hat eindeutige `destId`s, also kein Ziel mit zwei Wahlen (N3).
- **F2:**
  - Mutation **m4** (Kopie, letzter `schreibeWahlen` in `uebernehmenSchritte` entfernt) → „ROT – 1 von 77“, und zwar genau an „FAIL uebernehmenSchritte: übertragene Einheit trägt die Wahl, erwartet [true,"full"] erhalten [true,null]“. Teil A blieb grün. Danach mit Edit zurückgesetzt.
  - Mutation **m3** (Kopie, `kopiereEinheitUeberVariable` am Ende von `plans/actions.ts`, `grep -c` → 1) → „OK – 77 Pruefungen gruen“; `--liste` der Kopie ohne die Funktion.
- **F3:**
  - `loadBlock` setzt `katalogFehler = ZEICHEN_KATALOG_FEHLT` bei Fehler oder fehlendem Katalog (`blocks/actions.ts:363`), sonst `null`.
  - 14b in `test-belegung` prüft Satz, kein Datenbanktext, `zeichen` null, Zelle bleibt „filled“. Die beiden Gegenproben hat backend gemacht.
  - Der Wortlaut stimmt. Die Blockansicht zeigt das Feld noch nicht; das gehört zu ath-pz7.5 (backend, Questions raised).
- **F4:**
  - Beide Sätze nur bei `zeichenProblem`, gespeist aus derselben Lesung (`page.tsx`); die Warm-up-Vorlage bekommt keinen.
  - `dayIds` sind alle Tage des Plans bzw. der Vorlage (`page.tsx:177`, `:119`), „Hier liegen 1 000 oder mehr Übungszeilen“ stimmt also. Bei genau 1 000 Zeilen ist „so viele liest die Seite nicht auf einmal“ streng genommen zu viel gesagt. Die Seite kann den Fall nicht unterscheiden; kein Befund.
  - **Closed.**
- **F6:** Alle drei Aktionen rufen `s.geaendert`. `ZEICHEN_KEIN_RECHT` hat keinen Leser mehr (`grep`). Die Wortlaute „Zeichen wurde nicht gespeichert/zurückgenommen …“ stimmen. **Closed.**
- **F7:**
  - `aria-haspopup="dialog"` und `aria-controls` nur bei offener Auswahl, `role="dialog"` mit `id`.
  - `onBlur` schließt nur, wenn der Fokus auf ein Element außerhalb geht. Die feste Klickfläche ist nicht fokussierbar und liegt in der Wurzel.
  - Das Portal ist nicht gebaut, sichtbar geprüft bei 1024×1366 und 502×1088. 1180×820 quer, die rechte Spalte und echtes VoiceOver bleiben für device.
  - Der Satz „Safari gibt einem angetippten Knopf keinen Fokus“ ist im Bericht als ungeprüft gekennzeichnet. Code: **closed**; das Gerät steht aus.
- `node scripts/check.mjs zeichen` → „GRUEN – tsc und 2 Testskripte (25.0 s)“; `node scripts/check.mjs belegung` → „GRUEN – tsc und 1 Testskripte (8.0 s)“.
- **Projekt unberührt:** `git diff --exit-code` → keine Ausgabe, Exit 0; `git status --untracked-files=all` → „On branch review/ath-pz7.7-diff-r2 / nothing to commit, working tree clean“.
- Die Berichte backend-2 und frontend-2 tragen `Blocked tool calls:`; die „Blockers: none“ halten. Gesundheitsdaten: keine berührt.

Nur der device-Durchgang kann zeigen: F1 am Gerät (Wochenwechsel, zwei schnelle Tipps, Einheiten-Plan `mode = unit`, nicht gesehen); F7 bei 1180×820, rechte Spalte, VoiceOver und echte Tabulatortaste; die Sätze aus F4 sieht man nur mit erzwungener Ursache.

Not checked: `copyBlockWeek` und die neuen Zeilen (ath-xrmd); `DayCard` mit Notiz, Uhrzeit und Name sowie die Editoren ohne `selectAll` (legt der Lead an); Teil B der Attrappe Fall für Fall im Wortlaut (nur die Tabelle von backend und m4); `applyTemplateToPlan` und die Aufrufer von `applyTemplateToDayId` über das Weiterwerfen hinaus; `test-migrations` (laut Brief rot bis zum docs-Durchgang); Ladezeit (keine Seite und kein Lader in diesem Diff berührt, außer `loadBlock` ohne neue Abfrage).

Blocked tool calls: none. Die einzelnen `Edit`-Versuche an der Kopie mit nicht eindeutigem Text hat das Werkzeug abgelehnt (keine Sperre). Danach habe ich mit mehr Kontext wiederholt.

Leftovers (Scratch, nicht gelöscht): `kopie/` (rsync des Worktrees ohne `node_modules`, `.git`, `.next`, `.lokal`; `node_modules` als Link auf den Worktree). Darin trägt `src/app/admin/plans/actions.ts` die Mutante m3; `blocks/actions.ts` ist auf den Stand des Projekts zurückgesetzt. Im Projekt nichts.

Tracker-Vorschlag (ich schreibe nichts): N1 an ath-xrmd anhängen oder als eigener h-Befund (`group:` wie F2), Files `scripts/test-zeichen-kopierwege.mjs`, Size S. N2 und N3 sind Kleinigkeiten im Diff, fixierbar in einem kleinen Durchgang ohne neue Runde, sonst h mit Files `src/app/admin/plans/actions.ts` bzw. `src/app/admin/blocks/actions.ts`.

## Frontend report — ath-pz7.7 (Durchgang 3: Einarbeitung von ath-6m0u)

Did:

**1. Die Karte gehört zu einer Einheit einer Woche** (`src/components/plans/PlanEditor.tsx`, `src/components/templates/TemplateEditor.tsx`)
- Wochentagsplan: `DayCard` bekommt `key={`${week}-${c.unitNo}`}` (vorher `c.unitNo`).
- Vorlagen-Editor: `TemplateDayCard` bekommt `key={`${activeWeek}-${c.unitNo}`}` (vorher `c.unitNo`). Die Warm-up-, Tag- und Wochen-Vorlage haben immer `activeWeek = 1`, dort ändert sich nichts. Der Wechsel wirkt nur beim Block.
- Einheiten-Plan (`mode = unit`): nicht geändert. Dort steht die Karte schon in `<div key={d.id}>`, und `d.id` ist je Woche eine andere Zeile. Die Karte beginnt beim Wochenwechsel also schon heute neu; der Fehler besteht nur im Wochentagsplan. Das ist im Code gelesen, nicht am Bildschirm gesehen.
- Weitere Stelle, die dieselbe Karte einbindet: keine. `DayCard` und `TemplateDayCard` sind nicht exportiert und werden je nur im eigenen Editor benutzt (`grep -rl DayCard src`: nur `PlanEditor.tsx`, `TemplateEditor.tsx` und ein Kommentar in `ExerciseRow.tsx:47`).
- `ZeichenWahl` behält ihren eigenen Schlüssel (`einheitKey`), unverändert.

**2. Speichern beim Verlassen nur bei Änderung**
- Notiz (`PlanEditor`): Vergleich `note === (day?.note ?? "")`. Ohne Vergleich legte jedes Verlassen des Felds über `getOrCreateDay` einen Tag an (derselbe Grund steht schon im Kommentar der Uhrzeit).
- Name der Einheit (`PlanEditor` und `TemplateEditor`): Vergleich getrimmt, `unitName.trim() === (day?.unit_label ?? "").trim()`, weil `setUnitLabel` und `setTemplateUnitLabel` getrimmt speichern. Ein Name aus Leerzeichen bei Tag ohne Zeile speichert nichts mehr.
- Uhrzeit: hatte den Vergleich schon (`startZeit === (day?.start_time ?? "").slice(0, 5)`), unverändert.
- Der Vergleich geht gegen den Stand der Seite (`day`), nicht gegen einen Merker. Folge: Scheitert das Speichern, ist der Text weiter verschieden vom Server, und das nächste Verlassen versucht es wieder. Zwei Verlassen hintereinander, bevor die Seite neu gelesen hat, speichern zweimal denselben Wert (harmlos, die Aktion setzt nur den Wert).

**3. Dieselbe Form nach dem Neulesen auf anderem Weg: ja, kam vor, behoben** (neu: `src/components/plans/useServerFeld.ts`)
- Vorher: `useState(day?.note ?? "")` liest den Server nur beim Mounten. „Tag kopieren“ schreibt die Notiz der Quelle in den Zieltag (`actions.ts:1919`). War die Zielkarte im selben Plan und derselben Woche schon eingehängt (anderer Wochentag), zeigte ihr Feld weiter den alten Text. Ein Fokus und Verlassen des Felds hätte dann den alten Text (oder leer) über die kopierte Notiz geschrieben.
- Neu: Hook `useServerFeld(server)`. Liefert die Seite einen anderen Wert, folgt das Feld, **wenn nichts Ungespeichertes darin steht** (das Feld zeigt noch den zuletzt gesehenen Stand). Steht Getipptes darin, bleibt es stehen. Angepasst wird beim Rendern, nicht in einem Effekt: kein Frame mit altem Text. Eingesetzt für `note`, `startZeit`, `unitName` (Plan) und `unitName` (Vorlage).
- Es ist **nicht** `StandInput` aus `StandFeld.tsx`: Das Feld der Notiz liegt im ⋯-Menü, das beim Schließen aushängt, und die Karte zeigt darunter `{note}` mit dem Getippten. Ein unkontrolliertes Feld hätte beides geändert (Getipptes ginge mit dem Menü verloren, die Zeile würde erst nach dem Speichern aktuell). Der Vorlagen-Editor hat die Namensfelder ebenfalls als Zustand; ich habe ihn gleich gehalten.
- „Tag leeren“ (`clearDay`) ändert die Notiz nicht (kein `note` dort), „Tag-Template laden“: nicht nachgesehen, ob es die Notiz setzt; der Hook deckt jede Änderung des Servers ab, gleich auf welchem Weg.
- Nicht geprüft, welche Aktion in der Vorlage den Namen einer Einheit ändert. Der Hook folgt jedem neuen Stand.

**Zustände der beiden Karten beim Wochenwechsel** (jetzt mit der Woche im Schlüssel, alles beginnt neu):

| Zustand | Beginnt neu? | Richtig? |
|---|---|---|
| `note`, `startZeit`, `unitName` | ja, aus der neuen Woche | ja: das war der Fehler; Ungespeichertes ist vorher gespeichert (siehe unten) |
| `zeitMeldung` (Plan, „Keine Verbindung – nicht gespeichert.“) | ja, weg | **teilweise.** Vorher blieb der Satz in der falschen Woche stehen (irreführend), jetzt verschwindet er mit der Woche, und die nicht gespeicherte Uhrzeit mit ihr. Das ist ein Verlust von Getipptem nach Fehlschlag. Nur die Uhrzeit meldet über `zeitMeldung` statt über `melde`; Notiz und Name melden im Editor-Hook (bleibt über den Wochenwechsel stehen). Als Befund (h), nicht angefasst |
| `adding`, `addingWarmup` (Suchtext der Auswahl) | ja | ja: Suchtext der Vorwoche gehört nicht in die andere Woche; nichts davon ist Speicherbares |
| `pickerOpen` (offene Übungsauswahl) | ja, zu | ja: eine Auswahl, die in die falsche Woche hinzufügen könnte, wäre das Risiko (die Übung ginge in die Woche der Karte, hier die neue) |
| `justAddedId` (Übung klappt auf) | ja | ja (ID gehört zur alten Woche) |
| `expandRest` (Ruhetag aufgeklappt) | ja, zu | ja: der Ruhetag einer anderen Woche war vorher aufgeklappt; jetzt gilt „Ruhetag“ je Woche |
| `showWarmupTools` | ja, zu | ja (reine Ansicht) |
| `dragId` | ja | ja (ein Ziehen über den Wochenwechsel gibt es nicht) |
| `order` (optimistische Reihenfolge) | ja | ja: lief eine Speicherung, ist sie schon abgeschickt; die neue Woche zeigt die Reihenfolge des Servers. Vorher fing der Abgleich der IDs das ab |
| `selMode`, `sel` (Supersatz-Auswahl) | ja, aus | ja: die Auswahl enthielt Übungen der Vorwoche; ein „Verbinden“ danach hätte mit fremden IDs gearbeitet |
| `grpBusy` | ja | ja; läuft ein Verbinden, ist es abgeschickt, Ergebnis und `onChange()` gehen über den Editor, der nicht aushängt (ein `alert` bei Misserfolg kommt weiter) |
| Zustand der Unterkomponenten (`DayMenu` offen, `CopyDayControl`, `SaveTemplateControl`, `LoadTemplateControl`, `ExerciseRow`) | ja | ja: alle im ⋯-Menü oder je Übung (ID); das Menü ist beim Wochenwechsel ohnehin zu, siehe unten |
| Meldungen des Editors (`meldung`, `FesteMeldung`) | nein, bleiben | ja: sie liegen im Editor, nicht in der Karte |
| Fokus/Scroll im Karteninneren | Fokus weg | ja: der Fokus war auf dem Wochenreiter |

Vorlagen-Editor (Block): Dort hat die Karte weder Notiz noch Uhrzeit. `unitName`, `adding`, `pickerOpen`, `justAddedId`, `busy`, `warmupBusy`, `order`, `selMode`, `sel`, `grpBusy` beginnen genauso neu, mit denselben Gründen. Eine laufende Anfrage (`busy`) ist abgeschickt; ihr Ergebnis geht über `melde`/`onChange` des Editors.

**Tippen auf einen Wochenreiter, während ein Feld den Fokus hat** (aus dem Code gelesen; **nicht am Bildschirm gesehen**, die App lief in diesem Durchgang nicht):
- Notiz, Uhrzeit, Name im Plan liegen im ⋯-Menü (`DayMenu`), das eine Klickfläche `fixed inset-0 z-10` über die ganze Seite legt. Ein Tippen auf einen Wochenreiter trifft darum zuerst diese Fläche: Das Feld verliert den Fokus (`onBlur` läuft synchron und schickt die Aktion mit `week` der **alten** Woche ab, weil der Handler die Werte des Renders hält, in dem das Feld stand), danach schließt der Klick das Menü. Der Wochenreiter ist erst mit dem nächsten Tippen dran. Die Karte hängt also erst aus, wenn die Aktion längst abgeschickt ist.
- Im Vorlagen-Editor liegt das Namensfeld offen auf der Karte, kein Menü. Dort geht der Fokus beim Drücken auf den Reiter vom Feld weg (`onBlur`: alte Woche, abgeschickt), dann kommt der Klick, `setCurWeek`, die Karte hängt aus. Das Ergebnis der Aktion behandelt `melde` im Editor, der nicht aushängt; `.then(onChange)` ruft `refresh` des Editors. Die Antwort geht also nicht verloren, und es gibt kein Speichern für die neue Woche: Der Handler kennt die neue Woche nie.
- **Offen, ungeprüft:** Ob ein Fingertippen auf iPad/iPhone-Safari dem Feld den Fokus nimmt, wenn man auf die Klickfläche (Plan) oder den Wochenreiter (Vorlage) tippt. Safari fokussiert Knöpfe beim Tippen nicht; ob dabei ein `blur` am Eingabefeld ausgelöst wird, kann ich nicht sagen (Wissen über das Browserverhalten, keine Messung). Fehlt es, hängt das Feld ohne `blur` aus, und das Getippte wäre verloren. Das gilt **schon vorher** (Menü schließen auf der Klickfläche, Wochenwechsel in der Vorlage) und hat mit dem Schlüssel nichts zu tun. Echtgerät nötig; device (Chromium-Emulation) kann es nicht belegen.
- **Speichern beim Aushängen habe ich nicht eingebaut.** Es würde „Einheit löschen“ (Karte hängt aus, Notiz ungespeichert → `getOrCreateDay` legt die gelöschte Einheit neu an) und das Verlassen der ganzen Seite treffen. Wenn der Lead es will, braucht es einen Weg, der nur beim Wochenwechsel läuft; Frage, keine Annahme.

Why: ath-6m0u (Klasse a): Notiz und Zeit der Vorwoche standen im Feld der neuen, und das Verlassen speicherte ohne Vergleich. Die Woche im Schlüssel schließt die Ursache; der Vergleich verhindert unnötiges Anlegen von Tagen und das Überschreiben mit einem Text, den der Anwender nie getippt hat; der Hook schließt die zweite Form (Karte bleibt stehen, Server hat neuen Stand).

Beschränkung bewusst: kein Test unter `scripts/`. Die Testskripte kompilieren kein JSX, `jsdom`/`react-test-renderer` sind nicht installiert (`ls node_modules`: fehlen). Der Hook ist drei Zeilen Zustandslogik. Der Beleg dafür ist die device-Prüfung unten, nicht ein Skript.

Evidence:
- `npx tsc --noEmit`: ohne Ausgabe, Exit 0.
- `node scripts/check.mjs zeichen`: „GRUEN – tsc und 2 Testskripte (8.0 s)“.
- `node scripts/check.mjs design`: „GRUEN – tsc und 2 Testskripte (6.0 s)“.
- `node scripts/check.mjs ladezeit`: „GRUEN – tsc und 1 Testskripte (5.8 s)“.
- `scripts/stack-env.sh npx next build`: Exit 0, „Compiled successfully“, 72/72 Seiten. `/admin/plans/[planId]` 9.94 kB / First Load 115 kB (Durchgang 2: 9.89 kB / 115 kB), `/admin/templates/[templateId]` 6.71 kB / 111 kB (vorher 6.68 kB / 111 kB). Differenz +0.05 kB und +0.03 kB, aus zwei Build-Läufen berechnet, nicht aus mehreren Läufen gemittelt.
- **Kein eigener Blick.** App nicht gestartet, Datenbank nicht berührt (Auftrag). Alles zum Verhalten oben ist Lesen des Codes, nicht Beobachtung. Für „Aushängen verliert nichts“, „Speichern für die alte Woche“ und „Hook folgt dem Server“ gibt es **keine** Evidenz außer dem Typlauf.
- Mutation: keine gelaufen (kein Testskript für JSX möglich).
- `git status` am Ende: geändert `PlanEditor.tsx`, `TemplateEditor.tsx`; neu `src/components/plans/useServerFeld.ts`; nichts committet.

**Device-Schritte (der Lead gibt sie device)** — Plan *Aaron Mayer* (Wochentagsplan), Konto `athletic_trainer`, Port 3107, Karten ohne Rücksicht auf die Zeichen. Danach alles auf den Ausgangsstand zurück (Notizen leeren, Uhrzeiten entfernen, Namen entfernen, die kopierte Einheit mit „Tag leeren“ und Notiz leeren). Jeder Schritt zählt, welche Server-Aktionen ausgelöst werden (Netzwerkliste: POST an die Seiten-URL mit Kopf `Next-Action`).

1. **Woche im Schlüssel.** Woche 1, Montag: ⋯ → Notiz „Probe W1“ eintippen → neben das Menü tippen (Klickfläche schließt, speichert). Uhrzeit „07:30“ setzen, Feld verlassen. Wochenreiter 2, Montag: ⋯ → Notiz **leer** und Uhrzeit **leer** (vor der Änderung zeigten sie „Probe W1“ und 07:30). Zurück auf Woche 1: „Probe W1“ und 07:30 stehen. Danach in Woche 1 Notiz und Uhrzeit wieder leeren.
2. **Tippen im Feld, dann Wochenwechsel.** Woche 1, Montag: ⋯ → Notiz „Probe Wechsel“ eintippen, **ohne** das Feld zu verlassen, auf den Reiter 2 tippen. Erwartet: erstes Tippen schließt das Menü (und speichert), die Woche ist noch 1; zweites Tippen wechselt. Woche 2, Montag: Notiz leer; Woche 1: „Probe Wechsel“ steht (nach Neuladen der Seite ebenso). Es darf keine Notiz „Probe Wechsel“ in Woche 2 geben (nach Neuladen prüfen). Wiederholen mit der Tab-Taste statt dem Tippen (aus dem Notizfeld mit Tab bis zum Wochenreiter, Enter): Feld verlässt den Fokus, Speichern in Woche 1, Woche 2 ohne Notiz.
3. **Nur bei Änderung.** Woche 1, Dienstag (Ruhetag): „+ Training“ → ⋯ → in Notiz klicken und ohne Eintippen verlassen; dasselbe im Feld Uhrzeit. Erwartet: **0** Server-Aktionen. Dann „x“ eintippen, verlassen: **1** Aktion; danach „x“ löschen, verlassen: 1 Aktion (leer speichern). Mit mehreren Einheiten an einem Tag („+ weitere Einheit am Montag“): in „Name der Einheit“ klicken und verlassen, ohne zu tippen: 0 Aktionen; „Vormittag“ tippen, verlassen: 1; mit einem Leerzeichen am Ende ändern und verlassen: 0 (der Vergleich ist getrimmt). Die zusätzliche Einheit danach wieder löschen („Einheit löschen“).
4. **Karte bleibt stehen, Server hat neuen Stand („Tag kopieren“).** Woche 1: Montag ⋯ → Notiz „Kopier-Probe“ (speichern). Mittwoch ⋯ öffnen, Notiz ist leer, Menü schließen (die Karte bleibt eingehängt). Montag ⋯ → „Tag kopieren“ → Woche 1, Mittwoch → kopieren. Dann Mittwoch ⋯: Notiz **„Kopier-Probe“** steht (vor der Änderung: leer; ein Verlassen des Felds hätte den Text über die Kopie geschrieben). Zusatz: in Mittwochs Notizfeld „abc“ eintippen, **ohne** zu verlassen, in einem zweiten Tab denselben Tag über „Tag kopieren“ ändern und in Tab 1 eine andere Einheit speichern (löst Neulesen aus): „abc“ bleibt im Feld stehen. Danach beide Karten leeren.
5. **Karte der Vorlage.** Block-Vorlage mit mindestens zwei Wochen und zwei Einheiten an einem Wochentag (die Vorlage „Probe Zeichen“ ist nach Durchgang 2 gelöscht; eine neue über „Als Block-Template speichern“ aus dem Plan anlegen und danach über die Oberfläche löschen): Woche 1, Montag, Einheit 2: „Name der Einheit“ „Probe W1“ tippen, auf Reiter 2 tippen (Fokus noch im Feld). Erwartet: Woche 2 Montag Einheit 2 zeigt den Namen **leer**; Zurück auf 1: „Probe W1“ steht, auch nach Neuladen. Zählung wie in Schritt 3: Feld anklicken und verlassen ohne Eintippen: 0 Aktionen.
6. **Zustand je Woche.** Woche 1, Montag: Übungsauswahl öffnen („+ Übung“) und Suchtext eintippen, Supersatz-Auswahlmodus einschalten und zwei Übungen markieren; Reiter 2 antippen. Erwartet in Woche 2: Auswahl geschlossen, kein Suchtext, kein Auswahlmodus. Zurück auf 1: ebenfalls zurückgesetzt (beginnt neu). Ruhetag: Dienstag Woche 1 „+ Training“ aufklappen, Reiter 2: Dienstag Woche 2 zeigt wieder die schmale Zeile „Ruhetag“, sofern leer.
7. **Zeichen unverändert.** Wie in Durchgang 2: Woche 1 Montag Zeichen wählen, Reiter 2 → „Neutral, Vorschlag der App“; zurück: gewähltes Zeichen. Nicht erneut als Beleg für diesen Durchgang, nur der Gegencheck, dass der neue Schlüssel die Wahl nicht verändert hat.
8. **Messwerkzeuge.** `node scripts/ui/pruefe.mjs --basis http://localhost:3107` und `node scripts/ladezeit/messe-browser.mjs --basis http://localhost:3107` nach den Schritten (der Wochenwechsel hängt jetzt die Karten neu ein; die Messung soll zeigen, dass das Umschalten nicht auffällig länger dauert).

Nicht gesehen / offen:
- Alles Verhalten (siehe „Kein eigener Blick“).
- Echtgerät (iPad/iPhone-Safari): Fokusverlust beim Tippen auf die Klickfläche oder den Reiter (siehe oben).
- Einheiten-Plan: nicht geändert; der Wochenwechsel beginnt dort laut Code schon neu (`key={d.id}`).
- Der Hook ist nicht gegen React-Strict-Mode gelaufen; er ruft beim Rendern `setState` derselben Komponente (zulässig, React rendert sofort neu), und seine Bedingung wird nach einem Durchlauf falsch, kann also nicht schleifen. Das ist gelesen, nicht gelaufen.

Questions raised:
- Soll es ein Speichern beim Aushängen für den Wochenwechsel geben (ohne „Einheit löschen“ und ohne Seitenwechsel)? Ich habe es nicht gebaut (Grund oben); Antwort wird nicht für die Abnahme gebraucht, wenn device die iOS-Frage nicht aufwirft.
- Vorschlag für Befunde (der Lead entscheidet, ich schreibe kein Beads):
  1. h/a-fraglich: Fehlschlag beim Speichern der Uhrzeit verschwindet mit dem Wochenwechsel samt Getipptem (`zeitMeldung` lokal, Rest über `melde`). Datei `PlanEditor.tsx`. Größe S (Uhrzeit über `melde` laufen lassen).
  2. Ungeprüft, Echtgerät: Eingabefeld verliert auf iOS-Safari den Fokus nicht, wenn die Klickfläche des ⋯-Menüs oder ein Wochenreiter getippt wird; das Getippte ginge beim Aushängen verloren. Vorbestehend, Klasse offen bis zur Messung am Gerät.
  3. Aus Durchgang 2 weiter offen: Beschriftung „Unterkörper“ bricht in der Zeichen-Auswahl; die 1 000-Zeilen-Grenze an `training_exercises`/`template_exercises` (kein `selectAll`).
- Tracker (Vorschlag): `ath-6m0u` → `fixed → ath-pz7.7`, nach der device-Prüfung der Schritte 1–5.

Blockers: none.

Blocked tool calls:
- Ein Aufruf des Edit-Werkzeugs auf einen Pfad, den es nicht gibt (Tippfehler von mir, kein `old_string` passte), schlug mit „File does not exist“ fehl; nichts geschrieben, nichts umgangen. Danach lief alles andere ohne Ablehnung.
- Sonst: keine Aufrufe von Hooks oder Berechtigungen verweigert.

## Device check — ath-pz7.7
Checking: 8a5a466 (Worktree-Stand bei Start, `git log -1` der Arbeitskopie), round 1, lanes web on Chromium headless, Profil ath-pz7.7-device (nach Gebrauch gelöscht)
Verdict: mismatch
Steps:
  - web 1. "Probe Tag" öffnen (iPad quer 1180×820) → expected Zeichen Unterkörper, als Vorschlag erkennbar · saw Symbol Unterkörper, sichtbares Wort "Vorschlag" neben dem Symbol · match · scratch device-web-1.ax.txt (screenshot device-web-1.png, scratch only)
  - web 2. Auf Sprint ändern, neu laden → expected Sprint ohne Vorschlag · saw Symbol Sprint, Name "Zeichen von Workout: Sprint, gewählt", kein "Vorschlag" · match · scratch device-web-2.ax.txt (device-web-2.png)
  - web 3. "Aus den Übungen vorschlagen" → expected Unterkörper mit Vorschlag, auch nach Neuladen · saw Unterkörper "Vorschlag" vor und nach Neuladen · match · scratch device-web-3.ax.txt (device-web-3.png)
  - web 4. Sprint wählen, Vorlage "Probe Tag" auf Finn Ott anwenden (Woche 1, Dienstag), Plan öffnen → expected Dienstag zeigt Sprint ohne Vorschlag · saw Dienstag der Woche 1 leer ("Di –", "Dienstag · Ruhetag", "+ Training"); zweimal angewendet; der Dialog meldete danach "Ergebnis unbekannt. Bitte prüfen." · mismatch · scratch device-web-4.ax.txt (device-web-4.png)
  - web 5. Dienstag nach Donnerstag kopieren, Woche 1 → expected Donnerstag zeigt Sprint · not run (hängt an Schritt 4: kein Dienstag zum Kopieren)
  - web 6. Vorlage "Probe Tag" leeren → expected neutrales Zeichen, Auswahl begründet · saw Entfernen beider Übungen; Symbol Neutral, Text "Keine Übungen."; Picker: "Noch keine Übung in dieser Einheit" und "Ein Zeichen lässt sich erst wählen, wenn die Einheit eine Übung hat. Bis dahin steht Neutral.", alle Optionen deaktiviert · match · scratch device-web-6.ax.txt (device-web-6.png, angesehen)
  - web 7. Blockvorlage "Probe Zeichen" Woche 1 Montag Sprint, Woche 2 Montag → expected Woche 2 Unterkörper Vorschlag, zurück Woche 1 Sprint · saw Woche 2 Montag Unterkörper "Vorschlag" (nicht Sprint); zurück Woche 1 Sprint ohne Vorschlag · match · scratch device-web-7.ax.txt (Auszüge; device-web-7.png)
  - web 7b. Plan Finn Ott, Montag: vorher Woche 1 und Woche 2 je Unterkörper "Vorschlag"; Mobility in Woche 1 → Woche 2 unverändert Unterkörper "Vorschlag"; zurück Woche 1 Mobility ohne Vorschlag · match · scratch device-web-7.ax.txt
  - web 8. Probe Zeichen, Mittwoch: erst Conditioning, dann Mobility → expected Mobility, nach Neuladen weiter · saw Mobility ohne Vorschlag, nach Neuladen unverändert · match · scratch: Baum nur als Tool-Ausgabe, keine Datei gespeichert
  - web 9. Picker am untersten Karte (Sonntag) und an der rechten Kante (Samstag) bei 1180×820, Telefon 390×844, Desktop 1440×900 → expected ganz im Bild, nichts verdeckt, Tippen daneben und Escape schließen, Tab verlässt · saw iPad: Sonntag-Picker ganz im Bild, unterer Rand bei etwa 818 von 820 px, kein Konflikt mit dem Nach-oben-Knopf; Samstag-Picker ganz im Bild; Telefon und Desktop ganz im Bild, keine Verdeckung durch Kopf- oder Leiste; Tippen daneben schließt; Escape schließt; Tab: die ersten zwei Tabs bleiben im Picker (Fokus auf "Neutral"), beim dritten Tab schließt er und der Fokus verlässt ihn · match mit Anmerkung (Tab braucht drei Tastendrücke statt einem) · scratch device-web-9a-ipad-unten.png, device-web-9b-ipad-rechts.png, device-web-9c-phone.png, device-web-9d-desktop.png (Baum nur Tool-Ausgabe)
    Abgeschnittene Labels: keine gesehen. "Oberkörper / Vorschlag" umbricht in zwei Zeilen, nicht mitten im Wort.
  - web 10. Hellmodus (Seitenfarbschema hell gesetzt; die App folgt dem Systemschema, einen eigenen Schalter habe ich nicht gesehen) → expected Karte und Picker gut sichtbar · saw Symbole und Picker klar sichtbar auf hellem Grund · match · scratch device-web-10-hell.png
  - web 11. Accessible Names · saw Vorschlag-Einheit: "Zeichen von Montag: Unterkörper, Vorschlag der App. Ändern"; gewählte Einheit: "Zeichen von Montag: Sprint, gewählt. Ändern"; Picker-Option Vorschlag: "Unterkörper Vorschlag"; Picker-Option normal: "Sprint"; Dialog: "Zeichen für Montag" · match (Information, kein Soll) · in den Baumausgaben
  - web 12. `node scripts/ui/pruefe.mjs --basis http://localhost:3107 --seite /admin/plans/3f30d5fe-e752-45ba-a945-0c7281aaa7d6` → Zahlen wörtlich (nicht bewertet):
    ```
    ## admin
    /admin/plans/…/… (-> /admin) | desktop | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 0
    /admin/plans/…/… (-> /admin) | ipad-quer | 0 | 0 | 0 | 0 | 9 | 0 | – | 0
    ## athletic_trainer
    /admin/plans/…/… | ipad-quer | 0 | 0 | 0 | 0 | 139 | 2 | 12 | 0
    /admin/plans/…/… | desktop | 0 | 0 | 0 | 0 | 0 | 2 | – | 0
    /admin/plans/…/… | iphone-15 | 1 | 77 | 6 | 15 | 226 | 2 | – | 0
    /admin/plans/…/… | ipad-hoch | 0 | 0 | 0 | 0 | 139 | 2 | – | 0
    ## trainer
    /admin/plans/…/… (-> /admin/monitoring/uebersicht) | ipad-quer | 0 | 0 | 0 | 0 | 23 | 58 | 2 | 0
    /admin/plans/…/… (-> /admin/monitoring/uebersicht) | desktop | 0 | 0 | 0 | 0 | 0 | 62 | – | 0
    /admin/plans/…/… (-> /admin/monitoring/uebersicht) | iphone-15 | 0 | 0 | 0 | 0 | 30 | 47 | – | 0
    /admin/plans/…/… (-> /admin/monitoring/uebersicht) | ipad-hoch | 0 | 0 | 0 | 0 | 23 | 65 | – | 0
    ## physio
    /admin/plans/…/… (-> /training) | ipad-quer | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 0
    /admin/plans/…/… (-> /training) | desktop | 0 | 0 | 0 | 0 | 0 | 0 | – | 0
    /admin/plans/…/… (-> /training) | iphone-15 | 0 | 0 | 0 | 0 | 0 | 0 | – | 0
    /admin/plans/…/… (-> /training) | ipad-hoch | 0 | 0 | 0 | 0 | 0 | 0 | – | 0
    ## athlet
    /admin/plans/…/… (-> /training) | iphone-15 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 0
    /admin/plans/…/… (-> /training) | iphone-se | 0 | 0 | 0 | 0 | 0 | 0 | – | 0
    /admin/plans/…/… (-> /training) | pixel | 0 | 0 | 0 | 0 | 0 | 0 | – | 0
    ## athletin
    /admin/plans/…/… (-> /training) | iphone-15 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 0
    /admin/plans/…/… (-> /training) | iphone-se | 0 | 0 | 0 | 0 | 0 | 0 | – | 0
    /admin/plans/…/… (-> /training) | pixel | 0 | 0 | 0 | 0 | 0 | 0 | – | 0
    ```
    Bericht: .lokal/ui/bericht.json (im Worktree erzeugt, nicht gelöscht) · match (nicht bewertet) · die Zeilen mit dem Plan-Pfad wurden vom Skript für jede Rolle ausgeführt; die vollen Zeilen mit Seitenpfad stehen in der Ausgabe und in .lokal/ui/bericht.json.

Pending lanes: none (web läuft auf dieser Maschine; android und ios nicht Teil dieses Auftrags)
Blocked tool calls: none. Ein Fehlaufruf: ein Artefakt-Tool mit Platzhalter-Slug, abgelehnt, ohne Wirkung.

Anmerkungen für den Lead:
- Schritt 4: Die Anwendung des Tages auf Finn Ott (Woche 1, Dienstag) kam bei zwei Versuchen nicht an. Die Oberfläche zeigt danach "Ergebnis unbekannt. Bitte prüfen." Das ist die Beobachtung, nicht die Ursache.
- Nicht gespeicherte Baumdateien: Schritt 8, 9 und 10 liegen nur als Tool-Ausgabe vor (Screenshots sind in scratch). Schritt 7 ist ein Auszug, kein Vollbaum.
- Zustand am Ende: Probe Tag hat keine Übungen mehr (Kniebeuge und Hip Thrust entfernt, Symbol Neutral). Probe Zeichen: Woche 1 Montag Mobility, Woche 1 Mittwoch Mobility. Finn Ott Woche 1 Montag Mobility. Zurückgesetzt wird vom Lead.
- Server (Task bc4gzf8fb) gestoppt, Tab geschlossen, Profil ath-pz7.7-device gelöscht.

## Device check — ath-pz7.7
Checking: 4920655, round 2, lanes web on Chrome headless (Orca, Profil ath-pz7.7-device2, Viewport 1180×820, Skalierung 2), Rolle athletic_trainer (Konto lokal.at, Anmeldung über device-sign-in.sh)
Verdict: mismatch
Steps:
  - web A1. Vorlage „Probe Tag“: Einheit-Zeichen auf „Sprint“ setzen, auf Athleten anwenden (Woche 1, Dienstag, Finn Ott) → erwartet Dienstag zeigt Sprint · sah „Zeichen von Dienstag: Sprint, gewählt. Ändern“, Dialog „1 Athlet aktualisiert.“ · match · device-r2-a1-plan-tuesday.ax.json, device-r2-a1-applied.ax.json (Screenshot device-r2-a1-applied.png, device-r2-a1-plan-tuesday.png, scratch only)
  - web A2. Plan Finn Ott, Woche 1, Dienstag ⋯ → Tag kopieren nach Donnerstag → erwartet Donnerstag zeigt Sprint · sah „Zeichen von Donnerstag: Sprint, gewählt. Ändern“, Inhalt kopiert · match · device-r2-a2-thursday.ax.json (device-r2-a2-thursday.png, scratch only)
  - web B3. Jost Böhm, Woche 1 Montag ⋯ Notiz „Probe W1“, Uhrzeit 07:30; Woche 2 Montag ⋯ → Notiz leer, Uhrzeit 17:30; zurück Woche 1 → „Probe W1“, 07:30; nach Neuladen gleich · match · device-r2-b3-week2-monday.ax.json (device-r2-b3-week2-monday.png, scratch only)
  - web B4. Woche 1 Montag Notiz auf „Probe Wechsel“ ändern, zu Woche 2 wechseln → Woche 2 Montag ohne Notiz · sah Woche 2 ohne Notiz; nach Neuladen Woche 1 „Probe Wechsel“, Woche 2 ohne Notiz · match · kein eigener Baum gespeichert (Ergebnis aus den Trees b3 und b5/b6; Lücke: kein eigener Baum-Datei für B4)
  - web B5. Woche 3 Montag: Notiz und Uhrzeit nur fokussieren und verlassen → keine Speicherung; Notiz ein „x“ tippen, verlassen → eine Speicherung; „x“ löschen, verlassen → eine weitere Speicherung · sah 0, dann 1, dann 2 Speicherungen (Zähler über window.fetch mit Next-Action) · match · device-r2-b5-week3-note.ax.json
  - web B6. Woche 4 Montag Notiz „Kopier-Probe“; Dienstag (Ruhetag) mit „+ Training“ angelegt, Notiz leer; Montag ⋯ → Tag kopieren nach W4 Di → Dienstag ⋯ ohne Neuladen zeigt „Kopier-Probe“ · match · device-r2-b6-week4-scratch.ax.json, device-r2-b6-week4-after-copy.ax.json (Screenshot device-r2-b6-tuesday-note.png, scratch only)
  - web B7. Woche 5 Montag: „+ weitere Einheit am Montag“ → „Montag · Einheit 2“; Name „Vormittag“ eintragen, Woche 6 prüfen, zurück zu Woche 5 → Name „Vormittag“ sichtbar · sah: Woche 6 ohne „Vormittag“ (match); in Woche 5 stand „Vormittag“ im Feld vor dem Neuladen, aber die Überschrift blieb „Montag · Einheit 2“ und nach Neuladen fehlt der Name im Baum (Feld leer bzw. nicht vorhanden) · mismatch · device-r2-b7-week5.ax.json, device-r2-b7-week5-added.ax.json, device-r2-b7-week6.ax.json, device-r2-b7-week5-back.ax.json, device-r2-b7-week5-reloaded.ax.json. Ursache nicht untersucht; ob das Feld im ⋯-Menü nach dem Neuladen „Vormittag“ zeigt, habe ich nicht nachgeprüft
  - web C8. Blockvorlage „Probe Zeichen“, Woche 1 Montag: zweite Einheit hinzufügen, Name „Probe Einheit“ eintragen, Woche 2 antippen → Woche 2 ohne „Probe Einheit“ · sah Woche 2 Montag Einheit 2 Name leer; zurück zu Woche 1: „Probe Einheit“ · match · device-r2-c8-block-week1.ax.json, device-r2-c8-week2.ax.json (Screenshot device-r2-c8-block-week1.png, scratch only; gesehen)
  - web C9. Woche 1 Montag Einheit 1 Zeichen auf Mobility setzen, Woche 2 Montag unverändert, zurück zu Woche 1 → Mobility · sah Woche 1 „Mobility, gewählt“; Woche 2 Montag Einheit 1 weiter „Unterkörper, Vorschlag der App“; zurück Woche 1 „Mobility, gewählt“ · match · device-r2-c9 Zustand im Baum device-r2-c8-block-week1.ax.json (nach C9 nicht neu gespeichert, siehe Lücke unten)

Pending lanes: none
Blocked tool calls: none (policy). Tool-Fehler, keine Sperren: `orca set device --name "iPad landscape"` abgelehnt (Gerät unbekannt) → `orca viewport` mit 1180×820 benutzt; `orca click` auf Woche/Menü abgelehnt („covered by div.fixed.inset-0“, während ein ⋯-Menü offen war) → Hintergrund angetippt (`orca mouse click`), dann erneut; `orca fill` auf das Uhrzeit-Feld abgelehnt (nicht editierbar) → `orca focus` + `orca type`; ein Selektor-Snapshot ohne Treffer abgelehnt → volle Momentaufnahme.

Zustand, den der Lead zurücksetzen muss (Testdaten):
  - Finn Ott, Woche 1: Dienstag Sprint-Zeichen durch Vorlage „Probe Tag“ gesetzt; Donnerstag durch Tag kopieren belegt.
  - Jost Böhm, Woche 4 Dienstag: leerer Tageskarte „+ Training“ angelegt.
  - Jost Böhm, Woche 5 Montag: „Montag · Einheit 2“ angelegt (Name „Vormittag“ im Feld gesetzt, nach Neuladen nicht mehr sichtbar).
  - Block-Vorlage „Probe Zeichen“: Woche 1 Montag Einheit 2 mit Name „Probe Einheit“, Woche 2 Montag Einheit 2 angelegt, Woche 1 Montag Einheit 1 auf Mobility.
  - Jost Böhm, Woche 1 und 2, Woche 1 Montag Notiz „Probe Wechsel“, Uhrzeit 07:30 (Woche 1) bzw. 17:30 (Woche 2); Woche 3 Montag Notiz „x“ entfernt, Woche 4 Montag Notiz „Kopier-Probe“.

Lücken: B4 hat keine eigene Baum-Datei; C9 ist nicht als eigener Baum nach der Änderung gespeichert (Screenshot fehlt). Der Server (Task bgwfpbrmh) ist gestoppt, der Tab geschlossen, das Profil ath-pz7.7-device2 gelöscht. Scratch ist unberührt außer den device-r2-Dateien dieser Runde.

## Frontend report — ath-pz7.7 (Durchgang 4: Befund 1 und 2 aus critical-3, offener Punkt 2)

Did:

**1. Vergleich gegen den zuletzt gesendeten Wert (Klasse a), eine Stelle: `src/components/plans/useServerFeld.ts`**
- `useServerFeld(server, normal = identisch)` liefert jetzt `[wert, setWert, verlassen]`. `verlassen(senden)` ist die ganze Regel „Speichern beim Verlassen":
  - Referenz = zuletzt **gesendeter** Wert, sonst der Stand der Seite. Gleich (in der Form `normal`) → nichts senden.
  - `senden(v)` liefert `true` bei Erfolg. Absage, unbekannter Ausgang (`ok:false`) und Wurf zählen als `false`. Dann gilt wieder der zuletzt **bestätigte** Wert (sonst der Stand der Seite), das nächste Verlassen versucht es erneut. Das gilt nur, wenn die Speicherung noch die letzte ist; scheitert eine ältere, während eine neuere gesendet ist, entscheidet die neuere.
  - Ein neuer Stand der Seite, den wir nicht selbst gesendet haben (anderer Weg, z. B. „Tag kopieren"), macht den Merker ungültig, wenn nichts mehr unterwegs ist.
- **Antwort der Seite mit A, während O noch unterwegs ist:** Das Feld folgt dem Server nur, wenn nichts unterwegs ist (`offen === 0`) und nichts Ungespeichertes darin steht. Sonst bliebe es auf A hängen.
- Die vier Komponenten-Kopien sind weg: Notiz, Uhrzeit, Name (Plan) und Name (Vorlage) rufen nur noch `xVerlassen((v) => …)`. Kein Vergleich mehr in `PlanEditor.tsx`/`TemplateEditor.tsx`. Die Uhrzeit hatte schon vorher einen Vergleich gegen die Seite (vorbestehend), er steckt jetzt auch im Hook.
- Gesendet wird der Wert `v` aus dem Hook (der Wert zum Zeitpunkt des Verlassens), nicht ein später gelesener Zustand.

**2. Name in der Form des Servers (Befund 2).** `useServerFeld(…, (v) => v.trim())` beim Namen, Plan und Vorlage. Verglichen wird getrimmt (Senden und „unberührt"). „Vormittag " folgt dem Server dadurch wieder: der Vergleich „steht etwas Ungespeichertes im Feld?" ist ebenfalls getrimmt.

**3. Fokus selbst abgeben (offener Punkt 2).** Neu `nimmFokus()` in `useServerFeld.ts`: `blur()` auf das aktive Eingabefeld (`input, textarea, select`), sonst nichts. Aufgerufen **vor** der Änderung in:
- `PlanEditor`: beide Wochenreiter (Wochentags- und Einheiten-Plan), „+ Woche", Knopf ⋯ des `DayMenu`, Klickfläche (`fixed inset-0`) des `DayMenu`.
- `TemplateEditor`: Wochenreiter und „+ Woche" der `BlockWeekBar`.
- Das Feld-Handler läuft synchron mit der Woche seines Renders: das Speichern gilt der alten Woche. Hat der Browser den Fokus schon genommen, ist das aktive Element kein Feld, und es passiert nichts: kein zweites Speichern.
- **Nicht** in „Einheit löschen" (Plan und Vorlage) und nicht in „Woche N entfernen" eingebaut. Gelöschte Einheit: kein `getOrCreateDay` mehr für sie.
- Nicht angefasst, aber derselbe Fall: „Kopieren" einer Woche, Reiter der Einheiten-Seiten außerhalb von Plan/Vorlage. Nicht genannt im Auftrag.

**4. Kommentare** im Hook (Regeln, Warum, Annahme zur Reihenfolge der Antworten) und an den Feldern angepasst.

Why: critical-3 Befund 1 (Klasse a): „O zurücktippen" galt gegen den älteren Stand der Seite als Nicht-Änderung, A blieb im Feld und in der Datenbank. Die Regel gehört an die eine Stelle, die auch das Folgen regelt, weil beide Regeln dieselben Zustände (gesendet, unterwegs, gesehen) brauchen. Befund 2: der Server speichert getrimmt, der Hook verglich roh. Punkt 2: Verhalten von Safari beim Tippen auf einen Knopf bleibt unbekannt, deshalb nimmt der Handler den Fokus selbst.

Evidence:
- `npx tsc --noEmit`: ohne Ausgabe.
- `node scripts/check.mjs zeichen`: „GRUEN – tsc und 2 Testskripte (5.1 s)"; `design`: „GRUEN – tsc und 2 Testskripte (4.5 s)"; `ladezeit`: „GRUEN – tsc und 1 Testskripte (5.4 s)".
- `scripts/stack-env.sh npx next build`: Exit 0, 72/72 Seiten. `/admin/plans/[planId]` 9.93 kB / First Load 115 kB (Durchgang 3: 9.94 kB / 115 kB), `/admin/templates/[templateId]` 6.73 kB / 111 kB (6.71 kB / 111 kB). Zwei Einzelläufe, nicht gemittelt.
- **Eigener Blick** (Port 3106, `athletic_trainer` über `scripts/device-sign-in.sh`, eigenes Browser-Profil, Plan Jost Böhm, nur Woche 6; Woche 5 nur angesehen, nichts dort gespeichert). `window.fetch` im Seiten-Kontext umhüllt (Verzögerung, Protokoll der Aktionen mit `Next-Action`); Werte im Feld per nativem Setter + `input`-Ereignis, Verlassen mit `blur()`:
  - **Punkt 1, Notiz, Antwort 1,5 s verzögert:** A getippt, Verlassen, nach 200 ms Zurücktippen auf den gespeicherten Wert (leer), Verlassen. Aktionen: `[6,1,"AAA",1]` bei t=6 ms, `[6,1,"",1]` bei t=1605 ms (Next führt sie nacheinander aus, die zweite startet erst nach der Antwort der ersten). Werte im Feld alle 50 ms abgelesen: `["AAA", ""]`, das Feld springt nach der Antwort mit AAA **nicht** auf AAA zurück, Endwert leer. Nach Neuladen: Notiz leer.
  - **Dasselbe mit der Mutation** `referenz = server` im Hook (alter Stand): nur **eine** Aktion (`AAA`), Feldwerte `["AAA","","AAA"]`, Endwert `AAA`. Das ist der gemeldete Fehler, rot genau an dieser Zeile. Mutation zurückgenommen (`grep MUTATION` → 0), Datenstand danach auf leer zurückgesetzt.
  - **Punkt 3, `click()` auf Reiter ohne vorheriges Blur:** Notiz „BBB" getippt, Feld hat den Fokus (geprüft), `tab(5).click()`. Aktionen: genau eine, `[6,1,"BBB",1]` (Woche 6, die alte). Woche 5 aktiv; zurück auf Woche 6: Notiz „BBB" steht. Ohne `nimmFokus` habe ich das nicht laufen lassen (keine Mutation für diesen Teil).
  - **Einmal, nicht zweimal:** „CCC" getippt, `blur()` (so wie ein Browser den Fokus von selbst nimmt) → 1 Aktion; danach `tab(5).click()` → weiter 1 Aktion insgesamt.
  - **Klickfläche des Menüs:** Notiz auf leer, Fokus im Feld, `click()` auf die `fixed inset-0`-Fläche: 1 Aktion (`[6,1,"",1]`), Menü zu.
  - **Name getrimmt (Befund 2), neue zweite Montag-Einheit in Woche 6 (ohne Übungen):** Feld anklicken und verlassen: 0 Aktionen. „Vormittag " (Leerzeichen am Ende) → 1 Aktion mit `"Vormittag "`; nochmal verlassen: weiter 1; auf „Vormittag" ändern (ohne Leerzeichen): weiter 1 (kein Speichern).
  - **„Einheit löschen" speichert nichts für die gelöschte Einheit:** im Namensfeld „ZZ-ungespeichert" stehen lassen (Fokus im Feld), per `click()` löschen (`confirm` überschrieben): genau eine Aktion, die Tag-ID (`removeUnit`), kein `setUnitLabel`. Die Einheit ist weg.
  - **Ausgangsstand wieder da** (nach Neuladen gelesen): Notiz leer, Uhrzeit 17:30 (unverändert, habe ich nicht angefasst), nur eine Montag-Einheit.
- Aufgeräumt: Server (Port 3106) gestoppt, `lsof` zeigt nichts auf dem Port; Tab geschlossen, Browser-Profil gelöscht. Nichts läuft.
- `git status --short`: geändert `PlanEditor.tsx`, `TemplateEditor.tsx`, `useServerFeld.ts`; nichts committet.

Nicht gesehen / offen:
- Safari auf iPad/iPhone: ob es beim Tippen den Fokus selbst nimmt, ist weiter unbekannt; jetzt aber egal (der Handler nimmt ihn selbst). Gesehen habe ich es nur mit `click()` und `blur()` in Chromium, nicht mit echtem Tippen und nicht auf Safari.
- Antworten in falscher Reihenfolge: Next hat die Aktionen hier nacheinander ausgeführt (die zweite startete erst nach der Antwort der ersten, gemessen). Ein Fall, in dem eine ältere nach der neueren antwortet, ist nicht abgedeckt und steht so im Kommentar des Hooks.
- Fehlschlag mit nachfolgender zweiter Speicherung („Save, das scheitert, nachdem eine zweite gesendet wurde"): aus dem Code gelesen (nur die letzte Speicherung setzt `gesendet` zurück), **nicht** am Bildschirm gesehen, weil ich keinen Fehlschlag erzeugt habe (kein Offline-Schalter benutzt).
- Der Vorlagen-Editor: dort nur Typen, Build und Code; kein Blick (Auftrag: nur Plan Woche 6).
- Das Testskript fehlt weiterhin: die Regel (Zustandsautomat in drei Variablen) wäre als reine Funktion nach `lib/` ziehbar. Auftrag sagt: als Befund, nicht bauen. Vorschlag unten.

Device-Schritte für den Lead (höchstens vier):
1. Plan Wochentags-Plan, `athletic_trainer`, Port 3107: ⋯ → Notiz „A" tippen, Feld verlassen, **sofort** wieder leeren, verlassen. Netzwerkliste: zwei Aktionen (`A`, dann leer); nach Neuladen Notiz leer. Dasselbe im Namensfeld der Vorlage (Block-Template, Name der Einheit).
2. Notiz tippen, **ohne** das Feld zu verlassen, auf einen anderen Wochenreiter tippen: 1 Aktion für die alte Woche, Notiz steht dort nach Neuladen; neue Woche ohne Notiz. Dasselbe mit dem Bereich neben dem Menü. Auf iPad/iPhone-Safari möglichst am echten Gerät (HG).
3. Name „Vormittag " mit Leerzeichen am Ende speichern, Feld erneut verlassen: 0 neue Aktionen.
4. Zweite Einheit mit ungespeichertem Namen löschen: nur die Aktion „Einheit löschen", die Einheit bleibt weg.

Questions raised:
- Befundvorschlag (der Lead entscheidet, kein Beads von mir): **h, Größe S** — `useServerFeld`-Regel (`verlassen`, Folgen) als reine Funktion nach `lib/` mit eigenem `scripts/test-*.mjs` (Skill `neue-regel`); die Zeile in `ARCHITEKTUR.md` zu „wie folgt ein Feld dem gespeicherten Stand?" nennt `useServerFeld` noch nicht (docs-Pass, critical-3 Befund 3). Dort mit Satz, warum der Hook keine Fokusregel wie `StandInput` hat.
- Offen aus Durchgang 3, weiter als h: Uhrzeit-Fehlschlag verschwindet mit dem Wochenwechsel (`zeitMeldung` lokal); Notiz/Name nach Fehlschlag gehen mit dem Wochenwechsel mit (Meldung bleibt, Text weg).
- Tracker (Vorschlag): `ath-6m0u` bleibt offen bis device die Schritte 1 und 2 gesehen hat.

Blockers: none.

Blocked tool calls: none (ein Aufruf `orca tab profile create --name …` scheiterte an einem unbekannten Flag, nichts geschrieben; mit `--label` wiederholt).

## Device check — ath-pz7.7
Checking: 15f92dd, round 3 (pass 3), lanes web on Chromium headless tab (own profile ath-pz7.7-device3, removed at the end), viewport iPad landscape 1180×820, app http://localhost:3107 from this worktree (dev server, stopped at the end)
Verdict: match
Steps:
  - web 1a. Week 3, Monday, note empty: type "Probe A", leave; empty it, leave → expected 2 calls, field empty after both answers, empty after reload · saw 2 calls (counted with a 1.5 s delay on each); after reload the note field is empty · match · tree device-r3-1a.ax.json (screenshot device-r3-1a.png, scratch only)
  - web 1b. Block template "Probe Zeichen", week 1, Monday, second unit: "Probe B", leave, back to "Probe Einheit", leave → expected "Probe Einheit" after both and after reload · saw 2 calls; after reload the name reads "Probe Einheit" · match · tree device-r3-1b.ax.json (screenshot device-r3-1b.png, scratch only)
  - web 2. Week 3, Monday: note "Probe Woche", without leaving the field tap week 4 → expected 1 call, after reload "Probe Woche" in week 3 Monday, not in week 4 Monday · the first tap on week 4 was covered by the open day menu (the tool refused it, no call); a tap outside closed the menu and saved the note (1 call); the second tap on week 4 switched the week and made no call; the total stayed at 1. After reload, week 3 Monday shows "Probe Woche", week 4 Monday shows "Kopier-Probe" (pre-existing text), no "Probe Woche" · match · tree device-r3-2.ax.json (screenshot device-r3-2.png, scratch only)
  - web 3. Week 3, Monday: add a unit, name "Vormittag " (trailing space), leave → expected 1 call; click in and leave → 0 further calls; after reload the field reads "Vormittag" · the unit was added as "Montag · Einheit 2". My first leave of "Vormittag " was not counted: the call counter had been lost by the reload in step 2 and was reinstalled only later, so that leave shows 0 in the count, not 1. To get a clean count I then emptied the name and left (1 call), typed "Vormittag " and left (1 call, total 2), clicked in and left (0 further calls, total stays 2). After reload the field reads "Vormittag"; the heading keeps saying "Einheit 2" · match, with the caveat above · tree device-r3-3.ax.json (screenshot device-r3-3.png, scratch only)
  - web 4. In that unit: type "Rest" into the name field, without leaving choose "Einheit löschen" and confirm → expected the unit gone, also after reload · I cleared the field first and typed "Rest" (the unit name was "Vormittag"). "Einheit löschen" opened a confirm dialog ("… komplett entfernen?"); I accepted it. The unit is gone, Monday has only the first unit, "Rest" is not on the page; after reload the state is the same · match · tree device-r3-4.ax.json (screenshot device-r3-4.png, scratch only)
Pending lanes: none (android, ios not in this pass)
Notes for the lead: the state at the end: plan Jost Böhm week 3 Monday has the note "Probe Woche" and week 1 of the block template "Probe Zeichen" has the name "Probe Einheit" (both as the brief expects); the day note and the other units are unchanged. The lead resets the stack. Ctrl+A in the note field did not select the whole text (only one character went), so I used the clear action for the rest; the save counts are unaffected. The fetch counter was reinstalled after each reload and after each page change.
Blocked tool calls: none (the `tab profile create` and `tab profile delete` commands and the `>` redirects into scratch ran without refusal)

## Dokumentationsbericht — ath-pz7.7 (Durchgang 2)
Did:
- `docs/aenderungen.md`, Zeile ath-pz7.7: ath-6m0u in einem Satz als behoben genannt und aus „Offen“ genommen; „Gerät: folgt“ ersetzt durch das Ergebnis (Chromium in iPad-Größe, Auswahl auch am Handy, Desktop, hell; alles wie erwartet; nicht auf einem echten iPad mit Safari gesehen). Offen: ath-xrmd, ath-f8ie, ath-q7hp. Die Zahlen (11 659 / 77 Prüfungen, 1 299 Proben) gestrichen, weil nach dem Fix nicht neu gezählt und die Zeile sonst zu lang.
- `docs/fehlerarchiv.md`: eine Zeile am Ende, Muster „Halb umgestellt (Zustand vs. nachgeladene Daten)“ (vorhanden). Enthält den Schlüssel ohne Woche, den Falschschreib in die falsche Woche, die erste Fassung, die gegen den älteren Stand der Seite verglich und ein schnelles Zurücknehmen verlor (critical-3, in frontend-4 mit Mutante am Bildschirm gesehen), und die Behebung.
- `ARCHITEKTUR.md`, Zeile „wie folgt ein Feld dem gespeicherten Stand?“: `components/plans/useServerFeld` samt `nimmFokus()`, wann er gilt und warum er sich von `StandInput` und `useFolgtProp` unterscheidet; fehlendes Test-Skript: ath-q7hp.
- `docs/grosses-update.md`: neu gezählt, nichts falsch, nichts geändert. 42 Migrationsdateien 0133–0174 (ohne Rückwege), abzüglich der sieben auf `main` (0137–0141, 0143, 0144) = 35; die Übersicht 2.1 hat 35 Zeilen mit Nummer (Zählung per grep), dazu ath-3uw ohne Datei. „34 ohne 0133“ stimmt damit.
Why: Wortlaut aus `useServerFeld.ts` (Kommentare, `verlassen`, `nimmFokus`), `PlanEditor.tsx` (Schlüssel `${week}-${unitNo}`), frontend-4, device-3 (Verdikt match, Chromium iPad quer 1180×820). Reports frontend-3, critical-3/4, device-1/2 nicht vollständig gelesen; die Zeile stützt sich auf frontend-4, device-3 und die Vorgabe der Aufgabe.
Checks: `node scripts/check.mjs migrations` GRUEN, `node scripts/check.mjs belege` GRUEN. Der Name `useServerFeld` / `nimmFokus` steht im Code (Datei gelesen; `components/`, nicht `lib/`, daher kein `git grep src/lib`).
Left for the lead: nichts als Status markiert. Falls die Zahlen der Prüfungen nach dem Fix gebraucht werden: `check.mjs zeichen` neu zählen.
Task summary (draft for the user): Jede Einheit in Plan und Vorlage trägt ein Zeichen (Vorschlag aus den Übungen, von Hand änderbar). Mit behoben: Notiz, Uhrzeit und Name wandern nicht mehr in die nächste Woche, ein schnell zurückgenommener Eintrag bleibt zurückgenommen. Zum Anklicken: Athletiktrainer, iPad quer, Plan- und Vorlagen-Editor, Wochenreiter wechseln mit offenem Feld. Gesehen nur in Chromium, nicht auf einem echten iPad mit Safari.
Questions raised: none
Blocked tool calls: none (Grep-Tool nicht vorhanden, mit `grep` per Bash ersetzt; die Bearbeitungen liefen als Python-Aufruf per Bash, ein Befehl je Datei-Gruppe)

### Endstand vor Gate B
- `node scripts/check.mjs -q` an decd7b2: GRÜN, tsc und 163 Testskripte (691,3 s).
- `next build` an 25c3030: Exit 0; danach nur Dokumentation geändert (decd7b2).
- `entwicklung` dbba1cd ist eingemischt; der Merge ergibt genau den geprüften Baum (cc0a393).
- Kein GitHub-Lauf (Kontingent, ath-ruq). Nur Chromium, kein echtes iPad mit Safari.

### Gate B
HG 30.12.2026: „Ja“ zu „Zeichen (ath-pz7.7) nach `entwicklung` übernehmen und hochladen“. Merge 63ee8ab (Baum cc0a393, gleich dem geprüften), auf GitHub bestätigt.
