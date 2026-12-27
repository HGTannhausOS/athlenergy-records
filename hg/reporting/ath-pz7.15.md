# Report — ath-pz7.15

Plan: `hg/implementation_plan/ath-pz7.15.md`. Planprüfung: `evidence/ath-pz7.15/planpruefung-1.md`.

### Dispatched
- critical Planprüfung, 27.12.2026: concerns (4 b, 10 h), eingearbeitet
- backend 1, 27.12.2026: fertig, 3c66f75
- frontend 1, 27.12.2026: fertig
- backend 2 (Zeilengrenze vor dem Löschen, Feld `hinweis`), 27.12.2026: fertig, f9e9d41 auf review/ath-pz715-b2; kommt nach frontend 2 per cherry-pick auf den Task-Branch
- frontend 2 (Akte und übrige stumme Aufrufer, Befunde 1 bis 3 aus frontend 1), 27.12.2026: gestartet. Grund: Ziel des Plans „Keine Aktion meldet durch Schweigen Erfolg“

### Specialist reports

## Backend report — ath-pz7.15

Did:

**1. Prüfwerkzeug** (`scripts/test-schreibpruefung.mjs`, zuerst gebaut und auf dem unveränderten Code gelaufen)
- Teil 1 ist die alte Zeilenprüfung „erst löschen, dann ungeprüft schreiben“ über ganz `src/`. Sie erkennt jetzt auch `s.muss/angelegt/geloescht(` als Prüfung; dazu ein Selbsttest.
- Teil 2 ist neu und arbeitet auf dem TypeScript-Syntaxbaum über alle 48 Dateien `src/**/*actions*.ts`. Als Schreibaufruf zählt `.insert/.update/.upsert/.delete` auf einer Kette mit `.from(…)` sowie `auth.admin.updateUserById/deleteUser/createUser`. „Verworfen“ heißt:
  - als Anweisung ohne Auswertung, mit `void` oder in `forEach`;
  - gebunden, aber `error` wird nie gelesen (Objektmuster oder Name);
  - in einem `Promise.all`, dessen Ergebnis nicht geprüft wird;
  - an eine fremde Funktion übergeben.
- Nicht verworfen ist ein Ergebnis, das per `return` oder Pfeil weitergereicht, über `.error`/`throwOnError` geprüft oder an `mussKlappen`/`pruefe`/`ersterFehler` oder einen Protokollschritt `s.muss/lies/angelegt/geloescht/alle` übergeben wird.
- Ein Abfrage-Bauer in einer Variable (`let q = sb.from().delete(); q = q.eq(); await q.select()`) wird über seine Leser weiterverfolgt.
- `AUSNAHMEN` steht mit Datei, Funktion, Anzahl und Grund und ist leer. Eine abweichende Anzahl macht den Test rot.
- `--wurzel <ordner>` prüft eine Kopie.
- Selbsttest mit 13 kaputten und 14 heilen Formen; neu dazugekommen sind `bauerOhneError` und `bauerGeprueft`.

**2. `src/lib/actionGuard.ts`** (die vorhandene `guard` erweitert, nichts Neues in `schreiben.ts`)
- Neu sind `ActionResult`, `STILL`, `ohneAntwort`, `SchrittFehler`, das Schrittprotokoll `Schritte` (`muss`, `lies`, `alle`, `angelegt`, `geloescht`), `meldungNachFehler` und `schreibAktion`.
- `guard(run(s), onError, {vorgang, danach})`: Ins Server-Protokoll kommen nur Vorgang und Code. `danach` (also `revalidatePath`) läuft nach Erfolg und nach Fehler, aber nicht bei einer Umleitung. Next-Steuerfluss wird weitergeworfen.
- In diesem Durchgang zusätzlich:
  - `lies` meldet nie „unbekannt“, denn ein Lesen ändert nichts.
  - Der Teil-Eintrag von `geloescht` landet nicht mehr im Protokoll. Damit entfällt der Filter auf „ von “, der jeden Schrittnamen mit „von“ verschluckte.
- `guarded` ist unverändert (siehe Befunde).

**3. `src/lib/staff/aktivSchalten.ts` + `scripts/test-aktiv-schalten.mjs`** (vom Lead freigegeben, msg_8f48eca9efdd)
- Eine reine Regel für B-34: erst die Anmeldesperre, dann die Anzeige. Scheitert der zweite Schritt, wird der erste zurückgenommen; scheitert auch das, nennt die Meldung den geltenden Zustand.
- Die Rechteprüfung bleibt in jeder der drei Aktionen.

**4. Aktionsdateien** (21 Dateien), Datei für Datei:
- `admin/teams`: ath-o4h mit 6 Aktionen, dazu `createTeam` („Mannschaft angelegt, aber …“).
- `admin/players`:
  - `createPlayer` über das Schrittprotokoll;
  - `toggleActive` über `aktivSchalten`;
  - `import-actions`: Scheitert das Profil, wird die Zeile zu „Fehler“, behält aber die Zugangsdaten, weil das Konto existiert.
- `hub`: `createTeamAsAT`, `renameTeamAsAT`, `setMatchReference`, `setTopUpDistances`, `createPlayerAsAT`, `setInjuryStatus`, `setPlayerActiveAsAT`/`setPhysioActiveAsAT` (über `aktivSchalten`), `deletePlayerAsAT` (ein Lesefehler heißt nicht mehr „Kein Athlet.“).
- `admin/groups`, `admin/live`: alle Schreibaktionen.
- `admin/plans`: 22 Aktionen; `getOrCreateDay` nimmt das Protokoll mit.
- `admin/templates`: alle verworfenen Stellen, darunter die 5 gebundenen aus der Planprüfung.
  - `createPlansFromWeek/BlockTemplate`: Ein angelegter Plan ohne Tage, Übungen oder Alternativen zählt als „angelegt, aber unvollständig“; `ok` ist dann false. Scheitert das Archivieren, zählt der Athlet als fehlgeschlagen, und es entsteht kein zweiter laufender Plan.
  - `savePlanAsBlockTemplate`: „Vorlage angelegt, aber …“.
- `admin/blocks`:
  - Die Helfer `ensurePlanDays` und `archiveActivePlans` nehmen das Protokoll mit.
  - `createBlock`, `reactivateBlockPlans`, `adoptPlansIntoBlock`, `setBlockWeeks`, `setBlockWeekdays`, `addBlockMembers`, `deleteBlock`, `clearCells` sind umgestellt.
  - `zieleSchreiben` (`vorlageAnwenden`/`applyTemplateToCells`) läuft jetzt in `schreibAktion`. Vorher liefen seine Würfe ungefangen bis zu Next.
  - Lesefehler vor dem Löschen brechen jetzt ab (siehe Why).
- `monitoring/tracker`:
  - `importTrackerLoads`: Der Kennzahlen-Katalog wird vor dem ersten Schreiben gelesen und geprüft. Die Namenszuordnung ist ein Nebenschritt mit Hinweis. Die Rücknahme ist von der 0-Zeilen-Regel ausgenommen; scheitert sie, steht das an der Meldung. Die Meldung unterscheidet nichts, teilweise und unbekannt.
  - `daten-actions.undoUpload`: Der Import-Eintrag wird mit `geloescht` entfernt.
- `progress`:
  - `deleteReferenceDataset` gibt `ActionResult` zurück, über `geloescht`.
  - `diagnostics.createAthlete`: Scheitert das Profil, gibt es einen Fehler mit dem Benutzernamen, ohne Startpasswort.
  - `vbg/consent.revokeByToken`: Der Widerruf gilt. Scheitert der zusätzliche Nachweis, bleibt die Meldung ein Erfolg mit Hinweis, und der Code geht ins Protokoll.
  - `vbg/export`:
    - Scheitert das Speichern einer Kennung, bricht der Export ab.
    - Scheitert der Protokolleintrag, wird der Export wie heute geliefert. Die Meldung nennt das, und der Code geht ins Protokoll.
- `briefing-actions`: Die Daten werden weiter gezeigt. Ein gescheiterter `akte_access_log`-Eintrag geht als Code ins Protokoll (Planvorgabe).
- `akte`:
  - `audit` gibt einen Satz für die Meldung zurück und schreibt einen Protokollcode.
  - `syncInjuryStatus` gibt ebenfalls einen Satz zurück (Ampel nicht aktualisiert).
  - `createInjury`/`setInjuryPhase` prüfen den Phaseneintrag.
- `training/actions`:
  - `setExerciseSelection`, `setExerciseSelectionForPlayer` und `saveExerciseSetting` geben `ActionResult` zurück.
  - `coreSave` läuft über das Schrittprotokoll, ohne neue Runde. Scheitert nur `logged_date`, bleibt es ok mit „Training gespeichert; Datum der Einheit nicht gesichert.“.
  - `setWarmupDone`: Nur der Lesefehler wird gemeldet; beide Rechteprüfungen sind unverändert.
- `training/wellness/tages-actions.saveTagescheckin`: über das Schrittprotokoll statt mit ungefangenem `mussKlappen`, damit die gespeicherte Wellness nicht verloren aussieht.

**5.** `src/lib/db/schreiben.ts`: nur der Kopfkommentar (Verweis auf `schreibAktion`/`guard` und auf Teil 2 des Tests).

Why:
- **Ausgangszahl:** Das endgültige Werkzeug zählt auf den HEAD-Aktionsdateien **125 verworfene Schreibaufrufe in 18 Dateien**. Die erste Fassung des Werkzeugs zählte im ersten Lauf 127. Der Unterschied sind zwei Fehlalarme in `daten-actions.ts` (`setMatchDay`:47, `deleteDay`:81): Sie lesen `error` über eine Bauer-Variable. Die Zahl „136“ ist überholt.
- Unter den 125 Stellen sind alle 10 gebundenen Stellen der Planprüfung (blocks 468, 650, 1064, 1661; plans 291; templates 1410, 1524, 1559, 1747, 1782) und die beiden `auth.admin`-Stellen (players 351, hub 774).
- **Lesefehler vor Löschen** (`deleteBlock`, `clearCells`, `setBlockWeeks/Weekdays`, `adoptPlansIntoBlock`): Ein verworfener Lesefehler bei `training_logs` hieß dort „nichts erfasst“, und Pläne oder Tage mit erbrachter Leistung wurden mitgelöscht. Das Schließen dieser Lücke war nötig, damit kein Fehler zu Erfolg wird; es steht deshalb hier.
- **Drei Zustände:**
  - „Nicht gespeichert.“/„Nicht gelöscht.“ steht nur, wenn nichts geschrieben wurde und die Datenbank geantwortet hat. Ein Lesen ohne Antwort zählt als „nichts geändert“.
  - „Teilweise gespeichert: <bis 3 Schritte> und n weitere Schritte. Nicht: …“ oder „<X> angelegt, aber: …“.
  - „Ergebnis unbekannt.“, wenn ein Schreiben ohne Antwort blieb oder ein Wurf außerhalb eines Schritts kam.
- **Abweichungen vom heutigen Verhalten, begründet:**
  - (a) Der VBG-Export bricht ab, wenn eine Kennung nicht gespeichert wird. Sonst stünde im Export eine Kennung, die es nicht gibt, und der Verlauf über Halbjahre fiele auseinander.
  - (b) Der VBG-Protokolleintrag und der `audit` der Akte brechen wie heute nicht ab; sie melden den Ausfall.
  - (c) `createInjury` gibt bei gescheiterter erster Phase `ok:false` **mit `id`** zurück, weil die Verletzung existiert.
  - (d) `saveTagescheckin` wirft nicht mehr, sondern gibt ein Ergebnis zurück.

