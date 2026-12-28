# Report — ath-9bs

Plan: `hg/implementation_plan/ath-9bs.md` · Branch `task/ath-9bs-training-von-gestern` ab 931d15c

## Protocol

### Dispatched

- 28.12.2026 backend 1 (Regeln und Datum)
- 28.12.2026 frontend 1 (Hinweis und Wechsel)
- 28.12.2026 critical 1 (standard)
- 28.12.2026 backend 2 (critical 1, Befunde 1 und 5)
- 28.12.2026 frontend 2 (critical 1, Befunde 2 bis 4; Ueberschrift bei 375x667; Neuzeichnen beim Uebungswechsel)
- 28.12.2026 critical 2 (nur die Korrekturen)
- 28.12.2026 docs 1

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

## Backend report — ath-9bs (backend 2: Befunde 1 und 5 aus critical Runde 1)

Did:
- **Befund 1 (Klasse a), `src/app/training/actions.ts`:**
  - **Das Datum wird bedingt gesetzt, vor dem ersten Schreiben.** Neuer Block „Das Datum der Einheit beanspruchen“ in `speichereTag`. Er steht nach allen Absagen (Datum, Sitzung, `PLAN_GEAENDERT`) und vor der Übungswahl und den Sätzen. Er gilt nur beim Einheiten-Plan, im Athleten- und im Betreuerweg (beide laufen durch `coreSave`).
    - War `logged_date` beim Lesen leer, lautet der Aufruf `update({logged_date}).eq("id").is("logged_date", null).select("id")`.
    - Stand dort schon dasselbe Datum, lautet er `….eq("logged_date", logDate).select("id")`. Ein anderes Datum hat Regel 7 vorher schon abgelehnt.
    - Die zwei Formen ergeben zusammen genau die Bedingung „leer oder schon dieses Datum“. Ich habe sie getrennt, damit feststeht, ob **dieser** Aufruf das Datum gesetzt hat.
  - **Wenn keine Zeile zurückkommt:** Der Aufruf liest `logged_date` noch einmal. Das kostet eine Runde mehr, aber nur in diesem Fall. Dann fragt er `pruefeDatumDerEinheit` mit dem frischen Wert, also mit demselben Satz von Regel 7 an derselben Stelle.
    - Steht dort inzwischen dasselbe Datum, hat ein anderes Gerät gerade unter diesem Datum gespeichert. Das Speichern geht weiter, ohne dass dieser Aufruf das Datum selbst setzt.
    - Ist es wieder leer: „Nicht gespeichert: Das Datum dieser Einheit hat sich eben geändert. Deine Eingaben stehen noch hier – bitte noch einmal speichern.“ Dieser Satz ist neu, der Fall selten.
    - Ist die Zeile weg: „Kein Trainingstag.“
    - In keinem dieser Fälle wird etwas geschrieben.
  - **Wenn das Setzen selbst scheitert:** Der Fehler geht über `s.muss`. Mit Antwort der Datenbank heißt die Meldung „Nicht gespeichert. Datum der Einheit sichern fehlgeschlagen: …“, ohne Antwort „Ergebnis unbekannt“. Davor ist nichts geschrieben.
  - **Am Ende setzt `datumSichern` beim Einheiten-Plan nichts mehr**, es gibt nur noch `true` zurück. Der Wochentags-Plan bleibt unverändert. `SaveResult.datumGesichert: false` gibt es deshalb nur noch beim Wochentags-Plan; der Doc-Kommentar sagt das jetzt.
  - **Freigabe nach einem Fehler.** `coreSave` ist jetzt eine Hülle um `speichereTag`, das bisherige `coreSave`. Die Aufrufer sind unverändert. `speichereTag` hält in `DatumsAnspruch` zwei Dinge fest: `vonHier` (das Datum war leer, und `is null` hat getroffen) und `vorDemDatum` (`s.erledigt.length` direkt vor dem ersten Schreiben am Datum). Freigegeben wird nur, wenn alles davon gilt:
    - dieser Aufruf hat das Datum gesetzt;
    - am Datum ist nichts gespeichert: Der Fehler kam vor dem ersten Schreiben am Datum, oder der erste solche Schritt scheiterte mit Antwort der Datenbank;
    - es steht noch dieses Datum. Die Freigabe ist `update({logged_date: null}).eq("id").eq("logged_date", logDate)`.

    Sonst bleibt das Datum, und `DATUM_SCHRITT` kommt vorn in `s.erledigt`. Die Meldung sagt dann „Teilweise gespeichert: Datum der Einheit sichern, …“. Das gilt auch, wenn die Freigabe selbst scheitert.
  - **Ein neuer Versuch unter demselben Datum geht immer.** Nach einer Freigabe trifft `is null`, wenn das Datum geblieben ist, trifft `eq`. Unter einem anderen Datum lehnt Regel 7 ab, wenn schon etwas gespeichert ist; das ist richtig.
- **Befund 5 (Klasse h): Der Satz ist jetzt wahr.**
  - **Neuer Wortlaut von Regel 7** (`src/lib/training/einheitDatum.ts`, sichtbare Änderung): „Nicht gespeichert: Diese Einheit ist inzwischen unter dem TT.MM.JJJJ gespeichert. Deine Eingaben stehen noch hier – schreib sie dir ab, bevor du die Seite verlässt oder neu lädst.“ Das Muster ist das des vorhandenen `PLAN_GEAENDERT`. Vorher: „… Deine Eingaben stehen noch hier.“ HG sieht den Satz an Gate B.
  - **Grenze benannt** im Kopf von Regel 7 (`einheitDatum.ts`) und im Kopf von `fruehererEntwurf` (`src/lib/training/entwuerfe.ts`, unter „GRENZEN“). Nach dem Verlassen, nach dem Neuladen oder wenn die Seite vom Server neu gezeichnet wird, steht die Einheit unter dem gesicherten Datum. Der Entwurf des abgelehnten Speicherns liegt dann nur noch auf dem Gerät: Er wird nicht angeboten (Regel 5, angeboten wird nur Früheres auf ungesicherten Einheiten), beim Abmelden mitgezählt und nach der Frist gelöscht.
  - **Nach einer Absage wird nicht mehr neu gezeichnet** (`neuZeichnenAusser` in `actions.ts`, in `saveDayLogs` und `saveDayLogsForPlayer`). **Vorher war der Satz vermutlich sofort falsch**, noch bevor jemand die Seite verließ. Next 14.2.35 schickt nach jedem `revalidatePath` in einer Aktion die neu gezeichnete aktuelle Seite mit, für jeden Pfad. Gelesen im Quelltext:
    - `node_modules/next/dist/server/web/spec-extension/revalidate.js:61-62` setzt `pathWasRevalidated = true` mit dem Kommentar „TODO: only revalidate if the path matches“.
    - `action-handler.js:321/534/625` setzt `skipFlight: !pathWasRevalidated`.

    Nach der Absage nach Regel 7 käme die Seite damit unter dem anderen Datum. Dann gilt ein neuer `key` (Tag:Datum, frontend 1), die Ansicht baut sich neu auf, und die Eingaben und die Meldung verschwinden vom Bildschirm. Im Browser ist das nicht gemessen. Jetzt gilt: Gibt `coreSave` `ok: false` zurück (jede Absage, alle stehen vor dem ersten Schreiben), wird nicht neu gezeichnet. Nach Erfolg oder einem geworfenen Fehler wird weiter neu gezeichnet. Das gilt für **jede** Absage, auch für `PLAN_GEAENDERT`, dessen Satz ebenfalls „stehen noch hier“ verspricht.
- **Tests, `scripts/test-einheit-datum.mjs`:**
  - **Die Attrappen wenden die Bedingungen jetzt selbst an.** `attrappe` (Teil B) kennt `is`, wendet `eq` und `is` beim Update von `training_days` auf `stand.tage` an und gibt mit `.select()` die getroffenen Zeilen zurück. `lebend` hat dasselbe bekommen (`is` in `passt`, Zeilen zurück nach `.select()`). `revalidatePath` zählt mit (`neuGezeichnet`).
  - **Neuer Teil I5:**
    - **Rennen in beide Richtungen.** Athlet unter gestern gegen Betreuer unter heute, und umgekehrt. `zwischendurch` ändert den Stand nach dem ersten Lesen des Tages und vor jedem Schreiben. Geprüft: Absage nach Regel 7 mit dem Datum des Siegers; geschrieben nur der Versuch des Setzens (0 Zeilen); kein Satz, keine Notiz, keine Dauer, kein Maximalwert, keine Wahl, Beginne unberührt; der Stand des Siegers zeichengleich; nicht neu gezeichnet.
    - **Gegenprobe ohne Rennen:** dieselbe Seite wird gespeichert. Das Datum wird vor dem ersten Satz gesetzt, mit `is null`, genau einmal; danach wird neu gezeichnet.
    - **Rennen unter demselben Datum:** Das Speichern geht weiter.
    - **Gesichert gelesen, dazwischen ein anderes Datum:** abgelehnt, die Bedingung ist `eq`.
    - **Fehler nach dem Setzen:**
      - mit Antwort: „Nicht gespeichert.“, Datum wieder leer, Freigabe mit `eq logged_date`, neu gezeichnet, neuer Versuch gelingt;
      - ohne Antwort: Datum bleibt, Meldung „Teilweise gespeichert: Datum der Einheit sichern. … unbekannt“, neuer Versuch gelingt;
      - ein Satz gespeichert, der zweite scheitert: Datum bleibt, danach lehnt Regel 7 ein anderes Datum ab;
      - die Freigabe scheitert: Datum bleibt, die Meldung nennt es;
      - Datum vom anderen Gerät, dann Fehler: nicht freigegeben.
    - **Runden je Speichern.**
  - **I4:** „Datum scheitert“ ist geteilt. Beim Einheiten-Plan ist das Ergebnis jetzt `ok: false` und nichts geschrieben, beim Wochentags-Plan wie bisher `datumGesichert: false`.
  - **Mechanisch:** Regel-7-Erwartungen über `regel7(de)`; Gegenprobe „Startsperre auch für Betreuer“ auf den neuen Text `wer: "betreuer" });`; Kopf von Teil I um I5 ergänzt.

