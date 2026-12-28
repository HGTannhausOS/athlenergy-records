## Critical review — ath-pow
Reviewing: diff `cf5b17a...4a74e7c` (review/ath-pow-crit2), depth standard, round 2 (nur die Korrekturen aus Runde 1)
Verdict: pass

Kurz: F1 aus Runde 1 ist behoben. Die Vorprüfung im Rückweg 0153 ist die erste Anweisung nach `set local lock_timeout`. Sie bricht ab, solange `can_enter_player` da ist, und danach lief in K9 keine einzige Anweisung der Datei: 45 ignorierte Anweisungen, nachgezählt. Einen rechtmäßigen Rückweg sperrt sie nicht, denn der Rückweg 0161 entfernt `can_enter_player` und prüft selbst, dass sie weg ist. Die sieben Paare in 2.6 stimmen mit den Dateien: vier brechen an der ersten Datei ab, drei laufen durch. Die Kommentarköpfe von 0161 und vom Rückweg 0161 sind wahr, und ihr ausführbarer Teil ist unverändert. Der neue Weg „0146 erneut nach 0161“ ist richtig und geprobt (K12). Vier Sätze im Fahrplan, die der Diff nicht angefasst hat, beschreiben noch den alten Rückweg 0153 oder kennen den neuen Weg nicht: alle Klasse h. Keiner führt still in einen halben Stand, in dem der Physio wieder schreibt. Jeder ist eine Änderung der Größe S in einer Datei, die der Diff schon bearbeitet.

