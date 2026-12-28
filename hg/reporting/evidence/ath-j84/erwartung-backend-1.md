# Vorhersage Mutanten backend 1 (ath-j84) — vor dem Lauf geschrieben

Lauf: `node scripts/test-loeschen.mjs <kopie>/staff/loeschen.ts [--akte=<kopie>] [--hub=<kopie>]`, Kopien im Scratch.
Erwartung je Mutante: Exitcode 1, rot genau die genannten Pruefungen (Namen wie im Test).

- M1 loeschen.ts: `ursacheVon` gibt bei 500 "unklar" statt "eintraege".
  Rot: "(b) deleteUser-Fehler: Meldung", "(d) alle scheitern" bleibt gruen (nur Namen), "F4 Zweig bleibt",
  "F3 gemischt 500 und Status 0", "P3-1 Mannschaft: 504 und 500 gemischt", "(b) Konto: Fehler wird gemeldet",
  "j84 Konto 500: Satz nach Regel 4", "j84 Konto 500 alter Text: Satz", "j84 Mannschaft 500: Satz fuer Athletenkonten".
- M2 loeschen.ts: der Konto-Satz auch bei "dienst" statt DIENST.
  Rot: "F3 Konto: Netzfehler …", "F3 Konto: Gateway 503", "P3-3 Konto: 502 ohne name", "P3-3 Konto: Status 0 ohne name",
  dazu "j84 kein Deaktivieren bei netz/gateway/gatewayOhneName/netzOhneName".
- M3 loeschen.ts: `inAktenBenutzt` prueft den Schluessel nicht.
  Rot: "j84 anderer Schluessel (Konto) → null", "j84 Vorlagenschluessel als test → null", "j84 Testschluessel als vorlage → null",
  "j84 laengerer Name → null".
- M4 loeschen.ts: `inAktenBenutzt` prueft den Code nicht.
  Rot: "j84 42501 mit Schluessel im Text → null", "j84 Code fehlt → null".
- M5 loeschen.ts: Schluessel ohne Anfuehrung gesucht.
  Rot: "j84 laengerer Name → null" (nur diese).
- M6 akte/actions.ts: im catch von deleteTestDef fehlt `throw e`.
  Rot: "j84 Verdrahtung deleteTestDef" (Teil „wirft weiter“).
- M7 akte/actions.ts: deleteTestDef ruft `inAktenBenutzt(e, "vorlage")`.
  Rot: "j84 Verdrahtung deleteTestDef" (Teil „Art test“).
- M8 akte/actions.ts: deleteAnamnesisTemplate ohne try/catch (Stand vor ath-j84).
  Rot: "j84 Verdrahtung deleteAnamnesisTemplate".
- M9 hub/actions.ts: deletePlayerAsAT wieder mit rohem `deleteUser` und „Fehler: …“.
  Rot: "j84 Verdrahtung deletePlayerAsAT".
- Heile Kopien (alle drei Dateien unveraendert kopiert): gruen, Exit 0.
