# Implementation Plan — ath-pow

## Task
Ein Physio kann über die Schnittstelle keine Tageswerte, Tests, Verletzungsereignisse der Auswertung und keine Stammdaten mehr ändern. Alles, was die App ihm anbietet (Akte, Termine), bleibt. Lesen bleibt gleich.

## Context
- **HG 28.12.2026 (Dialog):** „Nur was die App ihm bietet (Recommended)“. **Nachtlauf:** „Ja, nach der Gegenprüfung (Recommended)“ — der Lead gibt den Plan nach der Planprüfung frei; Gate B bleibt bei HG.
- **Ursache:** `can_coach_player` (0015) gilt für Trainer der Mannschaft und über `coaches_team` für jeden in `staff_teams`, also auch Physios. Lokal gelesen, 28.12.2026, Schreibregeln darüber: `daily_loads` (insert, update, delete), `cmj_tests` (drei), `submax_hr_tests` (drei), `injury_events` (`for all`), `injury_notes_insert`, `vbg_consents_write` (fällt mit ath-04b). Funktionen: `set_player_position` (0115), `set_player_meta` (0122, 0156).
- **App, gelesen:** Tageswerte, CMJ, Submax, Import, Position und Stammdaten laufen über `requireManager` und ähnliche Prüfungen, der Physio kommt nicht hinein. `injury_events` schreibt keine Stelle in `src`. `injury_notes` schreibt der Physio in der Akte: **bleibt**.
- **`can_coach_player` bleibt unverändert** (Leserechte, Akte-Notizen, `betreute_spieler`).
- Vorbild: 0158 (ath-cs5) mit Angriffsproben und Gegenproben. `can_plan_team` passt nicht: Es schließt den Trainer aus, der Tageswerte eintragen darf.
- Ledger: Durchgang ath-5sf läuft am 28.12.2026.

## Overall goal
Was die Oberfläche einer Rolle nicht anbietet, lehnt auch die Datenbank ab.

## Agent tasks
### Storage
1. Migration **0161**, eine Transaktion: neue Funktion `can_enter_player(p uuid)` = `can_coach_player(p)` **und** Rolle in (`trainer`, `athletic_trainer`, `admin`); aufzählen statt Physio ausschließen, damit eine neue Rolle nicht still schreiben darf. `stable`, `security definer`, `search_path` fest, Ausführrecht ausdrücklich. Die zehn Schreibregeln der vier Tabellen darauf umstellen, Bedingung sonst wortgleich. `set_player_position` und `set_player_meta`: letzte Fassung wörtlich, nur die Rechteprüfung tauschen. Selbstprüfung: keine Schreibregel außer `injury_notes_insert` nutzt noch `can_coach_player`; nach ath-04b auch nicht `vbg_consents`.
2. `injury_events` `for all` deckt auch Lesen: vor dem Umbau messen, ob die Leseregel daneben dieselben Zeilen gibt; der Physio darf danach nicht weniger lesen.
3. Rückweg mit dem Satz, dass er die Lücke öffnet.
4. `angriffe.mjs`: Physio bei der eigenen Mannschaft: anlegen, ändern, löschen je Tabelle, beide Funktionen → abgewiesen; Trainer, Athletiktrainer, Admin → gehen weiter; Physio liest gleich viel; Physio-Notiz in der Akte geht. Jede Probe braucht eine vorhandene Zeile der eigenen Mannschaft. Gegenprobe am Stand davor: welche werden rot.
5. Laufzeit einer Tageswerte-Speicherung für einen ganzen Kader vorher/nachher (Funktion je Zeile).
6. `docs/grosses-update.md`: unabhängig vom Code, nach 0160; Vorabfrage ohne Platzhalter: Betreuer je Rolle in `staff_teams`, Anzahl mit unbekannter Rolle.
### Frontend / Backend
not needed for this task
### Critical
Review depth: deep — Rechte an Gesundheitsdaten.
Look at:
- Vollständigkeit: jeder Schreibweg eines Physios über Zeilenregeln und `security definer`-Funktionen, auch Trigger — keiner übrig außer dem, was die App ihm bietet.
- Trainer (über `profiles.team_id` und über `staff_teams`), Athletiktrainer (auch nur `profiles.team_id`), Admin: niemand verliert, was die App ihm anbietet.
- Die beiden Funktionen gegen ihre letzte Fassung (0156), nicht gegen 0115/0122.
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