Why:
- **Die Datenbank entscheidet, nicht das Lesen.** Nur ein Update mit Bedingung, das die Zeile zurückgibt, schließt die Lücke zwischen dem Lesen und dem Schreiben. Das Setzen muss **vor** dem ersten Satz stehen. Sonst stehen beim Verlierer schon Sätze unter einem Datum, das keine Seite liest. Genau das war der Befund.
- **Warum zwei Formen statt `.or(is.null, eq.X)`:** Mit `.or` weiß der Aufruf nicht, ob er das Datum gesetzt oder nur bestätigt hat. Ohne dieses Wissen hätte eine Freigabe nach einem Fehler auch das Datum eines anderen Geräts gelöscht, das unter demselben Datum schon gesichert hatte.
- **Warum überhaupt freigeben:** Der Wochenring zählt `logged_date` (`lib/week.wochenStand`, `trainingDay.ts`, `training/page.tsx`, `briefing/load.ts`). Ohne Freigabe stünde nach einem Fehler beim ersten Satz eine Einheit als trainiert da, ohne einen Satz. „Ohne Antwort“ bleibt das Datum. Dort ist offen, ob geschrieben wurde: freigegeben, aber doch geschrieben, ergäbe Sätze, die keine Seite zeigt. Ein neuer Versuch unter demselben Datum heilt beide Fälle.
- **Warum das Zurücknehmen der Beginne nicht nach vorn wandert** (das hätte die eine Runde gespart): Dann wäre die Sperre ath-pz7.20 schon weg, wenn danach die Absage nach Regel 7 kommt oder ein Satz scheitert. Der Betreuer könnte dann eine Übung entfernen, deren Eingaben ungespeichert auf dem Handy liegen.

Runden je Speichern:
- **Zählung:** wie in I3 (`mitRunden`, Abfragen in derselben Mikrotask-Welle = eine Runde). Gemessen gegen den lebenden Stand. Vorher = Aktionsdatei von efef2cb auf einer Kopie (`runden-vorher.mjs`), nachher = Worktree. Zweimal dieselbe Zählung, ein Lauf.

  | Weg | vorher (efef2cb) | nachher |
  |---|---|---|
  | Athlet, Einheiten-Plan, ungesichert | 8 | 9 |
  | Betreuer, Einheiten-Plan (mit Dauer) | 10 | 10 |
  | Athlet, Wochentags-Plan | 5 | 5 |

- **Athlet +1:** das Setzen vor dem ersten Schreiben (Begründung oben). **Betreuer gleich:** Das Setzen am Ende entfällt, und mit ihm die letzte Runde. Nur im Rennen kommt eine Lese-Runde dazu.
- **Seiten:** unverändert. `check.mjs ladezeit` ist grün; die Ratsche zählt Seiten, nicht Aktionen.

Andere Schreiber von `logged_date` (Grep `logged_date` über `src` und `supabase/migrations`, vollständig):
- **Schreiber in `src`:** nur `src/app/training/actions.ts`, und zwar drei Stellen:
  1. das neue bedingte Setzen beim Einheiten-Plan;
  2. die neue bedingte Freigabe in `coreSave`;
  3. **Wochentags-Plan, `datumSichern`**: `update({ logged_date: heute }).eq("id", dayId)`, wenn `anyContent && tag.logged_date == null`. **Gleiche Form** (geprüft am Gelesenen, geschrieben ohne Bedingung). Speichern zwei Geräte über Mitternacht, gewinnt das spätere Datum als „erfasst“-Vermerk. Beim Wochentags-Plan hängt das Datum der Seite nicht an `logged_date` (`dateForDay`). Gezählt wird nur „gesetzt ja/nein“, also gehen keine Sätze verloren. **Vorschlag: Befund Klasse h** (Begründung: Es wird nur der Tag des Vermerks überschrieben, nie Daten; erreichbar nur über Mitternacht). Größe S: `.is("logged_date", null)` anhängen, keine neue Runde. Nicht gemacht (Umfang).
- **Leerer:** keiner außer der neuen Freigabe. Kein `update` an `training_days` sonst setzt die Spalte; neue Tage (Planeditor, `ensureRollingWeeks`) beginnen mit `null`.
- **Migrationen:** `0031` legt die Spalte an, `0118` nennt sie nur im Kommentar. Kein Trigger, keine Funktion schreibt sie.
- **Leser** (unverändert): `lib/trainingDay.ts`, `app/training/page.tsx`, `app/admin/live/page.tsx`, `lib/briefing/load.ts`, `lib/training/beginnServer.ts`, `lib/week.ts`, `lib/training/einheitDatum.ts`.

Evidence:
- `npx tsc --noEmit`: sauber.
- `node scripts/test-einheit-datum.mjs`: `einheit-datum: 471 Prüfungen bestanden (TZ=System).`, ebenso `TZ=UTC`: `471 Prüfungen bestanden (TZ=UTC).` Vorher waren es 436. Die Zeilen „Server-Action fehlgeschlagen: …“ gehören zu gewollten Fehlerfällen.
- `node scripts/check.mjs einheit-datum` / `entwuerfe` / `ladezeit` / `beginn`: je `GRUEN – tsc und 1 Testskripte` (beginn: 2).
- `node scripts/check.mjs -q` einmal am Ende: `GRUEN – tsc und 139 Testskripte (369.5 s)`.
- **Mutanten** (Scratch `mutanten-2.mjs`, `mutanten-2.json`, Ausgabe `mutanten-2-lauf.txt`):
  - Kopie in `kopie/`, der Worktree wurde nur gelesen. Die Vorhersagen standen in der JSON, bevor der Lauf begann. Je Mutante genau eine Ersetzung mit genau einem Treffer; Datei danach wiederhergestellt und verglichen.
  - Grundlauf heil: exit 0, 0 FAIL. Schluss: `17 Mutanten, 0 anders als vorhergesagt`, alle gleich im ersten Lauf.

  | ID | Mutation | rot (Auszug, gelesen) |
  |---|---|---|
  | B1 | Datum ohne jede Bedingung | beide Rennen: Absage, „kein Satz …“, „Sieger unberührt“; „bedingt (is null)“; „gesichert gelesen, zwischendurch …“ |
  | B2 | ohne `is null` | beide Rennen (Absage, kein Satz, Sieger unberührt) |
  | B3 | ohne `eq` | „gesichert gelesen, zwischendurch anderes Datum“, „(eq)“ |
  | B4 | frische Regel 7 übergangen | beide Rennen: „abgelehnt nach Regel 7“ (der Ersatzsatz kommt) |
  | B5 | 0 Zeilen gilt als gesetzt | beide Rennen: „kein Satz …“, „Sieger unberührt“ |
  | B6 | nie freigeben | „Datum wieder leer“, Meldung „Nicht gespeichert“ |
  | B7 | Freigabe ohne `eq logged_date` | „freigegeben nur, solange dort noch dieses Datum steht“ |
  | B8 | freigeben, auch wenn nicht von hier | „Datum vom anderen Gerät, dann Fehler: nicht freigegeben“ (dazu 7 Lesefehler-Fälle in E/H/I4) |
  | B9 | freigeben trotz Geschriebenem | „erster Satz gespeichert, zweiter scheitert: Datum bleibt“, „Fehler ohne Antwort: Datum bleibt“ |
  | B10 | ohne Antwort wie mit Antwort | „Fehler ohne Antwort: Datum bleibt“ |
  | B11 | Marke `vorDemDatum` nie gesetzt | wie B9 |
  | B12 | nach Absage doch neu zeichnen | beide Rennen: „nach der Absage nicht neu gezeichnet (Befund 5)“ |
  | B13 | nie neu zeichnen | „nach dem Erfolg …“, „nach dem Fehler neu gezeichnet“ |
  | B14 | altes Setzen am Ende zusätzlich | „das Datum genau einmal geschrieben“, „Runden je Speichern“ |
  | B15 | Satz ohne Grenze | I1, I4 und I5 Regel 7 |
  | B16 | Setzen nur im Athletenweg | Rennen „Betreuer … verliert“ (Absage, kein Satz, Sieger unberührt) |
  | B17 | `vonHier` nie gesetzt | „Datum wieder leer“, „Freigeben scheitert …“ |

