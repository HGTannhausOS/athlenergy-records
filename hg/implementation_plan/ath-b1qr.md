# Implementation Plan — ath-b1qr (mit ath-1648, ath-8vw2)

## Task
Rest der Aufräumarbeit aus ath-9i8e. An mehreren Stellen sieht ein Lesefehler noch aus wie „keine Daten“, und der Hub zählt archivierte Pläne als Plan.

## Context
- HG 30.12.2026: alle Fehler in den Sprint `sprint-3012` übernommen, Plan und Gate A je Aufgabe. Gebündelt, weil sie dieselben Lader und Seiten anfassen. **ath-257h ist herausgenommen** (critical, Plan-Runde 1): kein Lesefehler, sondern eine Modellfrage mit sichtbarer Gestaltung (welche Zahl mit welchem Modell, Spieler ohne Mannschaft); eigene Aufgabe mit Varianten.
- Vorbild ist ath-9i8e: `null` heißt „nicht lesbar“, das Protokoll nennt nur Tabelle und festes Wort, die Seite zeigt `NichtGeladenKarte`.
- Alle Stellen gelesen (d082222, critical an 15f92dd), keine nachgestellt:
  - `lib/monitoringTeam.ts:141` verwirft den Fehler von `monitoring_config`: alle Verfahren gelten als aus, das Modell als gekoppelt. Aufrufer: `lib/cockpit`, `lib/blocks/blockMonitoring`, Monitoring-Übersicht, Einzelplan (`admin/plans/[planId]`).
  - `lib/briefing/load.ts:470` liest `monitoring_config` für das Briefing ebenso.
  - `lib/cockpit.ts:121-137`: Fehler von `daily_loads` und `match_days` werden zu „keine Last“ und „kein Spiel“.
  - `monitoring/export-actions.ts`: `profiles` nicht lesbar ergibt eine leere Datei; der Kader wird ohne Blättern gelesen.
  - `hub/mannschaft/[teamId]/kader/page.tsx`: `profiles` und `training_plans` ohne Fehlerprüfung und ohne Blättern.
  - `lib/data/teams.ts`: `staffTeamIds` (vier Aufrufer) und `teamLink` (vier Seiten) verwerfen den Fehler. Folge: „gehört dir nicht“ oder Seite 404.
  - `lib/hub.ts` `getAtClubs` und `resolveActiveClub` (9 Aufrufer), `hub/actions.ts` `activeClubOf`, `setActiveClub`, `ownsTeam` (12 Aufrufe), `mannschaftenUndVereine`: Folge „Kein aktiver Verein“, „Keine Berechtigung“, eine Umleitung zur Vereinswahl oder gar nichts. `PlansTab`, `admin/templates/[templateId]` und `admin/live` lesen „kein aktiver Verein“ als „alle Vereine“: Ein Lesefehler schaltet dort den Vereinsfilter ab (nur eigene Mannschaften).
  - **`tsc` findet nicht jeden Aufrufer:** `new Set(null)` kompiliert (Probe critical). Betrifft `admin/groups/page.tsx` und `admin/templates/[templateId]/page.tsx`.
  - `monitoring/acwr/page.tsx` verwirft den Fehler von `profiles`; `loggedOnDate` (`lib/loadData`, Kaderseite) macht aus einem Lesefehler „heute nicht erfasst“.
  - `lib/hub.ts` liest `training_plans` ohne `archived_at`; `lib/cockpit` und die Kaderseite lassen archivierte weg.
- Keine Migration. ath-pz7.12 (Briefing, Gruppenseite) und ath-pz7.7 (Editoren) ändern gemeinsame Dateien: Start erst, wenn beide in `entwicklung` sind.

## Overall goal
Ein Lesefehler wird nie als leer, aus, 404 oder „kein Verein“ gezeigt. „Hat einen Plan“ hat überall dieselbe Antwort.