Evidence:
- `node scripts/test-schreibpruefung.mjs` → `OK – 34 Pruefungen gruen (572 Dateien, 1619 Funktionen; 48 Aktionsdateien, 0 Ausnahmen).`
- `node scripts/check.mjs schreibpruefung` → `GRUEN – tsc und 1 Testskripte (7.8 s)`
- `node scripts/check.mjs actionguard` → `GRUEN – tsc und 1 Testskripte (2.4 s)`; direkt: `OK – 64 Pruefungen gruen`
- `node scripts/check.mjs aktiv-schalten` → `GRUEN – tsc und 1 Testskripte (2.7 s)`; direkt: `OK – 37 Pruefungen gruen`
- `npx tsc --noEmit` → keine Ausgabe, auch in keiner Komponente: `Promise<ActionResult>` ist den `Promise<void>`-Props zuweisbar, deshalb erzwingt tsc dort nichts.
- `node scripts/check.mjs` (ganz) → `GRUEN – tsc und 119 Testskripte (189.1 s)`. Darin ist `test-ladezeit` grün, also keine neue Runde laut Quelltext-Ratsche.
- Ausgangszahl auf HEAD mit dem endgültigen Werkzeug: `node scripts/test-schreibpruefung.mjs --wurzel <scratch>/head` → `FAIL 125 verworfene(r) Schreibaufruf(e) in 18 Aktionsdatei(en)`. Die vollständige Liste liegt in der Ausgabe des Laufs; die HEAD-Dateien hat `head-kopie.mjs` mit `git show` erzeugt.
- **Gegenproben, alle an der Kopie `<scratch>/kopie`** (src plus Testskripte; der Ausgangslauf dort war grün):
  - **G1–G7, Schreibprüfung:** Sieben kaputte Formen wurden in `kopie/src/app/admin/live/actions.ts` eingefügt. Rot mit genau diesen Zeilen:
    `live/actions.ts:11 probeEinzeilig – Anweisung ohne Auswertung` · `:15 probeMehrzeilig – Anweisung ohne Auswertung` · `:22 probeFremderClient – Anweisung ohne Auswertung` · `:26 probePromiseAll – Anweisung ohne Auswertung` · `:30 probeGebunden – gebunden, error nie gelesen` · `:35 probeErrorNieGelesen – gebunden, error nie gelesen` · `:39 probeAuth – Anweisung ohne Auswertung` → `1 von 34 Pruefungen fehlgeschlagen` (das ist die Prüfung „echter Code“). Danach zurückgesetzt.
  - **G8, überflüssige Ausnahme** (`addExerciseToDay`, Anzahl 1): `FAIL Ausnahme src/app/admin/live/actions.ts addExerciseToDay: erwartet 1 Stelle(n), gefunden 0` → `1 von 35`. Zurückgesetzt.
  - **M1, guard reicht die Umleitung nicht durch:** `FAIL die Weiterleitung fliegt weiter`, `FAIL guard laesst notFound ebenfalls durch`, `FAIL Umleitung nach einem Schritt fliegt weiter`, `FAIL … unveraendert, ohne danach` → `4 von 64`.
    - Dabei fiel ein Mangel im eigenen Test auf: FAIL-Zeilen innerhalb des Protokoll-Mitschnitts landeten im Mitschnitt statt auf dem Bildschirm; die Zahl stimmte, aber die Zeilen fehlten.
    - Behoben: `check` schreibt über eine eigene `melde`-Funktion. Danach sind alle 4 Zeilen sichtbar.
  - **M2b, 0 Zeilen gelten als Erfolg:** `FAIL 0 Zeilen sind kein Erfolg (erwartet false, erhalten true)`, `FAIL 0 Zeilen: schon weg oder keine Berechtigung`, `FAIL 0 Zeilen nach einem Schritt nennt den Schritt` → `3 von 64`.
    - Die schwächere Mutation M2 (nur den 0-Zweig gestrichen) fängt der Zweig „n von m“ ab. Dann bleibt `ok` false, und nur die zwei Textprüfungen werden rot. Diese Eigenschaft ist also doppelt gesichert.
  - **M3, alter Filter auf „ von “**, und **M4, `lies` meldet „unbekannt“**, in einem Lauf mit getrennten Prüfungen: `FAIL Schritt mit „von“ bleibt in der Meldung`, `FAIL Lesen ohne Antwort zuerst: Nicht gespeichert`, `FAIL Lesen ohne Antwort nach Schreiben: kein offener Schritt` → `3 von 64`.
  - **A1, `aktivSchalten` ohne Rücknahme** (`node kopie/scripts/test-aktiv-schalten.mjs`): 12 von 37 rot, u. a. `FAIL Aktivieren: Profil abgelehnt → Ruecknahme (erwartet [freigeben,profil:aktiv,sperren], erhalten [freigeben,profil:aktiv])`, `FAIL Deaktivieren: Ruecknahme gescheitert → Zustand genannt`, `FAIL Deaktivieren: … nie „Nicht gespeichert“`. Die Reihenfolge der Schritte prüft der Test über das Aufrufprotokoll; eine eigene Mutation der Reihenfolge habe ich nicht gemacht.
- **Nicht gelaufen:** `next build`, `next lint`, ein Gerätedurchgang, `angriffe.mjs`, Probeaufrufe gegen die lokale Datenbank. Alle Meldungen in den Aktionen sind nur über den Quelltext und `test-actionguard` geprüft, nicht im laufenden System.

**Schnittstelle für Frontend**
- **Vertrag für alle Aktionen mit `ActionResult = { ok: boolean; message: string }`:**
  - `ok:true, message:""`: Erfolg, still (vorher `void`).
  - `ok:false`: Die Meldung beginnt mit einem der Zustände:
    - „Nicht gespeichert.“ oder „Nicht gelöscht.“: nichts geändert;
    - „Teilweise gespeichert: …“ oder „<X> angelegt, aber: …“: etwas steht schon;
    - „Ergebnis unbekannt.“: Stand prüfen.
  - Löschen nach Kennung mit 0 Zeilen: „<X> wurde nicht gelöscht: schon weg oder keine Berechtigung. Bitte die Seite neu laden und prüfen.“; bei mehreren Kennungen „n von m gelöscht; der Rest ist …“.
  - Ein Wurf aus der Aktion selbst (Netz weg vor der Antwort) bleibt möglich; der Aufrufer muss ihn fangen („Ergebnis unbekannt. Bitte prüfen.“). Umleitungen von Next kommen unverändert an.
- **`void` → `Promise<ActionResult>` (52 Aktionen), mit Aufrufern:**
  - groups: `updateGroup` (GroupsManager 177/184/200), `deleteGroup` (211), `setMembership` (255; neue Texte „Keine Berechtigung.“).
  - live: `addExerciseToDay` (LiveExerciseManager 137), `removeExerciseFromDay` (106).
  - plans: `setUnitRest` (PlanEditor 454/473), `addUnit` (187/230), `addUnitWeek` (160), `addPlanWeek` (274), `deletePlan` (528), `updatePlanMeta` (504/517), `setDayNote` (799), `setUnitLabel` (758), `removeUnit` (844), `updateTrainingExercise` (403), `removeTrainingExercise` (406/955), `ungroupTrainingExercises` (397), `updateTrainingGroup` (396), `setExerciseKey` (409), `clearDay` (860), `reorderTrainingExercises` (715), `moveTrainingExercise` (405), `addAlternative` (ExerciseRow 153/879, PlanEditor 407, TemplateEditor 267), `removeAlternative` (ExerciseRow 154/863, PlanEditor 408, TemplateEditor 269), `deletePlans` (PlanList 189), `archivePlans` (PlanList 228).
  - players: `toggleActive` (PlayersManager 561).
  - progress: `deleteReferenceDataset` (ReferenceManager 180).
  - teams: `setTeamSports` (TeamsManager 207/222), `setTeamAccessUntil` (179), `setTeamReference` (239), `setClubAccessUntil` (439), `setClubPhysioBooking` (31), `renameTeam` (170).
  - templates: `deleteTemplate` (TemplateEditor 161), `renameTemplate` (122), `setTemplateUnitLabel` (822), `removeTemplateDay` (796), `updateTemplateExercise` (263), `ungroupTemplateExercises` (257), `updateTemplateGroup` (256), `removeTemplateExercise` (266/850), `changeTemplateExercise` (264), `addTemplateAlternative` (268), `removeTemplateAlternative` (269), `reorderTemplateExercises` (783), `moveTemplateExercise` (265).
  - hub: `setInjuryStatus` (KaderStatusTable 140; neue Texte „Keine Berechtigung.“, „Nicht gespeichert: Athlet ohne Mannschaft.“), `setPlayerActiveAsAT` (KaderStatusTable 35, KadersettingManager 202).
  - training: `setExerciseSelection` (TrainingDayView 2355/3117), `setExerciseSelectionForPlayer` (2349), `saveExerciseSetting` (2604/3191).
- **Typ gleich, Meldung neu:**
  - **`ok:true` mit Hinweis.** Diese Fälle zeigt die Oberfläche heute **nicht**, weil die Aufrufer die Meldung nur bei `!ok` anzeigen:
    - `buildVbgExport`: „Export erstellt. Achtung: Der Protokolleintrag … konnte nicht gespeichert werden …“ (VbgExportPanel 113 zeigt `message` nur bei `!ok`).
    - `revokeByToken`: „… Der zusätzliche Nachweis konnte nicht gespeichert werden; der Widerruf gilt trotzdem.“ (RevokeForm 26).
    - `saveDayLogs`/`saveDayLogsForPlayer`: „Training gespeichert; Datum der Einheit nicht gesichert.“ (TrainingDayView 1667/1668).
    - `importTrackerLoads`: „… Die Namenszuordnung wurde nicht gemerkt (…) …“ (useGpsImport 282, ImportSeite 189).
    - Akte, alle Aktionen mit `audit`: Anhang „Der Protokolleintrag dazu fehlt (Zugriffsprotokoll nicht gespeichert).“; `createInjury`/`setInjuryPhase` zusätzlich „Die Ampel im Kader ist nicht aktualisiert (…)“.
  - **`createInjury` `ok:false` mit `id`:** „Verletzung angelegt, aber: erste Phase speichern fehlgeschlagen …“. IntakeWizard 99 bricht bei `!r.ok` ab; ein erneuter Klick legte eine zweite Verletzung an. Frontend sollte bei vorhandenem `r.id` weitermachen oder darauf hinweisen.
  - `setInjuryPhase` `ok:false`: „Teilweise gespeichert: Status der Verletzung. Nicht: Eintrag im Phasenverlauf (…)“.
  - **blocks** (`BlockResult`): `createBlock` („Block angelegt, aber: …“), `reactivateBlockPlans`, `adoptPlansIntoBlock`, `setBlockWeeks`, `setBlockWeekdays`, `addBlockMembers`, `deleteBlock` (`art` löschen), `vorlageAnwenden`/`applyTemplateToCells` (wirft nicht mehr), `clearCells`. Neu bei `setBlockWeeks/Weekdays`: „Nicht gespeichert. Ob … noch Inhalte stehen, ist unbekannt.“
  - templates: `createPlansFromWeekTemplate`/`createPlansFromBlockTemplate` mit „· n angelegt, aber unvollständig (…)“; `ok` ist false, sobald etwas fehlt oder fehlschlug (vorher `created > 0`). `savePlanAsBlockTemplate`, `insertWarmupIntoTemplateDay`, `createTemplate`, `copyTemplateDay`, `removeTemplateWeek`.
  - plans: `createPlan`, `restorePlans`, `clearDayForRoster`.
  - `importTrackerLoads`: „Nicht gespeichert. Kennzahlen-Katalog lesen fehlgeschlagen …“, „Nicht importiert. Werte schreiben fehlgeschlagen …“, „Teilweise gespeichert: i von n Werten importiert. Nicht: der Rest (…)“, „Ergebnis unbekannt: i von n …“.
  - `undoUpload`: „Teilweise gespeichert: Werte des Imports entfernen. Import-Eintrag wurde nicht gelöscht …“.
  - `importKader`: Die Zeile hat Status „fehler“ **mit** Benutzername und Passwort und der Meldung „Konto angelegt, aber: Profil speichern fehlgeschlagen … nicht erneut importieren.“ (CsvImport zeigt die Meldung nur als `title`).
  - `importDiagnostics`: Zeilenfehler „Konto „<benutzer>“ angelegt, aber: …“.
  - `saveTagescheckin`: wirft nicht mehr; „Teilweise gespeichert: Wellness schreiben. Nicht: …“ (MorgenCheck 199).
  - `setWarmupDone`: „Nicht gespeichert. Trainingstag lesen fehlgeschlagen: …“ statt „Kein Trainingstag.“.
  - teams `createTeam`, players `createPlayer`, hub `createTeamAsAT`/`createPlayerAsAT`/`renameTeamAsAT`/`setMatchReference`/`setTopUpDistances`/`setPhysioActiveAsAT`/`deletePlayerAsAT`: Die Erfolgsmeldungen sind unverändert.
