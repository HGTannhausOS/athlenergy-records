# ath-4r3 — Bericht

Plan: `hg/implementation_plan/ath-4r3.md` · Branch: `task/ath-4r3-update-fahrplan`

### Dispatched
- Critical: Plan Runde 1 an 23f1240 · dispatch ctx_d7332bc9edf1 · worktree ath-4r3-plan → concerns, 13 Befunde, alle eingearbeitet
- Storage: Durchgang 1 (Fahrplan, Probe, Prüfung) · dispatch ctx_fe40d5c15899 → fertig, Probe grün

- Critical: Diff Runde 1 an 0be5f60 · dispatch ctx_a787effbdc84 → concerns, 4 b, 5 h
- Storage: Durchgang 2 (alle neun Befunde) · dispatch ctx_fde52b8af4f3 → fertig
- Critical: Diff Runde 2 an 3eaa881 · dispatch ctx_cd6ad777a8e8 → concerns, 2 b, 3 h
- Storage: Durchgang 3 (kleiner Durchgang nach Runde 2, Prüfung durch den Lead) · dispatch ctx_aa7bd8929536 → fertig; Diff ganz gelesen, M1, M2, R1 rot, Rückweg 0136 selbst nachgespielt (neue Mannschaft → AUS), ein Satz zu den Standardwerten ergänzt
- Docs: Durchgang 1, gleichzeitig zur Prüfung (getrennte Dateien, eigener Worktree der Prüfung) · dispatch ctx_1bbf6d078bcb → fertig

