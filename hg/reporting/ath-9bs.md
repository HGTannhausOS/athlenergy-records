# Report — ath-9bs

Plan: `hg/implementation_plan/ath-9bs.md` · Branch `task/ath-9bs-training-von-gestern` ab 931d15c

## Protocol

### Dispatched

- 28.12.2026 backend 1 (Regeln und Datum)
- 28.12.2026 frontend 1 (Hinweis und Wechsel)
- 28.12.2026 critical 1 (standard)

### Cross-agent adjustments

### Specialist reports

## Backend report — ath-9bs

Did:
- `src/lib/training/einheitDatum.ts`
  - `PlanDerEinheit` hat jetzt `rolling?: boolean | null`.
  - Neu `wunschdatumAb({plan, tag}): string | null` gibt das früheste Datum zurück, das der Server als Wunschdatum annimmt. `null`, wenn der Plan kein Einheiten-Plan ist, die Einheit schon ein `logged_date` hat oder `start_date` kein Kalenderdatum ist. Bei einem nicht fortlaufenden Plan ist es `start_date`. Bei einem fortlaufenden Plan ist es der spätere Wert von zwei: dem Montag der Planwoche der Einheit (`dateForDay(mondayOfWeek(start), week, 1)`, also die Umkehrung von `weeksSinceStart`) und `start_date` (F10).
  - Neu `wunschdatumGilt({plan, tag, heute, wunsch: unknown})`: Das Wunschdatum gilt, wenn alle Bedingungen erfüllt sind: `ab !== null`, ein echtes Kalenderdatum, `< heute`, `>= ab` und `innerhalbDerFrist`.
  - `datumDerEinheit` nimmt wahlweise `wunsch?: unknown`. Beim Einheiten-Plan gilt dann `logged_date ?? (wunschdatumGilt ? wunsch : heute)`. Der Wochentags-Plan bleibt bei `dateForDay`, der Wunsch wird nicht gelesen.
  - Regel 7 (F1) in `pruefeDatumDerEinheit`, Zweig Einheiten-Plan, nach der Zukunftsprüfung: Ist `logged_date` gesetzt und weicht davon ab, kommt die Absage „Nicht gespeichert: Diese Einheit ist inzwischen unter dem TT.MM.JJJJ gespeichert. Deine Eingaben stehen noch hier.“
  - `heuteTrainierbar` ist unverändert.
- `src/lib/training/entwuerfe.ts`
  - Neu `entwurfTeile(schluessel)` liest den Schlüssel als `{wer, tag, datum}` (eine einzige Lesart). `entwurfDatum` ruft jetzt diese Funktion.
  - Neu `innerhalbDerFrist(datum, heute)` = `daysBetween < FRIST_TAGE` (7). Es ist **die eine Grenze** für das Aufräumen, für das Angebot und für das Wunschdatum (F6). `aufraeumen` ruft sie, ohne Verhaltensänderung.
  - `sitzungsAbweichungen` (Dauer und Anstrengung) ist aus `abweichungen` herausgelöst, ohne Verhaltensänderung.
  - Neu `AngebotsTag`, `FruehererEntwurf` und `fruehererEntwurf(...)` (Regeln 1–6 und 8; F2, F4, F5, F6, F11). Details stehen unter „Interface“.
- `src/lib/trainingDay.ts`
  - `buildTrainingDay(supabase, dayId, opts: { wunschdatum?: unknown } = {})`. Ohne `opts` ist das Verhalten wie bisher.
  - Die Tagesabfrage holt `rolling` mit. `logDate` kommt aus `datumDerEinheit` mit dem Wunsch, also folgt jede Abfrage am Datum dem Wunsch (Sätze `eq`, Rückblick `lt`, Notizen, Sitzung, Warm-up).
  - Neue Felder `wunschdatumAb`, `wunschdatumGilt` und `vorwoche`.
  - Die Vorwochen-Abfrage (`training_days` mit `training_exercises(id)`, `.limit(2)`) läuft als 7. Element im vorhandenen `Promise.all` der Phase A. Sie läuft nur, wenn alle Bedingungen erfüllt sind: fortlaufender Plan, die Einheit kann ein Wunschdatum annehmen, die Seite steht nicht selbst unter einem Wunschdatum, Woche > 1.
- `src/app/training/actions.ts`
  - `SaveResult.datumGesichert?: boolean` (F8). `coreSave` gibt `datumGesichert: datumOk` zurück.
  - Regel 7 wirkt über den vorhandenen Aufruf von `pruefeDatumDerEinheit` vor dem ersten Schreiben (Athlet und Betreuer).
- `scripts/test-entwuerfe.mjs`
  - Neuer Abschnitt 6, „Frist und Angebot“, mit allen Gegenproben aus F11 sowie den Fällen für Vorwoche, Gleichstand und Reihenfolge.
  - Das Testmodul lässt sich über die Umgebungsvariable `ENTWUERFE_MODUL` austauschen.
- `scripts/test-einheit-datum.mjs`
  - Mechanisch: `datumGesichert: true` in den 16 vorhandenen Erwartungen an `coreSave`, dazu `training_exercises(id)` im Fake `lebend`.
  - Neuer Teil I:
    - I1: die reinen Regeln, dazu 252 Fälle Rasterabgleich gegen `weeksSinceStart`.
    - I2: Charakterisierung gegen die wörtliche Fassung vor ath-9bs (931d15c).
    - I3: `buildTrainingDay` mit Wunsch, Vorwoche und Rundenzähler.
    - I4: `coreSave` mit Regel 7, `datumGesichert: false` und freigegebenen Beginnen.

Why:
- **Eine Grenze, zweimal benutzt.** Angebot und Server müssen dieselbe untere Grenze haben. Sonst öffnet „Weitermachen“ wieder heute mit demselben Hinweis (F4, eine Schleife). Deshalb liefert die Seite `wunschdatumAb` als Datum und nicht als Boolean, und `fruehererEntwurf` vergleicht dagegen. Die Frist ist `innerhalbDerFrist` an allen drei Stellen.
- **`heuteTrainierbar` beantwortet eine andere Frage** und bleibt unverändert. Die Meldung begonnener Übungen (ath-pz7.20) fragt sie ohne Wunsch. Bei einer ungesicherten Einheit ist die Antwort `true`, also meldet auch eine Seite unter gestrigem Datum weiter. Speichern gibt frei (I4 prüft das Löschen in `training_starts`). Verwerfen nimmt über den vorhandenen Weg zurück, der nicht vom Datum abhängt. Regel 7 kann `heuteTrainierbar` nicht treffen: Dort ist `logDate` = `logged_date` oder heute, bei ungesicherter Einheit ohnehin. I2 belegt das über 720 Fälle.
- **Vorwoche über `weekday` (= Nummer der Einheit, `types.ts`).** Fortlaufende Pläne legen jede Woche neue Tage mit neuen Kennungen an (`ensureRollingWeeks`). Ein Entwurf von gestern (Sonntag) liegt deshalb am Montag unter der Kennung der Vorwoche (Regel 8, F2).
  - Zwei Treffer (Altbestand) → `null`. Wir raten nicht, welcher gemeint ist.
  - Ein Lesefehler → `null` heißt „kein Angebot“, nie ein Bildschirm mit falschem Inhalt. Grenze: Der Fehler wird nicht gemeldet.
- **Unauswertbare und unlesbare Entwürfe** bekommen kein Angebot. Sie bleiben liegen und zählen beim Abmelden mit.

Interface (für frontend):
- **Adresse:** `/training/<dayId>?datum=YYYY-MM-DD`, ebenso `/admin/live/<dayId>?datum=YYYY-MM-DD`. Die Seite reicht den Rohwert ungeprüft weiter: `buildTrainingDay(supabase, params.dayId, { wunschdatum: searchParams.datum })`. Typ `unknown`: Eine Liste (`?datum=a&datum=b`), eine Zahl oder Unsinn sind erlaubt und ergeben „heute“, ohne Fehler und ohne leeren Bildschirm. Fehlt der Parameter, ist alles wie bisher.
- **`TrainingDayData`, neue Felder:**
  - `logDate: string` (vorhanden): das Datum, unter dem die Seite steht. Unter einem gültigen Wunsch ist es das Wunschdatum, sonst wie bisher. Der `key` der Ansicht soll Tag **und** `logDate` enthalten (F7).
  - `wunschdatumAb: string | null`: das früheste Datum, das der Server für diese Einheit als Wunsch annimmt. `null`: Es gibt keins (Wochentags-Plan oder Einheit schon gesichert). Dann gibt es keinen Hinweis und kein Angebot.
  - `wunschdatumGilt: boolean`: `true`, wenn die Seite wirklich unter dem Wunschdatum steht (altes Training, Regel 1: deutlich zeigen, Tipp zu heute). `false`: Sie steht unter heute oder dem gesicherten Datum, auch wenn ein ungültiger Wunsch in der Adresse stand.
  - `vorwoche: { dayId: string; uebungen: string[]; wunschdatumAb: string } | null`: die gleich nummerierte, noch ungesicherte Einheit der Vorwoche bei fortlaufenden Plänen, mit **allen** ihren Übungskennungen. `null` bedeutet: kein fortlaufender Plan, Woche 1, Einheit gesichert, Seite unter Wunschdatum, Vorwoche gesichert, nicht eindeutig oder Lesefehler.