- **Wo tsc in Komponenten rot werden müsste:** nirgends. Kein Typ erzwingt eine Änderung. Die Aufrufer oben ignorieren das Ergebnis heute; das muss critical per `grep` prüfen.

**Vorschlag ARCHITEKTUR.md** (docs-Durchgang):
- „Wie wird ein Fehler in einer Server-Aktion zur Antwort (Nicht gespeichert / Teilweise / Ergebnis unbekannt, 0 Zeilen beim Löschen)? → `lib/actionGuard` (`schreibAktion`, `guard`, `Schritte`)“
- „Konto aktiv/inaktiv schalten (Anmeldesperre + Anzeige, mit Rücknahme)? → `lib/staff/aktivSchalten`“
- Die Zeile zu `lib/db/schreiben` verweist auf `lib/actionGuard`.

**Befunde (nicht behoben, Vorschlag für Beads):**
1. **Vermutung, class a nach Prüfung durch storage:** `deleteBlock` und `clearCells` lesen `training_logs`, `training_exercises` und `training_days` ohne `selectIn`. Über 1 000 Zeilen schneidet PostgREST still ab; ein Plan oder Tag mit Einträgen gälte dann als „nichts erfasst“ und würde gelöscht.
   - Ob `training_logs` per Fremdschlüssel mitgelöscht wird, habe ich nicht geprüft (Schema gehört storage).
   - Den Lesefehler-Fall habe ich geschlossen; die Kürzung bleibt offen.
   - Dieselbe Form steht in `importDiagnostics` (`profiles` ohne Grenze: Namenszuordnung, vergebene Benutzernamen).
2. `guarded` sagt weiter „Nicht ausgeführt – …“ statt der drei Zustände. Betroffen: `loadDayTemplate` u. a., also Lesewege.
3. Ändern nach Kennung mit 0 Zeilen gilt weiter als Erfolg (Planvorgabe: Befund), z. B. `renameTemplate`, `updatePlanMeta`, `renameTeam` und alle `update…`-Aktionen. Eine Zeilenregel, die still ablehnt, sieht wie Erfolg aus.
4. Aktionen, die über `mussKlappen` werfen und **keinen** guard haben, laufen bei einem Fehler als „Application error“ in die Oberfläche: `plans` 1123–1146 und 1320–1329 (u. a. `applyDayTemplateForRoster`), `templates` 529–594 und 2122–2161, `players` 308–357 (Teile), `hub` 695/704, `zyklus/actions` 83, `blocks/week-actions` 219–232, `monitoring/rpe-actions` 89. Teil 2 des Tests zählt sie nicht, weil sie geprüft sind, nur nicht beantwortet.
5. Schreibzugriffe in `src/lib/**` zählt Teil 2 nicht (z. B. `lib/plans/applyTemplate`, `lib/plans/warmup`). Teil 1 deckt dort nur „löschen, dann ungeprüft schreiben“.
6. In `hub` stehen in vorhandenen Erfolgsmeldungen ASCII-Schlusszeichen (`„${name}"`). Nicht angefasst, weil der Erfolgsfall gleich bleiben soll.
7. `ownsTeam` in `hub`: Ein Lesefehler gilt als „Keine Berechtigung.“, statt den Fehler zu nennen.
8. Die Plan-Aktionen prüfen nur die Rolle (`requireManagerWrite`); die Mannschaft prüft allein die Zeilenregel. Das ist die bekannte Fehlerfamilie „Oberfläche mit Sperre verwechselt“; hier nicht verändert.
9. `importDiagnostics`: Legen zwei Zeilen derselben Datei denselben neuen Namen an und scheitert beim ersten das Profil, legt die zweite ein zweites Konto an. Sehr selten.

Questions raised:
- **Datenschutz, an HG über den Lead:**
  - Der VBG-Export (Art.-9-Daten verlassen das System) wird wie heute auch dann geliefert, wenn sein Protokolleintrag (`vbg_export_log`) scheitert; jetzt mit Hinweis und Protokollcode. Soll er stattdessen abbrechen?
  - Dieselbe Frage gilt für die Kurzakte (`briefing-actions`: Zugriffseintrag scheitert, Daten werden laut Plan trotzdem gezeigt, nur Code im Server-Protokoll) und für den Aktenzugriff (`akte.audit`: Hauptsache bleibt gespeichert, Hinweis in der Meldung).
  - Ich habe überall das heutige Verhalten beibehalten, wie der Plan es verlangt.
- B-34 → Lead, msg_8f48eca9efdd: `aktivSchalten` als eigene Regel freigegeben; umgesetzt wie verlangt.

Blockers: none

Blocked tool calls:
- `sed -i '' 's/^import { mussKlappen } from "@\/lib\/db\/schreiben";$/…/' src/app/admin/plans/actions.ts` → vom Hook `worker_guard.py` des team-Plugins abgelehnt („file-writing command on an unresolvable path“). Nicht umgangen: Den Import habe ich mit dem regulären Edit-Werkzeug gesetzt und danach kein `sed -i` mehr benutzt.

Übrig gebliebene Dateien (alle im Scratch, nichts im Worktree außer den genannten Code-Dateien):
- `teams-neu.py` (leer, aus dem ersten Teil), `notiz.txt`, `ausgang-vorher.txt` (Ausgabe des ersten Laufs, 127), `zwischen.txt`;
- `kopie/` (Kopie von `src`, die drei Testskripte, ein Symlink `node_modules` auf den Worktree; alle Mutationen zurückgesetzt);
- `head/` (48 HEAD-Aktionsdateien), `head-kopie.mjs`, `rueckgabe.mjs`, `aufrufer.mjs`.
- `test-actionguard` legt wie bisher Ordner `guard-*` im System-Temp an, `test-aktiv-schalten` Ordner `aktiv-*`.


## Frontend report — ath-pz7.15 (Durchgang 1)

Did:

**Bauteile (nichts Neues in Größe, Farbe, Anordnung)**
- `src/components/useActionResult.ts`: Option `still`. Erfolg bleibt unsichtbar: keine Meldung, kein `onSuccess`, kein Wartezustand (`busy` bleibt aus, damit große Editoren nicht zweimal neu zeichnen). Danach gilt:
  - `ok:false` zeigt die Meldung des Servers, zählt `fehler` hoch und ruft `router.refresh()`.
  - Ein Wurf (Netz weg) wird gefangen: „Ergebnis unbekannt. Bitte prüfen.“ (`ERGEBNIS_UNBEKANNT`), ebenfalls mit `refresh`.
  - Umleitungen von Next (`isNextControlFlow` aus `lib/actionGuard`) werden weitergeworfen. Eine Aktion, die umleitet, löst am Client mit `undefined` auf (`server-action-reducer.js`, Zeile 115); das gilt als Durchlauf, nicht als Fehler.
  - `ok:true` zeigt nur dann etwas, wenn `hinweis === true` und ein Text da ist. Ein Erfolgstext ohne dieses Feld bleibt still (Antwort des Leads, msg_f1975f3a4ab0).
  - Der alte Modus (ohne `still`) ist unverändert, auch sein Wurf-Text.
  - Neu zurück: `meldung` (in der Form von `FesteMeldung`), `fehler` (Zähler fürs Neuaufbauen von Feldern mit `defaultValue`) und der Typ `MeldeFn` für Unterkomponenten.
- `src/components/Feedback.tsx`: `Feedback` kennt `type="hinweis"` mit den Klassen aus `WeighIn.tsx:124` (Bernstein, vorhanden). Dazu `hatHinweis(r)` und `meldungsArt(r)`. Beide lesen das Feld `hinweis` über die Form, damit `tsc` in meinem Stand ohne das Feld in den Aktionstypen grün bleibt. `MeldungsInhalt` hat das optionale `hinweis`.

**Aufrufer, die jetzt über den Hook laufen (Erfolg still, Misserfolg im Bild, `FesteMeldung` unten)**
- `GroupsManager` (`updateGroup` ×3, `deleteGroup`, `setMembership`, `createGroup`). Felder mit `defaultValue` bauen sich über `fehler` neu auf; die Felder „Neue Gruppe“ behalten den Text, wenn das Anlegen scheitert.
- `LiveExerciseManager` (ersetzt die eigene `fehler`-Fassung; Meldung außerhalb des `<details>`).
- `PlanList` (`deletePlans`, `archivePlans`, `restorePlans`). Die Auswahl bleibt nach einem Misserfolg stehen. Der `window.alert` bei `restorePlans` entfällt.
- `PlanEditor`: ein Hook im Editor, `melde` geht an `PlanHeader`, `UnitRest`, `DayCard`, `planRowActions` und `planGroupActions`. `reorderTrainingExercises` rollt die optimistische Reihenfolge bei Misserfolg zurück (`setOrder(null)`). `deletePlan` leitet nur bei `ok` weiter. `addPlanWeek` springt nur bei `ok` in die neue Woche.
- `TemplateEditor`: dieselbe Bauart. `deleteTemplate` leitet nur bei `ok` weiter. Das Namensfeld baut sich über `fehler` neu auf.
- `ExerciseRow` und `GroupBlock`: `RowActions` und `GroupActions` geben `Promise<ActionResult>` zurück (Typ aus `lib/actionGuard`). `tsc` zwingt damit jeden Weg durch die Einbindung der Editoren. `change` bleibt unverpackt, weil `ExerciseRow` seinen Fehler selbst zeigt (`tauschFehler`).
- `TeamsManager`:
  - Ein Hook für `renameTeam`, `setTeamAccessUntil`, `setTeamSports`, `setTeamReference`, `setClubAccessUntil`, `setClubCrest` (beide Aufrufe, auch ein nicht lesbares Bild) und `setClubPhysioBooking`.
  - `ModuleToggle` rollt jetzt auch bei `ok:false` zurück, nicht nur beim Wurf.
  - Die Lösch-Meldung (ath-6b9) hat Vorrang vor der Verwaltungsmeldung; es gibt nur einen Platz.
  - **ath-1ow:** drei Fragen. (1) „Mannschaft „X“ löschen?“. (2) „Auch ALLE Athletenprofile von „X“ endgültig löschen – inkl. Logins, Trainings- und Gesundheitsdaten? OK = mitlöschen · Abbrechen = Athleten behalten (es folgt eine letzte Frage)“. (3) nur nach Abbrechen in (2): „Nur die Mannschaft „X“ löschen? Die Athleten bleiben ohne Mannschaft. OK = löschen · Abbrechen = nichts löschen“. Abbrechen in (1) und (3) löscht nichts. Schlusszeichen sind „…“ (U+201C), nicht ASCII.
