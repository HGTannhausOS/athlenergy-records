# Report — ath-2su

## Task: ath-2su
Bead: ath-2su · Branch: task/ath-2su-datum-reste
Plan: hg/implementation_plan/ath-2su.md — mit ath-9rw. Freigabe: HG 30.12., Nachtdialog (bauen und prüfen). Review depth: standard.

### Dispatched
- backend 1 · ctx_d55e6ff64c85 → 80581fa
- docs 1 · ctx_72142bb7667d → c27bfc1
- critical 1 · ctx_67d287f673f7 → concerns, 1 a, 2 h
- backend 2 · ctx_17f922662469 → 37d2eb0
- frontend 1 · ctx_77e5879258bd → 32e719f (samt Doku-Nachtrag des Leads)
- critical 2 · ctx_64d7a2d50e3f → pass, 1 h

### Cross-agent adjustments
- Frontend war im Plan nicht vorgesehen: Der neue Satz des Servers kam im Start nicht an und verschwand in der Betreuer-Erfassung (critical 1 und Browserlauf des Leads). Vom Lead entschieden: Option `ohneNeulesenBeiAbsage` im gemeinsamen Hook `useActionResult`, Standard unverändert, nur der Warm-up-Block setzt sie.
- Browserprüfung durch den Lead mit eigenem Skript statt device: braucht einen Einheiten-Plan, den es in den Demo-Daten nicht gibt (vorübergehend umgestellt, zurückgesetzt, gezählt). datum-2su.txt ist der Lauf VOR frontend 1: 9 ok, 1 rot (Satz beim Betreuer weg). Nach der Korrektur hat frontend 1 gemessen, der Lead hat das Skript nicht wiederholt.

### Blocked tool calls
- Alle sechs Durchgänge: keine laut Bericht → Audit-Log gelesen: keine Ablehnung

### Review
Diff r1: concerns, 1 a (Athlet kommt nach der Absage nicht weiter), 2 h → alle drei geschlossen (r2). r2: pass, 1 h.

### Findings routed
- ath-pw45 (h). ath-1wj geschlossen (seit ath-9bs behoben). ath-cx4 bleibt zurückgestellt; ath-ksuk ergänzt (vierter Aufrufer).

### Autopilot decisions
not under autopilot

### CI
- GitHub gesperrt (ath-ruq). Lokal an 32e719f: tsc, 155 von 155 Testskripten; `next build` exit 0. Belege: evidence/ath-2su/lead.
- Gate B: offen, wartet auf HG (Kleinigkeiten: kein Merge ohne Ja).

### Documentation
- docs 1; Nachtrag zu frontend 1 vom Lead (ARCHITEKTUR, Fehlerarchiv, Änderungen, Fahrplan).

### Specialist reports

## Backend report — ath-2su (mit ath-9rw), Pass 1

Did:
- **Punkt 1, `datumSichern`** (`src/app/training/actions.ts`, in `speichereTag`): Beim Wochentags-Plan wird `logged_date` jetzt nur gesetzt, solange es leer ist: `.update({ logged_date: heute }).eq("id", dayId).is("logged_date", null)`. 0 Zeilen gelten als „ein anderes Gerät hat es gesetzt“: `datumGesichert: true`, „Training gespeichert.“, ohne Hinweis. Ein Fehler mit Antwort, keine Antwort und ein Wurf ergeben weiter den Hinweis („Training gespeichert; Datum der Einheit nicht gesichert.“, `datumGesichert: false`). `datumGesichert` behält seine Bedeutung. Es gibt kein `.select()` und keine Runde mehr.
- **Punkt 2, Freigabe ohne Antwort** (`coreSave`, `catch`): Die Freigabe hat jetzt drei Ausgänge statt `freigegeben` ja/nein:
  - `frei`: kein Fehler.
  - `steht`: nicht versucht, oder die Datenbank hat mit einem Fehler geantwortet. Dann wie bisher `DATUM_SCHRITT` im Protokoll.
  - `offen`: `ohneAntwort(error)` aus `lib/actionGuard`, oder ein Wurf.

  Bei `offen` wird derselbe Fehler als `SchrittFehler` mit `unbekannt: true` weitergeworfen. Sein Text nennt die Freigabe: `"<ursprüngliche Meldung>; Datum der Einheit zurücksetzen fehlgeschlagen: <Grund>"`. Die Meldung kommt aus `meldungNachFehler` (lib/actionGuard): ohne erledigten Schritt „Ergebnis unbekannt. Bitte die Seite neu laden und prüfen. Meldung: …“, mit einer Übungswahl davor „Teilweise gespeichert: Übungswahl festhalten. Nicht: …; Datum der Einheit zurücksetzen fehlgeschlagen: Netz weg. Ob dieser Schritt ausgeführt wurde, ist unbekannt. …“. Für „keine Antwort“ gibt es keine eigene Regel: Erkannt wird über `ohneAntwort`, gemeldet über den Zustand „unbekannt“, den actionGuard schon kennt. `src/lib/actionGuard.ts` ist nicht geändert; aus ihm kommen neu `isNextControlFlow`, `messageOf` und `ohneAntwort` als Import. Eine Next-Umleitung wird nicht eingewickelt. Neue Konstante `DATUM_ZURUECK`.
- **Punkt 3, Test mit Gegenprobe**: `scripts/test-einheit-datum.mjs`, Teil J3. Er prüft am Syntaxbaum von TypeScript, also am Rumpf von `speichereTag` in der echten Datei:
  - Die erste schreibende Anweisung ist der Datumsanspruch `if (tpObj.mode === "unit") {`, und davor schreibt keine.
  - Danach gibt keine Anweisung etwas anderes zurück als ein wörtliches Objekt mit `ok: true`. Als Absage zählen auch eine Variable, ein gespreiztes Objekt und eine Typumwandlung.
  - Es gibt genau eine Erfolgsrückgabe.

  „Schreibt“ heißt: Aufruf von `.update/.upsert/.insert/.delete`, `waehleUebung` oder `loescheBeginne`. Dazu kommen 8 Gegenproben: eine Absage nach dem ersten Schreiben, als Typumwandlung, gespreizt, hinter einer Variablen, ganz am Ende; eine Wahl vor dem Anspruch; Sätze vor dem Anspruch; ein nicht mehr wörtlicher Erfolg. Alle 8 werden rot. Dass die Absagen im Anspruch selbst nur nach 0 Zeilen kommen, also ohne Schreiben, prüft weiter I5 am lebenden Stand. Den Hinweis darauf habe ich in den Kommentar an `neuZeichnenAusser` geschrieben.
- **Punkt 4, `setWarmupDone`**:
  - Die Aktion liest in derselben Abfrage wie bisher (keine Runde mehr) jetzt `week, weekday, logged_date, training_plans!inner(player_id, mode, start_date)` und vergleicht `plan.player_id` zusätzlich im Code, wie `speichereTag`.
  - Danach ruft sie `pruefeDatumDerEinheit({ plan, tag, heute: heuteBerlin(), logDate, wer: targetPlayerId ? "betreuer" : "athlet", fuer: "haken" })`. Betreuer haben keine Startsperre.
  - Die eigene Startsperre vor dem Lesen (`startAb`) ist entfernt. Die Regel beantwortet dieselbe Frage, und zwei Antworten wollte ich nicht. Der Import von `startAb` ist weg.
  - Den Schreibfehler meldet jetzt `schreibAktion` mit `s.muss(…, "Warm-up abhaken" | "Warm-up-Haken zurücknehmen")`: „Nicht gespeichert. Warm-up abhaken fehlgeschlagen: …“ bei einer Antwort, „Ergebnis unbekannt. …“ ohne. Vorher ging nur `error.message` an die Seite.
  - Neu gezeichnet wird nach Erfolg und Fehler (`danach`), nach einer Absage nicht, wie `neuZeichnenAusser`.
  - `src/lib/training/einheitDatum.ts` (der Brief erlaubt das für einen eigenen Satz): `pruefeDatumDerEinheit` nimmt wahlweise `fuer?: "eingaben" | "haken"`. Nur der Satz von Regel 7 unterscheidet sich: „Nicht gespeichert: Diese Einheit ist inzwischen unter dem TT.MM.JJJJ gespeichert. Bitte die Seite neu laden.“ Der Standard und alle anderen Sätze sind unverändert. Die Kopfzeilen nennen jetzt `setWarmupDone` als Aufrufer.
- **Tests**: `scripts/test-einheit-datum.mjs`, neuer Teil J, im Block von Teil I, wo dessen Attrappen stehen. Die Zahl der Prüfungen steigt von 471 auf 554 (+83), darunter 17 Gegenproben über `ladeMit` an der echten Aktionsdatei und 8 am Syntaxbaum. Der Kopf des Skripts nennt Teil J.
  - J1: Ein anderes Gerät setzt das Datum zwischen Lesen und Setzen: Es bleibt, das Speichern ist gesichert, das Update trägt `is null`. Fehler mit Antwort, ohne Antwort und als Wurf ergeben je den Hinweis.
  - J2: Freigabe ohne Antwort, als Wurf und nach einer Übungswahl. Daneben bleibt unverändert: Freigabe mit Antwort abgelehnt, und Freigabe gelungen.
  - J4: 14 Wege für den Haken: angenommen, abgelehnt, nichts geschrieben, nicht neu gezeichnet. Dazu je einen Schreibfehler mit und ohne Antwort.
- Eine bestehende Gegenprobe (`"ohne Datumsprüfung"`, Anker `  if (datumFehler) return …`) traf nach meiner ersten Fassung zweimal. Ich habe sie nicht abgeschwächt, sondern die neue Variable in `setWarmupDone` `hakenAbsage` genannt. Der Anker ist wieder eindeutig.

