# Implementation Plan — ath-dvy

## Task
In „Zyklus × Wellness“ steht unter „Gesamt“ die Summe von vier Werten, die Beschriftung nennt aber eine Skala von 1 bis 7, und die Farbe schlägt bei der Summe viel zu leicht um. „Gesamt“ wird der Mittelwert der vier Werte.

## Context
- HG 29.12.: in den Sprint, Spur C.
- `src/lib/cycleWellness.ts`: `total` kommt aus `wellness_entries.total`, geschrieben von `wellnessTotal` (`src/lib/wellness.ts`) als Summe von Schlaf, Müdigkeit, Muskelkater, Stress. Bereich 4 bis 28.
- `src/components/cycle/CycleWellnessMatrix.tsx`: Beschriftung „Skala 1 (bester Zustand) – 7 (belastet)“; `tintColor` färbt ab 0,5 Abweichung, für alle fünf Spalten gleich.
- Folge heute: 0,5 in der Summe sind 0,125 je Frage. Die Spalte färbt also bei einem Viertel der Abweichung, die eine Einzelfrage bräuchte, wenn sich alle vier gleich bewegen.
- Angezeigt wird die Tabelle an drei Stellen: Zyklus-Seite der Athletin, Akte unter `/physio` und unter `/admin`. Alle lesen dieselbe Funktion.
- `wellness_entries.total` bleibt, wie es ist: Zonen, Ausgangswert und Auswertungen rechnen mit der Summe. Nur diese Tabelle rechnet um.
- Die Schwelle 0,5 ist eine Setzung ohne Beleg, und das Zyklusmittel enthält die bewertete Phase selbst (Skill `statistik` R3). Beides bleibt hier unverändert und wird im Code als Konvention benannt; das Aussehen der Zyklus-Seite baut ath-pz7.35 neu.
- Für `cycleWellness.ts` gibt es keinen Test.
- **Planprüfung critical 1 (concerns, 5 Befunde, alle h):** eingearbeitet, unten „c1-n“. Simulation ohne echte Veränderung (4 000 Läufe je Annahme, 12 Annahmen, nicht an echten Daten gemessen): Heute hat „Gesamt“ in 27 bis 97 % der Tabellen mindestens ein gefärbtes Feld, mit dem Mittel in 0 bis 32 % (untere Grenze am 29.12. berichtigt: critical schrieb 50,9 %, sein Skript ergibt 26,8 %; backend 1).
- Ledger: N 110/60 · G 63/15. Ausnahme: Klasse a. Kein Hygiene-Eintrag nennt diese Dateien. Keine Migration.

## Overall goal
Jede Zahl der Tabelle liegt auf der Skala, die darüber steht, und jede Farbe steht in jeder Spalte für dieselbe Abweichung in Skalenpunkten. Die Fehlalarmrate bleibt verschieden: Ein Mittel aus vier Fragen schwankt weniger und färbt seltener als eine einzelne Frage (c1-4).

## Agent tasks
### Frontend
- `CycleWellnessMatrix.tsx`: Beschriftung ergänzen: „Gesamt = Mittel der vier Werte.“ Kommentar an `tintColor` nach Backend. Sonst keine Änderung.
### Backend
- `cycleWellness.ts`: „Gesamt“ je Eintrag als Mittel der vier Pflichtfragen rechnen (`CORE_WELLNESS_KEYS`), nicht aus der gespeicherten Spalte `total`; dass sie immer die Summe ist, prüft die Datenbank nicht (c1-3).
- Eine reine Funktion baut aus Einträgen und Phasenzuordnung die ganze Tabelle, Phasen und Zyklusmittel; `getCycleWellnessCorrelation` gibt sie unverändert zurück (c1-2).
- Kommentar an der Schwelle: 0,5 Skalenpunkte, Konvention, Mittel färbt seltener als eine Einzelfrage (Text an frontend, die Stelle ist `tintColor`).
- Leere Phase bleibt `null`.
- Neues `scripts/test-zyklus-wellness.mjs`: „Gesamt“ gleich dem Mittel der vier Spalten, in den Phasen **und** in „Ø Zyklus“, immer zwischen 1 und 7; eine Phase ohne Eintrag in einer sonst gefüllten Tabelle bleibt `null`. Kaputte Fassungen: Summe statt Mittel, nur die Phasen umgerechnet, nur das Zyklusmittel umgerechnet, leere Phase wird 0 (c1-1).
### Storage
not needed for this task
### Critical
Review depth: quick — eine Umrechnung an einer Stelle.
Look at:
- `cycleWellness.ts` — Phasen und Zyklusmittel gleich umgerechnet, sonst färbt alles.
- übrige Leser von `total` — unverändert.
- Test — jede Prüfung kann rot werden.
### Device check
Lanes: web, Port 3116.
Start data: eine Demo-Athletin mit mindestens zwei abgeschlossenen Zyklen und Wellness-Einträgen in 100 Tagen; Freigabe der Auswertungen an den Physio.
Steps:
  1. iPhone-Ansicht, als Athletin `/training/zyklus` → „Gesamt“ in jeder Zeile zwischen 1 und 7 und gleich dem Mittel der vier Spalten daneben (Rundung auf eine Stelle).
  2. iPad quer, als Physio die Akte derselben Athletin → dieselben Zahlen und Farben.
### Documentation
`ARCHITEKTUR.md` (Zeile für `cycleWellness`, falls keine da ist), `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/grosses-update.md` (nur Code).

## Controls per layer
- **Rechnung:** Der Test fängt Summe statt Mittel und halbe Umstellung.
- **Oberfläche:** device fängt eine Zahl außerhalb der Skala. Ob die Schwelle 0,5 fachlich richtig ist, prüft niemand hier.

## Sequencing
backend → frontend → critical (Diff) → device → docs bei `/team:close-task`. `cycleWellness.ts` und die Tabelle berührt keine andere laufende Aufgabe.

## Acceptance criteria
- [ ] „Gesamt“ liegt zwischen 1 und 7 und ist das Mittel der vier Spalten.
- [ ] „Gesamt“ färbt sich nach derselben Abweichung wie die Einzelwerte.
- [ ] Alle drei Einbaustellen zeigen dasselbe; Zonen und Auswertungen mit der Summe bleiben gleich.
- [ ] `check.mjs`, `tsc`, `next build` grün.

## Gate A decisions
- HG 29.12.2026, Dialog „Gate A für ath-dvy freigeben?“: „Freigeben (Recommended)“, samt den sichtbaren Änderungen.
- CI: GitHub-Läufe gesperrt (ath-ruq); stattdessen lokal `check.mjs` und `next build`, dazu die Prüfungen im Plan.
