# Implementation Plan — ath-yjo.2

## Task
Die Akte schreibt in der Datenbank nur, wer es in der App darf: Physio, Athletiktrainer, Admin. Und drei Prüfwerkzeuge für Rechte bekommen die Zähne, die ihnen fehlen. Folds: ath-72i, ath-hl3, ath-uca, ath-8ue (alle h, Size S).

## Context
- **HG 28.12.2026 (Dialog):** erste Gruppe der Mängelliste „Rechte (Recommended)“; Gate A gibt der Lead nach der Gegenprüfung frei, Gate B bleibt bei HG.
- **Ursache ath-72i, gelesen:** `can_treat_player` (0078:19–25) fragt nur `coaches_team(pl.team_id)`: Admin oder jeder mit `staff_teams`-Zeile, ohne Rolle. Der Kommentar darüber sagt „Physio/AT der Mannschaft (staff_teams), nicht Trainer“. Keine spätere Migration ersetzt die Funktion (grep über `supabase/migrations`, 28.12.2026).
- **Regel der App, wörtlich** (`src/app/akte/actions.ts:15–18`): `// Rollen, die die Akte bearbeiten dürfen (Trainer: nur Notizen).` `function canTreatRole(p: Profile): boolean { return p.role === "physio" || p.role === "athletic_trainer" || p.role === "admin"; }`
- **Wer die Funktion fragt** (lokal in `pg_policies` gelesen, Stand 0161): elf `for all`-Schreibregeln (`anamnesis_records`, `injuries`, `injury_history`, `injury_phases`, `injury_todos`, `physio_recommendations`, `physio_sessions`, `rehab_goals`, `rehab_plan_checks`, `rehab_plan_items`, `rehab_test_results`), dazu `injury_notes_update`, `pain_reports_insert`, `pain_reports_update`. Keine Funktion ruft sie. `pain_reports` und `rehab_plan_checks` haben den Zweig `player_id = auth.uid()`: Der Athlet schreibt dort weiter.
- **Bleibt:** `injury_notes_insert` fragt `can_coach_player` (Trainer schreibt Notizen, so bietet es die App an). `coaches_team`, `can_view_player`, alle Leseregeln.
- **Lesen:** `for all`-Regeln zählen auch beim Lesen. Jeder Zweig von `can_treat_player` steht heute in `can_view_player`. Acht der elf Leseregeln schließen aber den Athleten selbst aus (`auth.uid() <> player_id`): Ein Athlet mit übriggebliebener `staff_teams`-Zeile liest heute über die Schreibregel seine eigene Akte. Das endet mit dieser Änderung. Gewollt (0078: Athlet sieht die Akte nicht direkt), muss aber gemessen und genannt werden.
- **ath-hl3:** lokal 83 Tabellen in `public`, alle mit RLS, keine Sichten (gezählt 28.12.2026). Kein Werkzeug hält das fest.
- **ath-uca / ath-8ue:** `scripts/test-migrations.mjs` Abschnitt 2/3. (a) `grant execute` wird in irgendeiner Datei gesucht. (b) Namen mit `can_`, `is_`, `coaches_` werden ganz übersprungen, auch die Prüfung des festen `search_path`. (c) Der geprüfte Block reicht bis zur nächsten `create or replace function`: Ein Prüfname in einer Regel **hinter** dem Rumpf zählt als Rechteprüfung der Funktion.
- **Nummer 0164:** 0162 und 0163 gehören ath-pz7.20 (Plan freigegeben).
- Vorbilder: 0158 (`can_plan_team`), 0161 (`can_enter_player`), je mit Vorprüfung, Selbstprüfung, Rückweg, Angriffsproben und Gegenproben.
- Zweig: steht auf ath-pow (0161), dieses auf ath-04b.
- Nicht Teil: ath-6k8 (Trainer über `staff_teams` bei Messwerten, eigene Aufgabe), ath-0gi, Wortliste in `pruefe.mjs` Q2 (benannt).

