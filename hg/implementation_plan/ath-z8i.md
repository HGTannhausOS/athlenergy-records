# Implementation Plan — ath-z8i

## Task
Eine VBG-Einwilligung, die ein Minderjähriger selbst gegeben hat, gilt mit 18 nicht als erteilt. Es zählt das Alter am Tag der Unterschrift.

## Context
- HG 28.12.2026: „Nein, neu einholen“, es zählt das Alter am Tag der Unterschrift.
- `evaluateConsent` (`src/lib/vbgConsent.ts:215`) nimmt das Alter von heute. Aufrufer: VBG-Export und VBG-Seite.
- Das Briefing liest nur die jüngste Zeile und zeigt „VBG erteilt“ ohne diese Regel (`briefing/load.ts:431, 975`). Es widerspricht dem Export schon heute, sobald ein Einwilligungstext wesentlich geändert wurde (critical 1, Klasse a). Es ist der einzige Leser, der die Person ohne `evaluateConsent` bewertet.
- Planprüfung critical 1 (30.12.2026, concerns): eingearbeitet. Neu anfordern für 18-Jährige mit alter Zeile funktioniert schon (nachgezeichnet).
- Grenze: gerechnet wird mit dem heutigen Geburtsdatum; eine Berichtigung wirkt zurück (ath-mac).
- `requestConsent` übernimmt die Art ungeprüft vom Aufrufer; `grantConsent` prüft bei einem Link für die Person selbst das Alter nicht, obwohl es das Geburtsdatum liest.
- `granted_at` ist bei der eigenen Einwilligung der Tag der Unterschrift. `isAdult(birthdate, at)` rechnet in Berliner Tagen und ist direkt nutzbar.
- Keine Migration. `0160-geburtsdatum` in `docs/grosses-update.md` zählt die betroffenen Zeilen in der echten Datenbank; ein Ergebnis liegt nicht vor.
- Befunde in denselben Dateien: ath-cas (h, Lesefehler im Briefing) nur an der berührten Stelle; ath-mac (h, Änderung des Geburtsdatums ohne Spur) und ath-mmg (h) bleiben, beide brauchen mehr als diese Aufgabe.
- Ledger: N 141/60 · G 94/15. Von HG am 30.12.2026 bis nach Welle 1 verschoben (ath-9b1). GitHub-Tests ruhen bis Januar 2027, lokale Prüfungen zählen.
- Keine Rechtsberatung: Die Regel ist HGs Entscheidung.

## Overall goal
Export, VBG-Seite und Briefing geben dieselbe Antwort, und keine eigene Einwilligung aus der Zeit vor dem 18. Geburtstag zählt.

