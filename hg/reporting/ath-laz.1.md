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
