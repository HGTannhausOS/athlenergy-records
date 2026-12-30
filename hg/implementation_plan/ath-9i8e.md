# Implementation Plan — ath-9i8e (mit ath-jskm, ath-j3gj)

## Task
Scheitert das Lesen von Kader, Mannschaften oder ACWR-Modell, zeigen Hub, Mannschaftsseite, Trainer- und Physio-Start heute leere oder falsche Ergebnisse. Sie sollen sagen, dass nicht alles geladen ist.

## Context
- HG 30.12.2026, Dialog vor der Nacht: „Wenn der Sprint durch ist, mit allen Kleinigkeiten tasks weitermachen“. Bauen und prüfen ja, der Merge wartet auf ein Ja. Kein eigener Plan-Review (HG 30.12.: „Ja und schneller“), der Diff wird geprüft.
- `buildTeamCockpit` (`src/lib/cockpit.ts:67-81`) verwirft die Fehler von `teams` und `profiles`. Aufrufer: `/hub/mannschaft/[teamId]`, `/trainer`, `/physio`.
- `staffTeams` (`src/lib/data/teams.ts:72`) verwirft seinen Fehler, die Startseite sagt dann „Noch keine Mannschaft“. Zwölf Aufrufstellen, auch über `teamContext` und `fallbackTeam`, darunter eine Server-Aktion mit dem Dienstzugang (`hub/actions.ts:123`).
- `teamAcwrModels` (`src/lib/acwrModel.ts:47`) rechnet bei einem Fehler still mit dem Standardmodell. Aufrufer: `lib/hub.ts`, `monitoring/export-actions.ts`. `teamAcwrModel` und `playerAcwrModel` haben denselben Fehler (Aufrufer: VBG-Export, ACWR, Validierung, Kader, Fortschritt) und werden mit umgestellt (Rückfrage backend 1).
- `lib/hub.ts` liest `profiles` und `training_plans` ohne Blättern (ath-j3gj). `selectIn` gibt es.
- Vorbild ist ath-cqk6: Zustand statt Leerwert, Protokoll mit Tabelle und festem Wort, „Nicht alles geladen“.
- Keine Migration. ath-kks (wartet auf HG) ändert `hub/mannschaft/[teamId]/page.tsx` ebenfalls: dort klein bleiben.

## Overall goal
Ein Lesefehler sieht nie aus wie „keine Mannschaft“, „keine Spieler“ oder ein gerechneter Wert.

## Agent tasks
### Frontend
Nach backend: Die Seiten zeigen den neuen Zustand mit den vorhandenen Bausteinen (Hinweiskarte, Satz „Nicht alles geladen“). Ohne Fehler sieht alles aus wie vorher.
### Backend
- Lader: `buildTeamCockpit`, `staffTeams`, `teamAcwrModels`, `teamAcwrModel`, `playerAcwrModel` melden einen Lesefehler als eigenen Zustand. Kein Aufrufer liest ihn als leer.
- `hub.ts`: `profiles` und `training_plans` geblättert, mit fester Sortierung.
- Tests mit kaputten Fassungen; Budgetzeilen gemessen.
### Storage
not needed for this task
### Critical
Review depth: standard — zwölf Aufrufstellen.
Look at:
- jede Aufrufstelle — Fehler wird nicht zu leer.
- `hub/actions.ts` — ein Lesefehler erweitert nie eine Berechtigung.
- ACWR — kein Wert mit falschem Modell.
### Device check
Lanes: web, Port 3123. Hub, Mannschaft, Trainer, Physio im Normalfall wie vorher. Die Fehlerzustände zeichnet frontend einmal erzwungen.
### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/grosses-update.md` (nur Code).

## Controls per layer
- **Lader:** Tests, in denen jede Abfrage einzeln scheitert, und eine Attrappe, die bei 1 000 Zeilen abschneidet.
- **Oberfläche:** Normalfall durch device, Fehlerfall durch frontend.

## Sequencing
backend → frontend → critical → device → docs. Merge erst nach HGs Ja.
