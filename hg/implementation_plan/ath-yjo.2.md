# Implementation Plan — ath-yjo.2

## Task
Die Akte schreibt in der Datenbank nur, wer es in der App darf: Physio, Athletiktrainer, Admin. Und ein Werkzeug hält fest, dass jede Tabelle Zeilenrechte hat. Folds: ath-72i, ath-hl3 (beide h, Size S). ath-uca und ath-8ue: ath-yjo.3.

## Context
- **HG 28.12.2026 (Dialog):** erste Gruppe der Mängelliste „Rechte (Recommended)“; Gate A gibt der Lead nach der Gegenprüfung frei, Gate B bleibt bei HG.
- **Ursache ath-72i, gelesen:** `can_treat_player` (0078:19–25) fragt nur `coaches_team(pl.team_id)`: Admin oder jeder mit `staff_teams`-Zeile, ohne Rolle. Der Kommentar darüber sagt „Physio/AT der Mannschaft (staff_teams), nicht Trainer“. Keine spätere Migration ersetzt die Funktion (grep über `supabase/migrations`, 28.12.2026).
- **Regel der App, wörtlich** (`src/app/akte/actions.ts:15–18`): `// Rollen, die die Akte bearbeiten dürfen (Trainer: nur Notizen).` `function canTreatRole(p: Profile): boolean { return p.role === "physio" || p.role === "athletic_trainer" || p.role === "admin"; }`
- **Wer die Funktion fragt** (lokal in `pg_policies` gelesen, Stand 0161): elf `for all`-Schreibregeln (`anamnesis_records`, `injuries`, `injury_history`, `injury_phases`, `injury_todos`, `physio_recommendations`, `physio_sessions`, `rehab_goals`, `rehab_plan_checks`, `rehab_plan_items`, `rehab_test_results`), dazu `injury_notes_update`, `pain_reports_insert`, `pain_reports_update`. Keine Funktion ruft sie. `pain_reports` und `rehab_plan_checks` haben den Zweig `player_id = auth.uid()`: Der Athlet schreibt dort weiter.
- **Bleibt:** `injury_notes_insert` fragt `can_coach_player` (Trainer schreibt Notizen, so bietet es die App an). `coaches_team`, `can_view_player`, alle Leseregeln.
- **Lesen:** `for all`-Regeln zählen auch beim Lesen. Jeder Zweig von `can_treat_player` steht in `can_view_player`, also bleibt jede Lesemenge gleich, außer beim **eigenen** Datensatz eines Kontos mit `staff_teams`-Zeile und falscher Rolle (Athlet, oder Trainer als Subjekt einer Akte). Es verliert **neun** Tabellen: `injuries`, `physio_sessions`, `injury_phases`, `anamnesis_records`, `injury_history`, `rehab_test_results`, `injury_todos`, `rehab_goals` und `rehab_plan_items` (die Unterabfrage auf `injuries` läuft unter RLS). **Behalten:** `pain_reports`, `rehab_plan_checks`, `physio_recommendations`. Gewollt (0078: Athlet sieht die Akte nicht direkt); die App liest die Reha-Sicht des Athleten über den Dienstzugang.
- **ath-hl3:** lokal 83 Tabellen in `public`, alle mit RLS, keine Sichten (gezählt 28.12.2026). Kein Werkzeug hält das fest.
- **Nummer 0164:** 0162 und 0163 gehören ath-pz7.20 (Plan freigegeben).
- **Planprüfung** (critical, deep, concerns, `evidence/ath-yjo.2/planpruefung-1.md`): Regel, vierzehn Regeln auf dreizehn Tabellen und Reihenfolge bestätigt; alle Befunde übernommen. **Gate A: vom Lead freigegeben am 28.12.2026 nach HGs Nachtlauf-Antwort.**
- **Bleibt offen für HG, nicht Teil:** Drei der vierzehn Regeln sind auch für Physio und Athletiktrainer weiter als die App (ath-a3f, Klasse a); Befehle, die die App nie anbietet, etwa eine Verletzung löschen (ath-d1v). Diese Aufgabe stellt nur die Rolle richtig und lässt beides, wie es ist.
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
   - Selbstprüfung: genau die vierzehn genannten Regeln fragen die Funktion, sonst keine; Rumpf und Rechte wie erwartet; kein nicht interner Auslöser auf den dreizehn Tabellen und keine Funktion in `public`, die in eine davon schreibt (Muster 0161, Selbstprüfung 6).
   - Kommentar am Objekt: „behandelt: Akte schreiben; nie für Leseregeln“.
   - Kopf: Zählabfrage ohne Platzhalter, wie viele Konten je Rolle eine `staff_teams`-Zeile haben und wer ab 0164 die Akte nicht mehr schreibt. Dazu eine zweite: Einträge der Akte, deren Autor heute weder Physio noch Athletiktrainer noch Admin ist (`created_by` in neun Tabellen, `injury_notes.author_id`, `anamnesis_records.filled_by`), und Einträge, deren Subjekt kein Athlet ist. `pain_reports` und `rehab_plan_checks` haben keine Autorenspalte. Im Text: Das ist eine Untergrenze für Schreiben über die App; über die Schnittstelle ist der Autor frei wählbar, Ändern und Löschen hinterlassen keine Spur.
