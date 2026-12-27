# Implementation Plan — ath-cs5

## Task
Ein Physio kann über die Schnittstelle keine Trainingspläne, Sätze, Diagnostik, Blöcke, Gruppen und Einstellungen mehr ändern oder löschen. Die App bietet es ihm schon heute nicht an.

## Context
- **HG 27.12.2026 (Dialog):** „Ja, verbieten (Recommended)“; gefragt war nach Trainingstagen. Umfang (Gate A, freigegeben): „Alles schließen (Recommended)“.
- **Ursache:** `can_manage_player` (0015) ruft `coaches_team`, und das fragt nur, ob jemand in `staff_teams` steht. Dort stehen auch Physios.
- Planprüfung (critical, concerns, `evidence/ath-cs5/planpruefung-1.md`): Endstand aller Regeln abgespielt; alle Befunde übernommen. Das Kriterium „Alle anderen Rollen unverändert“ ist **gestrichen**: Ein Trainer mit veralteter Zeile in `staff_teams` soll das Recht verlieren.
- **Umfang:** die zwölf Tabellen über `can_manage_player` (`training_plans`, `_days`, `_exercises`, `_exercise_alternatives`, `_logs`, `_notes`, `_sessions`, `exercise_selections`, `exercise_settings`, `estimated_1rm`, `diagnostics`, `load_entries`); die Schreibregeln über `coaches_team` (`training_blocks`, `training_groups`, `group_members`, `match_days`, `monitoring_config`, `report_*`, `team_focus_exercises`, `team_load_config`, `tracker_*`); die Funktion `setze_tageswerte_einrichtung` (0151), die an den Regeln vorbei schreibt.
- **Bleibt:** `physio_*` (Sprechzeiten, Termine), alle Akte-Tabellen, `coaches_team`, `can_view_player`, `can_treat_player`, `can_coach_player` (trägt Leserechte und Akte-Notizen).
- **Nicht Teil, eigene Befunde:** Wege über `can_coach_player` (`daily_loads`, `cmj_tests`, `submax_hr_tests`, `injury_events`, `set_player_position`, `set_player_meta`); `vbg_consents`.
- Die App verlangt `requireManagerWrite`: `role === "admin" || role === "athletic_trainer"` (`src/lib/auth.ts`).
- Ledger: N 29/60 · Durchgang am 28.12.2026.

## Overall goal
Schreibrechte in der Datenbank folgen der Rolle, die die App verlangt. Leserechte ändern sich für niemanden.

## Agent tasks
### Storage
1. Zuerst je Tabelle und Funktion des Umfangs nachsehen, ob ein Weg des Physios sie schreibt (critical: keiner); Ergebnis in den Bericht.
2. Migration **0158**: **eine** Hilfsfunktion je Mannschaft als Positivliste: Admin, oder Athletiktrainer mit Zeile in `staff_teams` (Zitat aus `auth.ts` im Kommentar). `can_manage_player`, die `coaches_team`-Schreibregeln und `setze_tageswerte_einrichtung` (Trainer-Zweig unverändert) rufen sie. `for all` nur dort aufteilen, wo die Leseregel danach nachweislich gleich bleibt.
3. `security definer`, `search_path`, ausdrückliche Rechte. Laufzeit der Wochenkopie vorher/nachher.
4. **Beleg „sonst nichts geändert“:** `scripts/sicherheit/messwerte-rechte.mjs` um die fehlenden Tabellen ergänzen, vor 0158 aufnehmen, danach vergleichen, je Rolle und Tabelle. Erwartet: nur die Schreibspalten des Physios.
5. `angriffe.mjs`: Physio je Tabelle und über die Funktion als Angriff; Akte-Notiz, Sprechzeit und Termin gehen weiter. Gegenprobe ohne 0158 rot. Alten Kommentar berichtigen.
6. Rückweg; Zählabfrage aller Rollen in `staff_teams`; `docs/grosses-update.md`: nach 0151–0157, zum Code beliebig; Leserechte auch im Stand der echten Datenbank vor 0153.
### Backend
not needed for this task
### Frontend
not needed for this task
### Critical
Review depth: deep — Zeilenrechte.
Look at:
- 0158 — jede Schreibregel des Umfangs, auch über Funktionen; keine Leseregel verändert; niemand erhält ein Recht neu.
- Der Vergleich je Rolle — kann er rot werden, deckt er alle Tabellen des Umfangs.
### Device check
Lanes: web. Physio (iPad quer): Startseite, Akte öffnen, Notiz anlegen, Behandlung eintragen, Sprechzeit und Termin anlegen → wie vorher. Athletiktrainer: Übung im Plan ändern, Block öffnen → wie vorher. (Lead misst.)
### Documentation
`ARCHITEKTUR.md` (neue Zeile „Wer darf in der Datenbank planen?“), `docs/aenderungen.md`, `docs/grosses-update.md`, `docs/fehlerarchiv.md`.

## Controls per layer
- **Datenbank:** Vergleich je Rolle und Tabelle, dazu die Angriffsproben. **App:** Durchgang. **Echte Datenbank:** nur HGs Zählabfrage.

## Sequencing
Storage, critical, Messung, docs. Danach ath-dh4 (eine lokale Datenbank).

## Acceptance criteria
- [ ] Der Physio kann in keiner Tabelle des Umfangs schreiben, auch nicht über eine Funktion.
- [ ] Athletiktrainer und Admin schreiben wie vorher, der Trainer über seine Mannschaft wie vorher, der Athlet wie vorher.
- [ ] Leserechte aller Rollen unverändert; niemand erhält ein Schreibrecht neu.
- [ ] Physio liest, behandelt, notiert und plant Termine wie vorher.
- [ ] angriffe.mjs, Datenschutz-Prüfung, tsc, alle Testskripte und next build grün.
