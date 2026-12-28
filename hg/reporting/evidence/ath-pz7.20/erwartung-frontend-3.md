# Vorhersage vor dem ersten Lauf (frontend-3, ath-pz7.20, critical 2 F1 und F3)

Neue Fälle:
- T31 Zurücknehmen trägt keepalive: (a) Verwerfen, nichts unterwegs, Verlassen; (b) Zurücknehmen wartet hinter einer Meldung und geht nach der Antwort; (c) 250 Kennungen in drei Stücken.
- T32 zweites Verlassen, während eine Anfrage unterwegs ist: das gescheiterte eilige Zurücknehmen (`nachholen`) geht noch einmal hinaus, keepalive, eilig 1, nichts wartet.

Heile Schlange: alles grün.

Neue Mutanten:
- M37 (senden: keepalive nur beim Verlassen, wie vorher) → rot: T31 (a, b, c), sonst nichts.
- M38 = X3 der Prüferin (rueckSofort nimmt `nachholen` nicht mit: Set leer und `nachholen.clear()` weg) → rot: T32, sonst nichts (T24 hat kein zweites Verlassen, T26/T27 haben nichts in `nachholen`).

Alte Mutanten, Vorhersage ändert sich durch T31 oder T32:
- M25 (nach einer Antwort geht die nächste nicht weiter): T3 T6 T7 T8 T10 T14 T18 T23 T24 + T31 (b und c brauchen `weiter`).
- M28 (Verlassen schickt nichts, solange etwas unterwegs ist): T23 T24 T25 T26 T27 + T32.
- M30 (das eilig Geschickte bleibt in der Reihe): T23 T25 T26 + T32 (nach dem zweiten Verlassen steht das Zurücknehmen noch in der Reihe: `wartend` nicht leer).
- M31 (gescheitertes eiliges Zurücknehmen nicht nachgeholt): T24 T26 + T32.
- M32 (`eilig` nie heruntergezählt): T23 T24 T26 + T32 (eilig steht danach auf 2, nicht 1).
- M33 (eiliges Zurücknehmen ohne keepalive): T23 T25 T26 T27 + T32.

KORREKTUR nach dem ersten Lauf (die Vorhersage zu M4 oben war falsch, gemessen: rot T3 T6 T7 T8 T23 T24 T25 T27 T31 T32, T26 nicht rot):
- M4 → T31 und T32 rot, die ich als unberührt vorhergesagt hatte. Mein Fehler: Ich übersah, dass `zuruecknehmen` über `planen(true)` → `senden(false)` geht; ohne die Schutzbedingung geht das Zurücknehmen hinter einer Meldung sofort hinaus statt zu warten. T31b („es wartet auf die Meldung“) und T32 (eilig 1 nach dem ersten Verlassen, denn das Zurücknehmen ging schon über `senden`, nicht über `rueckSofort`) fallen zu Recht.
- M4 → T26 nicht mehr rot, obwohl ich es unverändert ließ. Grund: T26 wurde unter M4 nur über `keepalive` rot (das Zurücknehmen ging ohne keepalive hinaus); seit F1 trägt jedes Zurücknehmen keepalive, und der Rest von T26 (Frist, Abbruch, nächste Anfrage) ergibt unter M4 zufällig dieselben Werte. M4 bleibt von acht anderen Fällen gefangen; T26 prüft weiter die Antwortfrist des eiligen Zurücknehmens (M34).

Alle übrigen Mutanten (M1–M24, M26, M27, M29, M34–M36, S1–S16, S7) behalten ihre Liste, weil T31 und T32 sie nicht berühren:
M3 bleibt gleich, weil T31 nach dem Zurücknehmen eine Sammelfrist abwartet, bevor sie die Antwort prüft; (M4: siehe Korrektur, die ursprüngliche Begründung „bleibt gleich“ war falsch); M12 bleibt gleich, weil T31c nur keepalive und die Summe der Kennungen prüft, nicht Zahl und Größe der Stücke.