- **`fruehererEntwurf({ eintraege, wer, datumDerSeite, heute, tage }): FruehererEntwurf | null`** aus `@/lib/training/entwuerfe`:
  - `eintraege: SpeicherEintrag[]`: alle `localStorage`-Schlüssel mit Text, wie beim Aufräumen.
  - `wer`: `self` oder die Athleten-Kennung, **wie im Schlüssel dieser Seite**.
  - `datumDerSeite` = `data.logDate`; `heute` = `heuteBerlin()` des Servers (die Seite reicht den Wert durch, nicht die Geräteuhr).
  - `tage` = `[{ dayId, uebungen: alle training_exercise_id des Tages inkl. Warm-up, wunschdatumAb: data.wunschdatumAb }]`, gefolgt von `data.vorwoche`, falls es sie gibt.
  - Ergebnis `{ schluessel, dayId, datum, entfernteUebungen }`. „Weitermachen“ führt mit `router.replace` auf `/training/<dayId>?datum=<datum>` (F3). `entfernteUebungen > 0` → der Hinweis sagt, dass Eingaben an n entfernten Übungen nicht zurückkommen (Regel 6). `null` → kein Hinweis.
  - Es gibt nur ein Angebot, wenn die Seite unter heute steht und ihr eigener Entwurf keine echte Eingabe trägt (Regel 4).
- **`SaveResult.datumGesichert?: boolean`:**
  - `true`: Das Datum der Einheit ist gesichert, der Weg zurück auf die Einheit ohne Wunschdatum ist frei (Frontend 3).
  - `false`: Gespeichert, aber das Datum ist nicht gesichert (Meldung „Training gespeichert; Datum der Einheit nicht gesichert.“, `hinweis: true`). Nicht zurückführen.
  - Fehlt das Feld (`ok: false` oder ein älterer Server): unbekannt, wie `false` behandeln.
- **Regel 7:** `{ ok: false, message: "Nicht gespeichert: Diese Einheit ist inzwischen unter dem TT.MM.JJJJ gespeichert. Deine Eingaben stehen noch hier." }`. Es wird nichts geschrieben. Die Eingaben bleiben im Formular und im Entwurf, wie bei jeder `ok: false`-Antwort.
- **Mechanische Zeilen in Seiten:** keine nötig. `tsc` ist ohne sie grün, weil der Parameter optional ist. Die beiden Seiten brauchen das Lesen von `searchParams` (Frontend 1). Das schreibt frontend.

Aufrufer (Grep, vollständig):
- `datumDerEinheit`:
  - `lib/trainingDay.ts` übergibt **jetzt mit Wunsch**, laut Plan Punkt 4.
  - `pruefeDatumDerEinheit` intern, im Wochentags-Zweig, ohne Wunsch.
  - `heuteTrainierbar` übergibt ohne Wunsch.
  - Ohne Wunsch ist das Ergebnis gleich wie vor ath-9bs (I2, 720 Fälle, 0 Abweichungen).
- `pruefeDatumDerEinheit`:
  - `app/training/actions.ts` `coreSave` hat Regel 7 bekommen, laut Plan Punkt 3.
  - `heuteTrainierbar`: unverändert (I2: 0 Abweichungen).
  - Sonst weicht die Funktion gegen die alte Fassung **nur** in Regel-7-Fällen ab (I2: `andere: 0`).
- `heuteTrainierbar`: `lib/training/beginn.ts` `meldbareUebungen`, unverändert.
- `buildTrainingDay`:
  - `app/training/[dayId]/page.tsx:20` und `app/admin/live/[dayId]/page.tsx:21`: ohne den dritten Parameter wie bisher.
  - Die Tests `test-einheit-datum.mjs` und `test-beginn.mjs` sind grün.
- Wochentags-Pläne unverändert, und das ist belegt:
  - I1 „Wochentags-Plan übergeht den Wunsch“.
  - I3 „Wochentags-Plan, Wunsch gestern“ und „vor 3 Tagen“: Ergebnis **und** Abfrageprotokoll zeichengleich wie ohne Wunsch.
  - I2 über das Raster mit Wochentags-Plänen.
  - Mutante D7 macht diese Prüfungen rot.

Vorschlag ARCHITEKTUR.md (docs-Durchgang):
- Zeile 84 ergänzen: `wunschdatumAb`/`wunschdatumGilt` (das Wunschdatum der Seite, ath-9bs: Einheiten-Plan, ungesichert, Kalenderdatum vor heute, `innerhalbDerFrist`, nicht vor Planbeginn bzw. dem Montag der Planwoche bei fortlaufenden Plänen) und Regel 7 in `pruefeDatumDerEinheit`.
- Den Halbsatz „ath-9bs soll sie übernehmen“ streichen: `heuteTrainierbar` bleibt die eine Antwort, ath-9bs ändert sie nicht.
- Zeile 80 ergänzen: `entwurfTeile`, `innerhalbDerFrist` (**die eine** 7-Tage-Grenze für Aufräumen, Angebot und Wunschdatum), `fruehererEntwurf` (Angebot früherer Entwürfe; Regeln 1–6 und 8 im Kopf) und `sitzungsAbweichungen`.

Evidence:
- `npx tsc --noEmit`: sauber, nach den Änderungen in `lib` und `actions`.
- `node scripts/test-einheit-datum.mjs`: `einheit-datum: 436 Prüfungen bestanden (TZ=System).` Mit `TZ=UTC`: `436 Prüfungen bestanden (TZ=UTC).` Vor Teil I waren es 346. Die 346 vorhandenen Prüfungen blieben nach der mechanischen Anpassung (nur `datumGesichert: true`) grün, Regel 7 bricht also keinen vorhandenen Fall. Die Zeilen „Server-Action fehlgeschlagen: saveDayLogs …“ gehören zu vorhandenen, gewollten Fehlerfällen.
- `node scripts/test-entwuerfe.mjs`: `GRUEN test-entwuerfe: 160/160 (TZ=System)`, ebenso unter `TZ=UTC`.
- `node scripts/check.mjs -q` (einmal, am Ende): `GRUEN – tsc und 138 Testskripte (412.7 s)`.
- **Ladezeit** (`scripts/ladezeit/zaehle.mjs`, `analysiereSeite`, über den Treiber `zaehle-seiten.mjs` im Scratch, beide Male derselbe Werkzeugstand):

  | Seite | vorher | nachher |
  |---|---|---|
  | `training/[dayId]` | runden 2, abfragen 17, ohneRiegel 7 | runden 2, abfragen 18, ohneRiegel 7 |
  | `admin/live/[dayId]` | runden 4, abfragen 23, ohneRiegel 9 | runden 4, abfragen 24, ohneRiegel 9 |

  Die eine Abfrage mehr ist die Vorwoche (`trainingDay.ts:173`, mit Riegel). Laufzeitbeleg I3: Sie läuft in derselben Runde wie die `profiles`-Abfrage, und die Rundenzahl ist dieselbe wie ohne fortlaufenden Plan. Die Zählung liest Quelltext: Die Abfrage zählt mit, auch wenn sie zur Laufzeit nicht läuft.