Why:
- Punkt 1: Gelesen wird vor dem ersten Schreiben, gesetzt am Ende. Dazwischen kann ein zweites Gerät gespeichert haben, über Mitternacht unter seinem Tag. Ohne Bedingung überschrieb das spätere Speichern das „Lock“-Datum des ersten. Die Lead-Vorgabe, 0 Zeilen als Erfolg zu werten, trägt nur, weil die einzige Bedingung `id` und `is null` ist und der Tag oben schon gelesen wurde. Es bleibt eine benannte Grenze, siehe unten.
- Punkt 2: Beide bisherigen Fassungen behaupteten etwas Unbekanntes. „Datum der Einheit sichern“ steht als erledigt da, obwohl die Freigabe es vielleicht gelöscht hat; „Nicht gespeichert.“ würde behaupten, das Datum sei leer. Der eine Zustand dafür ist actionGuards „unbekannt“. Die Freigabe steht im Fehlertext, damit „dieser Schritt“ in „Ob dieser Schritt ausgeführt wurde …“ sie meint und nicht den Satz-Schritt, der mit Antwort scheiterte.
- Punkt 3: Am Quelltext statt mit Szenarien. Die Aussage „nie ein `ok: false` nach einem Schreiben“ betrifft jeden Pfad, und Szenarien decken nur ihre eigenen ab.
- Punkt 4: Der Haken landete unter jedem Datum, das die Anfrage trug. Beim Einheiten-Plan nach Regel 7 lag er unter einem Datum, das die Seite nicht mehr liest (`trainingDay.ts:153-157` liest `warmup_completions` nur `eq("log_date", logDate)`), und war damit unsichtbar. Die Regel wird gerufen, nicht nachgebaut.

**Aufrufer von `setWarmupDone`, am Quelltext geprüft** (`grep -rn setWarmupDone src`): genau zwei Stellen, beide in einer `TrainingDayView`-Ansicht.
- `src/components/training/TrainingDayView.tsx:990` (`WarmupBlock`) und `src/components/training/modus/Start.tsx:105` schicken das `logDate`, das `TrainingDayView` als Prop bekommt (`TrainingDayView.tsx:3459` an `Start`, `:3783` an `WarmupBlock`).
- `TrainingDayView` wird nur von `src/app/training/[dayId]/page.tsx:53` (Athlet) und `src/app/admin/live/[dayId]/page.tsx:129` (Betreuer, Erfassung) gerendert. Beide übergeben `logDate={data.logDate}` aus `buildTrainingDay`.
- Dort gilt `logDate = datumDerEinheit({ plan, tag, heute: heuteBerlin(), wunsch })` (`src/lib/trainingDay.ts:102-107`). Das ist dieselbe Funktion, die `pruefeDatumDerEinheit` für den Wochentags-Plan fragt (`soll = datumDerEinheit(o)`).
- Beim Wochentags-Plan ist das Datum also genau das Datum des Tages. Beim Einheiten-Plan ist es `logged_date`, ein geltendes Wunschdatum vor heute oder heute; alle drei nimmt die Regel an, solange kein anderes Datum gesichert ist.
- Damit wird kein normaler Gebrauch abgelehnt. Abgelehnt werden nur Regel 7 (die Einheit ist inzwischen anderswo gesichert), die Startsperre des Athleten (wie vorher) und selbst gebaute Anfragen. J4 belegt die Wege an der echten Aktion: Wochentag heute, Nachtragen vor 3 Tagen, Betreuer morgen, Einheit ungesichert gestern, Einheit gesichert gestern unter gestern.
- Nicht im Browser geprüft.

Evidence:
- `npx tsc --noEmit`: ohne Ausgabe, Exitcode 0. Gelaufen vor den Tests und noch einmal danach.
- `node scripts/check.mjs einheit-datum`: `GRUEN – tsc und 1 Testskripte` (zuletzt nach der Änderung am Kopfkommentar).
- `node scripts/check.mjs plan-zugang`: `GRUEN – tsc und 2 Testskripte`. Die Anker von Z1 (`let playerId = me.id;\n  if (targetPlayerId) {`, `    playerId = targetPlayerId;\n  }\n`) greifen unverändert. Ich musste dort nichts anpassen.
- `node scripts/check.mjs konto`: `GRUEN – tsc und 1 Testskripte`. Ich musste nichts anpassen; der Eintrag `actions.ts#setWarmupDone` (Join auf `training_plans.player_id`, „Kein Trainingstag.“) stimmt weiter.
- Direkt: `node scripts/test-einheit-datum.mjs` ergab „einheit-datum: 554 Prüfungen bestanden (TZ=System)“, `TZ=UTC node scripts/test-einheit-datum.mjs` „554 Prüfungen bestanden (TZ=UTC)“. Vor Teil J: 471.
- Gegenproben, mit `GEGENPROBEN=1` gelesen (Konventionen C: welche Prüfung rot wird, nicht nur ob):
  - J1 ohne `is null`: rot sind „J1 … das erste Datum bleibt“ und „… gesetzt nur, solange leer“.
  - J1 0 Zeilen als nicht gesichert: rot ist „J1 … gespeichert, gesichert, ohne Hinweis“.
  - J2 wie vor ath-2su: rot sind alle fünf Prüfungen zu „ohne Antwort“, „Wurf“ und „nach einer Übungswahl“.
  - J2 jeder Fehler gilt als offen: rot ist „Freigabe mit Antwort abgelehnt: Datum steht“.
  - J2 Wurf gilt als abgelehnt: rot sind die beiden Wurf-Prüfungen.
  - J4 ohne Datumsregel: rot sind alle 18 Absage-Prüfungen.
  - J4 Startsperre auch für Betreuer: rot ist „Betreuer morgen: frei“.
  - J4 Startsperre für niemanden: rot ist „Athlet morgen“.
  - J4 Satz von Regel 7 zum Eintragen: rot sind „Regel 7 (Athlet/Betreuer): abgelehnt“.
  - J4 Neuzeichnen nach Absage: rot sind alle sechs „nicht neu gezeichnet“.
  - J4 ohne Vergleich des Athleten: rot ist „fremder Tag“.
  - J4 Schreibfehler roh: rot sind beide Schreibfehler-Prüfungen.
  - Die 8 J3-Gegenproben schlagen an; das Skript hätte sonst „FAIL Gegenprobe J3 … blieb grün“ gedruckt.
- Nicht gelaufen: der volle `check.mjs` (laut Brief nicht), `next build`, `next lint`, Browser und alles am lokalen Stack.
- Mechanisch gesucht (Familie „halb umgestellt“):
  - `grep -rn "pruefeDatumDerEinheit(" src`: `actions.ts` (coreSave ×2, setWarmupDone) und `einheitDatum.ts` (`heuteTrainierbar`). `fuer` fehlt überall außer beim Haken, also gilt dort der Standard.
  - `grep -rn setWarmupDone src scripts`: die zwei Aufrufer oben und die Anker in `test-plan-zugang-aufrufe.mjs` und `test-konto-der-seite.mjs`.

Questions raised: none

**Benannte Grenzen (für Critical und HG):**
- Punkt 1: 0 Zeilen hieße auch „Tag inzwischen gelöscht“. Dann stünde `datumGesichert: true`. Dafür müsste der Tag zwischen den letzten Schreibschritten und dem Setzen gelöscht werden; die Sätze davor hängen an seinen Slots. Ich unterscheide das nicht (Brief: 0 Zeilen sind Erfolg).
- Punkt 2: `meldungNachFehler` kürzt den Text auf 200 Zeichen (`technik`). Ist die ursprüngliche Datenbankmeldung sehr lang, fällt der Satz über die Freigabe weg. Der Zustand vorn („Ergebnis unbekannt.“ bzw. „Ob dieser Schritt … unbekannt“) bleibt richtig.
- Punkt 3: Ein neuer schreibender Helfer unter anderem Namen wäre für J3 unsichtbar; er gehört dann in `SCHREIBER`. Rückgaben in verschachtelten Funktionen zählen nicht, weil sie nicht aus `speichereTag` zurückgeben. Steht im Testkommentar.
- Punkt 4 (laut Plan als Grenze zu benennen): Der Haken sichert das Datum der Einheit nicht. Hakt jemand beim Einheiten-Plan unter heute ab und speichert danach unter einem Wunschdatum (gestern), bleibt der Haken unter heute. Steht im Kommentar an der Prüfung.
- J4 „fremder Tag“ prüft den Vergleich `plan.player_id !== playerId` im Code. Die Attrappe kennt den `!inner`-Filter der Abfrage nicht. Den Filter selbst prüft nur die echte Datenbank, wie vorher.
- Sichtbar: nur im Fehlerfall, wie geplant. Neu kommen dazu der Satz zu Regel 7 beim Haken und die Datumssätze der Regel (Wochentag falsch, Einheit in der Zukunft). Den Satz „Diese Einheit startet erst am …“ gab es schon, beim Einheiten-Plan in der Zukunft heißt er jetzt „Nicht gespeichert: Eine Einheit kann nicht in der Zukunft liegen.“ Wie `WarmupBlock` (`melde`) und `Start` (`aktionsAntwort`) diese Sätze zeigen, habe ich nicht angesehen (frontend/device).

Blockers: none

Blocked tool calls: none

