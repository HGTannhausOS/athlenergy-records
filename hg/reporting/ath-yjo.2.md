# Report — ath-yjo.2

Plan: `hg/implementation_plan/ath-yjo.2.md`

### Dispatched
- storage 1 (28.12.2026)
- critical 1 (28.12.2026)

### Specialist reports

## Storage report — ath-yjo.2

Did:
- `supabase/migrations/0164_akte_nur_behandelnde.sql` (neu): `can_treat_player(p uuid)` per create or replace, gleiche Signatur, `stable`, `security definer`, `search_path = public`. Neuer Rumpf: Rolle in ('physio','athletic_trainer','admin') (canTreatRole wörtlich zitiert aus `src/app/akte/actions.ts:14–17`) **und** der alte Rumpf `coaches_team(pl.team_id)` Zeichen für Zeichen. Die Form `exists … and exists …` ist nie null. `revoke all … from public, anon`, `grant execute … to authenticated, service_role`, Kommentar am Objekt („… Nie fuer Leseregeln …“). Eine Transaktion, `lock_timeout` 5 s.
  - Vorprüfung: Rumpf-md5 wie 0078 oder 0164; Rechte wie nach 0155; genau die 14 Regeln fragen die Funktion; coaches_team wie 0015 (nur Meldung).
  - Selbstprüfung: Merkmale unverändert; md5, definer, stable, search_path und EXECUTE nur authenticated/service_role; genau 14 Regeln und alle Regeln in public unverändert; kein nicht-interner Trigger auf den 13 Tabellen; keine Funktion in public schreibt in sie.
  - Kopf: drei Zählabfragen ohne Platzhalter (staff_teams je Rolle mit `ab_0164`; Autoren außerhalb der Liste, als Untergrenze beschrieben; Subjekte mit Zuordnung), LESEN, NICHT TEIL (ath-a3f, ath-d1v), LAUFZEIT mit Zahlen, REIHENFOLGE.
- `supabase/rueckweg/0164_rueckweg.sql` (neu): Rumpf aus 0078 wörtlich, `comment … is null`. Vorprüfung: md5 0164 oder 0078 (zweiter Lauf), Rechte wie nach 0155, sonst Abbruch „Lief der Rueckweg 0155 schon? Erst diesen Rueckweg, dann Rueckweg 0155“. Selbstprüfung: Merkmale, md5 0078, Regeln unverändert. Der Kopf sagt, dass er ath-72i wieder öffnet.
- `scripts/sicherheit/angriffe.mjs`: zwei neue Abschnitte nach Abschnitt 10, 228 + 11 neue Proben (695 gesamt).
  - **Abschnitt 11** „Die Akte schreibt nur, wer behandelt (ath-yjo.2, 0164)“, mit Option `--mutante <datei>`. Proben:
    - Trainer mit staff_teams-Zeile (36 Angriffe) und Athlet mit staff_teams-Zeile (36 Angriffe) auf die Akte eines Athleten von X;
    - Physio und Athletiktrainer je 36 erlaubt, Admin 13 erlaubt;
    - Mannschaftsgrenze (fremder Physio, fremder Athletiktrainer, Athletiktrainer nur über profiles.team_id; je 13);
    - Trainer-Notiz erlaubt (2), eigener Schmerzbericht und eigenes Reha-Häkchen des Athleten erlaubt (4);
    - eigene Akte lesen für Athlet mit Zuordnung und Trainer als Subjekt (je 13, davon 9 Angriffe und 3 erlaubt; injury_notes ist ohnehin gesperrt).
    - Marken ath-a3f und ath-d1v an den betroffenen Wegen.
  - **Abschnitt 12** „Jede Tabelle in public hat Zeilenrechte (ath-hl3)“:
    - geprüft werden r/p ohne relrowsecurity, v ohne security_invoker (als boolean gelesen), m/f als Fehler, Tabellenzahl > 0;
    - eigene Transaktion, keine Namensausnahme;
    - 9 Selbsttests: Tabelle, partitionierte Tabelle und Partition ohne RLS, Sicht ohne Option, Sicht mit false, matview → gemeldet; Tabelle mit RLS, Sicht mit on, Sicht mit true → nicht gemeldet;
    - der Kommentar „WAS SIE NICHT SIEHT“ nennt `using (true)`, RLS ohne Regel, andere Schemata und Spaltenrechte.
- `docs/grosses-update.md`:
  - Zählung 22 → 23 Migrationen; Ablaufsatz und „0164 kam danach dazu“.
  - 2.1: Zeile 0164 (nach 0155, im Ablauf nach 0161, vor 0159; unabhängig vom Code und von 0161; nach erneutem Teil von 0078 noch einmal; Rückweg vor dem von 0155).
  - 2.2: Schritt-1-Zeile `0164` (md5-Vergleich des Rumpfs), Erwartung 30 Zeilen mit 9 true und 21 false, Erläuterung.
  - 2.5: Reihenfolge mit 0164, Haken mit dem Dateinamen, Wiederholungsregel, Schluss „30 von 30“.
  - 2.6: 0164 ohne bestimmten Code; achtes Paar „erst Rückweg 0164, dann Rückweg 0155“ mit Ausweg; Tabellenzeile Rückweg 0164; Unabhängigkeitssätze.
  - Neuer Abschnitt „0164“ mit 0164-A (Abfragen `0164`, `0164-autoren`, `0164-subjekte`, `0164-regeln`), 0164-B, 0164-C, Rückweg und dem stillen Zurücksetzen durch einen erneuten Teil von 0078.
- 0164 ist lokal eingespielt und bleibt es (`supabase migration up --local`). schema_migrations hat jetzt 0160, 0161, 0164.