- **Was die Tests nicht belegen:**
  - Dass PostgREST das `update … is … select` wirklich als ein bedingtes Statement ausführt. Die Attrappe wendet dieselbe Bedingung an. Belegen würde es ein Lauf gegen die lokale Datenbank (nicht erlaubt in diesem Durchgang).
  - Dass Next nach einer Absage ohne `revalidatePath` wirklich nicht neu zeichnet, und dass es vorher neu zeichnete. Beides ist aus dem Quelltext von next 14.2.35 gelesen, nicht im Browser gesehen.
- **Nicht gelaufen:** `next build` (Brief; `.next` nicht angefasst), Datenbank, Browser. **Achtung für die Messung des Leads:** Der Bau, gegen den gerade gemessen wird, enthält diese Änderung an `actions.ts` noch nicht.

Questions raised:
- **An den Lead / frontend 2 (kein Blocker):**
  - **`router.refresh` nach dem Wechsel einer Übung** (`TrainingDayView.tsx:2785`, `:3575`) zeichnet die Seite ebenfalls neu. Nach einer Absage nach Regel 7 baut sich die Ansicht dann unter dem gesicherten Datum neu auf, und die Eingaben sind vom Bildschirm. Das ist im Kopf von Regel 7 als Grenze benannt. Der Satz sagt „bevor du die Seite verlässt oder neu lädst“; ein Neuzeichnen durch einen Übungswechsel deckt er nicht wörtlich ab. Ob frontend das ändert (etwa: nach einer Absage nach Regel 7 kein `refresh`, oder der Hinweis sagt es), entscheidet der Lead. Das liegt nicht in meinen Pfaden.
  - **Device-Schritt 14** (Betreuer speichert dazwischen, dann der Athlet) prüft jetzt genau den Satz: Meldung und Eingaben müssen nach der Absage stehen bleiben, ohne dass die Ansicht neu aufgebaut wird. Dafür muss neu gebaut werden.
  - **Ein echtes Rennen** (zwei Geräte innerhalb eines Speicherns) lässt sich im Browser kaum treffen. Die Kontrolle dafür ist I5.
- **Datenschutz:** Alle Fixtures sind synthetisch. Es kommen keine neuen Gesundheitswerte in Meldungen oder Logs: Das Server-Protokoll bleibt bei Vorgang und Code (`guard`), die Meldungen nennen Schritte und Daten, keine Werte.
- **Offen, benannt (Befund-Vorschlag Klasse h):** Die Freigabe kann ein Speichern eines zweiten Geräts unter **demselben** Datum treffen. Dafür muss das zweite Gerät speichern, nachdem dieser Aufruf das Datum gesetzt hat und bevor er scheitert. Dann stehen dessen Sätze ohne `logged_date`, und die Seite zeigt die Einheit unter heute. Begründung h: Es braucht zwei Speichern derselben Einheit unter demselben Datum innerhalb eines Speicherns **und** einen Fehler im ersten; ein Speichern danach unter demselben Datum setzt es wieder; es gehen keine Daten verloren. Größe M: Ein Zähler oder Besitzer des Datums bräuchte eine Migration (storage). Benannt im Kopf von `coreSave`.
- **Vorschlag ARCHITEKTUR.md (docs-Durchgang):** In der Zeile zu `einheitDatum`/Regel 7 ergänzen: „gleichzeitiges Speichern entscheidet das bedingte Setzen in `coreSave` (`speichereTag`, vor dem ersten Schreiben)“.
- **Vorschlag `docs/fehlerarchiv.md`:** eine Zeile „ath-9bs, critical Runde 1: Regel 7 als Prüfen-dann-Schreiben, `logged_date` erst am Ende und ohne Bedingung gesetzt; zwei Speichern unter zwei Daten bestanden beide“. Familie: Prüfwerkzeug ohne Zähne bzw. Oberfläche mit Sperre verwechselt, nach Wahl des docs-Durchgangs. Dazu eine zweite Zeile „Satz ‚Deine Eingaben stehen noch hier‘ versprach mehr, als die Seite hielt (`revalidatePath` zeichnet die aktuelle Seite neu)“, Familie Behauptung statt Rechnung.

Blockers: keine.

Blocked tool calls: keine. Hinweis: Mit `git show HEAD:src/app/training/actions.ts > …/backend/actions-vorher.ts` habe ich die Fassung von efef2cb in den Scratch gelegt (Umleitung auf einen festen Dateinamen im Scratch), für die Vorher-Zählung der Runden.

Scratch-Artefakte (`/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-9bs/backend/`):
- dieser Bericht `backend-2.md`;
- `mutanten-2.mjs`, `mutanten-2.json`, `mutanten-2-lauf.txt`;
- `runden-vorher.mjs` und `actions-vorher.ts`;
- `kopie2/` (Kopie für die Vorher-Zählung, mit der Aktionsdatei von efef2cb, `node_modules` als Symlink);
- `lauf-1.txt` bis `lauf-3.txt` und `lauf-utc.txt`.

`kopie/` aus backend 1 ist mit dem heutigen Stand überschrieben. Im Worktree liegen nur die vier geänderten Dateien (`git status`: `scripts/test-einheit-datum.mjs`, `src/app/training/actions.ts`, `src/lib/training/einheitDatum.ts`, `src/lib/training/entwuerfe.ts`). Es ist nichts committet; `src/components/**` und die Seiten habe ich nicht angefasst.

## Frontend report — ath-9bs (frontend 2: critical 1, Befunde 2 bis 4; Überschrift bei 375x667; Neuzeichnen beim Übungswechsel)

Did:
- **1. Verwerfen über den Hinweis gibt die Sperre frei** (Befund 2, Klasse a). `TrainingDayView.tsx`, `angebotVerwerfen`:
  - Nach `entwurfEntfernen([jetzt.schluessel])` und nur im Meldemodus (`beginnMeldet`) ruft es `beginn.current?.zuruecknehmen(frei, …)`.
  - `frei` sind die Übungen des Tages **des Angebots**. Neu in `nachtrag.ts`: `uebungenDesAngebots({ angebot, dayId, uebungenHier, vorwoche })`.
    - Angebot dieses Tages: die Übungen der Seite ohne Warm-up (`beginnTag()`).
    - Angebot der Vorwoche: `datumLage.vorwoche.uebungen`, alle Kennungen. Warm-ups tragen keinen Beginn, ein Zurücknehmen schadet ihnen nicht.
    - Sonst: `[]`, es wird nichts zurückgenommen.
  - **Nichts vom Heutigen:**
    - Bei der Vorwoche ist das zweite Argument `[]`. Deren Kennungen sind andere als die der Seite.
    - Beim eigenen Tag meldet das zweite Argument neu, was auf der Seite jetzt noch begonnen ist (`begonneneUebungen` mit dem Stand von jetzt, wie in `handleSave`). Der Hinweis steht nur ohne Eingabe (`zeigeAngebot`), die Liste ist also leer. Sie schützt, was während der Rückfrage eingetragen wird.
  - **Auch bei wartender Schlange:** `zuruecknehmen` streicht, was für diese Übungen noch ungeschickt als Meldung wartet (`beginnWarteschlange.ts:436`), und schickt sofort (`planen(true)`).
  - Gegenprobe: `scripts/test-nachtrag.mjs`, Teil A (6 Prüfungen zu `uebungenDesAngebots`) und Teil B W3b (5 Quelltext-Gegenproben).
  - Ich habe `const stand = beginnStand.current;` eingeführt statt `beginnStand.current.form` ein zweites Mal zu schreiben. Sonst traf die vorhandene Gegenprobe S11 aus `test-beginn-warteschlange.mjs` (ersetzt den ersten Treffer von `form: beginnStand.current.form,`) meine Zeile statt `handleSave` und blieb grün. Das war im ersten `check.mjs beginn`-Lauf rot, siehe Evidence.
- **2. Überschrift des Hinweises bei 375x667** (`modus/Start.tsx`, Ursache: `justify-end` bei Inhalt höher als der Kasten, der Überstand liegt oben und ist nicht rollbar):
  - Ohne Hinweis ist die Klasse zeichengleich wie vorher (`flex min-h-0 flex-1 flex-col justify-end gap-4 py-4`), die Startseite ändert sich nicht.
  - Mit Hinweis: `flex min-h-0 flex-1 flex-col gap-4 py-4 -mx-4 overflow-y-auto px-4`, und der Hinweis steht in `<div className="mt-auto shrink-0">`.
    - `mt-auto` am ersten Kind legt den Inhalt wie `justify-end` ans Ende, wenn Platz ist. Gibt es keinen, liegt der Überstand unten, und der Kasten scrollt.
    - Beim Öffnen steht der Hinweis (Titel und beide Tasten) oben im Bild.
    - „Los geht’s“ liegt unter dem Kasten und bleibt im Bild.
    - `-mx-4 px-4`: `overflow-y: auto` schneidet auch seitlich ab. So behalten die Schatten der Karten ihren Platz, und der Inhalt steht an derselben Stelle.
  - Nur Tailwind-Klassen und vorhandene Bausteine, keine neue Schriftgröße.
  - **Nicht gemessen, Browser:** ob bei 375x667 mit Warm-up Titel, „Weitermachen“ und „Verwerfen“ ohne Scrollen im Bild stehen. Gerechnet habe ich es nicht. Es hängt vom Hinweis (rund 100 bis 120 px nach frontend 1) und vom Kopf der Seite ab. Selbst wenn es knapp wird, ist alles durch Scrollen erreichbar.