### Für den docs-Durchgang
- `ARCHITEKTUR.md` Zeile 89 (Zeile „Unter welchem Datum steht eine Einheit …“):
  - `pruefeDatumDerEinheit` hat das neue `fuer: "haken"` (Satz zu Regel 7 beim Warm-up: „… gespeichert. Bitte die Seite neu laden.“) und den Aufrufer `setWarmupDone`.
  - Aus den „Benannten Grenzen“ fallen zwei Sätze weg: „der Wochentags-Plan setzt `logged_date` weiter ohne Bedingung“ (jetzt `is null`, 0 Zeilen = gesichert) und „der Warm-up-Haken (`setWarmupDone`) liegt unter dem Datum der Seite und fragt Regel 7 nicht“ (er fragt jetzt die ganze Regel).
  - Neu als Grenze: Der Haken sichert das Datum nicht; Haken unter heute, Speichern unter gestern lässt den Haken unter heute.
  - Zur Freigabe: Ohne Antwort ist der Ausgang „unbekannt“ (lib/actionGuard), nicht „Teilweise gespeichert: Datum der Einheit sichern“.
  - Die Testnennung bekommt Teil J von `scripts/test-einheit-datum.mjs`.
- `docs/aenderungen.md`, eine Zeile, Vorschlag: „ath-2su: Datum der Einheit – Wochentags-Datum nur, solange leer; Freigabe ohne Antwort meldet ‚unbekannt‘; Warm-up-Haken fragt die Datumsregel (eigener Satz zu Regel 7), Schreibfehler als Satz mit Zustand.“
- `docs/befunde.md`: Die Zeilen zu den Dateien des Diffs habe ich nicht abgeglichen (kein Auftrag in Punkt 1–4); das ist für den docs-Durchgang offen.
- Keine neue Migration und keine Zählabfrage: Der Plan berührt die echte Datenbank nicht.

### Geänderte Dateien
- `src/app/training/actions.ts`
- `src/lib/training/einheitDatum.ts`
- `scripts/test-einheit-datum.mjs`

Nicht geändert: `src/lib/actionGuard.ts`, `scripts/test-plan-zugang-aufrufe.mjs`, `scripts/test-konto-der-seite.mjs`. Ich habe nichts committet, nichts gelöscht und keine anderen Dateien im Arbeitsbaum hinterlassen; die Gegenproben schreiben ihre Kopien in ein `mkdtemp` unter dem System-Temp, wie das Skript es schon tat.

## Backend report — ath-2su (mit ath-9rw), Pass 2

Did:
- **Befund 2, J3** (`scripts/test-einheit-datum.mjs`, Funktion `reihenfolge`):
  - `okWahr` verlangt jetzt **genau eine** Eigenschaft namens `ok`, gezählt über jede Eigenschaft mit festem Namen (auch `"ok"`, `["ok"]`, Kurzform und Getter). Sie muss ein `PropertyAssignment` mit wörtlichem `true` sein.
  - Nach `ok` sind nur zwei Dinge erlaubt: Eigenschaften mit festem Namen und Spreads, die nachweislich kein `ok` tragen. Das prüft `traegtKeinOk` am Aufbau des Ausdrucks, nicht am Wortlaut:
    - `hinweisWenn(…)` gilt nur, wenn es als Wert und ohne Umbenennung aus `@/lib/actionGuard` importiert ist und der Name sonst nirgends im Text vergeben wird.
    - wörtliche Objekte ohne `ok`, auch hinter `? :` und in Klammern, rekursiv. Darunter fällt `...(sitzung ? { sitzung: … } : {})`.
    - Jeder andere Spread (ein Aufruf, eine Variable) zählt als Absage, ebenso ein berechneter Name nach `ok`. Was vor `ok` steht, wird von `ok: true` überschrieben und deshalb nicht geprüft.
  - Neue Prüfung „J3 hinweisWenn (lib/actionGuard) trägt nie ok“ an der echten Funktion: `Object.keys(hinweisWenn(true/false))` muss `["hinweis"]` bzw. `[]` sein. Damit trägt die Ausnahme für `hinweisWenn` nicht nur der Name, sondern auch das, was die Funktion zurückgibt.
  - `rpc` steht jetzt in `SCHREIB_METHODEN`.
  - Gegenproben: M1, M2 und M3 so, wie die Sonde sie baut. Dazu drei Ränder: ein Spread unbekannter Herkunft nach `ok`, ein überschattetes `hinweisWenn` und ein berechneter Name nach `ok`. Der Kommentar über J3 beschreibt die neue Regel.
- **Befund 3, `coreSave`** (`src/app/training/actions.ts`, `catch`, Freigabe `offen`):
  - Ein `SchrittFehler` wird wie bisher als `SchrittFehler(text, e.code, true)` weitergeworfen.
  - Jeder andere Wurf wird jetzt als `Error` mit dem erweiterten Text und **dem `name` des Originals** weitergeworfen: `Object.assign(new Error(text), { name: e?.name })`. Den Code ins Protokoll schreibt weiter `codeVon` selbst, samt seiner Prüfung (`/^[A-Za-z]{1,40}$/`, sonst „unbekannt“). Es gibt keine zweite Fassung und kein neues Export. `src/lib/actionGuard.ts` ist nicht angefasst.
  - Die Meldung bleibt gleich: `meldungNachFehler` behandelt einen Fehler, der kein `SchrittFehler` ist, ohnehin als `unbekannt` (actionGuard.ts:321). „Ergebnis unbekannt …“ bzw. „Ob dieser Schritt ausgeführt wurde, ist unbekannt“ kommt also wie vorher.
  - `satz` wird absichtlich **nicht** durchgereicht (der Review nannte das „optional“). Ein `satz` ersetzt in `meldungNachFehler` (:323-326) den ganzen Zustand, und „unbekannt“ fiele weg. Das steht im Kommentar an der Stelle.
  - Neue Prüfung in J2: Die Wahl liest, die Anfrage wirft einen `TypeError` (kein SchrittFehler, vor dem ersten Schreiben am Datum), und die Freigabe bleibt ohne Antwort. Erwartet wird erstens die Meldung „Ergebnis unbekannt. Bitte die Seite neu laden und prüfen. Meldung: x ist undefiniert; Datum der Einheit zurücksetzen fehlgeschlagen: Netz weg.“ und zweitens im Server-Protokoll (`console.error`, abgefangen) der Code `["TypeError"]`. Dazu eine Gegenprobe am echten Text, die zur alten Form `SchrittFehler(text, "datum-offen", true)` zurückkehrt.

Why:
- J3: Die Sonde des Reviewers zeigte, dass `okWahr` das erste `ok: true` nahm und alles danach übersah. Die Regel „genau ein `ok`, danach nichts, was `ok` tragen kann“ schließt M1 und M2 als Klasse. Ein Vergleich mit dem Wortlaut der zwei heutigen Spreads hätte bei jeder Umformulierung rot gezeigt, aber eine neue, harmlose Spread-Form nicht von einer gefährlichen unterschieden. Der Aufbau des Ausdrucks unterscheidet sie, und für den einen Aufruf, der kein wörtliches Objekt ist, prüft die Kontrolle die echte Funktion.
- `coreSave`: `codeVon` liest beim Fehler, der kein `SchrittFehler` ist, nur `name`. Bleibt der Name am weitergeworfenen Fehler, schreibt `codeVon` genau das, was es ohne die Einwicklung geschrieben hätte. Dafür braucht es weder ein Export noch eine Kopie der Prüfung.

Evidence:
- `npx tsc --noEmit`: ohne Ausgabe, Exitcode 0.
- `node scripts/check.mjs einheit-datum`: „GRUEN – tsc und 1 Testskripte (12.5 s)“.
- `GEGENPROBEN=1 node scripts/test-einheit-datum.mjs`: „einheit-datum: 563 Prüfungen bestanden (TZ=System).“ Vorher waren es 554. Die +9 sind 6 J3-Gegenproben, 1 Prüfung an `hinweisWenn`, 1 J2-Prüfung zum Protokollcode und 1 J2-Gegenprobe (554 + 6 + 1 + 1 + 1 = 563).
- Welche Prüfung rot wird (Konventionen C), aus derselben Ausgabe:
  - J2 „Wurf als SchrittFehler ‚datum-offen‘ wie vor der Korrektur“: rot ist genau „J2 Wurf ohne SchrittFehler, Freigabe ohne Antwort: unbekannt, Protokoll nennt den Wurf“.
  - Die neue J2-Prüfung wird außerdem rot unter den bestehenden Gegenproben „ohne Antwort wie vor ath-2su“ (×2), „offen, aber nicht als unbekannt gemeldet“ und „keine Antwort nicht erkannt“, wie es sein soll.
  - Die J3-Gegenproben schlagen alle an; sonst hätte das Skript „FAIL Gegenprobe J3 … blieb grün“ gedruckt.
- Die Sonde des Reviewers (`…/ath-2su-r1/critical/j3-probe.mjs`), unverändert gegen den neuen Stand gelaufen:
  ```
  unveraendert: J3 GRUEN
  M1 ok:false nach ok:true gespreizt: J3 rot {…"absagenDanach":["return {"],"erfolgeDanach":0}
  M2 doppelter Schluessel ok: J3 rot {…"absagenDanach":["return {"],"erfolgeDanach":0}
  M3 Schreiben ueber rpc vor dem Anspruch: J3 rot {"ersterSchreiberIstAnspruch":false,"schreibtDavor":["await admin.rpc(\"schreibe_etwas\", {});"],…}
  M4 Kontrolle: Absage nach dem ersten Schreiben: J3 rot {…}
  ```
- Haben die neuen J3-Gegenproben Zähne? Geprüft mit einem eigenen Skript in meinem Scratchpad, `/private/tmp/claude-501/s/284935114718/scratchpad/j3-zaehne.mjs`. Es schneidet `reihenfolge` wie die Sonde einmal aus der alten Fassung (`git show HEAD:…`, nur lesend) und einmal aus der neuen und wendet dieselben sechs Ersetzungen an:
  ```
  unveraendert: alt: GRUEN, neu: GRUEN
  M1: alt: GRUEN, neu: rot
  M2: alt: GRUEN, neu: rot
  M3: alt: GRUEN, neu: rot
  Spread unbekannt: alt: GRUEN, neu: rot
  hinweisWenn ueberschattet: alt: GRUEN, neu: rot
  berechneter Name: alt: GRUEN, neu: rot
  ```
