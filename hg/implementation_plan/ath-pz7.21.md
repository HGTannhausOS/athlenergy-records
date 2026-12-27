# Implementation Plan — ath-pz7.21

## Task
Wird ein Tracker-Name einem anderen Athleten zugeordnet, wandern alle schon importierten Werte dieses Namens mit, auch mehr als 1 000, und ein Abbruch lässt sich durch erneutes Speichern beenden.

## Context
- **HG 27.12.2026 (Gate A, freigegeben):** „Ja, alle (Recommended)“: Alle Werte dieses Namens in der Mannschaft wandern zum gewählten Athleten.
- `src/app/admin/monitoring/tracker/zuordnung-actions.ts` `setNameMapping`: liest Quelle und Ziel ohne Blättern; schreibt die Zuordnung **zuerst**; „nächste freie Einheit“ zählt nur, was beim Ziel steht.
- Planprüfungen: ath-pz7.18 und **27.12.2026** (critical, concerns, `evidence/ath-pz7.21/planpruefung-1.md`), alle Befunde übernommen. Zwei Fehler sind heute erreichbar: (1) Ändert das Importformular eine gemerkte Zuordnung, bleiben die alten Werte beim alten Athleten, und die Zuordnungsseite kann es nicht beheben. (2) Hat die Quelle an einem Tag zwei Einheiten und das Ziel schon eine, bricht das Umhängen ab oder zwei Einheiten verschmelzen still (mit Node nachgestellt).
- Migration 0152: Schlüssel (Athlet, Tag, Einheit, Kennzahl), `session_no` 1–9. `lib/import/abgleich` (`waehleEinheit`, `gleichGespeichert`) beantwortet „frei“ und „gleich“ schon für den Import. `lib/tracker/schreibrecht.darfSchreiben`: Rolle **und** Mannschaft.
- **Bewusst nicht Teil:** Werte ohne Herkunftsnamen (vor 0099); wer die Mannschaft gewechselt hat, gehört nicht mehr zum Kader und behält seine Werte (Meldung nennt es nicht, benannte Grenze); `daten-actions.ts` hat dieselbe schwache Rechteprüfung (eigener Befund).
- Ledger: N 29/60 · Durchgang am 28.12.2026.

## Overall goal
Nach „gespeichert“ liegt kein Wert dieses Namens mehr bei einem anderen Athleten der Mannschaft; nach einem Fehler sagt die Meldung, was steht, und ein zweiter Versuch macht es fertig.

## Agent tasks
### Backend
1. **Quelle aus dem Zustand:** alle Zeilen mit diesem Namen bei Athleten **dieser Mannschaft** (Kader, auch inaktive), die nicht der Ziel-Athlet sind (HG, Gate A). Auch wenn die Zuordnung schon stimmt. Über `selectIn`; ein Lesefehler ändert nichts. „Überspringen“ hängt wie heute nichts um.
2. **Rechte:** `darfSchreiben(teamId)` in `setNameMapping` und `forgetNameMapping`; der Ziel-Athlet muss zum Kader gehören.
3. **Verteilung** als reine Funktion in `lib/tracker/`: belegt ist, was beim Ziel steht, plus jede Nummer, die eine Quell-Gruppe behält; vergeben wird erst danach. `abgleich` rufen statt nachbauen. Über 9: ablehnen, nichts geändert.
4. **Schreiben:** ganze Gruppen gebündelt (gleiche Zielnummer, höchstens 150 Kennungen), jede Zahl geänderter Zeilen geprüft; Zuordnung **zuletzt**; Schritte über `lib/actionGuard`.
5. **Test** gegen eine Attrappe, die Schlüssel, 1–9 und die 1 000er-Grenze durchsetzt: 1 200 Werte; Schleife über **jede** Abbruchstelle, je als Fehler und als „ausgeführt, Antwort verloren“, zweiter Lauf → derselbe Endstand wie ohne Abbruch. Gegenproben: alte Leseform, alte Reihenfolge, alte Verteilung.
### Frontend
`zuordnung/page.tsx`: Zählung je Name über `selectIn` (heute ab 1 000 Zeilen still zu klein). Sonst keine sichtbare Änderung.
### Storage
not needed for this task
### Critical
Review depth: standard — verschiebt Messwerte zwischen Personen.
Look at:
- `setNameMapping` — kein Wert bleibt zurück, keiner geht verloren, beim Ziel wird nichts gelöscht; zweiter Lauf nach jeder Abbruchstelle; fremde Mannschaft unberührt.
- Verteilung — nie zwei Gruppen unter einer Nummer, nie über 9.
### Device check
not needed for this task (Endstand prüft der Test; Lead sieht die Zuordnungsseite einmal an)
### Documentation
`ARCHITEKTUR.md` (neue Zeile), `docs/aenderungen.md`, `docs/fehlerarchiv.md`.

## Controls per layer
- **Regel:** Testskript mit Gegenproben. **Aktion:** echte Aktion gegen die Attrappe. **Datenbank:** keine Klammer um alle Schreibaufrufe (benannt), deshalb wiederholbar.

## Sequencing
Backend, Frontend, critical, docs.

## Acceptance criteria
- [ ] Bei keinem anderen Athleten der Mannschaft bleibt ein Wert mit diesem Namen; beim Ziel stehen alle, abzüglich der als doppelt gemeldeten.
- [ ] Keine zwei Gruppen teilen Tag und Einheit.
- [ ] Nach einem Abbruch an jeder Stelle bringt ein zweiter Lauf denselben Endstand.
- [ ] Mehr als 9 Einheiten: abgelehnt, nichts geändert.
- [ ] tsc, alle Testskripte und next build grün.
