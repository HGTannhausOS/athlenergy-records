# Erwartung vor der Messung – angriffe.mjs Abschnitt 15, Durchgang 2 (ath-yrj, 0172 beide Richtungen)

Geschrieben vor dem ersten Lauf mit `--mutante-deaktiviert`. Proben des Abschnitts (Kurzname, Reihenfolge im Lauf):

- K1 Katalog Ausloeser · K2 Katalog Funktion · K3 Katalog Rechte
- B1 Dienstschluessel deaktiviert P · B2 postgres deaktiviert P · B3 P reaktivieren · B4 andere Aenderungen
- B5 P false auf false · B6 P und Q zusammen · B7 Ausloeser wirft bei P
- C1 Dienstschluessel deaktiviert S · C2 postgres deaktiviert S · C3 S reaktivieren · C4 S false auf false
- C5 Physio S2 deaktiviert · C6 P und S zusammen (einmal protokolliert) · C7 Ausloeser wirft bei S
- D1/D2 Direktaufruf Athletin/anon · D3 Athletin deaktiviert sich

Mutanten M1, M2, M5, M6 sind die Dateien aus Durchgang 1 (sie ersetzen nur Ausloeser oder Recht, nicht den Rumpf).
p2-m3, p2-m4, p2-m7, p2-m8, p2-m9 sind neu.

| Mutante | Datei | rot erwartet | gruen erwartet |
|---|---|---|---|
| M1 ohne Ausloeser | m1-ohne-ausloeser.sql | K1, B1, B2, B3, B5, B6, B7, C1–C7 | K2, K3, B4, D1–D3 |
| M2 feuert bei jeder Aenderung | m2-jede-aenderung.sql | K1, B4, B5, C4 | alle anderen |
| M5 auch false auf false | m5-false-auf-false.sql | K1, B5, C4 | alle anderen |
| M6 authenticated darf ausfuehren | m6-ausfuehrbar.sql | K3 | alle anderen |
| M3 loescht alle Freigaben und alle VBG (mit Fehlerhuelle) | p2-m3-alle-freigaben.sql | B1, B2, B3, B5, C1–C6 | K1–K3, B4, B6, B7, C7, D1–D3 |
| M4 schluckt Fehler (neuer Rumpf) | p2-m4-schluckt-fehler.sql | B7, C7 | alle anderen |
| M7 nur Athletin-Seite (Fassung Durchgang 1) | p2-m7-nur-athletin.sql | C1–C7 | alle anderen |
| M8 beendet auch alle Freigaben der Athletinnen, die dem Konto freigegeben haben | p2-m8-zu-weit.sql | C1–C6 | alle anderen (C7: wirft trotzdem) |
| M9 setzt auch die VBG-Freigabe der betroffenen Athletinnen aus | p2-m9-vbg-der-athletinnen.sql | C1–C6 | alle anderen (C7: wirft trotzdem) |

Bei jeder Mutante endet der Lauf nach Abschnitt 15 mit Exitcode 1; die Abschnitte davor laufen ohne Mutante und muessen gruen sein.