- Mechanisch gesucht (Familie „halb umgestellt“): `grep -rln "datum-offen\|DATUM_ZURUECK\|e instanceof SchrittFehler ? e.code" scripts src` findet nur die beiden Dateien dieses Passes. Kein anderes Testskript hat einen Anker auf die geänderte Stelle.
- Nicht gelaufen: der volle `check.mjs` (laut Brief nicht), `plan-zugang`, `konto`, `next build`, `next lint` und alles am lokalen Stack.

Questions raised: none

**Benannte Grenzen:**
- J3 prüft nur, ob `hinweisWenn` überschattet ist, am Text von `actions.ts`. Gibt `hinweisWenn` in `lib/actionGuard` einmal `ok` zurück, wird die eigene Prüfung an der echten Funktion rot.
- J3 bleibt vorsichtig: `return ({ ok: true })` (Klammern) und `return { ok: true } as …` zählen als Absage. Heute steht das nicht da.
- Der neue `Error` in `coreSave` verliert die Klasse des Originals (etwa `TypeError` als Klasse; als `name` bleibt es). Kein Leser fragt die Klasse ab: `guard` liest `isNextControlFlow` (vorher ausgeschlossen), `codeVon` liest `name`, `meldungNachFehler` liest `instanceof SchrittFehler` und `message`.

Blockers: none

Blocked tool calls: none. Am Rand: Ein erster Versuch, die alte Fassung mit `git show HEAD:scripts/test-einheit-datum.mjs --output=<scratchpad>/test-alt.mjs` in eine Datei zu schreiben, hat den Inhalt auf die Standardausgabe gegeben, und die Datei taugte nicht. Abgewiesen hat das nichts. Ich habe es über `execFileSync("git", ["show", …])` im Skript gelöst, nur lesend. Die Datei `/private/tmp/claude-501/s/284935114718/scratchpad/test-alt.mjs` bleibt dort liegen (Scratchpad, nicht im Arbeitsbaum; kein `rm` laut Brief).

### Für den docs-Durchgang
- `ARCHITEKTUR.md`, Testnennung zu Teil J: J3 prüft jetzt „genau ein `ok`, danach nur Spreads ohne `ok`; `rpc` zählt als Schreiben“. J2 prüft auch den Protokollcode bei einem Wurf ohne SchrittFehler. Eine neue Regel in `lib/` gibt es nicht.

### Geänderte Dateien
- `scripts/test-einheit-datum.mjs`
- `src/app/training/actions.ts`

Nicht geändert: `src/lib/actionGuard.ts`, keine Komponenten (Befund 1 gehört dem Frontend). Ich habe nichts committet und nichts gelöscht. `git status --short` zeigt nur die zwei Dateien oben.

## Frontend report — ath-2su (mit ath-9rw), Pass 1

Did:
- **Punkt 1, Start (Athlet)** — `src/components/training/modus/Start.tsx`, neu `src/components/training/modus/startMeldung.ts`:
  - Nach einer Absage zeigt der Start den Satz des Servers, wenn er der der Datumsregel ist (beginnt mit „Nicht gespeichert:“, dazu die Startsperre „Diese Einheit startet erst am …“). Regel 7 lautet dort „… inzwischen unter dem 29.12.2026 gespeichert. Bitte die Seite neu laden.“
  - Ein unbekannter Ausgang zeigt den einen Satz von `lib/aktionsAntwort` (`ERGEBNIS_UNBEKANNT`), ohne den Text dahinter („… Meldung: <Datenbank>“).
  - Alles andere (Schreib- und Lesefehler mit Datenbanktext, „Kein Trainingstag.“) bleibt der feste Satz „Nicht gespeichert – bitte noch einmal tippen.“. Roher Datenbanktext füllt den Bildschirm nicht.
  - Ein Wurf geht jetzt als `undefined` durch `aktionsAntwort` (`.catch(() => undefined)`) und heißt damit „Ergebnis unbekannt“. Vorher `{ ok: false, message: "" }`, das als „Nicht gespeichert“ galt.
  - Kein neuer Baustein im Aussehen: derselbe `role="alert"`-Absatz.
  - Weiterkommen nach Regel 7: Neuladen zeigt die Einheit unter ihrem Datum, der Haken geht durch (im Browser gemessen).
- **Punkt 2, Betreuer-Warm-up** (`WarmupBlock`, nach Antwort des Leads: Option b):
  - **Ursache, gemessen.** Es gibt keinen eigenen Timer. `useActionResult` mit `still` liest nach jeder Absage die Seite neu (`router.refresh()`). Danach steht die Einheit unter `logged_date` = gestern, die Kopfzeile wechselt von 30.12. auf 29.12., und der `key` der Ansicht (`ansichtSchluessel(dayId, logDate)`, `admin/live/[dayId]/page.tsx:127`, absichtlich, F7) ändert sich. `TrainingDayView` samt `WarmupBlock` wird neu aufgebaut, der Satz ist weg. Messung vor der Änderung: Satz bei 300 ms da, bei 700 ms weg, nach 4 s Kopfzeile 29.12. Ablauf der Anfragen: POST, dann RSC-GET.
  - **Änderung.** Neue Option `ohneNeulesenBeiAbsage` in `src/components/useActionResult.ts` (Standard aus, also unverändert). Die Entscheidung steht in neuem `src/components/ausgang.ts` (`ausgangUnbekannt`, `liestNeu`): Bei einer klaren Absage mit gesetzter Option kein Neulesen, bei unbekanntem Ausgang (keine Antwort, „Ergebnis unbekannt“, Schreibfehler ohne Antwort) weiter Neulesen. Nach einem Wurf (`catch`) liest der Hook weiter immer neu. Gesetzt wird die Option nur in `WarmupBlock` (`TrainingDayView.tsx`). Der Grund steht in den Kommentaren von `ausgang.ts`, Hook und `WarmupBlock`.
  - `startMeldung` nutzt dieselbe `ausgangUnbekannt`: eine Antwort auf „ist es unbekannt?“, nicht zwei.
- **Punkt 3, Prüfung** — `scripts/test-nachtrag.mjs` (der Test der Trainingsansicht), neu die Teile A2, A3 und W13 bis W15:
  - A2: `startMeldung` gegen die **echten** Sätze aus `pruefeDatumDerEinheit` (Regel 7 am Haken, Zukunft, ungültiges Datum, falscher Wochentag, Startsperre), nicht gegen abgeschriebene. Dazu Datenbanktext, unbekannt und Wurf/leere Antwort über `aktionsAntwort`.
  - A3: `liestNeu` und `ausgangUnbekannt`: Standard liest bei Absage neu; mit Option nicht; bei unbekannt immer; nach Erfolg nie.
  - W13 (Start, Quelltext): ruft `startMeldung(r.message)`, Wurf als `undefined` durch `aktionsAntwort`, kein `message: ""`, kein fester Satz in der Ansicht. W14 (Hook): `router.refresh()` nach einer Antwort nur über `liestNeu`, nach einem Wurf immer, Option im Standard aus. W15: nur `WarmupBlock` setzt die Option.

Why:
- Punkt 1: critical Befund 1 (Klasse a): Der Athlet kam nach Regel 7 nicht weiter und bekam den falschen Rat. Die Regel steht in einem eigenen Modul, weil die Testskripte kein JSX kompilieren.
- Punkt 2: Das Neulesen nach einer klaren Absage bringt nichts (es wurde nichts geschrieben) und nimmt Satz und ungespeicherte Eingaben vom Bildschirm. Das entspricht `neuZeichnenAusser` serverseitig. Option statt zweitem Weg neben dem Hook, wie vom Lead entschieden.

Evidence:
- `npx tsc --noEmit`: keine Ausgabe, Exitcode 0 (nach dem letzten Edit, mit gestopptem Dev-Server; ein `check.mjs`, der während des laufenden Servers lief, wurde wegen `.next/types` rot: Race mit dem Server, kein Befund, danach wiederholt).
- `node scripts/check.mjs nachtrag`: GRUEN – tsc und 2 Testskripte. `node scripts/check.mjs entwurf`: GRUEN – tsc und 2 Testskripte. `node scripts/check.mjs aktions-antwort`: GRUEN – tsc und 1 Testskript (das Test der Hook-Quelle; meine Änderung am Hook bricht dessen H-Prüfungen nicht).
- `node scripts/test-nachtrag.mjs` direkt: `GRUEN test-nachtrag: 179/179`.
- **Gegenproben, Wortlaut der Ausgabe gelesen (welche Prüfung rot wurde):**
  - Mutanten von `startMeldung` (im Speicher): immer der feste Satz → rot „Regel 7 am Haken: der Satz des Servers kommt im Wortlaut an“; jeder Text durchgereicht → rot „Schreibfehler mit Antwort: fester Satz“; unbekannt nur bei genau einem Satz → rot „Schreibfehler ohne Antwort: unbekannt, ohne den Text dahinter“; Startsperre nicht im Wortlaut → rot „Startsperre: der Satz des Servers kommt im Wortlaut an“.
  - Mutanten von `ausgang.ts`: Option wirkungslos → rot „mit Option: klare Absage (Regel 7): kein Neulesen“; Option liest bei unbekannt nie neu → rot „mit Option: unbekannter Ausgang: Neulesen“; Standard liest nicht mehr neu → rot „Standard liest bei einer klaren Absage neu“; liest auch nach Erfolg neu → rot „ohne Misserfolg“; jeder Text gilt als unbekannt → rot „Regel 7 ist eine klare Absage“; Schreibfehler ohne Antwort gilt als klar → rot „Schreibfehler ohne Antwort (actionGuard)“.
  - Quelltext-Abweichungen W13 (7), W14 (5), W15 (2): je rot mit der erwarteten Meldung (Ausgabe des Skripts).
  - Zwei Mutanten meldeten erst „Stelle steht nicht mehr“, weil ich `startMeldung` auf `ausgangUnbekannt` umgestellt hatte; ich habe die Mutanten angepasst, nicht abgeschwächt.