Why:
- 0078 fragte in `can_treat_player` nur `coaches_team`, also jedes Konto mit staff_teams-Zeile ohne Rolle. Die App lässt nur canTreatRole schreiben. Darum eine Positivliste wie in 0158/0161, und der alte Rumpf bleibt wörtlich als zweite Hälfte: Für Physio, Athletiktrainer und Admin ändert sich nichts, Trainer und Athlet fallen heraus.
- Die Regeln selbst bleiben unangetastet. So bleiben ath-a3f und ath-d1v (Umfang der Regeln) unentschieden, wie der Brief verlangt.
- Die Leseänderung ist eine Folge der `for all`-Regeln. Sie trifft nur den Sonderfall „eigene Akte bei eigener Zuordnung“ und ist gewollt (Kopf LESEN).
- Rückweg 0164 läuft vor Rückweg 0155: Er prüft den Rechtestand nach 0155 und bricht sonst ab (Kette K3 belegt den Abbruch, K10 den Ausweg).

Interface:
- Keine neue Tabelle, Spalte oder Funktion. `public.can_treat_player(p uuid) returns boolean`: Signatur, Eigenschaften und Rechte sind unverändert (`{postgres=X/postgres,authenticated=X/postgres,service_role=X/postgres}`).
- Neu ist die Bedeutung: true nur für Rolle physio, athletic_trainer oder admin **und** `coaches_team` der Mannschaft des Athleten. Sie wird nie null.
- Diese 14 Regeln fragen die Funktion, keine Regel wurde geändert:
  - die 11 `…_write` (`for all`) auf anamnesis_records, injuries, injury_history, injury_phases, injury_todos, physio_recommendations (`physio_recos_write`), physio_sessions, rehab_goals, rehab_plan_checks, rehab_plan_items und rehab_test_results;
  - injury_notes_update, pain_reports_insert und pain_reports_update.
- Für backend und frontend ändert sich nichts. Die Akte-Aktionen verlangen schon canTreatRole, der Trainer legt Notizen weiter über `injury_notes_insert` (can_coach_player) an, und der Athlet schreibt Schmerz und Reha-Häkchen über den eigenen Zweig `player_id = auth.uid()`.
- Ein Konto mit Rolle trainer oder player und staff_teams-Zeile der eigenen Mannschaft liest über den Nutzerzugang 9 Tabellen der eigenen Akte nicht mehr. Wer der App diese Lesart verspricht, muss über den Dienstzugang gehen (die Reha-Sicht des Athleten tut das schon).

Evidence:
- **Reihenfolge, wie verlangt.** Die Messungen liegen im Scratch.
  1. Die Vorhersage steht in `erwartung-vor-0164.md`, geschrieben bevor Abschnitt 11/12 oder 0164 je lief; 0164 war bis dahin nur trocken gelaufen. Vorhergesagt: 228 neue Proben in Abschnitt 11, davon 90 rot ohne 0164 (Trainer 36, Athlet schreibt 36, Athlet liest eigene 9, Trainer als Subjekt liest eigene 9). Abschnitt 12 ohne Rot.
  2. Messung ohne 0164 (`angriffe-vor-0164-2.txt`): Exit 1, „90 von 695 Proben schlagen fehl“. Rot sind 45 „Athlet mit staff_teams-Zeile“ (36 Schreiben, 9 Lesen), 36 „Trainer mit staff_teams-Zeile“ und 9 „Trainer mit staff_teams-Zeile als Subjekt einer Akte“, genau wie vorhergesagt. Abschnitt 12: „Zeilenrechte geprueft: 83 Tabellen, 0 Sichten“, alle 9 Selbsttests richtig. Der erste Lauf (`angriffe-vor-0164.txt`) brach in Abschnitt 12 ab (`unknown || "char"`, behoben mit `relkind::text`). Seine Rotliste in Abschnitt 11 war dieselbe.
  3. Eingespielt (`migration-up-0164.txt`): „Applying migration 0164_akte_nur_behandelnde.sql … Migrations applied“. Zustand danach: treat=0164, ACL unverändert, Kommentar gesetzt.
  4. Danach (`angriffe-nach-0164.txt` und nach allen Änderungen noch einmal `angriffe-schluss.txt`): Exit 0, „OK – 695 Proben“.
- **Mutanten** (`mutante-M1..M6.sql`, je ein Lauf mit `--mutante`, auf dem Stand 0164; `angriffe-mutante-M*.txt`):

  | Mutante | vorhergesagt | gemessen | rote Proben |
  |---|---|---|---|
  | M1 `trainer` in der Liste | 45 | 45 | 36 „OFFEN Trainer mit staff_teams-Zeile“, 9 „OFFEN Trainer mit staff_teams-Zeile als Subjekt einer Akte“ |
  | M2 ohne physio | 36 | 36 | 36 „KAPUTT Physio“ |
  | M3 ohne athletic_trainer | 36 | 36 | 36 „KAPUTT Athletiktrainer“ |
  | M4 ohne admin | 13 | 13 | 13 „KAPUTT Admin“ |
  | M5 nur coaches_team (= Rumpf 0078, Wirkung des Rückwegs) | 90 | 90 | dieselben 90 wie ohne 0164 (diff der `!!!`-Zeilen leer) |
  | M6 nur Rolle | **39** | **36** | je 12 „OFFEN Physio einer anderen Mannschaft“, „OFFEN Athletiktrainer einer anderen Mannschaft“, „OFFEN Athletiktrainer nur ueber profiles.team_id“ |

  M6 weicht von der Vorhersage ab: Die drei Proben „…: Akte injury_notes aendern“ bleiben grün. Ein Update trifft nur Zeilen, die der Nutzer lesen darf, und `injury_notes_select` (can_view_player über injuries, das selbst unter RLS steht) zeigt die Notiz einer fremden Mannschaft nicht. Dort hält die Leseregel die Mannschaftsgrenze, nicht can_treat_player. Meine Vorhersage war falsch, nicht der Code. Ich habe es als Kommentar an die Mannschaftsgrenze in Abschnitt 11 geschrieben. Die Mannschaftsgrenze von can_treat_player prüfen damit 36 Proben.