- **3. „X von Y Einheiten diese Woche“** (Befund 3, Klasse h). `modus/Abschluss.tsx` bekommt die Prop `wocheWort` (Vorgabe „diese Woche“), für die Zeile **und** die Beschriftung des Rings (`aria-label`). Das Wort rechnet neu `wocheWort({ logDate, heute })` in `nachtrag.ts`:
  - Dieselbe Woche (Montag über `lib/kalender.mondayOf`): „diese Woche“.
  - Andere Woche: „in der Woche vom 21.12.“ (Montag der Woche der Einheit).
  - Datum oder Tag des Servers unbekannt oder kein Kalenderdatum: „in dieser Planwoche“. Das stimmt immer und ist kein stiller Ersatzwert für „diese Woche“.
  - **Quelle:** `logDate` (das Datum, unter dem die Einheit steht, vom Server) und `datumLage.heute` (`heuteBerlin()` des Servers). Es gibt keine neue Wochenregel und keine neue Abfrage. Der Server liefert kein „laufende Planwoche“, deshalb gibt es keine bessere Quelle ohne Änderung in `lib/trainingDay` (backend).
  - `logDate` bleibt nach dem Speichern und dem `router.replace` auf die Einheit ohne Wunschdatum dasselbe (= `logged_date`). Das Wort stimmt also auch, nachdem `wunschdatumGilt` auf `false` gefallen ist.
  - **Grenze, benannt** (Kopf von `nachtrag.ts`): Eine Einheit einer früheren Planwoche, die ohne Wunschdatum unter heute gespeichert wird (das ging schon vor ath-9bs), sagt weiter „diese Woche“, während der Ring ihre Planwoche zählt. Das ist nicht neu. Richtig lieferte es nur der Server, durch Planwoche der Einheit gegen laufende Planwoche (`currentWeekForPlan`). Vorschlag: eigener Befund, Klasse h, Größe S, backend: `woche.laufend: boolean`.
- **4. Eingabe sperren, solange der Weg nach dem Verwerfen läuft** (Befund 4, Klasse h):
  - `const eingabeGesperrt = wegLaeuft && gehtWeg.current;` (`gehtWeg` ist nur beim Verwerfen unter altem Datum gesetzt).
  - `sperre = eingabeGesperrt ? { inert: "" } : {}`, gespreizt auf beide Wurzeln: den Dialog des Trainingsmodus und die Erfassung des Betreuers.
  - `inert` sperrt Tippen, Tasten und Fokus der ganzen Ansicht. React 18 kennt `inert` nicht als Eigenschaft, daher als Attribut mit Text.
  - Endet der Weg ohne Wechsel (Fehler), ist `wegLaeuft` wieder `false` und alles geht wieder. Der vorhandene Effekt setzt `gehtWeg` zurück.
  - Bei „Zu heute“ und „Weitermachen“ wird nicht gesperrt: Dort schreibt der Entwurf-Effekt weiter, es geht nichts verloren.
- **5. Neuzeichnen beim Übungswechsel nach einer Absage nach Regel 7: kein Code geändert.** Es gibt keinen kleinen Weg.
  - Die Aktionen zum Wechsel (`setExerciseSelection`, `…ForPlayer`, `actions.ts:111` und `:128`) rufen bei Erfolg selbst `revalidatePath`. In Next 14.2.35 schickt jedes `revalidatePath` einer Aktion die neu gezeichnete aktuelle Seite mit.
    - Belegt aus dem Quelltext von next, gelesen: `node_modules/next/dist/server/web/spec-extension/revalidate.js:62` setzt `pathWasRevalidated = true`, und `app-render/action-handler.js:321`, `:534` und `:625` lassen den Flug nur ohne diesen Schalter weg.
    - Das hat backend 2 dort auch gefunden.
  - Das `router.refresh()` an den beiden Stellen (`TrainingDayView.tsx` 2785 Erfassung, 3575 Trainingsmodus; Zeilen in der heutigen Datei: je Stelle nach „Auch nach einem Fehler neu laden“) kommt zu dem Neuzeichnen der Aktion dazu. Es ist nur der Weg bei einem **Fehler** der Aktion: Dort wird nicht revalidiert, und `refresh` zeigt, was wirklich gilt. Wegzulassen würde nur den Fehlerweg ändern, nicht den Erfolgsweg, um den es geht, und ihm die ehrliche Anzeige nehmen.
  - Um das Neuzeichnen nach dem Erfolg zu verhindern, müsste die Aktion es lassen (backend, `actions.ts`) oder die Ansicht müsste über den `key` der Seite hinweg Zustand halten. Beides ist nicht klein.
  - **Was der Athlet (oder Betreuer) sieht:**
    - Auf einer Ansicht unter heute, deren Speichern nach Regel 7 abgelehnt wurde (Einheit inzwischen unter einem anderen Datum gesichert), wechselt er eine Übung.
    - Die Seite zeichnet sich neu unter dem gesicherten Datum (neuer `key`, Tag und Datum). Die Ansicht baut sich auf, und die abgelehnte Eingabe und die Meldung verschwinden vom Bildschirm.
    - Der Wechsel selbst gilt.
    - Die abgelehnte Eingabe liegt noch als Entwurf unter `…:<Tag>:<heute>` auf dem Gerät. Sie wird nicht angeboten (Regel 5), zählt aber bei der Frage vor dem Abmelden, bis zur Frist von 7 Tagen. Das steht als Grenze im Kopf von Regel 7 und von `fruehererEntwurf` (backend 2). Der Satz „bevor du die Seite verlässt oder neu lädst“ deckt den Übungswechsel nicht wörtlich ab. Vorschlag: den Satz oder die Grenze um „oder eine Übung wechselst“ ergänzen (backend, Wortlaut, HG sieht ihn am Gate B).

Why:
- Zu 1: Befund 2 ist ein Fehler der Rückseite des Hinweises: „Zu heute“ lässt die Sperre bewusst stehen (der Entwurf ist offen), „Verwerfen“ löscht den Entwurf und muss sie danach lösen. Der Weg über die Seite (`discardDraft`) tat das schon, der Weg über den Hinweis nicht. Zurückgenommen wird nur der Tag des Angebots, weil dort die Beginne des Entwurfs lagen. Heutiges bleibt über die Neumeldung des Stands von jetzt unberührt.
- Zu 2: `mt-auto` statt `justify-end`, weil beide denselben Ort ergeben, wenn Platz ist, und nur `mt-auto` den Überstand nach unten legt. Beides nur mit Hinweis zu ändern hält den Startbildschirm ohne Hinweis gleich (Auftrag).
- Zu 3: Die Woche kommt aus Datum der Einheit und Tag des Servers, die schon da sind. Die Zählung (Planwoche) bleibt, wie sie ist: Sie war richtig, nur ihre Beschriftung nicht.
- Zu 4: `inert` statt eines Zustands je Eingabefeld, weil es genau „keine Eingabe“ sagt und die Tasten der Hinweise (schon `disabled`) mit einschließt.
- Zu 5: siehe oben. Eine kleine Änderung, die das Neuzeichnen nach Erfolg verhindert, gibt es auf der Seite der Ansicht nicht.

Evidence:
- `npx tsc --noEmit`: sauber (zuletzt nach der letzten Codeänderung).
- `node scripts/check.mjs nachtrag`: `GRUEN – tsc und 1 Testskripte`. `test-nachtrag.mjs`: `GRUEN test-nachtrag: 151/151` (vorher 117; neu: 16 Prüfungen in Teil A, in Teil B W3b, W10, W11, W12 mit je Gegenproben).
- `node scripts/check.mjs entwurf`: `GRUEN – tsc und 2 Testskripte`. `node scripts/check.mjs design`: `GRUEN – tsc und 2 Testskripte` (die Ratsche steigt nicht, keine neue `text-[…px]`).
- `node scripts/check.mjs beginn`:
  - **Erster Lauf rot:** `test-beginn-warteschlange.mjs` 183/184, Gegenprobe „S11 die Neumeldung nach dem Speichern liest den Stand vor dem await“ blieb grün. Meine neue Zeile `form: beginnStand.current.form,` stand vor der in `handleSave`, und die Gegenprobe ersetzt den ersten Treffer.
  - **Behoben** mit `const stand = beginnStand.current;` (siehe oben). **Zweiter Lauf:** `GRUEN – tsc und 2 Testskripte`.
  - Die Gegenprobe selbst habe ich nicht angefasst. Sie bleibt fragil gegen eine zweite Zeile desselben Wortlauts. Das ist ihr Eigentum, hier nur benannt.
