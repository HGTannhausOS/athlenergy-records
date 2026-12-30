# Plan: ath-hskc — Getippte Satzwerte ohne RIR überleben das Verlassen (mit ath-m4o)

Bead: ath-hskc, dazu ath-m4o · Branch: `task/ath-hskc-offene-saetze` · Basis: entwicklung a49c9bb
Freigabe: HG 30.12. (Nacht): „mit allen Kleinigkeiten tasks weitermachen“. Bauen und prüfen ja, **Merge nur nach HGs Ja.**
Keine eigene Planprüfung (HG 30.12.: kleine Korrekturen); die Prüfung des fertigen Codes ist tief.

## Problem
Im Trainingsmodus kommt ein Satz erst mit dem Tipp auf RIR ins Formular. Vorher liegen Gewicht und Wiederholungen nur im Speicher der offenen Seite (`TrainingDayView`, Ref `entwuerfe`). Der Entwurf auf dem Gerät (`schreiber.schreibe`) trägt sie nicht. Wer das Training verlässt, neu lädt oder sich abmeldet, verliert sie ohne Hinweis. Beim Speichern ist der Fall gelöst (`askBeforeSave` mit `mitOffenenEntwuerfen`, HG 05.12.).

## Lösung
Der Entwurf bekommt ein Feld `offeneSaetze` (`{ "<uebung>:<satz>": Partial<SetState> }`), dieselbe Ablage wie heute im Ref.
Eine Regel: Als echte Eingabe zählt genau das, was `mitOffenenEntwuerfen` beim Speichern ins Formular holte. Keine zweite Antwort.

### Backend
- `src/lib/training/entwuerfe.ts`: offene Sätze lesen (fremder Inhalt, unbekannte Felder, kaputte Schlüssel: fallen weg, nie ein Absturz) und in „echte Eingabe“, Zahl je Übung und „ungespeichert“ mitzählen, über `mitOffenenEntwuerfen`. Ein alter Entwurf ohne das Feld verhält sich wie bisher.
- Alle Leser des Entwurfs mechanisch suchen und durchgehen: Abmelden, Aufräumen nach 7 Tagen, `fruehererEntwurf`, `entwurfOhneSlots`, `restauriertIstEcht`, `lib/training/beginn`.
- `lib/training/beginn`: Eine Übung mit offenem Satz gilt damit als begonnen und ist für den Betreuer heute gesperrt. Das folgt aus der einen Rechnung und ist gewollt; im Bericht nennen, was sich dadurch ändert.
- Tests mit Gegenproben: ohne das Feld in der Rechnung muss die Prüfung rot werden.

### Frontend
- `TrainingDayView`: Beim Schreiben das Ref mitgeben, beim Melden eines offenen Satzes den Entwurf schreiben (ohne die ganze Ansicht je Ziffer neu zu zeichnen), beim Öffnen das Ref aus dem Entwurf füllen, **bevor** die Satzansicht ihren `anfangsEntwurf` liest. Nach Übernahme mit RIR, Speichern, Verwerfen und Löschen durch den Betreuer ist nichts Altes mehr da.
- Satzansicht zeigt nach dem Wiederöffnen die getippten Werte im Feld, RIR offen.
- Gilt auch für die Betreuer-Erfassung, wo dieselbe Ablage benutzt wird.
- ath-m4o: zuerst nachstellen, ob die geplante Pace im Athleten-Vollbild als gelaufene gespeichert wird. Ist es erreichbar: beheben mit `vorschlagSpeichern`. Ist es nicht erreichbar: Beleg, nichts ändern.

### Device check
Lanes: web, Port 3124, Handy, Athletin mit heutigem Training.
  1. Gewicht und Wiederholungen tippen, kein RIR, Seite neu laden → Werte stehen im Satz, Hinweis auf nicht Gespeichertes.
  2. Ebenso Training verlassen und wieder öffnen.
  3. Abmelden → die Frage zählt die Eingabe mit.
  4. RIR tippen, speichern → gespeichert, neu laden: kein Hinweis, keine alten Werte.
  5. Verwerfen → nach Neuladen leer.

### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/grosses-update.md` (nur Code, keine Migration).

## Was sich sichtbar ändert
Vorher: getippte Werte ohne RIR sind nach dem Verlassen weg. Nachher: sie stehen wieder da, der vorhandene Hinweis „ungespeichert“ erscheint, die Frage beim Abmelden zählt sie. Keine neuen Sätze, keine neuen Flächen.

## Risiken
Ein alter offener Satz überdeckt einen inzwischen gespeicherten (Regel: ein erfasster Satz gewinnt); Zahl und Hinweis widersprechen sich; ein Entwurf wird durch das Öffnen allein „echt“.
