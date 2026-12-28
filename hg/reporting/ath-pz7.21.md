# Report — ath-pz7.21

Plan: `hg/implementation_plan/ath-pz7.21.md` · Branch: `task/ath-pz7.21-tracker-umhaengen` (ab b6546b7)

### Dispatched
- Planprüfung (critical, b6546b7): concerns, eingearbeitet

### Cross-agent adjustments

### Specialist reports

#### Backend 1

## Backend report — ath-pz7.21
Did:
- **Neue Regel `src/lib/tracker/umhaengen.ts`** (Plan Backend 3): `verteileUmhaengen({ quelle, ziel })` gibt je Gruppe (Quell-Athlet, Tag, Einheit) `behalten` / `neu` / `doppelt` mit Zielnummer zurück, oder `{ ok: false, tage }`, wenn ein Tag über 9 Einheiten käme (`MAX_EINHEIT = 9`, Check 0152). `schreibaufrufe(gruppen)` bündelt ganze Gruppen zu höchstens 150 Kennungen (`BUENDEL`) je Aufruf, je Aufruf eine Zielnummer; eine Gruppe über 150 bekommt einen eigenen Aufruf. „Gleich“ ruft `lib/import/abgleich.gleichGespeichert` (`gps.<key>`); die alte dritte Toleranz in der Aktion ist weg.
- **`src/app/admin/monitoring/tracker/zuordnung-actions.ts` neu geschrieben** (Plan Backend 1, 2, 4):
  - Rechte: `darfSchreiben(teamId)` in `setNameMapping` **und** `forgetNameMapping` statt `requireManagerWrite`. Das Ziel muss zum **aktiven** Kader der Mannschaft gehören (`role = player`, `team_id`, `active`, wie `import-actions.ts:66–73`).
  - Quelle aus dem Zustand: alle `load_entries` mit `csv_name = key` bei Spielern dieser Mannschaft (auch inaktive), außer dem Ziel. Gelesen über `selectIn`, sortiert nach `id`. Das gilt auch, wenn die Karte schon aufs Ziel zeigt. Das Ziel an diesen Tagen ebenfalls über `selectIn`. „Überspringen“ (`playerId` null) hängt nichts um.
  - Reihenfolge: zuerst alles lesen und prüfen (ein Lesefehler oder eine Ablehnung ändert nichts), dann umhängen und löschen, die **Zuordnung zuletzt**. Alles läuft über `guard` aus `lib/actionGuard`: `s.lies`, `s.liesAlle`, `s.muss`, `s.geloescht(…, erwartet)`.
  - Jedes Umhängen liest `error` und prüft die Zahl geänderter Zeilen (`.select("id")`). Weniger als verlangt gilt als Teilerfolg, nie als Erfolg.
  - Die Meldung nach einem Abbruch nennt den Stand in Zahlen („Teilweise gespeichert: 1208 von 1211 Werten umgehängt …“ bzw. „Ergebnis unbekannt …“). Sie endet mit „Mit demselben Athleten erneut speichern hängt den Rest um und speichert die Zuordnung.“
  - Der Schlüssel des Namens kommt aus `lib/import/zuordnung.merkSchluessel` statt einer eigenen `trim().toLowerCase()`.
- **Neues Testskript `scripts/test-tracker-umhaengen.mjs`** (Plan Backend 5), 209 Prüfungen:
  - Teil A: die Regel rein (A1–A21: beide Fälle aus Befund 2, doppelt mit Gleitkomma-Rauschen, Kennzahl fehlt, zwei Quell-Athleten gleich bzw. verschieden, kleinste freie Nummer, 10. Einheit abgelehnt, genau 9 angenommen, mehrere Tage, Reihenfolge der Eingabe egal, Bündel ≤ 150, ganze Gruppen, gleiche Zielnummer, Gruppe über 150).
  - Selbsttest der Attrappe (M1–M6): Schlüssel → 23505 ohne Änderung, Einheit 10 → 23514, ohne `range` höchstens 1 000 Zeilen, 416 hinter dem Ende, Zählabfrage.
  - Teil B: die echte Aktion gegen diese Attrappe. Fixture: 1 200 Werte von A an 150 Tagen, dazu die Sonderfälle; insgesamt 1 211 Quellwerte, 3 davon doppelt. Referenzlauf mit allen Kriterien des Plans am Endstand (B1–B12). **Abbruchschleife über jede der 8 Schreibstellen, je als Fehler und als „ausgeführt, Antwort verloren“**: Meldung, Zuordnung bis zuletzt alt, zweiter Lauf → derselbe Endstand wie ohne Abbruch (B13). Außerdem: Karte zeigt schon aufs Ziel (B14), Abbruch und dann anderer Athlet (B15), Überspringen (B16–B18), Lesefehler (B19–B20), 10. Einheit (B21–B23), Rechte (B24–B29) und Zeilenrechte, die beim Umhängen Zeilen still auslassen (B30–B31).
  - Teil C, Gegenproben aus dem echten Text, jede mit der Prüfung, die rot werden muss: alte Leseform → B2; alte Reihenfolge (Zuordnung zuerst) → B13 „Zuordnung bis zuletzt alt“; `setNameMapping` ohne `darfSchreiben` → B24; `forgetNameMapping` ohne → B28; ohne Kaderprüfung → B26; Zahl geänderter Zeilen ungeprüft → B30; alte Verteilung (behaltene Nummern nicht belegt) → A1 und, unter der echten Aktion, B1.
  - Mit `AKTION=<datei>` läuft Teil B gegen eine andere Fassung der Aktion; das dient nur dem Rot-Nachweis.

Why:
- **Die Verteilung folgt `waehleEinheit` beim „belegt“, ruft es aber nicht selbst.** `waehleEinheit` belegt eine Einheit auch bei teilweiser Übereinstimmung (für den Import richtig, dort entscheidet die Person) und vergleicht gegen die am besten passende Einheit. Hier muss ein zweiter Lauf nach einem Abbruch denselben Endstand bringen, und der sieht schon umgehängte Gruppen als Teil des Ziels. Ein Vergleich gegen jede Einheit des Tages fände zwei gleiche Quell-Gruppen, die im ersten Lauf beide geblieben wären, im zweiten plötzlich doppelt. Konvergent sind nur „doppelt nur unter derselben Nummer“ (Halter: Einheit des Ziels, sonst die erste behaltene Quell-Gruppe) und „neue Nummer = kleinste freie“. „max+1“ (wie der Import) hinge an der Reihenfolge der Schreibaufrufe. Begründung im Kopf von `umhaengen.ts`, geprüft durch B13.
- **Gruppen je Quell-Athlet.** Bei mehreren Quell-Athleten (heute erreichbar über das Importformular, Planprüfung Weg 3) können zwei Gruppen auf dieselbe Nummer zielen. Ist es dieselbe Messung, fällt die zweite als doppelt weg (A6, B2 Tag 04.12.). Sonst hätte das Ziel die Distanz des Tages doppelt.
- Ganze Gruppen je Aufruf, weil ein Aufruf ein Statement ist: Eine halbe Gruppe beim Ziel bekäme im zweiten Lauf eine eigene Nummer.
- Inaktive als Ziel lehne ich ab (wie Import und Auswahlliste); als Quelle zählen sie (Plan, HG Gate A).

Evidence:
- **Rot am alten Stand**, erster Lauf (Testfassung vor dem Attrappen-Selbsttest, Aktion und Regel von HEAD b6546b7): „73 von 125 Pruefungen fehlgeschlagen“ (`rot-heute.txt` im Scratch). Teil A war rot, weil `lib/tracker/umhaengen.ts` fehlte.
- **Endgültige Testfassung gegen die alte Aktion** (`git show HEAD:…` → `zuordnung-actions-alt.ts`, `AKTION=…`, TZ=UTC): „78 von 159 Pruefungen fehlgeschlagen“ (`rot-alte-aktion.txt`). Rot waren unter anderem:
  - B1 (Referenz scheitert, Schlüssel bei Tag X);
  - B2 („erwartet 0 erhalten 1187“ Werte beim alten Athleten; „erwartet 1208 erhalten 24“ beim Ziel);
  - B3–B7, B9, B10 („erwartet tracker_name_map erhalten load_entries“);
  - B13 an jeder Abbruchstelle (Meldung, Zuordnung „erwartet p-a erhalten p-b“, zweiter Lauf);
  - B14 („erwartet 0 erhalten 1209“), B15 („erwartet 0 erhalten 1211“), B19/B20, B22/B23;
  - B24–B28 („nichts geaendert“ rot, B27/B28 auch „abgelehnt“), B31.
  - Grün blieben am alten Stand B8, B11, B12, B16–B18, B21, B29, B30. B30 blieb grün, weil die alte Aktion vorher schon an Tag X scheitert. Die Gegenproben greifen am alten Text nicht; sie gehören zum neuen.