### Cross-agent adjustments
- 27.12.2026, HG, echte Datenbank: 0148 fehlte (`freunde_lesen_profil` = true), Zählung 4 Freundschaften, 1 über Vereine, 0 mit Verletzungsstatus. HG hat 0148 eingespielt, danach `false`. Für den Fahrplan: 0148 ist schon da, die Unterlagen („HG 09.12. ‚jetzt'“) waren falsch.

- 27.12.2026, Lead, Zwischenstand nach Schritt 2: alte App (13555e0, gebaut) gegen den lokalen Stack, sechs Rollen, 202 Seitenaufrufe, alle Seiten laden (5 Abbrüche im Schnelllauf, einzeln wiederholt in Ordnung), kein Seiten- oder Datenbankfehler. Ein Satz als Athlet gespeichert und in der Datenbank gefunden. Grenzen: Die Demodaten enthalten keine Sätze, die Fortschrittsseiten liefen also ohne; Seiten mit Kennung in der Adresse nur, soweit von der Startseite verlinkt; GPS-Import und -Korrektur nicht ausprobiert. Storage legt für den Rest synthetische Sätze an.

- 27.12.2026, HG, echte Datenbank, Abfrage aus Schritt 1: `true` bei 0137–0141, 0143, 0144, 0148, 0150; `false` bei 0133–0136, 0142, 0145–0147, 0149, 0151–0153. Damit ist belegt, dass alle Migrationen von `main` da sind (plan review F1). 0150 war nicht erwartet, ist ungefährlich (nur leere Spalten, wiederholbar). An Storage weitergegeben.

- Lead: Herkunft von 0142 geklärt (im Merge-Commit 4681c8a angelegt), Zeile in `aenderungen.md` berichtigt.

### Blocked tool calls
- Critical (Diff) und Docs: `git branch -a …` zum Nachsehen → Git-Sperre für Arbeiter; nicht wiederholt.
- Storage: `test -e` auf eine Umgebungsdatei im Scratch → Projektsperre; nicht wiederholt.
- Lead: Auftrag für Storage per Bash geschrieben, die Geheimnis-Sperre las eine Befehlsbeschreibung darin als Befehl → abgelehnt; Text nennt den Befehl nicht mehr, sondern verweist auf die Projektregeln.
- Critical (Plan): `git grep` über Demo-Skripte bei 13555e0, die Ausgabe enthielt ein Demo-Passwort; nicht wiederholt, nicht zitiert.

### Findings routed
- ath-4de (h, S): 0135 entzieht anon die Tabellenrechte nicht, RLS hält → Ledger.
- ath-4jr (a, S): 0148 fehlte in der echten Datenbank → am selben Tag von HG behoben, geschlossen.

### Review
Plan Runde 1: **concerns**, 1 bedingt a (0148 in der echten Datenbank, Frage an HG), 8 b, 4 h.

Diff Runde 1 an 0be5f60: **concerns**, 4 b, 5 h, alle in Storage 2. Bericht unten.
Diff Runde 2 an 3eaa881: **concerns**, 2 b, 3 h, keine a. Alle fünf in Storage 3, geprüft vom Lead (Conventions C: nach Runde 2 hält nur a auf).

### CI
- 3eaa881: success (Lauf 52035726233)
- b550c5f: **nicht gelaufen** (Lauf 52037554827, 0 Schritte). GitHub: „The job was not started because recent account payments have failed or your spending limit needs to be increased.“ Ersatz lokal an b550c5f, kein CI-Ergebnis: `check.mjs` grün (118 Skripte), `next build` exit 0, `angriffe.mjs` 107 Proben OK. Keine Migration seit 3eaa881 geändert; geändert sind nur `docs/grosses-update.md`, `scripts/test-migrations.mjs`, `supabase/rueckweg/0136_rueckweg.sql`.
- 0be5f60: success, beide Jobs (Lauf 52033114860)

### Documentation
`aenderungen.md` (43 Branches, 14 Migrationen: Skript, 0 fehlen), `ARCHITEKTUR.md` (neue Zeile), `fehlerarchiv.md` (2 Zeilen), B-85. Bericht unten.

### Gate B (27.12.2026, HG, Dialog)
- GitHub-Tests starten nicht (Du prüfst die Abrechnung / Vorerst nur lokal testen) → **Vorerst nur lokal testen**; vor dem großen Update müssen sie wieder laufen.
- Freigeben trotz nur lokaler Tests für die letzten Änderungen (Freigeben / Auf GitHub warten / Erst besprechen) → **Freigeben**.

### Specialist reports
## Critical review — ath-4r3
Reviewing: plan at 23f1240 (alter Stand 13555e0), depth standard, round 1
Verdict: concerns

Kurz: Die Reihenfolge der 14 Migrationen hält nach dem SQL-Text, und es gibt keine Überschneidung mit 0137–0144, die die echte Reihenfolge verfälscht (Evidence, Punkt 2). Die Lücken liegen anderswo. Erstens ist der Ausgangspunkt „0137–0144 sind in der echten DB“ unbelegt, und das Repo selbst widerspricht ihm (F1). Zweitens kann die lokale Probe so, wie sie geplant ist, gefährlich (F2) oder zahnlos (F3) laufen. Drittens wird das Verhalten des alten Codes im Zwischenstand und die Rechtelage nur gelesen, nicht beobachtet (F4, F5). Viertens fehlen der Rückweg des Codes und die Abhängigkeiten zwischen den Rückwegen (F6, F7).

Findings:
  - ath-4r3.md:16 („Ob eine der 14 … schon eingespielt ist … Vermutung: nein“) und :22 (Abfrage „was ist schon da“) — Problem: Die erste Abfrage fragt nur nach den 14. Der ganze Fahrplan („nicht in Nummernfolge, 0134 nach 0144“) setzt aber voraus, dass 0137–0141, 0143 und 0144 in der echten DB sind. Das Repo spricht dagegen oder lässt es offen: `docs/fehlerarchiv.md:221` (08.12.) sagt „0134–0144 gehoeren zum grossen Update, sind also noch nicht eingespielt“, obwohl 0137–0144 seit 02.–05.12. auf `main` liegen (git log 13555e0: b562b73 02.12., 056966b 05.12.). `docs/grosses-update.md:143-145` sagt zu 0138 „ob sie auf der echten Datenbank eingespielt ist, ist ungeprüft“. Umgekehrt gibt es Hinweise, dass Teile der 14 schon früh angefasst wurden: In 0145 Z. 75-77 und `aenderungen.md:35` scheiterte 0145 am 08.12. in der echten DB. In `befunde.md:121` steht zu B-85 „behoben mit Migration 0148 (HG 09.12. „jetzt“)“, 0148 ist also womöglich schon drin. Das „Vermutung: nein“ ist deshalb schwach begründet. Eine Folge an konkreter Stelle: Der Satz in 0146 (Z. 50-51), es würden nur Zeilen gelesen, die ohnehin lesbar sind (`topup_runs_select: can_view_player`), stimmt erst mit 0144. Ohne 0144 gälte 0139: Dort liest den Lauf nur der Athlet selbst oder `is_admin() and can_view_player`. `athlet_belastung` (security definer) gäbe Athletiktrainer und Physio Läufe, die sie per Zeilenrecht nicht sehen. · Trigger: Auf der echten DB fehlt eine von 0137–0144, oder eine der 14 ist schon drin. · Fix: Die Abfrage „was ist schon da“ prüft je Migration ein Kennzeichen, und zwar für 0137–0141, 0143, 0144 **und** jede der 14. Dafür reichen reine Katalog-Abfragen (`to_regclass`, `information_schema.columns`, `pg_proc`, `pg_policies.qual`, `pg_constraint.conname`), damit sie auf jedem Teilstand läuft. Der Fahrplan bekommt einen Zweig „fehlt eine von 0137–0144 → erst diese, in Nummernfolge, mit ihrer Zählabfrage aus dem Kopf“. Für jede der 14 sagt er, ob ein zweiter Lauf etwas ändert. Die Probe spielt Block 2 dafür zweimal ein und belegt es. Nach meinem Lesen sind alle 14 idempotent (`if not exists`, `drop … if exists`, `create or replace`, `where not exists`, Ausnahme-Handler in 0152). **Ausnahme 0136:** Nach dem Code-Deploy darf sie nicht erneut laufen. Ihr `insert … acwr_player_entry = true` würde Mannschaften, die der neue Code bewusst ohne Zeile lässt (= AUS), auf AN stellen. In der Zeile 16 des Plans „Vermutung: nein“ durch die Belege oben ersetzen. Abnahmekriterium ergänzen: „Die erste Abfrage erkennt jede der 21 Migrationen einzeln; lokal belegt am Stand 13555e0 (7 da, 14 fehlen) und nach Block 2.“ · Owner: storage (Fahrplan), lead (Plan) · Class: b — das große Update (ath-pz7.2 baut darauf) liefe sonst gegen einen ungeprüften Ausgangsstand · In diff: nein (Plan)

  - ath-4r3.md:27 („Stand von main (13555e0) samt Demodaten herstellen“) — Problem: Der Plan sagt nicht, **wie**, und der naheliegende Weg ist gefährlich. Bei 13555e0 stehen in `supabase/config.toml` die Ports 54321/54322/54323 usw. (git diff 13555e0 23f1240 -- supabase/config.toml). Das sind laut Profil die Ports von **physync**. Ein `supabase start` oder `db reset` aus einem Checkout von 13555e0 träfe also auf den fremden Stack oder kollidierte mit ihm. Dass `db reset` dann physyncs DB zurücksetzt, ist eine Vermutung, ungeprüft. Außerdem gibt es bei 13555e0 kein `scripts/stack-env.sh`. Dort lesen `seed-demo.mjs` und `lokal-aufsetzen.mjs` `.env.local` (seed-demo.mjs:30-46, lokal-aufsetzen.mjs:24-31), und `lokal-env.mjs` holt die Schlüssel über einen Weg, den die Befehlsregeln sperren. Der heutige Seed passt nicht auf das alte Schema (0150 Z. 19-21: `seed-demo.mjs` schlägt ohne 0150 fehl). · Trigger: Storage macht einen Worktree auf 13555e0 und setzt ihn dort zurück und befüllt ihn. · Fix: Den Weg im Plan festlegen. Alle Befehle laufen aus diesem Worktree, über **dieses** `scripts/stack-env.sh` und gegen 5532x. Die Migrationen von 13555e0 werden genau so eingespielt: 0001–0132, 0137–0141, 0143, 0144. Ob die installierte CLI `db reset --version` kennt, ist ungeprüft; sonst ein Reset auf leer und `psql` je Datei. Danach läuft der Seed von 13555e0 (aus `git show` in den Scratch, Aufruf über `stack-env.sh`). Ausdrücklich verboten werden die `config.toml`, `lokal-env.mjs` und `.env.local` des alten Stands. Der Lead gibt den Reset frei (Plan Z. 27, schon so). · Owner: lead (Plan), storage · Class: b — die Probe dieser Aufgabe baut darauf; falsch gefahren trifft sie einen fremden Stack · In diff: nein

  - ath-4r3.md:27 („jede Abfrage wörtlich aus der Datei“) — Problem: Wie die Probe einspielt, ist offen, und das entscheidet, ob sie rot werden kann. `psql -f` ohne `ON_ERROR_STOP=1` läuft nach einem Fehler weiter und endet mit Exitcode 0 (Familie „Prüfwerkzeug ohne Zähne“, v1.79.0). Ohne `-1` läuft jede Anweisung in eigener Transaktion. Der SQL-Editor schickt den ganzen Text vermutlich als eine Anfrage, also als eine implizite Transaktion (ungeprüft). Davon hängt ab, was „womit man abbricht“ im Fahrplan heißt: Bleibt nach einem Fehler in der Mitte etwas stehen? 0133, 0135, 0136 und 0152 haben kein `begin/commit`. · Trigger: Eine Migration scheitert in der Mitte, und die Probe meldet trotzdem „durchgelaufen“. · Fix: Der Plan schreibt `psql -v ON_ERROR_STOP=1 -1 -f <datei>` vor, Exitcode gelesen und je Schritt im Bericht. Dazu eine Gegenprobe: eine absichtlich kaputte Kopie einer Migration im Scratch muss rot werden und darf nichts stehen lassen. Im Fahrplan wird, was der Editor bei einem Fehler zurücklässt, als „ungeprüft“ benannt, und je Migration ohne `begin` steht da, was ein halber Lauf hinterließe. · Owner: storage · Class: b — die Probe ist die Kontrolle, auf die Abnahmekriterium 3 baut · In diff: nein

  - ath-4r3.md:42, :52, :63 (Kriterium 3) — Problem: Was der **alte** Code tut, während Block 2 drin ist, wird nur gelesen, nie beobachtet. Die Probe spielt nur SQL ein, und Kriterium 3 ist erfüllt, ohne dass die alte App je gegen den Zwischenstand lief. Ich habe die Leser bei 13555e0 stichprobenhaft gelesen: **0152** bricht den GPS-Import (`src/app/admin/monitoring/tracker/actions.ts:197-199`, `onConflict: "player_id,entry_date,parameter_key"`) und die Korrektur in der Datenpflege (`tracker/daten-actions.ts:123-130`). Beide scheitern sichtbar: Import gibt `ok:false` zurück, bei `i===0` wird die Upload-Zeile gelöscht, actions.ts:200-214. Die Namenszuordnung (`zuordnung-actions.ts`) arbeitet weiter. Das passt zum Kopf von 0152 und zum geplanten Haken. **0148** ist sicher für den alten Code, denn alle drei Freundesseiten lesen das Profil über den Admin-Client (`[friendId]/page.tsx:49`, `page.tsx:30-32`, `actions.ts:15-17`). **0136** ist sicher, weil nur `acwr_player_entry` mit `!== false` gelesen wird (einstellungen/page.tsx:46, entry/page.tsx:128, training/acwr/page.tsx:29, training/page.tsx:156, dort über den Admin-Client). Die übrigen Spaltenstandards der eingefügten Zeilen entsprechen dem, was der alte Code für „Zeile fehlt“ annimmt (`acwr_model` 'coupled' = `DEFAULT_ACWR_MODEL`, lib/acwrModel.ts:17; Schalter false). Neu ist eine Lücke: Eine Mannschaft, die **im Fenster** angelegt wird, hat keine Zeile. Der alte Code liest das als AN, der neue ab Deploy als AUS. · Trigger: zwischen Block 2 und Deploy vergeht Zeit, in der jemand eine Mannschaft anlegt oder GPS importiert. · Fix: Je Migration im Fahrplan „was der alte Code tut“ mit den **mechanisch** gesuchten Lesern und Schreibern belegen (`git grep … 13555e0 -- src`, Familie „Halb umgestellt“), Datei und Zeile genannt. Das Fenster als „gleiche Sitzung, keine Mannschaft anlegen, kein GPS-Import“ festlegen. Entweder ein device-Durchgang mit der alten App (13555e0, Start über das `stack-env.sh` dieses Worktrees) am Stand nach Block 2 für genau diese Pfade, oder im Bericht und im Fahrplan ausdrücklich „nicht beobachtet“. · Owner: lead (Plan), storage · Class: b — das große Update fährt genau durch dieses Fenster · In diff: nein

  - ath-4r3.md:43 und „Controls per layer“ :51-55 — Problem: Für die Zwischenstände (nach Block 2; Code live, aber 0133/0153 noch nicht; nach jedem Rückweg) ist keine Rechteprobe je Rolle geplant. `team:conventions` § B verlangt für Policy- und Rechteänderungen eine Probe am laufenden System gegen jede Rolle. Gelesen ergibt sich: Kein Zwischenstand gibt mehr frei als der Endstand. 0135 öffnet `match_days` für Spieler der eigenen Mannschaft (0103 → 0135 Z. 47-55), das ist schon der Endstand. 0147 steht auf AUS. 0148 schränkt ein. 0151 ist nur ein Schreibweg mit eigener Prüfung. 0145/0146/0147/0152 sind definer mit `can_view_player` bzw. `can_coach_player`, einmal je Aufruf. Einzige Abhängigkeit ist 0146 → 0144, siehe F1. Belegt ist das nicht. · Trigger: Eine Regel verhält sich auf dem echten Stand anders als gelesen. · Fix: In der Probe `scripts/stack-env.sh node scripts/sicherheit/angriffe.mjs` am Stand nach Block 2 und nach Block 4 laufen lassen, Exitcode im Bericht. Dazu eine Rollenmatrix (alle Rollen der Demo-Konten, auch Freund aus fremder Mannschaft) für `match_days`, `training_absences`, `profiles` (Freund), `athlet_gps_tag` (Athlet mit und ohne Schalter, Physio, fremder AT) und `setze_tageswerte_einrichtung` (Trainer eigene/fremde Mannschaft). In „Controls per layer“ als eigene Schicht eintragen. · Owner: storage · Class: b — Rechte im Übergang sind ein ausdrücklicher Prüfpunkt dieses Plans (Z. 43) · In diff: nein

  - ath-4r3.md:22-24 (Ablauf in vier Blöcken, Rückweg je Migration) — Problem: Ein Rückweg des **Codes** fehlt. Nach Block 4 hieße ein Rollback in Vercel (naheliegende Reaktion am Update-Tag): alter Code plus Trigger aus 0133. Jedes Speichern einer Betreuerin kostet dann ihre Zyklus-Freigaben (`grosses-update.md:37-43`, lokal 7 → 0). Nach Block 3 bearbeitet der alte Code Sätze per Upsert ohne `weight_left/right` (`src/app/training/actions.ts:127-142`), die Seitengewichte bleiben dann alt und widersprechen `weight`, sobald der neue Code zurückkommt. GPS-Import und -Korrektur scheitern (0152). · Trigger: Nach dem Deploy fällt ein Fehler auf, und HG rollt den Code zurück. · Fix: Abschnitt „Code zurück“ in den Fahrplan. Nach Block 4 **zuerst** den Rückweg von 0133 (Trigger weg), dann den Code. Nach Block 2/3: kein GPS-Import, Seitengewichte können veralten (benannt). Die Probe spielt diesen Fall einmal nach: Trigger da, Betreuer über den alten Weg „alles löschen, neu einfügen“ in `staff_teams`, Freigaben vorher und nachher gezählt. · Owner: storage · Class: b — das große Update baut darauf; der Datenverlust trifft Freigaben zu Art.-9-Daten · In diff: nein

  - ath-4r3.md:24, :27 („Danach die Rückwege“) — Problem: Die Rückwege hängen voneinander ab, und die Probe prüft sie nur alle am Ende, rückwärts. 0145 liest `weight_left/right` aus 0134 (0145 Z. 93-94, 130-131, 164-165). 0152 baut `athlet_gps_tag` auf `athlete_gps_visible` (0147) und `session_no` auf (0152 Z. 153, 168-169). Bei SQL-Funktionen trägt Postgres die gelesenen Spalten nach meinem Wissen nicht in `pg_depend` ein. `drop column` geht also durch, und die Funktion scheitert erst beim Aufruf, auf der Seite (Vermutung, ungeprüft). Der Rückweg von 0152 muss die Fassung von `athlet_gps_tag` aus 0147 wiederherstellen, nicht die Funktion löschen. Den Rückweg von 0136 kann man nachträglich nicht genau fahren: Welche Zeilen sie eingefügt hat, steht nirgends, die Zählabfrage liefert nur die Zahl. · Trigger: HG nimmt eine Migration in der Mitte zurück (z. B. 0134), die späteren bleiben. · Fix: Je Rückweg „setzt voraus: erst Rückweg von …“ oder „stellt Fassung aus … wieder her“. Für 0136 vor dem Einspielen die `team_id`s festhalten oder „bleibt drin“ begründen. In der Probe jeden Rückweg einzeln in dem Stand testen, in dem er gebraucht würde (spätere Migrationen drin), danach die abhängigen Funktionen aufrufen (`athlet_uebungen`, `athlet_gps_tag`) und den Exitcode lesen. · Owner: storage · Class: b — die Rückwege sind Teil des Fahrplans, auf den das große Update baut · In diff: nein

  - ath-4r3.md:23, :44 („eine gemeinsame Prüfabfrage mit den erwarteten Werten“) — Problem: Die erwarteten Werte stammen aus der Probe mit Demo-Daten. Datenzahlen (Zeilen, Mannschaften, Freigaben) lassen sich nicht auf die echte DB übertragen, nur Strukturwerte. Eine gemeinsame Prüfabfrage nach dem Block hilft bei einem Abbruch in der Mitte nicht weiter: Sie bricht an einer fehlenden Spalte ab, statt sichtbar falsch zu werden. · Trigger: HG vergleicht echte Zahlen mit Demo-Zahlen, oder Migration k scheitert und die Abfrage am Ende ist nicht mehr lauffähig. · Fix: In der Prüfabfrage Strukturwerte (müssen genau stimmen: Spalten da, Funktionen, `has_function_privilege`, Zahl und Text der Regeln, Namen der Schlüssel, nur `load_entries_tag_einheit_kennzahl`) von Datenwerten trennen. Datenwerte werden als „vorher + erwartete Änderung aus der Zählabfrage“ angegeben, nicht als Demo-Zahl. Die Prüfabfrage baut nur auf Katalog-Abfragen, damit sie auf jedem Teilstand eine Zeile liefert. Die Abfrage aus 0152 nach dem Namen des alten Schlüssels wird in der gemeinsamen Zählabfrage zum **Halt**: Heißt er anders, läuft das `drop` ins Leere. Dann bleibt der alte Schlüssel neben dem neuen, und der Fehler zeigt sich erst bei der zweiten Einheit unter neuem Code. · Owner: storage · Class: b — die Abfragen sind HGs einzige Kontrolle auf der echten DB · In diff: nein

  - befunde.md:121 / Migration 0148 (Datenschutz, außerhalb der Liste) — Problem: Fehlt 0148 in der echten DB, lesen Freunde dort heute die ganze Profilzeile einschließlich `injury_status`, über Mannschafts- und Vereinsgrenzen (B-85; 0148 Z. 3-8). Das ist eine Art.-9-Angabe, womöglich von Minderjährigen. 0148 hängt nicht vom Code ab („kann jederzeit eingespielt werden“, Z. 22-23; den alten Code habe ich geprüft, siehe F4). Der Plan legt sie trotzdem in den Block des großen Updates. Vermutung, ich kann sie nicht prüfen. Diese Abfrage bestätigt oder widerlegt sie (läuft unverändert): `select policyname, qual like '%are_friends%' as freunde_lesen_profil from pg_policies where schemaname = 'public' and tablename = 'profiles' and cmd = 'SELECT';` · Trigger: 0148 nicht eingespielt und eine angenommene Freundschaft mit einem verletzten Athleten. · Fix: Ergebnis der Abfrage vor Gate A an HG. Bei `true` entscheidet HG, ob 0148 sofort und vor dem großen Update läuft. Der Fahrplan nennt 0148 als „jederzeit, vorgezogen möglich“. · Owner: lead (an HG) · Class: a — falls 0148 fehlt, kann ein Freund es heute per PostgREST erreichen (Vermutung, Abfrage oben); sonst entfällt der Befund · In diff: nein

  - ath-4r3.md:13 („nach dem Code: 0133, dann 0153“) — Problem: 0153 ist im Plan „nach dem Code“ eingeordnet. Ihr Kopf (Z. 90-91) und `grosses-update.md:141` sagen „Reihenfolge zum Code frei“, und der neue Code ruft weder `betreute_spieler` noch eine andere Funktion aus 0153 (`git grep '.rpc(' 23f1240 -- src`: keine). Umgekehrt nennt der Kopf von 0151 keine Reihenfolge, obwohl der neue Code `setze_tageswerte_einrichtung` ruft. „Vor dem Code“ stimmt dort also, nur ohne Beleg. · Trigger: Der Fahrplan behauptet eine Abhängigkeit, die es nicht gibt. Bei Verzug des Deploys wird 0153 ohne Grund zurückgehalten. · Fix: 0153 als „frei“ einordnen und, wenn sie trotzdem ans Ende soll, den Grund nennen (z. B. Sperre und Selbstprüfung in ruhiger Minute). Für 0151 die rpc-Stelle als Beleg für „vor dem Code“. In der Übersicht „setzt voraus“ auch 0146 → 0144 (siehe F1) und 0153 → 0138 eintragen. · Owner: storage · Class: h — Genauigkeit des Fahrplans, nichts bricht · In diff: nein

  - ath-4r3.md:29, :64 (Prüfung in `test-migrations.mjs`, Kriterium 4) — Problem: Ohne Git nimmt die Prüfung die Menge „schon auf main“ aus dem Fahrplan selbst. Damit bestätigt sie den Fahrplan mit dem Fahrplan (`team:conventions` § A). Eine Migration, die fälschlich als „schon auf main“ markiert ist, bleibt grün. Kriterium 4 („rot, wenn eine Migration im Fahrplan fehlt“) verspricht mehr, als die Prüfung sieht. Dazu kommt Abschnitt 3 des Fahrplans: Beim Zurücksetzen nach dem Update („Migrationen raus“) wird die Prüfung rot, wenn die Marke nicht mitwandert. · Trigger: Jemand trägt eine neue Migration als „auf main“ ein, oder der Fahrplan wird nach dem Update zurückgesetzt. · Fix: Kriterium enger fassen: „rot, wenn eine Migration weder als auf main markiert ist noch einen Abschnitt hat“. Die Marke steht an **einer** Stelle, z. B. „auf main bis einschließlich 0144, ausgenommen 0133–0136, 0142“. Einmalig per Git gegen 13555e0 belegen (`git ls-tree 13555e0 supabase/migrations`, Ausgabe im Bericht). In Abschnitt 3 einen Haken „Marke nachziehen“ setzen. Selbsttest mit kaputter und heiler Fassung (geplant), dazu ein Fall „falsch als auf main markiert“, der zeigt, was die Prüfung **nicht** fängt. · Owner: storage · Class: h — Stärke eines Riegels; der Fahrplan selbst wird in dieser Aufgabe gelesen und geprobt · In diff: nein

  - ath-4r3.md:28, :63 (Schemavergleich) — Problem: Nach meinem Lesen ist die echte Reihenfolge für das Schema gleichwertig mit der Nummernfolge. Der Vergleich sollte also grün werden. Damit grün etwas heißt, muss feststehen, was verglichen wird, und er muss rot werden können. Der Plan nennt „Funktionen, Regeln, Rechte, Spalten“, aber keine Gegenprobe. · Trigger: Ein Vergleich ohne ACL oder ohne Funktionsrumpf bleibt grün, obwohl z. B. 0142 fehlt. · Fix: Verglichen werden mindestens `pg_policies` vollständig, `prosrc` und `proacl`, `relacl`/`attacl`, Constraints mit Namen, Trigger, Spaltenstandards, Spaltenreihenfolge (`attnum`). Gegenprobe: der Stand ohne 0142 muss beim ACL von `handle_new_user` abweichen, Ausgabe im Bericht. · Owner: storage · Class: h — Zähne einer Kontrolle · In diff: nein

  - ath-4r3.md:21 („Migrationen selbst werden nicht geändert“) — Problem: Das ist richtig als Grundsatz. Es fehlt aber, was geschieht, wenn die Probe zeigt, dass eine Migration geändert werden muss (z. B. ein Schutz in 0152, oder eine Migration ist doch nicht wiederholbar). Ohne diese Regel ist ein Umweg im Fahrplan der bequeme Ausweg (Familie „Richtiger Einwand, falsche Folgerung“). · Trigger: Die Probe findet einen Fehler in einer Migration. · Fix: Satz ergänzen: „Zeigt die Probe, dass eine Migration geändert werden muss: anhalten, Befund an den Lead, HG entscheidet; kein Umweg im Fahrplan.“ · Owner: lead · Class: h — Verfahrensregel · In diff: nein

Class closed: n/a

Evidence:
- Plan `hg/implementation_plan/ath-4r3.md` ganz gelesen. `docs/grosses-update.md` (23f1240) ganz gelesen.
- Alle 14 Migrationen ganz gelesen (0133–0136, 0142, 0145–0153). 0139, 0140, 0141, 0143, 0144 bei 13555e0 ganz gelesen; 0137 und 0138 nur per `git grep` auf die betroffenen Namen.
- **Echte Reihenfolge nach 0144 (Brief, Punkt 2):** keine der 14 überschreibt eine Fassung aus 0137–0144 oder hängt von einer älteren ab. Geprüft:
  - `cycle_staff_zustaendig`: 0141 und 0133 haben denselben Rumpf; `create or replace` behält die Rechte.
  - `handle_new_user`: 0139/0140 nutzen `create or replace`, das ACL bleibt; 0142 entzieht es nur.
  - `profiles_select`: zuletzt 0043, sonst nur 0148 (`git grep` über alle Migrationen).
  - `match_days_select`: zuletzt 0103, dann 0135.
  - Die neun Tabellen aus 0153 fasst keine von 0137–0144 an (0139/0144 betreffen `topup_runs` und `warmup_completions`), also passt `soll_vorher` in 0153 zum Stand nach 0144.
  - 0137–0144 fügen keine Spalten und Tabellen hinzu (`git grep 'add column|create table|alter table'`: leer), die Spaltenreihenfolge ist also gleich.
- **Voraussetzungen:** 0145 → 0134 und 0152 → 0147 nennt der Plan. Nicht genannt sind 0146 → 0144 (für die Grenze, siehe F1) und 0153 → 0138 (steht in 0153, nicht im Plan). 0146s Spalten (`topup_runs.summary` 0072, `training_sessions.day_id` 0003) liegen auf main.
- **Alter Code bei 13555e0:** `load_entries`-Schreiber (actions.ts, daten-actions.ts, zuordnung-actions.ts ganz), `monitoring_config`-Leser (`!== false` an 4 Stellen, acwrModel.ts ganz, training/page.tsx ganz), Freundesseiten (`[friendId]/page.tsx` ganz, Profilzugriffe in page.tsx/actions.ts), `match_days`/`start_time`/`training_absences` (keine Leser der neuen Dinge), `training_logs`-Upsert (training/actions.ts:127-142).
- **Neuer Code:** `.rpc(`-Namen bei 23f1240. Alle Funktionen kommen aus Migrationen ≤ 0152 oder von main, keine aus 0133/0153.
- Bei 13555e0 sind `config.toml` (Ports 543xx) und die Skripte ohne `stack-env.sh` (`git ls-tree 13555e0 scripts/`) belegt.
- `aenderungen.md`: fehlende `fix/` nachgezählt, 3 (radar-tippen, freunde-ui, kraft-texte), wie im Plan. `feat/` und `chore/` nicht nachgezählt.
- Keine Mutation, kein Test, keine Datei im Projekt geschrieben; nur Lesebefehle und dieser Bericht im Scratch.

Not checked:
- Ob die Zählung 13 `feat/` und 27 `chore/` stimmt (nur `fix/` nachgezählt).
- 0137 und 0138 im Volltext (nur gezielte Suche).
- Vollständig, welche Spalten der neue Code liest, gegen die Migrationen (B-83 `team_load_config.label` ist bekannt).
- Wie sich der SQL-Editor bei einem Fehler in der Mitte verhält, und ob die installierte CLI `db reset --version` kennt. Beides ungeprüft und als Vermutung benannt.
- Was `supabase db reset` aus einem 13555e0-Checkout tatsächlich träfe. Nicht ausprobiert, das wäre ein Eingriff in einen Stack.
- Ladezeit und Statistik: keine Kennzahl und keine Seite im Plan.

Blocked tool calls: `git grep` auf `scripts/lokal-aufsetzen.mjs`, `seed-demo.mjs`, `lokal-env.mjs` bei 13555e0 → die Ausgabe enthielt einen Zugangswert (Muster #9 der Projektregeln, Demo-Passwort) → nicht wiederholt, nicht zitiert, nicht verwendet. Sonst keine. Ein `bd list` mit falscher Syntax scheiterte am Aufruf selbst, das war keine Sperre.

## Storage report — ath-4r3

**Stand: fertig (Teil 1–6). Ersetzt den Zwischenstand.**

Did:
- `docs/grosses-update.md`, Abschnitt 2 neu geschrieben:
  - Marke „auf main“ (0001–0132, 0137–0141, 0143, 0144; v2.1.5, 13555e0).
  - Übersicht der 14 Migrationen: Schritt, Rückweg und Verlust je Zeile.
  - Schritt 1: eine Abfrage über alle 21 (0133–0153), wörtlich ausführbar. Erwartet: **9 true, 12 false**. Dazu der Stand der echten Datenbank vom 27.12.2026 (0148 und 0150 schon true, Lead-Nachricht msg_4dd39a2abfbe) und eine Was-tun-Tabelle (0133 true → Halt).
  - Schritt 2: eine Zählabfrage vorher, 12 Haken mit vollem Dateinamen. 0148 und 0150 laufen mit, der zweite Lauf ändert nichts; 0150 hat in allen sechs Zeilen `add column if not exists`, geprüft in der Datei, Zeilen 34–39. Danach eine Strukturabfrage (16 Zeilen ist/soll/ok) und eine Datenabfrage.
  - Schritt 3: Code live, in derselben Sitzung, kein GPS-Import, keine GPS-Korrektur und keine neue Mannschaft dazwischen. Dazu die Beobachtung des Leads.
  - Schritt 4: 0133, dann 0153.
  - 2.6 Rückwege: Reihenfolge, Voraussetzungen, Verluste und eine Verlust-Zählabfrage.
  - 2.7 Code zurück.
  - Abschnitt 3: Haken „Marke nachziehen“.
  - Jede Abfrage steht hinter `<!-- abfrage: … -->`; die Probe liest sie von dort, wörtlich.
- **Fahrplan korrigiert, Rückweg 0133:** Die Zeile `drop function if exists public.cycle_staff_zustaendig(uuid, uuid);` ist gestrichen, mit Begründung im Text. Die Funktion gehört seit 0141 zum Stand von `main`, und `cycle_can_see` ruft sie. Belegt unter Evidence.
- **Marke 0153 in Schritt 1 geändert:** Früher hieß es „Funktion `betreute_spieler` da“, jetzt „Regel `load_entries_select` nennt `betreute_spieler`“. Grund: Der Rückweg 0153 lässt die Funktion stehen, die Marke hätte nach dem Rückweg also weiter true gezeigt. Für die echte Datenbank vom 27.12. ändert sich nichts (beide Fassungen: false).
- Der Einleitungssatz zum Schemavergleich ist nach den Messungen in Teil 6 neu geschrieben: Er stimmt jetzt, samt der Spaltenfolge von `diagnostics` (siehe Evidence).
- `supabase/rueckweg/` (neu): 0134, 0135, 0136, 0145, 0146, 0147, 0148, 0149, 0150, 0151, 0152 `_rueckweg.sql`.
  - Jede Datei hat `begin; … commit;` und darf zweimal laufen.
  - Sperren mit Abbruch, ohne etwas zu ändern:
    - 0134 bricht ab, solange 0145 da ist;
    - 0147 bricht ab, solange 0152 da ist;
    - 0152 bricht ab, solange GPS-Zeilen einer zweiten Einheit da sind.
  - 0142 „bleibt drin“, begründet im Fahrplan. 0133 und 0153 haben ihre Rückwege im Fahrplan.
- `scripts/test-migrations.mjs`, Abschnitt 4 „Fahrplan“, ohne git:
  - genau eine Marke;
  - jede Nummer der Marke hat eine Datei;
  - jede andere Migration hat eine Zeile in der Übersicht;
  - keine Nummer steht in Marke und Zeile zugleich;
  - jede Zeilennummer hat ihren vollen Dateinamen im Text;
  - eingebauter Selbsttest mit 8 Fällen (heil, 6 kaputte, Bindestrich-Bereich).
- Keine Migration geändert.

Why:
- Bisher nannte der Fahrplan 2 von 14 Migrationen. HG spielt von Hand ein, und der alte Code läuft zwischen Schritt 2 und 3 weiter. Deshalb ist für jede Migration geprüft:
  - Darf sie zweimal laufen? 0136 nach dem neuen Code nicht: Sie setzt die Schalter aus.
  - Was tut der alte Code mit ihr?
  - Wie geht es zurück?
- Die Marke macht „was ist schon auf main“ prüfbar, statt es aus dem Gedächtnis zu nehmen. `test-migrations` wird rot, sobald eine neue Migration weder in der Marke noch in der Übersicht steht.
- Altcode 13555e0, mechanisch mit `git grep … 13555e0 -- src`:
  - 0133: `src/app/admin/players/actions.ts:278` löscht alle `staff_teams` der Betreuerin, `:284` fügt sie neu ein. Mit dem Trigger verliert dabei jede Speicherung die Zyklus-Freigaben. Deshalb erst der Code, dann die Migration.
  - 0134: `src/app/training/actions.ts:127`, ein Upsert ohne `weight_left`/`weight_right`.
  - 0135:
    - `match_days` lesen nur Betreuerwege: `admin/blocks/actions.ts:362`, `:1391`, `matchday-actions.ts`, `week-actions.ts:53`, `lib/blocks/blockMonitoring.ts:75`;
    - 0 Treffer für `training_absences` und `training_days.start_time` (die `start_time`-Treffer gehören zu `hub_events` und Physio).
  - 0136:
    - `collect_acwr`/`show_acwr` werden ausdrücklich gesetzt: `admin/players/actions.ts:146`, `:149`, `:257`, `:260`;
    - `lib/trainingDay.ts:105` nimmt `?? true`;
    - `acwr_player_entry` wird mit `!== false` gelesen.
  - 0145, 0146, 0147, 0151, 0153: keine RPC-Aufrufe im alten Code.
  - 0147, 0151, 0152 (`monitoring_config`): Upserts in `tracker/actions.ts:404`, `:464`. Die neuen Spalten haben Standardwerte.
  - 0148: Freundesseiten lesen über den Admin-Client.
  - 0149, 0150: Diagnostik-Upsert in `diagnostics-actions.ts:394`, `:542`. Die Spalten dürfen leer sein.
  - 0152: `tracker/actions.ts:198-199` und `tracker/daten-actions.ts:123-130` nutzen `onConflict "player_id,entry_date,parameter_key"`. Ab 0152 scheitert das (siehe Evidence): GPS-Import und -Korrektur gehen zwischen Schritt 2 und 3 nicht. **Aus dem Code gelesen, nicht in der App ausprobiert.** So steht es im Fahrplan. `zuordnung-actions.ts` läuft weiter.

Interface:
- Für HG: `docs/grosses-update.md` Abschnitt 2. Abfrage-Marken:
  - `schritt-1`
  - `schritt-2-vorher`, `schritt-2-struktur`, `schritt-2-daten`
  - `rueckweg-vorher`
  - `0133-b`, `0133-d`, `0133-rueckweg`, `0133-zurueckholen`
  - `0153-a1`, `0153-a2`, `0153-a3`
- Rückweg-Dateien `supabase/rueckweg/NNNN_rueckweg.sql`, Reihenfolge im Fahrplan 2.6 (0145 vor 0134, 0152 vor 0147).
- Für jede künftige Migration: `scripts/test-migrations.mjs` verlangt eine Zeile `| NNNN |` in der Übersicht und den Dateinamen `supabase/migrations/<datei>`, oder ihre Nummer in der Marke. Nach jedem großen Update ist die Marke nachzuziehen (Abschnitt 3).
- Kein neues Schema, keine neue Tabelle, Spalte oder Funktion.

Evidence (lokaler Stack 5532x, Container `supabase_db_athlenergy`; Dateien im Scratch):
- **Marke:**
  - `git ls-tree 13555e0` listet 0001–0132, 0137–0141, 0143 und 0144.
  - `git diff --stat 13555e0 HEAD -- supabase/migrations/` zeigt nur die 14 neuen Dateien.
  - Gegenprobe Fahrplan (`gegenprobe-fahrplan.txt`): die heile Kopie gibt exit 0. Exit 1 bei: 0145-Zeilen entfernt; 0145 zusätzlich in der Marke; Marke entfernt; Dateiname von 0150 entfernt.
  - **Grenze:** 0145 in die Marke genommen und ihre Zeilen entfernt gibt exit 0. Die Prüfung kann nicht wissen, was wirklich auf main ist (kein git, so verlangt).
- **Ausgangsstand main:**
  - Reset bis 0132 (132 Migrationen), dann 0137–0144 ohne 0142, jede exit 0.
  - Demodaten von 13555e0 (die Seed-Datei kam ungelesen aus `git show`), Konten aus HEAD.
  - Dazu eine synthetische Mannschaft ohne Einstellungen.
  - Schritt 1 zeigte **7 true, 14 false**.
- **Kaputte 0135** (`0135_kaputt.sql`): exit 3, nichts blieb stehen.
- **Schritt 2:**
  - Zählabfrage vorher: `1 | 5 | 5 | 3264 | 1 | 1 | 0`.
  - Drei Läufe, jeder 12× exit 0. Schemaabdruck nach Lauf 1 = nach Lauf 2 (diff leer).
  - Struktur 16/16 ok.
  - Daten nachher `0 | 6 | 6 | 0 | 3264 | 0 | 0`, nach jedem Lauf gleich.
  - Schritt 1 danach: 19 true, 0133 und 0153 false.
- **Schritt 2 mit 0148 und 0150 vorab** (wie in der echten Datenbank am 27.12.):
  - Nach allen Rückwegen 0148 und 0150 eingespielt; Schritt 1 zeigte genau 0137–0144, 0148, 0150 true (9/12).
  - Dann alle 12 aus Schritt 2: 12× exit 0, Struktur 16/16 ok (0150 zählt 6 Spalten), Daten wie oben (`schritt2-lauf4-mit-0148-0150.txt`).
- **Sätze** (Lead, Punkt 2):
  - 54 synthetische Sätze angelegt (`saetze-anlegen.sql`), mit dem Satz des Leads 55. Davon haben 18 Seitengewichte.
  - Prüfsumme `grund` `f9f4e7d79d1d3c8e2f8e153b6a57eb05` (Spalten vor 0134). Gleich geblieben nach dem dritten Lauf von Schritt 2, nach allen Rückwegen und nach dem Neuaufbau.
  - Die Seitengewichte gehen mit dem Rückweg 0134 verloren, wie im Fahrplan angekündigt: nach dem Neuaufbau 0 Sätze mit Seitengewicht.
  - `uebungen-probe.sql`: Der Athlet selbst bekommt 2 Übungen / 12 Sätze / 6 mit Seitengewicht (= soll). Ein fremder Athlet bekommt 0/0, der AT 2/12.
- **Schritt 4:**
  - 0133-b vorher: AT werden_entfernt 0, bleiben 7.
  - 0133 exit 0, danach 0133-d `2 | 2 | f | 0 | 0`.
  - 0153-a1 vorher `2 | 0 | 26 | 5`, a2 zeigt zwei Zeilen `t | t | t | f | t`, a3 `86 | 4 | 5 | 0`.
  - 0153 exit 0 („29 Konten geprüft, keine Abweichung“), a1 nachher `2 | 1 | 36 | 0`.
  - Schritt 1 danach: 21/21 true.
- **Angriffsproben** `angriffe.mjs`: „OK – 107 Proben“ auf allen drei Ständen, je exit 0: main, nach Schritt 2, nach Schritt 4 (`angriffe-1/2/3-*.txt`).
- **Rechte je Rolle** (`rollen-1-main.md`, `rollen-2-nach-schritt2.md`, `rollen-3-nach-schritt4.md`; Rollen: anon, drei Spieler, trainer, at, physio, admin, at ohne GPS-Mannschaft):
  - kein Zwischenstand gibt mehr frei als die Zeilenrechte;
  - die Spielerin liest die Profilzeile ihres Freundes am Stand main (1/1, B-85), ab 0148 nicht mehr (0/0);
  - `athlet_gps_tag` mit Schalter AUS: nur at, physio und admin sehen etwas; anon bekommt 42501;
  - `setze_tageswerte_einrichtung`: der Trainer nur für die eigene Mannschaft, Spieler P0001.
  - „Absagen 2/…“ kommt vom erfolgreichen Eintrag der Spielerin weiter oben in derselben Transaktion (Folge der Probenreihenfolge).
- **Rückweg 0133, Fehler belegt** (`code-zurueck.mjs`, erster Lauf vor der Korrektur):
  - Mit dem alten `drop function cycle_staff_zustaendig` endete `cycle_can_see` als Betreuerin mit `FEHLER 42883 – function public.cycle_staff_zustaendig(uuid, uuid) does not exist`.
  - Nach der Korrektur (`code-zurueck-nachher.txt`): `cycle_can_see` = t.
- **Code zurück** (`code-zurueck-nachher.txt`, zurückgerollt):
  - Lauf A, mit Trigger, alter Code speichert: 7 Freigaben, danach 0.
  - Lauf B, erst der Rückweg 0133 aus dem Fahrplan: 7 Freigaben, danach 7.
  - Zurückholen aus dem Protokoll (`zurueckholen.mjs`): 7 → 0 (7 `auto_revoke`), nach Rückweg und Zurückholen wieder 7.
- **Rückwege einzeln am Endstand** (`rueckwege-einzeln.txt`; jeder Fall zurückgerollt, jeder Rückweg zweimal):
  - alle 15 Fälle wie erwartet;
  - Sperren: 0134 vor 0145, 0147 vor 0152 und 0152 mit einer Zeile `session_no = 2` brechen jeweils mit exit 3 ab und ändern nichts;
  - der alte GPS-Upsert scheitert am Endstand („no unique or exclusion constraint matching the ON CONFLICT“) und geht nach dem Rückweg 0152 wieder;
  - `athlet_gps_tag` (Fassung 0147) als AT gibt true, werte=4;
  - nach den Rückwegen 0151 und 0152+0147 liest und ändert der AT über die Zeilenrechte weiter (96 Zeilen, 5 Einstellungen).
- **Alle Rückwege rückwärts, eingespielt** (`rueckwege-alle.txt`):
  - 0153, 0133 (Fahrplan-Fassung), 0152 … 0134, jeder zweimal: 26× exit 0.
  - Schemaabdruck gegen main (`abdruck-s0-main.tsv` gegen `abdruck-r-alle-rueckwege.tsv`): genau 4 Unterschiede, alle im Fahrplan als „bleibt“ genannt:
    - die Kommentare an `equipment_1`/`equipment_2` (aus 0149);
    - die Prüfregel von `cycle_access_log` mit `auto_revoke`;
    - die Funktion `betreute_spieler()`;
    - `handle_new_user` ohne execute für public, anon und authenticated (0142 bleibt).
  - Schritt 1 danach: wieder 7 true, 14 false.
- **Neuaufbau** nach den Rückwegen (0148 und 0150 vorab, Schritt 2, 0133, 0153): Abdruck gegen den ersten Endstand (`abdruck-s4b-neu-aufgebaut.tsv`). Unterschied nur in der **Spaltenfolge** von `diagnostics`: die Spalten aus 0150 stehen vor denen aus 0149, mit gleichen Typen, Kommentaren und Standardwerten. Sonst gleich.
- **Jede Marke einzeln** (`marken-einzeln.mjs`):
  - Reset bis 0132 (Ausgabe in `reset-0132-b.log`), dann 0133–0153 in Nummernfolge.
  - Vor 0133 steht keine Marke auf true. Nach jeder Datei stehen genau die eingespielten auf true, 21 von 21.
- **Schemavergleich mit Gegenprobe:**
  - Vollständiger `supabase db reset --local` (153 Migrationen) gegen den Endstand in echter Reihenfolge: `abdruck-b-nummernfolge.tsv` gleich `abdruck-s4-echte-reihenfolge.tsv` (diff leer, je 1863 Zeilen).
  - Gegenprobe (`gegenprobe-schema.mjs`, zurückgerollt): mit execute für public, anon und authenticated auf `handle_new_user` (also ohne 0142) weicht genau die Zeile `handle_new_user()` ab. Der Vergleich kann also scheitern.
- **Wiederherstellung:**
  - `supabase db reset --local` (Ausgabe in `reset-head.log`): 153 „Applying migration“, „Finished“.
  - `scripts/stack-env.sh node scripts/lokal-aufsetzen.mjs`: 4 Betreuerkonten, Demodaten aus HEAD, Physio-Buchung, `.lokal/konten.json`.
  - `scripts/stack-status.sh`: „stack: up (athlenergy, API-Port 55321 …)“.
  - Schritt 1: 21/21 true.
  - Der Satz des Leads und die geänderte Einheit vom 25.12. sind damit weg (wie angekündigt).
- **Prüfungen am Ende:**
  - `npx tsc --noEmit` exit 0.
  - `node scripts/check.mjs migrations`: „GRUEN – tsc und 1 Testskripte“.
  - `node scripts/check.mjs`: „GRUEN – tsc und 118 Testskripte (165.7 s)“.
- **Nicht geprüft:**
  - wie der SQL-Editor bei einem Fehler mitten in einer Datei reagiert (steht im Fahrplan als ungeprüft);
  - GPS-Import und -Korrektur in der laufenden App, nur gelesen;
  - die echte Datenbank, außer dem, was HG am 27.12. gemeldet hat;
  - `scripts/datenschutz/pruefe.mjs` lief nicht: Keine Migration ist geändert, Rechte sind nur geprobt.

Questions raised:
- Antwort des Leads vom 27.12. (msg_a9c465b92ac9): umgesetzt. 0148 schon eingespielt, Sätze angelegt und geprüft, das alte Verhalten des GPS-Weges im Fahrplan als „gelesen“ benannt.
- Lead-Nachricht msg_4dd39a2abfbe (Ergebnis von Schritt 1, 27.12.: 0148 und 0150 true):
  - in Schritt 1, Übersicht und Schritt 2 eingetragen;
  - `add column if not exists` in 0150 bestätigt (alle 6 Spalten);
  - ein eigener Lauf mit 0148 und 0150 vorab ist gelaufen (siehe Evidence), nicht nur über Lauf 2 begründet.
- **Befund, für den Fahrplan behoben:** Der bisherige Rückweg 0133 hätte `cycle_staff_zustaendig` gelöscht, und danach scheitert jede Zyklus-Abfrage (42883). Behoben im Fahrplan, nicht in einer Migration. Vorschlag für `docs/fehlerarchiv.md` (docs-Durchgang): Familie „Halb umgestellt“. Ein Rückweg, geschrieben vor 0141, löschte eine Funktion, die 0141 danach zum Stand von `main` gemacht hat.
- Befund (h, vom Lead bestätigt, nur im Bericht): 0135 schreibt „anon bekommt nichts“, entzieht anon aber nichts. Lokal (`auto_expose_new_tables = true`) hat anon `select`/`insert` auf `training_absences`. Die Zeilenrechte halten: 0 Zeilen, Einfügen 42501. Die Prüfabfrage fragt deshalb nur noch, ob authenticated lesen darf.
- Hinweis: Die Spaltenfolge von `diagnostics` weicht in der echten Datenbank von einer frischen Datenbank ab, weil 0150 dort vor 0149 lief. Die App liest Spalten beim Namen. Ich halte das für folgenlos, geprüft habe ich es nicht über `select *`-Leser in `src/`.

Blockers: none

Blocked tool calls:
- `test -e` auf eine `.env.local` neben der Seed-Kopie im Scratch → Hook `bash-waechter` (env-datei) → nicht wiederholt, nicht anders geprüft. Der Ordner `alt/` entstand in diesem Durchgang und enthält nur die Seed-Kopie und den Link auf `node_modules`.

Leftovers (nicht entfernt):
- Scratch `alt/scripts/seed-demo.mjs` (Seed von 13555e0, ungelesen, enthält Demo-Zugangsdaten: nicht als Beleg ablegen) und `alt/node_modules` (Link).
- Scratch `fahrplan-kopie-1..6.md` (Kopien für die Gegenprobe).
- `.lokal/konten.json` im Worktree, neu geschrieben von `lokal-aufsetzen.mjs` (git-ignoriert, nicht geöffnet).
- Der lokale Stack läuft weiter mit den HEAD-Demodaten, wie verlangt.

Belegdateien im Scratch (ohne Passwort, Schlüssel oder URL):
- Skripte: `probe.mjs`, `kette.mjs`, `rollen.mjs`, `code-zurueck.mjs`, `zurueckholen.mjs`, `rueckwege-einzeln.mjs`, `marken-einzeln.mjs`, `gegenprobe-schema.mjs`, `gegenprobe-fahrplan.mjs`, `alter-seed-haken.mjs`.
- SQL: `saetze-anlegen.sql`, `pruefsumme.sql`, `uebungen-probe.sql`, `0135_kaputt.sql`, `0133_rueckweg_aus_fahrplan.sql`.
- Ausgaben:
  - `gegenprobe-fahrplan.txt`
  - `reset-0132.log`, `reset-0132-b.log`, `reset-head.log`
  - `abdruck-s0-main.tsv`, `abdruck-s2-lauf1.tsv`, `abdruck-s2-lauf2.tsv`, `abdruck-s4-echte-reihenfolge.tsv`, `abdruck-r-alle-rueckwege.tsv`, `abdruck-s4b-neu-aufgebaut.tsv`, `abdruck-b-nummernfolge.tsv`, `abdruck-gegenprobe-ohne-0142.tsv`
  - `rollen-1-main.md`, `rollen-2-nach-schritt2.md`, `rollen-3-nach-schritt4.md`
  - `angriffe-1-main.txt`, `angriffe-2-nach-schritt2.txt`, `angriffe-3-nach-schritt4.txt`
  - `schritt2-lauf1-struktur.txt`, `schritt2-lauf3.txt`, `schritt2-lauf4-mit-0148-0150.txt`
  - `code-zurueck-nachher.txt`, `rueckwege-einzeln.txt`, `rueckwege-alle.txt`

## Documentation report — ath-4r3

Did:
- `docs/aenderungen.md`: neue Zeilen wie folgt.
  - 13 `feat/` und 3 `fix/` je mit eigener Zeile (16 Zeilen, gegen `fehlend.txt` gezählt).
  - 27 `chore/` in 4 Zeilen: 17 Branches (Dokumente, Entscheidungen, `chore/tuerkis-raus`, `chore/aenderungen-fortschritt`), 7 `design-kritik*`, `chore/lokal-ports`, `chore/quellen-kommentare` (zusätzlich vermerkt: enthielt `fix/kleinkram` und `fix/vbg-export`). Dazu `chore/freunde-befund` als eigene Zeile (Ausnahme vom Bündeln, siehe Why) = 17 + 7 + 1 + 1 + 1 = 27.
  - Zeile für `task/ath-4r3-update-fahrplan` am Ende, ohne Status.
  - Zeile „Merge `main` (v2.0.2)“ für 0142.
  - Spalte Migration: 0134 (trainingsmodus-satz), 0135 (athlet-start), 0136 (athlet-alltag), 0142 (Merge-Zeile), 0148 und 0149 (freunde-befund), 0150 (cod-tests), 0151 (erfassen). 0133, 0145–0147, 0152, 0153 standen schon richtig, nichts geändert.
  - Platziert nach Datum zwischen den vorhandenen Zeilen; Branches mit Datum 14.–16.12. vor `feat/import`.
- `ARCHITEKTUR.md`, Abschnitt „Prüfwerkzeuge“: **neue** Zeile zu `test-migrations.mjs` (es gab keine zum Erweitern), mit Runbook-Prüfung und der Grenze (kennt nicht, was auf der echten `main` oder Datenbank liegt).
- `docs/fehlerarchiv.md`: zwei Zeilen (Rückweg 0133 → „Halb umgestellt“; 0148 als „behoben“ notiert → „Behauptung statt Rechnung“).
- `docs/befunde.md`: B-85, Satz zur echten Datenbank (HG spielte 0148 am 27.12.2026 ein, Abfrage danach `false`).

Why:
- Branchzeilen aus den Commits des jeweiligen Merges (`git log <merge>^1..<merge>^2`, `git diff --stat`) und aus den Migrationsköpfen (0134, 0135, 0136, 0142, 0149, 0150, 0151; Spaltennamen mit grep geprüft), nicht aus den Namen.
- `chore/freunde-befund` trägt trotz Namens Code und zwei Migrationen (ebf73e3: 0148; 7dd6b86: 0149; dazu Netzdiagramm und Nach-oben-Knopf). Deshalb eigene Zeile.
- „Ersetzt“-Vermerke nur dort, wo der Diff es belegt: `feat/erfassen` ersetzt die Karten und das Tageslast-Formular, `feat/erfassen-cmj` `CmjEntryForm`, `feat/erfassen-submax` `SubmaxEntryForm` (Aufbau B am selben Tag durch A ersetzt), `fix/freunde-ui` die Waagen-Stufen aus `feat/freunde-seite`. Kein späterer Branch hat Arbeit dieser 16 ersetzt (`git log` auf den Pfaden bis 23f1240).
- Eine Idee („Wochenplan schaltet Fragebögen frei“) stand nur in `docs/ideen.md`, nicht im Code; nicht aufgenommen.
- Fehlerarchiv/B-85 nach Bericht des Leads (HG-Abfrage 27.12.: 4 Freundschaften, 1 über Vereine, 0 mit Verletzungsstatus; danach `false`) und Storage-Bericht (42883).

Prüfung (Skript `docs/pruefe.mjs` im Scratch; es wurde einmal rot, siehe unten):
```
Branches: 43 gelesen, 0 fehlen
Migrationen: 14 geprueft, 0 fehlen
```
Erster Lauf: 1 fehlt (`chore/aenderungen-fortschritt`), nachgetragen. `node scripts/check.mjs`: „GRUEN – tsc und 118 Testskripte (166.1 s)“.

Left for the lead:
- Die Zeile von ath-4r3 in `aenderungen.md` nennt keinen Ausgang (CI, Freigabe); Datum 27.12. ist das Datum der Arbeit.
- `docs/grosses-update.md` nicht angefasst.

Task summary (draft for the user):
- Die Änderungsliste (`docs/aenderungen.md`) ist vollständig: alle 43 bisher fehlenden Branches stehen drin (16 mit eigener Zeile, 27 `chore/` gebündelt bzw. `chore/freunde-befund` einzeln), jede der 14 Migrationen steht in mindestens einer Zeile.
- Neu zugeordnet: 0134 (Trainingsmodus), 0135 (Athleten-Startseite), 0136 (Monitoring Standard aus), 0148/0149 (Freunde, Hersteller), 0150 (Richtungswechsel-Tests), 0151 (Tageswerte-Einrichtung), 0142 (Rechte, kam mit dem Merge von `main` v2.0.2).
- `chore/freunde-befund` ist kein reiner Doku-Branch: er brachte B-85 (0148) und 0149.
- `ARCHITEKTUR.md` nennt jetzt die Fahrplan-Prüfung in `test-migrations.mjs` samt Grenze.
- Fehlerarchiv: zwei neue Zeilen (Rückweg 0133, Notiz zu 0148). B-85 vermerkt, dass HG 0148 am 27.12.2026 eingespielt hat.
- Zum Klicken: nichts Sichtbares, nur Dokumente. `check.mjs` grün (118 Testskripte).

Questions raised:
1. 0142 kam mit dem Merge `4681c8a` (`main` v2.0.2) nach `entwicklung`, liegt aber nicht in `13555e0` (`git ls-tree`: 0137–0141, 0143, 0144, nicht 0142). Woher die Datei stammt und warum sie auf `main` fehlt, habe ich nicht geklärt; die Zeile sagt „ungeklärt“. Der Lead sollte das streichen oder präzisieren.
2. Die Aufgabe nannte eine vorhandene Zeile zu `test-migrations.mjs` in `ARCHITEKTUR.md`; es gab keine. Ich habe eine neue angelegt.
3. Fahrplan-Abschnitt in `grosses-update.md` kennt 0142 als „bleibt drin“; die Zeile in `aenderungen.md` nennt sie „frei gegenüber dem Code“ (aus dem Kopf der Migration: „kommt mit dem großen Update, keine Eile“). Bitte beim Review der beiden Dateien abgleichen.
4. In `aenderungen.md` stehen ältere Zeilen mit Aussagen wie „noch nicht eingespielt“ (`feat/fortschritt`, `fix/fortschritt-anzeige`, `feat/belastung-reiter`); ich habe sie nicht geändert (Auftrag: nur Nummern). Für 0148 gilt dort nichts davon, für 0145–0147 ist der Stand der echten Datenbank laut HGs Abfrage vom 27.12. „fehlt“.

Blocked tool calls:
- `git branch -a --contains …` → Hook `git_lead_only` (Schreibverb „branch“) → nicht wiederholt, stattdessen `git log <merge>^1..<merge>^2`.

## Critical review — ath-4r3
Reviewing: diff 23f1240..0be5f60 at 0be5f60 (alter Stand 13555e0), depth standard, round 1
Verdict: concerns

Kurz: Die elf Rückweg-Dateien stellen den Stand von `main` her, und die Sperren zwischen ihnen halten. Belegt ist das durch einen Textvergleich, durch Storages Fingerabdruck (Regeln, Rümpfe, ACL, Spalten samt Standard und Folge, Schlüssel, Trigger, Indizes) und durch meine Gegenlesung. Der korrigierte Rückweg 0133 ist richtig. Schritt 1 und die Erwartungswerte passen zum Stand der echten Datenbank vom 27.12. (9 true, 12 false, nachgezählt). Die Lücken liegen woanders:
- **„Code zurück“ (2.7)** verspricht mit zwei Einschränkungen zu viel. Der alte Code verhält sich mit 0136 anders als auf `main` (F1). Mit GPS-Zeilen einer zweiten Einheit zeigt er still falsche Werte (F2).
- **Das Zurückholen der Zyklus-Freigaben** kann eine Freigabe wiederherstellen, die die Athletin selbst entzogen hat (F3).
- **Für „Schritt 3 klappt nicht“** fehlt ein Zweig (F4).
- **Abschnitt 4 der Prüfung** bleibt grün, wenn die Übersicht fehlt, weil die Rückweg-Tabelle ihre Zeilen mitliefert (F5, mutiert).

Findings:
  - docs/grosses-update.md:351-367 (2.7 Code zurück) und :129-135 (Fenster Schritt 2→3) — Problem: 2.7 sagt: „Die übrigen Migrationen bleiben drin. Der alte Code läuft mit ihnen, mit zwei Einschränkungen.“ Mit 0136 drin gelten aber deren Standardwerte AUS (`collect_acwr`, `show_acwr`, `acwr_player_entry`). Der alte Code verlässt sich an mehreren Stellen auf die Standardwerte von `main` (true, true, true: 0031/0040/0071, nachgelesen).
    (a) Neue Athleten setzen die Schalter nicht ausdrücklich. Betroffen sind `createPlayerAsAT` (13555e0 `src/app/hub/actions.ts:514-527`, nur `team_id, gender, birthdate`), der Kader-Import (`src/app/admin/players/import-actions.ts:170-186`) und die Auto-Anlage im Diagnostik-Import (`src/app/admin/progress/diagnostics-actions.ts:225-240`). Der Trigger `handle_new_user` (0140) setzt sie auch nicht. Nur `admin/players/actions.ts:146/149` setzt sie ausdrücklich. Folge: Neue Athleten bekommen `collect_acwr = false`, und der alte Code (`lib/trainingDay.ts:105`) fragt beim Abschluss keine Dauer und keine RPE ab. Das ist eine stille Lücke in der Belastung, die Familie „Leerwert als Messwert“.
    (b) Der alte Code schreibt Einstellungen per Upsert ohne `acwr_player_entry`: `wellness/actions.ts:31-35, 55-65, 83-92, 137-146` und `tracker/actions.ts:404, 464`. Für eine Mannschaft ohne Zeile legt das erste Speichern einer beliebigen Monitoring-Einstellung eine Zeile mit `acwr_player_entry = false` an. Die Selbsterfassung springt dann still von AN auf AUS. Damit stimmt der dritte Haken in 2.7 („alter Code: AN“) nur bis zum ersten Speichern.
    (c) Im Fenster zwischen Schritt 2 und 3 ist (a) folgenlos, weil der neue Code ohnehin AUS will. Der Kader-Import legt aber Mannschaften stillschweigend an (`import-actions.ts:84-99`, `getTeamId` fügt ein). Die Fensterregel „keine neue Mannschaft anlegen“ erkennt HG daran nicht.
    · Trigger: HG rollt den Code nach dem Update zurück, und ein Athletiktrainer legt danach Athleten an oder speichert eine Monitoring-Einstellung einer neuen Mannschaft. Oder im Fenster läuft ein Kader-Import mit einer neuen Mannschaft. · Fix: In 2.7 als zweiten Haken „Rückweg 0136 einspielen“ aufnehmen. Er verliert nichts (Datei und Tabelle 2.6 sagen das selbst) und stellt die drei Standardwerte von `main` her, das heilt (a) und (b). Den dritten Haken entsprechend umschreiben. In die Fensterregel 2.3 „kein Kader-Import“ aufnehmen, oder „keine neue Mannschaft, auch nicht über den Kader-Import“. · Owner: storage (Fahrplan) · Class: b — das große Update (ath-pz7.2) fährt nach diesem Fahrplan, und sein Rückfallweg ändert sonst still, wessen Belastung erfasst wird · In diff: yes

  - docs/grosses-update.md:359-365 (2.7, „mit zwei Einschränkungen“) — Problem: Nach dem Update schreibt der neue Code GPS-Zeilen mit `session_no = 2`. Der alte Code liest `load_entries` ohne `session_no` und legt je Tag einen Wert in eine Map: 13555e0 `src/lib/trackerLoad.ts`, `getParameterLoadMap`, `m.set(r.entry_date, …)`. Bei zwei Einheiten an einem Tag überschreibt die zweite Zeile die erste. Wochensummen, Matchload-Referenz und Korridor-Ampel rechnen dann still mit einer Einheit statt zwei, ohne Hinweis. Das ist falsch angezeigte Belastung, nicht nur ein gescheiterter Import. 2.7 nennt nur „GPS-Import und -Korrektur scheitern“. Den Rückweg 0152 sperrt genau dieser Fall (gewollt), dort ist er also kein Ausweg. · Trigger: Code zurück, nachdem eine zweite GPS-Datei für einen Tag importiert wurde (`rueckweg-vorher`: `gps_zeilen_zweite_einheit > 0`). · Fix: In 2.7 eine dritte Einschränkung: „Gibt es GPS-Zeilen einer zweiten Einheit (Abfrage `rueckweg-vorher`, Spalte `gps_zeilen_zweite_einheit`), zeigt der alte Code für diese Tage nur eine Einheit; Wochenwerte und Ampeln sind dort zu niedrig. HG entscheidet.“ Die Leser sind mechanisch zu suchen: `git grep 'from("load_entries")' 13555e0 -- src` ergibt 19 Stellen, ich habe nur `trackerLoad.ts` gelesen. · Owner: storage · Class: b — der Rückfallweg des großen Updates zeigt sonst falsche Belastungszahlen, ohne dass der Fahrplan es sagt · In diff: yes

  - docs/grosses-update.md:457-466 (Abfrage `0133-zurueckholen`) — Problem: Das Zurückholen setzt jede Freigabe wieder ein, die je mit `auto_revoke` protokolliert wurde. Ob die Athletin danach selbst entschieden hat, prüft es nicht. Das Protokoll kennt `grant`, `revoke` und `auto_revoke` (0133:94), und der Code schreibt jedes Entziehen hinein (13555e0 `src/app/training/zyklus/actions.ts:78`). Fall: 0133 entzieht beim Wechsel automatisch. Die Betreuerin kommt zurück, die Athletin gibt neu frei und entzieht später selbst (`revoke`). Nach Rückweg und Zurückholen steht die Freigabe wieder da. Ist die Betreuerin zuständig, zeigt `cycle_can_see` (0141:51-68) ihr die Zyklusdaten (Art. 9) wieder, gegen den zuletzt erklärten Willen der Athletin. Der Block ist vorbestehend, im Diff kam nur die Marke dazu. Er gehört aber zum Rückweg 0133, den der Brief nennt. · Trigger: Zwischen Schritt 4 und einem späteren Rückweg 0133 entzieht eine Athletin eine Freigabe selbst, die vorher automatisch entzogen und danach neu erteilt worden war. · Fix: nur zurückholen, was zuletzt automatisch entzogen wurde: `insert into public.cycle_access_grants (player_id, staff_id, category) select distinct l.player_id, l.staff_id, l.category from public.cycle_access_log l where l.action = 'auto_revoke' and not exists (select 1 from public.cycle_access_log s where s.player_id = l.player_id and s.staff_id = l.staff_id and s.category = l.category and s.created_at > l.created_at) on conflict (player_id, staff_id, category) do nothing;`. Dazu im Text ein Satz: Zurückgeholte Freigaben wirken wieder, sobald die Betreuerin die Mannschaft erneut betreut (Stand `main`). Belegen in einer zurückgerollten Transaktion mit den Fällen „nur auto_revoke“ (zurück) und „auto_revoke, grant, revoke“ (bleibt weg). · Owner: storage · Class: b — das große Update bringt 0133 samt diesem Rückweg; der Fehler öffnet Gesundheitsdaten gegen eine Einwilligung, erreichbar erst nach Schritt 4 · In diff: no (vorbestehender Block, Abschnitt im Brief)

  - docs/grosses-update.md:288-292 (2.4 Schritt 3) — Problem: Es fehlt der Zweig „Code geht nicht live“. Fälle sind ein Vercel-Build, der scheitert, ein Merge, der hängt, oder ein HG, der „Ready“ nicht bestätigen kann. Dann läuft der alte Code auf unbestimmte Zeit mit Schritt 2. GPS-Import und -Korrektur scheitern, und eine neue Mannschaft bekommt AUS statt AN. 2.3 regelt das Fenster nur als „eine Sitzung“, 2.7 nur „nach dem Update“. Für den Halt zwischen Schritt 2 und 3 steht nirgends, was gilt und wann es aufhört. · Trigger: Der Deploy scheitert nach Schritt 2. · Fix: In 2.4 ein Satz: „Geht der Code in dieser Sitzung nicht live: die Regeln aus 2.3 gelten weiter, bis er live ist; Meldung an mich. Muss GPS vorher wieder gehen: Rückweg 0152 (der alte Code läuft ja). Kein Rückweg der übrigen nötig.“ · Owner: storage · Class: b — ein fehlender Halt im Ablauf, den das große Update fährt · In diff: yes

  - scripts/test-migrations.mjs:207 — Problem: `zeilen` sammelt jede Tabellenzeile `| NNNN |` im ganzen Fahrplan. Die Rückweg-Tabelle in 2.6 (grosses-update.md:317-332) enthält alle 14 Nummern. Die Übersicht 2.1 kann also fehlen, und die Prüfung bleibt grün. Die Aussage im Fahrplan (:35-36, „steht … in der Übersicht unten“), der Kopf des Skripts und der Storage-Bericht („jede andere Migration hat eine Zeile in der Übersicht“) versprechen mehr. Storages Gegenprobe entfernte „0145-Zeilen“, also beide, und zeigte das deshalb nicht. Kleinere Lücken: Zwei Dateien mit derselben Nummer überdecken sich in `vorhanden` (Z. 181-183), die erste wird nie geprüft. Der Selbsttest prüft nur `n >= 1`, nicht welche Meldung kommt (`team:conventions` § C). · Trigger: Beim Zurücksetzen nach dem Update (Abschnitt 3) bleibt die Rückweg-Tabelle stehen, oder die Übersicht verliert eine Zeile. · Fix: Zeilen nur zwischen `### 2.1 Übersicht` und der nächsten `###`-Überschrift zählen. Selbsttestfall „Zeile nur in einer anderen Tabelle → rot“. Doppelte Nummern als eigener Fehler. Meldungstext im Selbsttest prüfen. · Owner: storage · Class: h — Stärke eines Riegels; die Abnahme („weder Marke noch Fahrplan → rot“) hält (M8 unten) · In diff: yes

  - docs/grosses-update.md:137-140, :305, :359-360 — Problem: Behauptungen, die die Probe nicht oder nur enger belegt.
    (a) „jede Seite lud ohne Datenbank- oder Seitenfehler“: Der Bericht des Leads nennt 5 Abbrüche im Schnelllauf (einzeln wiederholt in Ordnung), Seiten mit Kennung nur soweit verlinkt und Demodaten ohne Sätze. Der Fahrplan lässt diese Grenzen weg.
    (b) „Der alte Code läuft mit ihnen“ (2.7): Beobachtet ist nur der Stand nach Schritt 2. Mit 0153 und nach Rückweg 0133 lief die alte App nie.
    (c) „Jeder [Rückweg] läuft in einer Transaktion (alles oder nichts)“: Belegt ist das mit `psql -1 -v ON_ERROR_STOP=1`. Für den SQL-Editor ist es so ungeprüft wie in :49-52 gesagt. Der Rückweg 0133 im Fahrplan (:443-448) ist keine Datei, hat kein `begin/commit` und kein `lock_timeout`. Ein `drop trigger … on public.profiles` kann hinter Lesern warten und dabei alle Profil-Leser blockieren.
    · Trigger: HG liest die Sätze als geprüft. · Fix: (a) die Grenzen in einem Halbsatz; (b) „beobachtet am Stand nach Schritt 2“; (c) „mit psql geprobt, im Editor ungeprüft“; Rückweg 0133 in `begin; set local lock_timeout = '5s'; … commit;` fassen oder als Datei ablegen. · Owner: storage · Class: h — Wortlaut und Belegstärke, kein Ablauf bricht · In diff: yes

  - docs/grosses-update.md:487-489, :379-384, :624-632 — Problem: Stellen, die halb umgestellt sind.
    (a) Der Abschnitt 0153 sagt weiter, ob 0138 auf der echten Datenbank ist, sei „ungeprüft“. Schritt 1 vom 27.12. hat 0138 = true gezeigt.
    (b) Abschnitt „0133 Schritt A – Code live“ hat einen eigenen Haken, obwohl Schritt 3 (2.4) dasselbe ist. Wer von oben nach unten abhakt, trifft ihn ein zweites Mal und kann einen zweiten Deploy vermuten.
    (c) Nach Schritt 4 fehlt der Schlusscheck „Schritt 1 noch einmal, erwartet 21 true“. Die Abfrage kann das (Storage: 21/21 lokal).
    · Trigger: HG folgt dem Text am Tag. · Fix: (a) auf den Stand vom 27.12. ändern; (b) in Schritt A „= Schritt 3, schon erledigt“; (c) Haken in 2.5 oder Abschnitt 3. · Owner: storage · Class: h — Genauigkeit des Fahrplans · In diff: yes (a/b: vorbestehender Text, den die neue Schritt-1-Abfrage überholt hat)

  - docs/grosses-update.md:334-349 (`rueckweg-vorher`) — Problem: Die Verlustabfrage zählt nicht alles, was 2.6 als verloren nennt. Es fehlen die GPS-Einstellungen aus 0152 (`gps_referenz_ab`, `gps_min_minuten`, `gps_ersatz_referenz`, `gps_aufwaermen_zaehlen = false`) und `tracker_uploads.session_no`. Außerdem läuft sie nur auf dem vollen Stand. Hat HG einen Rückweg schon gefahren, scheitert sie an der ersten fehlenden Spalte. · Trigger: HG will vor dem zweiten Rückweg wissen, was der kostet. · Fix: die fehlenden Zähler ergänzen. Je Zähler mit `to_regclass`/`information_schema` absichern oder sagen: „nur vor dem ersten Rückweg“. · Owner: storage · Class: h — Hilfsabfrage · In diff: yes

  - supabase/rueckweg/0134…0152 (Kopfzeilen „SETZT VORAUS: Der alte Code läuft wieder“) — Problem: Diese Voraussetzung steht nur im Text. Keine Datei bricht ab, wenn der neue Code noch läuft, und es gibt auch kein Kennzeichen, an dem sie es sehen könnte. Läuft z. B. Rückweg 0135 bei laufendem neuem Code, verschwinden Absagen, und die Startseite bricht. Läuft Rückweg 0136, legen neue Mannschaften und Athleten mit AN an, gegen HGs Entscheidung vom 27.11. · Trigger: Ein Rückweg wird in falscher Reihenfolge zu 2.7 gefahren. · Fix: In 2.6 oben fett „Erst Code zurück (2.7), dann ein Rückweg; HG bestätigt, dass Vercel den alten Stand ausliefert“. Eine Sperre in SQL ist nicht möglich, ein Satz genügt. · Owner: storage · Class: h — Verfahren, nichts bricht ohne Fehlbedienung · In diff: yes

Class closed: n/a

Evidence:
- **Fahrplan** `docs/grosses-update.md` bei 0be5f60 ganz gelesen, als Ablauf von oben nach unten. Dazu der Diff 23f1240..0be5f60 aller 13 Dateien.
  - Schritt 1, nachgezählt: true = 0137–0141 (5) + 0143, 0144 (2) + 0148, 0150 = 9; false = 0133–0136 (4) + 0142 + 0145–0147 (3) + 0149 + 0151–0153 (3) = 12. Das passt zum Stand vom 27.12.
  - Schritt 2 hat 12 Haken (0134, 0135, 0136, 0142, 0145–0152).
  - Die Strukturabfrage hat 16 Zeilen, nachgezählt. Jede liefert auf jedem Teilstand eine Zeile (`to_regclass`, Unterabfrage → null → ok false).
  - Datenerwartungen gegen die Migrationen geprüft:
    - `rpe_sichtbar = 0`: 0151:41 setzt Standard true, und 0136 fügt vor 0151 ein;
    - `selbsterfassung_an = vorher + ohne_einstellungen`: 0136:46-49;
    - `gps_nicht_einheit_1 = 0`: 0152:67.
- **Rückwege, Text gegen Quelle:**
  - 0135 `match_days_select` wörtlich gleich 0103:47-53.
  - 0148 `profiles_select` wörtlich gleich 0043:58-64.
  - 0152 `athlet_gps_tag`: Rumpf gleich 0147:56-97, per Node verglichen: `true 1441 1441`.
  - Signaturen gleich den Migrationen: 0145 (uuid; uuid, uuid), 0146 (uuid, date, int), 0147 (uuid, date), 0151 (uuid, boolean, boolean).
  - 0136: Standardwerte auf `main` sind true/true/true (0031:13, 0040:10, 0071:12).
- **Sperren zwischen den Rückwegen:** `grep` über alle Migrationen nach den entfernten Spalten (`weight_left`, `athlete_gps_visible`, `rpe_verdeckt`, `training_absences`, Hersteller, Richtungswechsel, `gps_*`). Sie lesen nur 0145 (→ Sperre in 0134) und 0147/0152 (→ Sperre in 0147). `session_no` in 0146 ist `daily_loads.session_no` (0098), nicht `load_entries`. Weitere Sperren sind nicht nötig.
- **Storages Fingerabdruck** (`storage/probe.mjs:49-79`, gelesen): Er deckt Regeln (cmd, roles, qual, with_check), Funktionen (md5 Rumpf, definer, volatil, config, ACL, Ergebnis, Sprache), Tabellen-ACL und RLS-Schalter, Spalten (Folge, Typ, not null, Standard, ACL, Kommentar), Schlüssel, Trigger und Indizes ab.
  - Nicht abgedeckt sind Tabellen- und Funktionskommentare, Typen und Publikationen.
  - Die vier gemeldeten Unterschiede nach allen Rückwegen stehen im Fahrplan.
- **Rückweg 0133:** `cycle_can_see` ruft seit 0141:67 `cycle_staff_zustaendig`, das Streichen des `drop` ist also richtig. Die Prüfregel mit `auto_revoke` bleibt, sonst wären die Protokollzeilen ungültig. Die Akte (13555e0 `physio/akte/[playerId]/page.tsx`) prüft Sichtbarkeit über `buildAkte` mit Zeilenrechten. Zurückgeholte Freigaben öffnen also nichts über `main` hinaus, außer im Fall von F3.
- **Alter Code 13555e0** mechanisch durchsucht (Ergebnisse in F1, F2):
  - `git grep collect_acwr|show_acwr`, `createUser`, `from("monitoring_config")`, `from("load_entries")`, `cycle_access_grants`, `cycle_access_log`;
  - ganz gelesen: `import-actions.ts`, `hub/actions.ts`, `diagnostics-actions.ts`, `wellness/actions.ts`, `trackerLoad.ts`, `freigabeServer.ts`.
- **Mutation von Abschnitt 4**, nur Kopien des Fahrplans im Scratch: `mutation-fahrplan.mjs`, Läufe `node scripts/test-migrations.mjs` mit `FAHRPLAN=<kopie>`, nacheinander. Ergebnisse:
  - M0 heil: exit 0;
  - **M1** nur Zeile 0145 der Übersicht entfernt: **exit 0**;
  - **M2** ganze Übersicht 2.1 entfernt: **exit 0**;
  - M3 Haken 0145 in Schritt 2 entfernt: exit 1, „hat eine Zeile, aber keinen Schritt mit dem Dateinamen“;
  - M4 unlesbarer Teil in der Marke: exit 1, „ist weder eine Nummer noch ein Bereich“;
  - M5 Rückwärts-Bereich: exit 1, „laeuft rueckwaerts“;
  - M6 Zeile für 0199: exit 1, „Tabellenzeile 0199, die Migration gibt es nicht“;
  - M7 Marke umbrochen: exit 1 (0143/0144 „weder … noch“, fällt also sicher rot aus);
  - M8 Übersicht **und** 2.6 ohne 0145: exit 1, „steht weder in der Marke … noch im Fahrplan“.
  - Jeder Zweig von `pruefeFahrplan` kann also rot werden. Die Zeilenprüfung sieht aber nicht die Übersicht, sondern jede Tabelle (F5).
- `node scripts/check.mjs migrations` an 0be5f60: „GRUEN – tsc und 1 Testskripte (13.1 s)“.
- Projekt unberührt: `git rev-parse HEAD` = 0be5f6096e5b…; `git diff --exit-code --stat` ohne Ausgabe (exit 0); `git status --untracked-files=all --porcelain` ohne Ausgabe.

Not checked:
- Der SQL-Editor bei Fehler, mehreren Anweisungen und `begin/commit` (nicht erreichbar, steht im Fahrplan als ungeprüft).
- Die echte Datenbank, außer dem gemeldeten Ergebnis von Schritt 1.
- Ob jede Spalte einer 0136-Zeile dem entspricht, was der alte Code für „Zeile fehlt“ annimmt. Übernommen aus der Planprüfung (Runde 1, F4), nicht neu gelesen.
- Die übrigen 18 Leser von `load_entries` im alten Code (F2 nennt nur `trackerLoad.ts`).
- Die alte App mit 0153 und nach Rückweg 0133 (kann ich nicht starten).
- Abschnitt 0153 selbst und `0153_rueckweg.sql`: nicht in diesem Diff, nur die neuen Sätze dazu.
- `docs/aenderungen.md` (Docs-Durchgang folgt), Ladezeit und Statistik (kein Bezug).
- Abschnitt 1 „Vorher“ (vorbestehend, nennt `integration/2026-11-07`). Ob der Branch noch existiert, konnte ich nicht nachsehen (siehe unten).

Blocked tool calls: `git branch -a --list "*integration*"` (wollte prüfen, ob der in Abschnitt 1 genannte Branch existiert) → Hook `git_lead_only` (team-Plugin, „branch“ gilt als Schreibbefehl) → nicht wiederholt, nicht anders geprüft; der Punkt steht unter „Not checked“. Sonst keine.

Leftovers (im Scratch, von mir angelegt, nicht entfernt): `mutation-fahrplan.mjs` und die Kopien `fahrplan-M0.md` … `fahrplan-M8.md` in /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-4r3-crit/critical/. Im Worktree nichts.

## Storage report — ath-4r3 (Durchgang 2: Befunde F1–F9 aus critical Runde 1)

Did:
- Geändert: `docs/grosses-update.md`, `scripts/test-migrations.mjs`, `supabase/rueckweg/0136_rueckweg.sql` (nur Kopf). Neu: `supabase/rueckweg/0133_rueckweg.sql`. Keine Migration geändert.
- **F1** (0136 bei „Code zurück“): 2.7 hat jetzt drei nummerierte Schritte, direkt hintereinander, ohne neue Athleten oder Mannschaften dazwischen: 1. Rückweg 0133, 2. **Rückweg 0136** (stellt die Standardwerte von `main` her), 3. Code in Vercel zurück. Begründung im Haken: Der alte Code fragt neue Athleten sonst nicht nach Dauer und RPE, und das erste Speichern einer Monitoring-Einstellung stellt die Selbsterfassung still auf AUS. Der alte dritte Haken ist umgeschrieben: Kommt der neue Code später wieder, stehen Mannschaften, die der alte Code ohne Einstellungen angelegt hat, auf AUS; das gehört in den nächsten Fahrplan. Fensterregel 2.3: „keine neue Mannschaft – auch nicht über den Kader-Import (er legt eine unbekannte Mannschaft still an)“. Tabelle 2.6, Zeile 0136: „– (2.7, Schritt 2)“. Kopf von `0136_rueckweg.sql`: WANN = Schritt 2 von 2.7, mit den drei Anlegewegen.
- **F2** (zwei GPS-Einheiten mit altem Code): Alle Leser von `load_entries` bei 13555e0 mechanisch gesucht (Evidence). In 2.7 eine dritte Einschränkung, in Worten für HG: Team-Wochen und Kurzakte rechnen je Tag mit einer der beiden Einheiten (Wochenwerte zu niedrig, Ampeln können falsch stehen). Die GPS-Wochen zählen beide, nehmen an einem Spieltag aber jede Einheit als eigenes Spiel, und bei vielen Zeilen kann ein Wert doppelt oder gar nicht zählen. Die Rohdaten zeigen einen Wert, „Wert entfernen“ löscht beide. Das Umhängen einer Namenszuordnung kann beim Ziel die andere Einheit löschen. Rückweg 0152 hilft nicht, HG entscheidet. `rueckweg-vorher` hat die neue Spalte `gps_tage_zweite_einheit` (`count(distinct entry_date)`).
- **F3** (Zurückholen der Zyklus-Freigaben): Die Abfrage `0133-zurueckholen` holt eine Freigabe nur zurück, wenn ihr `auto_revoke` der **letzte** Protokolleintrag des Tripels ist: `not exists (… s.id <> l.id and s.created_at >= l.created_at)`. Ein Gleichstand der Zeit holt also nie zurück, auch nicht zwischen zwei `auto_revoke`. Im Text: Die Entscheidung der Spielerin bleibt. Eine zurückgeholte Freigabe wirkt nur, solange die Betreuerin die Mannschaft der Spielerin betreut (0141, `cycle_can_see` verlangt `cycle_staff_zustaendig`). 2.6, Zeile 0133 entsprechend ergänzt.
- **F4** (Code geht nicht live): 2.4 hat jetzt die zwei Haken aus dem alten Schritt A (Merge/Tag/Push, „Ready“ in Vercel) und den Satz: Geht der Code in dieser Sitzung nicht live, gelten die Regeln aus Schritt 2 weiter, Meldung an mich. Muss GPS vorher wieder gehen, dann Rückweg 0152. Die übrigen Migrationen bleiben drin, 0133 und 0153 warten.
- **F5** (Prüfung zählt jede Tabelle): `pruefeFahrplan` zählt Zeilen `| NNNN |` nur zwischen `### 2.1 Übersicht` und der nächsten Überschrift. Neue Fehler: Überschrift fehlt; Zeile doppelt in der Übersicht; zwei Dateien mit derselben Nummer. Die Meldungstexte sagen jetzt „Übersicht“ statt „Fahrplan“. Der Selbsttest hat 13 Fälle (vorher 8). Jeder kaputte Fall nennt die Meldung, die kommen muss, und wird geprüft mit `f.some(z => z.includes(meldung))`. Neu sind darunter „Zeile nur in einer anderen Tabelle“ (der Fall aus F5), „Übersicht ohne Überschrift“, beide Doppel-Fälle und „Zeile ohne Datei“. Der Kopfkommentar nennt den Anlass.
- **F6**:
  - (a) 2.3: Die Beobachtung nennt jetzt ihre Grenzen (5 Abbrüche im Schnelllauf, einzeln wiederholt in Ordnung; Seiten mit Kennung nur, soweit verlinkt; Demodaten ohne Sätze).
  - (b) 2.7: „Beobachtet ist der alte Code nur am Stand nach Schritt 2 (nicht mit 0153, nicht nach Rückweg 0133).“
  - (c) 2.6: „Jede Datei steht in `begin … commit` …; mit psql geprobt hieß das ‚alles oder nichts‘, im SQL-Editor ist das ungeprüft.“ Der Rückweg 0133 liegt jetzt als Datei vor: `supabase/rueckweg/0133_rueckweg.sql` mit `begin; set local lock_timeout = '5s'; … commit;`. Der Kopf nennt, was bleibt, die Sperre auf `profiles` und den Hinweis „im Editor ungeprüft“. Der Fahrplan verweist darauf (Übersicht, 2.6, 2.7, Abschnitt 0133). Der SQL-Block und die Marke `0133-rueckweg` sind entfernt.
- **F7**:
  - (a) Abschnitt 0153: 0138 „Schritt 1 zeigte sie am 27.12.2026 in der echten Datenbank auf true“ statt „ungeprüft“.
  - (b) „Schritt A – Code live“: nur noch „Das ist Schritt 3 (2.4), dort schon abgehakt. Kein zweiter Deploy.“ Die Haken stehen jetzt in 2.4.
  - (c) 2.5: Schlusshaken „Schritt 1 noch einmal. Erwartet: alle 21 auf true“.
  - Abschnitt 1: Der Haken `integration/2026-11-07` heißt jetzt „HG hat den Stand von `entwicklung` lokal getestet und freigegeben.“ (Notiz des Leads).
- **F8** (`rueckweg-vorher`): neu `mannschaften_gps_einstellungen` (`gps_referenz_ab`/`gps_min_minuten` gesetzt, `not gps_aufwaermen_zaehlen` oder `gps_ersatz_referenz`), `gps_tage_zweite_einheit` (F2); `uploads_mit_system` → `uploads_mit_system_oder_einheit` (`system` oder `session_no`). Satz statt Absicherung: Die Abfrage läuft nur, bis ein Rückweg eine ihrer Spalten entfernt hat (0133 und 0136 tun das nicht); also vorher einmal laufen lassen und notieren.
- **F9**: 2.6 beginnt fett mit „Erst Code zurück (2.7), dann ein Rückweg: HG bestätigt vorher, dass Vercel den alten Stand ausliefert.“ Ausnahmen: 0133/0136 gehören zu 2.7, 0148/0153 brauchen keinen bestimmten Code. Der alte Satz „setzen fast alle voraus …“ ist ersetzt.

Why:
- F1: Der Lead hat entschieden, dass 0136 Schritt 2 von 2.7 wird. Die drei Schritte direkt hintereinander begrenzen beide Fenster: neuer Code mit Standard AN (zwischen 2 und 3) und alter Code mit Standard AUS. Der neue Code verlässt sich ebenfalls auf die Standardwerte (`git grep` HEAD: `createPlayerAsAT` setzt `collect_acwr` nicht). Deshalb gilt auch dort: keine Anlage dazwischen.
- F3: `cycle_access_log.id` ist `gen_random_uuid()` (0086:36) und ordnet nichts. `created_at` hat den Standard `now()` (0086:41), also die Startzeit der Transaktion. Zeilen aus einer Transaktion haben deshalb dieselbe Zeit (Teil B, belegt). „Zuletzt“ lässt sich bei Gleichstand nicht entscheiden, also holt die Abfrage dann nichts zurück. Der alte Code schreibt Freigabe und Protokoll in zwei getrennten Anfragen (13555e0 `training/zyklus/actions.ts:56-90`). Ein Gleichstand entsteht daher nur, wenn mehrere Schreibvorgänge in einer Transaktion laufen; die Abfrage ist trotzdem darauf eingestellt.
- F5: So verlangt es die Fix-Zeile. Die Meldung wird geprüft, damit ein Rot aus dem falschen Zweig den Selbsttest nicht besteht (`team:conventions` § C).
- Kurz gehalten: Wo ein Befund einen Satz verlangte, habe ich den alten ersetzt (2.4, 2.6, Schritt A, Rückweg 0133). Länger geworden sind nur 2.7 (F1, F2) und die Abfrage.

Interface:
- Für HG, `docs/grosses-update.md`, Abfrage-Marken: `schritt-1`, `schritt-2-vorher`, `schritt-2-struktur`, `schritt-2-daten`, `rueckweg-vorher` (11 Spalten, neu: `mannschaften_gps_einstellungen`, `gps_tage_zweite_einheit`, `uploads_mit_system_oder_einheit`), `0133-b`, `0133-d`, `0133-zurueckholen` (neue Fassung), `0153-a1`…`a3`. **Entfallen:** `0133-rueckweg`; dafür gibt es jetzt die Datei.
- Rückweg-Dateien: neu `supabase/rueckweg/0133_rueckweg.sql`. Damit hat jede der 14 Migrationen eine Datei, außer 0142 („bleibt drin“).
- `scripts/test-migrations.mjs`: Eine Migration zählt nur mit einer Zeile in `### 2.1 Übersicht` als „im Fahrplan“. Diese Überschrift muss wörtlich stehen bleiben, auch beim Zurücksetzen nach dem Update (Abschnitt 3). Sonst wird die Prüfung rot mit „die Überschrift … fehlt“.
- Kein Schema geändert, keine Tabelle, Spalte, Funktion oder Regel.

Evidence (lokaler Stack 5532x, Container `supabase_db_athlenergy`, Endstand HEAD mit Demodaten. Jede Probe ist eine Transaktion mit `rollback`, die Rückweg-Dateien ohne ihre `begin`/`commit`-Zeilen, sonst wörtlich. Danach Schritt 1: 21/21 true, beide 0133-Trigger da, 0 Zeilen mit `session_no > 1`. Kein Reset.):
- **F2, Leser von `load_entries` bei 13555e0** (`git grep -n -E 'from\("load_entries"\)|"load_entries",' 13555e0 -- src`): 20 Aufrufstellen in 10 Dateien. Dazu die Funktionen in Migrationen bei 13555e0, die `load_entries` lesen: keine (`git grep -l load_entries 13555e0 -- supabase/migrations`: nur 0081, 0099, 0103, 0123, ohne Funktion, Trigger oder View). Ganz gelesen:
  - `lib/trackerLoad.ts:184-221` `getParameterLoadMap`: `m.set(r.entry_date, …)`, ohne Sortierung, also eine beliebige der beiden Einheiten. Aufrufer: `team-wochen/page.tsx:186` und `lib/briefing/load.ts:267`. Letzteres kommt über `admin/briefing-actions.ts` → `BriefingProvider` (nur `monitoring/uebersicht/page.tsx`), das ist die Kurzakte.
  - `lib/tracker/weekBoardServer.ts:332-395`: `selectInBetween` blättert seitenweise mit `.range` (`lib/supabase/selectIn.ts:232`). Sortiert wird nach `entry_date, player_id, parameter_key`, laut eigenem Kommentar „der eindeutige Schlüssel“; mit `session_no` ist das nicht mehr eindeutig.
  - `weekBoard.ts:240-293`: Die Wochensumme rechnet über alle Zeilen; `sessions = vals.length` zählt Zeilen; je Spielzeile ein `MatchValue`.
  - `baseline.ts:218-280`: Keine Zusammenfassung je Datum, also zählt jede Einheit als eigenes Spiel.
  - `tracker/daten/page.tsx:96-139`: `entry.values[r.parameter_key] = …`, je Tag ein Wert.
  - `daten-actions.ts:100-110`: Löschen ohne Einheit, trifft beide. `:123` Upsert scheitert (bekannt).
  - `zuordnung-actions.ts:65-95`: Der Konflikt wird über `date|key` gesucht, gelöscht wird beim Ziel in allen Einheiten.
  - Unberührt richtig, weil sie Tage oder Personen zählen oder auf alle Einheiten wirken: `headlineServer.ts:57`, `einrichtung/page.tsx:211/215`, `zuordnung/page.tsx:89`, `daten-actions.ts:46/81/150`, Upload-Historie `daten/page.tsx:194`, `team-wochen/page.tsx:140` (nur das letzte Datum).
  - Nicht in der App ausprobiert, nur gelesen.
- **F1** (gelesen, 13555e0): `collect_acwr|show_acwr|acwr_player_entry` gesetzt nur in `admin/players/actions.ts:146/149/257/260` und `wellness/actions.ts:113`. Upserts ohne `acwr_player_entry`: `wellness/actions.ts:32/56/84/138`, `tracker/actions.ts:404/464`. `trainingDay.ts:105` `?? true`. Kader-Import `import-actions.ts:86-102` legt Mannschaften an.
- **F3** (`zurueckholen-2.mjs` → `zurueckholen-2.txt`; Rückweg 0133 zweimal, dann die Abfrage wörtlich aus dem Fahrplan, zurückgerollt):
  - Rahmen der Datei: erste Anweisung `begin;`, letzte `commit;`: true. Nach dem Rückweg: Trigger + Aufräum-Funktion 0, `cycle_staff_zustaendig` 1.
  - Teil A, feste Zeiten, Kategorie `insights` (Soll → Ist):
    - 1 nur auto_revoke: zurück → true
    - 2 auto_revoke, grant, revoke: weg → false
    - 3 auto_revoke, grant, auto_revoke: zurück → true
    - 4 grant, auto_revoke: zurück → true
    - 5 auto_revoke, grant, Freigabe steht: 1 Zeile → 1 (kein Doppel)
    - 6 Gleichstand auto_revoke = revoke: weg → false
    - 7 Gleichstand auto_revoke = grant: weg → false
    - 8 auto_revoke, revoke, dann auto_revoke = grant gleichzeitig: weg → false
    - 9 Gleichstand zweier auto_revoke: weg → false
  - Teil B, eine Transaktion mit Standard `now()`: Zeiten gleich = true; auto_revoke + revoke → 0 Freigaben; nur auto_revoke → 1.
  - Teil C, ganzer Weg mit Trigger: 3 Freigaben (Betreuerin zuständig: true), alter Code speichert (delete/insert `staff_teams`) → 0. Eine Spielerin gibt danach selbst frei und entzieht wieder. Rückweg + Zurückholen → **2**; die selbst entzogene bleibt weg: true.
  - **Gegenprobe** mit der alten Fassung (`ALT=1` → `zurueckholen-2-alt.txt`): alle 9 Fälle true, B 1/1, C **3**, die selbst entzogene ist wieder da (false). Die Probe kann also rot werden.
  - Ergebnis: Mit der neuen Abfrage kommen 3 Fälle zurück (1, 3, 4), Fall 5 stand schon (Zahl im Fahrplan).
- **F5 / Mutationen** (`gegenprobe-2.mjs` → `gegenprobe-2.txt`, Kopien im Scratch, nacheinander):
  - Fahrplan gegen das echte Skript (`FAHRPLAN=<kopie>`):
    - M0 heil: exit 0
    - **M1** nur Zeile 0145 der Übersicht entfernt: **exit 1**, „0145_uebungshistorie.sql steht weder in der Marke „auf main“ noch in der Übersicht“
    - **M2** ganze Übersicht 2.1 entfernt: **exit 1**, „die Überschrift „### 2.1 Übersicht“ fehlt im Fahrplan“
    - M8 Übersicht und 2.6 ohne 0145: exit 1, dieselbe Meldung wie M1
  - Prüfung selbst mutiert (Kopie, `root` auf den Worktree):
    - K0 heil: exit 0
    - K1 alle Tabellen statt Übersicht (der alte Fehler): exit 1, rot u. a. „Selbsttest Fahrplan: Zeile nur in einer anderen Tabelle“ (Meldung kam nicht; stattdessen „Zeile 0003 steht doppelt“)
    - K2 ohne Prüfung doppelter Dateien: exit 1, „zwei Dateien mit derselben Nummer“
    - K3 ohne Prüfung doppelter Zeilen: exit 1, „Zeile doppelt in der Übersicht“
    - K4 falscher Meldungstext („im Fahrplan“): exit 1, „Zeile fehlt überall“ und „Zeile nur in einer anderen Tabelle“. Damit ist belegt, dass der Selbsttest den Text prüft, nicht nur das Rot.
    - K5 Ende der Übersicht offen: exit 1, drei Selbsttestfälle
  - `node scripts/test-migrations.mjs` am Worktree: „OK – 417 Pruefungen gruen (153 Migrationen)“.
- **F8** (`rueckweg-vorher-2.mjs` → `rueckweg-vorher-2.txt`, Abfrage wörtlich):
  - Am Stand: `0 | 0 | 1476 | 0 | 410 | 410 | 0 | 0 | 0 | 0 | 0`, exit 0.
  - Mit synthetischen Zeilen (zurückgerollt): 2 GPS-Zeilen Einheit 2 an einem Tag und 1 an einem zweiten Tag, `gps_min_minuten = 45` bei einer Mannschaft, 2 Uploads (einer ohne System und Einheit, einer mit Einheit 2). Ergebnis: `mannschaften_gps_einstellungen 1`, `gps_zeilen_zweite_einheit 3`, `gps_tage_zweite_einheit 2`, `uploads_mit_system_oder_einheit 1`, wie das Soll.
  - Nach Rückweg 0152: Abbruch „column "gps_referenz_ab" does not exist“, exit 3. Dazu passt der Satz im Fahrplan.
  - Nach Rückweg 0133 und 0136 (dabei 0136 eingespielt, zurückgerollt): läuft, exit 0. Dazu passt „0133 und 0136 tun das nicht“.
- **Prüfungen am Ende**:
  - `npx tsc --noEmit`: exit 0, keine Ausgabe.
  - `node scripts/check.mjs migrations`: „GRUEN – tsc und 1 Testskripte (2.9 s)“.
  - `node scripts/check.mjs`: „GRUEN – tsc und 118 Testskripte (160.9 s)“.
- **Nicht geprüft**:
  - die alte App mit zwei GPS-Einheiten (F2, nur gelesen);
  - der SQL-Editor mit `begin/commit` und `lock_timeout` (im Text als ungeprüft benannt);
  - die echte Datenbank;
  - `0133_rueckweg.sql` mit seinem eigenen `commit` (er hätte den lokalen Stack geändert; geprüft sind der Rahmen per Text und der Inhalt ohne Rahmen, zweimal).

Questions raised: none. Hinweis zum Lesen: Durch F5 gilt jetzt eine Regel für das Zurücksetzen nach dem Update (Abschnitt 3): Die Überschrift `### 2.1 Übersicht` muss stehen bleiben. Abschnitt 3 sagt das nicht ausdrücklich; die Prüfung meldet es aber mit Namen. Vorschlag für den Docs-Durchgang: `ARCHITEKTUR.md:544` sagt schon „in der Übersicht“ und stimmt jetzt; dort „doppelte Nummern sind ein Fehler“ ergänzen, wenn gewünscht.

Blockers: none

Blocked tool calls: none

Leftovers (von mir angelegt, im Scratch, nicht entfernt): `gegenprobe-2.mjs`, `gegenprobe-2.txt`, `fahrplan-2-M0.md`, `fahrplan-2-M1.md`, `fahrplan-2-M2.md`, `fahrplan-2-M8.md`, `test-migrations-K0_heil.mjs` … `test-migrations-K5_Ende_offen.mjs` (6 Dateien), `zurueckholen-2.mjs`, `zurueckholen-2.txt`, `zurueckholen-2-alt.txt`, `rueckweg-vorher-2.mjs`, `rueckweg-vorher-2.txt`, dieser Bericht. Im Worktree nur die vier genannten Dateien, uncommitted. Der lokale Stack steht unverändert am Endstand.

## Critical review — ath-4r3
Reviewing: diff f086032..3eaa881 at 3eaa881 (alter Stand 13555e0), depth standard, round 2
Verdict: concerns

Kurz: Sieben der neun Befunde aus Runde 1 sind geschlossen. Zwei sind nur halb geschlossen, und neben ihnen liegt je eine neue Lücke derselben Art:
- **F1:** Der Weg „Code zurück“ hält jetzt für Mannschaften, die der alte Code anlegt. Er hält aber nicht für Mannschaften, die der **neue** Code nach dem Update ohne Einstellungen angelegt hat. Für sie springt die Selbsterfassung mit Schritt 3 still von AUS auf AN, und das bleibt so (N1).
- **F4:** Wird im Halt-Zweig Rückweg 0152 gefahren, sagt der Fahrplan nicht, dass 0152 vor dem späteren Deploy wieder hinein muss (N2).

Was hält:
- Die Abfrage `0133-zurueckholen` holt keine Freigabe mehr zurück, die die Athletin selbst entzogen hat, solange ihr Entziehen protokolliert ist. Sie verpasst auch keine, die zurückgehört. Was sie nicht sagt: Eine zurückgeholte Freigabe ist für die Athletin in der alten App unsichtbar, und das Zurückholen hinterlässt keine Spur im Protokoll (h1).
- Abschnitt 4 der Prüfung fängt jetzt die fehlende Übersicht (M1, M2 erneut gelaufen: rot). Offen bleibt die Achse „Dateiname steht in einem Schritt“: Ein Dateiname irgendwo im Fließtext genügt (R1 mutiert: grün, h2).

Findings:
  - docs/grosses-update.md:370-409 (2.7 Code zurück) und :353-365 (`rueckweg-vorher`) — Problem: Der neue Code legt Mannschaften ohne `monitoring_config`-Zeile an. Das gilt für `createTeam` (3eaa881 `src/app/admin/teams/actions.ts:43-47`, nur `club_id, name, sport, sports`) und für den Kader-Import (`src/app/admin/players/import-actions.ts:90/100`). Laut Kopf von 0151:36-38 bekommen sie „erst beim ersten Speichern eine“ Zeile. Der neue Code liest „keine Zeile“ als AUS (`src/lib/training/belastung.ts:27-28`, `=== true`). Nach Schritt 3 liest der alte Code dieselbe Mannschaft als AN (13555e0 `cfg?.acwr_player_entry !== false` in `src/app/training/page.tsx:156`, `training/acwr/page.tsx:29`, `admin/monitoring/einstellungen/page.tsx:46`, `admin/monitoring/entry/page.tsx:128`). Die Folgen:
    - Die Athleten dieser Mannschaften werden mit dem Rückfall nach der RPE des Mannschaftstrainings gefragt. Der Athletiktrainer sieht den Schalter auf AN, ohne dass jemand ihn umgestellt hat.
    - Nach Rückweg 0136 legt das nächste Speichern einer Monitoring-Einstellung die Zeile mit Standard AN an. Damit bleibt AN auch dann, wenn der neue Code zurückkommt.
    - Der Fahrplan kennt genau diese Wirkung: :336, „0136 nie erneut einspielen … stellte bewusst ausgeschaltete Mannschaften auf AN“. Für „Code zurück“ nennt er nur die Gegenrichtung (:407-409).
    - Das ist der Fall „ändert still, wessen Belastung erfasst wird“, den der Brief ausschließt.
    · Trigger: Nach dem Update legt ein Admin eine Mannschaft an (oder ein Kader-Import legt eine an), niemand speichert für sie eine Monitoring-Einstellung, dann rollt HG den Code zurück. · Fix: In `rueckweg-vorher` eine Spalte `mannschaften_ohne_einstellungen` (dieselbe Unterabfrage wie in `schritt-2-vorher`, :151). In 2.7 Schritt 2, also vor dem Code, für diese Mannschaften den Stand des neuen Codes festschreiben, am einfachsten in `0136_rueckweg.sql` vor dem `commit`: `insert into public.monitoring_config (team_id, acwr_player_entry) select t.id, false from public.teams t where not exists (select 1 from public.monitoring_config c where c.team_id = t.id) on conflict (team_id) do nothing;` (`team_id` ist eindeutig, 0151:74 nutzt `on conflict (team_id)`). Kopf und Tabelle 2.6 dann „verliert nichts, schreibt AUS für Mannschaften ohne Zeile fest“. Belegen in einer zurückgerollten Transaktion: Mannschaft ohne Zeile → nach Rückweg 0136 eine Zeile mit `false`; eine bestehende Zeile bleibt unverändert. · Owner: storage · Class: b — der Rückfallweg des großen Updates (ath-pz7.2) schaltet sonst still die Selbsterfassung neuer Mannschaften ein, gegen HGs Entscheidung vom 27.11. · In diff: yes (2.7 und `0136_rueckweg.sql` sind Fix von F1)

  - docs/grosses-update.md:300-303 (2.4, Halt-Zweig aus F4) — Problem: Der Satz erlaubt „Muss GPS vorher wieder gehen: Rückweg 0152“, sagt aber nicht, dass 0152 vor dem späteren Schritt 3 wieder eingespielt werden muss. „Die übrigen Migrationen bleiben drin“ liest sich sogar so, als sei danach nichts mehr zu tun. 2.4 selbst prüft vor dem Deploy keine Struktur. Laut Kopf von 0152 (:31-34, von mir nicht nachgeprüft) bricht der neue Code auf einer Datenbank ohne 0152 Wochenübersicht, Team-Wochen und Briefing ab, und der Tracker sieht abgeschaltet aus. Das Letzte ist still. Der Schlusscheck (2.5, „alle 21 true“) käme erst nach Schritt 4, also nachdem der neue Code schon lief. · Trigger: Der Deploy scheitert, HG fährt im Halt Rückweg 0152, Tage später geht der Code live. · Fix: In den Halt-Satz: „Dann vor Schritt 3 `supabase/migrations/0152_gps_einheiten.sql` noch einmal einspielen und `schritt-2-struktur` laufen lassen (erwartet: alles ok).“ Storage probt, dass 0152 nach ihrem Rückweg sauber erneut läuft. Das habe ich nicht geprüft. · Owner: storage · Class: b — ein Halt im Ablauf des großen Updates, an dessen Ende sonst der neue Code ohne seine Migration live geht · In diff: yes

  - docs/grosses-update.md:486-503 (Zurückholen der Zyklus-Freigaben) — Problem: Die Abfrage ist richtig (Evidence). Der Text verschweigt aber zwei Dinge, die HG für „nur wenn gewollt“ braucht:
    (a) Der alte Code zeigt der Athletin nur Freigaben an zuständigen Betreuern. 13555e0 `src/app/training/zyklus/page.tsx` übergibt `CycleAccessManager` nur `getEligibleCycleStaff(profile.team_id)`, und die Komponente listet nur `staff.map(...)` (`CycleAccessManager.tsx:109`). Eine zurückgeholte Freigabe an eine Betreuerin, die die Mannschaft nicht mehr betreut, sieht die Athletin also nicht und kann sie nicht zurücknehmen. Wird die Betreuerin wieder zuständig, wirkt die Freigabe ohne neue Entscheidung der Athletin. Das ist der Zustand von `main` vor 0133 (B-02), keine Verschlechterung gegenüber `main`. Es ist aber genau das, was HGs „Lösung B: löschen, nicht ruhen lassen“ beenden sollte.
    (b) Das Zurückholen schreibt nichts ins Protokoll. Der letzte Eintrag des Tripels bleibt `auto_revoke`, während die Freigabe wieder steht. Ein `grant` darf es nicht schreiben, das wäre eine erfundene Handlung der Athletin. Eine eigene Aktion gibt die Prüfregel nicht her.
    · Trigger: HG holt nach einem Rückweg 0133 die Freigaben zurück. · Fix: Zwei Sätze im Text: „Freigaben an jemanden, der die Mannschaft nicht mehr betreut, sieht die Spielerin in der alten App nicht; sie wirken wieder, sobald er sie erneut betreut.“ und „Das Protokoll vermerkt das Zurückholen nicht; Datum und Zahl hier notieren.“ Dazu die Zahl der zurückgeholten Freigaben an nicht Zuständige: `select count(*) from public.cycle_access_grants g where not public.cycle_staff_zustaendig(g.staff_id, g.player_id);`. · Owner: storage · Class: h — Wortlaut für eine Entscheidung, die HG ohnehin trifft; der Zustand danach ist der von `main` · In diff: yes (Text neu in Durchgang 2)

  - scripts/test-migrations.mjs:246 — Problem: „hat eine Zeile, aber keinen Schritt“ prüft `text.includes("supabase/migrations/<datei>")` im ganzen Fahrplan, nicht in einem Schritt. Beim heutigen Text steht der Dateiname von 0153 zweimal (:539 Fließtext in 0153-A, :615 Haken in 0153-B). Mutiert (R1): Dateiname aus dem Haken 0153-B entfernt → **exit 0**, „OK – 417 Pruefungen gruen“. Erst ohne beide Nennungen (R2) kommt exit 1 mit der erwarteten Meldung. Kopf (:168) und Meldungstext versprechen „Schritt“. · Trigger: Beim Überarbeiten verliert ein Haken seinen Dateinamen, und dieselbe Datei wird anderswo im Text erwähnt. · Fix: Nur Nennungen in einem Haken zählen, also in einer Zeile ab `- [ ]` bis zur nächsten Leerzeile oder zum nächsten Haken. Selbsttestfall „Dateiname nur im Fließtext → rot“ mit Meldungsprüfung wie bei den übrigen Fällen. · Owner: storage · Class: h — Stärke eines Riegels; der Fall aus Runde 1 (F5) ist geschlossen · In diff: yes (Abschnitt 4, Zeile vorbestehend)

  - docs/grosses-update.md:300-303 (Halt-Zweig) — Problem: Ein Halt kann Tage dauern. In dieser Zeit legt der alte Code neue Athleten mit den Standardwerten von 0136 an (`collect_acwr = false`; `createPlayerAsAT` 13555e0 `hub/actions.ts:514-527` setzt ihn nicht, Runde 1 F1a). Der alte Code fragt sie dann beim Abschluss nicht nach Dauer und RPE. Auf lange Sicht ist das gewollt, denn der neue Code will AUS. Für die Zeit des Halts weicht es aber von dem ab, was der alte Code sonst tut, und der Satz nennt es nicht. · Trigger: Halt nach Schritt 2, ein Athletiktrainer legt Athleten an. · Fix: Halbsatz im Halt-Satz: „Neue Athleten werden bis dahin nicht nach Dauer und RPE gefragt (Standard aus 0136).“ · Owner: storage · Class: h — Wortlaut; das Verhalten entspricht dem Ziel des Updates · In diff: yes

Class closed: Abschnitt 4 (`pruefeFahrplan`): **nein**. Geschlossen ist die Achse aus Runde 1 „nur die Übersicht zählt“: M1, M2 heute rot, dazu Storages K1–K5. Ebenso die Achse „Meldung statt nur Rot“ im Selbsttest. Offen sind:
- (1) „Dateiname in einem Schritt“: mutiert grün (R1), h2.
- (2) „Marke gegen Wirklichkeit“: bewusst offen, im Kopf :179-182 benannt, ohne Git nicht schließbar.
- Nicht mutiert, also ungeprüft: eine zweite Überschrift `### 2.1 Übersicht` (`findIndex` nimmt die erste). Fällt sie vor die echte, wird die Prüfung rot, also in die sichere Richtung.

Evidence:
- **Runde-1-Befunde, einzeln** (Diff f086032..3eaa881 ganz gelesen, dazu die betroffenen Stellen bei 3eaa881):
  - **F1 geschlossen** für die Fälle aus Runde 1: 2.7 Schritte 1–3 in dieser Reihenfolge, Fensterregel 2.3 nennt den Kader-Import, `0136_rueckweg.sql` (gelesen) setzt die drei Standardwerte auf true, in `begin … commit` mit `lock_timeout`. Daneben neu: N1.
  - **F2 geschlossen:** dritte Einschränkung in 2.7, Spalte `gps_tage_zweite_einheit` in `rueckweg-vorher`. Storages Leserliste habe ich nicht gegen die 20 Aufrufstellen nachgelesen.
  - **F3 geschlossen** (siehe unten), mit h1.
  - **F4 halb:** Haken und Halt-Satz da. Daneben N2 und h3.
  - **F5 geschlossen:** `node scripts/test-migrations.mjs` mit `FAHRPLAN=` auf meine Kopien aus Runde 1. `fahrplan-M1.md` → exit 1, „0145_uebungshistorie.sql steht weder in der Marke „auf main“ noch in der Übersicht“. `fahrplan-M2.md` → exit 1, „die Überschrift „### 2.1 Übersicht“ fehlt im Fahrplan“.
  - **F6 geschlossen:** (a) :139-143 nennt die Grenzen. (b) 2.7 „Beobachtet ist der alte Code nur am Stand nach Schritt 2“. (c) Jede der 14 Rückweg-Dateien hat genau zwei Zeilen `begin;`/`commit;` (`grep -c`: je 2). `0133_rueckweg.sql` gelesen: nur `drop trigger if exists` ×2 und `drop function if exists cycle_freigaben_aufraeumen()`, `lock_timeout` 5 s, keine Zeile von `cycle_access_grants` berührt. Schritt 1 von 2.7 verliert also keine Freigabe.
  - **F7 geschlossen:** (a) :528-530, (b) Schritt A → Verweis, (c) :311.
  - **F8 geschlossen:** Die drei neuen Zähler passen zu den Spalten aus 0152. `gps_aufwaermen_zaehlen` und `gps_ersatz_referenz` sind `not null` (0152:118-119), `not …` zählt also richtig. `tracker_uploads.session_no` ist nullable (0152:87), `is not null` stimmt.
  - **F9 geschlossen:** 2.6 beginnt fett mit „Erst Code zurück (2.7), dann ein Rückweg“.
- **„Code zurück“ Schritt für Schritt:**
  - Schritt 1 (Rückweg 0133, neuer Code läuft noch): Der neue Code schreibt `staff_teams` als Differenz, ohne Trigger bleibt eine Freigabe ruhend stehen (0141 `cycle_can_see` verlangt Zuständigkeit). Nichts geht verloren.
  - Schritt 2 (Rückweg 0136, neuer Code läuft noch): Neue Athleten bekämen AN. Das deckt „dazwischen niemand Athleten oder Mannschaften anlegen“. Monitoring-Speichern für eine Mannschaft mit Zeile ändert nichts, eine ohne Zeile ist für den alten Code ohnehin AN.
  - Schritt 3 (alter Code): Athleten des neuen Codes haben `collect_acwr = false` ausdrücklich gespeichert (not null), der alte Code liest das gleich. Mannschaften ohne Zeile: N1.
  - GPS mit zwei Einheiten ist jetzt in 2.7 benannt.
- **Neuer Code, Mannschaften ohne Zeile:** `git grep` bei 3eaa881 nach Schreibern von `monitoring_config` und `teams`. Gelesen: `admin/teams/actions.ts` ganz, `lib/training/belastung.ts` ganz, 0151 ganz, 0136 ganz. `git grep -i "insert into public.monitoring_config\|on public.teams" 3eaa881 -- supabase/migrations`: nur 0136:46 und 0151:74, kein Trigger auf `teams`. Leser des alten Codes: `git grep acwr_player_entry 13555e0 -- src` (9 Treffer, die vier Leser oben alle `!== false`).
- **`0133-zurueckholen`, Fall für Fall** gegen die Schreiber des Protokolls. `git grep cycle_access_grants|cycle_access_log` bei 3eaa881 über `src`, `scripts`, Migrationen:
  - Freigaben löscht nur `setCycleAccess` (protokolliert `revoke` nur, wenn wirklich gelöscht, `training/zyklus/actions.ts:66-95`) und der Trigger aus 0133 (protokolliert `auto_revoke` in derselben Anweisung).
  - Kontolöschung kaskadiert Freigaben und Protokoll zugleich (0086:15-16, :37-38). Es bleibt also kein `auto_revoke` zurück, das auf ein gelöschtes Profil zeigt, und kein Fremdschlüssel-Fehler beim Zurückholen.
  - Selbst entzogen, protokolliert: bleibt weg (Fall 2).
  - Selbst neu erteilt und wieder automatisch entzogen: kommt zurück (Fall 3).
  - Selbst neu erteilt, steht: kein Doppel (Fall 5).
  - Gleichstand: kommt nie zurück. Ein Gleichstand ist nur innerhalb einer Transaktion möglich. Freigabe und Protokoll schreibt der Code in getrennten Anfragen, der Trigger je Anweisung höchstens einmal je Tripel.
  - Einzige Lücke, die ich sehe: Scheitern bei „neu erteilen“ **und** bei „selbst entziehen“ jeweils nur die Protokollzeilen (zwei unabhängige Fehler von `mussKlappen` nach geglücktem Schreiben), holt die Abfrage die Freigabe zurück. Nicht als Befund geführt.
  - Storages Probe gelesen: `zurueckholen-2.mjs` holt die Abfrage über die Marke aus dem Fahrplan (`abfrageAusFahrplan("0133-zurueckholen")`, :30), nicht abgetippt. `zurueckholen-2.txt`: A1–A9 wie Soll, B 0/1, C 2, „die selbst entzogene ist weg | true“, exit 0.
- **Mutationen von Abschnitt 4**, nur Kopien im Scratch (`mutation-r2.mjs` erzeugt `fahrplan-R0.md`, `-R1.md`, `-R2.md`; Läufe nacheinander, je `FAHRPLAN=<kopie> node scripts/test-migrations.mjs`):
  - R0 heil (2 Nennungen 0153): exit 0, „OK – 417 Pruefungen gruen (153 Migrationen)“.
  - **R1** Dateiname nur aus Haken 0153-B entfernt (1 Nennung bleibt im Fließtext): **exit 0**, „OK – 417 Pruefungen gruen“.
  - R2 beide Nennungen entfernt: exit 1, „0153_leserechte_messwerte.sql hat eine Zeile, aber keinen Schritt mit dem Dateinamen …“.
- Projekt unberührt:
  - `git rev-parse HEAD` = 3eaa881514823074454cf8414c342b970b319fda;
  - `git diff --exit-code --stat`: ohne Ausgabe, exit 0;
  - `git status --untracked-files=all --porcelain`: ohne Ausgabe.

Not checked:
- Ob 0152 nach ihrem Rückweg sauber erneut läuft (N2). Ebenso die Aussage im Kopf von 0152, dass der neue Code ohne 0152 abbricht oder den Tracker als abgeschaltet zeigt; übernommen, nicht nachgelesen.
- Storages Leserliste zu F2 (20 Aufrufstellen), nicht gegengelesen.
- `docs/aenderungen.md`, `ARCHITEKTUR.md` und die Docs-Änderungen (anderer Durchgang).
- Der SQL-Editor, die echte Datenbank und die alte App mit einem der neuen Stände. Ich starte die App nicht und schreibe nicht in die lokale Datenbank.
- Der Scratch-Ordner `alt/` von Storage (laut Brief nicht geöffnet).
- Ladezeit und Statistik (kein Bezug).

Blocked tool calls: none

Leftovers (von mir angelegt, im Scratch, nicht entfernt): `mutation-r2.mjs`, `fahrplan-R0.md`, `fahrplan-R1.md`, `fahrplan-R2.md`, dieser Bericht, alle in /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-4r3-crit/critical/. Im Worktree nichts.

## Storage report — ath-4r3 (Durchgang 3: Befunde N1, N2, h1–h3 aus critical Runde 2)

Did:
- Geändert: `supabase/rueckweg/0136_rueckweg.sql`, `docs/grosses-update.md`, `scripts/test-migrations.mjs`. Keine Migration geändert. Uncommitted im Worktree, Basis 3eaa881.
- **N1** (Mannschaften des neuen Codes ohne Zeile):
  - `0136_rueckweg.sql`: vor dem `commit` steht jetzt `insert into public.monitoring_config (team_id, acwr_player_entry) select t.id, false from public.teams t where not exists (…) on conflict (team_id) do nothing;`, also der Wortlaut aus der Fix-Zeile. Der Kopf nennt das jetzt im Titel und in einem neuen Absatz „MANNSCHAFTEN OHNE ZEILE“ mit Anlass. Den alten Satz „fuer ihn aendert dieser Rueckweg nichts“ habe ich gestrichen, er stimmt nicht mehr. „Darf zweimal laufen“ ist jetzt begründet.
  - `rueckweg-vorher`: Die erste Spalte heißt jetzt `mannschaften_ohne_einstellungen`. Die Unterabfrage ist dieselbe wie in `schritt-2-vorher`. Die Abfrage hat damit 12 Spalten.
  - 2.6, Zeile 0136: „nichts; schreibt für Mannschaften ohne Einstellungen AUS fest. …“
  - 2.7, Schritt 2: zwei Sätze dazu. Er schreibt für die Mannschaften, die der neue Code ohne Einstellungen angelegt hat, „Selbsterfassung AUS“ fest. Der neue Code zeigt sie so; der alte zeigte sie sonst still als AN. Der letzte Haken von 2.7 bleibt (Mannschaften, die der alte Code anlegt).
- **N2 + h3** (Halt-Satz in 2.4): Er hat jetzt zwei Ergänzungen.
  - Neu: „Neue Athleten werden bis dahin nicht nach Dauer und RPE gefragt (Standard aus 0136).“
  - Nach „Rückweg 0152“ neu: „Dann vor Schritt 3 `supabase/migrations/0152_gps_einheiten.sql` noch einmal einspielen und `schritt-2-struktur` laufen lassen (erwartet: alle 16 Zeilen true).“
- **h1** (Zurückholen der Zyklus-Freigaben):
  - Die beiden Sätze aus der Fix-Zeile stehen wörtlich im Text vor der Abfrage.
  - Neue Zählung mit der Marke `0133-zaehlen`, ändert nichts. Sie läuft vor und nach dem Zurückholen und hat zwei Spalten: `freigaben` (alle Freigaben) und `an_nicht_zustaendige`. Die zweite Spalte ist die Abfrage aus der Fix-Zeile, als `filter`.
  - In Worten für HG: Der Unterschied von vorher zu nachher ist, was zurückkam, und wie viel davon an nicht Zuständige ging.
  - Abweichung von der Fix-Zeile: Ich habe eine zweite Spalte und zwei Läufe statt eines Laufs nach dem Zurückholen gewählt. Grund: Die Abfrage aus der Fix-Zeile zählt **alle** Freigaben an nicht Zuständige, also auch solche, die seit Rückweg 0133 ruhen. Erst der Unterschied ergibt die Zahl der zurückgeholten. Außerdem zeigt der SQL-Editor die Zahl der eingefügten Zeilen vermutlich nicht an (ungeprüft); `freigaben` liefert die Zahl für „Datum und Zahl hier notieren“.
- **h2** (`pruefeFahrplan`): Ein Dateiname zählt nur noch, wenn er in einem Haken steht. Ein Haken ist eine Zeile ab `- [ ]` (auch `[x]`) mit ihren Fortsetzungszeilen, bis zur nächsten Leerzeile, Überschrift oder zum nächsten Haken.
  - Meldung: „… hat eine Zeile, aber keinen Schritt (Haken „- [ ]“) mit dem Dateinamen …“. Der Kopf beschreibt die Regel und nennt den Anlass (R1).
  - Selbsttest: Die heile Fassung trägt ihre Dateinamen jetzt in Haken. Neu sind zwei Fälle:
    - „Dateiname nur im Fließtext“ → rot, mit Meldungsprüfung;
    - „Dateiname in der Fortsetzungszeile des Hakens“ → grün. Dieser Fall sichert die heile Seite, damit die Prüfung nicht zu eng wird.
  - Jetzt 419 Prüfungen (vorher 417).

Why:
- N1: Die Entscheidung des Leads. Der Einschub steht vor dem `commit` und setzt `false` ausdrücklich, also unabhängig vom Standardwert, den dieselbe Datei gerade auf true stellt. Er trifft nur Mannschaften ohne Zeile. Zu Schritt 2 von 2.7 sind das die Mannschaften, die der neue Code angelegt hat: Alle älteren hat 0136 mit einer Zeile versehen, und Anlegen zwischen Schritt 2 und 3 verbietet die Fensterregel. Für sie ist AUS der Stand, den HG bis dahin gesehen hat.
- h1: Siehe oben. Die eine Spalte aus der Fix-Zeile hätte eine Zahl gezeigt, die mehr enthält als das Zurückgeholte.
- h2: Die Fix-Zeile verlangt, dass nur Nennungen im Haken zählen. Fortsetzungszeilen zählen mit, weil ein Dateiname dort umbrechen kann. Der grüne Fall dazu prüft das.

Interface:
- Für HG, `docs/grosses-update.md`:
  - `rueckweg-vorher` hat jetzt 12 Spalten; neu ist die erste, `mannschaften_ohne_einstellungen`.
  - Neue Marke `0133-zaehlen`. Die übrigen Marken sind unverändert.
- `supabase/rueckweg/0136_rueckweg.sql` schreibt jetzt Daten: für jede Mannschaft ohne `monitoring_config`-Zeile eine Zeile mit `acwr_player_entry = false`. Die übrigen Spalten nehmen ihren Standard, darunter `rpe_verdeckt = true`.
- `scripts/test-migrations.mjs`: Eine Migration mit Zeile in der Übersicht braucht ihren Dateinamen `supabase/migrations/<datei>` in einem Haken `- [ ]`. Im heutigen Fahrplan erfüllen das alle 14.
- Kein Schema geändert, keine Tabelle, Spalte, Funktion oder Regel.

Evidence (lokaler Stack 5532x, Container `supabase_db_athlenergy`, Stand HEAD mit Demodaten). Jede Probe ist eine Transaktion mit `rollback`. Rückweg-Dateien und 0152 sind wörtlich übernommen, nur ohne ihre Zeilen `begin;`/`commit;`; die Abfragen kommen wörtlich aus dem Fahrplan, über ihre Marken. Skript `probe-3.mjs`, Ausgaben `probe-3-*.txt` im Scratch.
- **N1** (`probe-3-n1.txt`):
  - Rahmen der Datei: erste Anweisung `begin;`, letzte `commit;`: true.
  - Ausgangslage: Ich habe zwei Mannschaften angelegt, wie `createTeam` es tut: `club_id, name, sport, sports`, keine Zeile. Von den bestehenden Zeilen steht eine auf AN, vier auf AUS (`1/4`).
  - `rueckweg-vorher` vorher: `mannschaften_ohne_einstellungen` = **2**.
  - Lauf 1:
    - neue Mannschaften mit Zeile `false`: **2**;
    - bestehende Zeilen verändert: **0** (Vergleich `to_jsonb` der ganzen Zeile);
    - bestehende Zeilen weg: 0;
    - Zeilen gesamt = vorher + neue: true;
    - Standardwerte: `acwr_player_entry=true, collect_acwr=true, show_acwr=true`;
    - `rueckweg-vorher` danach: `mannschaften_ohne_einstellungen` = 0.
  - Lauf 2: Zeilen verändert, neu oder weg: **0**. Exit 0.
  - Gegenprobe mit der Fassung von 3eaa881 ohne Einschub (`RW0136_ALT=1` → `probe-3-n1-alt.txt`): neue Mannschaften mit Zeile `false` **0**, Zeilen gesamt = vorher + neue **false**. Die Probe kann also rot werden.
- **N2** (`probe-3-n2.txt`), der Halt-Zweig nachgespielt:
  - Vorher: `schritt-2-struktur` 16 von 16 true, 3328 GPS-Zeilen.
  - Nach Rückweg 0152: 13 von 16. Auf false stehen „0152 neue Spalten“, „0152 GPS-Schluessel“ und „0152 athlet_gps_tag liefert die Einheit“. Die Prüfabfrage merkt den Rückweg also. `schritt-2-vorher`: `gps_schluessel` 1, `gps_alter_schluessel_name_stimmt` 1; der alte Schlüssel ist unter seinem Namen zurück.
  - Im Halt importiert der alte Code GPS (nachgestellt): Upsert mit `on conflict (player_id, entry_date, parameter_key)`, zweimal je 3 Zeilen. Ergebnis: +3 Zeilen.
  - 0152 erneut, wörtlich: ohne Fehler. `schritt-2-struktur` danach: **16 von 16 true**. `schritt-2-daten`: `gps_zeilen` 3331, `gps_nicht_einheit_1` **0**.
  - Alle 3328 alten Zeilen stehen mit unverändertem Wert und `session_no = 1` da: true. Gesamt = vorher + 3: true. Exit 0.
  - Verloren gehen wie in 2.6 angegeben die GPS-Einstellungen und System/Einheit je Upload; in den Demodaten waren alle 0.
- **h1** (`probe-3-h1.txt`), Ablauf: `0133-zaehlen`, Rückweg 0133, dann drei synthetische `auto_revoke` (zwei Paare zuständig, eines nicht), `0133-zaehlen`, `0133-zurueckholen`, `0133-zaehlen`.
  - Vorher: `7 | 0`; Demodaten ohne `auto_revoke`.
  - Nach dem Zurückholen: `10 | 1`. Das Soll war +3 und +1, die Zählung zeigt den Unterschied also richtig. Exit 0.
- **h2** (`gegenprobe-3.mjs` → `gegenprobe-3.txt`; Kopien im Scratch, nacheinander):
  - R0, Fahrplan heil: exit 0, „OK – 419 Pruefungen gruen“.
  - **R1** auf dem neuen Fahrplan (Dateiname nur aus dem Haken 0153-B entfernt, Fließtext :565 bleibt): **exit 1**, „0153_leserechte_messwerte.sql hat eine Zeile, aber keinen Schritt (Haken „- [ ]“) …“.
  - **R1 des Critical** (`ath-4r3-crit/critical/fahrplan-R1.md`, Fahrplan von 3eaa881): **exit 1**, dieselbe Meldung. Vorher war das exit 0.
  - Prüfung selbst mutiert (Kopie, `root` auf den Worktree):
    - K0 heil: exit 0;
    - **K1** alte Prüfung („irgendwo im Text“): exit 1, rot ist genau „Selbsttest Fahrplan: Dateiname nur im Fließtext“ (Meldungen: keine; erwartet „0004_d.sql hat eine Zeile, aber keinen Schritt“);
    - **K2** zu eng (nur die erste Zeile des Hakens): exit 1, rot ist genau „Selbsttest Fahrplan: Dateiname in der Fortsetzungszeile des Hakens“.
- **`rueckweg-vorher` und `0133-zaehlen` am Stand** (`probe-3-vorher.txt`):
  - `rueckweg-vorher` am Stand: `0 | 0 | 0 | 1476 | 0 | 410 | 410 | 0 | 0 | 0 | 0 | 0`, exit 0.
  - Nach Rückweg 0133 und 0136: dieselben Zahlen, exit 0.
  - `0133-zaehlen`: `7 | 0`, exit 0.
- Stack danach unverändert: 5 Mannschaften, 5 Einstellungszeilen, 0 Probe-Mannschaften, Standard `acwr_player_entry` false, beide 0133-Trigger da, GPS-Schlüssel `load_entries_tag_einheit_kennzahl`. Kein Reset.
- **Prüfungen am Ende**:
  - `npx tsc --noEmit`: exit 0, keine Ausgabe;
  - `node scripts/check.mjs migrations`: „GRUEN – tsc und 1 Testskripte (3.0 s)“;
  - `node scripts/check.mjs`: „GRUEN – tsc und 118 Testskripte (161.7 s)“.
- **Nicht geprüft**:
  - `0136_rueckweg.sql` mit seinem eigenen `commit` (er hätte den Stack geändert); geprüft sind der Rahmen per Text und der Inhalt ohne Rahmen, zweimal;
  - der SQL-Editor;
  - die echte Datenbank;
  - ob der SQL-Editor bei einem `insert` die Zahl der Zeilen zeigt;
  - die Mannschaftsanlage durch den echten Code: Die Zeile ist in SQL nachgestellt, nach der Spaltenliste von `createTeam` aus der Fundstelle des Critical, die ich nicht selbst gelesen habe.

Questions raised: none

Blockers: none

Blocked tool calls: none

Leftovers (von mir angelegt, im Scratch, nicht entfernt):
- Skripte und Kopien: `probe-3.mjs`, `gegenprobe-3.mjs`, `0136_rueckweg-alt.sql`, `fahrplan-3-R0.md`, `fahrplan-3-R1.md`, `test-migrations-3-K0_heil.mjs`, `test-migrations-3-K1_irgendwo.mjs`, `test-migrations-3-K2_nur_erste_Zeile.mjs`.
- Ausgaben: `probe-3-n1.txt`, `probe-3-n1-alt.txt`, `probe-3-n2.txt`, `probe-3-h1.txt`, `probe-3-vorher.txt`, `gegenprobe-3.txt`, dieser Bericht.
- Im Worktree nur die drei genannten Dateien, uncommitted.
