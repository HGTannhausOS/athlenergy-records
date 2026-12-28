# Implementation Plan — ath-laz.1

## Task
Eine länger offene Trainingsseite überschreibt Dauer und Anstrengung nicht mehr mit dem alten Stand. Ein Vorschlag der Uhr ersetzt keine gespeicherte Dauer.

## Context
- **HG 28.12.2026 (Dialog), Frage F5b:** „Ablehnen mit Meldung (Recommended)“: so gebaut in Backend 1.
- **HG 27.12.2026 (Gate A ath-laz):** „Ja, direkt danach (Recommended)“. **HG 28.12.2026 (Dialog):** „Nein, Gespeichertes bleibt (Recommended)“ zum Vorschlag der Uhr. **Nachtlauf:** „Ja, nach der Gegenprüfung (Recommended)“; Gate B bei HG.
- **Ursache, gelesen:** `coreSave` (`src/app/training/actions.ts`) löscht die Zeile in `training_sessions` für Tag und Datum und legt sie aus den Feldern der Seite neu an. Die Seite schickt immer beide Felder, auch unberührte (`TrainingDayView.tsx`, `handleSave`). Das ist der einzige Schreibweg im Code; Athlet und Betreuer (`saveDayLogsForPlayer`) nutzen ihn.
- **Zweiter Weg:** Der Entwurf stellt Dauer und Anstrengung ohne Vergleich wieder her; `dauerAusUhr` steht nicht im Entwurf, nach einem Neuladen sieht ein Vorschlag also wie eine Eingabe aus.
- **Vorbild:** Sätze und Notizen aus ath-laz (`src/lib/training/offeneSeite.ts`, `slotStand.ts`): Basis je Feld, der Server entscheidet am gespeicherten Stand, Meldung ohne Werte. Dieselben Wörter, keine zweite Regel.
- Laut 0003 gilt `unique (day_id, log_date)`; ob auch auf der echten Datenbank, ist Vermutung (Abfragen in der Planprüfung, F6). Darum bleibt es bei Löschen und Anlegen, kein `upsert`. Speichern zwei genau gleichzeitig, scheitert das zweite Anlegen mit Meldung, wie heute.
- **Planprüfung** (critical, concerns, `evidence/ath-laz.1/planpruefung-1.md`): alle Befunde übernommen; der Lead hat F3 (Server gibt den Endstand zurück) und F8 (Ausgangswert statt Kennzeichen) entschieden. **Gate A: vom Lead freigegeben am 28.12.2026 nach HGs Nachtlauf-Antwort.**
- **Frage an HG, hält nicht auf (F5b):** Leert ein Betreuer die Dauer, während die Athletin inzwischen eine Anstrengung gespeichert hat: ablehnen mit Meldung (so gebaut) oder die Anstrengung mitlöschen?
- Fehlerfamilie „Halb umgestellt“ (Entwurf, Neuladen, Betreuerweg).

## Overall goal
Was jemand nicht angefasst hat, ändert sein Speichern nicht.

## Agent tasks
### Backend
1. Reine Regel in `lib/training/offeneSeite.ts` (oder daneben). Die Seite schickt je Feld den Wert **und ihren Ausgangswert** (was sie als gespeichert kannte), für die Dauer dazu `vorschlag`. Daraus und aus dem Gespeicherten:
   - Wert gleich Ausgangswert → das Gespeicherte bleibt, auch „leer“;
   - sonst → der Wert der Seite gilt, auch geleert; hat sich das Gespeicherte gegenüber dem Ausgangswert auch geändert, sagt die Meldung „inzwischen auch eingetragen; deine Fassung gilt“;
   - Vorschlag → gilt nur, wenn keine Dauer gespeichert ist;
   - ohne Ausgangswerte (alte Seite im Browser) → wie heute.
2. `coreSave`: `training_sessions` als vierter Teil des vorhandenen `Promise.all`, als Liste, über `s.lies`, **unabhängig von `texIds`** (F4). Mehr als eine Zeile → nichts schreiben, Meldung. Geschrieben und geprüft („Anstrengung nur mit Dauer“) wird **nur, wenn das Ergebnis vom Gespeicherten abweicht** (F2), vor dem ersten Schreiben. `sitzungSchreiben = false`: weder lesen noch zusammensetzen noch prüfen. `anyContent` am Endstand.
3. Antwort: der zusammengesetzte Endstand als Felder im Ergebnis, nicht in der Meldung (F3).
4. Meldungen über das vorhandene `Zahl`/`teile`, erweitert, kein zweiter Satzbauer (F7): inzwischen geändert (neuere Fassung bleibt), gelöscht, auch eingetragen, verworfener Vorschlag; war vorher leer und ist jetzt etwas da → keine Meldung wie bei der Notiz. Keine Werte. Fehlt die Dauer zu einer Anstrengung, die die Seite nicht geschickt hat: eigener Satz (F5a).
5. Tests mit Gegenproben: jede Regel, Prüfung am Ergebnis (Anstrengung zu unberührter gespeicherter Dauer geht durch), unveränderte Altzeile plus geänderter Satz → gespeichert, Tag nur mit Warm-up, Lesefehler → nichts geschrieben, Rundenzahl (`test-einheit-datum.mjs`, `lesungen(db)`).
### Frontend
Alle Regeln als reine Funktionen in `slotStand.ts`; eine Textprüfung zeigt, dass die Ansicht sie ruft (F11).
1. Ausgangswert je Feld neben dem Feld. Nach dem Speichern: Feld und Ausgangswert aus dem Endstand des Servers, `vorschlag` weg. Nach dem Neuladen (`initialSession`, an den **Werten** festgemacht): unberührte Felder ziehen nach. Verwerfen setzt Feld und Ausgangswert auf das Gespeicherte (F10).
2. Entwurf **mit** Ausgangswerten: ein Feld gilt nur, wenn es davon abweicht. Entwurf **ohne** (alle, die heute auf Geräten liegen, F1): Dauer und Anstrengung nur, wenn beides nicht gespeichert ist, sonst das Gespeicherte. Prüfung mit einem Entwurf in genau der heutigen Form.
3. Vorschlag: den vorgeschlagenen Wert merken, auch im Entwurf. `vorschlag` nur schicken, wenn der Ausgangswert leer ist und das Feld noch genau diesem Wert gleicht (F9). Beim Wiederherstellen fällt er weg, wenn inzwischen eine Dauer gespeichert ist.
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
Lanes: web, Athlet (iPhone), Betreuer (iPad quer), vom Lead gemessen: (1) Seite lädt mit 30, Betreuer ändert auf 60, Athletin ändert nur die Anstrengung → 60 und ihre Anstrengung; (2) „Los geht's“, Betreuer trägt 60 ein, Abschluss mit Vorschlag → 60 bleibt, Meldung, Seite zeigt 60, zweites Speichern ändert nichts; (3) Athlet ändert selbst → seine gilt; (4) Neuladen mit Entwurf.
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