- `KadersettingManager` (`renameTeamAsAT`, `setPlayerActiveAsAT`; nur das Namensfeld baut sich neu auf, damit ein offenes „Athlet hinzufügen“ nicht verloren geht). `createTeamAsAT` zeigte `r.message` immer grün; jetzt rot bei `ok:false`, und die Liste wird auch nach „angelegt, aber …“ neu gelesen.
- `KaderStatusTable` (`setInjuryStatus`, `setPlayerActiveAsAT`), `PlayersManager` (`toggleActive`), `ReferenceManager` (`deleteReferenceDataset`).
- `MatchReferenceForm`: `setMatchReference` und `setTopUpDistances` wurden verworfen, und „Gespeichert.“ stand auch nach einem Fehler da. Jetzt kommt es nur, wenn beide ok sind. Scheitert die erste, wird die zweite nicht geschrieben (kleine Verhaltensänderung, damit nichts halb dasteht).
- `TrainingDayView`:
  - Die Übungswahl (☰, ⓘ und das Blatt, `setExerciseSelection` und `…ForPlayer`) zeigt ihren Misserfolg. Die frühere `wahlFehler`-Meldung (nur für Würfe) entfällt.
  - `saveExerciseSetting` (Chip und ⓘ-Blatt) zeigt ihn ebenfalls. Das ✓ kommt nur noch bei Erfolg (vorher auch nach einem Fehler).
  - „Aufwärmen erledigt“ (`WarmupBlock`): Der Haken rollt zurück wie bisher, und die Meldung steht gleich darunter (`SchliessbareMeldung`).
  - Die Meldung steht als `FesteMeldung` in beiden Rückgabezweigen (z-60 liegt über dem Blatt, z-50).
- `IntakeWizard`: `createInjury` mit `ok:false` **und** `id`: Es geht weiter wie nach Erfolg (`setInjuryId`, Anamnese, Schritt 3), die Meldung bleibt in Schritt 3 stehen. Ohne `id` bleibt man in Schritt 2. `setInjuryPhase` (Wizard und `PhaseStepper` in `InjuryDetailView`) meldet über den Hook.

**Hinweise (`hinweis:true`), schon gelesen, sobald Backend 2 das Feld liefert**
`VbgExportPanel` (neue Zeile in Bernstein), `RevokeForm` (im „Widerruf erfasst“-Block), `saveDayLogs`/`…ForPlayer` (`TrainingDayView`, `meldungsArt`), Tracker-Import (`useGpsImport`: `warnung` auch bei Hinweis, die vorhandene Bernstein-Anzeige in `ImportSeite`), `AnamnesisPanel`, `VbgInjuryPanel`, `createInjury` im Wizard, alle Aufrufer im `still`-Modus (`setInjuryPhase`). Ohne das Feld bleibt der Erfolg wie heute.

Why:
- Ein Hook, keine zweite Fassung. Die Unterkomponenten der Editoren bekommen `melde` als Prop, damit nur **eine** Meldung im Bild steht und nicht eine je Karte.
- `FesteMeldung` ist der vorhandene Bauteil für „im Bild ohne Scrollen“ (unten, mittig, mit Schließen). Beim Warm-up-Haken sitzt sie dagegen direkt unter dem Knopf (`SchliessbareMeldung`), weil man dort schon hinsieht.
- Nach einem Misserfolg lesen die Hooks neu (`router.refresh()`), und Felder mit `defaultValue` bauen sich über `fehler` neu auf. Felder mit gesteuertem Zustand behalten den getippten Text (der Auftrag nennt das so). Das gilt für `ExerciseRow`, die Notizfelder und das Namensfeld von `PlanHeader`.

Evidence:
- `npx tsc --noEmit` → keine Ausgabe (nach der letzten Änderung).
- `node scripts/check.mjs design` → `GRUEN – tsc und 2 Testskripte (4.9 s)`.
- `scripts/stack-env.sh npx next build` → „Compiled successfully“, 71/71 Seiten, Exit 0. First Load JS (vorher beim ersten Buildlauf gleich bis auf Rundung): `/admin/plans/[planId]` 110 kB, `/admin/templates/[templateId]` 106 kB, `/training/[dayId]` 134 kB, `/admin/teams` 94 kB, `/admin/planung` 113 kB. Die Hinweis-Komponenten sind klein, die Seiten wuchsen nicht messbar.
- `node scripts/check.mjs` (ganz, einmal, am Ende) → `GRUEN – tsc und 119 Testskripte (210.8 s)`.
- `npx next lint`: **nicht gelaufen.** Es gibt keine ESLint-Konfiguration im Repo; `next lint` fragt interaktiv danach und bricht ab (nichts angelegt, `git status` danach ohne neue Dateien). Dasselbe stand schon in der Planprüfung.
- **Eigener Blick im Browser: nicht gemacht.** Im Worktree gibt es kein `.lokal/konten.json` (`ls .lokal` → „No such file“), `scripts/device-sign-in.sh` kann also keine Rolle anmelden, und die Konten legt der Lead mit `lokal-aufsetzen.mjs` an. Der Stack läuft (`scripts/stack-status.sh`). Den Dev-Server habe ich deshalb nicht gestartet, nichts zu stoppen, kein Zustand zum Zurücknehmen (`git diff` zeigt nur die 23 Dateien unten). Was ich nicht gesehen habe: ob `FesteMeldung` auf dem Handy die untere Leiste des Athleten verdeckt und wie der z-Wert im Vollbild des Trainings wirkt.
- Geänderte Dateien (`git diff --stat`, 23): `Feedback.tsx`, `useActionResult.ts`, `akte/{AnamnesisPanel,InjuryDetailView,IntakeWizard,VbgInjuryPanel}.tsx`, `exercises/{ExerciseRow,GroupBlock}.tsx`, `groups/GroupsManager.tsx`, `hub/{KaderStatusTable,KadersettingManager,MatchReferenceForm}.tsx`, `live/LiveExerciseManager.tsx`, `monitoring/VbgExportPanel.tsx`, `monitoring/import/useGpsImport.tsx`, `plans/{PlanEditor,PlanList}.tsx`, `players/PlayersManager.tsx`, `progress/ReferenceManager.tsx`, `teams/TeamsManager.tsx`, `templates/TemplateEditor.tsx`, `training/TrainingDayView.tsx`, `vbg/RevokeForm.tsx`.

**Aufruferliste** (alle Aufrufer der 19 Aktionsdateien außerhalb der Aktionsdateien; Werkzeug `aufrufer.mjs` im Scratch, Rohausgabe `aufrufer-ausgabe.txt`, 209 Treffer, davon ein Teil Namensgleichheit mit `setValue`). „Ausgewertet: wie“, nach Gruppen:
- **über `useActionResult({still:true})`**: alle Zeilen oben unter „Aufrufer, die jetzt über den Hook laufen“.
- **werten selbst aus und zeigen `message` bei `!ok`** (unverändert, geprüft): `BlockCreateForm`, `BlockDeleteButton`, `BlockMatrix` (alter Hook-Modus), `RosterDayClear` (Hook), `RosterWeekCopy`, `SavePlanAsBlockButton`, `CsvImport`, `UploadHistory`, `RawDataView` (`run`), `DiagnosticsImport`, `PhysioManager`, `TemplateList`, `ConsentForm`, `ConsentManager`, `ControllerSettingsCard`, `WeighIn`, `MorgenCheck` (`saveTagescheckin`: `!r.ok` → `setFehler(r.message)`, Wurf → eigener Satz), `Start.tsx` (Warm-up: rollt zurück und setzt `fehler`), `AbsageZeile`, `PlanEditor` (`copyWeek`, `copyDay`, `loadWeekTemplate`, `loadDayTemplate`, `insertWarmupIntoPlanDay`, `setDayStartTime`, `groupTrainingExercises`), `TemplateEditor` (`addTemplateExercise`, `addTemplateWeek`, `removeTemplateWeek`, `copyTemplateDay`, `copyTemplateWeek…`, `createPlansFrom…`, `duplicateTemplate`, `groupTemplateExercises`), `KadersettingManager` (`deletePlayerAsAT`, `createPlayerAsAT`, `setPlayerBirthdate`), `IntakeWizard` (`createInjury`, `saveAnamnesis`-Ergebnis wird nicht gelesen, siehe Befund 2), `AkteView.addInjuryHistory`, `TestDefsManager.createTestDef`, `RehaHome` (nicht geändert).
- **Seitenaufrufe von Lesern** (`loadBlock`, `listBlocks`, `getConsentByToken`, `getRevokeInfo`, `messgeraetVorschlaege`, `getPlayerBriefing`, `getPlayerLoadDetail`): keine Schreibaktion, nichts zu tun.
- **Offen, nicht gebaut** (siehe Befunde): `blocks/[blockId]/page.tsx` (`archiveBlock`/`unarchiveBlock`), Akte-Aufrufer ohne Auswertung.

Questions raised:
- Wie erkenne ich einen Hinweis? → Lead: Feld `hinweis: true` im Ergebnis, kein Textvergleich; Backend 2 ergänzt es in `ActionResult`, `AkteResult`, `VbgExportResult`, Tracker-Ergebnis, `saveDayLogs`/`…ForPlayer`, `revokeByToken`. Umgesetzt wie gesagt (`hatHinweis`, `meldungsArt`, `still`-Modus).
- Datenschutz (Hinweis): Ein Hinweis zu einem fehlenden Zugriffsprotokoll erscheint für Betreuer nur, wo ich ihn anzeigen konnte (VBG-Export, VBG-Panel, Anamnese, Wizard, Phase). Für die übrigen Akte-Schreibstellen (Befund 1) sieht eine Person ihn nicht; das Protokoll fehlt dort weiter still, wie vor diesem Task.

Blockers: none

Befunde (nicht gebaut, Vorschlag für Beads):
1. **Akte-Aufrufer verwerfen ihr Ergebnis** (class h, domain physio): `InjuryDetailView` (`deletePhysioSession`, `addInjuryNote`, `markUebergabeRead`, `addTestResult`, `deleteTestResult`, `deleteRehabPlanItem`, `addRehabPlanItem`, `toggleInjuryTodo`, `deleteInjuryTodo`, `addInjuryTodo`, `toggleRehabGoal`, `deleteRehabGoal`, `addRehabGoal`, `setRecommendationActive`, `addRecommendation`, `updateInjury`), `AkteView.deleteInjuryHistory`, `AnamnesisTemplateBuilder` (3), `TestDefsManager.deleteTestDef`, `IntakeWizard` (`addInjuryTodo`/`addRehabPlanItem`/`addRehabGoal` fügen bei `!ok` nur nichts zur Liste hinzu, ohne Meldung; `saveAnamnesis` im Wizard wird nicht gelesen). Diese Aktionen waren schon `ActionResult`, ihre Rückgabe hat sich nicht geändert; ein Misserfolg bleibt dort stumm.
2. `blocks/[blockId]/page.tsx:258, 269`: `archiveBlock`/`unarchiveBlock` laufen als Formular-Aktion im Seitencode und verwerfen das Ergebnis. Es bräuchte ein Client-Bauteil (wie `BlockDeleteButton`); Ersatz nicht ohne Auftrag gebaut.
3. `ReferenceManager.add()` und `importReferenceRows`: zeigen `message` immer als Erfolg (`Feedback type="success"`), auch bei `ok:false`. Nicht angefasst, da keine geänderte Aktion; einzeiliger Fix.
4. `PhaseStepper`/Wizard: Bei `setInjuryPhase` mit `ok:false` („Teilweise gespeichert: Status der Verletzung …“) ist der Status schon geändert. Der Wizard rollt die gewählte Phase deshalb **nicht** zurück; die Meldung nennt den Zustand. Der `PhaseStepper` liest über `refresh` den gespeicherten Stand.
5. `KadersettingManager`: Nach einem Fehler beim Umbenennen bleibt der Text im Namensfeld nicht stehen (es baut sich neu auf und zeigt den gespeicherten Namen). Der Auftrag sagt „Text, den jemand gerade getippt hat, bleibt“; bei `defaultValue`-Feldern gilt aber das Neuaufbauen, wie er es auch nennt. Gleiches gilt für Namen und Datumsfelder in `GroupsManager`, `TeamsManager`, `TemplateEditor`. Falls HG dort lieber den getippten Wert stehen lassen will, ist das eine Zeile je Feld (Key weglassen).

