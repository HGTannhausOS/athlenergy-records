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