2. Rückweg `0164_rueckweg.sql`: Fassung aus 0078, Vorprüfung, Satz zur wieder offenen Lücke. Rückweg 0155 nach 0164 gibt PUBLIC und `anon` das Ausführrecht zurück: nennen; prüft der Rückweg 0164 den Rechtestand, läuft er vor dem Rückweg 0155.
3. `scripts/sicherheit/angriffe.mjs`, neuer Abschnitt:
   - Trainer mit `staff_teams`-Zeile: anlegen, ändern, löschen auf den elf Tabellen, ändern auf `injury_notes`, anlegen und ändern auf `pain_reports`. Dieselben Sätze als Physio und als Athletiktrainer erlaubt, ein Satz je Tabelle als Admin.
   - **Mannschaftsgrenze:** je Tabelle ein Angriff eines Physios oder Athletiktrainers **einer anderen Mannschaft** (ohne `staff_teams`-Zeile für die des Athleten) und eines Athletiktrainers nur mit `profiles.team_id`, gepaart mit demselben Satz als eigener Physio.
   - Die Erlaubt-Proben auf `pain_reports`, `rehab_plan_checks` und `injury_notes` (ändern) tragen den Zusatz „heute erlaubt, App bietet es nicht, ath-a3f“.
   - Trainer legt weiter eine Akte-Notiz an; Athlet schreibt weiter eigenen Schmerzbericht und hakt die eigene Reha ab.
   - Athlet mit `staff_teams`-Zeile: schreibt keine Akte und liest von der eigenen neun Tabellen nicht mehr, drei weiter (Liste oben).
   - **Die Sollzahl der roten Proben wird vor dem Lauf ohne 0164 aufgeschrieben**, dann gemessen.
   - Mutanten einzeln: Trainer in der Liste, Physio gestrichen, Athletiktrainer gestrichen, Admin gestrichen, nur `coaches_team`, **nur Rolle ohne Mannschaft**. Je die Probe nennen, die rot wird.
   - `messwerte-rechte.mjs` oder ein eigener Vergleich: Lesemengen der dreizehn Tabellen je Rolle vor und nach 0164. Ein Athlet und ein Trainer mit `staff_teams`-Zeile und eigenen Akte-Zeilen (auch `rehab_plan_checks`, die Demodaten haben keine) stehen als Probezeilen in der zurückgerollten Transaktion; der Vergleich muss **genau** den genannten Unterschied zeigen.
   - Laufzeit: eine Akte-Abfrage wie auf der Akte-Seite, alte und neue Funktion abwechselnd, zurückgerollt.