- **Mutanten:** `mutanten.mjs` und `mutanten.json` (Vorhersagen vorher aufgeschrieben) im Scratch.
  - Lauf auf einer Kopie (`kopie/`; `src` und `scripts` kopiert, `node_modules` verlinkt). Je Mutante gibt es eine Ersetzung mit genau einem Treffer, nur T2 hat zwei. Danach läuft das Testskript, die vorhergesagten FAIL-Zeilen werden gesucht, und die Datei wird wiederhergestellt und verglichen. Der Worktree wurde nur gelesen.
  - Ausgabe: `mutanten-lauf.txt`. Schluss: `27 Mutanten, 0 anders als vorhergesagt`. Grundlauf heil: beide exit 0, FAIL 0.

  | ID | Mutation | rot wird (Auszug) |
  |---|---|---|
  | E1 | Frist `<=` | „Frist: 7 Tage zurueck: nicht“, „Angebot: 7 Tage zurueck: keins (F6, Frist)“, „Gegenprobe: Datum genau 7 Tage zurueck: weg“ |
  | E1b | dieselbe, gesehen in einheit-datum | „I1 Wunsch 7 Tage zurück: heute (Frist, F6)“, „I3 Wunsch 7 Tage zurück: …“ |
  | E2 | `wer` nicht verglichen | beide Richtungen Betreuer/Athlet |
  | E3 | Tag per `startsWith` | „d1x“, „d gegen d1“ |
  | E4 | Eingabe an entfernter Übung trägt | „Eingabe nur an entfernter Uebung: keins (F5)“ |
  | E5 | ohne Regel 4 | „Entwurf der Seite traegt echte Eingabe: keins (Regel 4)“ |
  | E6 | ohne „Wunschdatum möglich“ der Seite | „Vorwoche: Einheit der neuen Woche schon gesichert: keins (Regel 1, 5)“ |
  | E7 | ältester statt jüngster | „zwei alte: der juengste“ (beide Reihenfolgen) |
  | E8 | ohne untere Grenze je Tag | „vor dem fruehesten Wunschdatum des Tages: keins“, „Vorwoche: Entwurf der neuen Einheit vor ihrem Montag: keins“ |
  | E9 | Seite unter früherem Datum bietet an | „Seite steht selbst unter einem frueheren Datum: keins“ |
  | E10 | entfernte als Angaben gezählt | „… zwei Saetze an entfernter c …: 2 entfernte“ |
  | E11 | Gleichstand: späterer Eintrag gewinnt | „Gleichstand: auch in der anderen Reihenfolge im Speicher“ |
  | E12 | ohne Prüfung `wunschdatumAb` des Tages | „Vorwoche gesichert (wunschdatumAb null): keins (Regel 5)“ |
  | D1 | ohne Regel 7 | „I1 Regel 7 …“, „I2 … nur in Regel 7“, „I4 Regel 7: nichts geschrieben“ (Athlet und Betreuer) |
  | D2 | Wunsch auch ≥ heute | „I1 Wunsch morgen: heute“, „I3 Wunsch morgen/heute …“ |
  | D3 | ohne Frist | „I1/I3 Wunsch 7 Tage zurück …“ |
  | D4 | ohne untere Grenze | „I1 Wunsch vor Planbeginn“, „I1 fortlaufend, Woche 4 …“ |
  | D5 | fortlaufend ohne Wochengrenze | „I1 fortlaufend, Woche 4“, „Montag der Planwoche (252 Fälle)“, „I3 Vorwoche …“ |
  | D6 | `wunschdatumAb` auch gesichert | „I1 wunschdatumAb: gesichert null“, „I3 Einheit gesichert …“ |
  | D7 | Wochentags-Plan nimmt den Wunsch | „I1 Wochentags-Plan übergeht den Wunsch“, „I3 Wochentags-Plan, Wunsch vor 3 Tagen: Ergebnis/Abfragen wie ohne“ |
  | T1 | Wunsch nicht durchgereicht | „I3 … logDate gestern“, Sätze, Notiz, Sitzung, Warm-up, „jede Abfrage am Datum fragt gestern“ |
  | T2 | Vorwoche in eigener Runde | „I3 Vorwoche: … in derselben Runde …“, „gleich viele Runden …“ |
  | T3 | Vorwoche auch gesichert | „I3 Vorwoche schon gesichert: keine (Regel 5)“ |
  | T4 | zwei Treffer → erster | „I3 zwei passende Vorwochen-Einheiten: keine“ |
  | T5 | Vorwoche auch unter Wunsch gefragt | „I3 Seite unter Wunschdatum (r2) …“ |
  | T6 | Vorwoche ohne Nummer der Einheit | „I3 Vorwoche: Einheit I der Woche 2 …“ |
  | A1 | `datumGesichert` immer true | „I4 Datum nicht gesichert: ok, datumGesichert false, Hinweis“ |

  Der erste Lauf zeigte bei 4 Mutanten (E4, E6, E8, D7) eine meiner Vorhersagen als falsch: Jeweils eine benannte Prüfung blieb grün.
  - Bei E4 und E8 prüften die zwei betroffenen Fälle in `test-entwuerfe` nicht, was ihr Name sagt. Der Vorwochen-Fall „vor dem Montag“ war in Wahrheit eine Frist-Probe: Der Montag der Vorwoche liegt immer ≥ 7 Tage vor jedem Tag der Folgewoche, also bindet dort nur die Frist. Ich habe beide umbenannt bzw. ersetzt und den echten Fall ergänzt („Entwurf der neuen Einheit vor ihrem Montag“, „Vorwoche gesichert“), dazu Mutante E12.
  - Bei E6 und D7 waren die Vorhersagen zu weit: Der Fall mit `wunschdatumAb: null` ohne Vorwoche wird schon vom Eigenschlüssel abgefangen. „Wochentags-Plan, Wunsch gestern“ fällt mit dem Plandatum zusammen, wenn `w1` gestern liegt.
  - Danach liefen alle 27 wie vorhergesagt.
- Nicht gelaufen: `next build` (laut Brief nicht erlaubt), Browser bzw. device, lokale oder echte Datenbank, `angriffe.mjs`. Die Verdrahtung in `TrainingDayView` (Hinweis, `key`, `router.replace`) ist frontend und durch nichts hier belegt.

Grenzen und Befund-Vorschläge (für den Lead):
- **F10-Rest, Klasse h:** Das Speichern hat beim Einheiten-Plan weiter keine untere Datumsgrenze. `pruefeDatumDerEinheit` lehnt nur Zukunft und Regel 7 ab. Ein Athlet kann über die Schnittstelle eine ungesicherte Einheit unter einem beliebigen früheren Datum speichern, wie vor ath-9bs. Der Plan beschränkt die Grenze auf `datumDerEinheit`. Begründung h: Keine Oberfläche erreicht das, und es betrifft nur eigene Daten. Größe S, falls dieselbe `wunschdatumGilt`-Grenze (ohne „< heute“) in `pruefeDatumDerEinheit` soll. Dann ist sie aber auch beim Betreuer zu prüfen.
- **Abhängigkeitsrichtung:** `lib/training/einheitDatum` importiert jetzt `lib/training/entwuerfe` (wegen `innerhalbDerFrist`), und das importiert `components/training/slotStand`. Das verlängert die schon benannte falsche Richtung (ARCHITEKTUR Zeile 81). Klasse h.
- **Nicht fortlaufende mehrwöchige Einheiten-Pläne** behalten Tageskennungen über die Wochen. Dort braucht es keine Vorwoche, und es gibt keine.
- **Ein Lesefehler der Vorwochen-Abfrage** ergibt still „kein Angebot“. Der Entwurf bleibt liegen (Aufräumen nach 7 Tagen), es gehen keine Daten verloren.

Questions raised: keine an den Lead. Ein Datenschutz-Hinweis gehört aber hierher: Teil I und alle Fixtures sind synthetisch, ohne echte Werte. Durch ath-9bs gelangen keine Gesundheitswerte in eine Adresse: Die Adresse trägt nur ein Datum.

Blockers: keine.

Blocked tool calls: keine. Hinweis: Für Ersetzungen in eigenen Dateien habe ich `python3 - <<'PY'` als Heredoc benutzt (test-Skripte, `trainingDay.ts`, `mutanten.json`). Kein Wächter hat abgelehnt.

Scratch-Artefakte (`/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-9bs/backend/`): `backend-1.md` (dieser Bericht), `mutanten.mjs`, `mutanten.json`, `mutanten-lauf.txt`, `zaehle-seiten.mjs`, `kopie/` (Kopie für die Mutanten; `node_modules` dort ist ein Symlink). Im Worktree liegt nichts außer den sechs geänderten Dateien (`git status`: `scripts/test-einheit-datum.mjs`, `scripts/test-entwuerfe.mjs`, `src/app/training/actions.ts`, `src/lib/training/einheitDatum.ts`, `src/lib/training/entwuerfe.ts`, `src/lib/trainingDay.ts`). Es ist nichts committet.


## Frontend report — ath-9bs