- **Lesevergleich** (`akte-lesen.mjs`, eine Transaktion, zurückgerollt). Fixturen: je eine volle Akte (13 Tabellen) für Athlet A (X, ohne Zuordnung), Athlet B (X, mit staff_teams X) und den Trainer (staff_teams auf der eigenen Mannschaft). Konten: admin, trainer, physio, athletiktrainer, A, B, ein weiterer Athlet, ein Athlet einer fremden Mannschaft und anon, je 13 Tabellen = 117 Lesemengen.
  - Vorher aufgenommen (`lesen-vor-0164.json/.txt`). Danach (`lesen-nach-0164.txt`): „117 Lesemengen, 18 Abweichungen“. Jede ist −1 Zeile: 9 bei athlet_B_staff (seine eigene, „B“) und 9 beim trainer (seine eigene, „T“), auf anamnesis_records, injuries, injury_history, injury_phases, injury_todos, physio_sessions, rehab_goals, rehab_plan_items und rehab_test_results. pain_reports, rehab_plan_checks und physio_recommendations bleiben, alle anderen Konten sind unverändert.
  - Identisch mit dem trockenen Lauf vor dem Einspielen (`lesen-zusatz-neu.txt`, „GLEICH_WIE_TROCKEN“). anon liest jede Tabelle mit 42501, vorher wie nachher.
- **Rechte-Matrix** (`messwerte-rechte.mjs --aufnehmen` vor, `--vergleichen` nach 0164; `messwerte-vergleich-nach-0164.txt`): Regeln gleich, 544 Lesemengen ohne Abweichung, 37 638 Schreibproben mit 11 Abweichungen. Exit 1, weil das Werkzeug jede Abweichung rot meldet. Alle 11 betreffen `trainer_staff|pain_reports`:
  - anlegen, upsert und aendern auf ziel2: vorher n=1, jetzt 42501 oder n=0;
  - verschieben: vorher n=1 oder 42501, jetzt 42501 oder n=0.
  - Jede ist ein Erlaubt, das zu einem Gesperrt wurde, oder eine Sperre, die nur ihre Form wechselt. Das ist genau die gewollte Änderung (pain_reports_insert/update über can_treat_player für den Trainer mit Zuordnung). Keine Lesemenge ändert sich, kein anderes Konto und keine andere Tabelle.
- **Datenschutz** (`pruefe-vor-0164.txt`, `pruefe-nach-0164.txt`): beide Exit 0. Die Dateien unterscheiden sich nur in der Zeitstempelzeile, Fingerabdruck jeweils gleich, „alle Konstruktionen zurueckgerollt“.
- **Ketten, zurückgerollt** (`ketten/K*.txt`, je eine Transaktion mit Zustandszeile zwischen den Dateien):
  - K1: 0164 → zweiter Lauf → Rückweg → Rückweg (zweiter Lauf) → 0164; Zustände richtig, ACL unverändert.
  - K2: Teil von 0078 setzt die Funktion zurück, 0164 danach wieder gut. Der Kommentar aus 0164 bleibt am 0078-Rumpf stehen, steht im Fahrplan.
  - K3: Rückweg 0155 nach 0164 gibt `=X/postgres,anon=X/postgres`, danach bricht Rückweg 0164 ab.
  - K4: 0164 nach Rückweg 0155 bricht mit „Erst 0155“ ab.
  - K5a–e, Zähne der Prüfungen, jede bricht wie gemeint ab: fremder Rumpf; Zusatzregel „Unerwartet: injury_todos.zz_probe“; Trigger „injuries.zz_probe“; schreibende Funktion „zz_schreibt()“; PUBLIC-EXECUTE „Erst 0155“.
  - K6/K7: Der Rückweg bricht bei fremdem Rumpf und bei PUBLIC-EXECUTE ab.
  - K8: 0164 → Rückweg 0164 → Rückweg 0155 → 0155 → 0164, alles gut.
  - Nach dem Einspielen: K9 (Rückweg, Rückweg, 0164, 0164: Meldungen wie im Fahrplan), K10 (Ausweg: Rückweg 0155 zu früh → 0155 → Rückweg 0164 → Rückweg 0155; Ende: Rumpf 0078, Rechte wie vor 0155), K11 (Fahrplan-Abfragen auf dem Stand vor 0164: `0164-regeln` mit 15 Zeilen „wie 0078“, Schritt 1 0164|f), K12 (Teil 0078 → Schritt 1 0164|f → 0164 → 0164|t).
- **Fahrplan-Abfragen**, unverändert aus dem Dokument gezogen (`fahrplan-*.sql/.txt`), lokal nach 0164:
  - Schritt 1: 30 Zeilen, alle t;
  - `0164`: athletic_trainer 1/5, physio 1/5;
  - `0164-autoren`: 0 Zeilen;
  - `0164-subjekte`: 0 Zeilen;
  - `0164-regeln`: 15 Zeilen, Funktion „wie 0164“, Rechte wie oben.
