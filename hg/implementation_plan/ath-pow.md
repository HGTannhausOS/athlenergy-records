# Implementation Plan — ath-pow

## Task
Ein Physio kann über die Schnittstelle keine Tageswerte, Tests, Verletzungsereignisse der Auswertung und keine Stammdaten mehr ändern. Alles, was die App ihm anbietet (Akte, Termine), bleibt. Lesen bleibt gleich.

## Context
- **HG 28.12.2026 (Dialog):** „Nur was die App ihm bietet (Recommended)“. **Nachtlauf:** „Ja, nach der Gegenprüfung (Recommended)“ — der Lead gibt den Plan nach der Planprüfung frei; Gate B bleibt bei HG.
- **Ursache:** `can_coach_player` (0015) gilt für Trainer der Mannschaft und über `coaches_team` für jeden in `staff_teams`, also auch Physios. Lokal gelesen, 28.12.2026, Schreibregeln darüber: `daily_loads` (insert, update, delete), `cmj_tests` (drei), `submax_hr_tests` (drei), `injury_events` (`for all`), `injury_notes_insert`, `vbg_consents_write` (fällt mit ath-04b). Funktionen: `set_player_position` (0115), `set_player_meta` (0122, 0156).
- **App, gelesen:** Tageswerte, CMJ, Submax, Import, Position und Stammdaten laufen über `requireManager` und ähnliche Prüfungen, der Physio kommt nicht hinein. `injury_events` schreibt keine Stelle in `src`. `injury_notes` schreibt der Physio in der Akte: **bleibt**.
- **`can_coach_player` bleibt unverändert** (Leserechte, Akte-Notizen, `betreute_spieler`).
- Vorbild: 0158 (ath-cs5) mit Angriffsproben und Gegenproben. `can_plan_team` passt nicht: Es schließt den Trainer aus, der Tageswerte eintragen darf.
- **Planprüfung** (critical, deep, concerns, `evidence/ath-pow/planpruefung-1.md`): Liste der Schreibwege vollständig bestätigt, alle Befunde übernommen. **Gate A: vom Lead freigegeben am 28.12.2026 nach HGs Nachtlauf-Antwort.**
- **Bleibt offen für HG, als Befunde festgehalten, nicht Teil:** Trainer mit Zeile in `staff_teams` (H1); Stammdaten über die Schnittstelle auch für Trainer und Admin, die App bietet sie nur dem Athletiktrainer (H2); `injury_events` hat in der App keinen Schreiber (H3); Trainer mit `staff_teams`-Zeile schreibt die Akte.
- Ob ein Physio die vier Tabellen je geändert hat, kann keine Abfrage zeigen: Es gibt keine Autorenspalte.
- Ledger: Durchgang ath-5sf läuft am 28.12.2026.

## Overall goal
Was die Oberfläche einer Rolle nicht anbietet, lehnt auch die Datenbank ab.

## Agent tasks
### Storage
1. Migration **0161**, eine Transaktion, Muster 0158.
   - `can_enter_player(p uuid)`: ein einziges `select exists (… Rolle in ('trainer','athletic_trainer','admin')) and public.can_coach_player(p)`, kann nie `null` werden. Rollenliste ist `MANAGER_ROLES` (`src/lib/auth.ts:84`), im Kopf wörtlich zitiert. `stable`, `security definer`, fester `search_path`, Rechte ausdrücklich.
   - Vorprüfung mit eigenen Meldungen: neun Regeln wie nach 0153; Rumpf von `set_player_meta` wie 0156 und von `set_player_position` wie 0115 (oder schon 0161); `vbg_consents_write` weg (0160). Kein `drop policy if exists`.
   - Zehn Schreibregeln umstellen; `injury_events_write` (`for all`) in anlegen, ändern, löschen teilen.
   - Beide Funktionen: letzte Fassung wörtlich, nur die Rechteprüfung tauschen.
   - Kommentare an `can_coach_player` („betreut: Lesen, Akte-Notiz; nie für Schreibregeln auf Messwerten“), `can_enter_player`, `set_player_position`.
   - Selbstprüfung über **alle** Regeln in `public` mit `cmd <> 'SELECT'`: außer `injury_notes_insert` nennt keine mehr `can_coach_player`.
2. Rückweg wie 0158: Vorprüfung, `lock_timeout`, `can_enter_player` ohne `cascade`, Satz zur Lücke.
3. `angriffe.mjs`: **Sollzahl vorher: 14 Physio-Angriffe** (4 Tabellen × 3, 2 Funktionen), alle rot ohne 0161, alle grün mit; keine Erlaubt-Probe rot. Die Funktionen werfen beim Abweisen **nicht** (`'denied'` bzw. `0`): Rückgabewert filtern **und** den Wert zurücklesen, sonst kann die Probe nicht scheitern. Trainer (über `team_id` und `staff_teams`), Athletiktrainer, Admin gehen weiter; Physio liest gleich viel und schreibt Akte-Notiz.
4. Drei Mutanten der Funktion einzeln: Physio in der Liste; Trainer gestrichen; Rumpf nur `can_coach_player`. Je die Probe nennen, die rot wird. `messwerte-rechte.mjs --vergleichen` vor/nach: Abweichungen nur beim Physio.
5. Laufzeit einer Tageswerte-Speicherung für einen ganzen Kader vorher/nachher.
6. `docs/grosses-update.md`: nach 0153, 0155, 0156 und 0160, unabhängig vom Code. **Nach jedem erneuten 0115, 0122 oder 0156 und nach Rückweg 0153 + 0153 noch einmal**; Rückwege: erst 0161, dann 0153 oder 0156; Zeile in Schritt 1, die ein halb aufgehobenes 0161 als false zeigt; Abbruch von 0153/0156 nach 0161 ist erwartet. Vorabfragen aus der Planprüfung (Befund zur Abfrage), geprüft.
### Frontend / Backend
not needed for this task
### Critical
Review depth: deep — Rechte an Gesundheitsdaten.
Look at:
- Vollständigkeit: jeder Schreibweg eines Physios über Zeilenregeln und `security definer`-Funktionen, auch Trigger — keiner übrig außer dem, was die App ihm bietet.
- Trainer (über `profiles.team_id` und über `staff_teams`), Athletiktrainer (auch nur `profiles.team_id`), Admin: niemand verliert, was die App ihm anbietet.
- Die beiden Funktionen gegen ihre letzte Fassung: `set_player_meta` 0156, `set_player_position` 0115.
- Der Weg im Fahrplan: Kein Schritt hebt 0161 still wieder auf.
### Device check
Keine sichtbare Änderung. Der Lead prüft im Browser: Trainer speichert einen Tageswert, Athletiktrainer einen CMJ-Test und eine Größe.
### Documentation
`ARCHITEKTUR.md` (wer darf eintragen), `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/datenschutz/gesundheitsdaten.md`.

## Controls per layer
- **Datenbank:** Angriffsproben je Rolle mit Gegenprobe. **App:** Durchgang im Browser. **Echte Datenbank:** nur HGs Abfrage.

## Sequencing
Nach dem Storage-Durchgang von ath-04b (Migrationsnummer, `angriffe.mjs`, `grosses-update.md`); Branch auf ath-04b.

## Acceptance criteria
- [ ] Physio kann über die Schnittstelle in den vier Tabellen und mit beiden Funktionen nichts ändern.
- [ ] Physio liest dasselbe wie vorher und schreibt Akte, Notizen und Termine wie vorher.
- [ ] Trainer, Athletiktrainer und Admin schreiben wie vorher.
- [ ] Angriffsproben, Datenschutz-Prüfung, tsc, alle Testskripte und next build grün.
