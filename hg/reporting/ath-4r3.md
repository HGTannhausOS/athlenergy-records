# ath-4r3 — Bericht

Plan: `hg/implementation_plan/ath-4r3.md` · Branch: `task/ath-4r3-update-fahrplan`

### Dispatched
- Critical: Plan Runde 1 an 23f1240 · dispatch ctx_d7332bc9edf1 · worktree ath-4r3-plan → concerns, 13 Befunde, alle eingearbeitet
- Storage: Durchgang 1 (Fahrplan, Probe, Prüfung) · dispatch ctx_fe40d5c15899 → fertig, Probe grün

### Cross-agent adjustments
- 27.12.2026, HG, echte Datenbank: 0148 fehlte (`freunde_lesen_profil` = true), Zählung 4 Freundschaften, 1 über Vereine, 0 mit Verletzungsstatus. HG hat 0148 eingespielt, danach `false`. Für den Fahrplan: 0148 ist schon da, die Unterlagen („HG 09.12. ‚jetzt'“) waren falsch.

- 27.12.2026, Lead, Zwischenstand nach Schritt 2: alte App (13555e0, gebaut) gegen den lokalen Stack, sechs Rollen, 202 Seitenaufrufe, alle Seiten laden (5 Abbrüche im Schnelllauf, einzeln wiederholt in Ordnung), kein Seiten- oder Datenbankfehler. Ein Satz als Athlet gespeichert und in der Datenbank gefunden. Grenzen: Die Demodaten enthalten keine Sätze, die Fortschrittsseiten liefen also ohne; Seiten mit Kennung in der Adresse nur, soweit von der Startseite verlinkt; GPS-Import und -Korrektur nicht ausprobiert. Storage legt für den Rest synthetische Sätze an.

- 27.12.2026, HG, echte Datenbank, Abfrage aus Schritt 1: `true` bei 0137–0141, 0143, 0144, 0148, 0150; `false` bei 0133–0136, 0142, 0145–0147, 0149, 0151–0153. Damit ist belegt, dass alle Migrationen von `main` da sind (plan review F1). 0150 war nicht erwartet, ist ungefährlich (nur leere Spalten, wiederholbar). An Storage weitergegeben.

### Blocked tool calls
- Lead: Auftrag für Storage per Bash geschrieben, die Geheimnis-Sperre las eine Befehlsbeschreibung darin als Befehl → abgelehnt; Text nennt den Befehl nicht mehr, sondern verweist auf die Projektregeln.
- Critical (Plan): `git grep` über Demo-Skripte bei 13555e0, die Ausgabe enthielt ein Demo-Passwort; nicht wiederholt, nicht zitiert.

### Findings routed
- ath-4jr (a, S): 0148 fehlte in der echten Datenbank → am selben Tag von HG behoben, geschlossen.

### Review
Plan Runde 1: **concerns**, 1 bedingt a (0148 in der echten Datenbank, Frage an HG), 8 b, 4 h.

### CI

### Documentation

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