Did:
- **Seiten** (`src/app/training/[dayId]/page.tsx`, `src/app/admin/live/[dayId]/page.tsx`)
  - Lesen `searchParams.datum` und reichen es roh an `buildTrainingDay(supabase, params.dayId, { wunschdatum: searchParams.datum })`. Der Server prüft, Unsinn ergibt „heute“.
  - `TrainingDayView` bekommt `key={ansichtSchluessel(params.dayId, data.logDate)}` (Tag **und** Datum, F7) und die neue Prop `datumLage` (`heute` aus `heuteBerlin()` des Servers, `wunschdatumAb`, `wunschdatumGilt`, `vorwoche`, `basisPfad`, `von`).
  - Keine neue Abfrage, kein `await` mehr: Die Seiten rechnen dieselben Runden wie vorher (Zählung des Backends: 2 bzw. 4).
- **Neu `src/components/training/nachtrag.ts`** (rein, ohne React; hier steht, was sich ohne Browser prüfen lässt)
  - `ansichtSchluessel`, `kennungAusAdresse`, `angebotFuerSeite` (fragt die eine Regel `fruehererEntwurf` mit `wer = targetPlayerId ?? "self"`, den Übungen des Tages samt Warm-up, `heute` vom Server und der Vorwoche), `gleichesAngebot`, `angebotTexte`, `nachtragTitel`, `verwerfenFrage`, `nachtragAdresse`, `zuHeuteAdresse`, `rueckwegNachVerwerfen`, `rueckwegNachSpeichern`, `zeigeAngebot`.
  - Keine zweite Regel: Ob etwas angeboten wird, entscheidet allein `lib/training/entwuerfe`.
- **Neu `src/components/training/NachtragHinweise.tsx`** (nur Bild)
  - `FruehererEntwurfHinweis`: „Nicht gespeichertes Training vom 27.12.“, darunter bei Bedarf „Eingaben zu 1 inzwischen entfernten Übung kommen nicht zurück.“ (Mehrzahl: „… zu 2 … Übungen …“), Tasten „Weitermachen“ und „Verwerfen“. „Verwerfen“ fragt erst nach (siehe Questions raised).
  - `NachtragZeile`: „Training vom 27.12. nachtragen“ mit „Zu heute“.
  - Vorhandene Bausteine: im Trainingsmodus `relief-karte` und `relief` (wie die Übersicht), in der Erfassung des Betreuers `btn-secondary` und die Karte der Pausenzeile. Keine neue Farbe, keine neue Schriftgröße (`text-stufe-12/15`, `text-sm/xs`), kein Blatt, keine Bewegung. Jede Taste `min-h-[44px]`.
- **`TrainingDayView.tsx`**
  - Der Hinweis liest den Speicher nur im Browser: Zustand `angebot` beginnt `null`, ein Effekt füllt ihn über `alleEintraege()` aus `./speicher` (kein `localStorage` in der Ansicht, R5 bleibt grün). Server und erstes Zeichnen sind gleich.
  - Zwei Orte: im Trainingsmodus oben im Start (neue Prop `hinweis` an `modus/Start`, auch vor „Los geht’s“ sichtbar), in der Betreuer-Erfassung oben in der Spalte. Er verschwindet, sobald auf der Seite etwas eingetragen ist (`hatEingabe`: getippt, wiederhergestellt oder Sätze vorhanden), Regel 4/1.
  - Die Zeile „nachtragen“ steht, solange `wunschdatumGilt`, im Trainingsmodus unter dem Kopf in **jeder** Ansicht (Start, Satz, Abschluss, Übersicht), in der Erfassung oben.
  - „Weitermachen“ / „Zu heute“ / nach Verwerfen / nach Speichern wechseln alle mit `router.replace` in `startTransition` (nie `push`, F3); die Tasten ruhen, solange der Wechsel läuft.
    - **Weitermachen**: `/training/<dayId>?datum=<Datum>` (oder `/admin/live/…`); gehört der Entwurf zur Vorwoche, hängt `&von=<Einheit der neuen Woche>` an.
    - **Zu heute**: auf die Einheit ohne Wunschdatum, bei der Vorwoche auf die Einheit, von der man kam (`von`). Der alte Entwurf bleibt liegen.
    - **Verwerfen unter altem Datum** (vorhandenes „Verwerfen“ der Wiederherstellung): löscht wie bisher nur den Entwurf dieser Seite, danach zu heute. Währenddessen schreibt der Entwurf-Effekt nichts mehr (`gehtWeg`), sonst legte das Zurücksetzen eine Zeile nur mit Position unter den eben verworfenen Schlüssel.
    - **Speichern unter altem Datum**: zurück auf die Einheit ohne Wunschdatum **nur bei `r.datumGesichert === true`**, sonst wie bisher `router.refresh()` und die Seite bleibt auf `?datum` (F8).
  - Zwei Tabs: „Weitermachen“ und „Ja, verwerfen“ lesen den Speicher noch einmal; ist der Entwurf inzwischen weg oder ein anderer, ändert der Tipp nur den Hinweis (`gleichesAngebot`). „Verwerfen“ löscht genau diesen einen Schlüssel (`entwurfEntfernen([jetzt.schluessel])`), danach erscheint der nächste (Regel 4).
- **`modus/Start.tsx`**: Prop `hinweis` (oben) und `nachtrag`; unter altem Datum steht „Das steht an“ statt „Das steht heute an“ (wie beim zukünftigen Tag).
- **Neu `scripts/test-nachtrag.mjs`** (Teil A: die reinen Teile; Teil B: Verdrahtung am Quelltext mit Gegenprobe je Regel).

Why:
- **Eine Ansicht, ein Datum.** Statt Zustand beim Datumswechsel zu entwirren, baut der `key` die Ansicht neu auf. Damit tragen Eingaben, nicht bestätigte Sätze (`entwuerfe.current`), Position, Zeitnahme, Pause und die Beginn-Warteschlange (eigene Instanz je Ansicht, beim Abbau `verlassen()`) nichts vom anderen Datum mit, und der Entwurf-Effekt beginnt mit `hydrated = false` und schreibt erst nach dem Wiederherstellen. Der alte Entwurf wird nur von der Ansicht unter seinem Datum angefasst.
- **`von`** ist nötig, weil „Zu heute“ aus der Vorwochen-Einheit sonst auf dieselbe Einheit ohne Datum führte, und die zeigt eine Einheit von letzter Woche als heutige. `von` wird nie gelesen, nur auf Pfad-Unschädlichkeit geprüft (`kennungAusAdresse`) und in einen Link gesetzt (Test: `..`, `a/b`, `a?x`, Liste, Zahl, 65 Zeichen → `null`).
- **`wer` wie im Schlüssel.** Das Angebot fragt mit `targetPlayerId ?? null`, der Schlüssel der Seite bleibt unverändert (`${targetPlayerId ?? "self"}`); ein Quelltext-Test hält beide Ausdrücke aneinander (Mutante: andere Person → rot).
- **`hatEingabe`** schließt `dirty` ein: Wer auf heute einen Satz anfängt, bekommt den Hinweis nicht mehr unter den Händen weggezogen oder daneben angeboten; sein Entwurf von heute trägt dann ohnehin Eingabe (Regel 4).
- **Heute vom Server.** `datumLage.heute` kommt aus `heuteBerlin()` der Seite; ein Test liest beide Seiten auf `new Date(`/`Date.now(` (keins).

