# Erwartung vor der Messung – angriffe.mjs Abschnitt 15 (ath-yrj, 0172)

Geschrieben vor dem ersten Lauf mit `--mutante-deaktiviert`. Proben des Abschnitts (Kurzname):

- K1 Katalog Ausloeser · K2 Katalog Funktion (definer, search_path, trigger) · K3 Katalog Rechte
- B1 Dienstschluessel deaktiviert · B2 postgres deaktiviert · B3 Reaktivieren · B4 andere Aenderungen
- B5 false auf false · B6 zwei Konten · B7 Ausloeser wirft · D1/D2 Direktaufruf Athletin/anon · D3 Athletin deaktiviert sich

| Mutante | Datei | rot erwartet | gruen erwartet |
|---|---|---|---|
| M1 ohne Ausloeser | m1-ohne-ausloeser.sql | K1, B1, B2, B3, B5, B6, B7 | K2, K3, B4, D1–D3 |
| M2 feuert bei jeder Aenderung | m2-jede-aenderung.sql | K1, B4, B5 | K2, K3, B1, B2, B3, B6, B7, D1–D3 |
| M3 loescht alle Freigaben | m3-alle-freigaben.sql | B1, B2, B3, B5 | K1–K3, B4, B6 (P und Q zusammen sehen gleich aus), B7, D1–D3 |
| M4 schluckt Fehler | m4-schluckt-fehler.sql | B7 | alle anderen |
| M5 auch false auf false | m5-false-auf-false.sql | K1, B5 | alle anderen |
| M6 authenticated darf ausfuehren | m6-ausfuehrbar.sql | K3 | alle anderen (D1 bleibt abgewehrt: Postgres ruft Trigger-Funktionen nie direkt) |

Bei jeder Mutante endet der Lauf nach Abschnitt 15 mit Exitcode 1; die Abschnitte davor laufen ohne Mutante und muessen gruen sein.
