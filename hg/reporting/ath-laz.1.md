# Report — ath-laz.1

Plan: `hg/implementation_plan/ath-laz.1.md` · Branch: `task/ath-laz.1-dauer-anstrengung` (ab f64c2a8)

### Dispatched
- Planprüfung (critical, standard): concerns (F1 a, F3 b, zehn h), eingearbeitet (`evidence/ath-laz.1/planpruefung-1.md`)
- Backend 1

### Cross-agent adjustments
- Gate A vom Lead nach HGs Antwort „Ja, nach der Gegenprüfung (Recommended)“ (28.12.2026). Offen für HG, hält nicht auf: F5b.

### Specialist reports

## Backend report — ath-laz.1
Did:
- `src/lib/training/offeneSeite.ts`: neuer Abschnitt „DAUER UND ANSTRENGUNG DER EINHEIT (ath-laz.1)“ mit Kopf (Anlass, Regel, Grenzen).
  - Typen `Sitzung` (`duration_min`, `session_rpe`), `SitzungVonSeite` (dazu `basis?`, `vorschlag?`), `SitzungsZahl`, `SitzungsPlan`.
  - Reine Regel `planeSitzung(seite, gespeichert)`. Je Feld, verglichen nach Spaltenrundung (Dauer int, Anstrengung numeric(3,1), 0003):
    - Wert gleich Ausgangswert → das Gespeicherte bleibt, auch leer;
    - sonst gilt der Wert der Seite, auch geleert;
    - `vorschlag` (nur Dauer) gilt nur ohne gespeicherte Dauer;
    - Objekt oder Feld `basis` fehlt → Wert der Seite, wie vorher.
    - Liefert `endstand` (auf die Spalten gerundet), `schreiben` (Endstand ≠ Gespeichertes), die Zähler `geloescht`/`geaendert`/`auchEingetragen`, `vorschlagVerworfen` und `anstrengungUngesehen`.
  - `sitzungsFehler(plan)`: „Anstrengung nur mit positiver Dauer“, geprüft am Endstand und nur, wenn `schreiben` gilt (F2). Liefert `DAUER_FEHLT` (bisheriger Wortlaut) oder `DAUER_FEHLT_UNGESEHEN` (F5a). Dazu die Konstante `MEHRERE_SITZUNGEN` (F6).
  - Meldungen (F7) über den vorhandenen Satzbauer. `Zahl` hat jetzt die optionalen Felder `dauer`/`anstrengung`. `teile` kennt „die Dauer“ und „die Anstrengung“ und schreibt den Satzanfang groß; ab drei Teilen setzt es Kommas („2 Sätze, 1 Notiz und die Dauer“). Bis zu zwei Teilen bleibt der Wortlaut wie vorher. `geloeschtSatz`/`geaendertSatz`/`auchAngelegtSatz` laufen über einen gemeinsamen Helfer `ueber`. Neu sind `auchEingetragenSatz` („… inzwischen auch eingetragen; deine Fassung gilt.“) und `vorschlagVerworfenSatz` („Die Dauer aus der Uhr wurde nicht übernommen; die gespeicherte bleibt.“). Keine Meldung enthält Werte.
- `src/app/training/actions.ts` (`coreSave`):
  - Die Prüfung an den Feldern der Seite vor dem Lesen ist entfernt.
  - `training_sessions` wird als vierter Teil des vorhandenen `Promise.all` gelesen (`day_id`, `log_date`, als Liste), unabhängig von `texIds` (F4), geprüft mit `s.lies(…, "Dauer und Anstrengung lesen")`. Bei `sitzungSchreiben = false` wird weder gelesen noch zusammengesetzt noch geprüft.
  - Nach der Datumsprüfung und vor dem ersten Schreiben: mehr als eine Zeile → `MEHRERE_SITZUNGEN`, die ganze Speicherung wird abgelehnt, nichts geschrieben. Danach `planeSitzung` und `sitzungsFehler`.
  - Geschrieben wird nur bei `sitzung.schreiben`: Löschen und Anlegen wie bisher, kein `upsert` (F6).
  - `anyContent` rechnet mit dem Endstand.
  - `meldung` enthält die Sätze zu Dauer und Anstrengung in denselben Sätzen wie Sätze und Notizen. Der Text `...hinweisWenn(!datumOk || meldung !== "")` ist unverändert (test-actionguard prüft ihn).
  - `SessionEntry` ist jetzt `= Sitzung` (dieselbe Form). Neu: `SessionVonSeite = SitzungVonSeite`, Parameter von `saveDayLogs` und `saveDayLogsForPlayer`. `SaveResult` hat das neue Feld `sitzung?: Sitzung`.
- `scripts/test-einheit-datum.mjs`:
  - Teil H: 26 Fälle an der echten Aktion gegen den lebenden Stand, dazu 8 reine Prüfungen und 17 Gegenproben (`gegenprobeH`).
  - Rundenprüfung mit Stempel je Anfrage (`mitStempel`: Zahl der Antworten, die beim Absenden schon zurück waren).
  - Drei Erwartungen auf dem Betreuerweg tragen jetzt `sitzung: {null, null}` (siehe Evidence).

**Vertrag mit der Seite (für frontend, `src/components/training/`):**
- Die Seite schickt als 5. Argument von `saveDayLogs` / `saveDayLogsForPlayer` (Typ `SessionVonSeite` aus `@/app/training/actions`):
  - `duration_min: number | null` und `session_rpe: number | null`: wie heute, der Wert im Feld.
  - `basis?: { duration_min?: number | null; session_rpe?: number | null }`: der Ausgangswert je Feld, also was die Seite als gespeichert kennt; `null` heißt bekannt leer. Die neue Seite schickt immer beide Schlüssel.
    - Fehlt `basis`, oder ist es kein Objekt: beide Felder wie heute (der Wert der Seite gilt).
    - Fehlt nur ein Schlüssel (`undefined`): dieses Feld wie heute.
  - `vorschlag?: true`: die Dauer im Feld ist der Vorschlag der Uhr. Nur schicken, wenn `basis.duration_min` null ist und das Feld noch genau dem vorgeschlagenen Wert gleicht (F9). Sonst weglassen; nur `=== true` zählt.
  - Ohne `basis` und `vorschlag` speichert der Server wie bisher. `tsc` ist mit der heutigen Seite grün.
- Zurück kommt `SaveResult = { ok, message, hinweis?: true, sitzung?: { duration_min: number | null; session_rpe: number | null } }`:
  - `sitzung` ist der Endstand nach dem Speichern, gerundet wie die Spalte (Dauer ganzzahlig, Anstrengung eine Stelle).
  - Es kommt **nur bei `ok: true`** und nur, wenn der Server die Einheit gelesen hat: auf dem Betreuerweg immer, auf dem Athletenweg nur mit `collect_acwr`.
  - Fehlt `sitzung`: Feld und Basis nicht anfassen. Mit `collect_acwr` aus schreibt der Server Dauer und Anstrengung nicht.
- Neue Hinweissätze (mit `hinweis: true`, keine Werte), angehängt an „Training gespeichert.“:
  - „Die Dauer wurde inzwischen geändert; die neuere Fassung bleibt.“ (oder „Die Anstrengung …“, „Die Dauer und die Anstrengung wurden …“, gemischt mit Sätzen und Notizen in einem Satz);
  - „… wurde inzwischen gelöscht und nicht wieder angelegt.“;
  - „… wurde inzwischen auch eingetragen; deine Fassung gilt.“;
  - „Die Dauer aus der Uhr wurde nicht übernommen; die gespeicherte bleibt.“
- Neue Ablehnungen (`ok: false`, nichts geschrieben):
  - „Nicht gespeichert: Für diese Einheit ist inzwischen eine Anstrengung eingetragen; ohne Dauer zählt sie nicht. Lade die Seite neu.“ (F5a);
  - „Nicht gespeichert: Für diese Einheit sind Dauer und Anstrengung mehrfach gespeichert. Bitte melde das, damit es bereinigt wird.“ (zwei Zeilen);
  - „Nicht gespeichert. Dauer und Anstrengung lesen fehlgeschlagen: …“ (Lesefehler).
  - Der alte Satz „Bitte auch die Dauer (Minuten) eintragen, wenn du eine Anstrengung (RPE) angibst.“ kommt weiter, wenn die Seite die Anstrengung selbst so geschickt hat.

Why:
- Der Server entscheidet am gespeicherten Stand, mit denselben Wörtern und demselben Satzbauer wie bei Sätzen und Notiz (Vorbild ath-laz). Es gibt keine zweite Regel und keinen zweiten Satzbauer (F7).
- Prüfung am Endstand und nur beim Schreiben (F2): Eine Anstrengung zu einer gespeicherten Dauer, die die Seite nicht kannte, geht jetzt durch. Eine unveränderte Altzeile „Anstrengung ohne Dauer“ hält kein Speichern mehr auf.
- `anstrengungUngesehen` (Wert der Seite ≠ Anstrengung im Endstand) wählt den Satz F5a. Liegt die Anstrengung auf der Seite vor, auch unberührt, bleibt der alte Satz, weil die Person sie dann sieht.
- „Auch eingetragen“ wird nur gezählt, wenn das Gespeicherte nicht leer ist und weder dem Ausgangswert noch dem neuen Wert gleicht. Ein inzwischen geleertes Feld, das die Seite ändert, wird nicht gemeldet; das entspricht dem gelöschten Satz, den die Seite ändert.
- Der Endstand im Ergebnis (F3) erlaubt es der Seite, Feld und Ausgangswert ohne Neuladen zu setzen. Der Test „zweites Speichern mit dem Endstand: nichts geschrieben“ prüft diese Kette am Server.
- Zwei Zeilen: Ich habe den Plan wörtlich umgesetzt („nichts schreiben“) und lehne die ganze Speicherung ab, die Sätze eingeschlossen. Laut 0003 kann das nicht vorkommen; für die echte Datenbank ist es eine Vermutung (Abfragen in der Planprüfung, F6).
- Spaltenrundung im Endstand: Eine Dauer 45,4 aus einer selbst gebauten Anfrage wird als 45 gespeichert statt am int-Feld zu scheitern. Die Seite schickt `parseInt`, für sie ändert sich nichts.

Evidence:
- `TZ=UTC node scripts/test-einheit-datum.mjs` → exit 0, „einheit-datum: 342 Prüfungen bestanden (TZ=UTC).“
- `TZ=Europe/Berlin node scripts/test-einheit-datum.mjs` → exit 0, „342 Prüfungen bestanden (TZ=Europe/Berlin).“ (auch nach der letzten Änderung am Kopf erneut gelaufen).
- `GEGENPROBEN=1 TZ=Europe/Berlin …`: Bei jeder der 17 Gegenproben in H wird die genannte Prüfung rot (Konventionen C), zum Beispiel:
  - „Wert gleich Ausgangswert gilt doch“ → u. a. „H unberührt leer: Dauer und Anstrengung des Betreuers bleiben“;
  - „Einheit in eigener Runde gelesen“ (Lesen per `setTimeout` nach der ersten Runde) → nur „H Runde: … sechs Lesungen in einer Runde“;
  - „Prüfung auch ohne Schreiben“ → nur „H unveränderte Altzeile plus geänderter Satz …“;
  - „Prüfung erst nach den Sätzen“ → nur „H Dauer geleert neben ungesehener Anstrengung: nichts geschrieben“;
  - „Lesen nur mit Slots (F4)“ → die drei Warm-up- und Datumsfälle.
  Die vollständige Liste liegt in `/private/tmp/claude-501/s/667517930860/scratchpad/gegenproben-h.txt`.