Evidence:
- `npx tsc --noEmit`: sauber (nach den Änderungen und noch einmal im `check.mjs`-Lauf je Filter).
- `node scripts/test-nachtrag.mjs`: `GRUEN test-nachtrag: 117/117`.
- Gefilterte Läufe `node scripts/check.mjs <Filter>`, alle `GRUEN` (je tsc plus Skripte): `entwurf` (2: test-entwuerfe, test-entwurf-verdrahtung, test-entwurf-ablauf zählt mit), `beginn` (2), `design` (2, die Ratsche steigt nicht), `ladezeit` (1), `slot` (2), `nachtrag` (1), `trainingday` (1), `versuch` (1), `einheit-datum` (1). Nicht die ganze Suite.
- `scripts/stack-env.sh npx next build`: einmal, am Ende, nach tsc und Tests, nicht gleichzeitig. Kompiliert, 72 Seiten erzeugt, kein Fehler. Route-Tabelle: `/training/[dayId]` 203 B, First Load JS 146 kB; `/admin/live/[dayId]` 2.46 kB, First Load JS 148 kB. Einen Vorher-Wert habe ich nicht gemessen (kein Vorher-Bau); `budget.json` führt für diese Seiten nur Runden, Abfragen und `ohneRiegel`, keine JS-Größe. Die Zahlen sind Stand nach der Änderung.
- **Mutanten** (Scratch `mutanten.mjs`, `mutanten-lauf.txt`): 24 Mutanten von `nachtrag.ts`, je eine Ersetzung mit genau einem Treffer in einer Kopie, Vorhersage der roten Prüfung vorher aufgeschrieben. Schluss: `24 Mutanten, 0 anders als vorhergesagt`. Grundlauf mit heiler Kopie: exit 0, 0 FAIL.
  - Beim ersten Lauf waren zwei Vorhersagen falsch: M2 („erlaubt `/`“) macht „Pfadsprung `../admin`“ nicht rot (das `.` bleibt verboten), M4 („heute = Datum der Seite“) wird nur von „Seite steht unter dem alten Datum“ rot, nicht von der Fristprobe. Dabei zeigte sich ein Loch: Eine Kennung `..` ohne Schrägstrich hätte eine Mutante „erlaubt Punkt“ überlebt. Ergänzt: zwei Prüfungen (`..` und `.` → `null`), danach rot wie vorhergesagt (M2c).
  - Jede Mutante, nicht die ganze Fläche: M1 Schlüssel ohne Datum, M2/M2b/M2c Kennung (Schrägstrich, Länge, Punkt), M3 Person immer `self`, M4 `heute` = Datum der Seite, M5 ohne Vorwoche, M6 Wunschdatum immer möglich, M7 Einzahl, M8/M9/M21 Worte, M10 `von` immer, M11 Datum ungeprüft, M12/M12b Basis ungeprüft (Weitermachen, Zu heute), M13 Zu heute ohne `von`, M14 Zu heute mit `?datum`, M15 Verwerfen auch unter heute, M16 Rückweg ohne gesichertes Datum, M17 Speichern behält `von`, M18 Speichern auch unter heute, M19 Hinweis trotz Eingabe, M20 gleiches Angebot immer.
- **Verdrahtung am Quelltext**: 41 Gegenproben in `test-nachtrag.mjs` (in-memory Abweichung, die benannte Meldung muss kommen). Gelesen, nicht nur exit: Zwei Gegenproben blieben im ersten Lauf grün (W7 „Hinweis im Start“, W9 „Taste unter 44 px“), weil die Prüfung zu weit war (eine zweite Stelle im Text erfüllte sie). Die Prüfungen sind enger gefasst (zwei Fundstellen verlangt, sechs Klassen mit je 44 px), dann rot.
- **Was nur Text belegt, nicht Verhalten:** `key`, `replace` statt `push`, Speicher nur im Effekt, Schreibsperre beim Verwerfen, 44-px-Klassen. Dass der Browser sich so verhält, ist unten als Messschritt aufgeführt.

Browser-Schritte für den Lead (nichts davon hat ein Test belegt):
1. **Hinweis, Trainingsmodus, 375 und 393 px, hell und dunkel:** Entwurf von gestern mit Sätzen an einer Einheit des Einheiten-Plans anlegen (Tag gestern, Eingabe tippen, Seite verlassen, Datum des Entwurfs im Speicher auf gestern, oder echter Tag danach). Einheit heute öffnen: Hinweis steht über „Das steht heute an“; kein Überlauf nach rechts, beide Tasten mindestens 44 px, Text bricht um. **Auf 375×667 mit Warm-up im Plan prüfen, ob „Los geht’s“ noch im Bild steht** (der Hinweis nimmt rund 100 bis 120 px, und der Start „passt immer auf einen Bildschirm“); sonst scrollt der Dialog.
2. Sitzt nach dem ersten Zeichnen etwas an einer anderen Stelle (Sprung, Flackern)? Der Hinweis erscheint nach der Hydration (Effekt), nicht im ersten Zeichnen.
3. **Weitermachen:** Sätze und Position wie gestern da, Zeile „Training vom 27.12. nachtragen“ unter dem Kopf in jeder Ansicht (Satz, Übersicht, Abschluss), Überschrift im Start „Das steht an“, Datumszeile gestern. Verlauf: **kein** zusätzlicher Eintrag (Zurück führt aus der Einheit heraus, nicht auf `?datum`).
4. **Speichern unter gestern:** in der Datenbank unter gestern (Lesen der gespeicherten Zeilen), Entwurf weg (`atapp:draft:…:gestern` im Speicher), Adresse danach ohne `?datum`, Abschluss bleibt stehen.
5. **Verwerfen im Hinweis:** erst die Rückfrage („Die Eingaben vom 27.12. sind dann weg.“, „Ja, verwerfen“ / „Abbrechen“); „Abbrechen“ ändert nichts; „Ja, verwerfen“ löscht nur diesen Schlüssel, bei einem zweiten alten Entwurf erscheint dessen Hinweis, sonst keiner.
6. **Verwerfen unter altem Datum** (Übersicht ☰ → „Verwerfen“): führt auf die Einheit ohne Wunschdatum, **im Speicher steht danach unter dem alten Schlüssel nichts** (auch keine Zeile nur mit Position).
7. **Zu heute** (Zeile oben): zeigt die Einheit von heute, der alte Entwurf bleibt im Speicher, der Hinweis erscheint dort wieder. Kein Löschen.
8. **Ohne Antippen:** Training von heute normal; der alte Entwurf bleibt liegen. Wer auf heute einen Satz tippt, sieht den Hinweis nicht mehr (nur im Start).
9. **Wechsel hin und her:** auf heute einen Satz anfangen, nicht bestätigen, zu gestern wechseln: der halbe Wert steht **nicht** im Satz von gestern; Pause und Zeitnahme von heute laufen nicht in gestern weiter; zurück zu heute: nichts von gestern.
10. **Zurück und Neuladen:** nach dem Verwerfen „Zurück“ im Browser und Neuladen; `?datum=gestern` per Lesezeichen oder Neuladen öffnen: Die Zeile „nachtragen“ steht da (ohne Entwurf), „Zu heute“ führt heraus.
11. **Zwei Tabs:** Tab A zeigt den Hinweis, Tab B verwirft den Entwurf; in A „Weitermachen“ tippen: es öffnet nichts, der Hinweis verschwindet. Dasselbe mit „Ja, verwerfen“.
12. **Von Hand:** `?datum=` morgen, vor 30 Tagen, `?datum=a&datum=b`, Unsinn: Seite zeigt heute, keine Zeile „nachtragen“, kein Fehlerbild; `?von=` Unsinn ohne `?datum` bleibt wirkungslos.
13. **Betreuer (iPad quer, `/admin/live/<dayId>`):** Hinweis und Zeile in der Erfassung oben (neutrale Karte, nicht Pausen-gelb), Tasten 44 px; Weitermachen führt auf `/admin/live/…?datum=`; Entwurf des Athleten (self) wird dem Betreuer **nicht** angeboten und umgekehrt.
14. **Betreuer speichert dazwischen, dann der Athlet** (Regel 7): Der Athlet sieht die Absage, Eingaben und Hinweis bleiben, Entwurf bleibt.
15. **Montag mit Training vom Sonntag** (fortlaufender Plan): Hinweis auf der gleich nummerierten Einheit der neuen Woche, Weitermachen öffnet die Einheit der Vorwoche unter Sonntag (`&von=…` in der Adresse), „Zu heute“ dort führt auf die Einheit der neuen Woche zurück, nicht auf die der Vorwoche. Speichern: unter Sonntag in der Einheit der Vorwoche.
16. **Beginn (ath-pz7.20):** Unter altem Datum etwas tippen, Betreuer kann die Übung nicht entfernen; nach Speichern oder Verwerfen fällt die Sperre.
17. **Reduzierte Bewegung / Animation:** Es gibt keine; nichts zu messen, nur sehen, dass nichts springt.