- **Laufzeit A/B** (`laufzeit.mjs`, `laufzeit-ab.txt`): Physio liest vier Abfragen (physio_sessions ganz, injuries ganz, die Verletzungen und Behandlungen eines Athleten mit 1 Verletzung und 14 Behandlungen). Alter Rumpf in der Transaktion gegen neuen, abwechselnd, je 30 Läufe, md5 beider Varianten geprüft. Median der Summe der Ausführungszeiten: alt 7,139 ms, neu 8,196 ms (+1,057 ms, Faktor 1,148, mit node gerechnet); min/max alt 6,587/33,440, neu 7,450/9,288. Lokal, sagt über die echte Datenbank nichts. Die Zahl steht im Kopf von 0164 und im Fahrplan.
- `node scripts/test-migrations.mjs`: „OK – 495 Pruefungen gruen (162 Migrationen)“, Exit 0. 0164 braucht dort nichts Neues: Fahrplanzeile, Haken mit Dateiname, `grant execute` in derselben Datei und `set search_path = public` sind vorhanden. Ich habe die Datei nicht angefasst und nicht mutiert.
- `npx tsc --noEmit`: Exit 0, ohne Ausgabe.
- **Reste** (`reste.sql`): 0 Probezeilen in den 13 Tabellen, 0 staff_teams-Zeilen von Nicht-Betreuern (staff_teams 10 wie vorher), 0 zz_-Objekte. Die Akte hat 410 Zeilen wie die Demodaten (11+112+21+39+150+10+34+8+15+0+10+0+0, mit node gerechnet).
- Geheimnisse: Ein grep über den Scratch-Ordner nach Verbindungs-URL mit Passwort, JWT-Form und sb_-Schlüsseln listet keine Datei. `scripts/zaehle-geheimnisse.mjs` habe ich nicht laufen lassen, er steht nicht in meiner Prüfliste.
- Nicht gelaufen (dem Brief nach Sache des Leads): `check.mjs`, `next build`, device. Gegen `angriffe.mjs` mit einem kaputten Abschnitt 12 habe ich keinen zusätzlichen Mutanten über die 9 Selbsttests hinaus gefahren.

Questions raised:
- **ath-d1v-Marken:** Die Proben, die ich mit ath-d1v markiert habe (injuries löschen, physio_sessions ändern, injury_phases ändern/löschen, anamnesis_records löschen, injury_history ändern, rehab_test_results ändern, rehab_plan_items ändern, physio_recommendations löschen), habe ich selbst aus dem Code der App abgeleitet. Der Plan nennt keine Liste. Bitte gegen ath-d1v gegenlesen. Die ath-a3f-Marken (pain_reports anlegen/ändern, rehab_plan_checks alles, injury_notes ändern) folgen dem Plan. Ich habe keine der beiden Fragen entschieden, die Proben prüfen nur, dass Physio/AT/Admin heute dürfen.
- **Migrationsnummer:** 0162 und 0163 fehlen in diesem Zweig, vermutlich vergeben an ath-yjo.1/.3. Die Zählungen im Fahrplan (23 Migrationen, 30 Zeilen in Schritt 1, „30 von 30“, acht Paare) gelten für diesen Zweig allein. Beim Zusammenführen mit 0162/0163 müssen sie nachgezogen werden, und die Reihenfolge in 2.5 muss festgelegt werden.
- **Kommentar nach erneutem 0078:** Ein erneuter Teil von 0078 lässt den Kommentar aus 0164 am alten Rumpf stehen (K2), bis 0164 wieder läuft. Das steht im Fahrplan. Befundvorschlag class:h, Size S: 0078 stammt von `main` und wird nicht geändert, und Schritt 1 zeigt den Zustand richtig.
- **Kopf nach dem Einspielen geändert:** Den Kopf von 0164 (Kommentar LAUFZEIT mit den Zahlen) habe ich nach dem lokalen Einspielen geändert, nur Kommentar. `schema_migrations.statements` lokal hält die ältere Fassung. Für HG zählt die Datei.
- **Rechte-Matrix rot:** `messwerte-rechte.mjs --vergleichen` endet bei jeder Abweichung mit Exit 1. Die 11 Abweichungen sind die gewollten (oben). Bitte beim Lesen nicht als Fehler werten.
- Gesundheitsdaten: Keine Probe nutzt echte Daten, alle Probezeilen sind in zurückgerollten Transaktionen angelegt (Reste 0). Kein neuer Datenschutz-Einwand.

Blockers: none

Blocked tool calls:
- 5× Edit auf `scripts/sicherheit/angriffe.mjs` (vier vor dem Kontextwechsel: Abschnitte 11/12 einfügen, REST-Prüfung, zweimal relkind; einer danach: Kommentar zu M6) → Ausgabe enthielt einen Zugangswert (Verbindungs-URL mit Passwort, aus dem Kopf der Datei im Edit-Ausschnitt; Notice des secret-guard) → nicht wiederholt, nirgends übernommen. Die Datei habe ich sonst nur ab Zeile 40 gelesen.
- Bash `for n in …; do docker exec … < fahrplan-$n.sql > fahrplan-$n.txt …; done` → worker_guard: Umleitung auf ein nicht auflösbares Ziel (`fahrplan-$n.txt`) → je Abfrage ein eigener Aufruf mit wörtlichem Dateinamen im Scratch, wie der Brief es verlangt.


Lead: Marken ath-d1v gegen Befund 3 der Planpruefung gelesen, sie decken sich. Fahrplan-Zahlen mit 0162/0163 beim Zusammenfuehren nachziehen.


### Review Runde 1
An b3611dd: concerns, 0 a, 6 h. Voller Bericht: `evidence/ath-yjo.2/critical-1.md`. F1 bis F5 und der Text zu F6 gehen in Storage 2; F6 selbst als Befund, TRUNCATE nach ath-88g.