Blocked tool calls:
- `next lint --file …` → keine ESLint-Konfiguration; der Aufruf fragt interaktiv nach einer Einrichtung und bricht ab (Exit 1). Nicht umgangen, nichts angelegt.
- `sed -i.bak … && rm ….bak` (Import in `VbgInjuryPanel.tsx`) → Hook: `rm` steht unter Rückfrage und ist im Auftrag ausgeschlossen. Der ganze Aufruf lief nicht; ich habe den Import mit dem Edit-Werkzeug gesetzt. `git status --untracked-files=all` danach zeigt keine `.bak`-Datei.
- `orca tab list --json` / Anmeldung für den eigenen Blick → kein `.lokal/konten.json` im Worktree, `device-sign-in.sh` kann nicht anmelden. Nicht umgangen; kein Dev-Server gestartet.

Übrig gebliebene Dateien: im Scratch `aufrufer.mjs`, `aufrufer-ausgabe.txt` (Stand vor den letzten Änderungen, 209 Treffer), dieser Bericht. Im Worktree nichts außer den 23 geänderten Dateien.


## Backend report — ath-pz7.15 (Pass 2: class-a-Befund „1 000 Zeilen vor dem Löschen", dazu Ergänzung `hinweis`)

Did:

**1. Eine Antwort auf „welche Tage tragen erfasste Werte": `src/lib/blocks/belegung.ts` (neu)**
- `belegungAus(uebungen, eintraege)`: die Regel als reine Funktion. Ein Tag ist **belegt**, wenn eine Übung an ihm hängt, und **erfasst**, wenn an einer seiner Übungen eine `training_logs`-Zeile hängt.
- `tagesBelegung(sb, tagIds)` liefert `{ belegt, erfasst }`, `tageDerPlaene(sb, planIds)` die Tage der Pläne, `planeMitErfasstenWerten(sb, planIds)` die gesperrten Pläne.
- Die drei Lader lesen alles über `selectIn` mit eindeutiger Sortierung `["id"]` (gestückelt zu 150 Werten, geblättert). Bei einem Lesefehler werfen sie.
- Die Definition von „erfasst" ist unverändert: Logs wie in `block_week_cells.has_logs` (0107) und `copyBlockWeek`. Siehe dazu Questions raised.
- `src/lib/supabase/selectIn.ts` ist unverändert.

**2. `src/lib/actionGuard.ts`: `Schritte.liesAlle(promise, was)` (Z. 200)**
- Macht aus dem Wurf eines Lesehelfers (`selectIn`, `belegung`) einen Leseschritt: `SchrittFehler`, `unbekannt=false`.
- Ohne diese Hülle kam ein Lesefehler als „Ergebnis unbekannt." an, obwohl nur gelesen wurde. Mit ihr heißt es „Nicht gelöscht./Nicht gespeichert. … fehlgeschlagen: …" bzw. „Teilweise gespeichert: …".
- Next-Steuerfluss und fertige `SchrittFehler` lässt sie unverändert durch.

**3. `src/app/admin/blocks/actions.ts`: Jede Lesestelle, die über Löschen oder Überschreiben entscheidet, ist umgestellt**
- `deleteBlock` (Z. 1375): Die drei Lesungen (Tage, Übungen, Logs) ohne Seitengrenze sind ersetzt durch `planeMitErfasstenWerten` in `liesAlle`. `memberPlans` liest jetzt innerhalb der Aktion und mit Prüfung.
- `clearCells` (Z. 2137): Tage über `tageDerPlaene`, die Sperre über `tagesBelegung`. Die Zieltage stehen jetzt in einer Menge: dieselbe Zelle doppelt gewählt zählte in der Meldung doppelt. Das ist eine kleine Nebenänderung in denselben Zeilen.
- `setBlockWeeks` (Z. 924) und `setBlockWeekdays` (Z. 1035):
  - Tage über `selectIn`, gefiltert nach `week`/`weekday` in JS.
  - Die Inhaltsprüfung lief vorher über `count` mit `.in("day_id", …)` über alle Tage; ab rund 1 000 Kennungen wird die URL zu lang. Jetzt läuft sie über `tagesBelegung(...).belegt`.
  - Damit entfällt der Zweig „count === null" mit eigener Meldung. Ein Lesefehler meldet jetzt „Nicht gespeichert. … fehlgeschlagen".
- `adoptPlansIntoBlock` / `uebernehmenSchritte` (Z. 808): Tage und Übungen des fremden Plans über `selectIn`. Vorher fehlten ab der 1 001. Übung ganze Einheiten: nicht übertragen, der fremde Plan trotzdem archiviert, und die Meldung zählte sie nicht. `id` steht bewusst nicht in der Spaltenliste (die Zeilen werden eingefügt); sortiert wird trotzdem nach `id`.
- Sperrprüfung in `zieleSchreibenSchritte` (Z. 1886, vormals um Z. 1905): `belegteDays`/`lockedDays` kommen aus einem Aufruf von `tagesBelegung`. Die übrigen drei `selectIn`-Lesungen dort laufen jetzt in `liesAlle`.
- `zielTageOhneErfasste` (Warm-up): über `tageDerPlaene`/`tagesBelegung`. Vorher wurden die Logs nach `training_exercise_id` sortiert geblättert. Das ist nicht eindeutig: Laut 0001_init.sql gibt es eine Zeile je Satz.

**4. `src/lib/plans/applyTemplate.ts`: `dayHasLogs` (Z. 113)**
- Vorher `return (count ?? 0) > 0` ohne Blick auf `error`. Ein Lesefehler hieß „keine Einträge", der Zieltag wurde geleert und die Logs gingen per Cascade mit.
- Jetzt wirft die Funktion bei einem Fehler und auch ohne Anzahl. Die Aufrufer `loadDayTemplate`/`loadWeekTemplate` stehen in `guarded`; `applyTemplateToAthletes` nicht (siehe Befunde).

**5. `scripts/test-belegung.mjs` (neu, 33 Prüfungen)**
- Die Attrappe setzt die Grenze wie PostgREST durch: ohne `range()` höchstens 1 000 Zeilen in Ablageordnung, 416 hinter dem Ende, Zählabfragen per `head`.
- Testfall: ein Block mit 30 Plänen × 60 Tagen × 8 Übungen. Die erfassten Werte liegen hinter der 1 000. Zeile jeder Tabelle.
- Die alte Leseform aus HEAD (`deleteBlock`, `clearCells`) steht als Gegenprobe im Skript und **muss** den gesperrten Plan bzw. Tag übersehen. Sonst hat die Attrappe keine Zähne.
- Weitere Fälle:
  - die Grenzen 1 000 und 1 001 Übungen;
  - 1 201 Logs in einem Stück (es wird geblättert);
  - der Lesefehler mit allen drei Meldungszuständen;
  - `liesAlle` mit Umleitung und SchrittFehler;
  - `dayHasLogs`.
- Das Skript prüft auch, dass jede Zeilenanfrage eine Seitengrenze hat, eindeutig nach `id` sortiert und höchstens 150 Werte je `in()` sendet.

**6. Ergänzung des Leads (msg_738c0ab8c903): `hinweis?: true`**
- `actionGuard.ts`:
  - `ActionResult` bekommt `hinweis?: true`;
  - neuer Typ `MitHinweis`;
  - `hinweisWenn(gescheitert)` liefert `{ hinweis: true }` oder `{}`, nie `false`;
  - `erfolgMitHinweis(message, ...nebensaetze)`: Ist ein Nebensatz nicht leer, gilt `hinweis: true`.
- Typen:
  - `AkteResult` (akte/actions.ts);
  - `VbgExportResult` und `ConsentResult` (`src/lib/vbg/types.ts`; diese Datei war nicht genannt, ist aber backend-eigen und für das Feld nötig);
  - `SaveResult` in `tracker/actions.ts` und damit `TrackerImportResult`;
  - `SaveResult` in `training/actions.ts`.
- Stellen:
  - `buildVbgExport` (`hinweisWenn(!!logErr)`);
  - `revokeByToken` (`!!nachweisErr`);
  - `coreSave`, also `saveDayLogs` und `saveDayLogsForPlayer` (`!datumOk`; `schreibAktion` reicht das Ergebnis unverändert durch);
  - `importTrackerLoads` (`mapHinweis !== ""`);
  - Akte: alle 13 Erfolgsrückgaben mit `${prot}`/`${ampel}` laufen über `erfolgMitHinweis`. Das sind `createInjury`, `updateInjury`, `updateVbgInjury`, `setInjuryPhase`, `addPhysioSession`, `deletePhysioSession`, `addInjuryNote`, `addInjuryHistory`, `deleteInjuryHistory`, `saveAnamnesis`, `addTestResult`, `addRehabPlanItem` und `addRecommendation`.
  - Die beiden `ok:false` mit diesen Sätzen bleiben ohne Feld.
- `scripts/test-actionguard.mjs`: +17 Prüfungen, zusammen 80.
  - Die Regel selbst: Feld fehlt bei glattem Erfolg, auch nicht als `undefined`; die Sätze stehen in Reihenfolge.
  - Je genannter Stelle ein Quelltextmuster. Die Aktionen selbst brauchen eine Datenbank.
  - Akte: Kein `ok: true` trägt einen rohen Protokoll- oder Ampelsatz, und die Zahl der `erfolgMitHinweis` ist gleich der Zahl der `const prot = await`.

Why:
- Die Kette ist laut 0001_init.sql: `training_logs` hängt mit `on delete cascade` an `training_exercises`, das an `training_days`, das an `training_plans`. Jede gekürzte Lesung vor dem Löschen kann also erfasste Werte mitlöschen. Gegenmittel ist die eine Antwort mit vollständigem Lesen.
- Die Frage stand fünfmal in der Datei: zweimal ohne `selectIn`, einmal mit nicht eindeutiger Sortierung, zweimal richtig. Deshalb das Modul statt fünf Einzelreparaturen (Satz 1).
- `liesAlle` statt `try/catch` an jeder Stelle: Die drei Meldungszustände bleiben in `actionGuard` und werden nicht nachgebaut.
- `dayHasLogs` hat dieselbe Folge über den anderen Weg (Lesefehler statt Kürzung). Die Funktion ist backend-eigen und die Änderung klein.