Questions raised:
- **Rückfrage vor „Verwerfen“, Annahme, bitte entscheiden.** Plan Regel 3 und der Auftrag sprechen von „der Rückfrage, die es beim Verwerfen schon gibt“. Im Bestand gibt es keine: `discardDraft` löscht ohne Frage; „Verwerfen“ in der Wiederherstellung (`TrainingDayView`, `Uebersicht`) hat keine. Ich habe im neuen Hinweis eine **Zeile in derselben Karte** gebaut (kein Blatt): Antippen von „Verwerfen“ zeigt „Die Eingaben vom 27.12. sind dann weg.“ mit „Ja, verwerfen“ und „Abbrechen“. **Der Wortlaut ist nicht freigegeben.** Ändert der Lead ihn, ist es `verwerfenFrage` und die zwei Tasten in `NachtragHinweise.tsx`, ein Test hält den Satz (`test-nachtrag.mjs`, „Wort: Rückfrage nennt das Datum“). Das vorhandene „Verwerfen“ der Wiederherstellung (unter altem Datum und sonst) habe ich **nicht** angefasst; es löscht weiter ohne Frage, jetzt mit Rückweg zu heute.
- **`von` in der Adresse** (neu, nicht im Plan): nötig für „Zu heute“ aus der Vorwochen-Einheit (siehe Why). Wenn der Lead das nicht will: Alternative wäre „Zu heute“ = `/training` bzw. `/admin/live?player=<id>` in diesem Fall, dann entfällt `von` (`nachtrag.ts` und die zwei Zeilen in den Seiten).
- Datenschutz: nichts Neues im Bild oder in der Adresse außer einem Datum und einer Tageskennung. Entwürfe (Gesundheitswerte) werden nicht angezeigt, nicht kopiert, nicht geloggt; die Fixtures in `test-nachtrag.mjs` sind synthetisch.
- Grenzen, benannt:
  - Der Hinweis erscheint im Trainingsmodus nur im Start; wer „Los geht’s“ tippt, ohne zu wählen, trainiert heute und sieht ihn nicht mehr (der Entwurf bleibt).
  - „Ja, verwerfen“ vergleicht den Text nicht: Hat ein anderer Tab inzwischen weitergetippt, geht auch das mit.
  - Beim Verwerfen unter altem Datum steht „Verwerfen“ weiter ohne Rückfrage (siehe oben).
  - Kein Vorher-Wert für First Load JS (kein Vorher-Bau); die Seiten tragen jetzt 146 kB und 148 kB.

Blockers: keine.

Blocked tool calls: keine. Hinweis: Eine Zeile mit `node -e` habe ich zweimal benutzt, um zwei Vorhersagen in meinem **Scratch**-Skript `mutanten.mjs` zu ändern (nicht im Worktree). Nach dem ersten Lauf wurden zwei Vorhersagen berichtigt und eine Prüfung ergänzt, wie oben beschrieben.

Vorschlag für die Dokumentation (docs-Durchgang, nicht von mir geschrieben):
- `ARCHITEKTUR.md`: eine Zeile für `components/training/nachtrag` (was die Ansicht aus `fruehererEntwurf` und `wunschdatumGilt` macht: Tage und Person der Frage, Worte, Adressen, `ansichtSchluessel`, Rückweg) und für `NachtragHinweise`.
- `docs/aenderungen.md`: eine Zeile: Hinweis „Nicht gespeichertes Training vom …“ und Nachtragen unter altem Datum.
- `docs/fehlerarchiv.md`: kein Vorfall aus meiner Arbeit. Die zwei zu weiten Vorhersagen (Mutanten) und die zwei zu weiten Gegenproben (W7, W9) fielen im Lauf auf und sind behoben.

Stand der Dateien: im Worktree nichts committet. Geändert: `src/app/admin/live/[dayId]/page.tsx`, `src/app/training/[dayId]/page.tsx`, `src/components/training/TrainingDayView.tsx`, `src/components/training/modus/Start.tsx`. Neu: `src/components/training/nachtrag.ts`, `src/components/training/NachtragHinweise.tsx`, `scripts/test-nachtrag.mjs`. Scratch: `mutanten.mjs`, `mutanten-lauf.txt` und die Kopien `nachtrag-*.ts` unter `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-9bs/frontend/`. `.next/` stammt vom Bau und ist ignoriert.

**Lead zu frontend 1 (28.12.2026):** Die Rückfrage, von der der Plan sprach, gab es nicht; die gebaute (eine Zeile in derselben Karte, „Die Eingaben vom 27.12. sind dann weg.“) erfüllt Regel 3 und bleibt, HG sieht den Wortlaut am Gate B. `von` in der Adresse bleibt (nötig für „Zu heute“ aus der Vorwoche).


## Critical review — ath-9bs
Reviewing: diff at efef2cb (`git diff 931d15c...HEAD`), depth standard, round 1
Verdict: concerns

