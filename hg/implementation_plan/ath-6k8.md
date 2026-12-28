# Implementation Plan — ath-6k8

## Task
Trainer und Admin tragen über die Schnittstelle nur noch ein, was die App ihnen anbietet. Drei Stellen sind heute weiter als die App (H1 bis H3 der Planprüfung ath-pow).

## Context
- **HG 28.12.2026:** „Ja, eigene Aufgabe (Recommended)“, Trainer und Admins über die Schnittstelle nur, was die App anbietet. Gate A dieses Plans liegt bei HG (nicht im Nachtauftrag).
- `evidence/ath-pow/planpruefung-1.md`, H1 bis H4: Herkunft, mit Zeilen.
- **Planprüfung 1** (deep: 2 b, 8 h), `evidence/ath-6k8/planpruefung-1.md`: eingearbeitet. Dort stehen die Zeilenangaben, die SQL-Vorschläge und die vollständige Liste der Schreiber.
- **Maßstab:** was die Server-Aktionen der App erlauben (wie `can_plan_team` in 0158). Eine Erfassungsseite hat der Admin nicht, seine Aktionen nehmen ihn aber an. **Frage H-A an HG:** Behält der Admin die Messwerte? Empfehlung: ja.
- `0161_physio_traegt_nicht_ein.sql` (ath-pow): `can_enter_player`, von 12 Schreibregeln und zwei Funktionen gefragt. Muster für Vorprüfung, Selbstprüfung, Rückweg und Abfragen.
- `src/lib/auth/teamZugangServer.ts` (`darfTeam`) und `src/lib/auth.ts` (`requireManager`, `requireAthleticTrainer`): was die App erlaubt. Vor dem Übersetzen wörtlich zitieren (Skill `migration`).
- **Was die App erlaubt, gelesen am 28.12.2026:**

| Wer | Tageswerte, Sprungtests, Submax-Tests | Position, Geburtsdatum, Größe | `injury_events` |
|---|---|---|---|
| Admin | ja, jeder Athlet | nein über die Funktionen (nur `requireAthleticTrainer`; seine Verwaltung schreibt mit dem Dienstzugang) | kein Schreiber in der App |
| Trainer | nur Mannschaft aus `profiles.team_id` | nein | kein Schreiber |
| Athletiktrainer | betreute Mannschaften | ja, betreute Mannschaften | kein Schreiber |

- **Bleibt anders als die App, bewusst:** Ein Athletiktrainer, der nur über `profiles.team_id` zugeordnet ist, darf in der App, in der Datenbank nicht (H4, schon vorher so; ein Verengen ist der Auftrag, kein Erweitern). Eigener Befund.
- **Nicht dabei:** Akte (ath-a3f, ath-d1v), Lesen, `can_coach_player` selbst, Akte-Notizen (ath-n0a).
- Findings gefaltet: keine. Ledger: beim Gate messen.

## Overall goal
Über die Schnittstelle kann ein Konto nur eintragen, was die Server-Aktionen der App ihm erlauben.

## Agent tasks
### Storage
1. **0165**, nach 0161 (Nummern 0162 und 0163 gehören ath-pz7.20, 0164 ath-yjo.2):
   - `can_enter_player(p)` neu: Admin für jeden Athleten; Trainer nur, wenn seine `profiles.team_id` die Mannschaft des Athleten ist; Athletiktrainer über `coaches_team`. Nie `null`. Die neun Regeln auf `daily_loads`, `cmj_tests` und `submax_hr_tests` bleiben, wie sie sind.
   - Eine zweite Funktion für Stammdaten (Ziel ist ein Athlet, `is_athletic_trainer()` und `can_manage_player(p)`; kein eigener Blick in `staff_teams`), gefragt von `set_player_position` und `set_player_meta`. Die Rümpfe sonst wörtlich, Absage weiter still (`0`, `'denied'`).
   - `injury_events`: die drei Schreibregeln fallen weg, Lesen bleibt. Dienstzugang unberührt.
   - Vorprüfung nimmt je Funktion drei Stände an (0115 bzw. 0156, 0161, eigener), bei `injury_events` ebenso (0064, 0161, eigener), sonst Abbruch. So bleibt 0165 nach einem erneuten 0115 oder 0122 der Weg zurück; 0161 bricht dann ab.
   - Selbstprüfung, Rückweg (vor dem Rückweg 0161), ausdrückliche Rechte (`anon` und PUBLIC nichts), Kommentare an allen drei Funktionen neu, Name der neuen Funktion in die Liste von `test-migrations.mjs`.
   - Laufzeit wie bei 0161 gemessen (Sammelspeichern, alt und neu abwechselnd).
