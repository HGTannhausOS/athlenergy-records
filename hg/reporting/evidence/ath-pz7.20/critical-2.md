## Critical review — ath-pz7.20
Reviewing: diff `b8ec1ca...HEAD` at 7f3731179f09015e58fbd90f69afb2b515b72c75, depth standard, round 2
Verdict: concerns

Die Fixes von Runde 1 halten. F1 und F2 sind an der echten Datei behoben (P1, P2 unten). In 20 000 Zufallsfolgen fand ich keine Reihenfolge, in der eine neue Meldung ein Zurücknehmen überholt, die Schlange stillsteht oder ein Zurücknehmen verloren geht, solange die Seite lebt. `dayHasLogs`, `applyTemplateDay` und `planSperre` sind überall richtig umgestellt, die Route prüft den Kopf vor der Anmeldung.

Übrig bleiben vier Befunde der Klasse h und keiner der Klasse a:
- eine Reihenfolge beim Verlassen, die kein T-Fall deckt;
- eine ungenannte Grenze;
- eine Zusage im Kopf, die das Testskript nicht hält (eigene Mutante überlebt);
- ein Satz bei `loadDayTemplate`, der an einem Tag mit zwei Einheiten nicht stimmt.

Findings:
  - `src/components/training/beginnWarteschlange.ts:427-438` (`verlassen`) mit `:277-320` (`senden`) — Problem: Ein Zurücknehmen, das selbst schon unterwegs ist, ging ohne `keepalive` hinaus. `verlassen` schickt es nicht noch einmal, denn `rueckSofort` nimmt nur Wartendes und `nachholen`. Das ist der Normalfall bei „Verwerfen“: Ist nichts unterwegs, geht das Zurücknehmen sofort (`planen(true)` → `senden(false)`) und ohne `keepalive` hinaus. Schließt der Athlet danach die Seite oder lädt sie neu, bricht der Browser diesen Abruf ab. Dass er das bei einem Abruf ohne `keepalive` tut, sagt die Fetch-Spezifikation; das weiß ich aus dem Gedächtnis, nachgelesen habe ich es nicht. Ob die Anfrage den Server schon erreicht hat, hängt vom Netz ab. Kam sie nicht an, steht die Sperre bis Mitternacht, obwohl nichts ungespeichert ist. Das ist dieselbe Folge wie bei F1, die Punkt 7 des Kopfs ausschließen will. Grenze 2 nennt nur „wartende“ Zurücknehmen; das unterwegs befindliche ohne `keepalive` nennt sie nicht. Beim Speichern ist es harmlos, weil `coreSave` die Beginne ohnehin löscht. · Trigger: Nach einer beantworteten Meldung „Verwerfen“, dann sofort Tab schließen, neu laden oder die App wegwischen (eine Navigation im Next-Router entlädt die Seite nicht). Nachgespielt (P3): `[M:A, Z:A,B]`, das Z ohne `keepalive`; nach zweimal `verlassen` steht der Stand bei `unterwegs: zuruecknehmen [A,B]`, `eilig 0`, und keine weitere Anfrage ging hinaus. · Fix: Jedes Zurücknehmen mit `keepalive` schicken, also in `senden` `keepalive: keepalive || e.op.art === "zuruecknehmen"`. Die Grenze von 64 KiB reicht: Ein Stück zu 100 Kennungen hat 3 929 Zeichen (Kopf von `beginnRoute.ts`). Alternativ in `verlassen` ein unterwegs befindliches Zurücknehmen eilig nachschicken; zweimal löschen ist harmlos. Dazu ein T-Fall „Verwerfen, nichts unterwegs, Verlassen → das Zurücknehmen trägt keepalive“. · Owner: frontend · Class: h — Erreichbar, aber die Folge ist eine Sperre zu viel bis Mitternacht, kein Datenverlust; F1 war aus demselben Grund h. · In diff: yes
  - `src/components/training/beginnWarteschlange.ts:71-80` (Grenze 1) — Problem: Grenze 1 nennt nur die ältere **Meldung**, die ein Zurücknehmen überholt. Das Spiegelbild bleibt ungenannt: Ein **Zurücknehmen** wird nach der Antwortfrist abgebrochen, das eilige ebenso wie das gewöhnliche (`ANTWORT_FRIST_MS`, 10 s). Es kann trotzdem beim Server ankommen, und zwar **nach** einer neuen Meldung derselben Übung, und löscht dann deren Beginn. Die Übung ist frei, während ungespeicherte Eingabe dasteht, bis ein Tastendruck nach `MERKEN_MS` neu meldet. F2 begrenzt das also auf höchstens 5 Minuten Tippen. Der Satz „Nicht mehr möglich ist, dass eine NEUE Meldung ein Zurücknehmen überholt: Sie wartet auf dessen Antwort oder Abbruch“ stimmt auf der Seite des Geräts. Nach dem Abbruch ist die Reihenfolge am Server aber nicht festgelegt. · Trigger: Verlassen mit einer Meldung unterwegs, das eilige Zurücknehmen hängt länger als 10 s (Funkloch), zurück in die App, Weitertippen an A. Nachgespielt (P4): `[M:A, Z:A(k, abgebrochen), Z:A, M:A]`. Die Reihenfolge am Server ist Netzsache und hier nicht nachgespielt. · Fix: In Grenze 1 benennen, als (c): „ein abgebrochenes Zurücknehmen kann nach einer neuen Meldung ankommen; dann ist die Übung frei, bis ein Tastendruck nach `MERKEN_MS` neu meldet“. Zu schließen ist das hier nicht, weil die Seite nicht weiß, ob es ankam. · Owner: frontend · Class: h — Wortlaut einer Grenze; der Fall braucht einen Abbruch nach 10 s und Weitertippen in diesem Fenster. · In diff: yes
  - `scripts/test-beginn-warteschlange.mjs` gegen `beginnWarteschlange.ts:351-361` (`rueckSofort`) — Problem: Kopf Punkt 7 sagt „Dazu gehören die gescheiterten Zurücknehmen (`nachholen`)“. Kein Fall prüft, dass `rueckSofort` die Nachzuholenden mitnimmt, solange noch eine Anfrage unterwegs ist. Meine Mutante X3 (`new Set(nachholen)` → `new Set()`, `nachholen.clear()` weg) lässt das Testskript grün: „GRUEN test-beginn-warteschlange: 170/170“. Die Folge der Mutante zeigt meine Probe (P5b): Beim zweiten Verlassen geht nichts hinaus, und stirbt die Seite, ist das Zurücknehmen verloren. · Trigger: Eine Meldung ist unterwegs, das eilige Zurücknehmen scheitert, die Seite geht ein zweites Mal in den Hintergrund und wird beendet. · Fix: ein T-Fall wie P5, also T24 bis zu einem zweiten `verlassen()` verlängern, mit der Erwartung `[M:A, Z:A,B(k), Z:A,B(k)]` und `eilig 1`. Dazu eine Mutante X3 mit der Vorhersage dieses Falls. · Owner: frontend · Class: h — Ein Prüfwerkzeug, das stärker sein könnte; der Code selbst ist richtig (P5b an der echten Datei). · In diff: yes
  - `src/app/admin/templates/actions.ts:1124-1128` und `:1148` (`loadDayTemplate` → `tagGesperrt` → `beginnSatz(name, "tag")`) mit `src/lib/blocks/belegung.ts:174` (`nurBegonnenUnter`, „mindestens ein Tag nur begonnen“) — Problem: Die Absage verspricht für einen Athleten „Ben hat heute mit diesem Training begonnen und noch nicht gespeichert. Gesperrt, bis Ben speichert oder verwirft, sonst bis Mitternacht.“ Das geschieht, sobald **eine** der gesperrten Einheiten nur begonnen ist. Trägt eine andere Einheit desselben Tags einen Eintrag, bleibt der Tag auch nach Bens Speichern gesperrt, und der Satz stimmt nicht. Neu in Runde 2 ist der innere Fall (`skippedNurBegonnen`, `:1144` und `:1148`). Er übernimmt die Regel der Vorprüfung aus Runde 1, die denselben Satz schon so wählt. Sammelsätze mit „eingetragen oder heute begonnen“ (`dortSteht`, `eingetragenOderBegonnen`) stimmen in diesem Fall; nur `beginnSatz` verspricht etwas. · Trigger: Ein Plan mit zwei Einheiten an einem Wochentag. Einheit 1 hat Ben heute gespeichert, Einheit 2 hat er begonnen. Der Trainer lädt eine Tagesvorlage mit zwei Einheiten auf diesen Tag. Das habe ich aus dem Quelltext abgeleitet und nicht als Probe gegen die Datenbank laufen lassen. Die anderen Aufrufer von `beginnSatz(…, "tag")` (`plans/actions.ts:849`, `:1299`, `:1853`) betreffen nach meinem Lesen eine einzelne Einheit; `copyDay` prüfe ich in `kopiereTage(…, "einheit")` nur am Namen. · Fix: `beginnSatz` nur, wenn **kein** gesperrter Tag einen Eintrag trägt, also `[...gesperrteTage].every(t => !b.eingetragen.has(t))`. Sonst „eingetragen oder heute begonnen“ (`eingetragenOderBegonnen(true)`) oder der alte Satz. Gilt für Vorprüfung und inneren Fall gleich. · Owner: backend (Aktion) · Class: h — Wortlaut; eine Sperre wird nicht falsch, nur ihre Dauer falsch angesagt. · In diff: yes

