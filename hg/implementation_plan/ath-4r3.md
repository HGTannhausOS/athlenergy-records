# ath-4r3 — Änderungsliste und Fahrplan für das große Update vollständig machen

Branch: `task/ath-4r3-update-fahrplan` · Domain: plattform · Tiefe: standard · Bericht: `hg/reporting/ath-4r3.md`

## Context
- Freigabe HG an Gate B von ath-3ch (24.12.2026): vor ath-pz7.2. Fertig, wenn jeder gemergte Branch seit v2.0.0 in `docs/aenderungen.md` steht und jede neue Migration in `docs/grosses-update.md` Reihenfolge, Zählabfrage, Prüfabfrage und Rückweg hat.
- Neu gezählt am 27.12. an 23f1240 (Branchnamen aus den Merge-Nachrichten `main..entwicklung`, Textsuche in `aenderungen.md`): 43 von 77 Branches fehlen: 13 `feat/`, 3 `fix/`, 27 `chore/`. (Am 24.12.: 45 von 71.) Dazu 8 direkte Commits ohne Merge, alle Befunde oder Doku.
- 14 Migrationen in `main...entwicklung`: 0133 bis 0136, 0142, 0145 bis 0153. Einen vollen Abschnitt haben 0133 und 0153. Es fehlen 12.
- `main` steht bei v2.1.5 (13555e0) und hat 0137 bis 0141, 0143, 0144 schon. Die 14 kommen dort also **nicht in Nummernfolge** an: 0134 läuft nach 0144. Die CI spielt immer in Nummernfolge ein; die echte Reihenfolge hat noch niemand geprüft.
- Reihenfolge laut Kopf der Migrationen (vom Lead gelesen, in dieser Aufgabe zu belegen):
  - **vor dem Code:** 0134, 0135, 0136, 0145, 0146, 0147, 0149, 0150, 0151, 0152. Setzt voraus: 0145 → 0134, 0146 → 0144, 0152 → 0147. Der Kopf von 0151 nennt keine Reihenfolge; der neue Code ruft `setze_tageswerte_einrichtung`, also davor.
  - **frei:** 0142, 0148, 0153 (setzt 0138 voraus). 0142 und 0148 kommen mit in den Block vor dem Code, 0148 kann auch sofort laufen. 0153 kommt ans Ende, weil sie Tabellen sperrt und sich selbst prüft.
  - **nach dem Code:** 0133.
- Critical (Plan, Runde 1): Keine der 14 überschreibt etwas aus 0137 bis 0144; die echte Reihenfolge hält nach dem SQL-Text.
- Zwischen 0152 und dem neuen Code: kein GPS-Import, keine Korrektur in der GPS-Datenpflege (Kopf von 0152).
- Welche der 21 Migrationen ab 0133 in der echten Datenbank sind, weiß kein Agent, und das Repo widerspricht sich: 0137 bis 0144 liegen seit Anfang Dezember auf `main`, `docs/fehlerarchiv.md:221` nennt sie am 08.12. „noch nicht eingespielt"; 0145 wurde am 08.12. versucht und scheiterte; zu 0148 steht in `docs/befunde.md:121` „HG 09.12. ‚jetzt'". Der Fahrplan beginnt deshalb mit einer Abfrage über alle 21.
- `docs/fehlerarchiv.md`: „Halb umgestellt" (0133, erst Code dann Migration) und „Behauptung statt Rechnung".
- Ledger: N 11/60 · G 11/15. Hygiene-Einträge zu diesen Dateien: keine.

## Storage
Schreibt in diesem Durchgang `docs/grosses-update.md` (Ausnahme von der Pfadregel, nur diese Datei) und, wo nötig, `supabase/rueckweg/`. Migrationen selbst werden **nicht** geändert.
- Abschnitt 2 neu: Übersicht aller 14 (Nummer, was, wann, setzt voraus, ändert Daten ja/nein), dann der Ablauf:
  1. **Was ist schon da:** eine Abfrage mit je einem Kennzeichen für 0133 bis 0153 (21 Stück), nur aus dem Katalog, damit sie auf jedem Teilstand läuft. Zweig „fehlt eine von 0137 bis 0141, 0143, 0144": erst diese, in Nummernfolge, mit der Abfrage aus ihrem Kopf.
  2. **Migrationen vor dem Code**, einzeln in fester Reihenfolge, jede mit Haken, einem Satz, Abbruchgrund. Davor **eine** gemeinsame Zählabfrage, danach **eine** gemeinsame Prüfabfrage.
  3. **Code live.** Schritte 2 und 3 in einer Sitzung; dazwischen kein GPS-Import, keine Korrektur in der GPS-Datenpflege, keine neue Mannschaft.
  4. **0133, dann 0153.**
