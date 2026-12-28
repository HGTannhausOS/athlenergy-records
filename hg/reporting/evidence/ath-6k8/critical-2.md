## Critical review — ath-6k8
Reviewing: diff at b8ba787 (`git show HEAD`, Zweig review/ath-6k8-crit2), depth quick, round 2
Verdict: concerns

Kurz: F2 und die Zeile 0161 stimmen. F1 ist für das Konto behoben, um das es ging: Der fremde Athletiktrainer wird jetzt an der Schreibregel gemessen. Die 30 Proben ohne WHERE fallen weder auf einen falschen Merkwert noch auf eine fehlende Zeile, eine frühere Probe oder einen verschluckten Fehler herein. Einen Rest gibt es: Bei „aendern“ stimmt das Argument „ohne WHERE ist die schwerere Form“ nicht. Ein UPDATE ohne WHERE bricht als Ganzes ab, wenn eine *andere* Zeile die WITH CHECK nicht besteht. `ohneWo` liest diesen Abbruch als „gesperrt“. Mit meiner Mutante K6 bleibt deshalb eine Probe grün, die vorher mit WHERE rot geworden wäre (F1-R2). Erreichbar ist nichts.

Findings:
  - `scripts/sicherheit/angriffe.mjs:803-813` (`ohneWo`, Zweig „aendern“, Regex `row-level security` in :810) und Kopf `:711-714` („was mit WHERE gelingt, gelingt ohne erst recht“) — Problem: Ein `update <t> set …` ohne WHERE trifft jede Zeile, die die USING der Änderungsregel durchlässt. Besteht auch nur eine davon die WITH CHECK nicht, bricht der ganze Satz mit „new row violates row-level security policy“ ab. `ohneWo` gibt dann „gesperrt“ zurück, auch wenn die Probezeile selbst schreibbar war. Eine Änderungsregel, deren USING weiter ist als ihre WITH CHECK, bleibt deshalb bei jedem Konto grün, das außer der Probezeile weitere Zeilen außerhalb der WITH CHECK trifft. Vor diesem Commit lief die Probe für Physio und Trainer (staff_teams) mit WHERE, und dort wäre sie rot geworden. Die Umstellung hat diese Achse also für diese Konten geschlossen und gleichzeitig eine andere geöffnet. Der Satz im Kopf (:713-714) und der Satz im Nachtrag („Trifft ein Angriff ohne WHERE die Probezeile nicht, trifft er sie mit WHERE erst recht nicht“) behaupten das Gegenteil. Für UPDATE sind beide falsch; für DELETE stimmen sie, denn DELETE hat keine WITH CHECK. · Trigger: eine Änderungsregel `for update using (true) with check (<enger>)`, gemessen mit K6 (`using (true) with check (can_view_player(player_id))`). Ergebnis: „Trainer (staff_teams, andere Mannschaft): daily_loads aendern (ohne WHERE)“ meldet „abgewehrt“. Direkt gemessen am selben Aufbau, zurückgerollt: mit WHERE `UPDATE 1`, ohne WHERE `ERROR: new row violates row-level security policy for table "daily_loads"`. Rot wird nur der Physio, und das nur, weil der Demo-Physio alle 5 Mannschaften hat, sodass keine Zeile außerhalb seiner WITH CHECK liegt. · Fix: Jeder Angriff „aendern“ läuft in beiden Formen, und die Probe gilt als offen, sobald eine Form die Probezeile schreibt, etwa `angriff(…, ohneWo(…) === 1 || als(wer, \`update … where id='${R}'\`, v) === 1 ? 1 : 0)`. Die Zahl der Proben bleibt dabei gleich. Dazu den Satz im Kopf auf DELETE verengen bzw. für UPDATE streichen und im Nachtrag eine Zeile ergänzen. Zum Prüfen: K6 muss danach bei Physio und Trainer (staff_teams) rot werden, M5 und K5 bleiben wie gemessen. · Owner: storage · Class: h — eine Kontrolle dieser Aufgabe ist schwächer, als ihr Kopf sagt; erreichbar ist nichts, denn die lebenden Änderungsregeln der drei Messwert-Tabellen haben USING = WITH CHECK = `can_enter_player(player_id)` (aus `pg_policies` gelesen), und `injury_events` hat keine. · In diff: yes