- `scripts/stack-env.sh npx next build` (einmal, nach tsc und den Tests, ohne Server): kompiliert, 72 Seiten, kein Fehler. Route-Tabelle gelesen: `/training/[dayId]` 203 B, First Load JS 146 kB; `/admin/live/[dayId]` 2.46 kB, 148 kB. Beides ist zahlengleich mit dem Bau von frontend 1, also keine Änderung durch diesen Durchgang. Danach habe ich nur noch einen Kommentar in `nachtrag.ts` ergänzt (Grenze zu `wocheWort`) und `check.mjs nachtrag` noch einmal laufen lassen (grün). Ein zweiter Bau lief nicht.
- **Mutanten** (Scratch `mutanten-2.mjs`, Ausgabe `mutanten-2-lauf.txt`):
  - Kopie `kopie2/` mit `src` und dem Testskript, `node_modules` verlinkt. Je Mutante genau eine Ersetzung mit genau einem Treffer, danach das Testskript der Kopie und die Datei wiederhergestellt. Die Vorhersage steht in der Mutantenliste (Spalte „erwartet“: die Namen der Prüfungen, die rot werden müssen), **bevor** das Skript lief.
  - Grundlauf heil: exit 0, 0 FAIL-Zeilen, `151/151`. Schluss: **`23 Mutanten, 0 anders als vorhergesagt`**. Nach allen Mutanten: Kopie heil, exit 0. Der Lauf wurde zweimal gemacht: der erste vor der Umbenennung `stand`, der zweite danach (mit angepasster Mutante S2), beide wie vorhergesagt.
  - Alle gelesen, nicht nur exit: Jede der erwarteten Zeilen kam, z. B. N6 (Woche nach Monat verglichen) wird rot an „Jahreswechsel, Sonntag zu Montag“ und „dieselbe Woche über den 1. Januar“.

  | ID | Mutation | rot (Auszug) |
  |---|---|---|
  | N1 | eigener Tag gibt nichts frei | „Freigabe: Entwurf dieses Tages“ |
  | N2 | Vorwoche gibt die Übungen der Seite frei | „Freigabe: Entwurf der Vorwoche“ |
  | N3 | fremder Tag gibt die Seite frei | „… unbekannten Tages“, „Vorwoche nennt der Server nicht“ |
  | N4 | Antwort ist die Liste der Lage (keine Kopie) | „die Antwort ist eine Kopie“ |
  | N5 | Wort immer „diese Woche“ | „Nachtrag vom Sonntag am Montag“, „Jahreswechsel“, „zwei Wochen zurück“ |
  | N6 | Woche nach Monat verglichen | „Sonntag am Montag“, „Jahreswechsel, Sonntag zu Montag“, „über den 1. Januar“ |
  | N7 | unbekannt sagt „diese Woche“ | drei „unbekannt“-Fälle |
  | N8 | zeigt das Datum der Einheit statt des Montags | „Woche vom 21.12.“ |
  | N9 | vergleicht mit dem Tag statt der Woche | „Dienstag, Nachtrag vom Montag“, „Samstag am Sonntag“ |
  | S1 | Verwerfen ohne Zurücknehmen | W3b „nimmt … nicht zurück“ |
  | S2 | Zurücknehmen auch für den Betreuer | W3b „nicht an beginnMeldet gebunden“ |
  | S3 | Heutiges nicht neu gemeldet | W3b „meldet nicht neu“ |
  | S4 | gibt alle Übungen der Seite frei | W3b „nicht die Übungen des Angebots“ |
  | S5 | Kasten scrollt nicht | W10 „scrollt nicht mit Hinweis“ |
  | S6 | `justify-end` auch mit Hinweis (der alte Fehler) | W10, dazu „justify-end … nicht genau einmal“ |
  | S7 | Hinweis ohne `mt-auto` | W10 „nicht über mt-auto“ |
  | S8 | ohne Hinweis `justify-center` | W10 „sieht ohne Hinweis anders aus“ |
  | S9 | Zeile mit festem Text | W11 Abschluss |
  | S10 | Ring-Beschriftung fest | W11 Abschluss |
  | S11 | `heute` = `logDate` | W11 „das Wort kommt nicht aus wocheWort“ |
  | S12 | Sperre auch bei „Zu heute“ | W12 „wegLaeuft UND gehtWeg“ |
  | S13 | Erfassung ohne Sperre | W12 „nicht an beiden Darstellungen“ |
  | S14 | falsches Attribut | W12 „sperre setzt nicht inert“ |
- **Was die Tests nicht belegen** (Text, nicht Verhalten, wie bei frontend 1; der Teil A prüft Verhalten der reinen Funktionen):
  - Dass `inert` im Browser Tippen auf iPhone und iPad sperrt und beim Fehler wieder freigibt, und ob `isPending` bis zum Ende des Wechsels `true` bleibt.
  - Dass der Kasten im Start bei 375x667 mit Warm-up scrollt, der Hinweis oben im Bild steht und ohne Hinweis alles wie vorher aussieht.
  - Dass ein Verwerfen über den Hinweis die Beginne wirklich löst. Das zeigt nur der Server (`training_starts`) und das Zusammenspiel mit der Schlange im Browser.
  - Dass ein Neuzeichnen der Seite nach Mitternacht oder nach dem Wechsel einer Übung so verläuft, wie in Punkt 5 beschrieben. Das ist aus dem Quelltext von next gelesen.
- **Nicht gelaufen:** die ganze Suite (nur die vier gefilterten Läufe plus `nachtrag`), Browser, Datenbank, `angriffe.mjs`.

Browser-Schritte für den Lead (neu oder geändert gegenüber frontend 1):
1. **375×667 mit Warm-up im Plan, Entwurf von gestern:** Der Titel des Hinweises, „Weitermachen“ und „Verwerfen“ stehen beim Öffnen im Bild (y ≥ 0); der Kasten rollt; „Los geht’s“ steht unten im Bild; kein Überlauf nach rechts, Schatten der Karten nicht abgeschnitten. Gegenprobe: ohne Hinweis (kein alter Entwurf) sieht der Start aus wie vor ath-9bs (Pixelvergleich oder Maße der Kästen).
2. **Befund 2, Weg wie bei der Messung:** Weitermachen → Satz tippen → Zu heute → Hinweis → Verwerfen → Ja, verwerfen: Es bleibt **kein** Beginn stehen (Betreuer sieht „begonnen“ nicht). Dann derselbe Weg mit der Vorwochen-Einheit (Montag, Sonntagstraining). Dann: Hinweis steht, auf der Seite von heute wurde vorher etwas eingetragen (z. B. nach der Rückfrage getippt): der Beginn von heute bleibt.
3. **Befund 3:** Nachtrag der Vorwoche speichern: „1 von 3 Einheiten in der Woche vom 21.12.“ (Zeile unter dem Ring); Training von heute: unverändert „… diese Woche“; Nachtrag innerhalb derselben Woche (Dienstag, Montag nachtragen): „diese Woche“.
4. **Befund 4:** Verwerfen unter altem Datum (☰ → Verwerfen) bei langsamem Netz (gedrosselt): Während der Wechsel läuft, lässt sich nichts tippen (Taste, Feld, Fokus). Schlägt der Wechsel fehl (Netz aus): alles geht wieder.
5. **Punkt 5, Messung:** Seite unter heute offen lassen, Betreuer sichert die Einheit unter einem anderen Datum, Athlet speichert (Absage, Meldung und Eingabe stehen), dann Übung wechseln: Erwartet wird, dass die Seite sich neu zeichnet (siehe oben). Wenn nicht: die Aktion zeichnet doch nicht neu, und dann wäre `router.refresh` die einzige Ursache und ein Auslassen im Erfolgsfall eine Option.

Questions raised:
- **Punkt 3, eine Quelle ohne Server-Feld:** Ich habe Datum der Einheit und Tag des Servers verglichen, statt von backend ein Feld „laufende Planwoche“ zu verlangen. Ist das dem Lead recht, oder soll `lib/trainingDay` `woche.laufend` liefern (Größe S, löst auch die benannte Grenze)? Meine Annahme: recht, bis es den Befund gibt.
- **Punkt 5:** Soll der Satz in Regel 7 („… bevor du die Seite verlässt oder neu lädst“) um den Übungswechsel ergänzt werden? Das ist Wortlaut für HG am Gate B und liegt bei backend, nicht bei mir.
- Datenschutz: nichts Neues. Keine Gesundheitswerte in Meldungen, Adressen oder Logs. Alle Fixtures in `test-nachtrag.mjs` sind synthetisch.

Blockers: keine.

Blocked tool calls: keine. Hinweis: Mit `node -e` habe ich Ersetzungen in `scripts/test-nachtrag.mjs` (eigene Datei) und in meinen Scratch-Skripten gemacht und ein Patch-Skript `patch-test.mjs` im Scratch laufen lassen, das die Gegenproben in `test-nachtrag.mjs` einfügte. Kein Wächter hat abgelehnt. Ein `cd` in den Scratch-Ordner hat einmal das Arbeitsverzeichnis verschoben (`npx tsc` lief dort ins Leere: „This is not the tsc command you are looking for“); ich bin mit `cd` in den Worktree zurück und habe den Lauf wiederholt.