## Overall goal
Drei Rechte-Fragen, drei Funktionen, jede mit Positivliste nach der App: planen, eintragen, behandeln.

## Agent tasks
### Storage
1. Migration **0164**, eine Transaktion, `lock_timeout`:
   - `can_treat_player(p uuid)` per `create or replace` (Signatur, `stable`, `security definer`, fester `search_path` wie bisher): Rolle in `('physio','athletic_trainer','admin')` **und** `coaches_team` für die Mannschaft des Athleten. Form wie `can_enter_player`, kann nie `null` werden. `canTreatRole` im Kopf wörtlich zitiert.
   - Rechte ausdrücklich: EXECUTE für `authenticated` und `service_role`, nichts für PUBLIC und `anon`.
   - Vorprüfung mit eigenen Meldungen: Rumpf wie 0078 oder schon wie 0164; 0155 lief.
   - Selbstprüfung: genau die vierzehn genannten Regeln fragen die Funktion, sonst keine; Rumpf und Rechte wie erwartet.
   - Kommentar am Objekt: „behandelt: Akte schreiben; nie für Leseregeln“.
   - Kopf: Zählabfrage ohne Platzhalter, wie viele Konten je Rolle eine `staff_teams`-Zeile haben und wer ab 0164 die Akte nicht mehr schreibt. Dazu eine zweite, falls die Tabellen es hergeben: Einträge der Akte, deren Autor heute Trainer oder Athlet ist (`created_by` u. ä.); je Tabelle prüfen, ob es eine Autorenspalte gibt, und die ohne nennen.
2. Rückweg `0164_rueckweg.sql`: Fassung aus 0078, Vorprüfung, Satz zur wieder offenen Lücke. Zusammenspiel mit den Rückwegen 0155, 0158 und 0161 lesen und nennen.
3. `scripts/sicherheit/angriffe.mjs`, neuer Abschnitt:
   - Trainer mit `staff_teams`-Zeile: anlegen, ändern, löschen auf den elf Tabellen, ändern auf `injury_notes`, anlegen und ändern auf `pain_reports`. Dieselben Sätze als Physio und als Athletiktrainer erlaubt, ein Satz je Tabelle als Admin.
   - Trainer legt weiter eine Akte-Notiz an; Athlet schreibt weiter eigenen Schmerzbericht und hakt die eigene Reha ab.
   - Athlet mit `staff_teams`-Zeile: schreibt keine Akte und liest die eigene nicht.
   - **Die Sollzahl der roten Proben wird vor dem Lauf ohne 0164 aufgeschrieben**, dann gemessen.
   - Mutanten einzeln: Trainer in der Liste, Physio gestrichen, Admin gestrichen, nur `coaches_team`. Je die Probe nennen, die rot wird.
   - `messwerte-rechte.mjs` oder ein eigener Vergleich: Lesemengen der vierzehn Tabellen je Rolle vor und nach 0164 gleich, außer dem genannten Athleten mit `staff_teams`-Zeile.
4. **ath-hl3**, `angriffe.mjs` Abschnitt 0: jede Tabelle (auch partitionierte) in `public` hat RLS; jede Sicht hat `security_invoker`. Selbsttest in einer zurückgerollten Transaktion: Tabelle ohne RLS → rot, Sicht ohne `security_invoker` → rot. Zahl der geprüften Tabellen ausgeben, 0 ist ein Fehler.
5. **ath-uca, ath-8ue**, `scripts/test-migrations.mjs` Abschnitt 2/3:
   - Der Rumpf einer Funktion endet am schließenden Dollar-Zitat; was dahinter steht, zählt nicht als Prüfung.
   - Hilfsfunktionen sind eine Liste mit Grund, kein Namensmuster; befreit wird nur die Rechteprüfung, nie der feste `search_path`. Eine neue `can_…`-Funktion ohne Eintrag wird rot.
   - `grant execute`: Es muss nach dem letzten `drop function` derselben Funktion stehen (gleiche oder spätere Datei). `create or replace` behält die Rechte und verlangt keins.
   - Selbsttest wie Abschnitt 4 bis 6: heile Fassung still, je Form eine kaputte mit der erwarteten Meldung, dazu eine Mutante an einer Kopie echter Migrationen.
   - Werden dabei alte Dateien rot: einzeln belegen, ob es ein echter Fehler ist (heutigen Stand in der lokalen Datenbank lesen). Alte Migrationen werden nicht geändert; eine begründete Ausnahme nennt Datei und Grund.