- Teil H gegen die Aktionsdatei von HEAD (vor der Änderung, Kopie in Scratch, einmaliger Lauf, nicht im Repo): 28 H-Prüfungen rot, darunter „Anstrengung zu unberührter gespeicherter Dauer: gespeichert“ (Plan Backend 5 / F11b), „unberührt leer …“, „nur Warm-up …“, „Runde …“ und „Lesefehler …“. Grün bleiben vier Prüfungen zu unverändertem Verhalten: alte Seite 30, alter Satz zweimal, ohne Belastungsabfrage. Ausgabe: `/private/tmp/claude-501/s/667517930860/scratchpad/alt-lauf.txt`.
- Rundenzahl: Auf dem Athletenweg mit `collect_acwr` tragen alle sechs Lesungen vor dem ersten Schreiben denselben Stempel 0 (Tag, Slots, Sätze, Notizen, Maximalwerte, Einheit). Ohne `collect_acwr` bleibt es bei 5 Lesungen (Teil E, `RUNDE = 5`, unverändert grün).
- Geänderte Erwartungen: „Betreuer trägt morgen ein: frei“, „Betreuer stellt um und speichert sofort (alte Seite)“ und „… (neue Seite)“ wurden rot, weil das Ergebnis jetzt `sitzung: {duration_min: null, session_rpe: null}` trägt. Das ist die gewollte neue Antwortform (F3); die Erwartung ist ergänzt, die Prüfung selbst nicht abgeschwächt.
- `TZ=UTC` und `TZ=Europe/Berlin node scripts/test-slot-stand.mjs` → „OK – 198 Pruefungen gruen“ (beide).
- `test-e1rm-tausch.mjs` (beide TZ) → „OK – 172 Pruefungen gruen.“
- `test-selectall.mjs` (beide TZ) → „OK – 142 Pruefungen gruen“.
- `node scripts/test-actionguard.mjs` → „OK – 99 Pruefungen gruen“.
- `node scripts/test-schreibpruefung.mjs` → „OK – 49 Pruefungen gruen (586 Dateien, 1734 Funktionen; 48 Aktionsdateien, 0 Ausnahmen).“
- `npx tsc --noEmit` → ohne Ausgabe (grün), mit der heutigen Seite.
- Leser und Aufrufer, mechanisch gesucht (`grep` über `src`):
  - Geschrieben wird `training_sessions` nur in `actions.ts`.
  - Die Aktionen werden nur in `TrainingDayView.tsx:1772-1773` gerufen.
  - `SessionEntry` nutzt außerdem `lib/trainingDay.ts` (unveränderte Form).
  - Der alte Ablehnungssatz steht nur noch in `offeneSeite.DAUER_FEHLT`.
  - Die übrigen Leser (`admin/live/page`, `sessionStats`, `loadData`, `briefing/load`, `trainingDay`) lesen Zeilen; deren Form ändert sich nicht.
  - Eine Zeile mit beiden Werten leer bleibt jetzt stehen, wenn der Endstand leer ist (vorher gelöscht). Die App legt solche Zeilen nie an (Anlegen nur, wenn ein Wert nicht leer ist).
- Nicht gelaufen (laut Auftrag): `check.mjs`, `next build`, die lokale Datenbank. Zwei Testläufe habe ich zuerst mit `| tail -1` gestartet und für den Exitcode ohne Pipe wiederholt (beide exit 0).

Questions raised:
- F5b ist weiter offen für HG (aus dem Plan): Leert ein Betreuer die Dauer, während die Athletin inzwischen eine Anstrengung gespeichert hat: ablehnen (so gebaut, Satz F5a, nichts geht verloren) oder die Anstrengung mitlöschen?
- Zwei Zeilen je Tag und Datum: Gebaut ist, dass die ganze Speicherung abgelehnt wird, wie im Plan. Falls die Abfragen aus F6 auf der echten Datenbank Doppelzeilen zeigen, sollte der Lead entscheiden, ob nur Dauer und Anstrengung ausgelassen und die Sätze gespeichert werden.
- Datenschutz: Dauer und Anstrengung sind Belastungsdaten des Athleten. Keine Meldung, kein Protokoll und kein Test trägt reale Werte. Das Server-Protokoll bleibt bei Vorgang und Code (`guard`). Kein neues Bedenken.

Blockers: none

Blocked tool calls: none

Vorschläge für docs (nicht von mir geändert, gehört dem docs-Durchgang):
- `ARCHITEKTUR.md`, Zeile „Was schreibt das Speichern einer offenen Seite …“: ergänzen um „`planeSitzung` (Dauer und Anstrengung: je Feld Ausgangswert `basis`, gleich → Gespeichertes bleibt; Vorschlag der Uhr nur ohne gespeicherte Dauer; ohne `basis` wie vorher; geschrieben und geprüft nur bei Abweichung), `sitzungsFehler` (Anstrengung nur mit Dauer, am Endstand), Meldungen `auchEingetragenSatz`, `vorschlagVerworfenSatz`; `coreSave` gibt den Endstand als `sitzung` zurück“.
- In derselben Zeile ist die benannte Grenze „Dauer und Anstrengung schreibt `coreSave` weiter bei jedem Speichern (ath-laz.1)“ zu streichen.
- Übrig gebliebene Dateien: nur meine Scratch-Dateien unter `/private/tmp/claude-501/s/667517930860/scratchpad/` (außerhalb des Repos) und das Temp-Verzeichnis, das der Test selbst anlegt (`mkdtemp`, wie bisher). Keine Datei im Worktree außer den drei geänderten.

## Frontend report — ath-laz.1
Did:
- `src/components/training/slotStand.ts`: neuer Abschnitt „DAUER UND ANSTRENGUNG DER EINHEIT (ath-laz.1)“ mit Kopf (Anlass, Regel, Grenzen). Alle Regeln als reine Funktionen, ohne Import aus `@/`:
  - `dauerLesen`, `anstrengungLesen`: leer oder unlesbar ist `null`, nicht 0 (parseInt/parseFloat, Komma wie Punkt). `sitzungText`: Feldtext aus dem Stand.
  - `sitzungVonGespeichertem`: Feld, Ausgangswert und kein Vorschlag aus dem gespeicherten Stand (Start, Verwerfen, Nachziehen).
  - `sitzungAnfrage`: Wert und Ausgangswert je Feld (immer beide Schlüssel in `basis`), `vorschlag: true` nur, wenn der Ausgangswert der Dauer leer ist und das Feld noch genau dem gemerkten Vorschlag gleicht (F9). `sitzungIstVorschlag` ist dieselbe eine Antwort.
  - `sitzungAusEntwurf`: Entwurf MIT `sitzungBasis`: ein Feld gilt nur, wenn es von der Entwurfs-Basis abweicht, sonst der frische Stand; ein abweichendes bleibt mit der Entwurfs-Basis als Ausgangswert (so kann der Server „auch eingetragen“ sagen, F8). Ein Vorschlag im Entwurf fällt weg, wenn inzwischen eine Dauer gespeichert ist (F9-1). Entwurf OHNE (alle, die heute auf Geräten liegen): Dauer und Anstrengung nur, wenn beides nicht gespeichert ist, sonst der gespeicherte Stand (F1).
  - `sitzungNachNeuladen`: unberührte Felder ziehen nach, angefasste bleiben samt altem Ausgangswert, ein Vorschlag weicht einer inzwischen gespeicherten Dauer (F10, F9).
  - `sitzungNachSpeichern`: Feld und Ausgangswert aus dem Endstand `r.sitzung` des Servers, `null` ohne `sitzung` (dann nichts anfassen), nie der geschickte Wert (F3).
- `src/components/training/TrainingDayView.tsx` ruft sie:
  - Zwei Refs `sitzungBasis` und `vorschlagWert` (wie `basis`), Hilfen `sitzungFelder()` und `setzeSitzung()` (setzt Felder, Refs und `dauerAusUhr`).
  - `handleSave`: `const session = sitzungAnfrage(sitzungFelder())` statt `parseInt`/`num`; nach `ok`: `sitzungNachSpeichern(r.sitzung)` und `setzeSitzung`.
  - Entwurf: wiederherstellen mit `setzeSitzung(sitzungAusEntwurf(d, initialSession))` (ersetzt die zwei ungeprüften `typeof … === "string"`-Zeilen); schreiben mit `sitzungBasis` und `vorschlag` zusätzlich (`DRAFT_VERSION` bleibt 2: die Felder sind additiv, ein alter Entwurf geht den Weg ohne Ausgangswerte).
  - Neuer Effekt an `[initialSession.duration_min, initialSession.session_rpe]` (Werte, nicht Objekt), läuft nicht beim ersten Zeichnen (`vorigeSitzung`-Ref), sonst überschriebe er den Entwurf.
  - `discardDraft`: `setzeSitzung(sitzungVonGespeichertem(initialSession))`, Feld und Ausgangswert.
  - Uhr-Effekt merkt den Wert (`vorschlagWert.current = m`); `onDauer` im Abschluss und das Betreuerfeld vergessen ihn, sobald die Dauer angefasst wird (F9-3).
- `scripts/test-slot-stand.mjs`: neuer Abschnitt `regelnAthLaz1` mit 56 Prüfungen und 31 Gegenproben (`gegenproben1`), im selben Muster wie ath-laz (Kopie des Quelltextes mit genau einer Ersetzung, die genannte Prüfung MUSS rot werden). Die Seitenregel läuft zusammen mit der echten Serverregel `planeSitzung` (`laden(offeneSeite.ts)`), nicht gegen einen Nachbau.

Why:
- Der Plan verlangt alle Regeln als reine Funktionen in `slotStand.ts` und eine Textprüfung, dass die Ansicht sie ruft (F11). Der Vertrag im Bericht (Backend) gibt Form und Antwort vor; er hat gepasst, ich habe nichts am Server verlangt.
- Entwurf in der heutigen Form (F1): `entwurfSaetzeGelten(d.basis, …)` bejaht jeden Entwurf, darum eine eigene Regel für Dauer und Anstrengung. Der Test baut den Entwurf in genau der Form `{v:2, form, notes, duration, sessionRpe, curIdx, startzeit, basis}`.
- Beide Wege (Athlet, Betreuer `saveDayLogsForPlayer`) gehen durch dasselbe `handleSave`, beide schicken `basis`.

Evidence:
- `node scripts/test-slot-stand.mjs`: „OK – 285 Pruefungen gruen“, mit `TZ=UTC` und mit `TZ=Europe/Berlin`. Vorher 198 (Bericht Backend), die bestehenden Prüfungen und Gegenproben laufen unverändert grün.
- Gegenproben: Mit `SLOT_STAND_VERBOSE=1` die Liste der roten Prüfungen je Ersetzung gelesen, nicht nur den Exitcode. Jede der 31 neuen trifft die genannte Prüfung (198 + 56 + 31 = 285). Beispiele:
  - „Entwurf ohne Ausgangswerte: immer übernehmen“ (Zeile `return stand` gestrichen) → rot: „Entwurf heute, Dauer gespeichert …“, „Entwurf heute (leere Felder), 60 gespeichert, Athletin speichert: die 60 bleiben“, „… mit 45/7 …“, „… nur Anstrengung gespeichert …“, „Entwurf mit unlesbarer Basis …“.
  - „… nur an der Dauer geprüft“ → nur „Entwurf heute, nur Anstrengung gespeichert: Dauer aus dem Entwurf kommt nicht“.
  - „Vorschlag ohne Prüfung des Ausgangswerts“ → nur „Dauer vorher gespeichert, geleert, dann setzt die Uhr 47 …“ (F9-2).
  - „nach dem Speichern der geschickte Wert“ (gibt `null`) → „Kette: Vorschlag 47, inzwischen 60, Speichern, zweites Speichern …“ plus zwei weitere.
  - „Neuladen: Vorschlag weicht nicht“ → nur „Neuladen: Vorschlag neben inzwischen gespeicherter Dauer weicht ihr“.
  - „Anfrage ohne Ausgangswert“ (Schlüssel `basis` gestrichen) → zehn Prüfungen rot, u. a. „unberührt: der Server behält … (30 -> 60)“. Vier Prüfungen brachen an der kaputten Kopie zunächst ab (`undefined.duration_min`): Eine abgestürzte Prüfung zählt als nicht rot und meldet sich im Lauf („ABSTURZ in Gegenprobe“); ich habe die betroffenen Prüfungen nullsicher gemacht, bis alle Gegenproben ihre Prüfung rot sahen.
  - Ansicht: je eine Gegenprobe pro Textstelle (Speichern, Nachsetzen nach dem Speichern, Entwurf lesen, Entwurf schreiben, Nachziehen, Verwerfen, Vorschlag merken, Betreuerfeld vergisst ihn).
- Der Kettenfall aus F3 (Vorschlag 47, inzwischen 60, Speichern, zweites Speichern ohne Neuladen) läuft gegen `planeSitzung`: 60 bleibt, das zweite Speichern schreibt nichts (`schreiben: false`), keine zweite Meldung.
- `TZ=UTC node scripts/test-einheit-datum.mjs` → „342 Prüfungen bestanden (TZ=UTC)“; `TZ=Europe/Berlin …` → „342 Prüfungen bestanden (TZ=Europe/Berlin)“. Die Zeilen „Server-Action fehlgeschlagen: saveDayLogs lesen / ohne-code“ in der Ausgabe sind das Protokoll der Fehlerfälle des Tests, kein Fehler.
- `node scripts/test-actionguard.mjs` → „OK – 99 Pruefungen gruen“.
- `node scripts/test-design.mjs` → „ok – Design-Ratsche haelt … alle 277 Farbklassen haben eine CSS-Regel“ (keine neuen Klassen, keine neuen Styles).
- `npx tsc --noEmit` → ohne Ausgabe (grün).
- Nicht gelaufen (laut Auftrag): `check.mjs`, `next build`, Dev-Server, lokale Datenbank. Nur Textprüfungen zeigen, dass die Ansicht die Regeln ruft; ob Formular, Entwurf, Neuladen und Server in der Seite wirklich zusammenspielen, zeigt nur die Messung im Browser (Device-Check 1 bis 4). Bewusst nicht abgedeckt: ein Eintippen zwischen Absenden und Antwort (siehe unten).