4. **ath-hl3**, `angriffe.mjs`: jede Tabelle in `public` (auch partitionierte und Partitionen) hat RLS; jede Sicht hat `security_invoker` (boolesch gelesen); eine materialisierte Sicht oder fremde Tabelle ist ein Fehler. **Eigene Transaktion**, getrennt von den absichtlichen `zz_`-Proben in Abschnitt 0, ohne Namensausnahme. Selbsttest zurückgerollt: Tabelle ohne RLS → rot, Sicht ohne → rot, Sicht mit `on` und mit `true` → grün. Zahl der geprüften Tabellen ausgeben, 0 ist ein Fehler. Unter „WAS SIE NICHT SIEHT“: eine Regel `using (true)`.
5. `docs/grosses-update.md`: 0164 nach 0155 und 0078, unabhängig vom Code und von 0161; Zeile in Schritt 1, die den Stand zeigt; Rückweg in 2.6; nach einem erneuten Lauf eines Teils von 0078 noch einmal (die ganze Datei bricht an `create policy` ab).
### Frontend / Backend
not needed for this task
### Critical
Review depth: deep — Rechte an Gesundheitsdaten, dazu eine Kontrolle.
Look at:
- 0164: niemand verliert, was die App ihm bietet (Physio, Athletiktrainer mit `staff_teams`, Admin, Athlet bei eigenen Schmerzberichten und Reha-Haken, Trainer bei Notizen); Athletiktrainer nur mit `profiles.team_id` durfte schon vorher nicht.
- Vollständigkeit: kein weiterer Schreibweg des Trainers in die Akte (Zeilenregeln, `security definer`-Funktionen, Trigger).
- Mannschaftsgrenze: fremder Physio und fremder Athletiktrainer je Tabelle.
- Lesen: gleich, außer dem genannten Fall.
- Vorprüfung, Selbstprüfung und Rückweg: brechen ab, bevor etwas geändert ist.
- Die Kontrolle auf Zeilenrechte: Klasse geschlossen oder welche Achsen offen.
### Update-docs
`ARCHITEKTUR.md` (`can_treat_player` neben `can_plan_team` und `can_enter_player`), `docs/aenderungen.md`, `docs/fehlerarchiv.md` (Kommentar versprach, was die Funktion nicht tat), `docs/datenschutz/gesundheitsdaten.md` (Schreibrechte der Akte).

## Sequencing
Storage → critical → Korrekturen → critical 2 → docs → Endlauf mit Datenbank von null. Die lokale Datenbank gehört dem Durchgang; Reset nur nach Rückfrage beim Lead.

## Controls per layer
- Datenbank: Angriffsproben mit Gegenproben; fangen eine zu weite und eine zu enge Liste.
- Migration: Vor- und Selbstprüfung; fangen einen anderen Ausgangsstand.
- App: Browser-Messung des Leads, Physio legt eine Verletzung mit Phase, Behandlung und Notiz an, Trainer eine Notiz.

## Acceptance criteria
- [ ] Trainer mit `staff_teams`-Zeile schreibt über die Schnittstelle keine der dreizehn Akte-Tabellen, außer eine Notiz anzulegen.
- [ ] Physio, Athletiktrainer, Admin und Athlet schreiben wie vorher (Proben je Tabelle); fremde Mannschaft bleibt gesperrt.
- [ ] Lesemengen gleich, außer dem genannten Fall.
- [ ] Neue Tabelle ohne RLS: rot, mit Selbsttest.
- [ ] Datenbank von null, `angriffe.mjs`, `pruefe.mjs`, alle Testskripte, `tsc`, `next build` grün.

## Risks & open questions
- Vermutung, ich kann sie nicht prüfen: ob es auf der echten Datenbank Trainer oder Athleten mit `staff_teams`-Zeile gibt. Die Zählabfrage im Kopf von 0164 sagt es.
- Zwei Fragen an HG, unabhängig von dieser Aufgabe: ath-a3f, ath-d1v.
