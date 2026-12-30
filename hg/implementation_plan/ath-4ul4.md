# Implementation Plan — ath-4ul4

## Task
Betreuer mit Freigabe `insights`, aber ohne `contraceptive`, erkennen heute am Fehlen zweier Karten in der Akte, dass die Athletin hormonell verhütet. Künftig sehen sie dasselbe wie bei zu wenig Zyklen.

## Context
- HG 30.12.2026: Variante 1, „dasselbe zeigen wie bei zu wenig Zyklen“.
- Leck: `CycleInsightsCard.tsx:16` und `CycleWellnessMatrix.tsx:35` zeigen bei `applicable:false` nichts. Eingebaut in `/admin/akte` und `/physio/akte`, nur mit `insights`.
- Ampel, Hub, Briefing und VBG-Export unterscheiden die beiden Fälle nicht (gelesen).
- Die Athletin nutzt dieselben Lader und Karten und bekommt einen eigenen Satz zur Verhütung. Für sie ändert sich nichts.
- Keine Ampel heißt ohne Verhütung: 0 abgeschlossene Zyklen. Zur fehlenden Ampel passt also nur „aktuell 0“; die echte Zahl wäre ein neues Leck.
- Planprüfung critical 1 (30.12.2026, concerns), nachgerechnet mit 200 000 Zufallsfällen: „keine Ampel = 0 Zyklen“ hält. Offen bleibt der Weg über die **Ampel**, die jeder mit irgendeiner Freigabe sieht: (1) Mit `detail` verraten zwei Blutungen ohne Ampel die Verhütung, auch ohne `insights`. (2) Stellt die Athletin auf hormonell um, verschwindet die Ampel und die Karten springen auf 0. Beides Klasse a, Frage 1 an Gate A.
- Befunde in denselben Dateien: ath-o6kn (h) bleibt draußen, weil es sonst bei einem dauerhaften Lesefehler beide Gruppen trennt; ath-272s (h), ath-u2xr (h) und ath-2fl4 (h, gehört zu ath-pz7.35) ebenfalls nicht.
- Klasse a, vom Ledger ausgenommen. GitHub-Tests ruhen bis Januar 2027, lokale Prüfungen zählen (HG 30.12.2026).

## Overall goal
Die Karten der Akte verraten die Verhütung nicht mehr, und die Athletin weiß vor der Freigabe, was die Ampel noch erkennen lässt.

## Agent tasks
### Backend
- Eigene Betreuer-Lader in `lib/`, die die Lader der Athletin intern rufen und aus „hormonell“ „0 abgeschlossene Zyklen“ machen. Ihr Rückgabetyp kennt `applicable:false` nicht, sodass `tsc` das rohe Ergebnis ablehnt. Die Lader der Athletin bleiben, wie sie sind.
- Wer die Verhütungsangabe selbst sehen darf (`getStaffCycleDetail(...).contraceptive.status === "visible"`, nicht die bloße Freigabezeile), bekommt den ehrlichen Satz statt „nicht genug Daten“ (Frage 2).
- Test: Betreuer-Ergebnis für „hormonell“ (mit mindestens 2 Zyklen und Wellness-Einträgen in der Attrappe) und „keine Zyklen“ ist Feld für Feld gleich. Drei kaputte Fassungen, jede einzeln rot: `applicable:false` durchgereicht, echte Zykluszahl, echte Phasen. Dazu „Angabe sichtbar → ehrlicher Satz“ und „Zeile da, Regel nein → 0“. B4 bleibt für den Lader der Athletin; L5: Akten nur noch bei den Betreuer-Ladern.
### Frontend
- Beide Akten nutzen den Betreuer-Weg. Der Satz bei zu wenig Daten spricht dort nicht die Athletin an („Trag weiter deine Check-ins ein“, „deinen Durchschnitt“ entfallen für Betreuer).
- Bei den Freigaben der Athletin steht der Satz aus Frage 1, vor dem Freigeben sichtbar.
### Storage
not needed for this task
### Critical
Review depth: standard — Gesundheitsdaten.
Look at:
- Beide Akten — kein Unterschied zwischen den Fällen in Text, Zahl, Reihenfolge oder Fehlerzustand.
- Seite der Athletin — unverändert.
- Weitere Leser von `applicable` und `isHormonalContraception` — mechanisch gesucht.
### Device check
Lanes: web, Port 3120.
Start data: zwei Athletinnen mit Freigabe `insights` an den Physio, ohne `contraceptive`: eine mit hormoneller Verhütung und mehreren Zyklen, eine ohne Verhütung und ohne Zyklus. Die erste gibt einem zweiten Physio zusätzlich `contraceptive` frei.
Steps (iPad quer):
  1. Physio, Akte der ersten → beide Karten mit „noch nicht genug Daten“ und 0 Zyklen, keine Ampel.
  2. Physio, Akte der zweiten → dieselben Karten, derselbe Wortlaut.
  3. Handy, erste Athletin, Zyklus-Seite → weiter keine der beiden Karten; ihr Satz zur Verhütung steht.
  4. Handy, zweite Athletin → Karte endet mit „Trag weiter deine Check-ins ein.“
  5. Handy, Freigaben → der neue Satz steht vor dem Freigeben.
  6. Zweiter Physio mit Freigabe `insights` und `contraceptive`, Akte der ersten (iPad quer) → beide Karten mit „Bei hormoneller Verhütung nicht anwendbar“.
### Documentation
`ARCHITEKTUR.md` (Zeile zur Ampel einer Athletin, „Offen: ath-4ul4“), `docs/datenschutz/gesundheitsdaten.md`, `docs/aenderungen.md`.

## Controls per layer
- **Regel:** Gleichheitstest der beiden Fälle.
- **Verdrahtung:** Suche im Test wird rot, wenn eine Akte den Lader der Athletin direkt nimmt.
- **Bild:** nur device.

## Sequencing
backend → frontend → critical (Diff) → device → docs.

## Acceptance criteria
- [ ] Ohne Freigabe der Verhütung zeigen beide Akten in beiden Fällen dasselbe.
- [ ] Die Athletin sieht ihre Karten wie bisher und bei den Freigaben den neuen Satz.

## Gate A decisions
1. Die Ampel verrät die Verhütung weiter. HG: Karten angleichen und die Athletin vor dem Freigeben informieren; die Ampel bleibt.
2. Wer die Verhütungsangabe sehen darf, bekommt den Satz „Bei hormoneller Verhütung nicht anwendbar“. HG: ja.
Gate A: von HG freigegeben am 30.12.2026 (Dialog).