- **Browser** (Port 3138, eigener Server, Skript `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-2su-datum-reste/frontend/haken-b.mjs`, Muster des Leads, Konten aus dem Worktree ath-hskc; letzter Lauf alle Prüfungen ok, Ausgabe `GRUEN`; der Lauf vor der Änderung am Hook war rot an genau der Betreuer-Prüfung, davor an den zwei Start-Prüfungen):
  - Vorher (nur Start, ohne die Änderung): Start „Nicht gespeichert – bitte noch einmal tippen.“ bei Regel 7 (rot), Wurf ebenfalls „Nicht gespeichert“ (rot); Betreuer: Satz bei 700 ms da, bei 1000 ms weg (rot).
  - Nachher Start (iPhone-Viewport 375 px): Satz „Nicht gespeichert: Diese Einheit ist inzwischen unter dem 29.12.2026 gespeichert. Bitte die Seite neu laden.“; Haken zurück, nichts geschrieben; Alarm liegt bei x = 33…342 in der Karte 16…359, Seite 375/375 (kein Überlauf); nach Neuladen geht der Haken durch (`2026-12-29:true`). Wurf (POST abgebrochen): „Ergebnis unbekannt. Bitte prüfen.“.
  - Nachher Betreuer (iPad quer): Satz steht bei 300, 700, 1000, 1500, 2500 und 4000 ms; Kopfzeile bleibt 30.12.26; eine offene Eingabe (Sprint, Distanz 450) ist noch da; Haken zurückgesprungen; „×“ schließt den Satz; der nächste Tipp zeigt ihn wieder; nach Neuladen Kopfzeile 29.12.26 und der Haken geht durch (`2026-12-29:true`).
  - Aufgeräumt: Das Skript stellt Plan-Modus, `logged_date` und Haken in der Demo-Datenbank wieder her (`finally`, ohne Fehlermeldung). `lokal-aufsetzen.mjs` nicht gelaufen.
- Nicht gelaufen: voller `check.mjs`, `next build`, `next lint`. Nicht im Browser: der Wurf-Fall am Betreuer-Warm-up (dort gilt „bei unbekannt immer neu lesen“; belegt nur durch A3 und W14, nicht durch eine Messung). Android, iPhone-Gerät, hell/dunkel nicht angesehen (device-Aufgabe).
- Server gestoppt: beide Dev-Server auf 3138 (Task-ID b1tl3lw1d und brisjv45e) per TaskStop beendet.

Questions raised:
- Punkt 2: Ursache liegt außerhalb meiner zwei Pfade (Hook, Seite-`key`) → Frage an den Lead (Optionen a/b/nur melden) → Antwort: (b), additive Option im Hook; umgesetzt wie oben.
- Hinweis zur Ablage, keine Frage: `ausgangUnbekannt` (Anfangsworte „Ergebnis unbekannt“) gehört fachlich in `lib/aktionsAntwort.ts` (backend) neben `ERGEBNIS_UNBEKANNT`. Ich habe es nach `src/components/ausgang.ts` gelegt, weil `src/lib` nicht mein Pfad ist; ein Zug dorthin wäre eine Kleinigkeit (S) für den backend-Durchgang.
- Benannte Grenze: `startMeldung` und `ausgangUnbekannt` erkennen die Sätze am Wortanfang („Nicht gespeichert:“, „Diese Einheit startet erst am“, „Ergebnis unbekannt“). Ändert backend einen dieser Sätze, wird A2 rot (es nimmt die echten Sätze aus `pruefeDatumDerEinheit`), nicht der Bildschirm still falsch. Für die Meldungen von `lib/actionGuard` (`meldungNachFehler`) gilt das nur über den Anfang „Ergebnis unbekannt“; die steht in A3 als Beispiel.
- Benannte Grenze W15: Die Prüfung „nur `WarmupBlock` setzt die Option“ sieht nur die Dateien in `PFAD` des Testskripts, nicht den ganzen `src`-Baum.

Blockers: none

Blocked tool calls: none

### Für den docs-Durchgang
- `ARCHITEKTUR.md`: eine Zeile für `src/components/ausgang.ts` (klare Absage oder unbekannter Ausgang, `liestNeu`; Option `ohneNeulesenBeiAbsage` des Hooks, nur im Warm-up-Block) und für `src/components/training/modus/startMeldung.ts` (was der Start nach einer Absage des Hakens sagt).
- `docs/aenderungen.md` (ath-2su, Vorschlag): „Warm-up-Haken: Der Start zeigt nach Regel 7 den Satz der Datumsregel statt ‚bitte noch einmal tippen‘, ein Wurf heißt ‚Ergebnis unbekannt‘; in der Betreuer-Erfassung bleibt die Absage stehen, bis sie geschlossen wird.“
- `docs/fehlerarchiv.md` (Muster „halb umgestellt“): ath-2su lehnte den Haken ab, aber der Start zeigte den neuen Satz nie, und das Neulesen nach der Absage nahm ihn in der Erfassung wieder weg.
- Neuer Device-Schritt (vom critical gewünscht): Haken im Start nach Regel 7 (iPhone), Satz bleibt im Betreuer-WarmupBlock stehen (iPad quer).

### Geänderte Dateien
- `src/components/training/modus/Start.tsx`
- `src/components/training/modus/startMeldung.ts` (neu)
- `src/components/ausgang.ts` (neu)
- `src/components/useActionResult.ts`
- `src/components/training/TrainingDayView.tsx` (nur `WarmupBlock`)
- `scripts/test-nachtrag.mjs`

Nichts committet, nichts gelöscht. Das Skript `haken-b.mjs` und das Bild `start-regel7.png` liegen im Scratch-Ordner (das Bild ist ein Handy-Screenshot der Demo-Daten ohne Gesundheitswerte; es bleibt im Scratch).

## Dokumentationsbericht — ath-2su (mit ath-9rw), Durchgang 1

Did:
- `ARCHITEKTUR.md`, Zeile „Unter welchem Datum steht eine Einheit …“ (Zeile 89), an Ort und Stelle erweitert:
  - `pruefeDatumDerEinheit`: Aufrufer `setWarmupDone`, neues `fuer: "haken"` mit eigenem Satz zu Regel 7 („… Bitte die Seite neu laden.“); Standard `eingaben` unverändert.
  - Freigabe ohne Antwort (`ohneAntwort`, `meldungNachFehler` aus `lib/actionGuard`) ergibt „unbekannt“, nicht „Teilweise gespeichert“.
  - Wochentags-Plan setzt `logged_date` nur, solange es leer ist (`is null`); 0 Zeilen gelten als gesichert.
  - Benannte Grenzen: Sätze „setzt weiter ohne Bedingung“ und „Haken fragt Regel 7 nicht“ gestrichen; neu: 0 Zeilen hieße auch „Tag gelöscht“ (nicht unterschieden), Haken sichert das Datum nicht.
  - Testnennung um Teil J ergänzt.
- `docs/aenderungen.md`: eine Zeile am Ende (30.12.), mit markierter Lücke „**Browser: folgt** (Lead)“ in der Spalte „Sichtbar?“.
- `docs/grosses-update.md`: neuer Abschnitt „ath-2su“ vor „3. Nach dem Update“, vier Sätze (keine Migration, nur im Fehlerfall sichtbar, nicht im Browser geprüft, kein GitHub-Lauf).
- `docs/fehlerarchiv.md`: nicht geändert, siehe Why.

Why:
- Alles aus dem Diff (`einheitDatum.ts`, `actions.ts` Zeilen 580/848/1005/1025) und dem Backend-Bericht. Die in ARCHITEKTUR genannten Namen existieren (`git grep`: `ohneAntwort` actionGuard.ts:132, `meldungNachFehler` :312, `is("logged_date", null)` actions.ts:848, `fuer: "haken"` :1025).
- Fehlerarchiv: Der Bericht nennt keinen Vorfall in einer Fassung, die ausgeliefert war; die Fehler (stille Behauptung bei der Freigabe, Haken ohne Datumsregel) waren Befunde vor dem Merge. Kein Vorfall erfunden. Falls der Lead „Behauptung statt Rechnung“ oder „Halb umgestellt“ eintragen will: der Haken fragte die Datumsregel nicht, obwohl `speichereTag` sie fragte.
- Prüfungen: `node scripts/check.mjs migrations` GRUEN (tsc und 1 Testskript); `node scripts/check.mjs belege` GRUEN (tsc und 1 Testskript).

Left for the lead:
- In `docs/aenderungen.md`, ath-2su-Zeile: „**Browser: folgt** (Lead)“ durch das Ergebnis des Browserdurchgangs ersetzen (Warm-up-Haken Normalfall Wochentags- und Einheiten-Plan, Speichern Normalfall).
- Keine Statuswörter („CI grün“, „freigegeben“) geschrieben.