Findings:
  - `src/app/training/actions.ts:269-271` mit `:602-606` (`datumSichern`) — Problem: Regel 7 ist ein Prüfen-dann-Schreiben ohne Bedingung beim Schreiben. `coreSave` liest `logged_date` in der ersten Runde. `pruefeDatumDerEinheit` lässt durch, wenn es `null` ist. Am Ende schreibt `update({ logged_date: logDate }).eq("id", dayId)` ohne Bedingung. Speichern zwei Geräte dieselbe ungesicherte Einheit fast gleichzeitig unter zwei Daten, lesen beide `null` und bestehen beide. Beide schreiben ihre Sätze unter ihrem Datum, und das spätere `update` gewinnt. Die Sätze des ersten Speicherns stehen dann unter einem Datum, das keine Seite der Einheit mehr liest (die Seite liest nur unter `logged_date`). Beide bekommen „Training gespeichert.“ und `datumGesichert: true`. Genau diese Lücke soll Regel 7 schließen (Kopf in `einheitDatum.ts:151-167`), hier nur im zeitlichen Abstand. · Trigger: Der Athlet speichert unter `?datum=27.12.` (Weitermachen), und der Betreuer speichert dieselbe Einheit in `/admin/live/<dayId>` unter heute, beide innerhalb der Laufzeit eines `coreSave` (mehrere Runden, geschätzt einige 100 ms, ungeprüft). Ebenso zwei Tabs desselben Athleten, einer unter dem alten Datum, einer unter heute. · Fix: Das Datum beim Einheiten-Plan bedingt setzen, und zwar **vor** dem ersten Schreiben: `update({ logged_date: logDate }).eq("id", dayId).or("logged_date.is.null,logged_date.eq.<logDate>").select("id")`. Bei 0 Zeilen kommt die Absage nach Regel 7, und es wird nichts geschrieben. `datumSichern` setzt beim Einheiten-Plan ohnehin immer, auch ohne Inhalt. Wer das Datum vorn nicht setzen will: wenigstens dieselbe Bedingung am Ende, mit `datumGesichert: false` und einer ehrlichen Meldung statt „gespeichert“. Dazu ein Test in `test-einheit-datum.mjs` I4: Die Attrappe ändert `logged_date` zwischen dem Lesen und dem `update`. · Owner: backend · Class: a — zwei Clients (Athlet unter dem Wunschdatum, Betreuer live unter heute) erreichen es heute mit zeitgleichem Speichern, und das Ergebnis sind gespeicherte Sätze, die keine Seite zeigt, mit Erfolgsmeldung · In diff: yes
  - `src/components/training/TrainingDayView.tsx:1424-1428` (`angebotVerwerfen`) — Problem: Wird ein altes Training über den Hinweis verworfen, gibt das die Sperre begonnener Übungen nicht frei. Nur `discardDraft`, also das Verwerfen auf der Seite unter dem alten Datum, ruft `beginn.current?.zuruecknehmen(...)` (`:1706`). `angebotVerwerfen` löscht nur den Schlüssel. „Zu heute“ nimmt die Meldungen beim Abbau der Ansicht bewusst nicht zurück: Der Entwurf ist ja noch ungespeichert. Damit ist der Fall erreichbar. · Trigger: Weitermachen → unter dem alten Datum einen Satz tippen (die Übung wird gemeldet, `heuteTrainierbar` = true bei ungesicherter Einheit) → „Zu heute“ → der Hinweis erscheint wieder → „Verwerfen“ → „Ja, verwerfen“. Der Entwurf ist weg, die Übungen bleiben bis Mitternacht gesperrt. Der Betreuer sieht „begonnen“ (0163) und kann sie nicht entfernen oder tauschen. Dasselbe gilt für die Vorwochen-Einheit (Regel 8). Plan, Critical-Liste Punkt 4: „die Sperre fällt nach Speichern oder Verwerfen“. · Fix: In `angebotVerwerfen` nach dem Löschen bei `beginnMeldet` `beginn.current?.zuruecknehmen(<Übungen des Tages des Angebots ohne Warm-up>, [])` rufen. Für `jetzt.dayId === dayId` sind das die Übungen der Seite, für die Vorwoche `datumLage.vorwoche.uebungen`. Warm-ups trägt die Vorwoche nicht getrennt; alle Kennungen zurückzunehmen schadet nicht. Die Seite selbst trägt in diesem Moment keine Eingabe (`zeigeAngebot` verlangt `!hatEingabe`), also nimmt das nichts Eigenes zurück. Dazu eine Gegenprobe in `test-nachtrag.mjs` W3 und Device-Schritt 16 um diesen Weg ergänzen. · Owner: frontend · Class: a — der Athlet erreicht es heute über Weitermachen, Zu heute und Verwerfen, und der Betreuer sieht bis Mitternacht eine falsche Sperre und kann die Übungen nicht ändern · In diff: yes
  - `src/components/training/modus/Abschluss.tsx:329` mit `src/lib/trainingDay.ts:696-712` — Problem: Nach dem Nachtragen der Vorwochen-Einheit (Regel 8, Montag trägt Sonntag nach) sagt der Abschluss „X von Y Einheiten diese Woche“. Gezählt wird aber die Planwoche der Einheit, also die Vorwoche. Die Zahl stimmt für ihre Woche, nur „diese Woche“ ist falsch. Bei einem Nachtrag innerhalb derselben Woche stimmt es. · Trigger: fortlaufender Plan, Montag, Weitermachen auf den Hinweis zur Vorwoche, Speichern. · Fix: unter `wunschdatumGilt`, oder wenn die Woche der Einheit nicht die laufende ist, „in dieser Planwoche“ bzw. „in der Woche vom …“ sagen. Die Ansicht kennt `nachtragGilt` und `logDate`. · Owner: frontend · Class: h — die Zahl ist richtig und nur ihre Beschriftung falsch, eine Wortfrage im seltenen Montagsfall · In diff: no (die Zeile ist alt; der Weg dorthin ist neu)
  - `src/components/training/TrainingDayView.tsx:1444-1447`, `:1555`, `:1708-1712` (`gehtWeg`) — Problem: Solange der Weg nach dem Verwerfen unter altem Datum läuft, schreibt der Entwurf-Effekt nichts. Das Formular bleibt aber bedienbar (nur die Tasten der Hinweise ruhen). Was in dieser Zeit getippt wird, landet in keinem Entwurf und ist weg, sobald die neue Seite steht. Scheitert der Wechsel, fällt die Sperre mit `wegLaeuft = false`. Das Schreiben gilt wieder, aber erst beim nächsten Tastendruck, weil die Abhängigkeiten des Effekts sich nicht ändern. Das ist harmlos. Auch ein frühes Ende von `isPending` ist harmlos: Ohne Tippen ändert sich keine Abhängigkeit. · Trigger: Verwerfen unter altem Datum bei langsamem Netz, dann sofort weitertippen. · Fix: während `wegLaeuft` die Eingabe sperren (z. B. `inert` an der Ansicht), oder es als Grenze im Kopf von `nachtrag.ts` nennen. · Owner: frontend · Class: h — es braucht Tippen nach einem bewusst gewählten Verwerfen in einem kurzen Fenster, und es geht nur das nach dem Verwerfen Getippte verloren · In diff: yes
  - `src/lib/training/einheitDatum.ts:168-169` (Regel 7, Meldung) mit `src/lib/training/entwuerfe.ts:495` — Problem: „Deine Eingaben stehen noch hier.“ gilt nur bis zum Neuladen. Speichert Tab B die Einheit unter gestern und lehnt Regel 7 danach das Speichern von Tab A unter heute ab, liegt A's Entwurf unter `…:<Tag>:<heute>`. Nach dem Neuladen steht die Seite unter `logged_date` = gestern. Der Entwurf von heute wird nicht angeboten: Die Einheit ist gesichert, und angeboten wird nur Früheres. Er ist nur noch in der Frage beim Abmelden sichtbar, bis zur Frist. Plan Regel 5 nennt diese Grenze für alte Entwürfe, nicht für den von heute. · Trigger: zwei Tabs oder Athlet und Betreuer, nacheinander, unter zwei Daten. · Fix: die Grenze in Regel 5 bzw. im Kopf von `fruehererEntwurf` mit nennen und die Meldung ehrlich fassen („… stehen auf diesem Gerät, bis du die Seite verlässt“), oder eine bewusste Entscheidung des Leads. · Owner: backend (Kopf, Meldung) · Class: h — die Daten bleiben auf dem Gerät, es fehlt eine benannte Grenze und ein genauer Satz · In diff: yes

Class closed: n/a

Evidence:
- **Adresse (`?datum`, `?von`).** Beide Seiten reichen `searchParams.datum` roh an `buildTrainingDay` (`training/[dayId]/page.tsx:85`, `admin/live/[dayId]/page.tsx:31`). Der Wunsch gilt nur über `wunschdatumGilt` (`einheitDatum.ts:239-253`): Einheiten-Plan, ungesichert, Kalenderdatum, `< heute`, `>= wunschdatumAb`, `innerhalbDerFrist`. Sonst lädt die Seite wie ohne, belegt in I3 „Ergebnis/Abfragen wie ohne Wunsch“ für Wochentags-Plan, gesichert, morgen, heute, Unsinn, Liste und 7 Tage. Fremder Tag: Die Tagesabfrage läuft mit dem RLS-Client, ein fremder Tag gibt `notFound()` wie bisher. Auf der Athletenseite schreibt `coreSave` nur mit `tpObj.player_id === playerId` (`actions.ts:269`). Die Live-Seite prüft Rolle und Mannschaft (`requireManagerWriteNonAdmin`, `pruefePlanZugang` in `saveDayLogsForPlayer:747`). Gelesen wird unter einem Wunsch nur, was dieselbe Rolle unter heute auch lesen darf (Sätze, Notizen, Sitzung, Warm-up dieses Plans, bis 6 Tage zurück). Es gibt keine neue Lesefläche. `?von` wird nur über `kennungAusAdresse` (`/^[A-Za-z0-9_-]{1,64}$/`) in einen Link unter `/training` oder `/admin/live` gesetzt, nie gelesen. Ein Pfadsprung ist ausgeschlossen (`nachtrag.ts:147-152`). In die Adresse kommen nur Datum und Kennung, kein Gesundheitswert.
- **Falsches Datum, Überschreiben, stilles Löschen.** Gelesen: `TrainingDayView.tsx:1379-1447`, `1450-1570` (Wiederherstellen und Schreiben), `1681-1713` (`clearDraft`, `discardDraft`), `2025-2101` (`handleSave`).
  - Der `key` = Tag:Datum baut die Ansicht bei jedem Datumswechsel neu. `draftKey` hängt an `logDate`, also fasst jede Ansicht nur ihren Schlüssel an.
  - „Zu heute“ löscht nichts (W4).
  - Nach dem Speichern unter altem Datum führt `router.replace` auf `/training/<dayId>`. Dort ist `logDate` = `logged_date` = das alte Datum, derselbe `key`, also keine Neuanlage: Der Abschluss bleibt, und ein offener Rest bleibt unter demselben Schlüssel speicherbar.
  - Ohne gesichertes Datum bleibt die Seite auf `?datum` (F8).
  - Zwei Tabs: „Weitermachen“ und „Ja, verwerfen“ lesen den Speicher neu (`gleichesAngebot`).
  - Nach Mitternacht offen (Seite unter heute = 27.): Das Speichern um 00:10 schickt 27, `logged_date` ist `null`, also angenommen wie bisher. Kommt nach Mitternacht ein Neuzeichnen vom Server (z. B. durch `revalidatePath` einer Aktion; ob Next 14 dabei die aktuelle Seite neu zeichnet, ist ungeprüft), wechselt `logDate` auf 28. Die Ansicht wird neu gebaut und bietet den Entwurf vom 27. an. Vorher zog das Formular still unter den 28. um. Die Daten sind in beiden Fällen sicher. Neu ist ein Sprung auf den Start mit Hinweis, das ist eher richtiger. Kein Befund, aber ein Kandidat für den Device-Durchgang.
  - Regel 7 nacheinander ist belegt (I1, I4, Athlet und Betreuer). Gleichzeitig hält sie nicht: Befund 1.
