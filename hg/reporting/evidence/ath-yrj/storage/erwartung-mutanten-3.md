# Durchgang 3 (F9): Erwartung vor der Messung

Aufbau Abschnitt 15: P->S detail, P->S contraceptive, P->S2 detail, Q->S detail, Q->S2 contraceptive.

Neu in B1 und C1: je eine eigene Probezeile, die die Protokolleintraege
(`auto_revoke_deactivated`, Athletin P/Q oder Betreuer S/S2) Zeile fuer Zeile als
sortierte Liste `athletin>betreuer kategorie` (Sortierung collate "C") vergleicht.
- B1 (P deaktiviert): `P>S contraceptive,P>S detail,P>S2 detail`
- C1 (S deaktiviert): `P>S contraceptive,P>S detail,Q>S detail`
Abschnitt 15 hat danach 22 Zeilen statt 20; Gesamtzahl 1239 statt 1237.

## p3-m10-kategorien-vertauscht (detail <-> contraceptive im Protokoll)
- **Vor der Aenderung** (Datei wie committet, 0e68054): Abschnitt 15 bleibt ganz gruen,
  Exitcode 0. Begruendung: Zaehlungen je P, Q, S und "doppelt" bleiben gleich
  (B1: P>S detail, P>S contraceptive, P>S2 contraceptive; keine Gruppe doppelt).
- **Nach der Aenderung:** genau 2 rot, die beiden neuen Zeilen-Proben von B1 und C1.
  - B1 ist: `P>S contraceptive,P>S detail,P>S2 contraceptive`
  - C1 ist: `P>S contraceptive,P>S detail,Q>S contraceptive`
  Exitcode 1.

## p3-m11-kategorie-fest (immer 'detail' im Protokoll)
- **Vor der Aenderung:** rot ueber die Zaehlung (Feld "doppelt" 1 statt 0) in
  B1, B2, B3, B5, B6, C1, C2, C3, C4, C6 (10). Gruen: B4, B7, C5, C7, Katalog, direkte Aufrufe.
- **Nach der Aenderung:** dieselben 10 und dazu die beiden Zeilen-Proben (12).
  - B1 ist: `P>S detail,P>S detail,P>S2 detail`
  - C1 ist: `P>S detail,P>S detail,Q>S detail`
  Exitcode 1.

## Heile Fassung nach der Aenderung
Exitcode 0, "OK – 1239 Proben", 0 rot.
