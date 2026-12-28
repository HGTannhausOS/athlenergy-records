# storage ath-a3f Durchgang 3 – Vorhersage der Mutanten (vor dem Lauf geschrieben)

Alle Mutanten auf Kopien im Scratch-Ordner (`s3-m-*.mjs`, `s3-load-*.ts`), nie im Repo.
Runner: `s3-mutanten.mjs`. Gesund: test-akte-schreibwege 35 Pruefungen gruen, test-briefing-load 5 gruen.

## test-akte-schreibwege.mjs (Punkte 1 und 2)

- D0 Vergleich der Aufrufliste des echten Laufs (Datei, Zeile, Tabelle, Befehl, Dienstzugang)
  alte Fassung (HEAD) gegen neue: gleich, 33 mit Nutzerzugang, 0 mit Dienstzugang.
- M1 kein Ausblenden (lauf() gibt die Quellen roh weiter): exit 1, genau 2 FAIL:
  „G1 Kommentare zwischen from und select (heil)“ (Meldung „ohne Befehl dahinter“) und
  „G2 alter Aufruf im Kommentar (heil)“ (Meldung „injuries .delete() braucht DELETE“).
  Echter Lauf gruen (critical Runde 2: ohne Ausblenden gruen, 33 Aufrufe).
- M2 auch Strings ausblenden: exit 1, 25 von 35: die 24 Selbsttestfaelle, deren Meldung aus
  den Quellen kommt, plus „Akte: Schreibwege gefunden“. Gruen bleiben heile Fassung, G1, G2,
  „Befehle aus nachher gelesen“, die 5 SQL-Faelle und „jeder Schreibweg erlaubt“ (keine Aufrufe).
- M3 `//` auch in Strings als Kommentar (naive Regex): exit 1, mindestens
  „// in einem String ist kein Kommentar“ rot. Echter Lauf: ungewiss (haengt davon ab, ob in
  src ein `//` in einem String vor einem Aufruf auf derselben Zeile steht), geschaetzt gruen.
- M4 Blockkommentar bis zum Zeilenende ausgeblendet: exit 1, genau 2 FAIL:
  „Aufruf nach Blockkommentar in derselben Zeile“ und „G1 … (heil)“ (das `.select` hinter dem
  Blockkommentar verschwindet: „ohne Befehl dahinter“). Echter Lauf geschaetzt gruen.
- M5 ZUWEISUNG nur `=` (X1 zurueck): exit 1, genau 1 FAIL: „X1 zusammengesetzte Zuweisung“.
- M6 `[k]:` im Literal nicht als berechnet (X3 zurueck): exit 1, genau 1 FAIL:
  „X3 berechneter Schluessel im Literal“.

## test-briefing-load.mjs (Punkt 3), Mutanten an einer Kopie von load.ts

- B6 (critical) Haken-Abfrage ohne `injury_id`-Filter: exit 1, genau 2 FAIL:
  „A. Therapietreue …“ (erhalten 3, 14, 3, „3/14“) und
  „C. Haken ohne injury_id: Ersetzung greift nicht“. B, C Haken/Schmerz ohne player_id gruen.
- B1 Haken-Abfrage ohne `player_id`-Filter: exit 1, genau 2 FAIL:
  „A. …“ (erhalten 5, 14, 5, „5/14“) und „C. Haken ohne player_id: Ersetzung greift nicht“.
- T1 (Mutante am Test, nicht am Lader) Bestand ohne den Haken an W: exit 1, genau 1 FAIL:
  „C. Haken ohne injury_id: ohne Filter bleibt die Prüfung grün“.
