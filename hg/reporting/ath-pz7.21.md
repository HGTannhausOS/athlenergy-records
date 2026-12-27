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