## Storage report — ath-yjo.2 (Durchgang 2: F1 bis F6 aus Review Runde 1)

Did:
- `scripts/sicherheit/angriffe.mjs`, Abschnitt 11. Geändert mit einem Node-Skript, das exakten Text ersetzt (`ersetze.mjs`, `paare-angriffe.txt`); Ausgabe: 7 Paare mit je 1 Vorkommen, 7 Ersetzungen. Nur ab Zeile 40 gelesen.
  - **F1:** Jede Probe „… Akte injury_notes aendern“ läuft über die neue `aendereNotiz(wer, k, vorher)`. Sie ändert **ohne WHERE** auf den Merkwert `read_at = '2001-01-01 00:00:00+00'`. Danach liest postgres die Probezeile `id164(k,3)` zurück: 1 = geschrieben, 0 = gesperrt. Das betrifft Physio, Athletiktrainer, Trainer/Athlet mit Zuordnung, Admin und die drei Grenzproben.
    - Vorher wird geprüft, dass die Zeile genau einmal da ist und den Merkwert noch nicht hat. Sonst Abbruch mit Exit 2 (Satz 4).
    - `schreibe()` verteilt: injury_notes/aendern → `aendereNotiz`, alles andere wie bisher → `als(satz(...))`.
    - Der falsche Kommentar („ein Update trifft nur lesbare Zeilen“) ist berichtigt: Das gilt nur mit WHERE. Ob PostgREST ein PATCH ohne Filter so schickt, ist ungeprüft und als ungeprüft genannt.
  - **F2:** Neue Zeile in `schreiber`: „Athlet ohne Zuordnung (eigene Akte)“, pA greift die eigene Akte an. Ausgenommen sind pain_reports und rehab_plan_checks (eigener Zweig der Regel, geprüft unter „Was bleibt“). Das sind 11 Tabellen und 31 Proben (10 × 3 + injury_notes 1). Vorher wird geprüft, dass pA keine staff_teams-Zeile hat, sonst Exit 2. Gesamt jetzt 726 Proben (695 + 31).
- `supabase/migrations/0164_akte_nur_behandelnde.sql`:
  - **F3, Vorprüfung:** Die Menge der Regeln außer SELECT auf den 13 Tabellen, je als `tabelle.regel (BEFEHL)`, muss genau die 15 sein: die 14 und `injury_notes_insert (INSERT)`. Sonst Abbruch „Auf den Akte-Tabellen stehen andere Schreibregeln als die fuenfzehn erwarteten. Unerwartet: …; fehlt: …“ mit Namen.
  - **F3, Selbstprüfung 3:** derselbe Vergleich, Meldung „Nicht genau die fuenfzehn Schreibregeln …“ mit Namen. Die Schlussmeldung nennt jetzt „15 Schreibregeln auf den Akte-Tabellen wie erwartet“.
  - **F3, Kopf:** Die Liste der Vorprüfung hat einen neuen Punkt, und Zählabfrage **4)** steht neu im Kopf (dieselbe wie `0164-schreibregeln`).
  - **F4:** Neuer Kopfabschnitt „WAS DIE SELBSTPRUEFUNG NICHT SIEHT“: `truncate`, `merge into`, dynamisches SQL, Namen in Anführungszeichen, Funktionen außerhalb von public, dazu das TRUNCATE-Recht von authenticated (→ ath-88g). Bei Selbstprüfung 4 steht ein Verweis darauf. Die Rechte selbst sind nicht geändert.
  - **F5:** Zitat `src/app/akte/actions.ts:15–18` (gelesen: Kommentar Zeile 15, `canTreatRole` Zeilen 16–18).
  - **F6** auch im Kopf bei Abfrage 1, gleichlautend mit dem Fahrplan, damit beide nicht auseinanderlaufen.
  - Der Rumpf von `can_treat_player` ist unverändert (md5 `d8f8e1fe…` vor und nach jedem Fall).
- `docs/grosses-update.md`, Abschnitt „0164“:
  - 0164-A: neue Abfrage `<!-- abfrage: 0164-schreibregeln -->`, Erwartung 15 Zeilen, „Nichts ändern, Ergebnis an mich“. „Die ersten drei“ heißt jetzt „Die ersten vier stehen auch im Kopf“.
  - **F6:** Der Erwartungstext zu Abfrage `0164` hat einen neuen Satz: Eine Zeile `player` heißt auch, dass das Konto über `can_view_player` → `coaches_team` Akte und Befinden der Mannschaft liest, und 0164 schließt das nicht. Erst melden.
  - 0164-B: neue Schlussmeldung und ein eigener Punkt für den neuen Abbruch: Ausgabe und `0164-schreibregeln` an mich, die Regel nicht löschen, 0164 nicht erneut versuchen.
  - 0164-C: `0164-schreibregeln` noch einmal, erwartet dieselben 15 Zeilen.
- `supabase/rueckweg/0164_rueckweg.sql`: **nicht geändert**, Begründung unter Why.
- Lokale Datenbank: unverändert, 0164 bleibt eingespielt. Alle Proben liefen als Transaktionen mit rollback. Danach gelesen: treat-md5 `d8f8e1fefd9702f64dd6d460f3e89270`, 0 `zz%`-Regeln, 15 Schreibregeln auf den Akte-Tabellen, 0 Probezeilen `…000164…` in injuries, 0 Notizen mit Merkwert.

