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