Findings:
  - `docs/grosses-update.md:2389-2391` (Abschnitt „0161“, Rückweg; nicht im Diff, durch die Vorprüfung veraltet)
    · Problem: Dort steht: „„0161-Rueckweg abgebrochen: Regeln weder wie nach 0161 noch wie davor“ heißt meist, der Rückweg 0153 lief schon: 0153 noch einmal, dann dieser Rückweg, dann der Rückweg 0153“. Mit der neuen Datei kann der Rückweg 0153 nach 0161 nicht mehr laufen. Diese Meldung kommt deshalb fast nur noch, wenn Rückweg 0161 **und** Rückweg 0153 schon gelaufen sind und HG den Rückweg 0161 noch einmal startet: Die drei Tabellen stehen dann vor 0153 (`for all`), weder auf „0161“ noch auf „davor“. Ich habe die Anweisung an den Dateien durchgespielt. 0153 erneut legt die geteilten Regeln wieder an und gibt `anon` EXECUTE auf `betreute_spieler()` zurück. Der Rückweg 0161 läuft dann auf „davor“ durch, ohne Wirkung. Der Rückweg 0153 läuft, weil `can_enter_player` fehlt. Am Ende steht derselbe Stand wie vorher, plus das `anon`-Recht, bis 0155 läuft. Das deckt 2.6:573 („Nach Rückweg 0153 …: 0155 noch einmal“) ab, dieser Absatz sagt es aber nicht. Es entsteht kein halber Stand, der Weg ist bloß unnötig. Derselbe Rat steht in der Fehlermeldung des Rückwegs 0161 (`0161_rueckweg.sql:122`). Das ist ausführbarer Text, und ich schlage nicht vor, ihn zu ändern.
    · Trigger: HG nimmt 0161 und 0153 zurück, startet den Rückweg 0161 ein zweites Mal und folgt dem Absatz.
    · Fix: „heißt mit der heutigen Fassung meist: Rückweg 0161 und Rückweg 0153 liefen schon (Schritt 1: 0161 und 0153 false), dann nichts weiter tun; sonst Meldung an mich. 0153, dieser Rückweg, Rückweg 0153 gilt nur nach einer älteren Fassung des Rückwegs 0153 (2.6).“
    · Owner: storage (Fahrplan laut Brief) · Class: h — der Weg endet ohne halben Stand und ohne neuen Schreibweg, es ist ein veralteter Wortlaut · In diff: no (der Satz nicht; die Datei ja, Size S)

  - `docs/grosses-update.md:258` (Schritt 1, Tabellenzeile „eine andere der 22 steht auf true“) und `:1426-1429` (0156-A, Halt-Bedingung); nicht im Diff
    · Problem: Zeile 258 sagt: „wird Schritt 2 nach Schritt 4 noch einmal gefahren, danach 0158 noch einmal“. Schritt 2 enthält 0146 und direkt danach 0156 (`:321-326`), und seit ath-pow liegt 0161 in Schritt 4. Ein erneuter Schritt 2 setzt `athlet_belastung` mit 0146 auf `current_date` zurück. Danach zeigt 0156-A für `set_player_meta` `rumpf_wie_im_repo` f („Halt … die Funktion wurde außerhalb des Repos geändert“), und 0156 selbst bräche ab (K12: „Der Rumpf von set_player_meta weicht vom Repo (0146/0122) ab“). HG hält also laut an, und die genannte Ursache ist falsch. Den Weg aus diesem Stand (Rückweg 0161, 0156, 0161) nennen nur 2.1:89, 2.1:161-163 und Abschnitt „0156“ (`:1396-1399`), nicht die beiden Stellen, an denen HG in diesem Fall steht. Das ist ein Fall von „halb umgestellt“: Der neue Weg kam in zwei von vier Stellen an.
    · Trigger: Schritt 2 wird nach Schritt 4 noch einmal gefahren, wie es Zeile 258 vorsieht.
    · Fix: An Zeile 258 anhängen: „Ist 0161 eingespielt, bricht 0156 dabei ab: vor 0156 Rückweg 0161, nach 0156 0161 noch einmal (2.1, Zeile 0156)“. In 0156-A bei `rumpf_wie_im_repo` f ergänzen: „oder 0161 ist eingespielt (dann Reihenfolge im Abschnitt „0156“)“.
    · Owner: storage · Class: h — ein lauter Halt mit „nichts geändert“ in einem Ausnahmeweg, der keinen Schreibweg öffnet; bis zur Abhilfe zählt `athlet_belastung` nur „heute“ in der Zeitzone der Datenbank · In diff: no (Datei ja, Size S)

  - `docs/grosses-update.md:246-249` (Schritt 1, Zeile 0161) und `:70-72` (Ablauf 0161); nicht im Diff
    · Problem: Laut `:247-249` zeigt Schritt 1 die Zeile 0161 „false … nach Rückweg 0153 und nach Rückweg 0153 + 0153“, laut `:70-71` wurde „Rückweg 0153 mit 0153 und 0155, jeweils danach 0161“ geprobt. Beides beschreibt die alte Fassung ohne Vorprüfung. Heute bricht der Rückweg 0153 nach 0161 ab, und die Zeile 0161 bleibt true (K9: Schritt 1 vorher und nachher 29/29). Läuft der Rückweg 0153 jetzt, bricht er ab, und die Zeile ist true: Das widerspricht dem Satz bei Schritt 1.
    · Fix: beide Male „(ältere Fassung des Rückwegs 0153, ohne Vorprüfung)“ dazuschreiben.
    · Owner: storage · Class: h — Wortlaut über einen Probelauf, keine Handlungsanweisung · In diff: no (Datei ja, Size S)

  - `docs/grosses-update.md:1078-1082` (Abschnitt „0153“, Rückweg) und `:533-535` (2.6, Paar 0161/0153); im Diff
    · Problem 1 (Beleg ohne Zähne): „lokal geprobt, zurückgerollt: Regeln und Katalog danach gleich wie vorher“. Der Katalogvergleich A=B in K9 entsteht nach `rollback to savepoint` und wäre auch gleich, wenn die Datei durchgelaufen wäre. storage sagt das in seinem Bericht selbst, der Fahrplan nennt ihn trotzdem als Beleg. Belegt wird der Abbruch durch zwei andere Dinge: Die Meldung kommt aus der Vorprüfung, und keine Anweisung danach lief. In `p2-K9.txt:352-396` habe ich 45 „commands ignored“ gezählt, das ist genau 1 `lock` + 18 (9 × drop/create) + 25 (5 × 4 drops + 1 create) + 1 Probe-`select`.
    · Problem 2 (Reihenfolge): „Danach 0155 noch einmal (2.6)“ steht im Absatz über den Rückweg 0161, also vor der Anweisung, den Rückweg 0153 einzuspielen. Gelesen heißt es „nach dem Rückweg 0161“. Gemeint ist laut 2.6:573 „nach dem Rückweg 0153“. Das schadet nicht, denn ein zweiter Lauf von 0155 ist sicher (Kopf 0155:23-25, 101-105).
    · Fix: „lokal geprobt: Abbruch an der Vorprüfung, keine Anweisung danach lief“. Den Satz zu 0155 hinter den Absatz mit `0153_rueckweg.sql` stellen.
    · Owner: storage · Class: h — Wortlaut; das Verhalten der Datei ist richtig belegt · In diff: yes

Class closed: yes, für die Kontrolle „Rückweg 0153 nach 0161“. Die Vorprüfung kann scheitern: Die alte Fassung ohne sie lief in K11 durch und brachte `cmj_write`, `daily_loads_write` und `submax_write` als `ALL` mit `can_coach_player` zurück. Die neue bricht in K9 vor jeder Änderung ab. Weitere Dateien, die 0161 aufheben und im Fahrplan fehlen, gibt es nicht (siehe Evidence). Offen sind nur die vier Wortlaut-Befunde oben.