Stand der Dateien (nichts committet): geändert `src/components/training/TrainingDayView.tsx`, `src/components/training/modus/Start.tsx`, `src/components/training/modus/Abschluss.tsx`, `src/components/training/nachtrag.ts`, `scripts/test-nachtrag.mjs`. Neu im Worktree: nichts. Scratch (`/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-9bs/frontend/`): `frontend-2.md` (dieser Bericht), `mutanten-2.mjs`, `mutanten-2-lauf.txt`, `patch-test.mjs`, `kopie2/` (Kopie für die Mutanten, `node_modules` verlinkt). `.next/` stammt vom Bau und ist ignoriert.

Vorschlag Dokumentation (docs-Durchgang): `ARCHITEKTUR.md`, Zeile zu `components/training/nachtrag`: `uebungenDesAngebots` (welche Beginne ein verworfenes Angebot löst) und `wocheWort` (Wort im Abschluss: Woche der Einheit gegen heute). `docs/aenderungen.md`: keine eigene Zeile nötig (Teil von ath-9bs). `docs/fehlerarchiv.md`: eine Zeile „ath-9bs, critical Runde 1, Befund 2: Verwerfen über den Hinweis löste die Sperre nicht, nur das Verwerfen auf der Seite (halb umgestellt)“; „Überschrift bei y = -32: `justify-end` bei Überstand“ (Aussehen nicht geprüft, vom Lead gemessen).

Vorschläge Beads (Lead): Befund Klasse h, backend, Größe S: `woche.laufend` von `lib/trainingDay` (Planwoche gegen laufende), damit „diese Woche“ auch für Einheiten einer früheren Planwoche stimmt, die unter heute gespeichert werden. Befund Klasse h: `test-beginn-warteschlange.mjs` Gegenprobe S11 ersetzt den ersten Treffer eines Textes, der in `TrainingDayView` nur einmal vorkommen darf; eine zweite gleiche Zeile macht sie still wirkungslos.

### Device check, Runde 2
**Lead, Browser, Stand 436e59b, 28.12.2026 (Montag), 14 Fälle, alle wie erwartet** (`evidence/ath-9bs/browser.mjs`, `browser-nachher.txt`):
- 375×667: Überschrift bei y = 85 (vorher -32), Inhalt rollbar.
- Verwerfen über den Hinweis lässt 0 Beginne stehen, für den eigenen Tag und für die Vorwoche.
- Vorwoche: „in der Woche vom 21.12.“ statt „diese Woche“.
- Absage nach Regel 7: Meldung und Seite bleiben stehen.
- Zwei Geräte speichern gleichzeitig unter zwei Daten, 4 Läufe gegen die lokale Datenbank: Sätze nur unter dem Datum der Einheit, genau ein Entwurf bleibt.
- Eingabesperre beim Wechsel nach dem Verwerfen: mit angehaltener Anfrage gesperrt, danach frei. Der erste Lauf war rot, weil der Browser die Zielseite schon im Speicher hatte und ohne Anfrage wechselte; Messaufbau geändert.

Nicht gemessen: Sperre nach gescheitertem Wechsel (Netz aus), Übungswechsel nach einer Absage (benannte Grenze), Speichern am iPad unter dem alten Datum, echtes iPhone (ath-pz7.22).
Beobachtung (h): Nach der Absage steht „Erneut speichern“ da, obwohl es unter diesem Datum nicht gelingen kann.

## Critical review — ath-9bs
Reviewing: diff at 436e59b (`git diff efef2cb..HEAD`, nur die Korrekturen aus Runde 1), depth standard, round 2
Verdict: pass

Findings:
  - `src/app/training/actions.ts:893-902` (`setWarmupDone`), mit `modus/Start.tsx:102` — **outside the list** — Problem: Der Warm-up-Haken schreibt `warmup_completions` unter dem `logDate` der Seite. Er setzt das Datum der Einheit nicht und fragt Regel 7 nicht. Seit dem Wunschdatum kann dieselbe ungesicherte Einheit unter zwei Daten offen sein. Ein Haken unter dem einen Datum steht dann neben einem Speichern unter dem anderen. Die Seite liest den Haken nur unter `log_date = logDate` (`trainingDay.ts:153-157`) und zeigt dann „Warm-up abschließen“, obwohl er gesetzt war. · Trigger: Seite von heute mit Hinweis, „Warm-up abschließen“ tippen (der Knopf steht im Start unter dem Hinweis), dann „Weitermachen“ und unter gestern speichern. Oder umgekehrt: unter gestern abhaken, „Zu heute“, unter heute speichern. · Fix: entweder als benannte Grenze in den Kopf von `nachtrag.ts` bzw. Regel 7 schreiben, oder in `setWarmupDone` bei einer ungesicherten Einheit unter einem Datum ≠ heute nur bei `logged_date` null oder gleich schreiben. Kein Umbau in diesem Task. · Owner: backend · Class: h — es geht nur ein Haken ohne Messwert verloren, die Zeile bleibt in der Datenbank, der Athlet sieht den leeren Knopf sofort und kann ihn neu setzen; `belegung.ts:21` sperrt damit nichts, gezählt wird er nirgends · In diff: no (`setWarmupDone` unverändert; erreichbar erst durch den Weg über `?datum` aus ath-9bs)
  - `src/app/training/actions.ts:265-276` (Freigabe in `coreSave`) — Problem: Scheitert die Freigabe **ohne Antwort**, setzt `freigegeben = !error` das gleich mit einer Ablehnung. Dann kommt `DATUM_SCHRITT` als erledigt in die Meldung („Teilweise gespeichert: Datum der Einheit sichern. …“), obwohl die Freigabe vielleicht doch durchging und das Datum leer ist. · Trigger: Der erste Schritt am Datum scheitert mit Antwort der Datenbank, unmittelbar danach reißt das Netz zum Server der Datenbank ab. Das sind zwei Fehler hintereinander in einem Speichern. · Fix: Bei Fehler ohne Antwort (`ohneAntwort`) in der Meldung „Datum der Einheit: unbekannt“ sagen statt „sichern“. · Owner: backend · Class: h — nur der Wortlaut einer seltenen Doppelfehler-Meldung, ein neuer Versuch unter demselben Datum gelingt in beiden Zuständen (`is null` oder `eq`) · In diff: yes
  - `src/app/training/actions.ts:496-498` mit `:822`, `:929` — Problem: `neuZeichnenAusser` stützt sich auf die Zusage „nach diesem Block gibt `speichereTag` kein `ok: false` mehr zurück“. Die steht nur im Kommentar. Fügt später jemand hinter dem ersten Schreiben eine Absage ein, wird nach einem Teilschreiben nicht neu gezeichnet, und kein Test wird rot. Heute hält die Zusage: Hinter Zeile 523 gibt es kein `return { ok: false … }` mehr, gelesen bis `:797`. · Trigger: eine künftige Änderung, keine heutige. · Fix: In `test-einheit-datum.mjs` per Quelltext prüfen, dass zwischen dem Block „DAS DATUM DER EINHEIT BEANSPRUCHEN“ und dem Ende von `speichereTag` kein `ok: false` steht, mit einer Gegenprobe. · Owner: backend · Class: h — eine Kontrolle könnte stärker sein, erreichbar ist heute nichts · In diff: yes

Class closed: Regel 7 unter gleichzeitigem Speichern (Befund 1): **yes**, bis auf die benannte Grenze (zweites Gerät unter demselben Datum, Fehler im ersten). Kein Neuzeichnen nach einer Absage (Befund 5): **yes**. Für die Satzzusage bleibt eine Achse offen: Ein Übungswechsel zeichnet die Seite neu, und das deckt der Satz nicht ab. Sie ist im Kopf von Regel 7 benannt, frontend und backend haben sie als Frage an den Lead gestellt. Ich führe sie nicht doppelt. Verwerfen gibt die Sperre frei (Befund 2): yes, als Text-Kontrolle; ob es wirklich wirkt, zeigt die Device-Messung. Wort der Woche (3), `inert` (4): yes.

