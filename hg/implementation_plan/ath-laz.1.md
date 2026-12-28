# Implementation Plan — ath-laz.1

## Task
Eine länger offene Trainingsseite überschreibt Dauer und Anstrengung nicht mehr mit dem alten Stand. Ein Vorschlag der Uhr ersetzt keine gespeicherte Dauer.

## Context
- **HG 27.12.2026 (Gate A ath-laz):** „Ja, direkt danach (Recommended)“. **HG 28.12.2026 (Dialog):** „Nein, Gespeichertes bleibt (Recommended)“ zum Vorschlag der Uhr. **Nachtlauf:** „Ja, nach der Gegenprüfung (Recommended)“; Gate B bei HG.
- **Ursache, gelesen:** `coreSave` (`src/app/training/actions.ts`) löscht die Zeile in `training_sessions` für Tag und Datum und legt sie aus den Feldern der Seite neu an. Die Seite schickt immer beide Felder, auch unberührte (`TrainingDayView.tsx`, `handleSave`). Das ist der einzige Schreibweg im Code; Athlet und Betreuer (`saveDayLogsForPlayer`) nutzen ihn.
- **Zweiter Weg:** Der Entwurf stellt Dauer und Anstrengung ohne Vergleich wieder her; `dauerAusUhr` steht nicht im Entwurf, nach einem Neuladen sieht ein Vorschlag also wie eine Eingabe aus.
- **Vorbild:** Sätze und Notizen aus ath-laz (`src/lib/training/offeneSeite.ts`, `slotStand.ts`): Basis je Feld, der Server entscheidet am gespeicherten Stand, Meldung ohne Werte. Dieselben Wörter, keine zweite Regel.
- `training_sessions` hat keinen Eindeutigkeits-Schutz je Tag und Datum. Zwei gleichzeitige Speicherungen können weiter zwei Zeilen anlegen: Grenze, benannt; der Plan ändert das Schema nicht.
- Fehlerfamilie „Halb umgestellt“ (Entwurf, Neuladen, Betreuerweg).

## Overall goal
Was jemand nicht angefasst hat, ändert sein Speichern nicht.

## Agent tasks
### Backend
1. Reine Regel in `lib/training/offeneSeite.ts` (oder daneben): aus gespeichertem Stand, Feldern der Seite und Kennzeichen je Feld (`unveraendert`, `vorschlag`) → was danach steht.
   - unverändert → gespeicherter Wert bleibt, auch „leer“;
   - geändert → Wert der Seite gilt, auch geleert;
   - Vorschlag → gilt nur, wenn keine Dauer gespeichert ist;
   - ohne Kennzeichen (alte Seite im Browser) → wie heute.
2. `coreSave`: die Zeile in derselben Runde lesen wie den Tag (keine zusätzliche Runde), zusammensetzen, **„Anstrengung nur mit Dauer“ am Ergebnis prüfen**, vor dem ersten Schreiben. Gleich dem Gespeicherten → nichts schreiben. Mehrere Zeilen am Tag: dieselbe wählen wie die Anzeige (`lib/trainingDay.ts`). `collect_acwr` aus → weiter unberührt. `anyContent` am Endstand.
3. Meldung, wenn die neuere Fassung bleibt, im Wortlaut von `geaendertSatz`, ohne Werte.
4. Tests mit Gegenproben: jede der vier Regeln einzeln weg → rot an der genannten Prüfung.
### Frontend
1. Basis für beide Felder wie bei den Sätzen, im Entwurf mitgespeichert, nach dem Speichern und nach dem Neuladen nachgezogen. Unberührte Felder übernehmen beim Neuladen den neuen Stand.
2. Entwurf: ein Feld gilt nur, wenn es von der Basis des Entwurfs abweicht; Entwurf ohne Basis wie bei den Sätzen (`entwurfSaetzeGelten`).
3. `dauerAusUhr` in den Entwurf; Kennzeichen `vorschlag` schicken, bis der Athlet die Dauer anfasst. Steht eine Dauer gespeichert, kommt wie heute kein Vorschlag.
4. Nichts Sichtbares ändert sich außer der Meldung.
### Storage
not needed for this task
### Critical
Review depth: standard — Datenverlust auf dem gewöhnlichen Weg.
Look at:
- Zusammensetzen: Betreuer ändert nur Dauer, Athlet nur Anstrengung → beides steht danach.
- Entwurf, Neuladen, zweites Speichern ohne Neuladen: die Basis stimmt jedes Mal.
- Geleertes Feld ist eine Änderung, ein unberührtes leeres nicht.
- Scheitert das Lesen, wird nichts geschrieben.
### Device check
Lanes: web, Athlet (iPhone), Betreuer (iPad quer), vom Lead gemessen: (1) Seite offen, Betreuer trägt 60 Minuten ein, Athlet speichert Sätze → 60 bleibt; (2) Vorschlag der Uhr neben gespeicherter Dauer → gespeicherte bleibt; (3) Athlet ändert selbst → seine gilt; (4) Neuladen mit Entwurf.
### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/fehlerarchiv.md`.

## Controls per layer
- **Regel:** Test mit Gegenproben. **Aktion:** Attrappe wie in ath-laz. **Entwurf:** `test-slot-stand.mjs`. **Zusammenspiel:** Durchgang im Browser.

## Sequencing
Branch von `entwicklung` f64c2a8; unabhängig von ath-04b. Danach ath-pz7.20 und ath-a13 (dieselbe Datei). Backend, frontend, critical, Messung, docs.

## Acceptance criteria
- [ ] Unberührte Dauer und Anstrengung bleiben, wie sie gespeichert sind, auch nach Entwurf und Neuladen.
- [ ] Ein nicht angefasster Vorschlag der Uhr ersetzt keine gespeicherte Dauer.
- [ ] Eigene Änderungen, auch Leeren, werden gespeichert.
- [ ] Keine zusätzliche Runde beim Speichern.
- [ ] tsc, alle Testskripte und next build grün.