Verhalten, das sich gegenüber heute unterscheidet (alles klein, bitte bei der Messung ansehen):
- Ein unlesbares Anstrengungsfeld („abc“) schickt jetzt `null` statt `0` (`num` gab 0). Das Feld ist ein Dezimal-Eingabefeld; die Folge ist kleiner als vorher, weil 0 nie ein Wert war (Satz 2).
- Nach dem Neuladen zeigt ein wiederhergestellter, nicht angefasster Vorschlag der Uhr wieder den Hinweis „aus der Zeit im Training“ (`dauerAusUhr` wird aus dem gemerkten Vorschlag gesetzt, nicht mehr nur im Abschluss). Das ist der bereits vorhandene Hinweis, kein neuer Text und kein neuer Stil; vorher sah der Vorschlag nach dem Neuladen wie eine Eingabe aus (Plan, Context). Sonst ändert sich nichts Sichtbares außer der Meldung des Servers.
- Der Endstand des Servers ersetzt nach dem Speichern Feld und Ausgangswert. Hat jemand zwischen Absenden und Antwort in Dauer oder Anstrengung getippt, wird das mit dem Endstand überschrieben (dirty ist danach ohnehin false, so war es schon für die Sätze). Benannt, nicht gebaut.
- Ein Feld mit unlesbarem Text neben einer gespeicherten Dauer (z. B. „abc“ statt 60) gilt als geleert und löscht sie, wie jedes angefasste Feld; im Eingabefeld (`inputMode="numeric"`) ist das schwer zu erreichen.

Questions raised:
- Keine an den Lead. Zu F5b (Betreuer leert die Dauer neben einer neuen Anstrengung: ablehnen oder mitlöschen) hat die Seite nichts zu entscheiden; der Server lehnt mit dem Satz aus F5a ab, die Seite zeigt ihn über das vorhandene `Feedback`.
- Datenschutz: Dauer und Anstrengung sind Belastungsdaten von Athleten. Der Entwurf im localStorage trägt jetzt zusätzlich deren Ausgangswerte (`sitzungBasis`), also dieselben Werte, die er als Feldtext schon trug, auf demselben Gerät. Kein Test, keine Meldung und kein Protokoll trägt reale Werte. Kein neues Bedenken.

Blockers: none

Blocked tool calls: none

### Review

## Critical review — ath-laz.1
Reviewing: diff at b0c41935d0722afcd074e461e367fb3c2281de9d (`git diff f64c2a8...HEAD`), depth standard, round 1
Verdict: concerns

Findings:
  - src/components/training/TrainingDayView.tsx:1840-1843 (dazu 3469-3493 Betreuerfelder, `modus/Abschluss.tsx:140-169`) — Problem: Nach dem Speichern setzt `setzeSitzung(sitzungNachSpeichern(r.sitzung))` Dauer und Anstrengung auf den Endstand des Servers, ohne zu prüfen, ob das Feld seit dem Absenden noch den geschickten Text trägt. Die Felder sind während des Speicherns nicht gesperrt: Weder die beiden Eingaben der Betreuer-Erfassung noch Dauer/`RpeFeld` im Abschluss haben ein `disabled`, nur die Knöpfe hängen an `saving`/`speichert`. Was zwischen Absenden und Antwort getippt wird, ersetzt der Endstand ohne ein Wort, und `setDirty(false)` nimmt danach auch „Ungespeicherte Eingaben“ und die Warnung beim Verlassen weg. Vorher blieb der getippte Wert im Feld stehen und ging mit dem nächsten Speichern mit, weil die Seite beide Felder immer schickte. Auf der Betreuerseite (iPad, kein Selbstauslöser) ist das ein Rückschritt. Im Abschluss des Athleten war der Wert auch vorher praktisch verloren, denn nach `gespeichert` kommt `Fertig`. Die Aussage im Frontend-Bericht „so war es schon für die Sätze“ stimmt nur für `dirty`. Bei den Sätzen wird das Formular nach dem Speichern nicht ersetzt, und `basisNachSpeichern` rechnet mit dem GESCHICKTEN `f` (Z. 1830-1836). Ein in der Zwischenzeit getippter Satz bleibt also stehen und gilt beim nächsten Speichern als geändert. · Trigger: Betreuer in Live tippt „60“ in Dauer, drückt „Training speichern“, tippt während „Speichern…“ (mindestens zwei Runden: Lesen, Schreiben, Datum) eine Anstrengung 7. Die Antwort kommt mit `sitzung: {60, null}`, das Feld zeigt danach leer, nichts ist ungespeichert markiert, und die 7 ist weg. · Fix: Den Stand der Felder beim Absenden festhalten (der Text, aus dem `sitzungAnfrage` gerechnet wurde) und nach der Antwort je Feld vergleichen. Ist das Feld unverändert, setzt man Feld und Ausgangswert aus dem Endstand. Ist es seitdem angefasst, bleibt der Text stehen und nur der Ausgangswert kommt aus dem Endstand, dazu `dirty` bleibt true. Für den aktuellen Text braucht es einen Ref, der die letzte Fassung von `duration`/`sessionRpe` hält, weil die Funktion nach dem `await` die alten Werte sieht. Die Rechnung gehört als reine Funktion nach `slotStand.ts` (z. B. `sitzungNachSpeichern(endstand, geschickt, aktuell)`), dazu eine Prüfung mit Gegenprobe in `test-slot-stand.mjs`. Dieselbe `dirty`-Frage gilt für Sätze und Notizen: Sie ist älter als ath-laz.1 und wird nur genannt. · Owner: frontend · Class: a — Ein Betreuer erreicht es auf dem gewöhnlichen Weg der Live-Erfassung: Eine Eingabe verschwindet ohne Meldung, die vorher stehen blieb und mitgespeichert wurde (enges Zeitfenster, aber kein konstruierter Weg). · In diff: yes
  - scripts/test-slot-stand.mjs (Abschnitt 8 „Die Ansicht ruft es“) gegen src/components/training/TrainingDayView.tsx:1611-1617 — Problem: Die Textprüfungen sehen nur, ob ein Aufruf als Text vorkommt, nicht, ob er unter der richtigen Bedingung steht. Tragend und ungeprüft ist die erste Zeile des Nachzieh-Effekts: `if (v.d === initialSession.duration_min && v.r === initialSession.session_rpe) return;` samt der Fortschreibung von `vorigeSitzung`. Ohne sie läuft der Effekt beim ersten Zeichnen direkt nach dem Wiederherstellen des Entwurfs (beide Effekte im selben Commit, Wiederherstellen zuerst, Z. 1328 vor 1611). `sitzungFelder()` liest dann die Feldtexte des ersten Zeichnens (gespeicherter Stand) neben dem Ausgangswert, den das Wiederherstellen gerade in den Ref geschrieben hat. Beispiel: Entwurf „50“ mit Ausgangswert leer, gespeichert leer. Der Effekt sieht das Feld als „“, also unberührt, und setzt „“. Die 50 des Entwurfs sind weg. Bei gespeicherten 60 und Entwurfs-Ausgangswert leer bleibt „60“ mit Ausgangswert leer stehen, und das nächste Speichern schickt 60 als Änderung. Keine der acht Textprüfungen und keine Gegenprobe wird dabei rot: Die Prüfung „zieht nach dem Neuladen an den Werten nach“ sucht nur den Aufruf und das Abhängigkeitsfeld. Ebenso bliebe grün, wenn `if (nach) setzeSitzung(nach);` außerhalb von `if (r.ok)` stünde. · Trigger: Gegenprobe (beschrieben, nicht gelaufen): die Zeile `if (v.d === … ) return;` in einer Kopie der Ansicht streichen, `test-slot-stand.mjs` bleibt grün. · Fix: Eine Textprüfung auf genau diese Bedingungszeile und auf `vorigeSitzung.current = { d: initialSession.duration_min, r: initialSession.session_rpe };` mit je einer Gegenprobe, die sie streicht. Besser: Die Entscheidung „nachziehen oder nicht“ als reine Funktion in `slotStand.ts` (vorige Werte, neue Werte → ja/nein), mit Prüfung und Gegenprobe, und die Ansicht ruft nur diese. Dazu eine Textprüfung, dass `sitzungNachSpeichern` innerhalb des `if (r.ok)`-Blocks steht. · Owner: frontend · Class: h — Der Code ist heute richtig, aber die Kontrolle könnte stärker sein: Ein späterer Eingriff an dieser Zeile ginge ohne rotes Ergebnis durch, und ath-pz7.20/ath-a13 ändern dieselbe Datei als Nächstes. · In diff: yes

Class closed: n/a

Evidence:
- **Getipptes zwischen Absenden und Antwort** (Punkt 1 des Auftrags): `handleSave` (TrainingDayView.tsx:1779-1858) liest `sitzungFelder()` vor dem `await`. Nach `r.ok` folgen `setzeSitzung(nach)`, `setDirty(false)`, `clearDraft()` und `router.refresh()`. Gesperrt sind nur die Knöpfe (Z. 3534, 3544; Abschluss.tsx:203, 218), nicht die Felder (Z. 3469-3493; Abschluss.tsx:140-169). Vorher: Das Feld blieb nach dem Speichern unberührt, `router.refresh` zog nichts nach, und das nächste Speichern schickte den Text. Damit blieb der Wert erhalten, nur `dirty` stimmte nicht. → Befund 1.
- **`initialSession`**:
  - Erstes Zeichnen: `useState(() => sitzungVonGespeichertem(initialSession)…)`, der Ausgangswert im Ref, `vorigeSitzung` auf die ersten Werte. Der Nachzieh-Effekt kehrt beim ersten Commit zurück.
  - Entwurf in derselben Runde: Das Wiederherstellen (Z. 1367) schreibt Felder und Refs, der Nachzieh-Effekt tut wegen der Wächterzeile nichts. Das stimmt, hängt aber allein an dieser Zeile (Befund 2).
  - Neuladen direkt nach dem Speichern: `setzeSitzung(nach)` setzt Felder und Ausgangswert auf den Endstand. Das neue `initialSession` hat dieselben Werte. Der Effekt läuft, weil sich die Werte gegenüber dem vorigen `initialSession` geändert haben, und `sitzungNachNeuladen` sieht beide Felder als unberührt. Es ändert sich nichts, und die Basis stimmt.
  - Zweites Speichern ohne Neuladen: Die Basis ist der Endstand. Die Kette (Vorschlag 47, inzwischen 60, zweimal speichern) prüft `test-slot-stand.mjs` gegen die echte `planeSitzung`.
  - Zwei Einheiten an einem Tag sind zwei `training_days` und damit zwei Routen `/training/[dayId]` bzw. `/admin/live/[dayId]`. Für jede Einheit gibt es ein Datum (`datumDerEinheit`, trainingDay.ts:73), und das Speichern liest je `day_id` + `log_date`. Ein Wechsel der Einheit wechselt den dynamischen Abschnitt, und Next hängt die Seite dann neu ein. Das ist Framework-Verhalten, nicht am Bildschirm geprüft. Ohne neues Einhängen ändert sich `logDate` nur bei einer Einheit im Einheiten-Plan, die über Mitternacht offen ist (`logged_date` leer, `heute` wechselt). Dann zieht der Effekt unberührte Felder auf das neue Datum, und angefasste behalten ihren alten Ausgangswert, wie bei einem Betreuer-Eintrag. Kein Befund.