- **Grün am neuen Stand:** `TZ=UTC node scripts/test-tracker-umhaengen.mjs` → „209 Pruefungen ok (Tracker umhaengen; 243 gewollte Abbrueche protokolliert)“; `TZ=Europe/Berlin` → dieselbe Zeile.
- `node scripts/check.mjs -q`, erster Lauf: ROT, 2 von 127. `test-actionguard.mjs` meldete „zuordnung-actions.ts:163: weder eindeutig .in( noch .eq(“ (Löschkette in einer Variable statt im `geloescht`-Aufruf). `test-schreibpruefung.mjs` meldete „zuordnung-actions.ts:166 setNameMapping – gebunden, error nie gelesen“ (der Fehler wurde erst im Helfer gelesen). Behoben ohne Ausnahme: Kette direkt in `s.geloescht(…)`, `if (antwort.error) s.muss(…)` sichtbar in der Aktion. Danach einzeln: `test-actionguard.mjs` „OK – 99 Pruefungen gruen“, `test-schreibpruefung.mjs` „OK – 49 Pruefungen gruen (…; 48 Aktionsdateien, 0 Ausnahmen)“, das neue Skript in beiden Zeitzonen 209 ok.
- `node scripts/check.mjs -q`, zweiter Lauf am Endstand: „GRUEN – tsc und 126 Testskripte (1210.4 s)“.
- `scripts/stack-env.sh npx next build` am Endstand, danach: „✓ Compiled successfully“, „✓ Generating static pages (71/71)“, `/admin/monitoring/tracker/zuordnung` gebaut. Die einzige Warnung kommt aus `src/lib/supabase/middleware.ts` (Edge Runtime, `process.version`) und war schon vorher da. Ausgabe: `next-build.txt` im Scratch.
- Leser und Aufrufer (grep über `src`, `scripts`, `ARCHITEKTUR.md`): `setNameMapping` und `forgetNameMapping` ruft nur `src/components/monitoring/tracker/NameMappingTable.tsx`. `MapResult` ist unverändert. `lib/import/zuordnung.ts:29` verweist im Kommentar auf `setNameMapping` und stimmt weiter (gleicher Schlüssel).
- Nicht gelaufen: keine lokale Datenbank (Brief), kein Device, keine Ladezeit. Die Aktion ist nur gegen die Attrappe geprüft, nicht gegen echte RLS.

Questions raised:
- Gesundheitsdaten: keine. `load_entries` sind GPS-Trainingswerte. Das Server-Protokoll bekommt weiter nur Vorgang und Code (`guard`).
- **Für den Frontend-Durchgang, außerhalb meiner Pfade:** `NameMappingTable.tsx:59` bricht ab, wenn die gewählte Person der gespeicherten entspricht (`if (target === r.playerId) return;`). Nach einem Abbruch geht der zweite Versuch, weil die Zuordnung zuletzt geschrieben wird und noch alt ist. Für Weg 3 der Planprüfung (Karte zeigt schon aufs Ziel, Werte liegen noch beim alten) kann die Oberfläche die Aktion aber nicht auslösen. Die Aktion kann es (B14). Außerdem sagt der Bestätigungstext dort (Z. 68): „Hat der Zielathlet an denselben Tagen schon Werte desselben Parameters, werden diese ersetzt.“ Das stimmt seit 0152 nicht mehr: beim Ziel wird nichts ersetzt. Beides ist sichtbar, also Sache des Leads (Plan: „sonst keine sichtbare Änderung“).
- Grenze, nicht in der Meldung genannt (Plan „Bewusst nicht Teil“): Wer die Mannschaft gewechselt hat, behält seine Werte. Ein Parameter mit dem Schlüssel `spiel` oder `dauer` würde über `gleichGespeichert` auf ganze Zahlen gerundet verglichen (`stellenVon("gps.spiel")`). Vermutung, ich kann sie nicht prüfen, dass es solche `parameter_key` nicht gibt. Diese Abfrage bestätigt oder widerlegt sie: `select parameter_key, count(*) from public.load_entries where parameter_key in ('spiel','dauer') group by 1;`
- Für docs (`ARCHITEKTUR.md`, Plan „Documentation“), vorgeschlagene Zeile: „Werte eines Tracker-Namens zu einem anderen Athleten umhängen: welche Gruppe (Athlet, Tag, Einheit) behält ihre Einheit, welche ist doppelt, welche bekommt welche neue (kleinste freie, höchstens 9), in welchen Schreibaufrufen? | `lib/tracker/umhaengen` — `verteileUmhaengen`, `schreibaufrufe` (gleich über `abgleich.gleichGespeichert`); Aktion `zuordnung-actions.setNameMapping` (Quelle aus dem Zustand über `selectIn`, Zuordnung zuletzt). Test `test-tracker-umhaengen.mjs`.“

Blockers: none

Blocked tool calls: none. Kein Aufruf wurde verweigert. Hinweis: Der erste Lauf von `check.mjs -q` überschritt die 600-s-Grenze des Werkzeugs und lief im Hintergrund zu Ende (ROT, siehe oben); der zweite lief gleich im Hintergrund. Liegen geblieben im Worktree: nur die drei Dateien dieser Aufgabe und das von `next build` erzeugte `.next`. Vom Test angelegte Kopien der Aktionsdatei liegen in `os.tmpdir()/tracker-umhaengen-*`, wie bei `test-einheit-datum.mjs`.

#### Frontend 1

## Frontend report — ath-pz7.21 (Durchgang 1, nach Backend 1)

Did:
- `src/app/admin/monitoring/tracker/zuordnung/page.tsx`: Die Zählung je Namen läuft jetzt über `selectIn` (Spalten `csv_name, player_id`, Schlüssel `["id"]`, Spalte `player_id`) statt über ein rohes `.in()` ohne Blättern. Scheitert das Lesen (selectIn wirft) oder die Kaderabfrage, ist die Zahl `null` ("unbekannt"), nicht 0. Dazu ein Hinweis oberhalb der Tabelle, der das sagt.
- Gleiche Seite: Der Kader wird jetzt einmal komplett gelesen (auch inaktive, Spalte `active` dazu). Die Auswahl zeigt weiter nur aktive (`roster` = gefiltert). Es bleibt bei zwei Runden (Promise.all, dann Zählung); keine zusätzliche Abfrage hintereinander, die Kaderabfrage ist dieselbe Anzahl wie vorher (eine).
- `src/components/monitoring/tracker/NameMappingTable.tsx`: `MappingRow.values` und `playerCount` sind `number | null`. Spalte "Werte" zeigt bei `null` "unbekannt"; das Abzeichen "n Athleten" erscheint nur bei bekannter Zahl > 1.
- Bestätigungstext nach Entscheidung des Leads: Mit Zielathlet steht "N bereits importierte Werte werden auf den neuen Athleten umgehängt." (bei unbekannter Zahl: "Wie viele … ließ sich nicht zählen. Sie werden … umgehängt.") und als letzter Satz "Werte, die der Zielathlet schon hat, bleiben. Doppelte entfallen, abweichende werden eine eigene Einheit am selben Tag." Bei "überspringen" nur: "Bereits importierte Werte bleiben, wo sie sind. Beim Import wird der Name nicht mehr übernommen." (`setNameMapping` mit `playerId` null hängt nichts um, gelesen in `zuordnung-actions.ts`). Der frühe Rücksprung bei gleicher Wahl bleibt. Gefragt wird bei `values !== 0` (also auch bei unbekannter Zahl).

Why:
- Plan "### Frontend": Zählung über `selectIn`, ab 1 000 Zeilen war sie still zu klein. Satz 2: Lesefehler darf nicht wie 0 aussehen.
- Kader inklusive inaktiver (Abweichung von "sonst keine sichtbare Änderung", bitte prüfen): Die Aktion hängt seit Backend 1 Werte aus dem ganzen Kader um, auch inaktiver Athleten. Zählte die Seite nur aktive, nennte die Bestätigung eine zu kleine Zahl, und die "n Athleten"-Markierung fehlte genau dort, wo Werte bei einem inaktiven Athleten liegen. Zurücknehmen wäre ein Filter `.eq("active", true)` in der Kaderabfrage plus Auswahl aus `kader`.

Evidence:
- `npx tsc --noEmit`: ohne Ausgabe, Exit 0.
- `node scripts/check.mjs tracker` (Filter, nicht die ganze Suite; ich wollte die Testskripte, die diese Dateien berühren, und der Filter hat auch `tsc` noch einmal laufen lassen): "GRUEN – tsc und 9 Testskripte (49.7 s)". Darunter `test-tracker-headline.mjs` und `test-tracker-umhaengen.mjs`, die beide die Seite nennen; kein Testskript kompiliert JSX, also prüft nichts davon die neue Anzeige.
- Nicht gelaufen: `next build`, `check.mjs` ganz, `scripts/ladezeit/zaehle.mjs` (nicht meine Prüfung). Budget der Seite: 5 Runden / 6 Abfragen / 4 ohne Riegel; die Seite hat danach eine Abfrage ohne Riegel weniger (die Zählung), Runden unverändert. Das ist aus dem Quelltext gelesen, nicht gemessen.
- Nicht angesehen: Ich habe die Seite nicht im Browser geöffnet (Auftrag: Lead sieht sie einmal an). Der "Zählung fehlt"-Zweig ist nie ausgeführt worden, nur typgeprüft.

Questions raised: none

Blockers: none

Offene Beobachtungen für den Lead (nicht gebaut):
1. Die Seite kann den Fall nicht beheben, den Plan Punkt (1) nennt (Zuordnung stimmt schon, Werte liegen noch beim alten Athleten): `change()` kehrt bei gleicher Wahl zurück (so entschieden), das `<select>` löst bei gleicher Option kein `onChange` aus. Die Aktion könnte es, aber die Seite hat keinen Weg dorthin. Ein Knopf "Werte nachziehen" an Zeilen mit `playerCount > 1` wäre der Weg; Befund-Bead oder Auftrag, nicht von mir gebaut. Der Tooltip der "n Athleten"-Markierung sagt noch "ohne die alten Werte umzuhängen" und verspricht keine Lösung, ist also nicht falsch.
2. Die Bestätigung nennt `r.values` (alle Werte dieses Namens in der Mannschaft). Liegen davon schon welche beim Zielathleten, steht die Zahl zu hoch ("umgehängt" wird nur, was nicht schon beim Ziel liegt). Zu beheben wäre es mit der Zahl je Athlet; nicht Teil des Auftrags.
3. Auch ein Lesefehler bei `tracker_name_map` (`mapRes.error`) sieht noch wie "Noch keine Zuordnung gespeichert" aus; bestand vorher schon, nicht angefasst.
4. Die Fußzeile unter der Tabelle ("wandern … auf den neuen Athleten mit") sagt nichts zum Überspringen; nicht angefasst.

Blocked tool calls: none

### Review

#### Critical 1 (7464299)

## Critical review — ath-pz7.21
Reviewing: diff `b6546b7...7464299` an 7464299, depth standard, round 1
Verdict: concerns

Findings:
  - `src/lib/tracker/umhaengen.ts:116-131` (Regel 1–2) — Problem: „doppelt“ wird nur gegen den Halter **derselben Nummer** geprüft. Dieselbe Messung unter einer anderen Einheitsnummer wandert als eigene Einheit zum Ziel und steht dort zweimal am selben Tag; die Tageslast ist verdoppelt, ohne Meldung (die Erfolgsmeldung nennt nur „n Tage bekamen eine weitere Einheit“). · Trigger: der Weg, für den „doppelt“ gebaut ist (Datei nach der Korrektur erneut eingespielt), zusammen mit einer zweiten Einheit an diesem Tag. Gerechnet mit `probe-doppelt.mjs` gegen die echte Regel: (P1) A hatte eine eigene Einheit 1, der falsch zugeordnete Name liegt bei A als Einheit 2, das erneute Einspielen legte ihn bei B als 1 ab → `A|2>behalten:2`: B hat dieselbe Messung als 1 und 2. (P2) B hat vormittags eine eigene 1, die erneut eingespielte Nachmittagsdatei liegt bei B als 2 und bei A als 1 → `A|1>neu:3`: B hat den Nachmittag als 2 und 3. Die Begründung im Kopf (Z. 27–38: nur „gleiche Nummer“ führe im zweiten Lauf zum selben Stand) trifft nicht zu. Gerechnet mit `probe-konvergenz.mjs`, 20 000 Zufallsfälle, Abbruch vor jedem Schreibaufruf, dann ein zweiter Lauf: (a) heutige Regel: 0 von 40 010 abweichend; (b) Variante „symmetrisch gleich (gleiche Kennzahlen, gleiche Werte) zu irgendeiner schon gehaltenen Einheit des Tages“: 0 von 41 304 abweichend; (c) Kombination „heutige Teilmengen-Regel gegen denselben Halter ODER symmetrisch gleich zu irgendeiner Einheit“: 0 von 40 232 abweichend. Eine neue Doppelmessung beim Ziel ließen im Referenzlauf (a) in 9 243 der 20 000 Fälle zurück, (b) und (c) in 0. Die 9 243 sagen nichts über die Häufigkeit in echten Daten: Die Fälle haben absichtlich nur zwei Werte je Kennzahl. Der Simulator kann rot werden: Die alte Verteilung (ohne „behalten belegt“) gibt 1 809 abweichende Endstände und 7 519 Schlüsselfehler, eine asymmetrische Teilmengen-Variante 1 045 abweichende. · Fix: Regel 2 um „oder symmetrisch gleich zu einer schon gehaltenen Einheit des Tages (Ziel oder vorher behaltene/neue Gruppe)“ erweitern (Kombination (c), sie behält A3), dazu ein Test für P1 und P2 in Teil A und ein Fall in der B13-Schleife. Gleichheit über `gleichGespeichert` (der Simulator rechnet exakt gleich, nicht mit Toleranz). Die Begründung im Dateikopf berichtigen. Ob solche Paare in HGs Daten liegen, ist eine Vermutung, ich kann sie nicht prüfen. Diese Abfrage bestätigt oder widerlegt sie: `select count(*) from public.load_entries e1 join public.load_entries e2 on e2.csv_name = e1.csv_name and e2.entry_date = e1.entry_date and e2.parameter_key = e1.parameter_key and e2.value = e1.value and e2.player_id <> e1.player_id and e2.session_no <> e1.session_no where e1.csv_name is not null;` · Owner: backend · Class: a — ein Athletiktrainer, der nach einer Korrektur erneut einspielt und dann umhängt, sieht an solchen Tagen beim Ziel die doppelte GPS-Last (falsche Daten angezeigt). · In diff: yes
  - `src/components/monitoring/tracker/NameMappingTable.tsx:60` — Problem: Der heute erreichbare Fehler (1) aus dem Plan ist für die Person **nicht** behoben. Zeigt die Zuordnung schon auf das Ziel (das Importformular hat sie umgestellt, die Werte liegen noch beim alten Athleten), kehrt `change()` bei gleicher Wahl zurück, und das `<select>` löst für die gleiche Option kein `onChange` aus. Die Aktion könnte es (B14), die Seite erreicht sie nicht. Derselbe Rücksprung macht auch den Satz `ERNEUT` („Mit demselben Athleten erneut speichern …“, `zuordnung-actions.ts:48`) unmöglich, wenn die Antwort des letzten Schritts (Zuordnung) verloren ging; die Zuordnung steht dann schon auf dem Ziel. Ebenso bleibt liegen, was ein Import während des Umhängens noch nach der alten Zuordnung schrieb (Zuordnung zuletzt). Der einzige Weg ist ein Umweg über einen falschen Athleten und zurück; niemand sagt ihn. · Trigger: Zeile mit Abzeichen „n Athleten“ und Zuordnung = gewünschtes Ziel. · Fix: Bei `playerCount > 1` (oder `null`) die gleiche Wahl nicht verwerfen, sondern über einen Knopf „Werte nachziehen“ `setNameMapping(teamId, csvName, r.playerId)` rufen, mit Rückfrage. Das ist sichtbar: Plan „sonst keine sichtbare Änderung“ verbietet damit die Lösung des eigenen Fehlers (1). Nach Konventionen A streicht der Lead dieses Kriterium und hält es fest; HG entscheidet. · Owner: frontend (Entscheidung: Lead/HG) · Class: a — wer die Zuordnung im Importformular geändert hat, kann die alten Werte heute über die Seite nicht umhängen; das ist der erreichbare Fehler (1) aus dem Plan. · In diff: yes (in `change()`, im Diff geändert; Planziel)
  - `src/components/monitoring/tracker/NameMappingTable.tsx:71` mit `src/app/admin/monitoring/tracker/zuordnung/page.tsx:142` — Problem: Die Rückfrage sagt „N bereits importierte Werte werden auf den neuen Athleten umgehängt“. N = alle Werte dieses Namens im Kader, auch die, die schon beim Ziel liegen, und die doppelten, die wegfallen. Beispiel (gerechnet): 1 200 Werte bei A, 300 beim Ziel B → Rückfrage „1500“, umgehängt werden höchstens 1 200. Der Frontend-Bericht nennt das selbst (Beobachtung 2), gebaut wurde es nicht. · Trigger: Rückkehr zu einem früheren Ziel, also genau die Korrektur, für die die Seite da ist. · Fix: Die Seite zählt schon je Name die Athleten (`players`); sie soll je (Name, Athlet) zählen und `MappingRow` die Zahlen je Athlet geben. Die Rückfrage nennt dann „bis zu N − (Werte beim Ziel)“; „bis zu“, weil die doppelten erst die Aktion kennt. · Owner: frontend · Class: a — Der Athletiktrainer sieht vor dem Verschieben eine falsche Zahl („Behauptung statt Rechnung“). · In diff: yes
  - `src/app/admin/monitoring/tracker/zuordnung/page.tsx:103-111` — Problem: Die Zählung liest jetzt **jede** `load_entries`-Zeile des ganzen Kaders (alle Namen, ganze Geschichte), sortiert nach `id` und seitenweise über den Offset, nur um zu zählen. Vorher waren es höchstens 1 000 Zeilen (falsch, aber billig). `zaehle.mjs` sieht das nicht: Die Runden bleiben gleich, die Zeilenmenge wächst mit jeder Woche. Gemessen ist nichts. Der Kopf von `selectIn.ts` nennt 10 096 Zeilen für die 1. Mannschaft, aber nur im Ladefenster. Wie viele es über alle Zeit sind, ist eine Vermutung, ich kann sie nicht prüfen. Diese Abfrage bestätigt oder widerlegt sie: `select p.team_id, count(*) from public.load_entries e join public.profiles p on p.id = e.player_id group by 1 order by 2 desc;` · Trigger: jeder Aufruf der Zuordnungsseite. · Fix: eine RPC, die je (csv_name, player_id) zählt (storage, Skill migration §4), oder Zählabfragen mit `head: true`. Die Namen ohne Zuordnung (Z. 147–157) brauchen aber eine Gruppierung. Das sprengt die Aufgabe. · Owner: storage/frontend · Class: h — nicht gemessen. Zeigt die Abfrage oben Zehntausende Zeilen je Mannschaft, ist es c (ath-pz7 „Performance fertig“). Dann gehört eine device-Messung mit `messe-browser.mjs` dazu. · In diff: yes
  - `src/app/admin/monitoring/tracker/zuordnung/page.tsx:127-130, 147-157` — Problem: Scheitert die Zählung, leert `counts.clear()` auch die Liste der Namen **ohne** gespeicherte Zuordnung. Sie verschwinden still. Der Hinweis sagt nur, die Spalte „Werte“ zeige „unbekannt“, und „Die Zuordnungen selbst stimmen“. · Trigger: Lesefehler in `selectIn`. · Fix: Ein Satz im Hinweis („Namen ohne gespeicherte Zuordnung fehlen deshalb in der Liste“). · Owner: frontend · Class: h — wirkt nur bei einem Lesefehler und zeigt keine falsche Zahl. · In diff: yes
  - `src/app/admin/monitoring/tracker/zuordnung-actions.ts:48, 69, 197` — Problem: Ändert ein Umhängen weniger Zeilen als verlangt, sagt die Meldung zugleich „der Rest ist schon weg oder keine Berechtigung“ und „erneut speichern hängt den Rest um“. Bei fehlender Berechtigung stimmt das Zweite nicht. Dazu kommt „x von gesamt Werten umgehängt“: `gesamt` enthält die doppelten, die nie umgehängt, sondern gelöscht werden. Im Testfall kann die Zahl also höchstens 1 208 von 1 211 erreichen. · Trigger: ein Abbruch mit doppelten Werten im Bestand; Zeilenrechte, die das Umhängen still auslassen (für den Athletiktrainer der eigenen Mannschaft nach 0015/0153 nicht erwartet). · Fix: `gesamt` = Zahl der umzuhängenden Zeilen ohne die doppelten; bei `teil-zeilen`/`0-zeilen` kein `ERNEUT`. · Owner: backend · Class: h — Wortlaut, der Datenstand stimmt. · In diff: yes
  - `src/app/admin/monitoring/tracker/zuordnung-actions.ts:208-227` (`forgetNameMapping`) — Problem: Das Löschen prüft nicht, wie viele Zeilen es traf. Die Seite zeigt „Vergessen“ auch an Namen ohne gespeicherte Zuordnung (`page.tsx:147-157`, `playerId` null). Dort meldet die Aktion „Zuordnung entfernt“, obwohl keine bestand. Außerdem steht der Fehler roh in der Meldung, ohne `guard`. Sonst hält die Seite ihr Versprechen: Die Werte bleiben unverändert (die Aktion fasst `load_entries` nicht an), Rechte über `darfSchreiben`. · Trigger: „Vergessen“ an einer Zeile ohne Zuordnung. · Fix: `delete({ count: "exact" })` und `geloescht` unter `guard`, oder den Knopf nur bei gespeicherter Zuordnung zeigen. · Owner: backend/frontend · Class: h — eine harmlose falsche Erfolgsmeldung, keine Daten betroffen. · In diff: yes
  - `src/lib/tracker/umhaengen.ts:129` (Frage an HG) — Problem: Eine teilweise gleiche Gruppe wird eine eigene Einheit. Beispiel: dieselbe Messung, bei der Quelle eine Kennzahl mehr (P3: `A|1>neu:2`), oder ein Wert anders, weil der Halbzeit-Modus zwischen zwei Importen wechselte. Die gemeinsamen Kennzahlen stehen dann an diesem Tag zweimal. Die Meldung nennt nur die Zahl der Tage, nicht welche. Der umgekehrte Fall (als doppelt verworfen, obwohl eigene Messung) setzt voraus, dass jede Zeile der Gruppe beim Halter gleich steht. P4: eine Gruppe nur mit `sprint = 0` → `doppelt`. Das ist bei echten GPS-Dateien mit mehreren stetigen Kennzahlen praktisch ausgeschlossen (geschätzt, ungeprüft). · Trigger: Kennzahlenauswahl oder Modus zwischen Erst- und Neuimport geändert. · Fix: HG entscheidet, ob eine Teilübereinstimmung dieselbe Messung ist. Mindestens sollte die Meldung die Tage nennen (wie bei der Ablehnung über 9). · Owner: backend (Entscheidung HG) · Class: h — Folge einer Entscheidung, die die Rückfrage ankündigt („abweichende werden eine eigene Einheit“); kein Wert geht verloren. · In diff: yes
  - `src/app/admin/monitoring/tracker/zuordnung-actions.ts:158-181` — Problem: Zwei Aufrufe gleichzeitig, ohne Klammer (im Plan benannt). (a) Derselbe Name, dasselbe Ziel in zwei Tabs: harmlos. Der zweite Aufruf ändert dieselben Kennungen noch einmal, meldet beim Löschen „0 von n gelöscht“, und der Endstand stimmt. (b) Zwei Namen zum selben Ziel, gleicher Tag und gleiche Nummer: Bei gleichen Kennzahlen bricht der zweite an 23505 ab, und ein zweiter Lauf behebt es. Bei verschiedenen Kennzahlen verschmelzen zwei Einheiten still. (c) Ein Import während des Umhängens schreibt noch nach der alten Zuordnung und bleibt nach „gespeichert“ beim alten Athleten. Ein zweiter Lauf fände es, aber die Seite kann ihn nicht auslösen (zweiter Befund). · Trigger: gleichzeitige Bedienung. · Fix: die Grenze in der Meldung oder in `ARCHITEKTUR.md` nennen; eine RPC in einer Transaktion wäre der Weg (Skill migration §4). · Owner: backend/storage · Class: h — selten, im Plan als Grenze benannt; (c) hängt am zweiten Befund. · In diff: yes
  - `scripts/test-tracker-umhaengen.mjs` — Problem: Es fehlt ein Test für dieselbe Messung unter anderer Nummer (erster Befund) und für gleichzeitige Aufrufe. Die Attrappe ist an den Stellen, auf die es ankommt, streng genug (Evidence). Einziger Unterschied: `MAX_IN = 1000` ist nachsichtiger als die echte URL-Grenze (`selectIn.ts`: 1 120 UUIDs ≈ 40 KB werden abgewiesen, die genaue Grenze ist ungeprüft). Das ist folgenlos, solange A15/B8 höchstens 150 Kennungen je Aufruf verlangen. · Trigger: — · Fix: mit dem ersten Befund P1/P2 aufnehmen. · Owner: backend · Class: h — Robustheit der Testsuite; der fehlende Fall ist im ersten Befund als a erfasst. · In diff: yes

Class closed: n/a

Evidence:
- `setNameMapping` (`zuordnung-actions.ts:90-205`): Rechte über `darfSchreiben(teamId)` (`schreibrecht.ts:61-70`: Rolle athletic_trainer und `staffTeamIds`), passend zu `canEdit` der Seite (`page.tsx:31`). Das Ziel muss zum aktiven Kader gehören (Z. 133-135). Die Quelle sind alle Spieler der Mannschaft außer dem Ziel, auch inaktive (Z. 139). Gelesen über `selectIn` mit `eq csv_name`, sortiert nach `id`; die Zählabfrage bekommt denselben Filter (`selectIn.ts:179`). Der Schlüssel `merkSchluessel` = `trim().toLowerCase()` (`lib/import/zuordnung.ts:30-32`) entspricht dem Schreiben von `csv_name` (`importSchreiben.ts:79`). Zeilenrechte: `can_manage_player`/`betreute_spieler` hängen nur an der Mannschaft und filtern `active` nicht (`0015:66-88`, `0153:154-182`), also sieht der Athletiktrainer auch die Zeilen inaktiver Spieler. Reihenfolge: erst alles lesen und prüfen, dann behaltene, neue je Nummer, Löschen, die Zuordnung zuletzt. Jeder Umhängeschritt liest `error` und die Zahl geänderter Zeilen. Beim Ziel wird nichts gelöscht: Die Löschkennungen stammen nur aus der Quelle, die das Ziel ausschließt. Eine fremde Mannschaft bleibt unberührt (Fixture F, B2 „alles andere unberührt“). Zweiter Lauf: B13 über alle Schreibstellen × {Fehler, Antwort verloren}; zusätzlich mein Simulator, 40 010 Abbruchstellen, 0 abweichend.
- `verteileUmhaengen`/`schreibaufrufe`: nie zwei Gruppen unter einer Nummer und nie über 9. Gelesen: Jede `von` einer doppelten oder offenen Gruppe ist belegt, also vergibt „neu“ nie eine Nummer, die eine Quellgruppe trägt. Gerechnet: 20 000 Zufallsfälle, 0 Schlüsselfehler. Bündel: ganze Gruppen, je Aufruf eine Nummer, höchstens 150 (A15–A20). Wann „doppelt“ falsch greift oder fehlt: erster und vorletzter inhaltlicher Befund, Probe P1–P4.
- Seite: Zählung über den ganzen Kader, auch inaktive, wie die Quelle der Aktion; ein Lesefehler ergibt `null` und „unbekannt“, nicht 0 (`page.tsx:102-131`, `NameMappingTable.tsx:142-148`). Der Zweig „unbekannt“ ist nie ausgeführt worden (Frontend-Bericht). Rückfrage beim Überspringen: „Werte bleiben, wo sie sind; beim Import nicht mehr übernommen“. Das stimmt: `setNameMapping(null)` hängt nichts um (Z. 138), `confirmed_at` wird gesetzt, und der Import liest nur bestätigte Zuordnungen (`import/page.tsx:84`, `ordneZu` „gemerkt: nicht übernehmen“).
- Attrappe (`test-tracker-umhaengen.mjs:284-413`): 1 000 Zeilen ohne `range`, 416 hinter dem Ende, Zählabfrage mit `head` (M4–M6). Der Schlüssel wird nach dem ganzen Statement gegen die ganze Tabelle geprüft (M1/M2). Postgres prüft einen nicht aufschiebbaren Unique-Schlüssel je Zeile. Das ist hier gleichwertig, weil kein Aufruf eine Zeile von einem Zielschlüssel wegbewegt. Geänderte Zeilen kommen über `.select("id")` zurück. Still ausgelassene Zeilen (`nichtAenderbar`) gelten für Ändern und Löschen (B30/B31). Nicht nachgebildet: Leserechte, die Quellzeilen verbergen (für diese Rolle nach den Migrationen nicht erwartet), und eine verlorene Antwort ohne Wirkung (Endstand wie „Fehler“).
- Lauf: `node scripts/test-tracker-umhaengen.mjs` → „209 Pruefungen ok (Tracker umhaengen; 243 gewollte Abbrueche protokolliert)“.
- Proben (Scratch): `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz721-crit/critical/probe-doppelt.mjs` (Ausgabe: P1 `["A|2>behalten:2"]`, P2 `["A|1>neu:3"]`, P3 `["A|1>neu:2"]`, P4 `["A|1>doppelt:1"]`) und `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz721-crit/critical/probe-konvergenz.mjs` (Ausgabe wörtlich: „umhaengen.ts: 20000 Faelle, 40010 Abbrueche; zweiter Lauf anders als Referenz: 0; Schluesselfehler: 0 …; Referenz mit neuer Doppelmessung beim Ziel: 9243“, „Variante: … 41304 Abbrueche; … 0 …; 0“, „Kombination: … 40232 Abbrueche; … 0 …; 0“, „Gegenprobe alte Verteilung: 12481 Faelle, 17731 Abbrueche; … 1809; Schluesselfehler: 7519“, „Gegenprobe Variante mit Teilmenge: … 38384 Abbrueche; … 1045“). Grenzen des Simulators: ein Tag, zwei Quellathleten, Nummern 1–4, exakte Gleichheit statt Toleranz, Schreibaufrufe aus der echten `schreibaufrufe`. Er legt Kopien nur in `os.tmpdir()/probe-konv-*` ab.
- Repo unberührt: `git status --untracked-files=all --short` → keine Ausgabe. Keine Mutation im Repo, keine Kopie des Repos.

Not checked: `check.mjs`, `tsc`, `next build` (Brief: Maschine ausgelastet); `zaehle.mjs` (zählt Runden aus dem Quelltext, die Zeilenmenge des vierten Befunds sieht es nicht); das Aussehen der Seite und der Zweig „unbekannt“ im Browser (device, nicht geplant); echte Zeilenrechte gegen die lokale Datenbank (Brief); `docs`/`ARCHITEKTUR.md` (docs-Durchgang folgt).

Blocked tool calls: none

### Lead-Entscheidung nach Critical 1 (28.12.2026)
- Plansatz "sonst keine sichtbare Aenderung" gestrichen: Er verbietet die Loesung des eigenen Fehlers (1) (Zuordnung stimmt schon, Werte liegen noch beim alten Athleten). Gebaut wird ein Knopf "Werte nachziehen" nur an Zeilen, deren Werte bei mehreren Athleten oder nicht beim zugeordneten liegen. HG wird es vor Gate B gesagt.
- "Doppelt" wird die Kombination (c) von critical (gleiche Nummer mit Teilmenge ODER gleiche Kennzahlen und Werte unter irgendeiner Nummer des Tages).
- Teilweise gleiche Gruppen bleiben eine eigene Einheit; die Meldung nennt die Tage.
- Zaehlung ueber den ganzen Kader (Zeilenmenge): Befund h, mit Zaehlabfrage an HG.

#### Backend 2

## Backend report — ath-pz7.21 (Durchgang 2, Befunde aus Critical 1)

Did:
- **Regel 2 ist jetzt die Kombination (c)** (`src/lib/tracker/umhaengen.ts`, Befund 1):
  - Eine Gruppe ist doppelt, wenn (2a) jede ihrer Zeilen beim Halter IHRER Nummer gleich steht (Teilmenge, wie bisher) ODER (2b) sie dieselben Kennzahlen mit gleichen Werten hat wie irgendeine Einheit, die das Ziel an dem Tag hat oder in diesem Lauf bekommt. Das schließt behaltene und neue Gruppen aus demselben Lauf ein.
  - „Gleich“ geht über `gleichGespeichert` (neue Hilfe `gleicheEinheit`, symmetrisch).
  - Bei „doppelt“ nach 2b ist `nach` die Nummer der gleichen Einheit. Hat die gleiche Gruppe noch keine Nummer, wird `nach` nachgetragen, sobald sie eine bekommt.
  - Den Dateikopf habe ich berichtigt. Die alte Begründung („nur gleiche Nummer ist wiederholbar“) war falsch. Richtig ist: Die Teilmenge (2a) ist nur gegen einen festen Halter wiederholbar. Die symmetrische Gleichheit (2b) lässt immer die erste gleiche Messung in der Sortierung stehen, egal ob sie noch bei der Quelle oder schon beim Ziel liegt. Gelöscht wird erst nach allem Umhängen.
  - Der Kopf nennt die selbst gemessenen Zahlen des Simulators und eine Grenze: Die Toleranz von `gleichGespeichert` ist nicht transitiv. Für Ketten knapp gleicher Werte ist die Wiederholbarkeit ungeprüft.
- **Meldung mit Tagen** (Befund 8, Lead): neue Funktion `tageListe` in `umhaengen.ts`. Die Tage stehen wie in der Ablehnung über 9 (`formatDateDE`, durch Komma getrennt), sortiert, höchstens drei, danach „und n weitere“ bzw. „und 1 weiterer“. Die Aktion meldet zum Beispiel „5 Tage bekamen dabei eine weitere Einheit: Di, 01.12.26, Mi, 02.12.26, Sa, 05.12.26 und 2 weitere.“ Die Ablehnung über 9 habe ich nicht gekürzt: Dort muss man jeden Tag kennen, um ihn zu bereinigen.
- **`gesamt` und ERNEUT** (`zuordnung-actions.ts`, Befund 6):
  - `gesamt` ist jetzt die Summe der Kennungen aus behaltenen und neuen Gruppen, ohne die doppelten.
  - Bei `SchrittFehler` mit Code `0-zeilen` oder `teil-zeilen` fehlt jetzt der Satz „erneut speichern“. Das gilt für weniger umgehängte und für weniger gelöschte Zeilen.
- **`forgetNameMapping`** (Befund 7): läuft unter `schreibAktion` (also `guard`), mit `art: "loeschen"`. Gelöscht wird über `s.geloescht(… .delete({ count: "exact" }).eq().eq(), "Zuordnung")`. Ohne Zuordnung lautet die Meldung „Zuordnung wurde nicht gelöscht: schon weg oder keine Berechtigung. Bitte die Seite neu laden und prüfen.“ Ein Fehler kommt mit „Nicht gelöscht.“ bzw. „Ergebnis unbekannt.“ davor statt als rohe Meldung. Neu geladen wird über `danach`.
- **„Werte nachziehen“** (Punkt 5): Die Aktion tat schon, was sie soll (B14). Neu ist nur eine Meldung, wenn nichts mehr umzuhängen war: „Zuordnung gespeichert. Bei anderen Athleten der Mannschaft lagen keine Werte dieses Namens mehr.“ Vorher stand dort nur „Zuordnung gespeichert.“ Der Doc-Kommentar von `setNameMapping` nennt den Knopf und Regel 2 neu.
- **Grenze bei gleichzeitigen Aufrufen** (Punkt 6): Ein Satz steht im Kopf von `zuordnung-actions.ts`. In `ARCHITEKTUR.md` gibt es noch **keine Zeile** für das Umhängen (grep nach „umhaengen“/„Tracker“), deshalb habe ich dort nichts geändert. Die Zeile schreibt der docs-Durchgang, Vorschlag siehe Questions raised.
- **Test `scripts/test-tracker-umhaengen.mjs`** (265 Prüfungen statt 209):
  - Teil A:
    - A22 P1 und A23 P2 (die Proben von critical);
    - A24 gleich einer im Lauf behaltenen Gruppe, A25 gleich einer neuen Gruppe (`nach` nachgetragen);
    - A26 andere Nummer mit Gleitkomma-Rauschen;
    - A27/A28: Teilgleich bzw. Teilmenge unter anderer Nummer bleibt eine eigene Einheit (Lead-Entscheidung);
    - A29–A32 `tageListe` mit 1, 3, 4 und 5 Tagen.
  - Fixture, neue Tage:
    - 10.12. P1: A hat eine eigene 1 unter anderem Namen, der falsche Name liegt bei A als 2, bei B als 1;
    - 11.12. P2;
    - 12.12.: C ist gleich einer Gruppe von A, die neu nummeriert wird;
    - 13.12.: nur Teilmenge unter anderer Nummer.
    - Alle Tage laufen damit auch durch die B13-Schleife über alle 13 Schreibstellen × {Fehler, Antwort verloren}.
  - Teil B:
    - `pruefeEndstand` prüft neu „keine Messung zweimal an einem Tag beim Ziel“;
    - B6b/B6c: Nummern und Zeilenzahl an den neuen Tagen;
    - B7b: Tage in der Meldung;
    - B13 „von N ohne die doppelten“ an jeder Abbruchmeldung mit „x von N“, dazu B13b, damit das mindestens einmal greift;
    - B14b „Werte nachziehen“: Endstand und Meldung wie die Referenz;
    - B32/B32b: nichts mehr umzuhängen, nur die Zuordnung wird geschrieben, die Meldung sagt es;
    - B31b/B34: kein „erneut speichern“ bei weniger umgehängten bzw. gelöschten Zeilen;
    - B35 Vergessen ohne Zuordnung, B36 Vergessen mit Fehler bzw. verlorener Antwort.
  - Teil C, neue Gegenproben (jede verlangt, dass eine genannte Prüfung rot wird):
    - alte Regel 2 ohne 2b → A22 und unter der Aktion „B2 … keine Messung zweimal an einem Tag beim Ziel“;
    - 2b als Teilmenge statt symmetrisch → A28 und unter der Aktion „B2 … weggefallen sind genau die doppelten“;
    - Vergessen mit `s.muss` statt `s.geloescht` → B35;
    - `gesamt = quelle.length` → B13 „von N“;
    - ERNEUT auch bei weniger Zeilen → B31b;
    - Meldung ohne Tage → B7b;
    - die Gegenprobe „forgetNameMapping ohne darfSchreiben“ habe ich an den neuen Text angepasst.

Why:
- 2b allein (critical „Variante“) würde den Fall A3 nicht mehr abdecken: Die Quelle ist dort Teilmenge der Einheit derselben Nummer. Deshalb die Kombination, wie der Lead entschieden hat.
- Die Teilmenge gegen „irgendeine“ Einheit ist genau die nicht wiederholbare Form: 1 045 abweichende Endstände im Simulator. Darum ist 2b symmetrisch. Die Gegenprobe „2b als Teilmenge“ hält das fest (A28/B6c).
- Bei weniger Zeilen kein ERNEUT: Bei fehlendem Recht hilft ein zweiter Lauf nicht. Die Meldung „schon weg oder keine Berechtigung … Seite neu laden und prüfen“ stimmt in beiden Fällen.

Evidence:
- **Rot vorher** (neue Tests, Regel und Aktion von HEAD 7464299; TZ=UTC): „43 von 253 Pruefungen fehlgeschlagen“, Ausgabe in `rot-vorher-2.txt` im Scratch. Rot waren:
  - A22–A26, A29 (`tageListe` fehlte);
  - B2 („weggefallen sind genau die doppelten“, „keine Messung zweimal an einem Tag beim Ziel“ u. a.), B6b, B7, B7b;
  - B13 „von N ohne die doppelten“ an allen 24 Stellen 2–13;
  - B32, B35, B36 (beide), B31b, B34.
  - Grün blieben, wie es sein soll, A27/A28 und B14b: Sie schützen vor einer zu breiten neuen Regel.
- **Endfassung des Tests gegen die alte Aktion** (`git show HEAD:…` → `zuordnung-actions-head.ts`, `AKTION=…`, neue Regel; TZ=UTC): „36 von 265 Pruefungen fehlgeschlagen“, Ausgabe in `rot-alte-aktion-2.txt`.
  - Rot: B7b, B13 „von N“ (24), B32, B35, B36 (2), B31b, B34.
  - Dazu 5 × „Gegenprobe … greift nicht“: Diese Gegenproben brauchen den neuen Text, am alten finden sie ihn nicht.
  - Dass die alte Regel 2 rot wird, belegt die Gegenprobe in Teil C am Endstand. Sie ist grün, also wurden A22 und unter der Aktion „B2 … keine Messung zweimal“ rot.
- **Grün am Endstand:** `TZ=UTC node scripts/test-tracker-umhaengen.mjs` → „265 Pruefungen ok (Tracker umhaengen; 477 gewollte Abbrueche protokolliert)“; `TZ=Europe/Berlin` → dieselbe Zeile.
- **Proben von critical gegen die neue Regel:**
  - `node …/evidence/ath-pz7.21/probe-doppelt.mjs <worktree>` → P1 `["A|2>doppelt:1"]`, P2 `["A|1>doppelt:2"]`, P3 `["A|1>neu:2"]` (teilgleich, eigene Einheit, wie entschieden), P4 `["A|1>doppelt:1"]` (2a, unverändert).
  - `probe-konvergenz.mjs`: „umhaengen.ts: 20000 Faelle, 40232 Abbrueche; zweiter Lauf anders als Referenz: 0; Schluesselfehler: 0; abgelehnt: 0; Referenz mit neuer Doppelmessung beim Ziel: 0“. Das ist dieselbe Zahl Abbrüche wie bei critical's „Kombination“ (40 232). „Gegenprobe Variante mit Teilmenge: … 1045“.
  - Die Zeile „Gegenprobe alte Verteilung“ läuft jetzt auf der neuen Datei und zeigt 1 607 abweichende Endstände und 5 088 Schlüsselfehler. Der Simulator kann also weiter rot werden.
- `npx tsc --noEmit`: ohne Ausgabe, Exit 0 (zweimal, zuletzt am Endstand).
- Weitere Skripte, je einzeln:
  - `test-actionguard.mjs` „OK – 99 Pruefungen gruen“;
  - `test-schreibpruefung.mjs` „OK – 49 Pruefungen gruen (583 Dateien, 1708 Funktionen; 48 Aktionsdateien, 0 Ausnahmen)“;
  - `test-tracker-baseline` „OK – 122“, `-board` „34 Tests OK“, `-columns` „94 Tests bestanden“, `-combine` „82 Tests OK“, `-einheiten` „ok – 8“, `-headline` „42 Tests bestanden“, `-importzeilen` „ok – 26“, `-units` „58 Tests OK“;
  - `test-import-abgleich` „ok – 37“.
- Leser und Aufrufer (grep über `src`, `scripts`):
  - `setNameMapping`/`forgetNameMapping` ruft nur `NameMappingTable.tsx`. `MapResult` ist unverändert, `forgetNameMapping` gibt weiter `Promise<MapResult>` zurück (tsc).
  - `tageListe` ist neu und wird nur in der Aktion gerufen.
  - `verteileUmhaengen`/`schreibaufrufe` rufen nur die Aktion, der Test und die Proben.
- Nicht gelaufen (Brief): `check.mjs`, `next build`, die lokale Datenbank, Device. Die Aktion ist nur gegen die Attrappe geprüft, nicht gegen echte RLS.

Questions raised:
- **Für docs, `ARCHITEKTUR.md`** (Zeile gibt es noch nicht), Vorschlag: „Werte eines Tracker-Namens zu einem anderen Athleten umhängen: welche Gruppe (Athlet, Tag, Einheit) behält ihre Einheit, welche ist doppelt (gleich unter derselben Nummer als Teilmenge, oder dieselbe Messung unter irgendeiner Einheit des Tages), welche bekommt welche neue (kleinste freie, höchstens 9), in welchen Schreibaufrufen? | `lib/tracker/umhaengen` — `verteileUmhaengen`, `schreibaufrufe`, `tageListe` (gleich über `abgleich.gleichGespeichert`); Aktion `zuordnung-actions.setNameMapping` (Quelle aus dem Zustand über `selectIn`, Zuordnung zuletzt; auch „Werte nachziehen“). Test `test-tracker-umhaengen.mjs`. **Grenze:** zwei Aufrufe gleichzeitig sind nicht geklammert. Zwei Namen zum selben Ziel können sich an einem Tag dieselbe Nummer nehmen (Abbruch bzw. stilles Verschmelzen). Was ein Import währenddessen nach der alten Zuordnung schreibt, holt erst ein zweiter Lauf.“
- **Für frontend („Werte nachziehen“):** Der Knopf ruft `setNameMapping(teamId, csvName, r.playerId)`. Die Meldungen kann die Seite unverändert anzeigen. Ist nichts mehr umzuhängen, sagt die Aktion das selbst (B32). „Vergessen“ an einer Zeile ohne Zuordnung meldet jetzt `ok: false` mit „Zuordnung wurde nicht gelöscht: schon weg oder keine Berechtigung …“. Die Seite sollte den Knopf dort besser gar nicht zeigen (Befund 7, Teil frontend).
- Gesundheitsdaten: keine. `load_entries` sind GPS-Trainingswerte; ins Server-Protokoll kommen weiter nur Vorgang und Code.
- Die Grenze zur Toleranz (nicht transitiv) steht im Dateikopf. Ein Test dafür fehlt bewusst: Der Simulator rechnet exakt, und eine Kette a≈b≈c mit a≉c ist bei GPS-Werten mit ihren Nachkommastellen nur gebaut zu erreichen (geschätzt, ungeprüft).

Blockers: none

Blocked tool calls: none. Kein Aufruf wurde verweigert. In meinen Scratch-Ordner habe ich `zuordnung-actions-head.ts` (alte Aktion für den Rot-Nachweis), `rot-vorher-2.txt` und `rot-alte-aktion-2.txt` gelegt. Der Test legt Kopien wie bisher in `os.tmpdir()/tracker-umhaengen-*` ab, die Probe in `os.tmpdir()/probe-konv-*`. Im Worktree sind nur die drei Dateien dieser Aufgabe geändert (`git status`: `scripts/test-tracker-umhaengen.mjs`, `src/app/admin/monitoring/tracker/zuordnung-actions.ts`, `src/lib/tracker/umhaengen.ts`), nichts ist committet.

#### Frontend 2

## Frontend report — ath-pz7.21 (Durchgang 2, Befunde aus Critical 1)

Did:
- **Neue Regel `src/lib/tracker/zuordnungAnzeige.ts`** (reine Funktionen, kein JSX): `zeilenAnzeige(...)` entscheidet je Zeile `werte`, `athleten`, `bisZu`, `nachziehen`, `vergessen`; `bisZuWerte(werteJeAthlet, zielId)` = alle Werte des Namens minus die, die schon beim Ziel liegen; `frageText(...)` baut die Rückfrage (Art `aendern`, `nachziehen`, `ueberspringen`) oder gibt `null` zurück, wenn nichts zu fragen ist.
- **`NameMappingTable.tsx`:**
  1. Knopf „Werte nachziehen“ (nur `a.nachziehen`): ruft nach Rückfrage `setNameMapping(teamId, csvName, r.playerId)`, `disabled={pending}`, zeigt die Meldung der Aktion unverändert (`run` → `setMsg(res.message)`, wie bisher). Vorhandener Rand-Stil (`border-hairline`, neutral, `text-xs`), `min-h-[44px]`, Druckzustand `active:`; Hover hinter `@media(hover:hover)`. Nur für `canEdit`. Der Knopf erscheint nur, wenn die Zuordnung gespeichert ist, ein wählbarer (aktiver) Athlet gewählt ist und `bisZu` bekannt und > 0 ist, also nie bei unbekannter Zählung.
  2. Rückfrage nach (Name, Athlet): „Bis zu n bereits importierte Werte, die noch nicht bei diesem Athleten liegen, werden auf ihn umgehängt.“ (Einzahl bei 1). Bei unbekannter Zählung: Satz „… ließ sich nicht zählen …“, keine Zahl. Bei n = 0: keine Rückfrage, also auch kein Satz, der ein Umhängen behauptet.
  3. „Vergessen“ nur noch bei `r.saved` (Zeile steht in `tracker_name_map`; auch ein gespeichertes „überspringen“ zählt). Das Aussehen von „Vergessen“ ist unverändert; beide Knöpfe stehen in einer Zeile (`flex-wrap`, rechtsbündig).
  4. `MappingRow`: `values`/`playerCount` ersetzt durch `saved` und `valuesByPlayer: Record<string, number> | null`; Spalte „Werte“ und Abzeichen „n Athleten“ kommen aus `zeilenAnzeige`, nicht aus einer zweiten Rechnung.
  5. „unbekannt“ in der Spalte „Werte“: `text-[10px]` → `text-stufe-12` (siehe Evidence, Design-Ratsche).
- **`zuordnung/page.tsx`:** Zählung je (Name, Athlet) statt je Name (`Map<csv_name, Record<spieler_id, n>>`), gleiche Abfrage (`selectIn`, keine neue Runde). Hinweis nach gescheiterter Zählung nennt jetzt auch: „Namen ohne gespeicherte Zuordnung fehlen deshalb in der Liste.“ Zeilen aus `tracker_name_map` bekommen `saved: true`, Namen nur aus den Werten `saved: false`.
- **Neues Testskript `scripts/test-tracker-zuordnung-anzeige.mjs`**: 41 Prüfungen und 9 Gegenproben.

Why:
- Lead-Entscheidung nach Critical 1: „Werte nachziehen“ ist der Weg für Plan-Fehler (1); die Zahl in der Rückfrage war „Behauptung statt Rechnung“ (1 200 bei A + 300 beim Ziel → „1500“, bewegt werden höchstens 1 200). „Bis zu“, weil die doppelten erst die Aktion kennt.
- Regel in `lib/`, weil die Testskripte kein JSX kompilieren; die Entscheidung „Knopf ja/nein, welche Zahl“ ist so ohne Browser prüfbar.
- Der Knopf verlangt zusätzlich ein wählbares Ziel (`roster`): `setNameMapping` lehnt ein inaktives oder fremdes Ziel ab, der Knopf liefe dann nur in eine Fehlermeldung.
- Keine Rückfrage bei n = 0 beim Ändern: Es würde nichts umgehängt, und es gab schon vorher keine Rückfrage bei 0 Werten (weniger Reibung, Skill design-system 1b: Rückgängig statt Rückfrage). Falls HG auch dort fragen will: Der Eingriff ist eine Zeile in `frageText`.
- Der Knopf zeigt sich bei einem Athleten mit Werten, die noch bei genau einem anderen liegen, auch ohne Abzeichen „n Athleten“ (Ziel ohne eigene Werte) – bewusst: Auch dann sind „Werte, die noch nicht beim Ziel liegen“ vorhanden.

Evidence:
- `npx tsc --noEmit`: ohne Ausgabe, Exit 0 (nach den Änderungen an Seite, Komponente und lib; die letzte Klassenänderung `text-stufe-12` berührt keine Typen).
- `node scripts/test-tracker-zuordnung-anzeige.mjs` → „ok – 41 Pruefungen (Zuordnungsseite), 9 Gegenproben rot“. Die Gegenproben ändern den echten Quelltext, kompilieren ihn neu und verlangen, dass mindestens eine Prüfung rot wird (eine Mutation, die nicht kompiliert, zählt als Fehler, nicht als rot): alte Zahl (alle Werte statt „nicht beim Ziel“); unbekannt als 0; Knopf bei n = 0; Knopf bei unbekannter Zahl; Knopf ohne gespeicherte Zuordnung; Knopf bei nicht wählbarem Ziel; „Vergessen“ ohne gespeicherte Zuordnung; Rückfrage bei n = 0; „Bis zu null“ bei unbekannter Zahl. Beim ersten Lauf war eine Gegenprobe grün (Knopf ohne gespeicherte Zuordnung): mein Test hatte den Fall nur mit `playerId` null, der ohnehin keinen Knopf bekommt. Ergänzt um den Fall `gespeichert: false` mit Athlet, danach rot.
- `node scripts/test-tracker-umhaengen.mjs` → „265 Pruefungen ok (Tracker umhaengen; 477 gewollte Abbrueche protokolliert)“.
- `node scripts/test-design.mjs`:
  - Erster Lauf ROT: „text-[…] Vorkommen: 492, Basis 491“ und „unter 11px: 124, Basis 123“. Ursache: Das `text-[10px]` an „unbekannt“ stammt aus Frontend 1 (7464299), nicht aus diesem Durchgang (meine neuen Elemente nutzen `text-xs`, `text-gray-300`, kein `text-[…]`). Ich habe es auf `text-stufe-12` gestellt; das ist 2 px größer als vorher (sichtbar, klein).
  - Nach der Änderung: „ok – Design-Ratsche haelt (text-[…] Vorkommen 491, … unter 11px 123 …)“.
- `node scripts/test-ladezeit.mjs` → **ROT, aber als Verbesserung**: „/admin/monitoring/tracker/zuordnung: ohneRiegel 3, Budget 4 – besser. Budget nachziehen: node scripts/ladezeit/…`--budget`“. Das stammt aus Frontend 1 (die rohe Zählung ohne Riegel fiel weg, jetzt `selectIn`); dieser Durchgang ändert keine Abfrage. `scripts/ladezeit/budget.json` liegt nicht in meinen Pfaden, ich habe `--budget` nicht gelaufen. Der Lead soll das Budget auf 3 ziehen.
- Nicht gelaufen (Brief): `check.mjs`, `next build`, Dev-Server, die lokale Datenbank. Die Seite habe ich nicht im Browser gesehen. Nie ausgeführt: der Zweig „unbekannt“ in der Komponente und der Knopf selbst (nur die Regel dahinter ist geprüft, nicht die Verdrahtung in JSX). Die Verdrahtung ist von `tsc` typgeprüft.

Questions raised:
- Zur Ansicht für den Lead beim Aufrufen der Seite: (a) Knopf erscheint z. B. in der Zeile mit Abzeichen „2 Athleten“ und bei „Zuordnung steht, Werte liegen noch beim alten“; (b) bei „überspringen“ und bei Namen ohne Zuordnung gibt es keinen Knopf; (c) „Vergessen“ fehlt bei Namen ohne Zuordnung (Zeilen unten in der Liste). Die Spalte der Knöpfe ist mit zwei Knöpfen breiter (Tabelle hat `min-w-[560px]`, scrollt seitlich); auf dem iPad quer nicht gemessen, das ist ein device-Punkt.
- Der Tooltip am Abzeichen „n Athleten“ sagt noch „… ohne die alten Werte umzuhängen“. Das stimmt weiter (beschreibt, wie es dazu kam), verweist aber nicht auf den Knopf. Nicht angefasst.
- Für docs (`ARCHITEKTUR.md`), Vorschlag: „Welche Zeile der Zuordnungsseite einen Knopf „Werte nachziehen“ bekommt, welche Zahl („bis zu n“) die Rückfrage nennt, wo „Vergessen“ steht | `lib/tracker/zuordnungAnzeige` — `zeilenAnzeige`, `bisZuWerte`, `frageText`; Seite `admin/monitoring/tracker/zuordnung`. Test `test-tracker-zuordnung-anzeige.mjs`.“
- Gesundheitsdaten: keine (GPS-Trainingswerte, Namen aus Importdateien); im Test nur erfundene Namen („Mueller“, „Bob“, Kennungen „A“/„B“).

Blockers: none

Blocked tool calls: none. Der Test legt Kopien der lib-Datei in `os.tmpdir()/zuordnung-anzeige-*` ab (wie die anderen Testskripte). Im Worktree geändert/neu (nichts committet): `src/lib/tracker/zuordnungAnzeige.ts` (neu), `scripts/test-tracker-zuordnung-anzeige.mjs` (neu), `src/components/monitoring/tracker/NameMappingTable.tsx`, `src/app/admin/monitoring/tracker/zuordnung/page.tsx`.

#### Critical 2 (37cfce1)

## Critical review — ath-pz7.21
Reviewing: diff `7464299...HEAD` an 37cfce1 (zwei Commits: e1b1f5e, 37cfce1), depth standard, round 2
Verdict: pass (vier Befunde, alle h, keiner blockiert)

Findings:
  - `src/app/admin/monitoring/tracker/zuordnung-actions.ts:54` (ERNEUT) mit `src/lib/tracker/zuordnungAnzeige.ts:84-90` und `NameMappingTable.tsx:186-196` — Problem: Nach einem Abbruch steht die Zuordnung noch auf dem alten Athleten A (Zuordnung zuletzt), ein Teil der Werte liegt schon beim Ziel B. Die Zeile erfüllt damit genau die Bedingung des neuen Knopfs (gespeichert, A wählbar, `bisZu(A) > 0`) und zeigt „Werte nachziehen“. Dieser Knopf zieht zu **A** zurück. Die Meldung daneben sagt „Mit demselben Athleten erneut speichern hängt den Rest um …“ und meint B im Auswahlfeld. Der sichtbare Knopf führt also in die Gegenrichtung des Satzes. Die Rückfrage nennt zwar „auf A nachziehen?“, und nichts geht verloren: Ein erneutes Wählen von B führt wieder zum selben Stand. · Trigger: jeder Abbruch nach dem ersten Umhängeschritt (Fehler oder verlorene Antwort), danach lädt die Seite neu (`danach: neuLaden`). · Fix: Der ERNEUT-Satz nennt den Weg: „Im Auswahlfeld <Name> erneut wählen …“. Der Name ist in der Aktion nicht gelesen; `name` in der Kaderabfrage (Z. 139) ergänzen, oder die Seite merkt sich nach einem Fehlschlag das Ziel. Ob es auf dem Bildschirm verwirrt, zeigt nur ein device-Schritt (Lead). · Owner: backend (Satz) / frontend · Class: h — Wortlaut und Bedienweg, der Datenstand bleibt erreichbar und richtig; nur nach einem Abbruch. · In diff: yes
  - `src/lib/tracker/zuordnungAnzeige.ts:121-122` mit `NameMappingTable.tsx:78` — Problem: „Bis zu n“ ist eine Obergrenze **zum Zeitpunkt des Ladens**. Hat ein Import seitdem Werte bei einem anderen Athleten abgelegt, wird mehr umgehängt als genannt. Ist n beim Laden 0, kommt gar keine Rückfrage, und die Aktion hängt die neu angekommenen Werte trotzdem um. Danach meldet sie die Zahl richtig („N bereits importierte Werte umgehängt“). Das Umhängen selbst ist gewollt (HG Gate A; die Fußzeile sagt es), und vorher gab es bei 0 auch keine Rückfrage. · Trigger: Import in einem zweiten Tab zwischen Laden der Seite und Wahl des Athleten. · Fix: keiner nötig. Höchstens „bis zu n (Stand beim Laden der Seite)“. · Owner: frontend · Class: h — veraltete Seite. Die Zahl danach stimmt, kein Wert geht verloren. · In diff: yes
  - `src/lib/tracker/umhaengen.ts:49-53` (Dateikopf, Begründung 2b) — Problem: Der Kopf begründet die Wiederholbarkeit von 2b mit „Gelöscht wird erst nach allem Umhängen (schreibaufrufe), also steht sie im zweiten Lauf sicher noch irgendwo“. Die Mutation „Löschaufrufe zuerst“ bleibt in meiner Probe auf allen Achsen grün (3 000 Fälle, 7 420 einfache und 16 663 doppelte Abbrüche, 0 abweichend, 0 Verlust). Die Reihenfolge trägt es also nicht. Es trägt etwas anderes: Die erste gleiche Messung in der Sortierung ist nie „doppelt“ und wird darum in keinem Lauf gelöscht. Ein falscher Grund im Kopf einer Kontrolle überlebt den Bericht (Konventionen D). · Trigger: — · Fix: den Satz ersetzen: „Die erste gleiche Messung in der Sortierung wird nie gelöscht; ob sie noch bei der Quelle oder schon beim Ziel steht, ändert nichts.“ · Owner: backend · Class: h — Kommentar, das Verhalten stimmt. · In diff: yes
  - `src/app/admin/monitoring/tracker/zuordnung-actions.ts:197-226` — Problem: Nach einem Abbruch und einem zweiten Lauf nennt keine Meldung die Tage, an denen der **erste** Lauf schon eine weitere Einheit vergeben hat. Die Meldung beim Abbruch nennt nur Zahlen. Der zweite Lauf sieht diese Gruppen schon beim Ziel und meldet nur seine eigenen `neueTage`. Ebenso „N Werte standen beim Ziel schon genau so“: Nach 2b oder 2a gegen eine Gruppe, die erst in diesem Lauf wanderte, standen sie vorher nicht beim Ziel. Die Lead-Entscheidung „die Meldung nennt die Tage“ gilt damit nur für einen Lauf ohne Abbruch. · Trigger: Abbruch nach dem Schreibaufruf einer „neu“-Gruppe, dann erneut speichern. · Fix: Die Abbruchmeldung nennt die geplanten Tage mit weiterer Einheit (sie stehen vor dem ersten Schreiben fest: `neueTage`). Den Satz zu den doppelten in „… standen beim Ziel oder bei einem anderen Athleten schon genau so“ ändern. · Owner: backend · Class: h — Wortlaut. Der Endstand stimmt, und die Tage lassen sich auf der Datenseite finden. · In diff: yes

Class closed: Regel 2 (Kombination 2a ODER 2b): **yes** für das, was der Brief nennt. Kein Wert geht verloren, der beim Ziel nicht anderswo steht. Keine Messung steht beim Ziel zweimal an einem Tag. Ein zweiter (und dritter) Lauf nach Abbrüchen bringt denselben Endstand. Offen bleiben nur die zwei schon benannten Grenzen, keine neue Achse: (1) Die Toleranz von `gleichGespeichert` ist nicht transitiv. Sie ist relativ 1e-9 (`abgleich.ts:81`) und trifft auf gespeicherte Werte praktisch nie (geschätzt, ungeprüft); sie steht im Dateikopf. (2) Gleichzeitige Aufrufe (Plangrenze, steht im Kopf der Aktion).

Evidence:
- **`umhaengen.ts` (Regel 2, gelesen Z. 151–227):**
  - 2a prüft die Teilmenge gegen den Halter der eigenen Nummer (Ziel, sonst die erste behaltene Gruppe). 2b prüft symmetrische Gleichheit gegen `gehalten` (Ziel-Einheiten, behaltene Gruppen und die Plätze offener Gruppen); doppelte Gruppen kommen nie in `gehalten`.
  - Warum das wiederholbar ist, von Hand nachgegangen:
    - Eine im ersten Lauf behaltene Gruppe E belegt `E.von`, also landet dort keine neue Nummer. Im zweiten Lauf hat E keinen anderen Halter.
    - Eine offene Gruppe hat im zweiten Lauf denselben Halter.
    - Eine spätere Gruppe, die E gleich wäre, wäre schon im ersten Lauf doppelt gewesen, weil der Platz von E vor der Vergabe in `gehalten` steht.
    - Darum wird die „erste gleiche“ Messung in keinem Lauf doppelt.
  - `nach` wird nachgetragen und nur bei einem vollen Tag nicht. Dann lehnt die Aktion den ganzen Lauf ab.
- **Probe Runde 2** (neu): `/Users/lukaslue/.localgit/athlenergy-records/hg/reporting/evidence/ath-pz7.21/probe-runde2.mjs`, gegen die echte Datei geladen. Sie ist breiter als die Probe aus Runde 1: bis 3 Quell-Athleten, 2 Tage, Einheiten 1–5, 1–3 Kennzahlen, Abbruch vor jedem Aufruf, **zwei** Abbrüche hintereinander, dann ein dritter Lauf. Sie prüft (V) Verlust und Eingriff beim Ziel, (D) neue Doppelmessung, (K) Schlüssel und 1–9, (W) Endstand. `node …/probe-runde2.mjs <worktree> 3000` gab wörtlich aus:
  - `umhaengen.ts: {"faelle":3000,…,"verlust":0,"doppelt":0,"einAbbruch":7420,"einAbweichend":0,"zweiAbbrueche":16663,"zweiAbweichend":0,"schluessel":0,"verlustNachAbbruch":0}`
  - Gegenprobe ohne 2b: `"doppelt":995` → rot. Die Probe hat Zähne für 2b.
  - Gegenprobe ohne 2a: alles 0, also grün. 2a ist eine Regelentscheidung, keine dieser Invarianten. Geschützt ist sie durch A3: echte Teilmenge unter gleicher Nummer, erwartet `doppelt:1`; ohne 2a würde daraus `neu:2`. Das ist gelesen, nicht mutiert.
  - Gegenprobe „Löschen zuerst“: alles 0, also grün. Daraus folgt Befund 3.
  - Exit 1 kommt nur von diesen beiden Gegenproben ohne Zähne, nicht vom echten Stand.
- **Proben Runde 1** gegen HEAD:
  - `probe-doppelt.mjs` → P1 `["A|2>doppelt:1"]`, P2 `["A|1>doppelt:2"]`, P3 `["A|1>neu:2"]` (wie entschieden), P4 `["A|1>doppelt:1"]`.
  - `probe-konvergenz.mjs` habe ich nicht erneut laufen lassen. Backend 2 berichtet 0/40 232 abweichend und 0 Doppelmessungen; meine Probe deckt dieselben Achsen breiter ab.
- **Tests:**
  - `node scripts/test-tracker-umhaengen.mjs` → „265 Pruefungen ok (Tracker umhaengen; 477 gewollte Abbrueche protokolliert)“.
  - `node scripts/test-tracker-zuordnung-anzeige.mjs` → „ok – 41 Pruefungen (Zuordnungsseite), 9 Gegenproben rot“.
  - Teil C (gelesen, Z. 867–919): Jede Gegenprobe verlangt eine benannte Prüfung, und eine Ersetzung mit ≠ 1 Treffer ist selbst ein Fehler. Die Gegenproben der Anzeige verlangen, dass die Mutation kompiliert.
- **`zuordnung-actions.ts`, Meldungen je Fall (gelesen mit `actionGuard.ts:149-304`):**
  - Lesefehler → „Nicht gespeichert. …“, ohne ERNEUT.
  - Verlorene Antwort → „Ergebnis unbekannt …“ + ERNEUT.
  - Weniger umgehängte Zeilen: 0 im ersten Schritt → „Nicht gespeichert: 0 von k …“; später → „Teilweise gespeichert: x von N Werten umgehängt. n von k …“. Beides ohne ERNEUT.
  - Weniger gelöschte Zeilen → der Satz aus `geloescht` („n von m gelöscht …“). `entfernt` zählt erst nach dem Erfolg, die Zahlen stimmen also.
  - `gesamt` zählt ohne die doppelten.
  - Nichts mehr umzuhängen → „Bei anderen Athleten der Mannschaft lagen keine Werte dieses Namens mehr.“
  - Tage: `tageListe`, höchstens drei, danach „und n weitere“.
  - Ablehnung über 9: alle Tage, „Es wurde nichts geändert“. Das stimmt, weil alles Lesen vor dem ersten Schreiben liegt.
- **`forgetNameMapping`:**
  - `darfSchreiben`, `schreibAktion` mit `art: "loeschen"`, `geloescht` mit `count: "exact"`.
  - Ohne Zeile → „Zuordnung wurde nicht gelöscht: schon weg oder keine Berechtigung. Bitte die Seite neu laden und prüfen.“
  - Fehler → „Nicht gelöscht.“ bzw. „Ergebnis unbekannt.“
  - `load_entries` bleibt unberührt.
- **Anzeige (`zuordnungAnzeige.ts`, `NameMappingTable.tsx`, `page.tsx:58-158`):**
  - Die Zählung läuft über den ganzen Kader (auch inaktive) per `selectIn`. Das ist dieselbe Menge wie die Quelle der Aktion. Darum ist `bisZu = Summe − Werte beim Ziel = |Quelle|` beim Laden, eine Obergrenze für umgehängt + gelöscht.
  - Unbekannt (`null`) zeigt „unbekannt“, keinen Knopf, kein Abzeichen und eine Rückfrage ohne Zahl. Bekannte 0 zeigt „–“.
  - Der Knopf erscheint nur gespeichert ∧ Athlet ∧ wählbar (aktiv) ∧ `bisZu > 0`. Das ist genau der Fall, den die Aktion umhängen kann: Ein inaktives Ziel lehnt sie ab, bei unbekannter Zählung bleibt er bewusst weg.
  - „Vergessen“ erscheint nur bei gespeicherter Zuordnung.
  - Die Verdrahtung im JSX hat kein Test (das Skript kompiliert kein JSX). Gelesen: `pull` ruft `setNameMapping(teamId, r.csvName, r.playerId)`, die Rückfrage kommt aus `frageText`.
- **Outside the list, geprüft und kein Befund:** `scripts/ladezeit/budget.json` hebt `/admin/live/[dayId]` von `abfragen` 20 auf 22, ohne Quelländerung in dieser Aufgabe (`git diff --stat b6546b7 HEAD`). `test-ladezeit.mjs:258` prüft aber nur `runden` und `ohneRiegel`; `abfragen` ist keine Ratsche, und `--budget` schreibt den Ist-Stand ganz. Damit ist das kein verdecktes Zurückweichen.
- **Repo unberührt:** `git status --untracked-files=all --short` → keine Ausgabe. Keine Mutation im Repo. Die mutierten Kopien legt die Probe nur in `os.tmpdir()/probe-r2-*` ab.

Not checked:
- `check.mjs`, `tsc`, `next build` (Brief: Maschine ausgelastet).
- `test-ladezeit.mjs` und `zaehle.mjs`: nicht im Brief. Die Budgetzeile ist nur gelesen.
- `test-design.mjs`.
- Das Aussehen der Seite, der Knopf auf iPad quer und der Zweig „unbekannt“ im Browser: device. Für Befund 1 wäre ein device-Schritt nach einem simulierten Abbruch der einzige Beleg.
- Echte Zeilenrechte (keine lokale Datenbank).
- `docs`/`ARCHITEKTUR.md`: Der docs-Durchgang folgt.

Blocked tool calls: none. Kein Aufruf wurde verweigert. Neu angelegt habe ich `/Users/lukaslue/.localgit/athlenergy-records/hg/reporting/evidence/ath-pz7.21/probe-runde2.mjs` (Beleg, der Lead committet ihn) und diesen Bericht. Die Probe legt Kopien in `os.tmpdir()/probe-r2-*` ab.

### Device check
Lead, 28.12.2026, Browser gegen die lokale Demodatenbank, Stand 37cfce1 (Backend 3 arbeitete gleichzeitig an den Meldungen); Skript `evidence/ath-pz7.21/messung-knopf.mjs`. Probezeilen danach entfernt (0 Reste, 3 328 Werte wie vorher).
- iPad quer und Handy: Seite laeuft nicht ueber, Knopf 128 x 44 px; am Handy liegt er rechts ausserhalb und ist nur durch Wischen in der Tabelle zu erreichen (Knopf bei x = 485 von 393). Ob das fuer Betreuer am Handy genuegt: Design-Durchgang.
- „Werte nachziehen“: Rueckfrage nennt bis zu 2 Werte; danach liegen beide beim Ziel als Einheit 2 (das Ziel hatte am selben Tag eine andere Messung, sie bleibt); Meldung nennt Zahl und Tag; Knopf verschwindet: match.
- Ein erster Lauf mit Grossbuchstaben im Dateinamen hing nichts um. Kein Fehler der App: Beide Schreibwege speichern den Namen seit v1.34.0 klein geschrieben (git-Verlauf gelesen); die Probezeile war falsch.
- Nicht gesehen: Meldung nach einem Abbruch (nur im Test).

#### Backend 3

## Backend report — ath-pz7.21 (Durchgang 3, die vier h-Befunde aus Critical 2 an 37cfce1)

Did:
- **Befund 1, Satz nach einem Abbruch** (`src/app/admin/monitoring/tracker/zuordnung-actions.ts`):
  - Die Konstante `ERNEUT` ist jetzt die Funktion `erneut(playerId, zielName)`. Sie gibt „ Im Auswahlfeld „<Name>“ erneut wählen: Das hängt den Rest um und speichert die Zuordnung.“ zurück.
  - Ohne Namen (Kader nicht gelesen, Name leer) heißt es „denselben Athleten“, bei `playerId` null „„überspringen““.
  - Der Name kommt aus der vorhandenen Kaderabfrage: `select("id, active, name")` statt `"id, active"`. Das ist keine zusätzliche Runde. Es ist dieselbe Spalte, die die Seite im Auswahlfeld zeigt (`page.tsx:69`, `profiles.name`), getrimmt.
  - Der Satz nennt weder den Knopf „Werte nachziehen“ noch den alten Athleten.
- **Befund 4 (Brief Punkt 2), gleiche Datei:**
  - Neue Hilfsfunktion `tageSatz(tage, fertig)`. Nach einem Lauf ohne Abbruch lautet der Satz wie bisher: „n Tage bekamen dabei eine weitere Einheit: …“. Nach einem Abbruch: „n Tage sollten dabei eine weitere Einheit bekommen: …“ (bzw. „Ein Tag sollte …“). Beides über `tageListe`.
  - `neueTage` steht jetzt außerhalb von `run`, damit `nachFehler` es kennt.
  - Die Abbruchmeldung hängt den Satz an, wenn schon etwas geschrieben sein kann: `stand.erledigt.length > 0 || !(e instanceof SchrittFehler) || e.unbekannt`. Das ist dieselbe Bedingung wie bisher für ERNEUT, nur ohne `!wenigerZeilen`.
    - Darum kommen die Tage auch bei „Teilweise gespeichert … schon weg oder keine Berechtigung“, dort aber ohne „erneut wählen“.
    - Bei „Nicht gespeichert.“ (nichts geschrieben) kommen keine Tage: Der zweite Lauf nennt sie dann selbst.
  - Der Satz zu den doppelten lautet jetzt „ N Werte fallen weg: Dieselbe Messung stand schon beim Ziel oder wanderte mit.“ (vorher: „N Werte standen beim Ziel schon genau so und fallen weg.“). Er stimmt für alle Fälle:
    - 2a gegen eine Einheit des Ziels: Sie stand schon dort.
    - 2a gegen die erste behaltene Gruppe derselben Nummer: Sie wanderte mit.
    - 2b gegen eine Einheit des Ziels, eine behaltene oder eine neue Gruppe: Sie stand schon dort oder wanderte mit.
    - Zweiter Lauf nach Abbruch: Was im ersten Lauf wanderte, steht jetzt beim Ziel.
- **Befund 3, Dateikopf** `src/lib/tracker/umhaengen.ts` (Z. 49–55):
  - Der falsche Grund „Gelöscht wird erst nach allem Umhängen …“ ist ersetzt durch critical's Wortlaut: „Die erste gleiche Messung in der Sortierung wird nie gelöscht; ob sie noch bei der Quelle oder schon beim Ziel steht, ändert nichts.“
  - Ein Halbsatz hält fest, dass die alte Begründung nicht trug (Mutation „Löschaufrufe zuerst“ grün in `probe-runde2.mjs`).
  - Kein Code geändert.
- **Befund 2 („bis zu n“):** nichts getan (Brief Punkt 4).
- **Test** `scripts/test-tracker-umhaengen.mjs`:
  - Grundstand: Die Profile tragen erfundene Namen (Ziel B „ Bea Ziel “ mit Leerzeichen am Rand, alter Athlet A „Anna Alt“). Neue Option `nameB`.
  - B7 prüft den neuen Satz zu den doppelten wörtlich.
  - In B13 kommen je Abbruch (26 Fälle) neue Prüfungen dazu:
    - k=1/„fehler“: „nichts geschrieben, also keine Tage und kein „erneut wählen““.
    - Alle anderen 25 Fälle:
      - „nennt das Ziel im Auswahlfeld beim Namen“: der wörtliche Satz mit „Bea Ziel“, kein „Anna Alt“, kein „nachziehen“;
      - „nennt die geplanten Tage mit weiterer Einheit“: wörtlich „ 5 Tage sollten dabei eine weitere Einheit bekommen: Di, 01.12.26, Mi, 02.12.26, Sa, 05.12.26 und 2 weitere.“, dieselben fünf Tage wie B7b;
      - „Meldung sagt, was steht …“ verlangt jetzt „erneut wählen“.
  - B31b und B34 suchen jetzt „erneut wählen“ statt „erneut speichern“. Sonst wären sie still grün geworden.
  - Neu B37: Ziel ohne Namen (nur Leerzeichen) → „Im Auswahlfeld denselben Athleten erneut wählen:“, kein leeres „„““.
  - Gegenproben (Teil C):
    - neu „Kader ohne Namen gelesen“ (`select("id, active")`) → B13 „nennt das Ziel im Auswahlfeld beim Namen“ wird rot (für Punkt 1);
    - neu „Abbruchmeldung ohne die geplanten Tage“ (`const tage = "";`) → B13 „nennt die geplanten Tage …“ wird rot (für Punkt 2);
    - „erneut speichern auch bei weniger Zeilen“ und „Meldung ohne die Tage“ an den neuen Text angepasst.

Why:
- Nach einem Abbruch steht die Zuordnung noch auf A (Zuordnung zuletzt). Die Seite zeigt dann „Werte nachziehen“, und der Knopf zieht zu A. Der Satz muss also auf das Auswahlfeld und B zeigen. Das Auswahlfeld ruft die Aktion bei einer Änderung, A → B ist eine. Den Namen liest die Aktion aus derselben Abfrage, die ohnehin den Kader prüft. Damit gibt es keine zweite Quelle für den Namen und keine weitere Runde.
- Die Tage stehen vor dem ersten Schreiben fest (`verteileUmhaengen`). Nur die Abbruchmeldung des ersten Laufs kann sie vollständig nennen.
- Ein Sonderfall, nach Lesen der Abläufe: Ging die Antwort beim letzten Schritt (Zuordnung) verloren und wurde er doch ausgeführt, zeigt das Auswahlfeld nach dem Neuladen schon B. „B erneut wählen“ geht dann nicht, ist aber auch nicht nötig, denn alles steht. Der Satz bleibt kurz, wie der Brief verlangt. Ob er auf dem Bildschirm verwirrt, zeigt nur device.

Evidence:
- `TZ=UTC node scripts/test-tracker-umhaengen.mjs` → „319 Pruefungen ok (Tracker umhaengen; 561 gewollte Abbrueche protokolliert)“. Gelaufen am Endstand nach der letzten (Kommentar-)Änderung.
- `TZ=Europe/Berlin node scripts/test-tracker-umhaengen.mjs` → dieselbe Zeile.
- **Rot gegen die alte Aktion** (`git show HEAD:…zuordnung-actions.ts` → Scratch `zuordnung-actions-37cfce1.ts`; `TZ=UTC AKTION=<die Datei> node scripts/test-tracker-umhaengen.mjs`, Exit 1): „81 von 319 Pruefungen fehlgeschlagen“, Ausgabe in `rot-alte-aktion-3.txt` im Scratch. Rot waren:
  - B7 (alter Satz zu den doppelten);
  - in B13 je 25 Abbrüche: „Meldung sagt, was steht …“, „nennt das Ziel im Auswahlfeld beim Namen“, „nennt die geplanten Tage …“ (3 × 25 = 75);
  - B37;
  - 4 × „Gegenprobe … greift nicht“ (die Gegenproben brauchen den neuen Text).
  - Gerechnet: 1 + 75 + 1 + 4 = 81.
  - Grün blieb B13 k=1/„fehler“ „keine Tage und kein ‚erneut wählen‘“. Das ist gewollt: Diese Prüfung schützt vor einer zu breiten Bedingung.
- Die Gegenproben laufen am Endstand mit (in den 319 enthalten, alle grün). Jede verlangt, dass die genannte Prüfung rot wird.
- `node scripts/test-actionguard.mjs` → „OK – 99 Pruefungen gruen“. Die zwei Zeilen „Server-Action fehlgeschlagen: unbenannt Error“ davor sind gewollte Abbrüche des Tests.
- `node scripts/test-ladezeit.mjs` → „ok – Ladezeit-Ratsche haelt (88 Seiten, 274 Runden, 741 Abfragen, 336 ohne Riegel; …)“. Die Kaderabfrage bekam nur eine Spalte, keine Runde.
- `npx tsc --noEmit`: ohne Ausgabe, Exit 0.
- Leser und Aufrufer (grep über `src`, `scripts`):
  - `setNameMapping` rufen nur `NameMappingTable.tsx:79` und `:94` sowie der Test. Signatur und `MapResult` sind unverändert, die Seite zeigt `message` unverändert an.
  - `ERNEUT` gibt es nicht mehr. Es wurde nur in dieser Datei benutzt.
  - Den alten Satz „standen beim Ziel schon genau so“ fand der grep nur in der Aktion und im Test.
- Nicht gelaufen (Brief): `check.mjs`, `next build`, die lokale Datenbank, device. Auch `test-schreibpruefung.mjs` nicht (nicht im Brief; die Aktion hat keine neue Schreibstelle).

Questions raised:
- Für den Lead, device: Den Satz nach einem Abbruch auf dem Bildschirm sehen. Nur ein simulierter Abbruch zeigt, ob „Im Auswahlfeld „<Name>“ erneut wählen“ neben dem sichtbaren Knopf „Werte nachziehen“ klar genug ist. Den Knopf selbst habe ich nicht angefasst (frontend).
- Für docs, `ARCHITEKTUR.md`: Der Vorschlag aus Backend 2 gilt weiter. Neu ist nur, dass die Abbruchmeldung die geplanten Tage und das Ziel beim Namen nennt.
- Am Rand, nicht angefasst (älter als dieser Durchgang): Bei genau 1 Wert heißt es „1 bereits importierte Werte umgehängt“ und jetzt „1 Werte fallen weg“, ohne Einzahl. Falls gewünscht, eine Zeile je Satz. Class h, Wortlaut.
- Gesundheitsdaten: keine. Neu ist nur der Athletenname in der Rückmeldung an den Athletiktrainer der Mannschaft, der ihn im Auswahlfeld ohnehin sieht. Ins Server-Protokoll kommen weiter nur Vorgang und Code (`guard`). Im Test stehen nur erfundene Namen.

Blockers: none

Blocked tool calls: none. Kein Aufruf wurde verweigert. In meinen Scratch-Ordner habe ich `zuordnung-actions-37cfce1.ts` (alte Aktion für den Rot-Nachweis) und `rot-alte-aktion-3.txt` gelegt, dazu diesen Bericht. Der Test legt Kopien wie bisher in `os.tmpdir()/tracker-umhaengen-*` ab. Im Worktree sind nur die drei Dateien geändert (`scripts/test-tracker-umhaengen.mjs`, `src/app/admin/monitoring/tracker/zuordnung-actions.ts`, `src/lib/tracker/umhaengen.ts`). Nichts ist committet.

### Documentation

## Documentation report — ath-pz7.21

Did:
- `ARCHITEKTUR.md`, Abschnitt „GPS und Wochenbelastung“ (nach „Ist das ein echtes Datum?“): zwei neue Zeilen. (1) Umhängen von Tracker-Werten: `lib/tracker/umhaengen` (`verteileUmhaengen`, `schreibaufrufe`, `tageListe`) mit „doppelt“ (Teilmenge ODER symmetrisch gleich), kleinste freie Einheit höchstens 9, Bündel höchstens 150, nie etwas beim Ziel löschen, Zuordnung zuletzt, `setNameMapping`/`forgetNameMapping`, benannte Grenzen. (2) `lib/tracker/zuordnungAnzeige` (`zeilenAnzeige`, `bisZuWerte`, `frageText`, `summe`).
- `ARCHITEKTUR.md`, Zeile „Import: steht ein Wert der Datei schon so in der App“: `gleichGespeichert` und `waehleEinheit` ergänzt (Zeile galt sonst unvollständig, `gleichGespeichert` beantwortet jetzt auch das Umhängen).
- `ARCHITEKTUR.md`, Prüfwerkzeuge: eine Zeile für `test-tracker-umhaengen.mjs` und `test-tracker-zuordnung-anzeige.mjs` mit Grenzen.
- `docs/aenderungen.md`: eine Zeile (28.12.), Migration „nein“.
- `docs/fehlerarchiv.md`: eine Zeile, Muster „Halb umgestellt; Behauptung statt Rechnung“ (beide vorhandene Namen).
- `docs/grosses-update.md`: nicht geändert (siehe Why).

Why:
- Diff `b6546b7...HEAD`: 8 Dateien, keine unter `supabase/` → keine Migration, kein Schritt im Fahrplan. Die Berichte nennen nichts für die echte Datenbank außer Vermutungs-Abfragen (in den Berichten, keine Eingriffe).
- `docs/grosses-update.md` Z. 470–472 sagt, ein Umhängen „kann beim Ziel-Athleten die andere Einheit des Tages löschen“. Das gilt dort für den **alten Code** im Rückweg-Abschnitt und bleibt richtig; nicht geändert.
- Funktionsnamen gegen `src/lib/tracker/umhaengen.ts`, `zuordnungAnzeige.ts` und `lib/import/abgleich.ts` per grep geprüft (`MAX_EINHEIT` 9, `BUENDEL` 150, `gleichGespeichert`, `waehleEinheit` vorhanden).
- Zahlen im Fehlerarchiv stammen aus den Berichten (9 243 von 20 000; 1 200 gegen 300 → 1500; 319 Prüfungen, 561 Abbrüche; 3 000 Fälle). Nicht neu gerechnet, kein Test gelaufen (Maschine ausgelastet).
- Die „1 200 bei A, 300 beim Ziel“ ist ein Rechenbeispiel aus Critical 1, kein echter Datenstand.

Left for the lead:
- In `docs/aenderungen.md` steht „implementiert, wartet auf CI und Prüfung“ im Branch-Feld: nach Gate B bitte auf den Stand bringen (nur der Lead schreibt Ergebnis).
- Die Teststand-Zahl im Fehlerarchiv (319 Prüfungen) ist der Stand von Backend 3; falls später Änderungen kommen, nachziehen.

Task summary (draft for the user):
1. Zuordnungsseite (Betreuer, iPad/Desktop): Ein Tracker-Name einem anderen Athleten zuordnen hängt jetzt alle Werte dieses Namens in der Mannschaft mit um, auch über 1 000 Zeilen.
2. Hat das Ziel am selben Tag schon eine Einheit, bekommt die umgehängte eine zweite (höchstens 9); dieselbe Messung fällt als doppelt weg, beim Ziel wird nichts gelöscht.
3. Die Meldung nennt Zahlen und Tage; nach einem Abbruch steht dort, was passiert ist, und erneutes Wählen des Athleten macht es fertig.
4. Neu: Knopf „Werte nachziehen“ (Rückfrage „bis zu n“), „Vergessen“ nur bei gespeicherter Zuordnung, „unbekannt“ statt 0 bei Zählfehler. Keine Migration.
5. Offen: Handy zeigt den Knopf nur durch Wischen; gleichzeitige Aufrufe nicht geklammert; Zählung liest den ganzen Kader (ungemessen).

Questions raised:
- `scripts/ladezeit/budget.json` hebt `/admin/live/[dayId]` von 20 auf 22 Abfragen ohne Quelländerung dieser Aufgabe (Critical 2: kein verdecktes Zurückweichen, da `abfragen` keine Ratsche ist). Der Lead soll im Commit sagen, woher die Änderung kommt.
- `docs/befunde.md`: keine `B-…`-Zeile dieser Aufgabe geprüft; wenn eine Zeile zum Umhängen existiert, bitte Status dort nachtragen (nicht gesucht, da Brief es nicht nannte).

Blocked tool calls: none

Lead: Der hoehere Wert bei /admin/live/[dayId] in budget.json (20 auf 22 Abfragen) stammt aus ath-pz7.18; `--budget` schreibt den Ist-Stand aller Seiten.

### CI
GitHub startet keine Laeufe (Abrechnung), darum lokal am Endstand 7b15d8a, 28.12.2026: `tsc` 0; Testskripte 43 + 42 + 42 = 127 von 127, 0 rot; `next build` 0. Keine Migration.

**Sammelprobe, 28.12.2026:** ath-laz 62d57f6, ath-pz7.19 f52f361, ath-cs5 00d4e5a, ath-3uw ed250a4 und ath-pz7.21 7b15d8a in dieser Reihenfolge auf b6546b7 zusammengefuehrt (Wegwerf-Branch review/sammelprobe, 16eeab3). Konflikte nur in vier Dokumenten (`evidence/sammelprobe-28-12/aufloesen.py`). `tsc` 0, 129 von 129 Testskripten, `angriffe.mjs` 278 Proben, `next build` 0.

### Gate B
HG 28.12.2026 (Dialog): „Alle sechs freigeben (Recommended)“. Merge f64c2a8 in entwicklung, Stand gleich der Sammelprobe 6cd938b (tsc 0, 129/129, angriffe 296, pruefe 0, build 0).
