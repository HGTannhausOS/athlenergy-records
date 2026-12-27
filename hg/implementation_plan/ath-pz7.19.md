# Implementation Plan — ath-pz7.19

## Task
Ohne Protokolleintrag gibt es keinen VBG-Export.

## Context
- **HG 27.12.2026:** „VBG-Export abbrechen“, wenn der Eintrag scheitert. Gate A freigegeben 27.12.2026.
- `src/app/admin/progress/vbg/export-actions.ts`, letzter Rückgabeweg: der einzige mit Daten (alle anderen von critical geprüft, `evidence/ath-pz7.21/planpruefung-1.md`, Abschnitt ath-pz7.19).
- Ledger: N 29/60 · Durchgang am 28.12.2026.

## Overall goal
Keine Gesundheitsdaten verlassen die App ohne Nachweis.

## Agent tasks
### Backend
1. Scheitert der Eintrag (Fehler oder Wurf): `ok: false` und nur `message`: „Nicht exportiert: Der Protokolleintrag konnte nicht gespeichert werden. Bitte erneut versuchen.“ Code nur ins Server-Protokoll.
2. `VbgExportResult` als Unterscheidung: ohne `ok: true` lässt der Typ keine Daten zu; `hinweis` entfällt. Überholten Kommentar ersetzen.
3. `test-actionguard.mjs` (Zeile zum alten Hinweis) ersetzen. Test an der echten Aktion oder am letzten Schritt **mit** Prüfung der Verdrahtung: Schlüssel der Antwort genau `ok` und `message`. Gegenproben: alte Reihenfolge; Rückgabe mit Datei bei `ok: false`.
### Frontend
Den überflüssigen Hinweis-Zweig in `VbgExportPanel.tsx` entfernen.
### Storage
not needed for this task
### Critical
Review depth: quick — ein Rückgabeweg.
Look at: `buildVbgExport` — kein Rückgabeweg mit Daten ohne gespeicherten Eintrag.
### Device check
not needed for this task
### Documentation
`docs/aenderungen.md`.

## Controls per layer
- **Aktion:** Test mit scheiterndem Eintrag, dazu der Typ (`tsc`).

## Sequencing
Backend mit dem einen Frontend-Handgriff, critical, docs.

## Acceptance criteria
- [ ] Scheitert der Eintrag, enthält die Antwort nur `ok` und `message`.
- [ ] tsc, alle Testskripte und next build grün.