## Agent tasks
### Frontend
Nach backend. Die Seiten zeigen den neuen Zustand mit den vorhandenen Bausteinen (`NichtGeladenKarte`, „Nicht alles geladen“); ohne Fehler sieht alles aus wie vorher, bis auf eine gewollte Änderung: Eine Mannschaft, in der jemand nur archivierte Pläne hat, wird im Hub als „ohne Plan“ markiert.
Seiten: Hub, Vereinswahl, Kadersetting, Physios, Mannschaft (mit Kader, Spieltag, Conditioning), Start von Trainer und Physio, Monitoring-Übersicht, ACWR, Blockseite, Einzelplan, Gruppen, Vorlage, Planliste, Live, Briefing. Je Seite einmal den erzwungenen Fehlerfall ansehen, Gruppen und Vorlage ausdrücklich.
### Backend
- `loadTeamMonitoring`, Briefing, `buildTeamCockpit`: Der Lesefehler wird ein eigener Zustand. Ein nicht lesbares Modell liefert keinen ACWR-Wert, nicht lesbare Schalter heißen nicht „aus“. Eine gemeinsame Auswertung der Zeile aus `monitoring_config` in `lib/`, nicht drei.
- `getAcwrExport`: bei nicht lesbarem Kader keine Datei, sondern ein Satz; Kader nach `id` geblättert, danach nach Name sortiert. ACWR-Seite: nicht lesbarer Kader als eigener Zustand.
- Kaderseite: Laden von Kader, Plänen und „heute erfasst“ in eine Funktion unter `lib/`, jedes davon kann „nicht lesbar“ sein.
- `resolveActiveClub` bekommt einen dritten Zustand „nicht lesbar“: nie „alle Vereine“, **keine Umleitung** (sonst Schleife zwischen Hub und Vereinswahl). Die Umleitungsregel wird eine reine Funktion in `lib/` mit Test.
- `mannschaftenUndVereine` wirft bei einem Lesefehler wie die beiden anderen Lesungen dort; `setActiveClub` gibt einen Satz zurück.
- `staffTeamIds`, `teamLink`, `ownsTeam`, `getAtClubs`, `activeClubOf`: „nicht lesbar“ von „nicht zugeordnet“ unterscheidbar. **Ein Lesefehler erweitert nie eine Berechtigung**: Aktionen lehnen mit `ZUGANG_LESEFEHLER` bzw. einem gleichwertigen Satz ab. `notFound()` bleibt nur für „nicht zugeordnet“.
- Eine Regel „hat einen Plan“ (archivierte zählen nicht) in `lib/plans/activePlan`, von Hub, Cockpit und Kaderseite gerufen. Das Datum zählt weiter nicht mit, wie heute.
- Tests mit kaputten Fassungen in `test-hub-ampel` (Zufallsdaten mit archivierten Plänen), `test-teams`, `test-tracker-umhaengen`, `test-aktiv-schalten`: Die Attrappen liefern heute immer eine Liste, der Fehlerweg läuft nie; Zeilen in `scripts/ladezeit/budget.json` gemessen.
### Storage
not needed for this task
### Critical
Review depth: standard — Berechtigungen und viele Aufrufstellen.
Look at:
- jede Aufrufstelle der geänderten Funktionen — ein Fehler wird nirgends wieder zu leer.
- `staffTeamIds`, `teamLink`, `ownsTeam`, `resolveActiveClub` — ein Lesefehler öffnet nichts und leitet nicht im Kreis.
- eine Regel für „hat einen Plan“, keine zweite daneben.
### Device check
Lanes: web, Port 3125.
Start data: ein Spieler nur mit archiviertem Plan.
Steps:
  1. Hub, Mannschaft, Kaderstatus, Monitoring-Übersicht, ACWR, Briefing, Einzelplan, Blockseite, Gruppen, Vorlage, Planliste; Start von Trainer und Physio → wie vorher.
  2. Hub-Kachel, Mannschaftsseite und Kaderstatus der Mannschaft mit dem archivierten Plan → alle drei nennen dieselben Spieler ohne Plan.
  3. Verein wechseln → Hub zeigt den gewählten Verein, keine Schleife.
Die Fehlerzustände zeichnet frontend einmal erzwungen.
### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/fehlerarchiv.md` (nur falls neu), `docs/grosses-update.md` (nur Code).

## Controls per layer
- **Lader:** Tests, in denen jede Abfrage einzeln scheitert, und eine Attrappe, die bei 1 000 Zeilen abschneidet; je Regel eine kaputte Fassung.
- **Rechte:** Test je Aktion: Lesefehler von `staff_teams` und `staff_clubs` lehnt ab.
- **Oberfläche:** Normalfall durch device, Fehlerfall durch frontend; die Testskripte kompilieren kein JSX.

## Sequencing
Nach dem Merge von ath-pz7.7 und ath-pz7.12: backend → frontend → critical → device → docs.

## Acceptance criteria
- [ ] Scheitert eine der genannten Abfragen, sagt die Seite oder Aktion das; keine zeigt leer, aus, 404 oder „kein Verein“.
- [ ] Kein Lesefehler erlaubt etwas, das vorher verboten war.
- [ ] Hub, Mannschaftsseite und Kaderseite nennen dieselben Spieler ohne Plan.
- [ ] Ist der Verein nicht lesbar, zeigt keine Seite alle Vereine, und keine leitet im Kreis um.

## Plan review
critical Runde 1 (ctx_22f2c022fb37): concerns, alle Befunde übernommen; ath-257h herausgenommen. Bericht: `../reporting/evidence/ath-b1qr/critical-plan-1.md`.
Offene Frage an HG (ändert den Bau nicht, solange nichts entschieden ist): Zählt ein abgelaufener oder erst kommender Plan als „hat einen Plan“? Heute ja, die Kaderseite nennt ihn „Aktiver Plan“.

## Gate A decisions
HG 30.12.2026: Plan freigegeben („Ja“), mit ath-1648 und ath-8vw2, ohne ath-257h. Bau nach dem Merge von ath-pz7.12.