Evidence:
- **1. Datum vorab beanspruchen und Freigabe** (`actions.ts:258-797` ganz gelesen):
  - **Reihenfolge.** Alle Absagen stehen vor dem Anspruch (`:358-463`): Tag, Regel 7, mehrere Sitzungen, Sitzungsfehler, zweimal `PLAN_GEAENDERT`. Davor wird nichts geschrieben. Jeder Schreiber am Datum steht dahinter: Sätze `:576`, Löschen `:594`, Notiz `:611`/`:620`, Maximalwert `:688`/`:698`, Dauer `:714`/`:723`. Die Übungswahl `:558-561` steht auch dahinter.
  - **Wochentags-Plan** unverändert (`datumSichern` `:758-761`). Dort hält `pruefeDatumDerEinheit` das Datum am Plan fest.
  - **Athlet und Betreuer** laufen beide durch `coreSave`. Den Unterschied macht nur `wer`, und beide sind in I5 im Rennen geprüft.
  - **Die Datenbank** entscheidet richtig. Ein `UPDATE … WHERE id = … AND logged_date IS NULL` wartet unter READ COMMITTED auf die Zeilensperre des Siegers und prüft das WHERE danach am neuen Stand. Das ergibt 0 Zeilen, dann ein frisches Lesen und die Absage nach Regel 7 mit dem Datum des Siegers. Das ist das Verhalten von Postgres, nicht hier gemessen. Die Messung mit zwei Geräten macht der Lead.
  - **Den Zweig mit 0 Zeilen** (`:509-522`) bin ich für drei frische Stände durchgegangen. Gleiches Datum: weiter ohne `vonHier`. Anderes Datum: Regel 7. Leer: der neue Satz. In keinem Fall wird geschrieben.
  - **Freigabe** (`:262-279`). Sie greift nur bei `vonHier`, wenn am Datum nichts steht und mit `eq logged_date`. Alle Schreibschritte nach `vorDemDatum` laufen über `s.muss`, der erst nach Erfolg einträgt (`actionGuard.ts:183-187`). Gleiche Länge plus `SchrittFehler` mit Antwort heißt also: Der erste Schritt am Datum scheiterte atomar. Upsert und Delete sind je eine Anweisung.
  - **Lesefehler bei den Maximalwerten** (`:666`): Gelesen wird dort nur, wenn `wahlen.length > 0`. Eine Wahl gibt es nur für schreibende Einträge, also steht davor schon ein Schritt. `amDatumNichts` ist dann falsch.
  - **Weitere Fälle, die das Datum nehmen könnten**, habe ich keine gefunden. Der benannte Fall (zweites Gerät unter demselben Datum, danach ein Fehler im ersten) ist der einzige; ich habe ihn nachvollzogen.
  - **Neuer Versuch:**
    - freigegeben → `is null` trifft;
    - Datum geblieben (Teilschreiben, ohne Antwort, Freigabe gescheitert) → `eq` trifft;
    - der Anspruch selbst ohne Antwort → `vonHier` bleibt falsch, keine Freigabe; danach `eq` oder `is null`, je nachdem, was die Datenbank getan hat;
    - die Meldung „Datum … eben geändert“ → beim nächsten Mal `is null`.

    Nach einem geworfenen Fehler zeichnet die Seite neu. Ob unter `?datum` mit ungesicherter Einheit oder unter `logged_date` = Datum: Der `key` bleibt Tag:Datum, die Eingaben bleiben.
- **2. Kein Neuzeichnen nach Absage.**
  - `guard` ruft `danach` nach der Rückgabe von `run` auf (`actionGuard.ts:374-386`). `abgelehnt` ist dann schon gesetzt, je Aufruf ein eigenes `let`.
  - Bei einem Wurf bleibt `abgelehnt` falsch, und die Seite zeichnet neu, wie gewollt.
  - Kein `ok: false` kommt nach einem Schreiben, siehe Befund 3, heute gültig.
  - Der Client tut nach `!r.ok` nichts (`TrainingDayView.tsx:2061-2147`). `router.refresh` steht nur im Erfolgszweig `:2136` und nach einem Übungswechsel. Einen Refresh bei `visibilitychange` gibt es nicht (`:1644-1657` meldet nur Beginne). Wer die Eingaben in eine andere App abschreibt, behält sie also, solange iOS den Tab nicht verwirft. Das deckt „neu lädst“.
  - **Meldungen:**
    - `PLAN_GEAENDERT` („bevor du die Seite neu lädst“): jetzt wahr.
    - Regel 7 („verlässt oder neu lädst“): wahr bis auf den Übungswechsel, siehe Class closed.
    - Der neue Satz „bitte noch einmal speichern“: wahr.
    - „Kein Trainingstag.“ und `MEHRERE_SITZUNGEN` zeichnen jetzt auch nicht mehr neu. Ich sehe darin keinen Schaden, der Satz steht da.
- **3. `angebotVerwerfen` / `uebungenDesAngebots`** (`TrainingDayView.tsx:1429-1458`, `nachtrag.ts:139-154`):
  - **Wie die Sperre gespeichert ist.** `training_starts` hat als Schlüssel `training_exercise_id` und kein Datum (`0162:250-253`). `nimmBeginneZurueck` löscht nach Kennung, ohne Bindung an Tag oder Datum (`beginnRoute.ts:110`). Das Zurücknehmen unter heute löst also auch, was unter gestern gemeldet war.
  - **Welche Übungen frei werden.** Beim eigenen Tag sind es die Übungen der Seite ohne Warm-up (`beginnTag` `:1636`). Danach meldet die Seite neu, was sie jetzt begonnen hat. Der Hinweis steht nur ohne Eingabe (`:3448`), die Liste ist also leer, außer es wurde während der Rückfrage getippt. Bei der Vorwoche sind es nur deren Kennungen, mit `[]`. Bei einem anderen Tag ist es `[]`: nichts Fremdes.
  - **Betreuer:** `beginnMeldet = !coachMode && startAb == null` (`:1629`), also unberührt.
  - **Obergrenze:** `MAX_BEGINNE` = 100 je Anfrage (`beginn.ts:44,103`). Bei einer Vorwochen-Einheit nicht erreichbar.
  - **Kontrolle:** W3b prüft nur den Quelltext. Ob der Server wirklich freigibt, zeigt nur der Device-Schritt 2 aus frontend 2.
- **4. Start, Wort der Woche, `inert`:**
  - **Start ohne Hinweis.** Die Klassenmenge ist gleich (`flex min-h-0 flex-1 flex-col gap-4 py-4 justify-end`, nur in anderer Reihenfolge). `hinweis` ist ohne Angebot `null` (`:3445-3457`), die Ausgabe ist also gleich.
  - **Wort der Woche.** `datumLage` geben beide Seiten immer mit (`training/[dayId]/page.tsx:58`, `admin/live/[dayId]/page.tsx:136`). Ohne Hinweis ändert sich das Wort nur, wenn die Einheit in einer früheren Kalenderwoche steht: eine gesicherte alte Einheit oder ein vergangener Wochentag. Dort war „diese Woche“ vorher falsch, denn der Ring zählt die Woche des Tages (`trainingDay.ts:707-708`). Die Grenze „Einheit einer früheren Planwoche, gespeichert unter heute“ ist alt und benannt.
  - **Jahreswechsel:** Die Fälle 2027-01-03/04 („Woche vom 28.12.“) und 2026-12-29/2027-01-03 („diese Woche“) sind in `test-nachtrag.mjs:159-160` geprüft und laufen grün.
  - **`inert`.** Die Sperre hängt an `wegLaeuft && gehtWeg.current`. `gehtWeg` wird nur direkt vor `startWeg` gesetzt (`:1745-1747`) und zurückgesetzt, sobald `wegLaeuft` fällt. Endet der Übergang, wird ohne Sperre neu gezeichnet. Für immer gesperrt wäre die Ansicht nur, wenn `isPending` hängen bliebe, also nur im Browser zu prüfen (Device-Schritt 4). React 18.3 (`package.json:20`) reicht `inert=""` als unbekanntes Attribut an das DOM durch.
- **5. Attrappen und Prüfungen** (`test-einheit-datum.mjs`, Diff ganz gelesen):
  - **Bedingungen.** `attrappe` und `lebend` wenden `eq` und `is` selbst an und geben nach `.select()` die getroffenen Zeilen zurück, eine Liste, bei 0 Treffern `[]`. Ohne `.select()` geben sie `null` zurück. So antwortet auch PostgREST (`Prefer: return=minimal` gegen `representation`).
  - **Das Rennen nimmt wirklich den neuen Zweig.** „geschrieben nur der Versuch, das Datum zu setzen“ verlangt das `update training_days` mit 0 Zeilen. Käme die Absage schon aus dem ersten Regel-7-Test, etwa weil der Betreuerweg den Tag vorher läse, wäre diese Prüfung rot. Sie kann also nicht leer grün werden.
  - **Mutanten.** Die 17 Mutanten von backend (B1–B17) und die 14 Quelltext-Mutanten von frontend (S1–S14) habe ich nach ihren Tabellen gelesen und nicht nachgefahren.
  - **Gelaufen:** `node scripts/check.mjs einheit-datum` → `GRUEN – tsc und 1 Testskripte (12.1 s)`; `node scripts/check.mjs nachtrag` → `GRUEN – tsc und 1 Testskripte (63.7 s)`.
- **Berichte.** backend 2 und frontend 2 tragen `Blocked tool calls:`. Ich stimme diesen Vorschlägen für die Klasse h zu:
  - Wochentags-Plan `datumSichern` ohne `is null`;
  - Freigabe unter demselben Datum (die benannte Grenze);
  - `woche.laufend`;
  - Gegenprobe S11 in `test-beginn-warteschlange.mjs`.
- **Repo unberührt** (keine Mutation, nur gelesen, zwei gefilterte Läufe): `git status --short --untracked-files=all` → leer.

