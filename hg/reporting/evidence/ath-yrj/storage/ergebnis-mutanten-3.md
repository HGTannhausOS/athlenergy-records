# Durchgang 3 (F9): Ergebnisse, abgelesen aus den Laeufen am 30.12.2026

Erwartung vorher: erwartung-mutanten-3.md. Laeufe nacheinander, nie parallel:
`scripts/stack-env.sh node <scratch>/mutanten-lauf3.mjs` und
`scripts/stack-env.sh node <scratch>/lauf-heil2.mjs`.

## Vor der Aenderung (angriffe.mjs wie in 0e68054)
- p3-m10-kategorien-vertauscht: Exitcode 0, vor Abschnitt 15 1206 Proben 0 rot,
  Abschnitt 15 alle 20 Zeilen geht/abgewehrt, Schluss "OK – 1237 Proben".
  Die Mutante ueberlebt: Befund F9 bestaetigt.
- p3-m11-kategorie-fest: Exitcode 1, "10 von 1237 Proben schlagen fehl"; rot
  B1, B2, B3, B5, B6, C1, C2, C3, C4, C6, jeweils Feld "doppelt" 1 statt 0.

## Nach der Aenderung
- Heil: Exitcode 0, 0 rot, Abschnitt 15 mit 22 Zeilen, "OK – 1239 Proben".
- p3-m10: Exitcode 1, "2 von 1239 Proben schlagen fehl"; rot genau die beiden
  neuen Zeilen-Proben:
  - B1: `Protokoll P>S contraceptive,P>S detail,P>S2 contraceptive`
  - C1: `Protokoll P>S contraceptive,P>S detail,Q>S contraceptive`
- p3-m11: Exitcode 1, "12 von 1239 Proben schlagen fehl"; die 10 von vorher und
  die beiden Zeilen-Proben:
  - B1: `Protokoll P>S detail,P>S detail,P>S2 detail`
  - C1: `Protokoll P>S detail,P>S detail,Q>S detail`
- Vor Abschnitt 15 jeweils 1206 Proben, 0 rot.

Alles wie vorher festgelegt.