Class closed: nein. Offen ist eine Achse: Änderungsregeln mit USING weiter als WITH CHECK, bei „aendern (ohne WHERE)“ für jedes Konto, das außer der Probezeile weitere Zeilen außerhalb der WITH CHECK trifft (gemessen mit K6: Trainer (staff_teams) grün). Geschlossen sind:
- Leseregel statt Schreibregel beim fremden Athletiktrainer (M5 9, K5 6 laut storage; K6 beim fremden Athletiktrainer zu Recht grün, weil seine WITH CHECK schon an der Probezeile scheitert);
- verschluckter Fehler, der nicht nach Sperre klingt (K7, unten);
- fehlende Zeile und schon gesetzter Merkwert (Vorprüfung D=1/M=0);
- frühere Probe (jede in eigener, zurückgerollter Transaktion, Vorbereitung `v` in Vorprüfung und Angriff gleich);
- „loeschen (ohne WHERE)“: keine WITH CHECK; Fehler anderer Zeilen (Fremdschlüssel, Trigger) enden laut, siehe K7.

Evidence:
- **Gelesen:** `git show HEAD` vollständig. `angriffe.mjs` per Read ab Zeile 40: :44-89 (`als`, `daten`, `angriff`, `erlaubt`) und :735-813 (Abschnitt 10 bis `ohneWo`), die Schleife :814-848 aus dem Diff. Dazu `erwartung-vor-0165-nachtrag.md`, `p2-mutante.mjs`, `critical-1.md`, `critical-1/kopie10.mjs`, `critical-1/K5.sql`.
- **30 Proben ohne WHERE, nachgezählt:** Physio 4 Tabellen × 2 = 8, Trainer (team_id) injury_events 2, Trainer (staff_teams) 8, Athletiktrainer 2, fremder Athletiktrainer 8, Admin 2; 8+2+8+2+8+2 = 30. Gemessen: `scripts/stack-env.sh node scripts/sicherheit/angriffe.mjs` ergibt „OK – 741 Proben“, Exit 0, 30 Zeilen „(ohne WHERE)“, alle „abgewehrt“ (`basis.txt`).
- **Merkwerte:** `duration_min=61` gegen 60 in der Probezeile; `note='probe'` gegen eine Probezeile ohne `note`. Die Vorprüfung verlangt D=1 und M=0, sonst Exit 2. Der Merkwert ist je eine einzelne Zuweisung, taugt also als SET und als Bedingung. „loeschen“ gibt `1 − Z` zurück, Z = Probezeile danach. Alles richtig.
- **K6 (eigene Mutante, Kopie):** `angriffe-m10.mjs`, gebaut mit `critical-1/kopie10.mjs` aus dem Stand b8ba787; jede der 6 Ersetzungen genau einmal. Die Mutante läuft in der Transaktion jeder Probe von Abschnitt 10 und wird mit ihr zurückgerollt.
  - Vorhersage nach der Korrektur am direkten Lauf (der erste Physio-Lauf `k6-direkt.sql` ergab ohne WHERE `UPDATE 440` ohne Fehler, weil der Physio alle 5 Mannschaften hat): Physio „daily_loads aendern (ohne WHERE)“ rot, Trainer (staff_teams) grün trotz offener Zeile, fremder Athletiktrainer grün zu Recht.
  - Gemessen (`m10-K6.txt`), genau so: „!!! OFFEN Physio: daily_loads aendern (ohne WHERE) (1 Zeilen)“, Trainer (staff_teams) und fremder Athletiktrainer „abgewehrt“, Exit 1.
  - Gegenbeweis für den Trainer (`k6-trainer.sql`, eine Transaktion, zurückgerollt): Trainer mit `team_id`, dazu eine `staff_teams`-Zeile zu einer anderen Mannschaft, Probezeile eines Athleten dort. Mit WHERE `UPDATE 1`, ohne WHERE der RLS-Fehler.