- **Begonnene Übungen unter altem Datum.** `heuteTrainierbar` fragt ohne Wunsch, ist bei ungesicherter Einheit also true. Die Ansicht unter altem Datum meldet über ihre eigene Warteschlange. Speichern gibt frei: `loescheBeginne` im Athletenweg (I4 „Beginne … zurückgenommen“) und `zuruecknehmen` in `handleSave:2052`. Verwerfen auf der Seite gibt frei (`discardDraft:1706`). Beim Neubau durch den `key` ruft der Abbau `q.verlassen()` (`:1617-1621`): Wartendes geht hinaus, nichts wird zurückgenommen. Das ist richtig für „Zu heute“, denn der Entwurf ist noch offen. Falsch ist es danach beim Verwerfen über den Hinweis: Befund 2.
- **Eine Grenze.** `fruehererEntwurf` (`entwuerfe.ts:487-529`) und `wunschdatumGilt` verlangen dasselbe: Kalenderdatum (`entwurfTeile`), `< heute` (`datumDerSeite === heute`), `>= wunschdatumAb` des jeweiligen Tages und `innerhalbDerFrist`. `aufraeumen` ruft dieselbe Funktion (`:346`). `heute` des Angebots kommt vom Server beim Zeichnen. Fällt Mitternacht zwischen Zeichnen und Tippen, nimmt der Server einen dann 7 Tage alten Wunsch nicht mehr an. Die Seite öffnet dann heute mit neuem `key` und neu gerechnetem Angebot, das ihn nicht mehr enthält. Es gibt keine Schleife und keinen Verlust. `daysBetween` rechnet mit ganzen Tagesnummern (`kalender.ts:69`) und ist frei von Zeitumstellung. Der Montag der Planwoche ist gegen `weeksSinceStart` gerastert (I1, 252 Fälle über beide Umstellungen 2027 und den Jahreswechsel). Die 168-h-Grenze des Aufräumens ist im Kopf von `entwuerfe.ts` benannt.
- **Wochenzahl, letztes Training, Serien, Belastung.** Der Wochenring zählt nach Planwoche und `logged_date != null` (`trainingDay.ts:159-168`, `696-712`; ebenso `training/page.tsx:293-313`, `briefing/load.ts:172`), nicht nach Datum. Die Beschriftung ist Befund 3. „Letztes Training“ ist der Rückblick `lt log_date` und folgt `logDate` (I3 „eq und lt“). Belastung und ACWR lesen `log_date` (`0146_athlet_belastung.sql:90-133`, `training_sessions.log_date`, `daily_loads.log_date`). Kein Leser von Trainingseinträgen nutzt die Zeit des Speicherns: `created_at` steht nur bei `exercise_selections` (Reihenfolge der Wahl, unberührt) und in fremden Modulen. Serien gibt es im Training nicht (Grep `streak|in Folge`: nur `trackerCsv.ts`).
- **Runden.** `node scripts/check.mjs ladezeit` → `GRUEN – tsc und 1 Testskripte`. Die Ratsche vergleicht `runden` und `ohneRiegel` je Seite mit `budget.json`: `/training/[dayId]` 2 und 7, `/admin/live/[dayId]` 4 und 9, unverändert. Die Vorwochen-Abfrage steht als 7. Element im vorhandenen `Promise.all` (`trainingDay.ts:169-180`), mit `.limit(VORWOCHE_RIEGEL)` = 2. Laufzeitbeleg mit Rundenstempel in I3. `node scripts/ladezeit/zaehle.mjs` allein gibt nichts aus, es ist nur ein Modul. Nebenbei: Die Ratsche prüft `abfragen` nicht, und `budget.json` führt für die Live-Seite 22, während backend 23 vorher und 24 nachher zählt. Das liegt außerhalb der Liste und ist nicht als Befund geführt.
- **Tests.**
  - `node scripts/check.mjs nachtrag`, `… einheit-datum`, `… entwuerfe`: je `GRUEN – tsc und 1 Testskripte`.
  - `test-entwuerfe.mjs` Abschnitt 6 und `test-einheit-datum.mjs` Teil I prüfen Verhalten, nicht Quelltext. Die rein gerechneten Fälle rufen die echten Funktionen. I3 läuft `buildTrainingDay` gegen eine Attrappe mit Abfrageprotokoll. I4 läuft die echte Aktion. Die wörtliche Altfassung in I2 habe ich gegen `git show 931d15c:src/lib/training/einheitDatum.ts` verglichen: `datumDerEinheit`, `pruefeDatumDerEinheit` und `heuteTrainierbar` sind gleich. I2 zählt `regel7Gesehen`, kann also nicht leer grün werden.
  - `test-nachtrag.mjs` Teil B (W1–W9) liest nur Quelltext. Er hält fest, dass die Stellen da sind (`key`, `replace`, `gehtWeg`, die Abfrage von `r.datumGesichert`), und je Regel ist eine Gegenprobe rot. Kaputtes Verhalten kann er nicht erkennen: wann `isPending` endet, die Reihenfolge der Effekte (die Rücksetzung steht vor dem Schreib-Effekt, `:1445` vor `:1551`; das ist richtig, belegt aber nichts), ob der `key` im Browser neu baut, ob `replace` keinen Verlaufseintrag legt. Das sagt frontend selbst. Die echten Kontrollen dafür sind die Device-Schritte 6, 9, 10, 11 aus dem Frontend-Bericht.
  - Keiner der Tests deckt Befund 1 (Attrappe nacheinander) oder Befund 2 ab (keine Gegenprobe für das Zurücknehmen in `angebotVerwerfen`).
- **Berichte.** Beide tragen `Blocked tool calls:`. Ich stimme den zwei h-Vorschlägen von backend zu: F10-Rest, also keine untere Grenze beim Speichern, und die Abhängigkeitsrichtung `einheitDatum` → `entwuerfe` → `components`. Ich führe sie hier nicht doppelt.
- **Repo unberührt** (keine Mutation, nur gelesen und gefilterte Läufe): `git status --short --untracked-files=all` → leer.

Not checked:
- App, Browser und Datenbank (laut Brief). Ob `useTransition` um `router.replace` in dieser Next-Fassung bis zum Ende des Wechsels `isPending` hält, ob der `key` im Browser neu baut und ob `revalidatePath` nach Mitternacht die Seite neu zeichnet: Das ist Sache des Device-Durchgangs.
- First-Load-JS und Browserzahlen: Es gibt nur den Nachher-Wert aus dem frontend-Bau (146 kB und 148 kB), keinen Vorher-Wert und noch keine Device-Messung. Darüber gibt es kein Urteil.
- Eigene Mutationen. Die 27 + 24 Mutanten und 41 Gegenproben der Spezialisten habe ich nach ihren Tabellen gelesen, nicht nachgefahren.
- `beginnWarteschlange` und die Route `training/beginn` über das hinaus, was der Nachtrag-Weg berührt.
- Die ganze Suite und `next build` (laut Brief).

Blocked tool calls: none

**Lead zu critical 1:** alle fünf Befunde werden behoben: 1 und 5 im Backend, danach 2, 3 und 4 im Frontend.

### Device check
**Lead, Browser, Stand efef2cb (vor den Korrekturen aus critical 1), 28.12.2026, ein Montag:** Weitermachen und Speichern unter gestern, Rückfrage, Verwerfen auf beiden Wegen, zwei Reiter, Unsinn in der Adresse, Absage bei gesichertem Datum und die Sonntagseinheit der Vorwoche: wie erwartet. **Rot:**
1. 375×667 mit Warm-up: Die Überschrift des Hinweises liegt bei y = -32, nicht rollbar (`modus/Start.tsx`, `justify-end`). In das Frontend 2.
2. Befund 2 aus critical 1 bestätigt: nach Weitermachen, Tippen, Zu heute, Verwerfen bleibt 1 Beginn stehen.
3. Befund 3 bestätigt: „1 von 3 Einheiten diese Woche“ nach dem Nachtrag in die Vorwoche.
4. Befund 5 bestätigt: Sichert ein Betreuer das Datum, während der Athlet speichert, wird nichts gespeichert und der Entwurf bleibt auf dem Gerät, aber die Seite springt ohne Meldung auf den Startbildschirm von heute. Ursache im Quelltext: `revalidatePath` auch nach der Absage; Backend 2 baut die Korrektur (`neuZeichnenAusser`).

Betreuer am iPad (1180×820): Hinweis, Tippflächen, Weitermachen und Zu heute wie erwartet; den Entwurf legte die App an, den Wert darin (7 Wdh.) setzte das Skript im Speicher. Dass Tippen am iPad einen Entwurf mit Wert ergibt, ist hier nicht gemessen.
Berichtigung zur Absage oben: Dort waren nur Sätze und Entwurf geprüft, nicht die Meldung.
Noch nicht gemessen: zwei Geräte gleichzeitig (nach der Korrektur).