- Abfragen: ohne Platzhalter, ohne Änderung, keine Werte einzelner Personen. Strukturwerte (müssen genau stimmen) getrennt von Datenwerten („vorher + erwartete Änderung", nie eine Demo-Zahl). Heißt der alte Schlüssel auf `load_entries` anders als 0152 erwartet: **Halt**.
- Je Migration: darf sie ein zweites Mal laufen? 0136 nach dem neuen Code **nicht** (stellte bewusst ausgeschaltete Mannschaften an).
- Je Migration: was der alte Code (13555e0) damit tut, mechanisch gesucht (`git grep`), mit Datei und Zeile im Bericht.
- Rückweg je Migration als SQL oder begründetes „bleibt drin", mit „erst Rückweg von …", und was verloren geht. 0152 stellt die Fassung von `athlet_gps_tag` aus 0147 wieder her. 0136: vorher festhalten, welche Mannschaften eine Zeile bekommen, oder „bleibt drin".
- Eigener Abschnitt **„Code zurück"**: nach 0133 erst deren Rückweg, dann der alte Code (sonst löscht jedes Speichern einer Betreuerin ihre Zyklus-Freigaben). Benannt: Seitengewichte können veralten, GPS-Import scheitert.
- Die Abschnitte 0133 und 0153 bleiben im Inhalt; „Diese Liste ist nicht vollständig" entfällt.
- Zeigt die Probe, dass eine Migration geändert werden muss: anhalten, Befund an den Lead, HG entscheidet. Kein Umweg im Fahrplan.

**Probe in der echten Reihenfolge**, nur auf dem lokalen Stack dieses Projekts (Ports 5532x), nur aus diesem Worktree und über sein `scripts/stack-env.sh`:
- Nie die `supabase/config.toml`, `lokal-env.mjs` oder eine Umgebungsdatei des alten Stands benutzen: dessen Ports gehören dem Stack eines anderen Projekts.
- Ausgangsstand: leere Datenbank, darauf 0001 bis 0132, 0137 bis 0141, 0143, 0144, dann das Demo-Skript von 13555e0 aus dem Scratch. Den Reset gibt der Lead frei.
- Einspielen mit `psql -v ON_ERROR_STOP=1 -1`, Exitcode je Schritt im Bericht. Gegenprobe: eine absichtlich kaputte Kopie wird rot und lässt nichts stehen. Wie sich der SQL-Editor bei einem Fehler verhält, bleibt „ungeprüft".
- Fahrplan Schritt für Schritt, jede Abfrage wörtlich aus der Datei. Schritt 2 zweimal (Wiederholbarkeit).
- Rechte: `scripts/sicherheit/angriffe.mjs` nach Schritt 2 und nach Schritt 4, dazu eine Tabelle je Rolle für Spieltage, Absagen, Profil eines Freundes, `athlet_gps_tag`, `setze_tageswerte_einrichtung`.
- **Halt nach Schritt 2:** der Lead startet die alte App (13555e0) gegen diesen Zwischenstand und öffnet die Hauptseiten je Rolle, trägt einen Satz ein.
- Rückwege einzeln in dem Stand, in dem man sie bräuchte, danach die abhängigen Funktionen aufrufen. „Code zurück" einmal nachspielen, Freigaben vorher und nachher gezählt.
- Schemavergleich mit der Nummernfolge: Regeln, Funktionsrümpfe, Rechte, Schlüssel, Trigger, Standards, Spaltenfolge. Gegenprobe: ohne 0142 muss er abweichen.
- Zum Schluss der Stack wieder auf dem Stand von `entwicklung` mit Demodaten.

**Prüfung in `scripts/test-migrations.mjs`:** Der Fahrplan nennt an einer Stelle, was schon auf `main` ist. Jede andere Migration braucht dort einen Abschnitt oder eine Zeile. Ohne Git, denn die CI holt nur einen Commit; die Marke wird einmal gegen 13555e0 belegt. Selbsttest mit kaputter und heiler Fassung. Abschnitt 3 bekommt den Haken „Marke nachziehen".

## Docs
Nach Storage, im selben Worktree.
- `docs/aenderungen.md`: die 43 fehlenden Branches. Je `feat/` und `fix/` eine Zeile, aus den Commits und dem Code belegt, nicht aus dem Namen geraten. Die 27 `chore/` gebündelt in wenige Zeilen, jeder Branchname genannt. Spalte Migration mit Nummer.
- Vorhandene Zeilen nur ändern, wenn die Nummer der Migration fehlt oder falsch ist.
- `ARCHITEKTUR.md`: die Zeile zu `test-migrations.mjs` ergänzen.

## Frontend, Backend, Compliance, Device
Nicht nötig: kein App-Code.

## Critical
Tiefe standard, Plan und Diff. Look at:
- Reihenfolge und Voraussetzungen aller 14 Migrationen, gegen ihren SQL-Text und gegen den alten Code auf `main`: Was bricht in der Zeit zwischen Migration und Code?
- Rechte und Regeln im Übergang: Sieht jemand in einem Zwischenstand mehr als vorher oder nachher (0135 Spieltage, 0147 GPS, 0148 Freunde, 0151 Trainer)?
- Zähl- und Prüfabfragen: laufen sie auf dem Stand vor der Migration (keine Spalte, die es noch nicht gibt), geben sie keine Gesundheitswerte einzelner Personen aus, und werden sie bei einem Fehlschlag sichtbar falsch?
- Rückwege: Datenverlust benannt?
- Prüfung in `test-migrations.mjs`: kann sie rot werden?

## Device check
Nicht nötig.

## Controls per layer
- Rechte im Übergang: Angriffsproben und Tabelle je Rolle an zwei Zwischenständen.
- Alter Code im Übergang: Blick des Leads, eine Stichprobe der Hauptseiten.
- Reihenfolge und SQL: Probe von `main` aus, Schemavergleich. Belegt den lokalen Stand, nicht die echte Datenbank.
- Vollständigkeit der Migrationen: neue Prüfung in `check.mjs`.
- Vollständigkeit der Branches: Zählung des Leads vorher und nachher. Kein dauerhafter Riegel, denn die CI kennt die Merge-Geschichte nicht.
- Offen: Inhalt und Stand der echten Datenbank. Dafür die erste Abfrage des Fahrplans, die HG laufen lässt.

## Sequencing
Critical (Plan) → Gate A → Storage → Critical (Diff) → Docs → CI → Gate B.

## Acceptance criteria
- [ ] Jeder gemergte Branch seit v2.0.0 steht in `docs/aenderungen.md` (Zählung: 0 fehlen).
- [ ] Jede der 14 Migrationen hat Reihenfolge, Zählabfrage oder „ändert keine Daten", Prüfabfrage und Rückweg.
- [ ] Der Fahrplan ist lokal vom Stand `main` aus einmal ganz durchgelaufen, das Schema stimmt danach mit `entwicklung` überein.
- [ ] Die erste Abfrage erkennt jede der 21 Migrationen einzeln, lokal belegt am Stand `main` (7 da, 14 fehlen) und nach Schritt 2.
- [ ] `check.mjs` wird rot, wenn eine Migration weder als „auf main" markiert ist noch im Fahrplan steht.
- [ ] `check.mjs` grün, CI grün mit SHA.

## Plan review
Critical, Runde 1 an 23f1240, Tiefe standard: concerns, 13 Befunde (1 bedingt a, 8 b, 4 h). Alle eingearbeitet. Der bedingte a-Befund (0148) geht als Frage an HG.

## Gate A decisions
- 27.12.2026, HG, Dialog: Plan (Freigeben / Nur die Änderungsliste / Erst besprechen) → **Freigeben**, samt Zurücksetzen und Wiederherstellen der lokalen Testdatenbank.