- **Alter Entwurf ohne Ausgangswerte** (Punkt 3): `sitzungAusEntwurf` (slotStand.ts) gibt bei gespeicherter Dauer oder Anstrengung den gespeicherten Stand zurück. Eine damals getippte, nie gespeicherte Eingabe fällt weg, ohne dass es jemand erfährt. `restored`/`dirty` hängen nur an Sätzen (TrainingDayView.tsx:1385-1395). Steht neben dem Verwerfen ein wiederhergestellter Satz, sagt der Hinweis „Nicht gespeicherte Eingaben wiederhergestellt“, obwohl die Dauer/Anstrengung des Entwurfs fehlt. Der Plan nimmt das ausdrücklich hin (Frontend 2: „sonst das Gespeicherte“; Planprüfung F1, Fix-Vorschlag dort genau so), und der Kopf in `slotStand.ts` nennt es als GRENZE. Es betrifft nur Entwürfe, die vor dem Ausrollen geschrieben und danach nicht mehr angefasst wurden: Jeder neu geschriebene Entwurf trägt `sitzungBasis`. Kein Befund. Wer dem Athleten einen Satz zeigen will, entscheidet das als Lead oder HG, nicht als Fehler.
- **`coreSave` ohne Änderung** (Punkt 4): Es gibt kein frühes Ende. Ohne Abweichung liefert `planeSitzung` `schreiben: false`, `sitzungsFehler` gibt `null`, und an `training_sessions` wird nichts geschrieben (Test „H nichts geändert“ mit Gegenprobe „immer geschrieben“). Das Ergebnis trägt den Endstand gleich dem Gespeicherten. Alle frühen Rückgaben (`Kein Trainingstag`, Datum, `MEHRERE_SITZUNGEN`, `sitzungsFehler`, `PLAN_GEAENDERT`) liegen vor dem ersten Schreiben und tragen `ok: false` ohne `sitzung`, und die Seite fasst dann nichts an (`if (r.ok)`).
  - Betreuerweg: `saveDayLogsForPlayer` ohne `sitzungSchreiben`, also wird immer gelesen und der Endstand geliefert, wie vorher geschrieben. Bei verborgenen Feldern (collect_acwr aus) schickt die Seite den geladenen Stand mit Ausgangswert, und der Server behält ihn.
  - Athletenweg ohne collect_acwr: Die Antwort ist `{data: [], error: null}` ohne Lesen, `sitzung = null`, nichts geschrieben, kein `sitzung` im Ergebnis. `anyContent` ergibt `undefined != null` → false, wie vorher mit genullter Sitzung. Den Fall prüft Test „H ohne Belastungsabfrage“ mit Gegenprobe.
- **Runden, Meldungen, Protokoll** (Punkt 5): Das Lesen ist der vierte Teil desselben `Promise.all` (actions.ts:214-237), unabhängig von `texIds`. Test „H Runde …“ stempelt jede Anfrage, und die Gegenprobe (Lesen per `setTimeout`) lässt laut Bericht genau diese Prüfung rot werden. Geschrieben wird nur bei `schreiben`: Ohne Änderung sind das zwei Anfragen weniger als vorher (Löschen und Anlegen fielen bisher bei jedem Speichern an).
  - Meldungen: Alle neuen Sätze sind Konstanten oder kommen aus `teile` mit Zählern (offeneSeite.ts, `ueber`, `auchEingetragenSatz`, `vorschlagVerworfenSatz`, `DAUER_FEHLT*`, `MEHRERE_SITZUNGEN`) und tragen keinen Wert.
  - Protokoll: `actionGuard.ts:351` protokolliert nur Vorgang und Code. Der Lesefehler hängt `error.message` von PostgREST an, wie jede `s.lies`-Meldung. Bei einem SELECT steht darin kein Zeilenwert.
  - Im Entwurf (localStorage) steht zusätzlich `sitzungBasis`: dieselben Werte, die als Feldtext schon dort standen, auf demselben Gerät (ath-a13 ist die Aufgabe dazu).
- **RLS**: Das neue Lesen läuft mit dem Nutzer-Client (`sessions_select` = `lesbare_spieler()`, 0153). Das ist dieselbe Leseregel wie beim Laden der Seite (trainingDay.ts:109-114). Server und Seite sehen also denselben Stand, und das neue Lesen schafft keine neue Lücke.
- **Regel des Servers** (Plan-Critical 1-4), Zeile für Zeile gelesen (`planeSitzung`, offeneSeite.ts):
  - Betreuer ändert nur die Dauer, Athlet nur die Anstrengung → beides steht. So läuft „H Zusammensetzen“ in beiden Reihenfolgen.
  - Ein geleertes Feld (`wert` null ≠ `b`) gilt als Änderung. Ein unberührtes leeres Feld (null === null) behält das Gespeicherte, auf der Seite wie auf dem Server, weil beide Seiten mit demselben Lesen arbeiten (`dauerLesen`/`anstrengungLesen` bzw. `sitzungsWert` mit Spaltenrundung).
  - Scheitert das Lesen, wirft `s.lies` vor dem ersten Schreiben. Die Gegenprobe „Lesefehler verschluckt“ trifft den benannten Test.
  - Den Vorschlag nimmt der Server nur ohne gespeicherte Dauer.
  - Die Prüfung „Anstrengung nur mit Dauer“ läuft am Endstand und nur bei `schreiben`.
- **Tests** (Punkt 6):
  - Backend: 17 Gegenproben in `gegenprobeH`. Jede hat Ersetzungstext und erwarteten Testnamen, und `ladeMit` meldet „greift nicht“, wenn der Text fehlt. Den Lauf mit `GEGENPROBEN=1` hat der Backend-Bericht festgehalten. Ich habe ihn nicht wiederholt (Auftrag: kein Testlauf, Maschine unter Last).
  - Frontend: 31 Gegenproben mit `einmal` (bricht ab, wenn der Ersetzungstext nicht genau einmal vorkommt) und `rot.includes(soll)`. Ein Absturz zählt als nicht rot. Die Gegenproben selbst haben Zähne.
  - Die Textprüfungen der Ansicht können einen Aufruf, der da ist, aber unter falscher Bedingung steht, nicht sehen → Befund 2.
  - Zwei Erwartungen sind neu geformt (`okBetreuer` mit `sitzung: {null, null}`): Dort ist das neue Feld ergänzt, die übrigen Felder sind gleich geblieben. Das ist keine Abschwächung.

Not checked:
- Kein `check.mjs`, kein `tsc`, kein `next build` und keine Gegenprobe ausgeführt (Auftrag: Maschine unter Last). Die beiden Befunde stehen aus dem Lesen. Die Gegenprobe zu Befund 2 ist beschrieben und nicht gelaufen.
- Die lokale Datenbank nicht angefasst (Auftrag).
- Wie es aussieht (Hinweis „aus der Zeit im Training“ nach dem Neuladen, Meldungstexte im Abschluss): Das gehört zum Device-Durchgang.
- Ob Next die Seite beim Wechsel von `[dayId]` wirklich neu einhängt, ist nicht am Bildschirm geprüft. Der Device-Schritt dafür wäre: in der Live-Erfassung von Einheit A (Dauer getippt, nicht gespeichert) zu Einheit B wechseln, dort muss die Dauer von B stehen.
- Das Teil-Scheitern zwischen „Alte Dauer und Anstrengung entfernen“ und „… speichern“ (Löschen gelungen, Anlegen gescheitert) ist so alt wie das Löschen-und-Anlegen. Die Meldung sagt, was erledigt ist. Nicht weiter verfolgt.
- Statistik und Ladezeit: Es ändert sich keine Kennzahl und kein Seitenlader. `zaehle.mjs` nicht gelaufen.

Blocked tool calls: none

## Frontend report — ath-laz.1 (Durchgang 2)

Did:
- `src/components/training/slotStand.ts`
  - `sitzungNachSpeichern(endstand, geschickt, aktuell)` rechnet jetzt je Feld mit drei Ständen (geschickter Text, aktueller Text, Endstand) und gibt `{ felder, offen } | null` zurück. Steht im Feld noch der geschickte Text, kommen Feld und Ausgangswert aus dem Endstand. Wurde es seitdem angefasst, bleibt der Text stehen, der Ausgangswert kommt aus dem Endstand, `offen` ist true, der vorgeschlagene Wert entfällt. Liest sich der neue Text wie der Endstand (zurückgetippt, oder ein anderer trug dasselbe ein), ist nichts offen. Der Ausgangswert kommt immer aus dem Endstand, nie aus dem geschickten Wert (F3 bleibt).
  - Neu `eingabenGeaendert(geschickt, aktuell)`: derselbe Vergleich für Sätze und Notizen (`gleicherSatz`, Zeilenzahl, Notiztext, Übung nur auf einer Seite). Das waren nur wenige Zeilen, daher mit erledigt.
  - Neu `sitzungMussNachziehen(vorige, neu)`: die Wächterzeile des Nachzieh-Effekts als reine Funktion (Vergleich nach Wert, 0 und leer sind verschieden).
- `src/components/training/TrainingDayView.tsx`
  - Neuer Ref `eingabenJetzt` (Form, Notizen, Dauer, Anstrengung), bei jedem Zeichnen nachgeführt, weil `handleSave` nach dem `await` nur die Werte von vor dem Absenden sieht.
  - `handleSave`: `felderGeschickt = sitzungFelder()` vor dem Senden. Im `if (r.ok)`-Block wird `sitzungNachSpeichern(r.sitzung, geschickt, jetzt)` gerechnet und `offen` aus diesem Ergebnis oder aus `eingabenGeaendert({ form: f, notes }, jetzt)` gebildet. Dann `setGespeichert(!offen)`, `setDirty(offen)`, `if (!offen) clearDraft()`. Ein zwischendurch getipptes Feld bleibt also stehen, gilt weiter als ungespeichert, die Warnung beim Verlassen bleibt, der Entwurf wird nicht verworfen.
  - Nachzieh-Effekt: die Wächterzeile ruft `sitzungMussNachziehen`.
- `scripts/test-slot-stand.mjs`: bestehende Prüfungen auf die neue Rückgabe umgestellt (Hilfsfunktion `nachSp`). Neu: Abschnitt 9 (10 Prüfungen zu Dauer, Anstrengung und Server-Folge, dazu 9 zu `eingabenGeaendert`), Abschnitt 10 (5 Prüfungen zu `sitzungMussNachziehen`, 3 Textprüfungen zur Ansicht). 26 neue Gegenproben (gezählt in der Liste, die Zahl der Prüfungen ist 338 im Lauf).

Why:
- Befund 1 (Klasse a): Felder sind beim Speichern nicht gesperrt, der Endstand überschrieb Getipptes ohne Meldung und `setDirty(false)` nahm die Warnung weg. Die Rechnung steht rein in `slotStand.ts`, wie die Prüfung verlangt; die Ansicht holt nur den Stand von jetzt aus einem Ref.
- `dirty` für Sätze und Notizen: derselbe Vergleich, wenige Zeilen, deshalb nicht liegen gelassen. Das war älter als ath-laz.1 und wirkt jetzt auch bei den Sätzen.
- Befund 2 (Klasse h): Die Wächterzeile war ungeprüft. Jetzt steht die Entscheidung in einer Funktion mit Test und Gegenprobe; die Ansicht wird am Text geprüft (Wächterzeile, Fortschreiben des Stands, Reihenfolge innerhalb des Effekts, nur ein Aufruf) und dass Endstand und `setDirty(offen)` nur im `if (r.ok)`-Block stehen (Klammerzählung aus `handleSave`, nicht nur `includes`).

Evidence:
- `node scripts/test-slot-stand.mjs` → `OK – 338 Pruefungen gruen`, kein „ABSTURZ“ in den Gegenproben. Beim ersten Lauf waren drei Dinge rot, alle mein Fehler und behoben: Der Text der Prüfung „fragt dafuer nicht mehr setHasInput“ suchte noch `setGespeichert(true)`, die Prüfung „schickt Wert … aus sitzungAnfrage“ suchte die alte Zeile, und die Gegenprobe „geschickter Wert“ gab `null` zurück und stürzte damit in einer anderen Prüfung ab (jetzt gibt sie wirklich den geschickten Wert zurück).
- Gegenproben (jede ersetzt genau einmal, `einmal` bricht sonst ab, die benannte Prüfung muss rot werden, sie wurde gelesen und nicht nur der Exitcode):
  - Befund 1: Dauer immer aus dem Endstand, Anstrengung immer aus dem Endstand (zwei Folgeprüfungen), nie offen, nur Dauer offen, offen ohne Blick auf den geschickten Text, ohne Blick auf den Endstand (Dauer und Anstrengung), Sätze nie angefasst, Zeilenzahl nicht verglichen (mehr, weniger), Werte nicht verglichen, Notizen nicht verglichen, Übung nur auf einer Seite übersehen; Ansicht: Ref nicht nachgeführt, Entwurf immer verworfen.
  - Befund 2: Nachziehen immer, nie, nur Dauer, nur bei beidem (`&&`), 0 wie leer; Ansicht: Wächterzeile gestrichen, Verneinung weg, Fortschreiben des Stands gestrichen, Endstand außerhalb von `if (r.ok)` (`if (r.ok) {}` plus freier Block), `setDirty(false)`.
- `TZ=UTC node scripts/test-einheit-datum.mjs` → 342 Prüfungen bestanden; `TZ=Europe/Berlin` → 342 bestanden. (Die Zeilen „Server-Action fehlgeschlagen: saveDayLogs …“ davor sind die erwartete Protokollausgabe der Prüfung, nicht Fehler.)
- `node scripts/test-actionguard.mjs` → `OK – 99 Pruefungen gruen`.
- `node scripts/test-design.mjs` → ok, Ratsche hält.
- `npx tsc --noEmit` → keine Ausgabe, Exit 0.
- Nicht gelaufen (laut Auftrag): `check.mjs`, `next build`, Dev-Server, lokale Datenbank. Wie es am Bildschirm aussieht und ob es bei zwei Antworten kurz nacheinander passt, prüft der Device-Durchgang.