Task summary (draft for the user):
- Drei Reste beim Datum der Einheit sind in Code und Test geschlossen (mit ath-9rw).
- Wochentags-Plan: Das Datum wird nur gesetzt, solange es leer ist. Hat ein zweites Gerät es gesetzt, bleibt dessen Datum, ohne Hinweis.
- Freigabe des Datums ohne Antwort der Datenbank: Die Meldung sagt „Ergebnis unbekannt“ statt etwas zu behaupten.
- Warm-up-Haken fragt jetzt die Datumsregel. Steht die Einheit inzwischen unter einem anderen Datum: „… inzwischen unter dem TT.MM.JJJJ gespeichert. Bitte die Seite neu laden.“ Schreibfehler kommen als Satz mit Zustand.
- Ein Test (Teil J, 554 Prüfungen laut Backend-Bericht) hält am Syntaxbaum fest, dass `speichereTag` nach dem ersten Schreiben nie absagt.
- Sichtbar nur im Fehlerfall. Zu klicken, wenn der Browser durch ist: Athlet am Handy, Warm-up abhaken (Wochentags- und Einheiten-Plan), Training speichern. Betreuer iPad: dasselbe in `/admin/live`.
- Offen: Haken unter heute, dann Speichern unter gestern lässt den Haken unter heute; ath-cx4 bleibt liegen; ath-1wj war schon durch ath-9bs behoben; kein GitHub-Lauf (ath-ruq).
- Keine Migration, keine Zählabfrage.

Questions raised:
- `docs/befunde.md`: Zeilen zu den Dateien des Diffs nicht abgeglichen (Backend-Bericht nennt es als offen, Auftrag an mich schloss die Datei nicht ein, sie ist nicht in meinen Pfaden). Lead entscheidet, ob ein docs-Durchgang sie prüft.

Blocked tool calls: none

## Critical review — ath-2su (mit ath-9rw)
Reviewing: diff `entwicklung...HEAD` at 80581faddaa7c2e708e4aad23ba4b4dbf73a7abb, depth standard (der Plan hat keinen Abschnitt `### Critical`; ich habe den Standard der Rolle genommen und nicht nachgefragt), round 1
Verdict: concerns

Findings:
  - src/components/training/modus/Start.tsx:105-111 (Datei nicht im Diff, die Folge kommt aus dem Diff) — Problem: Im Start-Bildschirm des Trainingsmodus (Athlet) kommt keiner der neuen Sätze von `setWarmupDone` an. Start zeigt bei jedem `ok: false` „Nicht gespeichert – bitte noch einmal tippen.“, außer bei genau `ERGEBNIS_UNBEKANNT` („Ergebnis unbekannt. Bitte prüfen.“). Damit gilt: (1) Der Satz zu Regel 7 („… inzwischen unter dem TT.MM.JJJJ gespeichert. Bitte die Seite neu laden.“), also die einzige sichtbare Änderung, die der Plan ansagt, erscheint dort nicht. Der Athlet tippt nochmal, bekommt dieselbe Absage und kommt nicht weiter: Solange Warm-up-Übungen da sind und kein Satz eingetragen ist, sperrt `vorStart()`/`vorWarmup()` (TrainingDayView.tsx:2197-2202) den Weg ins Training, bis der Haken sitzt. Vor ath-2su ging der Haken durch (unter dem falschen Datum), und erst das Speichern sagte nach Regel 7, was zu tun ist. (2) Das neue „Ergebnis unbekannt. Bitte die Seite neu laden und prüfen. Meldung: …“ bei einem Schreibfehler ohne Antwort wird zu „Nicht gespeichert“, also wird ein unbekannter Ausgang als sicher gemeldet. Das gab es schon vor dem Diff (damals mit `error.message`). Dasselbe gilt für das eigene `.catch(() => ({ ok: false, message: "" }))` in Zeile 105: `aktionsAntwort` lässt `message: ""` als Ergebnis durch (`istErgebnis` prüft nur die Typen), also heißt ein Netzwurf auch „Nicht gespeichert“, obwohl der Kommentar in Zeile 102-104 anderes verspricht · Trigger: Einheiten-Plan, Athlet hat die Einheit im Start offen und noch nichts eingetragen; ein Betreuer (Live) oder ein zweites Gerät speichert sie unter einem anderen Datum (über Mitternacht oder mit `?datum=`); danach tippt der Athlet „Warm-up abschließen“ · Fix: Start zeigt bei einer Absage die Meldung des Servers (wenigstens die Sätze, die mit „Nicht gespeichert:“ oder „Ergebnis unbekannt“ beginnen, und den Satz der Startsperre). Der Wurf-Fallback liefert `undefined`/`null`, damit `aktionsAntwort` daraus `ERGEBNIS_UNBEKANNT` macht. Dazu ein Schritt im Device-Check: Haken im Start nach Regel 7 · Owner: frontend · Class: a — Ein Athlet erreicht es nach dem Merge mit einem Einheiten-Plan auf dem Start-Bildschirm: Der Satz nennt eine falsche Abhilfe und hält den Trainingsbeginn auf, und ein unbekannter Ausgang wird als „Nicht gespeichert“ angezeigt · In diff: no (Ursache im Diff: `setWarmupDone` lehnt jetzt ab; der angesagte Satz kommt in diesem Aufrufer nicht an, Familie „halb umgestellt“)
  - scripts/test-einheit-datum.mjs:2994-2999, 2968-2969 (J3) — Problem: J3 kann grün bleiben, obwohl die Aussage falsch ist. Mit einer Sonde auf einer Kopie gemessen (Evidence): (M1) `okWahr` nimmt das erste `ok: true` des Objekts. Ein späteres gespreiztes `...(datumOk ? {} : { ok: false })` überschreibt es, und J3 bleibt grün. Die echte Erfolgsrückgabe hat schon zwei Spreads nach `ok: true` (`...hinweisWenn(…)`, `...(sitzung ? … : {})`), die Form ist also nah. (M2) Bei einem doppelten Schlüssel (`ok: true, ok: datumOk`) bleibt J3 grün. (M3) Ein Schreiben vor dem Datumsanspruch über `.rpc(…)` bleibt grün (`ersterSchreiberIstAnspruch: true`), weil `rpc` nicht in `SCHREIB_METHODEN` steht. Die Grenze „Helfer unter anderem Namen“ benennt der Testkommentar, `rpc` und Spreads nennt er nicht. Der Bericht schreibt „als Absage zählen auch … ein gespreiztes Objekt“; das gilt nur, wenn kein wörtliches `ok: true` davor steht · Trigger: eine spätere Änderung an der Erfolgsrückgabe oder ein `rpc` vor dem Anspruch · Fix: `okWahr` verlangt genau eine Eigenschaft `ok`, und nach ihr keine `SpreadAssignment` (oder überhaupt keinen Spread, der `ok` tragen könnte). `rpc` kommt in `SCHREIB_METHODEN`. Je eine Gegenprobe für M1 bis M3 · Owner: backend · Class: h — Die Kontrolle könnte stärker sein, heute ist kein Defekt erreichbar · In diff: yes (also nach den Konventionen in dieser Aufgabe zu beheben, Größe S)
  - src/app/training/actions.ts:354-358 (`coreSave`, eingewickelter Fehler) — Problem: Der neue `SchrittFehler` übernimmt `code` nur von einem `SchrittFehler`. Bei einem anderen Wurf (zum Beispiel `TypeError` aus `waehleUebung` mit Freigabe ohne Antwort) steht im Server-Protokoll „datum-offen“ statt des Namens, den `codeVon` sonst schriebe. `satz` wird nicht übernommen. Das ist heute nicht erreichbar, weil keine Quelle in `speichereTag` einen `satz` wirft (`grep "new SchrittFehler("`: nur `Schritte.geloescht` und zuordnung-actions, keiner davon in `speichereTag`) · Trigger: Wurf ohne SchrittFehler nach dem Anspruch und Freigabe ohne Antwort · Fix: als Code `e instanceof SchrittFehler ? e.code : (Name des Wurfs, wie `codeVon`) ?? "datum-offen"`; optional `satz` durchreichen · Owner: backend · Class: h — Es betrifft nur den Protokollcode, Zustand und Meldung an den Nutzer stimmen · In diff: yes

Class closed: n/a

Evidence:
- **Punkt 1, `setWarmupDone`** (actions.ts:942-1060), gegen `pruefeDatumDerEinheit` (einheitDatum.ts:151-210) und alle Aufrufer gelesen:
  - Aufrufer (`grep -rn setWarmupDone src`): `TrainingDayView.tsx:990` (WarmupBlock, mit `targetPlayerId`) und `modus/Start.tsx:105` (ohne). Beide nehmen `logDate` von `buildTrainingDay` (trainingDay.ts:102-107: `datumDerEinheit({ plan, tag, heute, wunsch })`). Gerendert wird das von `training/[dayId]/page.tsx:25` und `admin/live/[dayId]/page.tsx:25`, beide mit `wunschdatum: searchParams.datum`.
  - Wochentags-Plan: Die Seite schickt `dateForDay`, und die Regel verlangt genau das. Nachtragen eines vergangenen Tages: angenommen. Betreuer für einen anderen (auch künftigen) Tag: Die Seite schickt immer das Datum des Tages, `wer: "betreuer"` ohne Startsperre, also angenommen, wie vorher. Seite über Mitternacht offen: `dateForDay` hängt nicht an „heute“, also unverändert.
  - Einheiten-Plan: Die Seite schickt `logged_date`, ein geltendes Wunschdatum (< heute) oder heute. Die Regel nimmt jedes Datum ≤ heute an, solange `logged_date` leer ist oder gleich (keine untere Grenze, `rolling` wird nicht gebraucht und fehlt im Select zu Recht). Über Mitternacht offen: Das Datum der Seite ist gestern, also < heute, angenommen. Abgelehnt wird nur nach Regel 7, und genau dann ist Finding 1 zu sehen.
  - Startsperre: Vorher hieß es `startAb(logDate, heute)` = `logDate > heute` (startseite.ts:234) vor allem anderen. Jetzt gilt sie beim Wochentags-Plan nur für den Athleten, nach dem Datumsvergleich. Beim Einheiten-Plan gilt sie als „kann nicht in der Zukunft liegen“ auch für Betreuer. Das trifft keinen ehrlichen Weg, denn die Seite eines Einheiten-Plans trägt nie ein Datum nach heute.
  - Rolle und Mannschaft: unverändert. `requireUser`, bei `targetPlayerId` `requireManagerWrite` und `pruefePlanZugang`, dann Lesen mit `.eq("training_plans.player_id", playerId)`. Neu kommt der Vergleich `plan.player_id !== playerId` im Code dazu (eine Härtung). `kontoDerSeitePasst` hatte die Aktion vorher nicht und hat sie jetzt nicht; ein Tag eines anderen Kontos endet weiter in „Kein Trainingstag.“.
  - Neu zeichnen: nach Erfolg und nach einem Schreibfehler (`guard` ruft `danach` in beiden Fällen), nach einer Absage nicht (die steht vor `schreibAktion`).