2. Ohne Platzhalter für HG, vorher: Wie viele Trainer haben eine `staff_teams`-Zeile, und wie viele davon für eine andere Mannschaft als ihre `profiles.team_id` oder ganz ohne `team_id`? Wer `team_id` nicht gesetzt hat, kann in der App schon heute nicht eintragen. Dazu die Zahl der `injury_events` (nur Anzahl) und der Athletiktrainer, die nur über `profiles.team_id` zugeordnet sind. Wortlaut in der Planprüfung. Dazusagen: Wer früher geschrieben hat, zeigt keine Abfrage, die Tabellen haben keine Autorenspalte.
3. `angriffe.mjs` Abschnitt 10: Trainer über `staff_teams` wird vom Erlaubten zum Angriff; Trainer über `team_id`, Athletiktrainer und Admin bleiben Gegenprobe für die drei Messwert-Tabellen; Stammdaten nur Athletiktrainer; `injury_events` für alle ein Angriff. Neu als Angreifer: ein Athletiktrainer nur mit fremder Mannschaft (14 Proben) und „Athletiktrainer ändert die Größe eines Betreuers“. Mutanten, je mit Vorhersage: alte Funktion; Trainer ohne Mannschaftsvergleich; Stammdaten mit Admin; Athletiktrainer ohne Mannschaft, je in beiden Funktionen. Kopf von Abschnitt 10 berichtigen.
4. `messwerte-rechte.mjs --vergleichen`: Die Abweichungen, die kommen müssen, vor dem Einspielen Schlüssel für Schlüssel festlegen; jede andere ist ein Fehler, jede Leseabweichung auch. Kopf der Datei berichtigen.
5. `docs/grosses-update.md`: Reihenfolge, Abfragen, neue Zeile 0165 in Schritt 1; die Zeile 0161 so fassen, dass sie nach 0165 wahr bleibt; „nach jedem erneuten 0115 oder 0122 (dann erst 0156) 0165 noch einmal, nicht 0161“; Hinweis in 0161-C. Jede Zeile lokal vor und nach dem Rückweg belegen.
### Backend / Frontend
Not needed for this task: Die App ruft alle Wege schon mit der engeren Prüfung.
### Critical
Review depth: deep — Rechte auf Messwerten.
Look at:
- Die Tabelle oben stimmt mit jedem Schreiber der App überein; niemand verliert, was die App anbietet (auch der Import und der Kiosk am iPad).
- `can_enter_player` hat keinen weiteren Leser, der sich mit ändert.
- Reihenfolge und Rückweg zu 0156, 0160, 0161 und zu jedem erneuten Einspielen von 0115.
### Documentation
`ARCHITEKTUR.md` (zwei Zeilen: Messwerte, Stammdaten), `docs/aenderungen.md`, `docs/fehlerarchiv.md` nur bei einem Vorfall, `docs/datenschutz/gesundheitsdaten.md`.

## Controls per layer
- **Datenbank:** `angriffe.mjs` mit den Mutanten; Vergleich der Lesemengen.
- **App:** keine Änderung; dass die App weiter eintragen kann, belegen die Erlaubt-Proben mit denselben Rollen und Zuordnungen, nicht ein Klick im Browser. Offen genannt.

## Sequencing
Nach dem Merge von ath-pow. Storage, critical, docs.

## Acceptance criteria
- [ ] Ein Trainer mit `staff_teams`-Zeile trägt für eine Mannschaft, die nicht seine `profiles.team_id` ist, nichts mehr ein; für seine eigene wie bisher.
- [ ] Position, Geburtsdatum und Größe ändert über die beiden Funktionen nur ein Athletiktrainer der Mannschaft.
- [ ] `injury_events` lässt sich mit keinem angemeldeten Konto anlegen, ändern oder löschen, auch über keine Funktion (TRUNCATE: ath-88g); Lesen unverändert.
- [ ] Die Lesemengen aller Rollen sind gleich.
- [ ] Nach einem erneuten 0115 oder 0122 stellt 0165 den engen Stand wieder her; Schritt 1 des Fahrplans zeigt beides richtig.
- [ ] `angriffe.mjs`, `pruefe.mjs`, `tsc`, alle Testskripte und `next build` grün.