Offene Punkte für Device und Lead (ohne Browser nicht prüfbar, kein Befund):
- Device-Schritt: In Live Dauer 60 tippen, „Training speichern“, während „Speichern…“ in Anstrengung 7 tippen. Erwartet: Nach der Antwort steht 7 im Feld, „Ungespeicherte Eingaben“ bleibt, die Warnung beim Verlassen bleibt, ein zweites Speichern schreibt 7 und lässt die 60 stehen. Dasselbe für einen Satz oder eine Notiz.
- Der Entwurf im localStorage bleibt in diesem Fall stehen und ist der vor dem Absenden geschriebene (mit der alten Basis). Er wird beim nächsten Zeichnen mit neuer Basis überschrieben, sobald sich ein Feld ändert; ohne Änderung bleibt der alte. Beim Wiederherstellen vergleicht die Regel mit der Basis des Entwurfs, das Getippte bleibt also erhalten. Nicht am Gerät geprüft.
- Im Abschluss der Athletin bleibt `gespeichert` bei einem angefassten Feld false: „Fertig“ erscheint dann nicht, bis erneut gespeichert wurde. Das ist die gewollte Folge von „nicht sagen, dass alles gespeichert ist“, die Meldung „Gespeichert“ aus `result` steht aber weiter da. Wenn das stört, ist es eine Entscheidung für den Lead oder HG.
- `Abschluss.tsx` und die Betreuerfelder sind unverändert; die Felder sind weiter nicht gesperrt (Auftrag: Stand behalten, nicht sperren).

Questions raised: none

Blockers: none

Blocked tool calls: none

## Critical review — ath-laz.1
Reviewing: diff at c5c9fec1344b72330fc41a26202c92e56b7f0584 (`git diff b0c4193...HEAD`), depth standard, round 2
Verdict: concerns

Findings:
  - src/components/training/TrainingDayView.tsx:3528-3535 (dazu 1829, 1867-1868) — Problem: Auf der Betreuerseite ist der neue Zustand „gespeichert, aber offen“ nicht zu sehen. `handleSave` setzt zuerst `setResult(r)` und danach `setDirty(offen)`. Die Zeile „Ungespeicherte Eingaben“ steht aber nur bei `dirty && !result`. Solange `result` gesetzt ist, bleibt sie verborgen, und `setResult` wird erst beim nächsten Speichern wieder geleert. Unter der Anstrengung 7, die während des Speicherns getippt wurde, steht also nur die grüne Meldung „Training gespeichert.“, ohne jeden Hinweis auf Ungespeichertes. Der Frontend-Bericht behauptet das Gegenteil („‚Ungespeicherte Eingaben‘ bleibt“, Device-Schritt Z. 31). Befund 1 aus Runde 1 nannte ausdrücklich „nichts ist ungespeichert markiert“, und dieser Teil ist auf der Betreuerseite nicht geschlossen. Was bleibt: die Warnung beim Verlassen. Sie greift nicht bei einem Wechsel innerhalb der App (Next-Link, kein `beforeunload`) und auf dem iPad in Safari nicht verlässlich. Älter als ath-laz.1 ist dieselbe Unterdrückung bei Eingaben NACH einem Speichern. · Trigger: Live-Erfassung, Dauer 60, „Training speichern“, während „Speichern…“ Anstrengung 7 tippen. Nach der Antwort steht die 7 im Feld, darunter nur „Training gespeichert.“. Der Betreuer wechselt in der App zum nächsten Spieler, und die 7 ist nicht in der Datenbank (nur im Entwurf auf diesem Gerät). · Fix: Die Zeile „Ungespeicherte Eingaben“ an `dirty` allein hängen, auch neben `result`. Oder im Zweig `offen` die Meldung als Hinweis setzen (`hinweis: true`, Text „… Was du während des Speicherns eingetragen hast, ist noch nicht gespeichert.“). Das ist sichtbar: vorher ansagen, und der Device-Schritt aus dem Frontend-Bericht prüft genau das. · Owner: frontend · Class: a — Ein Betreuer erreicht es auf dem gewöhnlichen Weg: Die Seite sagt „gespeichert“, obwohl ein Wert ungespeichert ist, und darauf verlässt er sich beim Weitergehen (dieser Teil von Befund 1, Runde 1). · In diff: yes
  - src/components/training/TrainingDayView.tsx:1863-1870 gegen 1414-1433 (Entwurfs-Effekt) — Problem: Im Zweig `offen` bleibt der Entwurf liegen, aber mit den Ausgangswerten von VOR dem Speichern. Der Entwurfs-Effekt schreibt nur, wenn sich `form`, `notes`, `duration`, `sessionRpe`, `curIdx`, `startzeit`, `dirty` oder `draftKey` ändern. Nach dem Speichern setzt `setzeSitzung(nach.felder)` die Refs `sitzungBasis` und `basis` neu. Die Zustände ändern sich im gewöhnlichen Fall aber nicht: Die Dauer zeigt denselben Text wie der Endstand, der getippte Text bleibt, `dirty` war schon true. `router.refresh` ändert daran nichts: `saetzeOhneGeloeschtes`/`ersetzeSlots` geben ohne Änderung dasselbe Objekt zurück, und das Nachziehen setzt dieselben Texte. Im localStorage steht also weiter der Entwurf, der beim Tippen während des Speicherns geschrieben wurde: Dauer „60“ mit `sitzungBasis.duration_min = null`, Sätze mit der alten `basis`. Wird die Seite geschlossen und wieder geöffnet, liest `sitzungAusEntwurf` die gerade gespeicherte 60 als angefasst (60 ≠ null). Sie kommt mit Ausgangswert leer zurück und geht beim nächsten Speichern als Änderung hinaus. Hat inzwischen jemand anderes die Dauer geändert, schreibt der Server nach `planeSitzung` (offeneSeite.ts:497-507, wert 60 ≠ b null) die ältere 60 über den neueren Wert und meldet nur „auch eingetragen“. Mit dem richtigen Ausgangswert 60 hätte das Feld beim Öffnen unberührt gegolten und den neueren Wert gezeigt. Bei den Sätzen gilt dasselbe: Ein eben gespeicherter Satz steht im Entwurf ohne Basis. Korrigiert ein anderer ihn, nimmt `basisOhneUngesehenes` ihn aus den bekannten Sätzen, und die alte Fassung wird mit „auch angelegt“ zurückgeschrieben. Ohne einen Dritten ist der Schaden gering: Es wird derselbe Wert ohne Meldung geschickt, und `schreiben` folgt nur aus dem wirklich offenen Feld. Beim Wiederherstellen zeigt die Seite außerdem keinen Hinweis, wenn nur Dauer oder Anstrengung offen sind. `restored`/`dirty` hängen nur an Sätzen, Z. 1394-1399, und das ist älter (Runde 1 genannt). · Trigger: Spieler mit gespeichertem {Dauer leer, Anstrengung leer}. Der Betreuer tippt 60, speichert, tippt während „Speichern…“ die 7 und verlässt die Seite (s. Befund oben, die Seite sagt „gespeichert“). Die Athletin trägt danach am Handy 45 ein. Der Betreuer öffnet Live für sie wieder: Das Feld zeigt 60 statt 45. Speichert er (auch nur einen Satz), stehen 60/7 in der Datenbank und ihre 45 sind weg, mit „auch eingetragen“. · Fix: Den Entwurf im Zweig `offen` nach dem Setzen der Refs neu schreiben, z. B. ein Zähler-Zustand, den `handleSave` dort erhöht und der in den Abhängigkeiten des Entwurfs-Effekts steht. Der Effekt liest dann `sitzungBasis.current`/`basis.current` von nach dem Speichern. Dazu eine Textprüfung mit Gegenprobe in `test-slot-stand.mjs` (Zähler erhöht im `if (r.ok)`-Block, Zähler in den Abhängigkeiten) und eine Kettenprüfung über `sitzungAusEntwurf` mit dem neuen Ausgangswert: Entwurf {60, 7, Basis 60/leer}, gespeichert 45/leer → Feld 45, Anstrengung 7. · Owner: frontend · Class: a — Ein Betreuer erreicht es ohne konstruierten Weg (Tippen während des Speicherns, Seite verlassen, die Athletin trägt ein, wieder öffnen): Ein neuerer Wert der Athletin wird von einem älteren überschrieben. Das Fenster ist eng, die Meldung „auch eingetragen“ macht es nicht ungeschehen. · In diff: yes
  - src/components/training/TrainingDayView.tsx:1858-1862 gegen scripts/test-slot-stand.mjs:829-839 — Problem: Die Textprüfungen sehen, dass `sitzungNachSpeichern(` im `if (r.ok)`-Block steht, aber nicht, WELCHER Text als `geschickt` und welcher als `aktuell` hineingeht. Zwei Varianten blieben grün (beschrieben, nicht gelaufen). (1) Das zweite und das dritte Argument vertauscht: Für die während des Speicherns getippte 7 gilt dann geschickt „7“ ≠ aktuell „“, aber `anstrengungLesen("")` = null = Endstand, also nicht offen. Das Feld fällt auf „“, und die 7 ist ohne Meldung weg, genau Befund 1. (2) `aktuell` aus dem Abschluss statt aus `jetzt` (`felderGeschickt.duration` statt `jetzt?.duration ?? …`): nie offen. Keine Prüfung enthält `jetzt?.duration` oder die Reihenfolge der Argumente (grep: nur Z. 835/836/901 nennen `eingabenJetzt`). · Trigger: Gegenprobe (beschrieben, nicht gelaufen): in einer Kopie der Ansicht `{ duration: felderGeschickt.duration, sessionRpe: felderGeschickt.sessionRpe },` und `{ duration: jetzt?.duration ?? …, sessionRpe: jetzt?.sessionRpe ?? … }` tauschen. `test-slot-stand.mjs` bleibt grün. · Fix: Eine Textprüfung auf die beiden Argumentzeilen in dieser Reihenfolge mit einer Gegenprobe „vertauscht“ und einer „aktuell = geschickt“. Besser: die Ansicht ruft eine Funktion `nachDemSpeichern(endstand, felderGeschickt, jetzt)`, deren Reihenfolge `slotStand.ts` prüft. · Owner: frontend · Class: h — Der Code ist heute richtig verdrahtet, nur die Kontrolle sieht die Verdrahtung nicht. ath-pz7.20/ath-a13 bearbeiten dieselbe Datei als Nächstes. · In diff: yes
  - src/components/training/modus/Abschluss.tsx:105-117, 191 (dazu TrainingDayView.tsx:1791) — Problem: Im Abschluss der Athletin hat „offen“ eine Folge, die der Frontend-Bericht anders beschreibt. Nach einer Antwort mit `offen` bleibt `gespeichert` false, und die Ansicht ohne „Fertig“ zeigt nur `fehler`, weder die Meldung noch den Hinweis. Hat die Athletin während des Speicherns eine Anstrengung angetippt, löst der Selbstauslöser 600 ms später ein zweites Speichern aus. Das ist gut so, die 7 wird gespeichert. Dabei leert `setResult(null)` einen Hinweis der ersten Antwort, z. B. „2 Sätze wurden inzwischen gelöscht …“, bevor ihn jemand gesehen hat. Die zweite Antwort wiederholt ihn nicht, weil die Basis nachgeführt ist. Die Aussage im Frontend-Bericht (Z. 33), „Gespeichert“ aus `result` stehe weiter da, trifft für den Abschluss nicht zu. · Trigger: Erstes Speichern mit Hinweis, und während „Speichern …“ eine andere Anstrengung angetippt. · Fix: Den Hinweis der ersten Antwort bis zum „Fertig“ mitnehmen oder im offenen Abschluss anzeigen. · Owner: frontend · Class: h — Eine Meldung geht verloren, kein Wert. Dafür braucht es einen Hinweis und eine Eingabe im selben Fenster von etwa einer Runde. · In diff: yes

Class closed (Befund 2, Kontrolle): nein. Offen bleibt eine Achse, die Verdrahtung der Argumente von `sitzungNachSpeichern` in der Ansicht (Befund 3 oben, h). Die Wächterzeile, das Fortschreiben von `vorigeSitzung`, die Reihenfolge im Effekt und die Lage im `if (r.ok)`-Block sind jetzt geprüft, und ihre Gegenproben treffen die benannten Prüfungen (unten). Keine Kontrolle hat der Entwurf nach `offen` (Befund 2 oben). Seine Prüfung gehört zum Fix dort.

