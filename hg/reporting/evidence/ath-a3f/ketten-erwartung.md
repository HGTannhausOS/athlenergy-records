# Vorhersage der Ketten K2–K6 (vor dem Lauf geschrieben, 28.12.2026)

Ausgangsstand: lokal nach 0166 (164 Migrationen). Jede Kette in einer
Transaktion mit rollback. N0 = Katalog am Anfang jeder Kette.

## K2 – 0164 und ein erneuter Teil von 0078 (die Funktion)
- erneutes 0164 nach 0166: **bricht ab** mit „Andere Regeln als die vierzehn
  erwarteten fragen can_treat_player“ (0164 Zeile 303; die md5-Pruefung davor
  sagt „vorher schon wie 0164“).
- Teil 0078 (Funktion): Schritt 1 F: 0164 false, 0166 true.
- 0166 danach: **bricht ab** („hat nicht den Rumpf aus 0164“).
- 0164 danach: **bricht ab** (wie oben, Zeile 303).
- Rueckweg 0166: laeuft (prueft die Funktion nicht). 0164 laeuft, 0166 laeuft.
  **N1 = N0.** Schritt 1 N1: alles wie N0 (0164, 0165, 0166 true).
- Rueckweg 0164 nach 0166: laeuft. Schritt 1 R164: 0164 false, 0166 true.
  0166 danach bricht ab (md5), 0164 bricht ab (Zeile 303). Rueckweg 0166,
  0164, 0166 laufen. **N2 = N0.**
- Rueckweg 0166, dann Rueckweg 0164: beide laufen. Schritt 1 RR: 0164 false,
  0166 false. 0164, 0166 laufen. **N3 = N0.**

## K3 – 0154
- erneutes 0154 nach 0166: **bricht ab** („Die Regeln entsprechen weder dem
  Stand vor noch dem nach 0154“, pain_reports_insert/_update anders).
- Rueckweg 0154 nach 0166: **laeuft durch** (keine Vorpruefung; er fasst nur
  Leseregeln an). Probe zeigt „ABBRUCH-PROBE NICHT abgebrochen“ – erwartet.
- Rueckweg 0166, Rueckweg 0154, 0154, 0166: laufen. **N1 = N0.**
- Rueckweg 0166, 0154 (zweiter Lauf), 0166: laufen. **N2 = N0.**
- Rueckweg 0154 (laeuft), dann 0154: **bricht ab**; Rueckweg 0166, 0154,
  0166 laufen. **N3 = N0.**

## K4 – erneuter Teil von 0078/0080 (Regeln for all)
- Schritt 1 T: 0166 false (ALL vorhanden, 36 statt 33 Regeln).
- Rueckweg 0166 jetzt: **bricht ab** (Stand weder nachher noch vorher).
- 0166: laeuft und entfernt die drei. **N1 = N0**, Schritt 1 N1: 0166 true.

## K5 – 0165
- 0165 erneut: laeuft („vorher schon wie 0165“). **N1 = N0.**
- Rueckweg 0165: laeuft. Schritt 1 R165: 0165 false, 0166 true.
- 0165: laeuft. **N2 = N0**, Schritt 1 N2: 0165 true, 0166 true.

## K6 – Rueckweg 0155 nach 0166
- Rueckweg 0155: laeuft. Schritt 1 R155: 0155 false, 0166 true (lokal hatte
  PUBLIC vor 0155 nichts auf den Tabellen; authenticated unveraendert).
- Rueckweg 0166 dann: laeuft (Probe „NICHT abgebrochen“, unabhaengig).
- 0166 dann: **bricht ab** („anon oder PUBLIC hat Rechte … Erst 0155“).
- 0155: laeuft. **N1 = N0.**
- Rueckweg 0166, Rueckweg 0155: laufen; 0155, 0166: laufen. **N2 = N0.**
