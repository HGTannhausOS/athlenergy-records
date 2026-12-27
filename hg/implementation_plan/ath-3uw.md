# Implementation Plan — ath-3uw

## Task
Die Zusage an Physios sagt, was stimmt, und ein gescheiterter Protokolleintrag bleibt beim Öffnen einer Akte nicht mehr still.

## Context
- **HG 27.12.2026:** Wortlaut **„Das Öffnen und das Exportieren einer Verletzungsakte werden protokolliert.“** Akte und Kurzakte gehen bei gescheitertem Eintrag **mit Hinweis** weiter.
- Planprüfung (`evidence/ath-pz7.21/planpruefung-1.md`, Abschnitt ath-3uw): Jeder Weg der App, der eine einzelne Akte öffnet, schreibt einen Eintrag; an vier Seiten wird ein Fehler dabei nicht gelesen, die Kurzakte zeigt HGs Hinweis nicht.
- `consent_records.version` liest niemand. Ob jemand zustimmen muss, sagt `profiles.consent_accepted_at` (`lib/auth`, `app/page.tsx`): Eine neue Fassung sehen nur neue Physios.
- Skills `datenschutz`, `design-system`.
- Ledger: N 29/60 · Durchgang am 28.12.2026.

## Overall goal
Kein Satz in der Zustimmung ist unwahr, auch nicht im Fehlerfall.

## Agent tasks
### Frontend
1. Satz wörtlich ersetzen, Fassung `physio-v2`. Bestehende Physios bestätigen **einmal neu** (HG, Gate A): ohne Code, über einen Befehl beim großen Update, der `consent_accepted_at` der Physios leert, mit Zählabfrage davor; die alte Zeile in `consent_records` bleibt. Storage legt ihn als Abschnitt in `docs/grosses-update.md` ab (Code zuerst), an der lokalen Datenbank geprobt.
2. Zustimmen bleibt nach einem Teilerfolg möglich (`ignoreDuplicates`; `consent_records` hat keine Regel für Änderungen).
3. Die vier Aktenseiten lesen den Fehler, halten Vorgang und Code im Server-Protokoll fest (keine Person) und zeigen oben: „Dieser Zugriff konnte nicht protokolliert werden.“ Die Kurzakte zeigt denselben Satz. Vorhandenes Hinweis-Bauteil, kein neues Design, keine zusätzliche Runde.
### Backend
`briefing-actions.ts` gibt den Hinweis zurück; die eine Hilfe zum Protokollieren einer Ansicht liegt an einer Stelle, alle fünf Wege rufen sie.
### Storage
Demodaten auf `physio-v2`; Probe: zweimal zustimmen als Physio geht.
### Critical
Review depth: standard.
Look at:
- Die fünf Wege — jeder schreibt einen Eintrag, jeder Fehler wird sichtbar, die Akte bleibt lesbar.
- `consent/physio` — kein Physio wird ausgesperrt.
### Device check
Lanes: web. Physio: Zustimmungsseite, Akte, Verletzung; Athletiktrainer: Kurzakte; je einmal mit gescheitertem Eintrag (Lead misst).
### Documentation
`docs/aenderungen.md`; Records: Frage an die Rechtsberatung in `ledger.md` samt Grenze „Lesen direkt über die Schnittstelle wird nicht protokolliert“ (Lead).

## Controls per layer
- **Hilfe:** Test mit scheiterndem Eintrag. **Verdrahtung:** Textprüfung, dass keine Aktenseite daran vorbei schreibt. **Anzeige:** Browser-Durchgang.

## Sequencing
Backend, Frontend, Storage, critical, Messung, docs.

## Acceptance criteria
- [ ] Der Satz steht wörtlich wie freigegeben, mit neuer Fassung.
- [ ] Ein gescheiterter Eintrag steht im Server-Protokoll und als Hinweis auf dem Bildschirm, an allen fünf Wegen.
- [ ] Zustimmen gelingt auch nach einem Teilerfolg.
- [ ] tsc, alle Testskripte und next build grün.