Befund 1 aus Runde 1 (Klasse a), je Achse:
- Dauer, Anstrengung (Betreuerseite): Der Wert bleibt im Feld, der Ausgangswert kommt aus dem Endstand, `dirty` bleibt true, der Entwurf bleibt. Die Markierung ist NICHT sichtbar (Befund 1 oben), und der Entwurf trägt den alten Ausgangswert (Befund 2 oben).
- Sätze, Notizen (Betreuerseite): `eingabenGeaendert({ form: f, notes }, jetzt)` vergleicht mit dem, was wirklich geschickt wurde (`f` geht in `entries.sets`, `notes` aus demselben Abschluss in `entries.note`; bei `askBeforeSave` ist `f` = `setForm(f)`, also gleich `jetzt.form` nach dem nächsten Zeichnen). Getipptes bleibt stehen (das Formular wird nach dem Speichern nicht ersetzt) und gilt als offen. Für Markierung und Entwurf gilt dasselbe wie oben.
- Abschluss der Athletin: Der Wert bleibt, „Fertig“ kommt nicht, der Selbstauslöser speichert die angetippte Anstrengung nach (Z. 104-108), eine geänderte Dauer beim Verlassen des Feldes. Geschlossen, bis auf den Hinweis (Befund 4, h).
- Die Texte, die wirklich geschickt wurden: ja. `felderGeschickt` ist dasselbe Objekt, aus dem `sitzungAnfrage` die Anfrage rechnet (Z. 1822-1823), und `aktuell` kommt aus `eingabenJetzt`, das bei jedem Zeichnen gesetzt wird (Z. 1311). Eingaben sind diskrete Ereignisse, React zeichnet vor dem Ende des `await`.

Evidence:
- Gelesen: `git diff b0c4193...HEAD` (3 Dateien), `TrainingDayView.tsx` Z. 1140-1220, 1300-1660, 1700-1885, 3195-3235, 3520-3565. Dazu `Abschluss.tsx` Z. 86-247, `slotStand.ts` Z. 36-75, 120-420, 495-760, `offeneSeite.ts` Z. 400-539 (`planeSitzung`) und `actions.ts` Meldung Z. 580-599 („Training gespeichert.“).
- Neuladen nach dem Speichern mit offenem Feld (Punkt 3), Zeile für Zeile:
  - Dauer und Anstrengung: Nach dem Speichern ist `sitzungBasis` gleich dem Endstand, `vorigeSitzung` hält noch das alte `initialSession`. Das Neuladen liefert den Endstand, `sitzungMussNachziehen` sagt ja. `sitzungNachNeuladen` sieht das unberührte Feld (60 = Basis 60) als unberührt und das offene (7 ≠ Basis leer) als angefasst. Die 7 bleibt mit Ausgangswert leer, und das ist richtig (der Endstand ist leer). Zurückgetippt auf den alten gespeicherten Wert (50, Endstand 60): angefasst, bleibt, das nächste Speichern schreibt 50.
  - Ein fremdes Neuladen WÄHREND des Speicherns (Warm-up abhaken, Z. 2553/3321): Der Effekt zieht mit der alten Basis nach, angefasste Felder bleiben. Die Antwort setzt die Basis danach auf den Endstand, das folgende Neuladen hat dieselben Werte. Kein Befund.
  - Sätze: `basis.current` nach dem Speichern aus `f` (Z. 1840-1846). Im Neuladen-Effekt (Z. 1566-1612) ist `altBasis` diese Basis. Ein während des Speicherns geänderter Satz weicht ab und bleibt, ein neu getippter in einer beim Absenden leeren Zeile ist „ohne Basis getippt“ und bleibt. `basisOhneUngesehenes` lässt ihn in Ruhe, weil der frische Stand ihn nicht trägt. Notizen über `notizenOhneGeloeschtes`/`notizUnveraendert` ebenso. Kein Befund.
- Entwurf (Befund 2): Abhängigkeiten des Effekts Z. 1433 gelesen. `ersetzeSlots` mit leerem `weg` gibt `aktuell` zurück (slotStand.ts:64), `saetzeOhneGeloeschtes` ohne Änderung `form` (Z. 343). `sitzungAusEntwurf` Z. 613-624 und `planeSitzung` Z. 497-507 für die Folge nachgerechnet:
  - mit der Basis aus dem Entwurf (leer): wert 60, b null, g 45 → Endstand 60, `auchEingetragen.dauer` 1;
  - mit Basis 60: Feld unberührt → 45.
- Gegenproben (Punkt 5), jede gegen den Text von Ersetzung und Prüfung gelesen:
  - „Dauer/Anstrengung immer aus dem Endstand“ (auch „Folge“: `server(...)` schreibt bei Feld „“ und Basis leer nichts, also st(60, null) ≠ st(60, 7)), „nie offen“, „nur die Dauer offen“, „ohne Blick auf den geschickten Text“ (geschickt = aktuell „30“, 30 ≠ 60 → offen), „ohne Blick auf den Endstand“ (Dauer und Anstrengung), „Sätze nie angefasst“, „Zeilenzahl (mehr/weniger)“, „Werte nicht verglichen“, „Übung nur auf einer Seite“: Jede macht genau die benannte Prüfung rot.
  - „Notizen nicht verglichen“: Die Streichung lässt `for (...)` ohne Rumpf stehen. Rumpf wird `return false;`, die benannte Prüfung wird trotzdem rot. Zufällig, aber richtig.
  - Nachziehen ×5: Jede trifft ihre Prüfung.
  - Ansicht: „Wächterzeile gestrichen/ohne Verneinung“, „Stand nicht fortgeschrieben“ und „Endstand außerhalb von if (r.ok)“ (Block wird `if (r.ok) {}`, Klammerzählung ab `if (r.ok) `) treffen ihre Prüfung. Ebenso „dirty immer false“, „Stand von jetzt nicht nachgeführt“ und „Entwurf immer verworfen“ (`block.includes("if (!offen) clearDraft();")`).
  - `gleicherSatz(z, y[i])` steht genau einmal in slotStand.ts (grep -c → 1), `einmal` greift also.
  - Ohne Gegenprobe: die Argumente (Befund 3).
- Keine Gegenprobe ausgeführt und nichts kopiert oder verändert. Das Repo ist unberührt: Ich habe nur gelesen (Read, grep, git diff, git rev-parse).

Not checked:
- Kein `check.mjs`, `tsc`, `next build` und keine Gegenprobe ausgeführt (Auftrag: Maschine unter Last; Projekt-Skill: Gegenprobe beschreiben, Lead oder Owner lässt sie laufen). Die Gegenproben zu Befund 3 sind beschrieben, nicht gelaufen.
- Lokale Datenbank nicht angefasst.
- Ob ein frisch geladener Satz im Formular genau so aussieht wie der geschickte: Weicht er ab (Umrechnung einseitig/RIR), ändert sich `form` nach dem Neuladen, und der Entwurf heilt sich in diesem Fall selbst. `initState` nicht gelesen. Befund 2 gilt für den gewöhnlichen Fall, dass er gleich aussieht.
- Wie es am Bildschirm aussieht. Device-Schritte:
  - Befund 1: Nach dem Speichern mit Eingabe während „Speichern…“ muss „Ungespeicherte Eingaben“ (oder ein Hinweis) neben der Meldung stehen.
  - Befund 2: Danach in der App wegnavigieren, als Athletin 45 eintragen, Live wieder öffnen. Die Dauer muss 45 zeigen.
- Statistik und Ladezeit: keine Kennzahl, kein Lader berührt.

Blocked tool calls: none

## Frontend report — ath-laz.1 (Durchgang 3)

Did:
- `src/components/training/TrainingDayView.tsx`
  - Befund 1 (a): „Ungespeicherte Eingaben“ hängt an `{dirty && (` allein (vorher `dirty && !result`). Kein neuer Text, kein neuer Stil. Die Meldung „Training gespeichert.“ steht jetzt neben der Zeile, wenn etwas offen ist.
  - Befund 2 (a): neuer Zähler-Zustand `entwurfNeu`. `handleSave` erhöht ihn im `if (r.ok)`-Block nur bei `offen` (`setEntwurfNeu((n) => n + 1)`), sonst `clearDraft()`. Er steht in den Abhängigkeiten des Entwurfs-Effekts. Der Effekt läuft damit nach dem Setzen der Refs (`sitzungBasis.current`, `basis.current` sind schon vor dem Zeichnen gesetzt) und schreibt Sätze und Dauer/Anstrengung mit dem Ausgangswert von NACH dem Speichern. Auch `savedAt` („Auf dem Gerät gesichert · vor X min“) wird dabei frisch.
  - Befund 3 (h): `handleSave` baut `geschickt = { form: f, notes, duration, sessionRpe }` aus den Eingaben vor dem Absenden und ruft `nachDemSpeichern({ endstand: r.sitzung, geschickt, jetzt: eingabenJetzt.current })`. Der Import `sitzungNachSpeichern` und `eingabenGeaendert` ist aus der Ansicht weg; `offen` ist `nach.offen`.
  - Befund 4 (h): `hinweisText` (Zustand, geht an `Abschluss` als `hinweis`) und `hinweisMit` (Ref, geht zur nächsten Antwort mit, solange etwas offen ist). Vier Zeilen im `if (r.ok)`-Block plus zwei Deklarationen, `Abschluss.tsx` unverändert. Der Hinweis der ersten Antwort steht in „Fertig“ bis „Weiter“, auch wenn die zweite Antwort keinen hat; haben beide einen, stehen beide da (gleicher Satz nur einmal).
- `src/components/training/slotStand.ts`
  - Neu `nachDemSpeichern({ endstand, geschickt, jetzt })` → `{ felder, offen }`. Ein Objekt mit Namen statt dreier Positionsargumente (neue-regel: gleiche Typen). Ruft `sitzungNachSpeichern` und `eingabenGeaendert`; `jetzt = null` gilt als „nichts angefasst“. Dazu das Schnittstellen-Objekt `EingabenStand`.
  - Neu `hinweisNachSpeichern(vorher, neu, offen)` → `{ anzeige, mit }`.
- `scripts/test-slot-stand.mjs`: 390 Prüfungen (vorher 338, gezählt: 22 in Abschnitt 11 zu `nachDemSpeichern`, Kette Entwurf und `hinweisNachSpeichern`, 4 neue Textprüfungen der Ansicht (Entwurf neu schreiben, Zähler in den Abhängigkeiten, Hinweis, Zeile an `dirty`), 27 neue Gegenproben, eine alte Gegenprobe mit gleichem Namen ersetzt: 22 + 4 + 27 − 1 = 52). Drei alte Textprüfungen und zwei Gegenproben (je eine Zeile) auf die neue Form der Ansicht umgestellt (Aufruf `nachDemSpeichern`, `hinweis={hinweisText}`, `if (nach.felder) setzeSitzung(nach.felder)`); das ist eine Anpassung an den neuen Wortlaut, keine Abschwächung (die Gegenproben dazu bleiben und sind rot).

Why:
- Befund 1: Das Weitergehen in der App warnt nicht (kein `beforeunload`), die Zeile ist der einzige Hinweis; sie darf nicht an `!result` hängen.
- Befund 2: Der Entwurfs-Effekt schreibt nur bei geänderten Zuständen; nach dem Speichern ändern sich im gewöhnlichen Fall keine, nur die Refs. Der Zähler ist der kleinste Weg, ohne die Refs in Zustand zu verwandeln.
- Befund 3: Mit einer Funktion, deren Eingänge Namen haben, kann die Ansicht nichts mehr falsch herum anschließen; was bleibt, ist der Text des Aufrufs, und der ist geprüft.
- Befund 4: Ein Aufruf mit drei Zeilen reicht; er brauchte keine Änderung in `Abschluss.tsx`.