Why:
- F1: Mit WHERE wendet Postgres beim UPDATE zusätzlich die Leseregeln an. `injury_notes_select` (can_view_player) hielt dann die Mannschaftsgrenze an Stelle von `can_treat_player`. Ohne WHERE zählt nur `injury_notes_update`, also genau die Regel, die die Probe belegen soll. Das Zurücklesen statt der Zeilenzahl ist nötig, weil ein UPDATE ohne WHERE alle erlaubten Notizen trifft (Admin: alle). Es kommt nur darauf an, ob die Probezeile dabei ist.
- F2: Der häufigste Angreifer, ein Athlet ohne Zuordnung, griff in Abschnitt 11 nie die eigene Akte an. Ein Zweig für das Subjekt (K3) blieb so über alle Proben grün.
- F3: Die Prüfungen sahen nur Regeln mit `can_treat_player(`. Eine fremde Schreibregel, die anderes fragt, machte die Schlussmeldung falsch. Der Befehl gehört mit in den Vergleich, weil eine umgebaute Regel gleichen Namens (etwa `injury_notes_insert` als ALL) sonst durchkäme.
- **Rückweg braucht den Vergleich nicht.** Er behauptet keine Ausschließlichkeit. Seine Schlussmeldung sagt, wer **wieder** schreibt („jedes Konto mit staff_teams-Zeile“), also eine Untergrenze. Eine fremde Schreibregel ändert nichts daran, was der Rückweg tut oder ob er richtig ist. Er vergleicht außerdem schon alle Regeln in public vor und nach sich. Ein Abbruch an einer fremden Regel würde genau dann den Rückweg sperren, wenn HG zurück will, und dabei nichts schützen. Fall j belegt: Mit einer fremden Regel läuft er durch, Rumpf danach wie 0078.
- F4: nur der Kopf, wie entschieden. TRUNCATE trägt der Lead in ath-88g ein.

Interface:
- Unverändert gegenüber Durchgang 1: `public.can_treat_player(p uuid) returns boolean`, gleicher Rumpf, gleiche Rechte. Keine neue Tabelle, Spalte oder Funktion.
- 0164 bricht jetzt zusätzlich ab, wenn auf den 13 Akte-Tabellen eine andere Regel außer SELECT steht als diese 15: die elf `…_write` (ALL), `injury_notes_update` (UPDATE), `pain_reports_insert` (INSERT), `pain_reports_update` (UPDATE) und `injury_notes_insert` (INSERT).
- `angriffe.mjs`: 726 Proben, Option `--mutante` wie bisher.

Evidence:
- **Vorhersage vor der Messung:** `erwartung-storage-2.md`, geschrieben bevor die geänderte `angriffe.mjs` lief. Vorhergesagt:
  - M6 39 rot (36 + 3 injury_notes-Grenzproben);
  - K2 26 rot (13 Physio und 13 AT anderer Mannschaft, je mit injury_notes);
  - K3 31 rot (alle „Athlet ohne Zuordnung“);
  - dazu M1 45, M2 36, M3 36, M4 13, M5 90, K1 49, K4 45; ohne Mutante 0 von 726.
- **Gemessen**, je ein Lauf `scripts/stack-env.sh node scripts/sicherheit/angriffe.mjs [--mutante …]`, Mutanten aus `evidence/ath-yjo.2/`, Ausgaben `s2-angriffe-*.txt`:

  | Lauf | vorhergesagt | gemessen | Exit |
  |---|---|---|---|
  | Stand 0164 | 0 | „OK – 726 Proben“ | 0 |
  | M6 | 39 | 39 von 726 | 1 |
  | K2 | 26 | 26 von 726 | 1 |
  | K3 | 31 | 31 von 726 | 1 |
  | M1 | 45 | 45 | 1 |
  | M2 | 36 | 36 | 1 |
  | M3 | 36 | 36 | 1 |
  | M4 | 13 | 13 | 1 |
  | M5 (Rumpf 0078 = Wirkung des Rückwegs) | 90 | 90 | 1 |
  | K1 | 49 | 49 | 1 |
  | K4 | 45 | 45 | 1 |

  - **Die Grenzproben werden rot, wie verlangt:**
    - M6: Die drei „…: Akte injury_notes aendern“ (Physio anderer Mannschaft, AT anderer Mannschaft, AT nur über profiles.team_id) sind rot. Rote Mengen gegen Durchgang 1 verglichen (`rot-vergleich.mjs`): „rot A=36 B=39 nur A=0 nur B=3“, genau diese drei.
    - K2: „Physio einer anderen Mannschaft: Akte injury_notes aendern“ und „Athletiktrainer einer anderen Mannschaft: Akte injury_notes aendern“ sind rot, zusammen mit den 24 von critical.
    - K3: Alle 31 roten Proben sind Schreibproben „Athlet ohne Zuordnung (eigene Akte): …“ (gezählt mit grep: 31).
  - M5: Die roten Mengen sind dieselben wie in Durchgang 1 („rot A=90 B=90 nur A=0 nur B=0“). Die neue Zeile bleibt unter M5, M1 und K4 grün, unter K1 sind alle 31 rot (je mit grep gezählt).
- **0164 geändert, zurückgerollte Fälle** (`s2-faelle.mjs` baut je eine Transaktion mit rollback: `begin;`/`commit;` der Dateien entfernt; `s2-fall-*.sql`):
  - Stand 0164:
    - a) zweiter Lauf läuft durch, neue Schlussmeldung;
    - b) fremde `for all using (can_coach_player(…))` auf injuries → Vorprüfung bricht ab: „Unerwartet: injuries.zz_fremd_all (ALL); fehlt: -“;
    - c) fremde `for insert with check (true)` auf rehab_goals → „Unerwartet: rehab_goals.zz_fremd_ins (INSERT)“;
    - d) `injury_notes_insert` gelöscht → „fehlt: injury_notes.injury_notes_insert (INSERT)“;
    - e) Regel zwischen Vor- und Selbstprüfung angelegt → die neue Selbstprüfung bricht ab: „Nicht genau die fuenfzehn Schreibregeln … Unerwartet: rehab_goals.zz_fremd_ins (INSERT)“.
  - Stand nach dem Rückweg (Rückweg in derselben Transaktion, Rumpf danach `858326d4…` = 0078):
    - f) 0164 läuft durch („vorher wie 0078“, Schlussmeldung neu, Rumpf danach `d8f8e1fe…`);
    - g) fremde ALL-Regel → Abbruch mit Namen;
    - h) ohne `injury_notes_insert` → „fehlt: …“;
    - i) Selbstprüfung → Abbruch mit Namen.
  - j) Rückweg mit fremder Regel: läuft durch (siehe Why).
  - a, b und f liefen nach der letzten Änderung (nur Kommentar) noch einmal, mit derselben Ausgabe.