Class closed: nein. Offen bleibt für `test-beginn-warteschlange.mjs` eine Achse: das Nachholen gescheiterter Zurücknehmen beim Verlassen, während eine Anfrage unterwegs ist (Befund 3, X3 überlebt). Die Reihenfolge von Befund 1 ist keine Lücke der Kontrolle, sondern eine Lücke im Code, die kein Fall verlangt. Die Reihenfolge am Server (Befund 2) liegt unter dieser Schicht; diese Kontrolle kann sie nicht sehen. Sonst ist die Klasse an den Punkten geschlossen, die ich mutiert habe: X1, X6 und X11 fallen entweder im Testskript oder in meiner Probe auf, siehe unten.

Evidence:
- **Schlange, echte Datei, eigene Probe:** `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz720-crit2/critical/probe-schlange-2.mjs`. Sie lädt `beginnWarteschlange.ts` aus dem Worktree; Mutanten entstehen nur im Speicher. Ausgabe in `probe-schlange-2.txt` daneben, gekürzt:
  ```
  P1 [ 'M:A', 'Z:A(k)' ] {"unterwegs":{"art":"melden","uebungen":["A"]},"wartend":[],"eilig":1}
  P2 nach 1 min Tippen an A: [ 'M:A' ]
  P2 nach MERKEN_MS Tippen an A: [ 'M:A', 'M:A' ]
  P3 Verwerfen, dann Verlassen: [ 'M:A', 'Z:A,B' ] {"unterwegs":{"art":"zuruecknehmen","uebungen":["A","B"]},"wartend":[],"eilig":0}
  P4b nach Abbruch des eiligen: [ 'M:A', 'Z:A(k)', 'Z:A' ] abgebrochen: true {... "wartend":[{"art":"melden","uebungen":["A"]}],"eilig":0}
  P4d danach: [ 'M:A', 'Z:A(k)', 'Z:A', 'M:A' ]
  P5a nach dem Scheitern: [ 'M:A', 'Z:A,B(k)' ] {"unterwegs":{"art":"melden",...},"wartend":[],"eilig":0}
  P5b zweites Verlassen: [ 'M:A', 'Z:A,B(k)', 'Z:A,B(k)' ] {..."eilig":1}
  P6a beide eiligen gescheitert: [ 'M:U0', 'Z:100 ids(k)', 'Z:50 ids(k)' ]
  P6b Verlassen ohne etwas unterwegs: [..., 'Z:100 ids(k)' ], wartend: zuruecknehmen U100–U149 (ohne keepalive)
  P7b 150 gemeldet, Verwerfen, Verlassen: [ 'M:100 ids', 'Z:100 ids(k)', 'Z:50 ids(k)' ] eilig 2
  FUZZ echt: 20000 Laeufe, Verletzungen {"I1":0,"I1b":0,"I1c":0,"I2":0,"I3a":0,"I3":0}
  ```
  - Durchgespielte Reihenfolgen, wie im Brief verlangt:
    - P1 und P2 aus Runde 1;
    - Verlassen und Zurückkommen (P4, P5);
    - Verwerfen während einer Meldung (P1, P7);
    - Speichern auf einem zweiten Gerät (P2);
    - mehrfaches Verlassen (P3, P5, T23-artig);
    - gescheitertes und unbeantwortetes Zurücknehmen (P4, P5, P6);
    - mehr als 100 Übungen (P6, P7).
  - Die Zufallsfolgen ziehen aus 4 Übungen eine Folge von `begonnen`, `zuruecknehmen` (mit Neumeldung), `verlassen`, einer Antwort mit ok oder fehl auf eine offene Anfrage und Zeitsprüngen (100 ms, 500 ms, 2 s, `ANTWORT_FRIST_MS`, `MERKEN_MS`), 6 bis 19 Schritte lang. Danach lebt die Seite weiter, und alle Anfragen werden mit ok beantwortet. Invarianten:
    - I1: Keine neue Meldung geht hinaus, solange ein geschicktes Zurücknehmen derselben Übung offen ist.
    - I1b: Nach `zuruecknehmen` geht keine Meldung einer Übung hinaus, bevor ein Zurücknehmen dieser Übung geschickt wurde.
    - I1c: Kein nachgeholtes Zurücknehmen geht nach einer neueren Meldung hinaus.
    - I2: Jedes zurückgenommene X erscheint später in einem erfolgreich beantworteten Zurücknehmen.
    - I3a und I3: Nichts wartet, weder vor noch nach dem nächsten Tastendruck.
  - **Kann die Probe scheitern?** Sie hat die Mutanten erkannt, die ich ihr gegeben habe:
    - X1 (`eilig++` weg): I1 176, I3 362;
    - X6 (Nachholen hinten statt vorn): I1c 4 520;
    - X10 (Nachholen verworfen): I2 4 128;
    - X11 (`weiter()` nach eiliger Antwort weg): I3a 195;
    - je 3 000 Läufe.
    - Zuerst blieben X6 und X11 grün. Ich habe I1c und I3a ergänzt und danach die echte Datei neu laufen lassen: wieder 0.
