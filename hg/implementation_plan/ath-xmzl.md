# Implementation Plan — ath-xmzl

## Task
Auf dem Handy ragt die Tabelle der Validierung aus der Karte: Die Spalte ACWR steht draußen, Namen sind verdeckt.

## Context
- HG 30.12.2026: in Sprint 2 übernommen. Kein eigener Plan-Review (eine Seite, Größe S), der Diff wird geprüft.
- `src/app/admin/monitoring/validierung/page.tsx`: Kopf und Zeilen nutzen `grid-cols-[1fr_5rem_4rem_4rem_4rem]`. Die festen Spalten und Lücken brauchen zusammen 19rem (304 px); bei 393 px bleibt für den Namen fast nichts.
- ath-b1qr ändert diese Seite nicht.

## Overall goal
Auf dem Handy steht jede Zeile vollständig in der Karte, der Name ist lesbar. Ab `sm` sieht alles aus wie vorher.

## Agent tasks
### Frontend
Unter `sm`: schmale Spalten für die drei Marker, die Art des Ausfalls steht mit in der Zeile des Datums statt in einer eigenen Spalte. Kopf und Zeilen teilen sich eine Spaltendefinition. Die drei Marker sagen Screenreadern in Worten, was sie zeigen, falls das heute fehlt. Keine Regel und keine Zahl ändert sich. Bild vorher und nachher bei 375, 393 und 1180 px.
### Backend / Storage
not needed for this task
### Critical
Review depth: light — eine Seite, nur Darstellung.
Look at: Kopf und Zeilen haben dieselben Spalten; ab `sm` unverändert.
### Device check
Lanes: web, Port 3126. Handy 375 und 393 px, iPad quer: kein waagerechtes Scrollen, Name, Datum, Art und alle drei Marker sichtbar.
### Documentation
`docs/aenderungen.md`.

## Controls per layer
- **Oberfläche:** `scripts/ui/pruefe.mjs` auf der Seite (Überlauf, außerhalb) vorher rot, nachher 0; das Bild sieht device an.

## Sequencing
frontend → critical mit device → docs.

## Acceptance criteria
- [ ] Bei 375 px ragt nichts aus der Karte, der Name ist lesbar.
- [ ] Ab `sm` unverändert.

## Gate A decisions
HG 30.12.2026: „Yes darfst du“ zu „Darf ich die 7 offenen Aufgaben aus Sprint 2 bis 01:00 ohne weitere Rückfrage nach geprüftem Plan bauen, nach `entwicklung` übernehmen und hochladen?“