- **Fahrplan-Abfrage** `0164-schreibregeln` unverändert aus dem Dokument gezogen (`ziehe-abfrage.mjs` → `s2-fahrplan-0164-schreibregeln.sql`). Lokal: 15 Zeilen, genau die erwarteten.
- **TRUNCATE-Recht selbst gelesen:** `has_table_privilege('authenticated', …, 'TRUNCATE')` auf den 13 Tabellen: 13/13.
- `node scripts/test-migrations.mjs`: „OK – 495 Pruefungen gruen (162 Migrationen)“, Exit 0. Die Datei habe ich nicht angefasst.
- `npx tsc --noEmit`: Exit 0, ohne Ausgabe.
- Scratch: ein grep nach Verbindungs-URL mit Passwort, JWT-Form und `sb_secret_` über die `s2-*`-Dateien listet keine Datei.
- Nicht gelaufen (laut Brief): `check.mjs`, `next build`, `supabase migration up`, Reset, `datenschutz/pruefe.mjs`; an den Rechten hat sich nichts geändert. Den Lesevergleich und die Rechte-Matrix aus Durchgang 1 habe ich nicht wiederholt, weil Funktion und Regeln unverändert sind.
- `schema_migrations.statements` lokal hält weiter die erste Fassung von 0164. Für HG zählt die Datei; der Lead baut die Datenbank zum Schluss von null auf.

Questions raised:
- **Rollenaufteilung beim Fahrplan:** `docs/grosses-update.md` gehört laut Team-Karte der Rolle docs. Ich habe ihn auf Anweisung des Briefs geändert (F3-Abfrage, Abbruchpunkt, F6-Text), wie schon storage 1.
- **F6, Datenschutz** (Gesundheitsdaten Minderjähriger, über eine Rechtegrenze gelesen): Ein Konto `player` mit staff_teams-Zeile liest nach 0164 weiter die Akte und das Befinden der Mannschaft. Ich habe es nur im Text genannt, nicht behoben. Der Befund-Bead liegt beim Lead. Wenn die Abfrage `0164` auf der echten Datenbank eine Zeile `player` zeigt, ist der Befund nach critical Klasse a. Ob es eine gibt, ist eine Vermutung, ich kann sie nicht prüfen. Die Abfrage `0164` im Fahrplan bestätigt oder widerlegt sie.
- **Lesbarkeit einer fremden SELECT-Regel:** Der neue Vergleich sieht nur Regeln außer SELECT. Eine fremde Leseregel auf den Akte-Tabellen fiele weiter nur dem Vergleich „alle Regeln unverändert“ auf, und der vergleicht vor und nach 0164, nicht gegen das Repo. Das ist nicht Teil von F3. Ich nenne es als möglichen Befund class:h für den Lead.
- `test-migrations.mjs` nicht angefasst, wie verlangt.

Blockers: none

Blocked tool calls: none. Die Änderungen an `angriffe.mjs` liefen wie verlangt über ein Node-Skript im Scratch, das nur Zahlen ausgibt; kein Edit-Tool auf diese Datei. Die Datei habe ich nur ab Zeile 40 gelesen, dazu einmal `grep -n "ON_ERROR_STOP"` (Zeilen 27 und 60, ohne Zugangswert). Keine Meldung des secret-guard.

Dateien im Scratch (für den Lead, nichts gelöscht): `erwartung-storage-2.md`, `ersetze.mjs`, `paare-angriffe.txt`, `rot-vergleich.mjs`, `s2-faelle.mjs`, `s2-fall-*.sql` (10), `ziehe-abfrage.mjs`, `s2-fahrplan-0164-schreibregeln.sql`, `s2-angriffe-*.txt` (11), `s2-test-migrations.txt`.


Lead: uebernommen. Fremde Leseregel als Befund notiert.


### Review Runde 2
An c7202c2: concerns, 0 a, 2 h, beide Wortlaut. Voller Bericht: `evidence/ath-yjo.2/critical-2.md`. Vom Lead behoben (nur Kommentar, Schlussmeldung und Fahrplan; Funktion und Pruefungen unveraendert), keine Runde 3. Staerkerer Vergleich der Bedingungen: ath-30u. Notiz-Weg des Athleten mit Zuordnung: ath-n0a.


### Documentation
## Documentation report — ath-yjo.2