Evidence:
- `node scripts/test-slot-stand.mjs` → `OK – 390 Pruefungen gruen`, mit `TZ=UTC` und `TZ=Europe/Berlin` ebenso, kein „ABSTURZ“ in den Gegenproben.
- Beim ersten Lauf waren drei Dinge rot, alle von mir: zwei alte Textprüfungen suchten noch den alten Wortlaut, und eine Gegenprobe rief eine Funktion auf, die es nicht gibt (Absturz; sie zählt als nicht rot und meldet sich). Alle behoben.
- Gegenproben, mit `SLOT_STAND_VERBOSE=1` die Liste der roten Prüfungen je Ersetzung gelesen, nicht nur den Exitcode:
  - Befund 1: „Zeile nur ohne Meldung“ (`dirty && !result`) und „Zeile nie“ → je „Ansicht: „Ungespeicherte Eingaben“ haengt an dirty allein …“ rot, sonst nichts.
  - Befund 2: „Entwurf immer verworfen“ (`if (false)`), „Entwurf nie verworfen“, „Entwurf bleibt, aber nicht neu geschrieben“ (Zählerzeile gestrichen), „Entwurf immer neu geschrieben“ → „Ansicht: offen -> Entwurf bleibt und wird neu geschrieben; sonst verworfen“ rot. „Zaehler nicht in den Abhaengigkeiten“ und „Entwurf ohne Ausgangswerte“ → „… Zaehler steht in den Abhaengigkeiten des Entwurfs-Effekts …“ rot.
  - Kette (Entwurf {60, 7, Basis 60/leer}, gespeichert 45/leer → Feld 45, Anstrengung 7, Ausgangswert 45/leer; danach speichert er und die Datenbank steht auf 45/7, `auchEingetragen` 0/0) läuft gegen die echte `planeSitzung`. Sie wird rot, wenn `nachDemSpeichern` die Staende vertauscht, `jetzt = geschickt` setzt oder die Felder immer aus dem Endstand nimmt. Gegenbild im Test: Der Entwurf mit der Basis von VOR dem Speichern liefert die alte 60 (60, Ausgangswert leer), das ist der Fehler der Prüfung.
  - Befund 3, in der Funktion: „Staende vertauscht“ → 7 Prüfungen rot, darunter „geschickt und jetzt sind nicht austauschbar (vertauscht waere die 7 ohne Meldung weg)“; „jetzt = geschickt“ → 10 rot, darunter „Anstrengung 7 waehrend der Antwort getippt …“; ferner „Dauer und Anstrengung nicht offen“, „Saetze und Notizen nicht verglichen“, „Felder immer aus dem Endstand“, „ohne Endstand trotzdem Felder“: je die benannte Prüfung rot.
  - Befund 3, in der Ansicht: „Staende vertauscht“ (`geschickt: eingabenJetzt.current, jetzt: geschickt`), „jetzt = geschickt“, „geschickt aus dem Ref“, „geschickt ohne die Satzzeilen der Anfrage“ (`form` statt `f`) → je „Ansicht: nach dem Speichern bleibt Getipptes ungespeichert (… eine Funktion mit Endstand, geschickt, jetzt; offen -> dirty)“ rot, sonst nichts.
  - Befund 4, in der Funktion: „vorher verworfen“, „nur der vorige“, „doppelt“, „geht immer mit“, „geht nie mit“ → je die benannten Prüfungen rot. In der Ansicht: „Hinweis aus der letzten Antwort“, „Hinweis geht nicht mit“, „Hinweis ohne das Mitgenommene“ → „Ansicht: der Hinweis kommt aus hinweisNachSpeichern …“ rot.
- `TZ=UTC node scripts/test-einheit-datum.mjs` → 342 Prüfungen bestanden; `TZ=Europe/Berlin` → 342 bestanden. (Die Zeilen „Server-Action fehlgeschlagen: saveDayLogs lesen / ohne-code“ davor sind das erwartete Protokoll der Fehlerfälle.)
- `node scripts/test-actionguard.mjs` → `OK – 99 Pruefungen gruen`. `node scripts/test-design.mjs` → ok, Ratsche hält, alle 277 Farbklassen haben eine CSS-Regel (keine neuen Klassen). `npx tsc --noEmit` → keine Ausgabe.
- Nicht gelaufen (laut Auftrag): `check.mjs`, `next build`, Dev-Server, lokale Datenbank. Nur Textprüfungen zeigen, dass die Ansicht das richtig anschließt; ob Zähler, Effekt und Entwurf im Browser zusammenspielen, zeigt nur die Messung.

Noch einmal selbst angesehen: welcher andere Zustand stimmt nach einem Speichern mit Offenem nicht? Wert nach `handleSave` im Zweig `offen`:
- `gespeichert` = false: richtig (der Abschluss sagt nicht „gespeichert“; der Selbstauslöser speichert nach, wenn die Athletin eine Anstrengung angetippt hat). Kein Befund.
- `dirty` = true: richtig, die Warnung beim Verlassen bleibt.
- `result` = die Antwort (`ok`, „Training gespeichert.“): Betreuerseite jetzt neben „Ungespeicherte Eingaben“ (Befund 1). Abschluss der Athletin zeigt `result` nicht, solange `gespeichert` false ist; der Hinweis wird jetzt über `hinweisText` mitgenommen (Befund 4). Eine eigene Meldung „… während des Speicherns eingetragen, noch nicht gespeichert“ gibt es dort weiter nicht; das wäre neuer Text, nicht gebaut.
- `restored` = false (`setRestored(false)`): Der Hinweis „Nicht gespeicherte Eingaben wiederhergestellt“ fällt nach dem Speichern weg, auch wenn noch etwas offen ist. Das Offene wurde nicht wiederhergestellt, sondern getippt; „Ungespeicherte Eingaben“ bleibt. Kein Befund. Beim späteren Wiederherstellen eines Entwurfs, in dem nur Dauer oder Anstrengung offen sind, setzt `hasInput` (nur Sätze, Z. ~1397) weder `restored` noch `dirty`: das ist älter (Runde 2 nannte es), nicht angefasst.
- `hasInput`: ist kein Zustand, nur eine Konstante im Wiederherstellen-Effekt (läuft einmal je `draftKey`). Nach dem Speichern nichts zu tun.
- `savedAt`: stand vorher auf dem Wert des letzten Entwurfsschreibens (alter Stand), jetzt durch den Zähler frisch. Gegenrichtung (ohne Offenes): `clearDraft()` löscht den Entwurf, `savedAt` bleibt gesetzt, und „Auf dem Gerät gesichert · vor X min“ steht weiter da, obwohl der Entwurf weg ist. Älter als ath-laz.1, nicht angefasst, als Befund-Kandidat genannt.
- `dauerAusUhr` = false, `vorschlagWert` = null: aus `nach.felder` (der Vorschlag ist erledigt), unverändert richtig.
- `pendingMissing` = null: am Anfang von `handleSave` gesetzt.
- Nicht angefasst, bewusst: `discardDraft` setzt `hinweisMit` und `hinweisText` nicht zurück. Verwirft jemand den Entwurf im selben Besuch, nachdem eine Antwort offen endete, könnte der alte Hinweis noch zur nächsten Antwort mitgehen. Gebaut wäre es mit zwei Zeilen; ich habe es gelassen, weil „Verwerfen“ nur auf der Betreuerseite steht und dort `hinweisText` nicht angezeigt wird. Auf Wunsch nachziehen.

Offene Punkte für Device und Lead (ohne Browser nicht prüfbar, kein Befund):
- Befund 1: Live, Dauer 60, „Training speichern“, während „Speichern…“ in Anstrengung 7 tippen. Erwartet: nach der Antwort „Training gespeichert.“ UND „Ungespeicherte Eingaben“ darunter.
- Befund 2: danach in der App weg, als Athletin 45 eintragen, Live wieder öffnen: Dauer zeigt 45, Anstrengung 7. (Das Zeichnen nach `entwurfNeu` und das Schreiben nach `localStorage` ist am Gerät nicht gesehen.)
- Befund 4: Athletin, Abschluss, erstes Speichern mit Hinweis (z. B. zwei Sätze inzwischen gelöscht), während „Speichern …“ Anstrengung antippen. Erwartet: Zweites Speichern, dann „Fertig“ mit dem Hinweis der ersten Antwort und „Weiter“.

Questions raised: none

Blockers: none

Blocked tool calls: none (eine Bash-Zeile mit `cd … && node -e` ging ohne Rückfrage durch; ich habe danach nur noch Einzelbefehle benutzt. Der Hinweis der Umgebung, keine Ketten zu nutzen, galt dort schon.)

## Critical review — ath-laz.1
Reviewing: diff at 5250ded6fca474cda95f3b6a37b48a1d5a61ca42 (`git diff c5c9fec...HEAD`, 3 Dateien), depth standard, round 3 (nur die Fixes zu Befund 1 und 2 aus Runde 2)
Verdict: pass

Findings: none (keine neuen Befunde der Klasse a)

Befund 1 (Runde 2, a), „Ungespeicherte Eingaben“ neben der Meldung: **geschlossen.**
- `TrainingDayView.tsx:3546-3553`: `{result && <Feedback …/>}` und direkt darunter `{dirty && (<p …>Ungespeicherte Eingaben</p>)}`. Die Zeile hängt nur noch an `dirty`.
- Wenn etwas offen ist: `handleSave` setzt `setResult(r)` (1837) und im Zweig `r.ok` `setDirty(offen)` (1874). Bei `offen = true` stehen „Training gespeichert.“ und „Ungespeicherte Eingaben“ untereinander.
- Wenn nichts offen ist: `setDirty(false)`, die Zeile ist weg. Gesucht habe ich auch nach etwas, das `dirty` nach einem sauberen Speichern wieder auf true setzt. `setDirty(true)` kommt nur aus Eingaben vor (`commitSet`, `update`, `addSet`, `removeSet`, `onDauer`/`onRpe`, die beiden `onChange` 3518/3533), aus `askBeforeSave` vor dem Senden und aus dem Wiederherstellen eines Entwurfs. Weder das Neuladen nach dem Speichern noch die Vorbelegung der Dauer (1445-1457) setzen es.
- Nebenfolge: Nach einem fehlgeschlagenen Speichern stehen jetzt die Fehlermeldung und „Ungespeicherte Eingaben“ zusammen da. Das stimmt, denn die Eingaben sind wirklich nicht gespeichert.
- „Ungespeicherte Eingaben“ kommt in der Datei genau einmal vor (grep). Die Textprüfung (`indexOf` → `lastIndexOf("{dirty")`) liest also die richtige Stelle. Ihre Gegenproben „Zeile nur ohne Meldung“ und „Zeile nie“ ersetzen genau diese Bedingung. Laut Frontend-Bericht laufen sie rot; das habe ich nicht selbst laufen lassen.

Befund 2 (Runde 2, a), Entwurf nach einem Speichern mit Offenem: **geschlossen.**
- Reihenfolge: Im Block `if (r.ok)` setzt der Code zuerst `basis.current = basisNachSpeichern(…)` (1848), dann über `setzeSitzung(nach.felder)` `sitzungBasis.current = f.basis` (1871 → 1334). Beides sind Refs und wirkt sofort. Erst danach kommt `setEntwurfNeu((n) => n + 1)` (1881). Der Entwurfs-Effekt (1422-1441, `entwurfNeu` steht in den Abhängigkeiten) läuft nach dem nächsten Zeichnen. Er liest also `basis.current` und `sitzungBasis.current` vom Stand nach dem Speichern, und `duration`/`sessionRpe` aus genau diesem Zeichnen (= `nach.felder`). Die Wache `!dirty && curIdx === 0` greift nicht, weil `dirty` = `offen` = true ist.
- Dauer/Anstrengung, nachgerechnet am Fall aus Runde 2 mit dem Code von `sitzungNachSpeichern` (slotStand.ts:685-705) und `sitzungAusEntwurf` (595-626):
  - Ausgangslage: gespeichert {leer, leer}, geschickt „60“/„“, während des Speicherns „7“ getippt, Endstand {60, null}.
  - Ergebnis: `dauerOffen` = false („60“ = „60“), `rpeOffen` = true. Felder {„60“, „7“, Basis {60, null}}. Der Entwurf wird mit `sitzungBasis` {60, null} geschrieben.
  - Danach gespeichert {45, null} (die Athletin) und wieder geöffnet: Dauer 60 = Basis 60, gilt also als unberührt, und der frische Stand 45 kommt. Anstrengung „7“ ≠ null bleibt, ihr Ausgangswert ist null. Die 45 bleibt erhalten.
  - Die Kettenprüfung in `test-slot-stand.mjs` (Abschnitt 11) rechnet genau das, mit Gegenbild (alte Basis → 60).
- Sätze: Der Entwurf trägt `basis.current` aus `basisNachSpeichern`. Beim Wiederherstellen gilt für einen Satz, der seiner Basis gleicht, immer der frische Stand: `saetzeOhneGeloeschtes`, slotStand.ts:318-325, also korrigiert → neuer Wert, gelöscht → leer. Ein eben gespeicherter und inzwischen von jemand anderem korrigierter Satz kommt also nicht mehr in der alten Fassung zurück. Eine Kettenprüfung über `saetzeOhneGeloeschtes` mit dem neuen Entwurf gibt es dafür nicht. Gedeckt ist das nur durch die Textprüfung (der Zähler schreibt denselben Effekt neu, der `basis: basis.current` schreibt) und durch die vorhandenen Prüfungen von `saetzeOhneGeloeschtes`.
- Kein endloses Neuschreiben:
  - `setEntwurfNeu` steht genau einmal im Code, nur in `handleSave`; die Textprüfung zählt das.
  - Der Effekt setzt nur `savedAt`, und das steht nicht in seinen Abhängigkeiten.
  - Auch das `router.refresh` danach erhöht nichts. Der Neulade-Effekt (1574-1620) setzt `basis.current` neu, gibt das Formular ohne Änderung aber als dasselbe Objekt zurück. Der Nachzieh-Effekt (1628-1634) setzt dieselben Texte. Gleiche Basis, kein neues Schreiben nötig.