## Agent tasks
### Backend
- `evaluateConsent`: eigene Einwilligung gilt nur, wenn die Person am Tag von `granted_at` volljährig war. Fehlt `granted_at`, gilt sie nicht; bei Eltern bleibt das wie heute. Eigener Zustand mit eigenem Satz, denn „Einwilligung der Erziehungsberechtigten fehlt“ wäre für einen 18-Jährigen falsch.
- Es zählt die jüngste **gültige** Erteilung; eine ungültige verdeckt keine ältere gültige. Ein Widerruf wird weiter gegen die jüngste Erteilung verglichen.
- Reihenfolge der Prüfungen: Widerruf, Geburtsdatum unbekannt, zu jung beim Unterschreiben, falsche Art, überholt. Ohne Geburtsdatum gilt eine eigene Einwilligung nicht, Satz „Geburtsdatum fehlt“.
- `requestConsent` leitet die Art aus dem Geburtsdatum ab wie `revokeConsent`, in einer gemeinsamen Funktion; der Parameter `scope` entfällt. Ein Lesefehler bricht hier ab, auch bei Verein und Einstellungen. `revokeConsent` bricht deshalb **nicht** ab: Ein Widerruf darf nie an der Art scheitern.
- Link für die Person selbst vor dem 18. Geburtstag: schon beim Öffnen ein Satz statt des Formulars, beim Absenden dieselbe Prüfung mit dem Zeitpunkt, der als `granted_at` gespeichert wird. Zwei Sätze: minderjährig (Erziehungsberechtigte, neuen Link anfordern) und ohne Geburtsdatum (beim Verein melden).
- Das Briefing fragt `evaluateConsent` mit denselben Zeilen und Optionen wie die VBG-Seite (überholte Texte, zweite Unterschrift, Mitzeichnung), ohne neue Abfragerunde. Lesefehler heißt „nicht geladen“, nie „erteilt“.
- Tests: mit 17 unterschrieben und heute 18; am 18. Geburtstag um 00:30 Uhr Berliner Zeit → gilt (Fassung mit UTC-Datum wird rot); Tag davor um 23:30 Uhr → gilt nicht; Eltern-Zeile älter als eine ungültige eigene; ohne `granted_at`; ohne Geburtsdatum. Die alte Erwartung in `test-vbg-consent.mjs:54` (volljährig, `granted_at` leer → gültig) ändert sich mit Begründung.
- Eltern: `grantConsent` lehnt einen Eltern-Link ab dem 18. Geburtstag ab, mit Hinweis auf den eigenen Link, schon beim Öffnen. Eine Eltern-Erteilung mit `granted_at` am oder nach dem 18. Geburtstag zählt nicht; eine von vorher gilt weiter. Beides mit Testfall.
### Frontend
- VBG-Seite und Briefing zeigen den neuen Zustand; „Anfordern“ bleibt möglich, `ConsentManager` übergibt keine Art mehr. Die öffentliche Seite zeigt die zwei Sätze.
### Storage
not needed for this task
### Critical
Review depth: standard — Einwilligung, Minderjährige, Export von Gesundheitsdaten.
Look at:
- `evaluateConsent` — kein Weg, auf dem eine eigene Einwilligung ohne belegte Volljährigkeit am Unterschriftstag gilt.
- Alle Leser von `vbg_consents` — keiner entscheidet an der Regel vorbei.
- `requestConsent` und `grantConsent` — Art nie vom Aufrufer; Lesefehler nie als Ergebnis.
- Eltern-Einwilligungen — nur so geändert, wie an Gate A entschieden.
### Device check
Lanes: web, Port 3121.
Start data (legt der Lead mit einem Skript auf dem lokalen Stack an): ein 18-jähriger Demo-Spieler mit eigener Einwilligung, datiert vor dem 18. Geburtstag; ein zweiter mit gültiger eigener.
Steps (Desktop):
  1. Athletiktrainer, VBG-Seite → der erste steht als neu einzuholen mit passendem Satz, der zweite als erteilt.
  2. Briefing beider Spieler → dieselbe Aussage.
  3. Beim ersten „Anfordern“ → ein Link für die Person selbst entsteht.
  4. Den Link öffnen und unterschreiben → VBG-Seite und Briefing sagen „erteilt“.
### Documentation
`ARCHITEKTUR.md` (neue Zeile: wann gilt eine VBG-Einwilligung), `docs/vbg-einwilligung-pruefbericht.md`, `docs/aenderungen.md`, `docs/grosses-update.md` (Hinweis auf die Zählabfrage).

## Controls per layer
- **Regel:** Testfälle an der Altersgrenze, kaputte Fassung mit dem Alter von heute wird rot.
- **Aktionen:** `test-vbg-consent-aktionen.mjs` für falsche Art und Lesefehler.
- **Leser:** Liste der Dateien, die `vbg_consents` lesen dürfen, je mit Grund; rot bei einer Datei außerhalb und bei einem Bewerter ohne `evaluateConsent`. Gegenprobe: das alte `load.ts` wird rot.
- **Bild:** nur device.

## Sequencing
backend → frontend → critical (Diff) → device → docs.

## Acceptance criteria
- [ ] Eine vor dem 18. Geburtstag selbst gegebene Einwilligung gilt nirgends als erteilt.
- [ ] Export, VBG-Seite und Briefing sagen dasselbe.
- [ ] Die Art eines neuen Links kommt nie vom Aufrufer.

## Gate A decisions
1. Eltern haben vor dem 18. Geburtstag unterschrieben: gilt vorerst weiter und geht in die rechtliche Prüfung. HG: ja.
2. Eltern unterschreiben am oder nach dem 18. Geburtstag. HG: ablehnen, und so erteilte Einwilligungen zählen nicht.
Gate A: von HG freigegeben am 30.12.2026 (Dialog).