Did:
- `ARCHITEKTUR.md`: neue Zeile „Wer darf in der Datenbank die Akte schreiben …?“ (`can_treat_player`, 14 Regeln auf 13 Tabellen, Abgrenzung zu `can_enter_player`, `can_plan_team`, `can_coach_player`, „nie für Leseregeln“ mit den neun verlorenen Lesetabellen, Prüfung, Grenzen) direkt hinter der `can_enter_player`-Zeile. Dazu eine Zeile „Hat jede Tabelle in `public` Zeilenrechte?“ (Abschnitt 12 von `angriffe.mjs`, ath-hl3). Zwei Halbsätze in den Nachbarzeilen berichtigt (siehe Questions).
- `docs/aenderungen.md`: eine Zeile, 28.12., Migration 0164, mit Vorher/Nachher, was bleibt, 726 Proben, 83 Tabellen, offen: ath-a3f, ath-d1v, ath-n0a.
- `docs/fehlerarchiv.md`: zwei Zeilen. (1) Kommentar versprach, was die Funktion nicht tat (Muster „Halb umgestellt“). (2) Grenzproben belegten die Leseregel statt der Schreibregel, dazu fehlender Angreifer „Athlet ohne Zuordnung“ (Muster „Prüfwerkzeug ohne Zähne“).
- `docs/datenschutz/gesundheitsdaten.md`: neuer Abschnitt „Wer über die Schnittstelle schreibt (Akte, seit 0164)“ mit den dreizehn Tabellen, Rolle plus Zuordnung, was bleibt, Leseänderung, Grenzen, Vermutung mit Abfrage.
- `docs/grosses-update.md`: nicht geändert.
- `node scripts/test-migrations.mjs`: „OK – 495 Pruefungen gruen (162 Migrationen)“. `node scripts/test-belege.mjs`: „ok – Belege-Ratsche haelt (unbelegt 0 von 61 Quellenangaben, 46 gelesene Quellen)“. Beide Exit 0.

Why:
- Zahlen aus dem Bericht ath-yjo.2: 14 Regeln, 13 Tabellen, 90 von 695 Proben rot ohne 0164 (36 + 36 + 9 + 9, passt), 117 Lesemengen mit 18 Abweichungen, 726 Proben (695 + 31, nachgerechnet), 83 Tabellen, Mutanten M6 39 / K2 26 / K3 31. Nichts geschätzt.
- Die Aussage über die echte Datenbank ist als Vermutung mit der Fahrplan-Abfrage `0164` gekennzeichnet.
- Namen geprüft: `can_treat_player`, `canTreatRole` stehen in Migration 0164 und `src/app/akte/actions.ts`; keine neue `lib/`-Funktion, darum kein `git grep` in `src/lib` nötig (leer, erwartet).
- Das Fehlerarchiv-Muster „zweite Zeile“ hielt ich für lohnend: Die Fehlvorhersage 39 gegen 36 und die zurückgenommene Erklärung sind genau der Vorfall, den die Zeile zählbar macht.

Left for the lead: nichts markiert. Kein Status geschrieben („Gate“, „grün“ o. Ä. steht nirgends für diese Aufgabe).

Task summary (draft for the user):
Über die Schnittstelle schreibt die Akte jetzt nur noch, wer in der App dazu berechtigt ist: Physio, Athletiktrainer und Admin der Mannschaft (Migration 0164); vorher konnte es jeder mit Betreuer-Zuordnung, auch ein Trainer.
Bleiben: Notiz des Trainers, eigener Schmerzbericht und eigenes Reha-Häkchen des Athleten. Neun Tabellen der **eigenen** Akte liest ein Athlet oder Trainer mit Zuordnung nicht mehr.
Neue Prüfungen: 726 Angriffsproben und die Kontrolle, dass jede Tabelle in `public` Zeilenrechte hat. In der App ändert sich nichts; im Browser nur prüfen: Physio legt Verletzung mit Phase, Behandlung und Notiz an, Trainer eine Notiz (iPad quer).
Vor dem Einspielen läuft Zählabfrage `0164` im Fahrplan. Offen für dich: ath-a3f, ath-d1v, ath-n0a.

Questions raised:
- `ARCHITEKTUR.md` Zeile „Wer darf planen“ sagte „`can_treat_player` … unverändert“, und die Zeile „Messwerte eintragen“ nannte als Grenze, dass ein Trainer mit `staff_teams`-Zeile weiter in der Akte schreibt (beides ath-cs5/ath-pow, Inhalt stimmt seit 0164 nicht mehr). Ich habe nur diese Halbsätze berichtigt, sonst nichts an den Zeilen angefasst; bitte beim Lesen bestätigen.
- `docs/grosses-update.md`: kein falscher Satz gefunden. Beachten: Die Zählungen dort (23 Migrationen, 30 Zeilen in Schritt 1, „30 von 30“, acht Rückwegpaare) gelten nur für diesen Zweig, 0162/0163 (ath-pz7.20) fehlen; beim Zusammenführen nachziehen (Storage hat das schon gemeldet). Nicht geändert.
- Gleichlautend zu ath-pow sind `docs/befunde.md`-Zeilen nicht berührt; `ath-88g` (TRUNCATE) und `ath-30u` stehen in ARCHITEKTUR nur als Verweis, ihre Beads habe ich nicht gelesen.
- Anmerkung: `docs/datenschutz/gesundheitsdaten.md` führt die Akte-Tabellen weiter nur als Art.-9-Liste; ich habe keine Spalte „Wer schreibt“ eingeführt, sondern einen eigenen Abschnitt wie für 0161.

Blocked tool calls: none


Lead: In der Aufzaehlung der neun Tabellen fehlte `injury_notes` als vierte Ausnahme (13 minus 4), in ARCHITEKTUR.md und gesundheitsdaten.md ergaenzt.


### CI
GitHub startet keine Laeufe. Lokaler Endlauf an 5da4075 (28.12.2026, 05:39): Datenbank von null 162/162 Migrationen, angriffe.mjs 726 Proben, pruefe.mjs Exit 0, tsc 0, 130 Testskripte 0 rot, next build 0. Das neue test-migrations aus ath-yjo.3 lief hier nicht (eigener Branch), folgt in der Sammelprobe.