- **Grenzen im Kopf (`:70-104`), je Punkt:**
  - 1 stimmt im Wortlaut. Das Spiegelbild fehlt (Befund 2).
  - 2 stimmt, P6b zeigt „nur die erste wartende“ wörtlich. Ein Stück von 100 Kennungen zählt dabei als eine Anfrage; 50 bleiben ohne `keepalive`. Das unterwegs befindliche Zurücknehmen fehlt in der Grenze (Befund 1).
  - 3 stimmt trivial.
  - 4 stimmt (P2, T28, T29).
  - 5 habe ich gelesen und nicht geprobt: `abgelehnt` wird vor der Merkfrist geprüft (`:386`) und nur durch `zuruecknehmen` geleert (`:415`).
  - 6 ist die Entscheidung des Leads zu F3; die Wirkung habe ich in Runde 1 gelesen, sie ist unverändert.
  - Die Verdrahtung in `TrainingDayView.tsx:1515-1536` ist unverändert. `begonnen` läuft in einem Effekt auf `[form, notes, beginnMeldet]`, also bei jedem Tastendruck. Darum greift der Verfall aus F2 auch in der echten Seite, nicht nur in der Schlange.
  - F2 „ab dem Absenden“: Gegen eine Zählung ab der Antwort ist der Unterschied durch `ANTWORT_FRIST_MS` auf höchstens 10 s von 300 s begrenzt (P8). Diese Mutante habe ich nicht gegen das Testskript laufen lassen.