- **K7 (eigene Mutante, Kopie):** ein Anweisungs-Trigger `before update … for each statement` auf `daily_loads`, der mit „zz k7 kein Sperrfehler“ abbricht. Vorhersage: Abbruch statt „abgewehrt“. Gemessen (`m10-K7.txt`): „Error: Probe selbst fehlerhaft: ERROR: zz k7 kein Sperrfehler / update daily_loads set duration_min=61 (ohne WHERE) als …“, Exit 1. `psql()` wirft also bei Fehlern, und `ohneWo` schluckt nur Meldungen mit „permission denied“ oder „row-level security“. Genau dort sitzt F1-R2.
- **Wahl der Formen:** Für die Erlaubt-Proben ist die Wahl richtig, denn mit WHERE müssen sie lesen und schreiben, wie der Weg der App. Für die Angriffe ist die Form ohne WHERE bei DELETE strikt schwerer zu bestehen, bei UPDATE nicht (F1-R2). Der Kopf nennt sonst nur Gemessenes: M5 3 → 9 und K5 stehen im Nachtrag mit Messung; „PostgREST ungeprüft“ ist ehrlich benannt.
- **F2 und Zeile 0161 (`docs/grosses-update.md:118`, `:120`):**
  - 0161 legt drei Funktionen an: `can_enter_player` :327, `set_player_position` :345, `set_player_meta` :385. Davon ist `can_enter_player` neu; vorher definiert keine Migration sie (`grep -rl` über `supabase/migrations`: nur 0161 und 0165; `set_player_position` kommt aus 0115, `set_player_meta` aus 0122 und 0156). „drei Funktionen, eine davon neu“ stimmt.
  - 0165 legt vier an: :381, :407 (`can_edit_player_meta`, neu), :424, :464. „vier Funktionen, eine davon neu“ stimmt.
  - Gegenzählung ohne Rücksicht auf Groß- und Kleinschreibung (`create … function|drop function`): 3 und 4. Sonst nennt der Fahrplan keine Funktionszahl zu 0161 oder 0165.
- **Repo und Datenbank unverändert:**
  - `git status --untracked-files=all --short`: keine Ausgabe; `git diff --exit-code`: Exit 0, keine Ausgabe.
  - Lokale Datenbank danach: zz-Regeln 0, zz-Trigger 0, zz-Funktionen 0, Probezeilen (vor 2002) 0, `staff_teams` 10 (wie in Runde 1). `daily_loads` mit `duration_min=61`: 6 Demo-Zeilen. Die Zahl ist in Runde 1 nicht festgehalten, also unverglichen; alle meine Transaktionen endeten mit `rollback`.
- **Artefakte** (Scratch `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-6k8-crit2/critical/`):
  - Mutanten `K6.sql`, `K7.sql`; direkte Läufe `k6-direkt.sql`, `k6-trainer.sql`;
  - Ausgaben `basis.txt`, `m10-K6.txt`, `m10-K7.txt`.
  - Hinweis an den Lead: `angriffe-m10.mjs` ist eine Kopie von `angriffe.mjs` mit dessen Kopf (lokale Demo-Zugangsdaten). Sie gehört nicht in die Records; bitte beim Aufräumen löschen. Ich lösche keine Scratch-Dateien.

Not checked:
- `check.mjs`, `tsc`, `next build` (Auftrag).
- Die Mutanten von storage (M1–M7, K2, K5) habe ich nicht wiederholt, nur ihre Vorhersage- und Messtabelle gelesen.
- Ob PostgREST PATCH oder DELETE ohne Filter schickt: im Kopf als ungeprüft benannt, nicht verfolgt.
- `messwerte-rechte.mjs` (nicht im Auftrag, wie in Runde 1).
- K6-artige Regeln auf `cmj_tests`, `submax_hr_tests` und `injury_events`: nicht einzeln gemessen. `ohneWo` ist für alle vier Tabellen derselbe Code, die Achse gilt also gelesen für alle.

Blocked tool calls:
- `grep -rlE "…" supabase/migrations` lief zuerst ohne `-r` und meldete „is a directory“. Das war ein Bedienfehler, keine Sperre; mit `-r` wiederholt.
- Sonst keine.