- Ohne Offenes: der `else`-Zweig ruft `clearDraft()` (1882-1884), wie in Runde 2. Siehe aber die Beobachtung unten, sie ist älter als ath-laz.1.
- `nachDemSpeichern` (slotStand.ts:758-773) verhält sich wie die Verdrahtung aus Runde 2. `jetzt ?? geschickt` entspricht dem früheren `jetzt?.duration ?? felderGeschickt.duration`, denn die Felder in `eingabenJetzt` sind immer Strings. `eingabenGeaendert` ergibt mit `jetzt = geschickt` false, das entspricht dem früheren `jetzt !== null && …`.

Regressionen (Abschlussbildschirm, automatisches zweites Speichern, Hinweis der ersten Antwort): **keine gefunden.**
- Abschlussbildschirm: `Fertig` erscheint nur bei `gespeichert` (Abschluss.tsx:116-117). `gespeichert` wird nur im Zweig `r.ok` true (`setGespeichert(!offen)`), und im selben Zweig wird `hinweisText` neu berechnet (1886-1888). Ein alter Hinweis kann deshalb nicht in einem `Fertig` stehen, das zu keinem frischen Speichern gehört.
  - Einziges Speichern mit Hinweis: `hinweisNachSpeichern(null, msg, false)` → `anzeige` msg, wie vorher `result && hatHinweis(result) ? result.message : null`.
  - Einziges Speichern ohne Hinweis: null, auch wie vorher. `hatHinweis` (Feedback.tsx:33-35) verlangt `ok`, das gilt hier.
  - Selbstlauf ohne Hinweis und „Weiter“ mit Hinweis (Abschluss.tsx:306-310, 362-370) sind unverändert.
- Automatisches zweites Speichern: Die Bedingung des Selbstauslösers (Abschluss.tsx:104-108) hängt an `gespeichert`, `speichert`, `fehler` und `ausloeser`. Nach einem offenen Speichern bleibt `gespeichert` false, und nichts in diesem Diff ändert diese Eingänge. Bei `offen` sind `fehler` (`result && !result.ok`) und `mitWarnung` unverändert null bzw. false.
- Hinweis der ersten Antwort: Ist die erste Antwort offen mit Hinweis, bekommt `hinweisMit` den Hinweis. Die zweite Antwort ohne Hinweis und ohne Offenes ergibt `anzeige` = erster Hinweis und `mit` = null, „Fertig“ zeigt ihn mit „Weiter“. Der nächste Abschluss beginnt leer.
- Nur am Rand, keine Klasse a: Ein fehlgeschlagenes Speichern lässt `hinweisMit` stehen. Ein späteres erfolgreiches Speichern zeigt dann den Hinweis der ersten offenen Antwort. Das ist eine Meldung, die noch nicht gesehen wurde, und betrifft keinen Wert. Den Fall mit „Verwerfen“ hat der Frontend-Bericht selbst genannt (Z. 43).

Beobachtung außerhalb der Liste, älter als ath-laz.1, keine Klasse a:
- Nach einem Speichern ohne Offenes entfernt `clearDraft()` den Entwurf. Im selben Durchgang wechselt aber `dirty` von true auf false. Der Entwurfs-Effekt läuft deshalb und schreibt bei `curIdx !== 0` sofort einen neuen Entwurf mit dem gespeicherten Stand (1426: Wache `!dirty && curIdx === 0`).
- Dieselben Zeilen stehen schon an f64c2a8:1378 und 1793-1795, also vor ath-laz.1.
- Gelesene Folge beim nächsten Öffnen: Sätze und Felder gleichen ihrer Basis und nehmen den frischen Stand. Es geht kein Wert verloren und keiner wird überschrieben. `hasInput` (1402-1404) zählt aber auch gespeicherte Sätze, und das setzt vermutlich `restored`/`dirty` ohne echte Eingabe. Am Bildschirm nicht gesehen.
- Vorschlag an den Lead: prüfen, ob es dafür schon einen Bead gibt; sonst als h-Befund festhalten (Datei `TrainingDayView.tsx`, Größe S).

Class closed: n/a (Runde 3)

Evidence:
- Gelesen:
  - `git diff c5c9fec...HEAD` vollständig (`TrainingDayView.tsx`, `slotStand.ts`, `test-slot-stand.mjs`).
  - `TrainingDayView.tsx` Z. 1300-1524, 1560-1910, 3195-3245, 3505-3565.
  - `slotStand.ts` Z. 200-414 und 540-731.
  - `Abschluss.tsx` Z. 86-115 und 296-373.
  - `Feedback.tsx` `hatHinweis`.
  - `git grep` an f64c2a8 für die ältere Wache und das ältere `clearDraft()`.
- Die Fälle in Befund 2 habe ich Zeile für Zeile gegen den Code von `sitzungNachSpeichern`, `sitzungAusEntwurf` und `saetzeOhneGeloeschtes` nachvollzogen. Node habe ich dafür nicht gestartet; die Werte sind Vergleiche, gerechnet wird nichts.
- Testprüfungen (Stufe standard), gegen ihren Text gelesen:
  - Die neuen Ansichtsprüfungen für Befund 1 und 2 und ihre Gegenproben ersetzen genau die geprüften Stellen: „Zeile nur ohne Meldung“, „Zeile nie“, „Entwurf immer/nie verworfen“, „bleibt, aber nicht neu geschrieben“, „immer neu geschrieben“, „Zähler nicht in den Abhängigkeiten“, „Entwurf ohne Ausgangswerte“.
  - Die Kettenprüfung Entwurf läuft gegen die echten `sitzungAusEntwurf` und `planeSitzung` (`server(...)`).
  - Grenze: Ob Zähler, Effekt und localStorage zusammenspielen, zeigen nur Textprüfungen. Zur Laufzeit klärt das der Device-Schritt (unten).
- Nichts ausgeführt, nichts kopiert, nichts verändert. `git status --short` ist leer.

Not checked:
- Laut Auftrag nicht gelaufen: `check.mjs`, `tsc`, `next build`, `node scripts/test-slot-stand.mjs` und eine Gegenprobe. Die Angaben „390 grün“ und „Gegenproben rot“ stammen aus dem Frontend-Bericht und sind nicht von mir bestätigt.
- Lokale Datenbank nicht angefasst.
- Die Fixes zu Befund 3 und 4 (h) habe ich nur gelesen, soweit sie die Regressionsfrage berühren.
- Bildschirm, Device-Schritte:
  - Befund 1: Live, Dauer 60, „Training speichern“, während „Speichern…“ die Anstrengung 7 tippen. Danach müssen „Training gespeichert.“ und „Ungespeicherte Eingaben“ untereinander stehen.
  - Befund 2: danach in der App wegnavigieren, als Athletin 45 eintragen, Live wieder öffnen. Erwartet: Dauer 45, Anstrengung 7.
  - Regression: Athletin, Abschluss mit Hinweis, während „Speichern …“ eine Anstrengung antippen. Erwartet: zweites Speichern, dann „Fertig“ mit dem ersten Hinweis und „Weiter“.
- Statistik und Ladezeit: keine Kennzahl und kein Lader berührt.

Blocked tool calls: none (`git show f64c2a8:… --output=<Datei>` gab den Inhalt auf die Konsole aus statt in die Datei. Das war keine Sperre, nur falsche Benutzung; ich habe stattdessen `git grep` an f64c2a8 benutzt. Die Datei `/private/tmp/claude-501/s/525706228524/scratchpad/tdv-vor.tsx` kann dabei leer im Scratchpad liegen geblieben sein, außerhalb des Projekts.)

### Documentation

## Documentation report — ath-laz.1
Did:
- `ARCHITEKTUR.md`, Zeile „Was schreibt das Speichern einer offenen Seite …": Absatz zu Dauer und Anstrengung (Serverregel `planeSitzung`, `sitzungsFehler`, Meldungen, `MEHRERE_SITZUNGEN`, `sitzung` im Ergebnis; Seitenregeln in `slotStand.ts`; was nach dem Speichern offen bleibt). Die benannte Grenze zu ath-laz.1 gestrichen, dafür zwei Grenzen aufgenommen (Entwurf ohne Ausgangswerte, F5b offen). Alle genannten Funktionen per grep in `offeneSeite.ts` und `slotStand.ts` gefunden.
- `docs/aenderungen.md`: neue Zeile `task/ath-laz.1-dauer-anstrengung` (28.12.), Migration nein. In der Zeile zu ath-laz die Grenze „Dauer und Anstrengung schreibt das Speichern weiter …" gestrichen, weil sie nicht mehr stimmt.
- `docs/fehlerarchiv.md`: zwei Zeilen, beide Muster „Halb umgestellt" (Ursprungsfehler; der Fix überschrieb selbst, samt zwei Folgen aus Runde 2).
- `docs/training-funktionen.md`: Entwurf-Satz (Zeile ~47) und Abschluss-Zeile (~387) ergänzt.
Why: Bericht Backend 1, Frontend 1 bis 3, Prüfungen 1 bis 3 und `git diff f64c2a8...HEAD --stat`; Wortlaut der Meldungen aus dem Backend-Bericht. Zahlen habe ich nicht neu gerechnet; es stehen keine Testzahlen in den Dokumenten.
Left for the lead: nichts markiert. Das Fehlerarchiv-Datum „28.12., lokal" und der Zusatz „Offen bis zum Device-Durchgang" in der zweiten Zeile sind zu streichen oder zu ergänzen, wenn der Device-Durchgang gelaufen ist. `docs/grosses-update.md` nicht angefasst (keine Migration).
Task summary (draft for the user):
- Eine offene Trainingsseite überschreibt Dauer und Anstrengung nicht mehr mit ihrem alten Stand; gespeichert wird nur, was die Seite gegenüber ihrem Ausgangswert geändert hat.
- Was man während des Speicherns tippt, bleibt stehen und ist als „Ungespeicherte Eingaben“ markiert, auch neben „Training gespeichert.“; im Abschluss kommt „Fertig“ erst nach dem nächsten Speichern.
- Neue Meldungen zu Dauer und Anstrengung („inzwischen geändert“, „gelöscht“, „auch eingetragen“, Uhr-Dauer nicht übernommen); keine Migration.
- Klicken: Live (Betreuer, iPad) Dauer 60 speichern, währenddessen Anstrengung 7 tippen; danach als Athletin 45 eintragen und Live neu öffnen. Athletin am iPhone: Abschluss mit Hinweis, während „Speichern …“ Anstrengung antippen.
- Offen für HG: F5b (Dauer leeren neben neuer Anstrengung: ablehnen, wie gebaut, oder mitlöschen); Device-Durchgang steht aus.
Questions raised: Der Critical-Bericht Runde 3 nennt eine ältere Beobachtung (`clearDraft()` und sofortiges Neuschreiben bei `curIdx !== 0`) und schlägt einen h-Befund vor; ich habe ihn nirgends eingetragen (Beads gehört dem Lead). Sonst none.
Blocked tool calls: none

### CI (lokaler Ersatz, GitHub startet keine Laeufe)
- 28.12.2026: tsc gruen und 129 Testskripte in drei Teilen, 0 rot, am Arbeitsstand vor einer reinen Wortberichtigung in ARCHITEKTUR.md; die vier Tests, die Dokumente lesen, danach erneut gruen; `next build` Ausgang 0 an 2151d51.

### Browser-Messung des Leads (28.12.2026, 2151d51, Produktionsbau, Demo-Daten)
Skripte: `evidence/ath-laz.1/browser-betreuer.mjs` (iPad quer), `browser-athlet.mjs` (393x852). Alle Erwartungen getroffen.
1. Seite kennt 30, inzwischen 60, Seite aendert nur die Anstrengung: 60 / RPE 7, Meldung „Die Dauer wurde inzwischen geändert; die neuere Fassung bleibt.“; zweites Speichern 60 / RPE 8.
2. Beide aendern die Dauer: Seite gilt (45), Meldung „auch eingetragen; deine Fassung gilt“.
3. Dauer geleert, inzwischen Anstrengung gespeichert: abgelehnt mit Satz, Datenbank unveraendert.
4. Waehrend des Speicherns Anstrengung 7 getippt: „Training gespeichert.“ und „Ungespeicherte Eingaben“ untereinander; spaeter 45 von anderer Seite, wieder geoeffnet: 45 und 7; gespeichert 45 / RPE 7, nichts mehr offen.
5. Entwurf ohne Ausgangswerte neben gespeicherter Dauer: das Gespeicherte (60) gilt.
6. Athlet, Vorschlag der Uhr 25, inzwischen 60 eingetragen: 60 bleibt, Satz „Die Dauer aus der Uhr wurde nicht übernommen; die gespeicherte bleibt.“, „Weiter“ statt Selbstlauf.
7. Athlet tippt waehrend „Speichern …“ von 7 auf 8 um: 45 / RPE 8, Abschluss mit Hinweis.
Nicht gemessen: Wechsel zwischen zwei Einheiten auf derselben Seite (nur Test und Lesen), Safari auf einem echten iPhone.
