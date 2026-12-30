# Implementation Plan — ath-rvze (mit ath-hsda, ath-aq21, ath-u1r2, ath-ee93)

Stand: 31.12.2026, herausgelöst aus dem Bündel ath-1cxe nach dessen Planprüfung critical 1 (concerns, 13 Befunde, eingearbeitet), freigegeben (Gate A).

## Task
Vier kleine Fehler: Auf einen Lesefehler hin wird kein Plan mehr angelegt oder archiviert, Live, Kurzakte und Reha-Ansicht sagen „nicht geladen“ statt „keiner da“, der Wochentag über einem Datum stimmt, der ACWR-Knopf passt aufs Handy.

## Context
- Befunde: `bd show ath-rvze ath-hsda ath-aq21 ath-u1r2`. Klasse a, daher von der Grenze der Mängelliste nicht betroffen.
- `applyTemplateToAthletes` (`admin/templates/actions.ts:1456`) legt bei unlesbarem Plan einen neuen Wochenplan an. Nachgerechnet am Modul `activePlan`: Er verdrängt den laufenden bis Sonntag, außer dieser begann nach dem Montag dieser Woche.
- `createPlansFromBlockTemplate:2324` liest den laufenden Plan ohne Fehlerprüfung und mit eigener Regel statt `loadActivePlan`: keine Rückfrage, kein Archivieren, zwei laufende Pläne.
- Die übrigen Vorlagen-Aktionen, die auf Lesefehler schreiben (leere Pläne, leere Vorlagen), behebt ath-srtz, das dieselben Funktionen umbaut.
- Reha: Archiviert wird heute, sobald eine Verletzung und Reha-Inhalte gelesen sind. `RehaHome` sagt immer „pausiert“, auch wenn es scheiterte.
- Muster: `NichtGeladenKarte`, Sätze beim Lader, Protokoll ohne Fehlertext (ath-b1qr, ath-8hvr).
- Der breite Teil (ath-1cxe) folgt am Sprintende.

## Overall goal
Scheitert eine Abfrage, sagt die App das, und niemand schreibt oder entscheidet auf einer Lücke.

## Agent tasks
### Storage
not needed for this task.
### Backend
- `applyTemplateToAthletes` und `createPlansFromBlockTemplate`: Alle Pläne über `loadActivePlan` lesen, bevor das erste Mal geschrieben wird. Ist einer nicht lesbar, als Fehler oder Ausnahme, bricht die Aktion für alle ab und sagt es. Ist der Vorlagenname nicht lesbar, ebenso.
- `lib/briefing/load.ts`: Plan, Einheiten, letzte Einheit, Top-ups, Tage, Übungen und Verletzung einzeln „nicht geladen“; keine „0 / 0“, kein guter Ton. Die weiteren Lesungen der Datei prüfen und im Bericht nennen.
- `lib/training/startseiteLaden.ts`: Verletzung, Schmerz, Reha-Haken, Empfehlungen und Übungen mit Zustand „nicht lesbar“, auch bei einer Ausnahme.
  - Archiviert wird nur, wenn Verletzung, Empfehlungen und Übungen gelesen sind und mindestens eine Liste nicht leer ist.
  - Ein Plan, der nach Beginn der Verletzung angelegt wurde, wird nicht archiviert (ath-ee93). Ist der Beginn nicht bekannt, wird nicht archiviert. Testfall für vorher, nachher, unbekannt.
  - Vier Zustände des Plans mit je einem Satz: eben pausiert; schon pausiert oder kein offener Plan; Pausieren gescheitert; Plan nicht lesbar.