- **Eigene Mutanten gegen das Testskript**, auf einer Kopie (`.../critical/kopie/`: `src`, `scripts`, `package.json`, `tsconfig.json`, `node_modules` verlinkt):
  - Grundlauf „GRUEN test-beginn-warteschlange: 170/170“.
  - **X3** (Verlassen nimmt `nachholen` nicht mit) → „GRUEN … 170/170“: **überlebt** (Befund 3).
  - **X6** (Nachholen hinten) → rot in T14 („der zweite Versuch kommt vor der Meldung: ist ["Z:A,B","M:X"]“), T24 und T26. Das sind die Prüfungen, die die Reihenfolge meinen. Dazu werden alle Gegenproben rot, weil der Grundlauf rot ist; die Gesamtzeile lautete „ROT … 132/170“.
  - Danach habe ich die Kopie zurückgesetzt: `diff` gegen das Original ohne Ausgabe.
- **`dayHasLogs`, `applyTemplateDay`:** Mechanisch gesucht mit `grep -rnE "dayHasLogs|applyTemplateDay(AtDate)?|applyTemplateToDayId|TagLaden|Sperrgrund"` über `src`, `supabase`, `scripts`, `ARCHITEKTUR.md`.
  - Aufrufer von `applyTemplateDay`: `templates/actions.ts:1135` (`!== "geladen"` / `=== "begonnen"`), `:1227` (`=== "geladen"`), `:1389` (`=== "geladen"`).
  - `applyTemplateDayAtDate` hat keinen Aufrufer.
  - `dayHasLogs` ruft nur `applyTemplateToDayId:203` (`if (sperre) return sperre;`). Das ist eine Wahrheitsprüfung auf `"eingetragen" | "begonnen" | null` und damit richtig: Beide Zeichenketten sind nicht leer.
  - `week-actions.ts` und `blocks/actions.ts` importieren aus dem Modul nur `getOrCreatePlanDayByDate`. In `blocks/actions.ts:1674` steht `applyTemplateDay` nur im Kommentar.
  - Keine Stelle prüft das Ergebnis noch auf Wahrheit. `Sperrgrund` in `lib/analytics/plausibel.ts:98` ist ein anderer, lokaler Typ ohne Verbindung.