Evidence:
- **`supabase/rueckweg/0153_rueckweg.sql`** (ganz gelesen, 57 Zeilen):
  - Der `do`-Block (Zeilen 18-22) steht direkt nach `begin;` und `set local lock_timeout`, vor `lock table` und vor jedem `drop`/`create`.
  - `to_regprocedure('public.can_enter_player(uuid)')` braucht kein Recht auf die Funktion, und `uuid` liegt in `pg_catalog`. Das Ergebnis hängt also nicht vom `search_path` ab.
  - SQL-Editor: Liefe die Datei als eine Mehranweisungs-Abfrage, hielte Postgres beim ersten Fehler an. Liefe sie Anweisung für Anweisung, scheitert nach dem Fehler in der offenen Transaktion jede weitere Anweisung, und `commit` wird zum Rollback. Vor der Prüfung ändert in beiden Fällen nichts etwas. Durchlaufen könnte die Datei nur in einem Werkzeug, das `begin` ignoriert, jede Anweisung einzeln festschreibt **und** nach Fehlern weitermacht. Das ist begründet, nicht im Editor geprüft. storage hat ebenfalls nur mit psql geprobt, 2.6:492-493 sagt das allgemein.
  - Rechtmäßige Wege: `can_enter_player` legt nur 0161 an (grep über `supabase`: 0161 und die beiden Rückwege). Der Rückweg 0161 entfernt sie (Zeile 281) und bricht ab, wenn sie noch da ist (Zeile 320). Danach läuft der Rückweg 0153 (K10). Ohne 0161 gab es sie nie.
- **K9/K10/K11/K12** (`p2-K9.txt`, `p2-K12.txt` mit grep gelesen; `p2-kette.mjs`, `p2-auswerten.mjs`, `p2-ausfuehrbar.mjs` ganz gelesen):
  - K9: Meldung aus der Vorprüfung, danach 45 ignorierte Anweisungen, nachgezählt wie oben.
  - K12: 0146, dann bricht 0156 ab, dann Rückweg 0161 („vorher wie 0161“, Selbstprüfung ohne Abweichung), dann 0156 („athlet_belastung vorher current_date“, „set_player_meta vorher schon Berliner Zeit“), dann 0161 („vorher wie 0156“ und „vorher wie 0115“, Regeln „vorher“, Selbstprüfung ohne Abweichung).
  - K10 und K11 habe ich aus dem storage-Bericht übernommen, nicht selbst ausgezählt.
- **Neuer Weg „0146 erneut nach 0161“** an den Dateien:
  - 0146 hat keine Vorprüfung und ersetzt nur `athlet_belastung` (grep: ein `create or replace`, `revoke`/`grant` nur darauf). 0161 bleibt also stehen.
  - 0156 vergleicht den md5 mit dem zurückgetauschten Berliner Ausdruck, also „0122/0146 oder schon 0156“, je Funktion (0156:123-143). Der Rumpf aus 0161 enthält `can_enter_player` und bricht deshalb ab.
  - Der Rückweg 0161 prüft `athlet_belastung` nicht und läuft.
  - 0161 verlangt danach den Rumpf aus 0156, den aus 0115, die Regeln nach 0153, ausdrückliches EXECUTE ohne PUBLIC/anon (CREATE OR REPLACE behält die Rechteliste) und kein `vbg_consents_write`: alles erfüllt.
  - „0122 erneut nach 0161“: 0122 ist `create or replace` mit `grant … to authenticated` (0122:75, 132). 0156 nimmt den Rumpf aus 0122 an. Danach nimmt 0161 die Tabellen „schon 0161“, `set_player_position` „schon 0161“ und `set_player_meta` aus 0156 an.
- **Sieben Paare in 2.6**, gegen die Dateien gelesen:
  - Brechen an der ersten Datei ab:
    - Rückweg 0134 (`0134_rueckweg.sql:18-23`, solange es `athlet_uebungen`/`athlet_uebung_saetze` gibt);
    - Rückweg 0147 (`0147_rueckweg.sql:17-22`, `session_no`);
    - Rückweg 0153 (neu);
    - Rückweg 0156 (`0156_rueckweg.sql:48-51`, md5 des Rumpfs aus 0161 ≠ `9dd5…`, vor jedem `create or replace`).
  - Laufen durch:
    - Rückweg 0146 (`0146_rueckweg.sql`: nur `drop function`, danach bricht der Rückweg 0156 in `:43-46` ab, weil die Funktion fehlt);
    - Rückweg 0151 (nur `drop function`, danach bricht der Rückweg 0158 in `:29` ab);
    - Rückweg 0155 (prüft nur die Sicherung, `:60-61`; die Folge bei 0158 laut Fahrplan nur gelesen, ich habe sie nicht nachgeprüft).
  - 4 und 3 stimmen. Ebenso der Satz „Ausweg beim Paar, wo einer steht (0158/0151), sonst Meldung“ (`:522-525`).