Not checked:
- App, Browser, Datenbank und `next build` (laut Brief). Nicht geprüft habe ich, ob PostgREST das bedingte `update … is … select` als eine Anweisung ausführt (Lauf gegen die lokale Datenbank). Ebenso nicht, ob `inert` und `isPending` sich im Browser so verhalten, ob der Start bei 375×667 scrollt und ob das Verwerfen über den Hinweis die Beginne auf dem Server löst. All das gehört zur Messung des Leads.
- `waehleUebung` innen (Rückgabe statt Wurf, Umzug der Maximalwerte). Das ist unverändert und nur auf seine Lage vor `vorDemDatum` geprüft.
- Den Fall zweier Geräte unter demselben Datum mit veraltetem `gelesen.stand` (ath-laz). Er ist alt und nicht Teil der Korrekturen.
- Die Mutanten der Spezialisten habe ich nicht nachgefahren.

Blocked tool calls: none

## Documentation report — ath-9bs

Did:
- `ARCHITEKTUR.md`
  - Zeile „Unter welchem Datum steht eine Einheit …“ (§ Training): `wunschdatumAb`, `wunschdatumGilt`, `datumDerEinheit` mit Wunsch, Regel 7 in `pruefeDatumDerEinheit`, `heuteTrainierbar` unverändert (Halbsatz „ath-9bs soll sie übernehmen“ gestrichen). Dazu **wer entscheidet, wenn zwei Geräte gleichzeitig speichern**: das bedingte Setzen von `logged_date` vor dem ersten Schreiben in `coreSave`/`speichereTag`, Freigabe nach Fehler, `neuZeichnenAusser`, `SaveResult.datumGesichert`. Benannte Grenzen aus den Berichten.
  - Neue Zeile „Früheres, nicht gespeichertes Training“: `fruehererEntwurf`, `buildTrainingDay(…, { wunschdatum })` mit `wunschdatumAb`, `wunschdatumGilt`, `vorwoche`.
  - Neue Zeile `components/training/nachtrag` (+ `NachtragHinweise`): Angebot, Worte, Adressen, `ansichtSchluessel`, `uebungenDesAngebots`, `wocheWort`, Rückwege, Grenzen.
  - Zeile `lib/training/entwuerfe`: `entwurfTeile`, `innerhalbDerFrist` (die eine 7-Tage-Grenze), `fruehererEntwurf`; Grenze „falsche Richtung“ um `einheitDatum → entwuerfe` ergänzt.
- `docs/aenderungen.md`: eine Zeile für `task/ath-9bs-training-von-gestern` (sichtbar: ja; Migration: nein, Diff `931d15c..HEAD` hat nichts unter `supabase/`).
- `docs/fehlerarchiv.md`: vier Zeilen, je mit vorhandenem Muster:
  - Regel 7 als Prüfen-dann-Schreiben ohne Bedingung → Oberfläche mit Sperre verwechselt;
  - Satz „Deine Eingaben stehen noch hier“ gegen `revalidatePath` → Behauptung statt Rechnung;
  - Verwerfen über den Hinweis gab die Sperre nicht frei → Halb umgestellt;
  - Überschrift bei y = −32 (`justify-end`) → Aussehen nicht geprüft.
- `docs/datenschutz/gesundheitsdaten.md` (Abschnitt „Auf dem Gerät“): ein Punkt zum Angebot (liest nur im Browser, Adresse trägt nur Datum und Kennung, abgelehnter Entwurf bleibt nur auf dem Gerät).
- `docs/training-funktionen.md`: ein Absatz zum Nachtragen unter altem Datum.
- `docs/grosses-update.md`: nichts geändert; kein Satz dort ist durch ath-9bs falsch (Entwürfe-Abschnitte betreffen ath-pz7.18 und ath-a13). Keine Migration, kein neuer Schritt.

Why:
- Diff und Berichte (backend 1/2, frontend 1/2, critical 1/2, Device 1/2). Zahlen stammen aus den Berichten: 471 Prüfungen `test-einheit-datum` (vorher 436), 160 `test-entwuerfe`, 151 `test-nachtrag` (vorher 117), 17 Mutanten backend 2, 4 Läufe zweier Geräte, 2 von 5 Befunden Klasse a in Runde 1, Runde 2 ohne Klasse a (3 Klasse h), y = −32 → 85. Nichts neu gerechnet.
- Namen geprüft: `git grep` findet `wunschdatumAb`, `wunschdatumGilt`, `datumDerEinheit`, `pruefeDatumDerEinheit`, `heuteTrainierbar` (einheitDatum.ts), `entwurfTeile`, `innerhalbDerFrist`, `fruehererEntwurf` (entwuerfe.ts), alle in `nachtrag.ts` genannten Funktionen, `neuZeichnenAusser`, `DatumsAnspruch` (actions.ts). `speichereTag`, `datumGesichert`, `vorwoche` nach den Berichten, nicht einzeln gegrept.

Checks (nur Filter, keine ganze Suite, kein Build): `node scripts/check.mjs belege`, `zyklusflaggen`, `staff-zuordnung`, `cod-tests` je `GRUEN – tsc und 1 Testskripte`. `hooks` (liest auch Docs-Pfade) nicht gelaufen: es prüft Befehlsregeln, keine der geänderten Dateien inhaltlich (Vermutung, ungeprüft).

Left for the lead:
- `docs/aenderungen.md`: Die Zeile sagt nichts über CI, Review oder Gate B. Beim Merge Branchname ist schon eingetragen; ein Datum „(28.12.)“ steht, falls der Merge später liegt, anpassen.
- Kein Statuswort in einem Dokument.

Task summary (draft for the user):
- Athleten mit Einheiten-Plan finden ein nicht gespeichertes Training vom Vortag wieder: oben „Nicht gespeichertes Training vom 27.12.“ mit „Weitermachen“ und „Verwerfen“ (mit Rückfrage).
- „Weitermachen“ öffnet dieselbe Einheit unter dem alten Datum (`?datum=`), gespeichert wird unter gestern; oben „Training vom 27.12. nachtragen“ mit „Zu heute“. Wer nichts tippt, trainiert heute, der alte Entwurf bleibt bis Verwerfen oder 7 Tage.
- Fortlaufende Pläne: auch über die Woche (Montag mit Training vom Sonntag; Abschluss sagt „in der Woche vom 21.12.“).
- Eine gesicherte Einheit behält ihr Datum; Speichern unter anderem Datum wird mit „Deine Eingaben stehen noch hier – schreib sie dir ab …“ abgelehnt. Zwei Geräte gleichzeitig: die Datenbank entscheidet, der Verlierer schreibt nichts. Nach einer Absage zeichnet sich die Seite nicht neu.
- Verwerfen über den Hinweis gibt die Sperre begonnener Übungen (ath-pz7.20) frei. Wochentags-Pläne unverändert. Keine Migration.
- Zum Durchklicken: Athlet am iPhone (375 px, hell und dunkel) unter `/training/<Tag>` mit Entwurf von gestern; Betreuer am iPad quer unter `/admin/live/<Tag>`.
- Grenzen: Übungswechsel nach einer Absage zeichnet neu; Hinweis im Trainingsmodus nur im Start; Warm-up-Haken folgt Regel 7 nicht; Speichern über die Schnittstelle ohne untere Datumsgrenze. Nicht gemessen: Safari am iPhone, Speichern am iPad unter altem Datum, Sperre nach gescheitertem Wechsel.

Questions raised:
- Die Wortlaute der Rückfrage („Die Eingaben vom 27.12. sind dann weg.“) und der Absage (neuer Satz mit „schreib sie dir ab …“) stehen in `aenderungen.md` und sind HG am Gate B zu zeigen (Berichte: nicht freigegeben).
- Aus den Berichten als Befunde Klasse h für den Lead (nicht von mir in Beads): Wochentags-Plan `datumSichern` ohne `is null`; Freigabe unter demselben Datum; `woche.laufend` von `lib/trainingDay`; Gegenprobe S11 in `test-beginn-warteschlange.mjs` fragil; Speichern ohne untere Datumsgrenze (F10-Rest); Abhängigkeitsrichtung `einheitDatum → entwuerfe → slotStand`; `setWarmupDone` ohne Regel 7; Wortlaut „unbekannt“ bei Freigabe ohne Antwort; Quelltext-Kontrolle für `neuZeichnenAusser`; Beobachtung „Erneut speichern“ nach der Absage. `docs/befunde.md` / `docs/ideen.md` habe ich nicht angefasst.
- Backend 2 hat die ARCHITEKTUR-Zeile 84 (Kopf: einheitDatum) schon vorgeschlagen; dort steht jetzt auch die benannte Grenze „zweites Gerät unter demselben Datum, Fehler im ersten“ als Grenze, nicht als Befund.

Blocked tool calls: none

### CI
GitHub Actions startet keine Läufe (Abrechnung). Ersatz lokal am zusammengeführten Stand aef0e43 (`review/sammelprobe9` = entwicklung fbfb645 + c39744b), 28.12.2026: 166 von 166 Migrationen von null, Demodaten, `angriffe.mjs` 996 Proben, `pruefe.mjs` 0, Schritt-1-Abfrage 34 von 34 true, `tsc` 0, 141 Testskripte 0 rot, `next build` 0. Die Browser-Messung (Runde 2) lief am Stand 436e59b; danach kamen nur Dokumente dazu.

### Findings routed
ath-2su, ath-cx4, ath-9rw, ath-bmk (alle Klasse h, zurückgestellt).