6. `docs/grosses-update.md`: 0164 nach 0155 und 0078, unabhängig vom Code und von 0161; Zeile in Schritt 1, die den Stand zeigt; Rückweg in 2.6; nach jedem erneuten 0078 noch einmal.
### Frontend / Backend
not needed for this task
### Critical
Review depth: deep — Rechte an Gesundheitsdaten, dazu drei Kontrollen.
Look at:
- 0164: niemand verliert, was die App ihm bietet (Physio, Athletiktrainer mit `staff_teams`, Admin, Athlet bei eigenen Schmerzberichten und Reha-Haken, Trainer bei Notizen); Athletiktrainer nur mit `profiles.team_id` durfte schon vorher nicht.
- Vollständigkeit: kein weiterer Schreibweg des Trainers in die Akte (Zeilenregeln, `security definer`-Funktionen, Trigger).
- Lesen: gleich, außer dem genannten Fall.
- Vorprüfung, Selbstprüfung und Rückweg: brechen ab, bevor etwas geändert ist.
- Die drei Kontrollen: Klasse geschlossen oder welche Achsen offen; keine Ausnahme ohne belegten Grund.
### Update-docs
`ARCHITEKTUR.md` (`can_treat_player` neben `can_plan_team` und `can_enter_player`), `docs/aenderungen.md`, `docs/fehlerarchiv.md` (Kommentar versprach, was die Funktion nicht tat), `docs/datenschutz/gesundheitsdaten.md` (Schreibrechte der Akte).

## Sequencing
Storage (Migration, Proben) → Storage prüft die Kontrollen (Punkt 4 und 5, eigener Commit) → critical → Korrekturen → critical 2 → docs → Endlauf mit Datenbank von null. Die lokale Datenbank gehört dem Durchgang; Reset nur nach Rückfrage beim Lead.

## Controls per layer
- Datenbank: Angriffsproben mit Gegenproben; fangen eine zu weite und eine zu enge Liste.
- Migration: Vor- und Selbstprüfung; fangen einen anderen Ausgangsstand.
- Dateien: `test-migrations`; fängt fehlende Rechte und fehlenden `search_path` in neuen Dateien, nicht dynamisches SQL.
- App: Browser-Messung des Leads, Physio legt eine Verletzung mit Phase, Behandlung und Notiz an, Trainer eine Notiz.

## Acceptance criteria
- [ ] Trainer mit `staff_teams`-Zeile schreibt über die Schnittstelle keine der dreizehn Akte-Tabellen, außer eine Notiz anzulegen.
- [ ] Physio, Athletiktrainer, Admin und Athlet schreiben wie vorher (Proben je Tabelle).
- [ ] Lesemengen gleich, außer dem genannten Fall.
- [ ] Neue Tabelle ohne RLS, neue Hilfsfunktion ohne `search_path`, verlorenes Ausführrecht: je rot, mit Selbsttest.
- [ ] Datenbank von null, `angriffe.mjs`, `pruefe.mjs`, alle Testskripte, `tsc`, `next build` grün.

## Risks & open questions
- Vermutung, ich kann sie nicht prüfen: ob es auf der echten Datenbank Trainer oder Athleten mit `staff_teams`-Zeile gibt. Die Zählabfrage im Kopf von 0164 sagt es.
- Keine Frage an HG.