Evidence:
- `node scripts/test-belegung.mjs` → `belegung: 33/33 Prüfungen bestanden` (zuletzt nach allen Änderungen). Gegenproben am Modul, je einzeln, danach zurückgenommen (`grep -rn MUTATION src scripts` leer):
  - **M1**: Logs ohne `selectIn` gelesen → 19/33. Rot unter anderem „tagesBelegung: der letzte Tag ist erfasst" (erwartet true, erhalten false), „planeMitErfasstenWerten: genau der erste und der letzte Plan" (erhalten nur plan-00000) und „1 201 Einträge zu zwei Übungen".
  - **M2**: Tage ohne `selectIn` gelesen → 28/33, rot „tageDerPlaene: alle 1 800 Tage" (erhalten 1000).
  - **M3**: `liesAlle` mit `unbekannt=true` → 30/33, rot „Meldung beim Löschen" (erhalten „Ergebnis unbekannt. …").
- **Aktionsebene, HEAD gegen Worktree.**
  - Aufbau: Harness im Scratch (`aktionen-vergleich.cjs`) lädt die echte `admin/blocks/actions.ts` über sucrase gegen eine In-Memory-Datenbank mit 1 000-Zeilen-Grenze und Cascade. Nur `next/cache`, `createClient` und `requireManagerWrite` sind Attrappen.
  - Daten: 30 Pläne, 1 800 Tage, 14 400 Übungen, 1 232 Logs (1 200 auf Plan 0, 32 auf dem letzten Tag von Plan 29).
  - HEAD (`git show HEAD:…` nach `head-blocks-actions.ts`):
    - `deleteBlock(withPlans)` → „29 Plan/Pläne entfernt · 1 behalten". Logs 1232 → **1200**, Plan 29 gelöscht.
    - `clearCells` (120 Zellen aus Plan 0 und Plan 29) → „28 Einheit(en) geleert · 32 behalten". Logs 1232 → **1056**, also 176 verloren; die Zellen von Plan 29 wurden still übergangen.
  - Worktree:
    - `deleteBlock` → „28 … entfernt · 2 behalten". Logs 1232 → **1232**, Plan 29 erhalten mit 32 Logs.
    - `clearCells` → „81 geleert · 39 behalten". Logs **1232 → 1232**, der letzte Tag hat noch 8 Übungen.
  - Worktree mit Lesefehler auf `training_logs`:
    - beide Aktionen → `{"ok":false,"message":"Nicht gelöscht. Erfasste Werte … lesen fehlgeschlagen: training_logs: statement timeout."}`;
    - nichts gelöscht;
    - Server-Protokoll `deleteBlock lesen` bzw. `clearCells lesen`, ohne Meldung.
- `node scripts/test-actionguard.mjs` → `OK – 80 Pruefungen gruen`. Gegenproben:
  - **M4** (`erfolgMitHinweis` setzt das Feld immer) → 3 von 80 rot, darunter „glatter Erfolg: Feld fehlt";
  - **M5** (eine Akte-Rückgabe zurück auf den rohen Satz) → 2 von 80 rot: „Akte: kein ok:true mit rohem …" und „… erfolgMitHinweis" (erwartet 13, erhalten 12).
  - Beide zurückgenommen.
- `npx tsc --noEmit` → ohne Ausgabe (Exit 0), nach dem letzten Edit.
- `node scripts/check.mjs schreibpruefung` → `GRUEN – tsc und 1 Testskripte (2.7 s)`.
- `node scripts/check.mjs ladezeit` → `GRUEN – tsc und 1 Testskripte (4.1 s)`.
- `node scripts/check.mjs -q` → `GRUEN – tsc und 120 Testskripte (231.6 s)`, nach allen Änderungen. Ein früherer Lauf vor der `hinweis`-Ergänzung ergab 260.0 s, ebenfalls grün.
- Nicht gelaufen: `next build`, device, die lokale Datenbank (laut Brief nicht anfassen). Ob die echte Datenbank Blöcke mit mehr als 1 000 Übungen oder Logs hat, ist eine Vermutung, die ich nicht prüfen kann. Diese Abfrage bestätigt oder widerlegt sie:
  ```sql
  select b.id, count(distinct d.id) as tage, count(distinct e.id) as uebungen, count(l.id) as eintraege
  from public.training_blocks b
  join public.training_plans p on p.block_id = b.id
  join public.training_days d on d.plan_id = p.id
  left join public.training_exercises e on e.day_id = d.id
  left join public.training_logs l on l.training_exercise_id = e.id
  group by b.id order by uebungen desc limit 10;
  ```

**Suche nach derselben Form in allen `src/**/*actions*.ts` und den gerufenen `lib`-Funktionen.** Die Form ist ein Lesen ohne Riegel, dessen Ergebnis über Löschen, Überschreiben oder Sperren entscheidet. Hilfsskript: Scratch `lesestellen.mjs`, dazu `grep` auf `.delete(`/`.in(`.
- **Behoben, weil erfasste Werte verloren gehen konnten:** die sechs Stellen in `admin/blocks/actions.ts` (oben) und `lib/plans/applyTemplate.dayHasLogs`.
- **Nicht behoben: 1 000 Zeilen erreichbar, aber kein Verlust erfasster Werte.**
  - `admin/monitoring/tracker/zuordnung-actions.ts:68`: `load_entries` eines Athleten unter einem CSV-Namen, ohne Riegel.
    - Erreichbar: Eine Saison hat rund 200 Einheiten × 8 Kennzahlen = 1 600 (angenommene Größen).
    - Folge: Nur die ersten 1 000 Werte werden umgehängt, der Rest bleibt beim falschen Athleten, und die Meldung nennt n als vollständig. Falsche Daten, kein Verlust.
  - `zuordnung-actions.ts:78`: die Werte des Zielathleten an diesen Tagen, ohne Riegel. Gekürzt kann `doppelt` nur seltener wahr werden, also wird nicht mehr gelöscht. `naechste` (session_no) kann aber auf eine belegte Einheit zeigen; dann lehnt der Unique-Schlüssel ab (0152), und es gibt eine Fehlermeldung. Kein Verlust.
  - `admin/progress/diagnostics-actions.ts:195` (`importDiagnostics`, Benutzernamen) und `:252` (Namenszuordnung): Admin-Client, also **alle** Profile aller Vereine, ohne Sortierung und ohne Riegel.
    - Ob es mehr als 1 000 Profile gibt, ist eine Vermutung, die ich nicht prüfen kann. Prüfabfrage: `select count(*) as alle, count(*) filter (where role = 'player') as athleten from public.profiles;`
    - Folgen über 1 000: (a) Ein vergebener Name wird nicht erkannt. `createUser` scheitert dann sichtbar an der doppelten E-Mail; kein Verlust. (b) Ein Athlet wird nicht gefunden, und mit `autoCreate` entsteht ein **zweites Konto**, auf dem die Messwerte landen: eine geteilte Historie. (c) Bei gleichen Namen in zwei Vereinen kann der einzige verbleibende Treffer der falsche sein, also Werte am falschen Athleten. Für Athletiktrainer filtert `allowedTeams`, für Admins nicht.
    - Mein Urteil: erreichbar nur über 1 000 Profile, dann falsche Zuordnung, aber kein Löschen. Gleiche Form in `admin/players/import-actions.ts:53` (Benutzernamen, nur Folge a).
  - `admin/templates/actions.ts:1686/1703` (Plan als Blockvorlage speichern): Tage und Übungen eines Plans ohne `selectIn`. Ein langer Plan (über 1 000 Übungen, etwa 26 Wochen × 5 Tage × 8) ergibt eine unvollständige Vorlage. Kein Verlust.
  - `admin/progress/export-actions.ts:67`: Logs eines Athleten zu einer Übung, für den Export. Über 1 000 (4 Sätze × 250 Einheiten) wird der Export unvollständig. Nur Lesen.
  - `admin/monitoring/tracker/daten-actions.ts:82` (`deleteDay`) und `:170` (`undoUpload`): Löschen mit `.select("id")`. Gelöscht wird alles; ob PostgREST die **zurückgegebenen** Zeilen bei 1 000 kappt und die Meldung „n Werte gelöscht" damit zu klein ausfällt, habe ich nicht geprüft. Ein Import hat laut `selectIn.ts` rund 10 096 Zeilen.