- **`planSperre` gegen `planeMitErfasstenWerten`:**
  - `gesperrt` ist wie vorher jeder Plan mit einem Tag in `erfasst`, aus denselben zwei Lesungen (`tageDerPlaene`, `tagesBelegung` mit `heute`).
  - `nurBegonnen` ist eine Teilmenge davon und ändert nur den Wortlaut.
  - Die Aufrufer `deletePlan:312`, `deletePlans:379` und `deleteBlock:1599` sperren mit `.gesperrt` und `lockedPlans` genau wie vorher.
  - `planeMitErfasstenWerten` ist eine Hülle ohne Aufrufer in `src`.
  - `eingetragen ⊆ erfasst` gilt nach `belegungAus:146`.
- **Wortlaut:**
  - Nur Einträge, also `nurBegonnen = false`: Jeder alte Satz entsteht Zeichen für Zeichen wie vorher. Geprüft habe ich `dortSteht(false, *)`, `imPlanSteht(…, false)`, `uebersprungen(…, false)` (dieselben Teilsätze „mit Einträgen“ und „mit bestehenden Einträgen“), `archivePlans` („ mit Einträgen“) und `tagGesperrt(…, false)`.
  - Mit Beginn: Die Sammelsätze „eingetragen oder heute begonnen“ stimmen für jeden genannten Athleten, auch gemischt. Der Satz mit einem Namen bei `loadDayTemplate` stimmt nicht (Befund 4).
  - Der Satz im Frontend `BEGONNEN_BLEIBT` ist für Wochenkopie, Tag leeren und Vorlage auf Athleten wahr, weil dort auf Tagesebene gesperrt wird.
- **Route (`beginnRoute.ts:68-73`):** Die Reihenfolge ist 415 (Typ), dann `kopfZuGross` (413), dann `requireUser`. Eine Ziffernfolge ist Pflicht, „1e9“ und „viel“ werden übergangen. `test-beginn.mjs:377-378` prüft „Kopf zu groß, nicht angemeldet → 413 vor der Anmeldung“ samt „nicht gelesen“. Was 413 vor 401 verrät: nur, dass die Grenze 8 192 ist, nichts über ein Konto.
- `node scripts/check.mjs beginn` → „GRUEN – tsc und 2 Testskripte (16.9 s)“; `node scripts/check.mjs belegung` → „GRUEN – tsc und 1 Testskripte (6.5 s)“.
- Repo unberührt: `git diff --exit-code` ohne Ausgabe; `git status --untracked-files=all` → „On branch review/ath-pz720-crit2 / nothing to commit, working tree clean“, HEAD 7f37311.

Not checked:
- Die lokale Datenbank (laut Brief beim Lead): Rollenprobe, `angriffe.mjs`, `test-migrations.mjs`. `angriffe.mjs` habe ich nicht geöffnet.
- Wie sich ein Browser beim Entladen mit einem Abruf ohne `keepalive` verhält (Befund 1), und ob `keepalive` bei `pagehide` auf dem iPhone ausliefert: device bzw. ungeprüft.
- Die Reihenfolge am Server bei parallelen oder abgebrochenen Anfragen (Befund 2, Grenze 1).
- Die Mutanten der Worker habe ich nicht wiederholt. Meine Mutante X9 (Merkfrist ab der Antwort) habe ich nicht gegen das Testskript laufen lassen (siehe oben, höchstens 10 s).
- `next build`, die ganze Suite, die App (laut Brief).
- Wie die Meldungen und die vier Plantexte am Bildschirm aussehen: device.

Blocked tool calls: none. Ein eigener Fehler: Mein erster Aufruf der Probe mit `--nur-fuzz` und ohne Mutante scheiterte mit `TypeError: MUT[mutName] is not iterable`, weil die Probe den Schalter als Mutantennamen las. Das war keine Sperre. Ich habe die Probe berichtigt und neu laufen lassen.

Scratch (bleibt liegen, der Lead räumt auf): `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz720-crit2/critical/` mit `probe-schlange-2.mjs`, `probe-schlange-2.txt`, `kopie/` (Kopie mit Symlink `node_modules`, ohne env-Datei), `kopie-grund.txt`, `kopie-X3.txt`, `kopie-X6.txt` und diesem Bericht.

Für den Tracker (der Lead schreibt): Befunde 1 bis 3 als h, `group:beginn-sperre`, Größe S, `Files: src/components/training/beginnWarteschlange.ts, scripts/test-beginn-warteschlange.mjs`. Befund 4 als h, `group:sperre-wortlaut`, Größe S, `Files: src/app/admin/templates/actions.ts`. Alle vier liegen im Diff und lassen sich nach den Regeln in einem kleinen Durchgang beheben. Keiner blockiert.