- **Punkt 2, `coreSave`** (actions.ts:299-363) und `lib/actionGuard.ts` gelesen (`ohneAntwort` :132, `SchrittFehler` :149, `meldungNachFehler` :312, `guard` :366):
  - `frei` (kein Fehler) und `steht` (nicht versucht, oder Fehler mit Antwort) sind sicher. Eine Antwort mit Fehler heißt: Das Update ist nicht geschehen.
  - `offen` gilt nur für `ohneAntwort` (Code "", `AuthRetryableFetchError`, Gatewaystatus) oder einen Wurf. Ein Wurf durch `createAdminClient()` selbst, also ohne Anfrage, würde als offen gemeldet. Das ist nicht erreichbar, weil `speichereTag` den Admin-Client schon vor dem Anspruch erzeugt (Zeile 392); hätte das geworfen, wäre `vonHier` false.
  - Unbekanntes als sicher kommt nicht vor: `datum === "offen"` wirft immer `unbekannt: true`, außer bei einer Next-Umleitung. Die fliegt unverändert weiter (`!isNextControlFlow(e)`, danach `throw e`, und `guard` :376 reicht sie durch).
  - Was die späteren Leser lesen: `guard` liest `isNextControlFlow` (bleibt), `codeVon` liest `code` (bleibt bei SchrittFehler, sonst Finding 3), `meldungNachFehler` liest `unbekannt`/`satz`/`message`. Eine Kontoprüfung liest den Fehler nicht: `requireUser` läuft vor `coreSave`, und in `speichereTag` ruft nichts sie.
  - Die Texte der Meldung in J2 (test:2816-2848) habe ich gegen `meldungNachFehler` von Hand nachvollzogen. „Teilweise gespeichert: Übungswahl festhalten. Nicht: …; Datum der Einheit zurücksetzen fehlgeschlagen: Netz weg. Ob dieser Schritt ausgeführt wurde, ist unbekannt. …“ entspricht :331-333.
- **Punkt 3, `datumSichern`** (actions.ts:829-853): Admin-Client, also keine Zeilenrechte. 0 Zeilen heißt deshalb nur „`logged_date` nicht mehr leer“ oder „Tag weg“.
  - Leser von `datumGesichert` (`grep -rn datumGesichert src`): nur `nachtrag.ts:208` `rueckwegNachSpeichern`, und der handelt nur bei `lage.wunschdatumGilt`. Das gibt es beim Wochentags-Plan nie (`wunschdatumAb` :95 gibt dort `null`). Beim Wochentags-Plan folgen aus dem Feld also nur der Text („Training gespeichert.“ statt Hinweis) und `hinweis`.
  - Die benannte Grenze des Backends („Tag gelöscht ⇒ gesichert“) ist nicht neu: Auch das alte, unbedingte Update traf 0 Zeilen ohne Fehler und gab `true`.
- **Punkt 4, J3** (test:2942-3030): Sonde `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-2su-r1/critical/j3-probe.mjs`. Sie schneidet `reihenfolge` wörtlich aus dem Testskript (`new Function`, nicht nachgebaut) und wendet sie auf veränderte Fassungen der echten `actions.ts` an, im Speicher; geschrieben wird nichts. Ausgabe:
  ```
  unveraendert: J3 GRUEN
  M1 ok:false nach ok:true gespreizt: J3 GRUEN (Aussage falsch, Test merkt es nicht) {"ersterSchreiberIstAnspruch":true,"schreibtDavor":[],"absagenDanach":[],"erfolgeDanach":1}
  M2 doppelter Schluessel ok: J3 GRUEN (Aussage falsch, Test merkt es nicht) {…gleich…}
  M3 Schreiben ueber rpc vor dem Anspruch: J3 GRUEN (Aussage falsch, Test merkt es nicht) {…gleich…}
  M4 Kontrolle: Absage nach dem ersten Schreiben: J3 rot {"ersterSchreiberIstAnspruch":true,"schreibtDavor":[],"absagenDanach":["return { ok: false, message: \"x\" };"],"erfolgeDanach":1}
  ```
  M4 zeigt, dass die Sonde die Absage sieht, wenn sie wörtlich dasteht. Rot wurde dort `absagenDanach`.
  - Richtig gelöst ist: Rückgaben in verschachtelten Funktionen (`datumSichern`) werden übersprungen. Ein Bedingungsausdruck `cond ? {ok:true} : …` zählt als Absage (vorsichtig). Fehlt `speichereTag`, gibt es `fehler`, und `check` wird rot. Die Absagen im Anspruch selbst (Anweisung k) sind ausgenommen und hängen an I5.
- **Zahlen des Berichts nachgezählt:** 554 − 471 = 83; 8 J3-Gegenproben (test:3022-3030); 17 `gegenprobeJ` (test:2910-2937); 14 Haken-Wege (6 angenommen, 8 abgelehnt, test:2869-2884); 18 Absage-Prüfungen = 6 Datumsabsagen × 3. Alle stimmen.
- **Gelaufen:**
  - `node scripts/check.mjs einheit-datum` → „GRUEN – tsc und 1 Testskripte (102.5 s)“
  - `node scripts/check.mjs plan-zugang` → „GRUEN – tsc und 2 Testskripte (17.7 s)“
- **Projekt unberührt:** Ich habe nichts im Projekt mutiert. `git status --short --untracked-files=all` gab keine Ausgabe.

Not checked:
- Das Aussehen des Satzes im WarmupBlock (`useActionResult`) und im Start (Finding 1), nur am Quelltext; das ist ein Schritt für device.
- `konto` habe ich nicht laufen lassen (nicht im Brief).
- Den vollen `check.mjs`, `next build` und `next lint` habe ich nicht laufen lassen.
- J1, J2 und J4 habe ich nicht selbst mutiert. Ich habe ihre Gegenproben gelesen und die Zählungen nachgeprüft, die GEGENPROBEN-Ausgabe des Backends aber nicht wiederholt.
- `docs/fehlerarchiv.md` und `docs/befunde.md` habe ich nicht gezielt nachgelesen.
- Ladezeit: keine neue Runde in `setWarmupDone` (dieselbe Abfrage, mehr Spalten); `zaehle.mjs` habe ich nicht laufen lassen.

Blocked tool calls: none

## Critical review — ath-2su (mit ath-9rw)
Reviewing: diff `80581fa..HEAD` at 32e719fa608197873adce13cefc4725b7c47fb82, depth standard (wie Runde 1), round 2
Verdict: pass

Findings:
  - src/components/training/modus/startMeldung.ts:41 (dazu A2 „Kein Trainingstag: fester Satz“ in scripts/test-nachtrag.mjs) — Problem: „Kein Trainingstag.“ wird im Start zu „Nicht gespeichert – bitte noch einmal tippen.“. Der Rat stimmt hier nicht: Der Tag gehört nicht mehr zu diesem Plan oder Athleten, jeder weitere Tipp bekommt dieselbe Absage. Vor ath-2su war es genauso (jede Absage hieß so), der Diff hat es also nicht verschlechtert, hält es aber als Absicht in A2 fest · Trigger: Ein Betreuer ersetzt oder löscht den Plan, während der Athlet den Start offen hat; danach tippt der Athlet „Warm-up abschließen“ · Fix: `"Kein Trainingstag."` in `startMeldung` auf einen eigenen Satz abbilden, etwa „Diese Einheit gibt es nicht mehr. Bitte die Seite neu laden.“, und A2 anpassen · Owner: frontend · Class: h — Das gab es schon vor dem Diff, Zustand und Daten stimmen, nur der Rat im Satz ist schwach; kein geplantes Feature baut darauf auf · In diff: yes (neue Datei, Größe S)

Class closed: yes, für die Kontrolle J3 (Befund 2). M1 bis M3 der Runde-1-Sonde werden jetzt rot. Die Grenzen sind benannt und werden nicht weiter verfolgt: ein schreibender Helfer unter neuem Namen (`SCHREIBER`); `return ({ ok: true })` und `as …` zählen vorsichtig als Absage.