- `lib/training/einheitDatum`: ein Helfer für den Wochentag einer Einheit aus ihrem Datum.
### Frontend
- Live, Kurzakte, Trainings-Startseite und `RehaHome` zeigen die neuen Zustände.
- Wochentag **und** Datum an drei Stellen aus dem Helfer: `training/[dayId]/page.tsx`, `admin/live/[dayId]/page.tsx`, `admin/live/page.tsx`.
- ACWR-Seite: Die Knopfzeile bricht um. Drei ähnliche Zeilen (Akte, Physio-Akte, Block) bei 393 px nachmessen, nur bei Überlauf ändern.
### Critical
Review depth: standard — zwei schreibende Wege und Reha-Daten.
Look at:
- Beide Aktionen — kein Schreiben vor der letzten Lesung, auch wenn erst der zweite von drei Athleten scheitert.
- `startseiteLaden.ts` — kein Archivieren auf Grund eines Lesefehlers; kein Gesundheitswert im Protokoll.
- `RehaHome` — „pausiert“ steht nur da, wenn es stimmt.
- Schmerzeintrag — ein zweiter ersetzt den ersten des Tages; bei unlesbarem Stand sagt der Satz es.
### Device check
Lanes: web, Port vergibt der Lead. Allein auf der lokalen Datenbank: Lesefehler stellt der Lead durch Umbenennen einer Spalte her und nimmt es danach zurück.
Start data: Athlet mit einem Plan, der an einem Sonntag beginnt (vom Lead per SQL angelegt); verletzter Athlet mit Reha-Übungen.
Steps:
  1. Athlet am Handy öffnet eine Einheit → Wochentag und Datum passen zusammen.
  2. Trainer öffnet dieselbe Einheit in Live, Liste und Detail → gleicher Wochentag.
  3. ACWR am Handy → alle drei Knöpfe sichtbar, kein waagerechter Überlauf.
  4. Verletzung nicht lesbar → Startseite mit Satz, kein Plan ist pausiert.
  5. Reha-Übungen nicht lesbar → Reha-Ansicht mit Satz, kein Plan ist pausiert.
  6. Trainer legt während der Reha einen neuen Plan an, Athlet öffnet die App → der Plan ist weiter offen.
  7. Plan nicht lesbar → Live und Kurzakte sagen „nicht geladen“, nicht „kein Plan“.
  8. Vorlage laden bei unlesbarem Plan → Satz, kein neuer Plan entstanden.
### Documentation
`ARCHITEKTUR.md` (Zeile zu `loadActivePlan`, Wochentag der Einheit), `docs/aenderungen.md`, `docs/fehlerarchiv.md` (Schreiben auf Lesefehler).

## Controls per layer
- **Aktion:** Der zweite von drei Athleten scheitert, als Fehler und als Ausnahme → nichts geschrieben. Gegenstücke: ohne Plan entsteht genau einer; mit laufendem wird in diesen geschrieben.
- **Lader:** `test-startseite-laden`, `test-briefing-load` erweitert; eine Fassung, die trotz Fehler archiviert, wird rot.
- **Wochentag:** Test mit einem Plan ab Sonntag; die Verdrahtung zeigt device.
- **Bild:** nur device.

## Sequencing
backend → frontend → critical (Diff) → device → docs. ath-srtz setzt auf diesem Zweig auf, beide ändern `admin/templates/actions.ts`.

## Acceptance criteria
- [ ] In den beiden Aktionen und auf der Startseite führt kein Lesefehler zu einem geschriebenen oder archivierten Plan.
- [ ] Live, Kurzakte und Reha-Ansicht unterscheiden „nicht geladen“ von „keiner da“.
- [ ] Wochentag und Datum stimmen an allen drei Stellen überein.
- [ ] ACWR ist bei 393 px nicht breiter als der Bildschirm.

## Gate A decisions
HG 31.12.2026 (Dialog): alle Empfehlungen übernommen. **Gate A: freigegeben von HG am 31.12.2026**. Die Empfehlungen unten sind damit die Entscheidungen.
1. Ist nicht lesbar, ob ein Athlet verletzt ist: darf er trotzdem ein Training starten? Empfehlung: Ja, mit deutlichem Hinweis. Ist die Verletzung bekannt und nur der Reha-Inhalt fehlt, bleibt er in der Reha-Ansicht.
2. Pläne, die während der Reha angelegt werden, bleiben offen (ath-ee93 mitgenommen).