- **Nicht dieselbe Form, aber erfasste Werte ohne jede Prüfung gelöscht** (kein Lesen, das entscheidet; Vorschlag Befund-Bead, Entscheidung HG):
  - `admin/plans/actions.ts:971` `clearDayForRoster` („Training fällt aus"): leert den Tag aller Athleten auch dort, wo schon erfasst wurde. Die Logs gehen per Cascade mit.
  - `:1039` `applyDayTemplateForRoster` und `:1290` `copyDayCore` (`copyDay`): überschreiben den Zieltag ohne Sperre. `copyDayCore` liest dazu die Quellübungen ohne Fehlerprüfung; ein Lesefehler leert den Zieltag und meldet „Tag kopiert.". Beide sind nicht abgesichert.
- **Kein Riegel nötig** (höchstens ein Kader oder Plan, deutlich unter 1 000):
  - `memberPlans`/`training_plans` je Block;
  - Kaderabfragen `profiles … eq("team_id")`;
  - `tageswerte-actions.ts:115` (ein Tag × Kader);
  - `plans/actions.ts` mit Tag je Plan, Woche und Wochentag;
  - `week-actions.ts` (`lockedDayIds` liest schon über `selectIn`).

**Befunde (nicht behoben, Vorschlag für Beads):**
1. **class a?** Was „erfasst" heißt, ist enger als das, was per Cascade mitgeht. An `training_days` hängen auch `training_sessions` (0003, selbst erfasste Einheit) und `warmup_completions` (0074), an `training_exercises` auch `training_notes` (0003) und `exercise_selections` (0009).
   - Die Sperre prüft nur `training_logs`. `setBlockWeeks` und `setBlockWeekdays` löschen „leere" Tage (ohne Übung); hat ein solcher Tag eine `training_sessions`-Zeile, geht sie mit.
   - `clearCells` und `vorlageAnwenden` löschen Übungen von Tagen ohne Logs; daran hängende Notizen und Übungswahlen gehen mit.
   - Grund für a: Ein Athlet, der eine Einheit ohne Satz-Logs erfasst hat (nur Dauer und RPE), verliert sie, wenn der Trainer den Wochentag streicht. Ob das heute vorkommt, ist eine Vermutung.
   - Files: `src/lib/blocks/belegung.ts`, `src/app/admin/blocks/actions.ts`, Migration 0107 (`block_week_cells.has_logs`).
   - Size: M (die Regel an einer Stelle; die RPC muss storage nachziehen).
2. **class a (HG-Entscheidung):** `clearDayForRoster`, `applyDayTemplateForRoster` und `copyDay` löschen bzw. überschreiben erfasste Werte ohne Sperre (siehe oben). Files: `src/app/admin/plans/actions.ts`. Size: S–M.
3. class b/h: `zuordnung-actions` liest `load_entries` ohne Riegel. Ab 1 001 Werten wird teilweise umgehängt und die Meldung behauptet Vollständigkeit. Files: `src/app/admin/monitoring/tracker/zuordnung-actions.ts`. Size: S.
4. class h, a nur über 1 000 Profile: `importDiagnostics` und `players/import-actions` lesen `profiles` vereinsübergreifend ohne Riegel (Folgen siehe oben). Files: `src/app/admin/progress/diagnostics-actions.ts`, `src/app/admin/players/import-actions.ts`. Size: S.
5. class h: `admin/templates/actions.ts:1686/1703` (Plan → Vorlage) und `admin/progress/export-actions.ts:67` lesen ohne `selectIn`. Size: S.
6. class h: Zweite Antwort auf dieselbe Frage. `week-actions.lockedDayIds` (`copyBlockWeek`) und `lib/plans/applyTemplate.dayHasLogs` beantworten dieselbe Frage wie `lib/blocks/belegung`. Sie rechnen heute gleich (Logs), nicht über das Modul. Nicht umgestellt, weil nicht dieselbe Kürzung und nicht in meinen Pfaden (`week-actions`). Size: S.
7. class h: `setBlockWeeks`, `setBlockWeekdays` und `clearCells` löschen mit **einer** `.in(...)`-Liste. Über rund 1 000 Kennungen wird die URL zu lang, die Aktion bricht dann sauber mit „Nicht gelöscht." ab (kein Verlust), ist für sehr große Blöcke aber unbenutzbar. Das war vorher genauso; `vorlageAnwenden` stückelt zu 150.
8. class h: Nicht abgesichert. `warmupAnwenden`/`warmupLoeschen` (`zielTageOhneErfasste` wirft jetzt bei einem Lesefehler) und `templates/applyTemplateToAthletes` (`dayHasLogs` wirft jetzt) laufen bei einem Fehler als „Application error" bis zu Next. Vorher galt hier „keine Einträge" und es wurde überschrieben; jetzt wird nichts geschrieben. Gehört zu Befund 4 aus Pass 1.
9. class h: `setBlockWeeks` wählt die wegfallenden Tage über die Altspalte `week`, nicht über `date` (laut 0102 die Wahrheit). Unverändert übernommen.
10. class h: In `uebernehmenSchritte` heißt `count ?? 0` beim Zieltag ohne Anzahl „leer"; dann würde in einen belegten Tag eingefügt. Nur ohne Fehler und ohne Zahl. Unverändert.
11. Ergänzung `hinweis`: Eine weitere Stelle mit `ok: true` und gescheitertem Nebenschritt ist `src/app/admin/monitoring/import-actions.ts:163` („Zuordnungen nicht gemerkt"). Nicht angefasst, weil die Datei nicht in den genannten Pfaden steht; eine Zeile `...hinweisWenn(true)`. `briefing-actions` (fehlender Zugriffseintrag) hat keine Meldung, also auch kein Feld.

**Vorschlag für die Zeile in `ARCHITEKTUR.md`** (gehört docs; nicht selbst geschrieben, weil nicht in meinen Pfaden), Abschnitt „Trainingsblock und Vorlagen":
`| Welche Tage tragen schon erfasste Werte (für Massenvorgänge gesperrt), welche sind belegt? | lib/blocks/belegung — tagesBelegung, planeMitErfasstenWerten, tageDerPlaene; Regel belegungAus. Vollständig über selectIn. **Einzige Stelle** für die Blockansicht (week-actions.lockedDayIds und plans/applyTemplate.dayHasLogs noch daneben, Befund 6). |`
Außerdem zu `lib/actionGuard`: `Schritte.liesAlle` für Lesehelfer, die werfen; `erfolgMitHinweis`/`hinweisWenn` für Erfolg mit gescheitertem Nebenschritt.

Questions raised:
- Befund 1 an HG über den Lead: Sollen `training_sessions` (selbst erfasste Einheit: Dauer und RPE) und gegebenenfalls `warmup_completions`, `training_notes` und `exercise_selections` einen Tag ebenso sperren wie `training_logs`? Heute gehen sie bei „Wochen kürzen", „Wochentag entfernen", „Zellen leeren" und „Vorlage ersetzen" per Cascade still mit. Die Antwort ändert `belegungAus` an einer Stelle; die RPC `block_week_cells` (storage) müsste folgen, sonst zeigt die Matrix etwas anderes, als der Server sperrt.
- Befund 2 an HG: Soll „Training fällt aus" (`clearDayForRoster`) Tage mit erfassten Werten behalten wie `clearCells`?
- Ergänzung `hinweis` → umgesetzt wie verlangt. `src/lib/vbg/types.ts` musste dafür mitgeändert werden (dort stehen `VbgExportResult` und `ConsentResult`).
- Datenschutz: Die Testdaten sind synthetisch (Kennungen und Zahlen), keine Gesundheitswerte echter Personen. Die Server-Protokollzeilen von `liesAlle` tragen nur Vorgang und Code `lesen`.

Blockers: none

Blocked tool calls:
- `sed -i '' 's/  return erfolgMitHinweis("Einheit gelöscht.", prot);/…MUTATION M5/' src/app/akte/actions.ts` (eine Gegenprobe) → abgelehnt vom Hook `worker_guard.py` des team-Plugins („file-writing command on an unresolvable path"). Ich bin wie in Pass 1 vorgegangen: Mutation und Rücknahme mit dem regulären Edit-Werkzeug, mit dem auch alle übrigen Änderungen dieses Passes entstanden sind. Danach kein `sed -i` mehr. Der Lead prüft am besten `git diff -- src/app/akte/actions.ts` (keine `MUTATION`-Marke; `grep -rn MUTATION src scripts` war leer).

Übrig gebliebene Dateien:
- Im Scratch (`/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz715-b2/backend/`): `lesestellen.mjs`, `head-blocks-actions.ts` (HEAD-Kopie), `aktionen-vergleich.cjs`, dieser Bericht.
- `scripts/test-belegung.mjs` legt wie die übrigen Testskripte Ordner `belegung-*` im System-Temp an.
- Im Worktree nur die genannten Code- und Testdateien:
  - geändert: `src/app/admin/blocks/actions.ts`, `src/lib/actionGuard.ts`, `src/lib/plans/applyTemplate.ts`, `src/app/akte/actions.ts`, `src/app/admin/progress/vbg/export-actions.ts`, `src/app/admin/progress/vbg/consent-actions.ts`, `src/app/admin/monitoring/tracker/actions.ts`, `src/app/training/actions.ts`, `src/lib/vbg/types.ts`, `scripts/test-actionguard.mjs`;
  - neu: `src/lib/blocks/belegung.ts`, `scripts/test-belegung.mjs`.


### Findings routed (Stand nach backend 2)

- ath-np3 a Tag leeren, Tag ersetzen und Tag kopieren loeschen erfasste Trainings ohne Sperre 
- ath-orw a Selbst erfasste Einheiten (Dauer, RPE), Notizen und Uebungswahl sperren einen Tag nicht 
- ath-mup a Umhaengen von Tracker-Werten nimmt nur die ersten 1000 mit 
- ath-4dy h Weitere Lesestellen ohne Zeilenriegel: Import nach Namen, Plan als Vorlage, Export 
- ath-6vc h Reste der Blockaktionen: Altspalte week, lange in-Listen, zweite Sperrantwort, count ohne Zahl 
- ath-6j0 h Reste der Schreibpruefung: 0 Zeilen gelten als Erfolg, Aktionen ohne guard, src/lib ungezaehlt 
- ath-6q1 b Plan-Aktionen pruefen nur die Rolle, nicht die Mannschaft


## Frontend report — ath-pz7.15 (Durchgang 2)

Did:

**1. Verletzungsakte** (ein Hook `useActionResult({ still: true })` je Ansicht, `FesteMeldung` unten; Erfolg unverändert und still; `ok:true` mit `hinweis` erscheint als Hinweis, über den Hook)
- `InjuryDetailView.tsx`: ein Hook in der Hauptkomponente, `melde` geht als Prop an `PhaseStepper`, `ExpectedReturn`, `SessionsCard`, `NotesCard`, `TestsCard`, `RehabPlanCard`, `TodosCard`, `GoalsCard`, `RecommendationsCard`. Der eigene Hook im `PhaseStepper` entfällt (sonst zwei Meldungen an einem Ort). Alle 16 verworfenen Aufrufe laufen über `melde`: `updateInjury`, `deletePhysioSession`, `addInjuryNote`, `markUebergabeRead`, `addTestResult`, `deleteTestResult`, `addRehabPlanItem`, `deleteRehabPlanItem`, `addRecommendation`, `setRecommendationActive`, `addInjuryTodo`, `toggleInjuryTodo`, `deleteInjuryTodo`, `addRehabGoal`, `toggleRehabGoal`, `deleteRehabGoal`.
  - Getippter Text bleibt bei Misserfolg stehen (Notiz, Todo, Ziel, Empfehlung, Reha-Übung); der Löschen-Weg liest über den Hook neu, die Zeile kommt zurück.
  - Das Datumsfeld „Rückkehr" (`ExpectedReturn`) und das Ergebnisfeld im RTS-Test (`addingFor`) schließen sich nur bei Erfolg.
  - `router.refresh()` läuft bei Erfolg wie bisher; bei Misserfolg macht ihn der Hook.
- `AkteView.tsx` (`HistorySection`): `deleteInjuryHistory` über den Hook; `addInjuryHistory` zeigte bei `!ok` gar nichts (das Formular blieb nur offen), jetzt steht die Meldung da. Das war in Durchgang 1 als „wertet selbst aus" eingeordnet und stimmte nicht.
- `AnamnesisTemplateBuilder.tsx`: `deleteAnamnesisTemplate` über den Hook. Speichern einer Vorlage zeigte seinen Misserfolg schon (unverändert).
- `TestDefsManager.tsx`: `deleteTestDef` über den Hook.
- `IntakeWizard.tsx`: `addInjuryTodo`, `addRehabPlanItem`, `addRehabGoal` über den im Schritt 3 vorhandenen Hook (Eingabe bleibt bei Misserfolg stehen). `saveAnamnesis` wurde nicht gelesen: jetzt steht „Anamnese nicht gespeichert: …" in der Meldung von Schritt 3 (Rot, mit dem Text von `createInjury` dahinter, falls auch der eine Meldung hatte); der Wizard geht trotzdem weiter, weil die Verletzung schon besteht (ein zweiter Klick legte eine zweite an). Ein Hinweis aus `saveAnamnesis` erscheint als Hinweis.
- `src/components/physio/**`: schreibende Aufrufer (`AppointmentList`, `AvailabilityManager`) werten ihr Ergebnis aus oder laufen über den Hook (Prüfung unten), nichts zu ändern.

**2. Blockseite:** neues `src/components/blocks/BlockArchiveButton.tsx` (`archiveBlock`/`unarchiveBlock` über den Hook, `FesteMeldung`; die zwei Knöpfe tragen dieselben Klassen und Texte wie vorher). `src/app/admin/blocks/[blockId]/page.tsx` bindet es ein, beide Formular-Aktionen und die zwei Importe entfallen.

**3. `ReferenceManager`:** `add()` und der Import setzen die Meldung mit `ok`, `Feedback` ist bei `!ok` rot. Beim Import ist `ok` eine Zahl: `ok === 0` zählt als Misserfolg (rot), ebenso „Keine Datenzeilen gefunden." Teilweise Importe (`ok > 0`, `failed > 0`) bleiben wie bisher grün, die Meldung nennt die Zahl der übersprungenen Zeilen.

**4. Weitere Funde der Suche über alle Aufrufer** (nicht im Auftrag genannt, gleiche Art; Begründung: „Jeder Aufrufer zeigt einen Misserfolg sichtbar"):
- `TemplateVisibilityControl`: `setTemplateVisibility` wurde verworfen und „Gespeichert." kam immer. Jetzt Hook; bei Misserfolg springt die Auswahl zurück, „Gespeichert." erscheint nicht.
- `RehaHome` (Athlet, Handy): `checkRehabToday` („Heute erledigt?") wurde verworfen. Jetzt Hook, die Meldung steht per `SchliessbareMeldung` unter dem Knopf (wie beim Warm-up-Haken).
- `CycleVbgConsent` (Athletin, Einwilligung zum VBG-Export): `setVbgExportConsent` bei `!ok` still. Jetzt Hook, Meldung unter dem Knopf; die Anzeige „freigegeben" kippt nicht um. Das ist eine Einwilligung (Art. 9): ein Widerruf, der still scheitert, sieht wie ein gelungener aus (siehe Questions raised).
- `ExerciseImport`: Meldung immer grün; jetzt wie `ReferenceManager` (`ok === 0` rot).
- `TemplateEditor` (Dialog „Anwenden", `createPlansFromBlockTemplate`/`…WeekTemplate`/`applyTemplateToAthletes`): zeigte `message` immer in Grün (`text-lime`). Jetzt rot (`text-red-300`, vorhanden) bei `!ok`.
- `useGpsImport`: `saveTrackerProfile(...).catch(() => null)` verwarf das Ergebnis. Jetzt hängt ein Satz an die Importmeldung („Dateiformat nicht gemerkt (…) – die Zuordnung wird beim nächsten Import erneut gefragt."), die Meldung wird dabei zur Warnung (vorhandener Weg über `nachsatz`).

Kein neues Bauteil, kein neuer Hook, keine neue Schriftgröße, Farbe oder Anordnung; neu ist nur die Datei `BlockArchiveButton.tsx`.

Why:
- Ziel des Plans: „Keine Aktion meldet durch Schweigen Erfolg". Der Hook aus Durchgang 1 trägt es; die Akte teilt sich einen Hook je Ansicht, damit nur eine Meldung im Bild steht (wie bei den Editoren in Durchgang 1).
- „Text bleibt stehen" gilt hier überall, weil die Felder gesteuerten Zustand haben (kein `defaultValue`); nichts wird über `fehler` neu aufgebaut.
- Zur Aufrufersuche: Durchgang 1 hatte nur Text gesucht (209 Treffer) und `nurOk`/`Anweisung` nicht unterschieden. Darum sind `AkteView.addInjuryHistory`, `RehaHome`, `CycleVbgConsent`, `TemplateVisibilityControl` und die grüne Meldung durchgerutscht.

Evidence:
- `npx tsc --noEmit` → keine Ausgabe (nach der letzten Änderung).
- `node scripts/check.mjs design` → `GRUEN – tsc und 2 Testskripte (3.7 s)`.
- `scripts/stack-env.sh npx next build` → „Compiled successfully", 71/71 Seiten, Exit 0. First Load JS (Routen berührter Seiten): `/admin/akte/[playerId]/verletzung/[injuryId]` 212 kB, `/physio/akte/[playerId]/verletzung/[injuryId]` 212 kB, `/admin/akte/[playerId]` 217 kB, `/admin/blocks/[blockId]` 118 kB (19,4 kB), `/admin/monitoring/import` 126 kB, `/admin/templates/[templateId]` 106 kB, `/admin/progress/diagnostics` 109 kB, `/training` 103 kB. Ein Vorher-Wert für diese Seiten liegt nicht vor (Durchgang 1 hat nur andere Routen genannt), eine Wachstumsaussage gebe ich darum nicht ab.
- `node scripts/check.mjs` (ganz, einmal, am Ende) → `GRUEN – tsc und 119 Testskripte (210.5 s)`.
- `npx next lint`: nicht gelaufen (keine ESLint-Konfiguration im Repo, Auftrag).
- Eigener Blick im Browser: nicht gemacht (Auftrag: die lokale Datenbank gehört einem anderen Durchgang). Ungesehen: ob `FesteMeldung` in der Akte auf dem iPad den letzten Eintrag verdeckt (die Seite hat dort kein `pb-24`; die Meldung lässt sich schließen), und wie `SchliessbareMeldung` im Karten-Layout von `RehaHome`/`CycleVbgConsent` am Handy sitzt.

**Aufruferliste (Aufgabe 4)**
- Werkzeug: `aufrufer-ast.mjs` im Scratch (nicht im Repo). Es baut das TypeScript-Programm mit dem Typprüfer, sammelt jede exportierte Funktion aus jeder `*actions*.ts` unter `src/` (267; `actionGuard.ts` zählt nicht, die erste Fassung hatte es fälschlich aufgenommen) und prüft an jeder Aufrufstelle in Komponenten und Seiten (299 Stellen) das Schicksal des Ergebnisses auf dem Syntaxbaum: `verworfen` (Anweisung ohne Auswertung, `void`, gebundene Variable nie gelesen), `hook` (an `run`/`melde`), `gelesen:<Felder>`, `nurOk` (nur `ok` gelesen, kein `message`), `weitergereicht`, `unklar:then` und Verweise ohne Aufruf (`action={fn}`, `useFormState(fn)`). Rückgabetyp aus dem Typprüfer: `ergebnis` (hat `ok`), `daten` (alles andere).
- Das Werkzeug kann scheitern: Mutation am Ende: `deleteTestDef` in `TestDefsManager` zurück auf `await deleteTestDef(d.id);` → Ausgabe `src/components/akte/TestDefsManager.tsx:98 deleteTestDef ergebnis verworfen:Anweisung` (Zähler `ergebnis/verworfen: 1`); mit Rückgängigmachen (Edit, kein git) wieder 0.
- Endstand (Rohausgabe `aufrufer-ast-ausgabe.txt`, mit dem Stand vor der Mutation und vor `TemplateEditor`/`ExerciseImport`-Farben, die das Werkzeug nicht sieht): `ergebnis/hook` 136, `ergebnis/gelesen` 107, `ergebnis/nurOk` 2, `ergebnis/unklar` 6 (alle `.then`), `ergebnis/weitergereicht` 12, `ergebnis/verworfen` 0, `?/verweis` 12, `daten` 23.
- Grenze des Werkzeugs: „gelesen" heißt nur, dass die Variable gelesen wird, nicht, dass das Scheitern angezeigt wird. Darum habe ich die 3 Gruppen von Hand durchgesehen: `nurOk` (2), `gelesen:message` ohne `ok` (PhysioManager ×2, TemplateEditor ×3) und alle `weitergereicht`/`then`/`verweis`.

**Aufrufer, die ich so lasse (mit Grund)**
- Nicht-schreibende Leser (`daten`, 23 Stellen: `loadBlock`, `listBlocks`, `listTrackerProfiles`, `listConsentTexts`, `getSupersededAfter`, `getActiveConsentText`, `getEnabledMethods`, `getPlayerLoadDetail`, `getAcwrExport`, `getTrackerProfile`, `buildTeamReport`, `getDiagnosticReport`, `getProgressExport`, `messgeraetVorschlaege`, `ladeAeltereBelastung`, `ladeTagDetail`, `ladeUebungEinheiten`): kein Schreiben. `importKader` (`CsvImport:80`) liefert Zahlen/Fehlerzeilen und wertet sie aus (gelesen ganz).
- `setActiveClub` (`hub/verein-waehlen`), `setPhysioTeam` (`physio/page.tsx` ×2): `Promise<void>`, schreiben nur ein Cookie, keine Datenbankzeile; die Auswahl zeigt nur eigene Zuordnungen. Backend-Sache, nichts zu zeigen.
- `useFormState(fn)` mit angezeigtem `state` (`createPlan`, `createTemplate`, `saveBodyMetrics`, `saveExercise`, `createPlayer`, `updatePlayer`, `createClub`, `createTeam`): Ergebnis steht in `Feedback` (`state.ok ? success : error`). Ein `hinweis:true` würde dort als Grün erscheinen (Text bleibt sichtbar); falls Backend 2 dort Hinweise liefert, wäre es `meldungsArt(state)` statt `state.ok ? …` (acht Stellen, eine Zeile je Stelle). Nicht angefasst.
- `weitergereicht`: `changeTrainingExercise`/`changeTemplateExercise` (`ExerciseRow` zeigt den Fehler als `tauschFehler`), `saveTagescheckin` (`MorgenCheck`, Aufrufer wertet aus), `toggleActive` (`schalte` = Hook), `deleteClub`/`deleteTeam` (`loesche` zeigt `LoeschErgebnis`), `EinrichtungWeitere.tu(…)` (5 Aktionen).
- `EinrichtungWeitere.tu`: zeigt `res.message` neutral (grau) in der Kartenüberschrift, bei Erfolg und Misserfolg gleich. Das Scheitern ist sichtbar, aber nicht abgesetzt; ein Wurf ohne Netz wird dort nicht gefangen. Hätte eine Farbe zur Folge: nicht ohne Auftrag.
- `PhysioManager` (`setPhysioActiveAsAT`, `setPhysioTeams`): zeigt `message` grau, bei beiden Ausgängen gleich; sichtbar, nicht abgesetzt.
- `ReportNote` (`saveReportNote`): bei Misserfolg bleibt „nicht gespeichert" in Bernstein stehen (`dirty`), der Grund aus `message` wird dabei nicht angezeigt (nur bei Erfolg, grün).
- `.then`/`.catch`-Aufrufer, von Hand gelesen und in Ordnung: `AbsageZeile`, `Start.tsx` (Warm-up), `PlanEditor.setDayStartTime` (rote Zeile), `ImportSeite.gespeicherteWerte` (`.catch` → `ok:false`), `useGpsImport.registerTeamMetrics` (Nachsatz) und `saveTrackerProfile` (jetzt Nachsatz).
- Ein Wurf (Netz weg) vor der Antwort wird nur dort gefangen, wo der Hook oder ein vorhandener `.catch` ihn fängt. Offene Aufrufer ohne `.catch`: Wizard `createAndAdvance` (`createInjury`, `saveAnamnesis`), `ReferenceManager.add`/`upload`, `ExerciseImport.run`, `TemplateEditor` Dialog. Das ist die zweite Hälfte des Themas (Aufgabe „Wurf"), hier nicht gebaut.

Questions raised:
- Datenschutz: `CycleVbgConsent` (Zyklus-Ampel für den VBG-Export, Art. 9): Die Freigabe und ihr Widerruf scheiterten still. Jetzt sichtbar. Ob ein gescheiterter Widerruf nach Meldung noch einen Weg zurück hat (Rückkehr zum Stand `nicht freigegeben`, Protokoll), ist eine Backend-/Datenschutzfrage; hier steht nur die Meldung. → zur Weitergabe an critical.
- Datenschutz (Hinweis aus Durchgang 1, bleibt): Ein „Zugriffsprotokoll fehlt"-Hinweis erscheint jetzt auch in der Akte (alle Schreibstellen) über den Hook, aber nur, sobald Backend 2 `hinweis: true` liefert; `AkteResult` hat das Feld in meinem Stand noch nicht (`tsc` grün, weil der Hook es optional liest).
- Vorschlag für Beads (nicht gebaut): (a) `meldungsArt(state)` an den acht `useFormState`-Stellen; (b) `EinrichtungWeitere.tu` und `PhysioManager` mit abgesetztem Misserfolg; (c) Würfe ohne `.catch` an den vier genannten Stellen; (d) `ReportNote` zeigt den Grund nicht.

Blockers: none

Blocked tool calls: none

Übrig gebliebene Dateien: im Scratch `aufrufer-ast.mjs`, `aufrufer-ast-ausgabe.txt`, dieser Bericht (und die Dateien aus Durchgang 1). Im Worktree 13 geänderte Dateien und die neue `src/components/blocks/BlockArchiveButton.tsx`; nichts gestartet, nichts zu stoppen.


### Zusammenführung (Lead, 27.12.2026)
frontend 2: 8e10935. backend 2 per cherry-pick von f9e9d41 als fe631f5, ohne Konflikt; `npx tsc --noEmit` Ausgang 0. critical Runde 1 gestartet an fe631f5.


### CI (Ersatz lokal, GitHub startet keine Läufe)
fe631f5, 27.12.2026: `check.mjs` GRUEN, tsc und 120 Testskripte (179.8 s); `next build` Ausgang 0. Angriffsproben und Gerät folgen nach critical.