Evidence:
- **Befund 1 (a, Start) — geschlossen.**
  - `Start.tsx:109`: `.catch(() => undefined)` geht durch `aktionsAntwort` und wird zu `ERGEBNIS_UNBEKANNT`. `Start.tsx:117`: `setFehler(startMeldung(r.message))`.
  - Ich habe **jede Meldung von `setWarmupDone`** (actions.ts:949-1067) gegen `startMeldung` gelesen:
    - `requireUser` bei beendeter Sitzung → Antwort `undefined` (ath-qlq) → `ERGEBNIS_UNBEKANNT` → „Ergebnis unbekannt. Bitte prüfen.“ Danach wechselt die Seite zur Anmeldung.
    - „Kein Trainingstag.“ (:956, :999) → fester Satz. Siehe Befund oben.
    - „Ungültiges Datum.“ (:958) → fester Satz. Kein ehrlicher Weg führt dorthin, die Seite schickt immer `YYYY-MM-DD`.
    - „Nicht gespeichert. Trainingstag lesen fehlgeschlagen: <db>“ (:989) → fester Satz. Das ist richtig: Es wurde gelesen und nichts geschrieben, also hilft „noch einmal tippen“.
    - Alle Sätze aus `pruefeDatumDerEinheit` (einheitDatum.ts:159, 162, 198-200, 205, 208) beginnen mit „Nicht gespeichert:“ oder „Diese Einheit startet erst am“ und kommen also **im Wortlaut** an. Regel 7 mit `fuer: "haken"` sagt „… Bitte die Seite neu laden.“
    - `schreibAktion` mit genau einem `s.muss`: mit Antwort „Nicht gespeichert. Warm-up abhaken fehlgeschlagen: <db>.“ (Punkt, nicht Doppelpunkt) → fester Satz, und Datenbanktext erscheint nicht. Ohne Antwort „Ergebnis unbekannt. Bitte die Seite neu laden und prüfen. Meldung: …“ → `ERGEBNIS_UNBEKANNT`. „Teilweise gespeichert“ und `satz` sind nicht erreichbar, weil es nur einen Schritt gibt und kein `geloescht`.
    - `ZUGANG_LESEFEHLER`/„Keine Berechtigung …“ gibt es nur mit `targetPlayerId`, und Start schickt nie eins.
  - **Ergebnis:** `startMeldung` verdeckt keinen Satz, den der Athlet zum Weiterkommen braucht. Die einzige Schwäche ist „Kein Trainingstag.“, und die gab es schon vorher (h).
- **Befund 2 (h, J3) — geschlossen.**
  - Meine Runde-1-Sonde, unverändert gegen HEAD gelaufen (`node …/critical/j3-probe.mjs <worktree>`):
    ```
    unveraendert: J3 GRUEN
    M1 ok:false nach ok:true gespreizt: J3 rot {…"absagenDanach":["return {"],"erfolgeDanach":0}
    M2 doppelter Schluessel ok: J3 rot {…"absagenDanach":["return {"],"erfolgeDanach":0}
    M3 Schreiben ueber rpc vor dem Anspruch: J3 rot {"ersterSchreiberIstAnspruch":false,"schreibtDavor":["await admin.rpc(\"schreibe_etwas\", {});"],…}
    M4 Kontrolle: Absage nach dem ersten Schreiben: J3 rot {…}
    ```
  - Am Quelltext gelesen:
    - `okWahr` verlangt genau ein `ok`. `nameVon` deckt auch `"ok"`, `["ok"]`, die Kurzform und Methoden ab.
    - Nach `ok` sind nur feste Namen oder Spreads erlaubt, die `traegtKeinOk` erfüllen. Ein wörtliches Objekt mit `ok` → Absage. Aufruf oder Variable → Absage.
    - Die Ausnahme für `hinweisWenn` hängt an Import und fehlender Überschattung. Dazu kommt ein Check an der echten Funktion: `Object.keys(hinweisWenn(true/false))`.
  - Gezählt: +9 = 6 J3-Gegenproben + 1 `hinweisWenn` + 1 J2-Prüfung + 1 J2-Gegenprobe. Das stimmt mit 554 → 563 im Backend-Bericht.
- **Befund 3 (h, coreSave) — geschlossen. Dazu die Frage zum `name`, der `undefined` sein kann.**
  - `actions.ts:362-364`: SchrittFehler wie vorher, sonst `Object.assign(new Error(text), { name: e?.name })`. Mit Node an sieben Würfen gemessen:
    ```
    TypeError        → name "TypeError", codeVon "TypeError", String "TypeError: t"
    "s" / null / undefined / {digest:"x"} → eigenes name undefined, codeVon "unbekannt", String "Error: t"
    {name:42}        → codeVon "unbekannt"; {name:"Postgrest Error"} → "unbekannt" (Leerzeichen)
    ```
  - In jedem Fall schreibt `codeVon` dasselbe, was es am ungewickelten Wurf geschrieben hätte. Bei String, `null` und `undefined` ist `name` auch dort `undefined`, also „unbekannt“.
  - Ein eigenes `name: undefined` überdeckt zwar das „Error“ des Prototyps, aber kein Leser stolpert darüber:
    - `guard` liest nur `codeVon`.
    - `meldungNachFehler` liest `instanceof SchrittFehler` (→ unbekannt) und `messageOf` (→ `message`, `instanceof Error` ist true).
    - `Error.prototype.toString` fällt auf „Error“ zurück.
    - `digest` geht verloren, aber `isNextControlFlow(e)` ist vorher schon ausgeschlossen.
  - Die Meldung an den Nutzer ist dieselbe wie vor der Korrektur: Bei einem Fehler, der kein `SchrittFehler` ist, gilt `unbekannt = true` (actionGuard.ts:321).
- **Aufrufer von `useActionResult` ohne die Option** (23 Dateien, `grep -rlE "useActionResult\(" src`, ohne den Hook selbst; `ohneNeulesenBeiAbsage` steht nur in TrainingDayView.tsx:985, `grep -rn` über `src`):
  - Ohne Option gilt `ohneNeulesenBeiAbsage = false`. `liestNeu` gibt bei `standNeuLesen === true` (das ist die einzige Stelle, an der es gerufen wird) wegen `if (!o.ohneNeulesenBeiAbsage) return true` immer `true` zurück. Also: `zaehleFehler()` und `router.refresh()` genau wie vorher.
  - Der `catch`-Zweig ist unverändert.
  - Die neue Abhängigkeit in `useCallback` ist ein fester Boolean je Aufrufer und erzeugt kein neues `run` pro Zeichnen.
  - Am Text und an Mutanten belegt: A3 „Standard liest bei einer klaren Absage neu“, W14 „Option im Standard an“ und „liest nach einer Absage nie neu“. Ich habe den Code gelesen und die Gegenproben nicht wiederholt (sie liefen im grünen `check.mjs nachtrag`).
- **Absage ohne Neulesen beim Betreuer (WarmupBlock):**
  - `melde` wird ohne `feld` gerufen, also tut `zaehleFehler` nichts. Der WarmupBlock hat keine `StandInput`/`StandSelect`. Die Feldzähler anderer Bausteine hängen an deren eigenen Hooks und werden nicht berührt.
  - Haken: `setDone(!next)` setzt ihn auf den Stand vor dem Tipp zurück. Weil `initialDone` sich ohne Neulesen nicht ändert, greift `useFolgtProp` nicht ein. Bei einer klaren Absage wurde nichts geschrieben, also zeigt der Haken den Stand unter dem Datum der Seite richtig.
  - Bei Regel 7 bleibt die Seite veraltet (Kopfzeile 30.12., Haken unter dem alten Datum). Sie war das aber schon vor dem Tipp, und der Satz sagt „Bitte die Seite neu laden“. Neu ist nur: Nach „×“ steht kein Hinweis mehr da. Das nächste Speichern bekommt dann die Absage nach Regel 7 für Eingaben. Ich führe das nicht als Befund.
  - Ein Schreibfehler mit Antwort ruft `danach` (`revalidatePath`) auf dem Server. Die Seite zeichnet also trotz der Option neu, mit demselben `key` und dem stehen bleibenden Satz.
- **Gelaufen, nacheinander:**
  - `node scripts/check.mjs einheit-datum` → „GRUEN – tsc und 1 Testskripte (14.1 s)“
  - `node scripts/check.mjs nachtrag` → „GRUEN – tsc und 2 Testskripte (10.6 s)“
  - `node scripts/check.mjs aktions-antwort` → „GRUEN – tsc und 1 Testskripte (3.2 s)“
- **Projekt unberührt:** Nichts mutiert, nichts geschrieben außer diesem Bericht im Scratch. `git status --short --untracked-files=all` gab keine Ausgabe.

Not checked:
- Der Doku-Teil des Diffs (ARCHITEKTUR.md, docs/aenderungen.md, fehlerarchiv.md, grosses-update.md): nicht in der Liste.
- Die Mutanten von Frontend (A2, A3, W13-W15) und Backend (J2, J3) habe ich nicht einzeln wiederholt. Ich habe ihren Text gelesen, und sie liefen im grünen `check.mjs`. Die J3-Kontrolle habe ich mit meiner eigenen Sonde nachgeprüft.
- Aussehen und Zeitverhalten im Browser (Satz bleibt im WarmupBlock stehen, Satz im Start nach Regel 7) gehören zu device. Der Device-Schritt, den das Frontend vorschlägt, sollte bleiben.
- Der Grenzfall Mitternacht und Schreibfehler mit Antwort im WarmupBlock: Das Neuzeichnen auf dem Server könnte den `key` wechseln und den Satz wegnehmen. Das habe ich nur am Quelltext überlegt, nicht gemessen, und es gab das schon vor dem Diff.
- `next build`, `next lint` und der volle `check.mjs` laufen laut Brief anderswo.

Blocked tool calls: none. Ein erster Aufruf der Sonde ohne Pfadargument endete mit einem eigenen Fehler (`createRequire` mit `undefined`). Abgewiesen hat ihn nichts. Ich habe ihn mit dem Worktree-Pfad als Argument wiederholt.

## Nachtrag 30.12.2026: Gate B

HG hat den Merge am 30.12.2026 freigegeben („Ja“), samt der genannten Zusätze. Gemergt nach `entwicklung` als a7ac00d; Endstand a7ac00d hat denselben Baum wie die gemeinsame Probe (evidence/sprint-2912/probe-zusammen.md).