- **Kommentarköpfe**: Der Wortlaut in 0161:95-97, 104-112 und im Rückweg 0161:23-28 stimmt mit den Dateien und K11 überein („dann 0153, 0161 noch einmal, 0155“: 0161 nimmt die drei Tabellen „wie nach 0153“ und `injury_events` „schon 0161“ an). Der ausführbare Teil ist unverändert:
  - `git diff -U0 cf5b17a...HEAD`: in 0161 nur Hunks bei 95 und 104, `begin;` steht in Zeile 155, der erste `$$`-Rumpf beginnt in Zeile 333.
  - Im Rückweg 0161 nur der Hunk bei 23, `begin;` in Zeile 33.
  - Jede geänderte Zeile beginnt mit `--`.
- **Die Klasse** (wer hebt 0161 auf, was hebt 0161 auf). Ich habe in `supabase` nach allen Namen gegrept: `set_player_position|set_player_meta|*_write|*_insert` der vier Tabellen sowie `can_enter_player`.
  - 0115 und 0122 nennt der Fahrplan. Den Rückweg 0153 sperrt jetzt die Vorprüfung. Rückweg 0156 und erneutes 0153/0156 brechen ab. Erneutes 0146 hebt 0161 nicht auf, erzwingt aber den Weg aus Befund 2.
  - 0004, 0007, 0062, 0063 und 0064 legen die alten `for all`-Regeln an. Ein erneuter Lauf scheitert aber schon vorher an einem bestehenden `create policy … _select` (bzw. `clubs_select` in 0007:75), und die Datei wird ganz zurückgenommen.
  - 0158 nennt die Namen nur im Kommentar (`:65`). 0119 und 0137 nur im Kommentar. Der Rückweg 0138, 0154, 0155 und 0158 und die Migration 0138: kein Treffer.
  - Der Rückweg 0155 gibt PUBLIC/anon EXECUTE auf beide Funktionen zurück. Das hebt 0161 nicht auf: `can_enter_player` prüft weiter, und ohne Anmeldung ist `auth.uid()` null. Danach bricht nur ein erneutes 0161 mit „Erst 0155“ ab, wie 2.6:587 es erwarten lässt.
  - Keine weitere Datei.
- **`angriffe.mjs`** (nur der Diff, Zeilen 764-772): nur Kommentar, deckt sich mit Runde 1, Befund 3.
- `node scripts/test-migrations.mjs`: `OK – 493 Pruefungen gruen (161 Migrationen)`.
- Repo unverändert: `git status --untracked-files=all --short` gibt nichts aus; HEAD `4a74e7c`. Ich habe nicht mutiert. Die Gegenprobe (alte Fassung) ist K11 von storage.

Not checked:
- Die lokale Datenbank (laut Brief). Die Ketten K9-K12 sind die Läufe von storage. K9 und K12 habe ich in den Ausgaben gelesen, K10 und K11 nur im Bericht.
- Das Verhalten des Supabase-SQL-Editors bei einem Abbruch: begründet, nicht geprüft.
- Das Paar 0158/0155 über den Fahrplantext hinaus.
- Die übrigen Fahrplanabschnitte außerhalb von 2.1, 2.6, „0153“, „0156“ und der hier genannten Querstellen.
- Der Stand der echten Datenbank. Laut Projektnotiz vom 27.12. fehlen dort 0153 und 0161. Das ist eine Vermutung, ich kann sie nicht prüfen. Dann wäre der „ältere Fassung“-Weg dort nie erreichbar gewesen. Diese Abfrage bestätigt oder widerlegt es: `select to_regprocedure('public.can_enter_player(uuid)') is not null as hat_0161, (select count(*) from pg_policies where schemaname = 'public' and policyname in ('cmj_insert','daily_loads_insert','submax_insert')) as geteilte_regeln_0153;`
- `check.mjs`, `tsc`, `next build` (laut Brief).

Blocked tool calls: none

Befundvorschläge für den Lead (Beads schreibt der Lead):
- Die vier h-Befunde oben betreffen alle `docs/grosses-update.md`, Size S je Stelle, `group:rueckweg`. Die Datei steckt schon im Diff, darum empfehle ich einen kleinen Durchgang in dieser Aufgabe (storage oder docs), ohne Runde 3. Sonst je ein h-Eintrag ins Ledger.
