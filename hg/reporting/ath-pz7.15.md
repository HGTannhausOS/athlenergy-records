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


### Review, Runde 1

## Critical review — ath-pz7.15
Reviewing: diff a58282d..fe631f5 (vier Commits: backend 1, frontend 1, frontend 2, backend 2), Tiefe standard, Runde 1
Verdict: concerns

Kurzfassung: Die gefährlichen Stellen halten.
- Kein Weg löscht oder überschreibt einen Tag mit erfassten Werten, weil ein Lesen gekürzt wurde oder scheiterte (Punkt 1).
- Kein Fehler wird zu einem Erfolg (Punkt 2).
- Die Reihenfolge Sperre → Anzeige → Rücknahme stimmt (Punkt 3), ebenso die Rechte in `setWarmupDone` und `saveExerciseSetting` (Punkt 4).
- Ein Widerruf, der scheitert, sieht nie wie ein gelungener aus (Punkt 7), und „Abbrechen“ löscht nichts (Punkt 9).

Offen sind neun h-Befunde, alle im Diff. Die wichtigsten:
- Zwei Prüfwerkzeuge sind schwächer, als ihre Berichte sagen (F1, F2).
- Nach einem Misserfolg baut der gemeinsame Hook die Eingabefelder aller Zeilen neu auf. Dabei geht Text verloren, den jemand gerade in einer anderen Zeile tippt (F3).
- Akte-Löschungen nach Kennung melden bei 0 Zeilen weiter Erfolg und schreiben einen Protokolleintrag „gelöscht“ (F4).
- Die VBG-Freigabe der Athletin zeigt nach „Ergebnis unbekannt“ den alten Stand, auch nach dem Neuladen durch den Hook (F5).

Kein Befund der Klasse a oder b.

Findings:
  - scripts/test-schreibpruefung.mjs:300-310 (`leser`), :391-396 (Objektmuster in `bindungGeprueft`) — Problem: Ob ein gebundenes `error` gelesen wird, entscheidet der Test über den NAMEN in der ganzen Funktion. Jeder andere Bezeichner `error` zählt als Leser, auch eine zweite Deklaration (deren Bindungsname), ein `catch (error)` und ein geprüftes `error` eines späteren Lesens in einem inneren Block. Der Kopf (Z. 53-55) nennt nur den „gleichnamigen zweiten `error`“. Die Lücke ist breiter: Selbst zwei ungelesene Schreibungen decken sich gegenseitig. · Trigger: Gegenprobe im Scratch (`probe-schreib/src/app/probe/actions.ts`), vier Formen, jede verwirft eine Schreibung: P1 zwei `const { error }` in Geschwisterblöcken, beide ungelesen; P2 `const { error }` ungelesen plus `catch (error)`; P3 ungelesenes `{ error }` einer Schreibung plus inneres `const { data, error }` eines Lesens mit `if (error)`; P4 `.then(() => console.log("kein error-Check"))`. `node scripts/test-schreibpruefung.mjs --wurzel <scratch>/probe-schreib` → `OK – 34 Pruefungen gruen (1 Dateien, 4 Funktionen; 1 Aktionsdateien, 0 Ausnahmen)`, alle vier unerkannt. Im heutigen Code sind keine solchen Fälle versteckt, soweit geprüft: P1 mit einer Variante, die Bindungsnamen ausnimmt und auf den Block der Deklaration begrenzt (`schreib-scope.mjs`, über den Worktree → `OK`, 0 Funde; dieselbe Variante findet P1 an der Probe: `:6`, `:8 – gebunden, error nie gelesen`). P2 per grep: kein `catch (error)` in `src/app/**/*actions*.ts`. P3 und P4 habe ich am echten Code nicht geprüft. · Fix: Leser über das Symbol statt über den Namen bestimmen (`ts.createProgram` + `checker.getSymbolAtLocation(decl) === checker.getSymbolAtLocation(ref)`, wie es `aufrufer-ast.mjs` aus frontend 2 schon mit dem Typprüfer tut). Mindestens Bindungsnamen anderer Deklarationen und `catch`-Parameter ausnehmen. Bei `.then` die Pfeilfunktion untersuchen, nicht den Text. P1 bis P4 als kaputte Formen in `KAPUTT2` aufnehmen. Den Kopfkommentar auf die tatsächliche Grenze bringen. · Owner: backend · Class: h — eine Kontrolle, die stärker sein kann; im heutigen Code ist kein verdeckter Fall belegt · In diff: ja

  - scripts/test-belegung.mjs (ganz), src/app/admin/blocks/actions.ts:1400, :2182, :979, :1086, :1886, :2263 — Problem: Der Test prüft `lib/blocks/belegung` gegen eine Attrappe mit Seitengrenze, und die hat Zähne: Die alte Leseform steht als Gegenprobe darin. Er prüft aber nicht, dass die sechs Aktionsstellen diese Antwort benutzen. Die Probe auf Aktionsebene, HEAD gegen Worktree mit 1 232 Logs, lief nur im Scratch (`aktionen-vergleich.cjs`, backend 2) und ist nicht eingecheckt. `team:conventions` C: „A unit-tested helper never proves its consumer is wired up.“ · Trigger: Jemand stellt in `deleteBlock` oder `clearCells` wieder auf ein direktes `.from("training_logs").select(...).in(...)` um. `test-belegung` bleibt 33/33 grün, und der Fehlerfall aus Pass 2 (Logs hinter der 1 000. Zeile gehen per Cascade mit) ist zurück. · Fix: In `test-belegung.mjs` eine Quelltextprüfung auf dem Syntaxbaum: In den Funktionen `deleteBlock`, `clearCells`, `setBlockWeeks`, `setBlockWeekdays`, `zieleSchreibenSchritte` und `zielTageOhneErfasste` steht `tagesBelegung` bzw. `planeMitErfasstenWerten`, und kein `.from("training_logs")`. Mit kaputter und heiler Fassung. Oder die Aktionsprobe ohne Netz als Testskript einchecken. · Owner: backend · Class: h — die Stellen sind heute richtig verdrahtet; es fehlt die Kontrolle, die sie so hält · In diff: ja

  - src/components/teams/TeamsManager.tsx:181, :192, :270, :479; src/components/groups/GroupsManager.tsx:178; src/components/hub/KadersettingManager.tsx:177 (mit `fehler` aus src/components/useActionResult.ts) — Problem: `fehler` zählt die Misserfolge des EINEN Hooks der Ansicht und steht als `key` an jedem Feld mit `defaultValue`, in jeder Zeile. Ein Misserfolg einer beliebigen Aktion baut deshalb alle diese Felder aller Mannschaften bzw. Gruppen neu auf. Gemeint sind Umbenennen, Wappen, Physio-Schalter, Sportart und Referenz. Ein Feld, in dem gerade jemand tippt, verliert dabei Fokus und Text. Sein `onBlur` feuert nicht, also wird der Text nie gesendet und nicht gemeldet. Das widerspricht Frontend 3 des Plans („außer beim Text, den jemand gerade getippt hat: der bleibt stehen“). Frontend 1 hat in Befund 5 nur das eigene Feld der gescheiterten Aktion genannt, nicht die übrigen Zeilen. · Trigger: Admin ändert den Namen von Mannschaft A und tippt sofort in den Namen von Mannschaft B. Das Blur von A sendet `renameTeam(A)`, der Auslöser „Sperrprobe“ lehnt ab. `fehler` wird 1, das Feld von B wird neu aufgebaut und zeigt wieder den alten Namen. Der getippte Text ist weg, ohne Meldung zu B. Ebenso in GroupsManager (die ganze Zeile hat den Schlüssel `${g.id}:${fehler}`, also auch Uhrzeit und Dauer) und über die TeamCards in KadersettingManager. · Fix: Nur das Feld der gescheiterten Aktion neu aufbauen, etwa mit einem Zähler je Zeile (`fehlerFuer: Record<id, number>`, gesetzt im `.then` des Aufrufs bei `!r.ok`) statt eines Zählers je Hook. Ob das eigene Namensfeld den getippten Text behält (Plan Frontend 3) oder den gespeicherten Namen zeigt (Frontend 1, Befund 5), entscheidet HG. · Owner: frontend · Class: h — verloren geht nur ungesendeter Text, und nur nach einem Misserfolg; keine gespeicherten Daten · In diff: ja

  - src/app/akte/actions.ts:313, :419, :511, :551, :599, :644, :741, :800 (dazu ausserhalb der Liste: src/app/physio/termine/actions.ts:107, :177, src/app/training/freunde/actions.ts:103, src/app/admin/monitoring/tracker/profile-actions.ts:158) — Problem: Diese Löschungen nach Kennung lesen `error`, aber nicht die Zahl der Zeilen. 0 gelöschte Zeilen sind dort weiter „Einheit gelöscht.“ bzw. „Entfernt.“. Teil 2 des Tests sieht sie nicht, weil der Fehler gelesen wird. Backend 4 des Plans („Löscht eine Aktion ein bestimmtes Objekt nach Kennung …, gilt 0 gelöschte Zeilen nicht als Erfolg“) ist nur an den vorher verworfenen Stellen umgesetzt. ath-6j0 deckt nur „Ändern nach Kennung“. In der Akte kommt hinzu: `audit(…, "delete", …)` läuft auch bei 0 Zeilen. Dann steht im Zugriffsprotokoll eine Löschung, die nicht stattfand. Seit frontend 2 läuft der Aufruf über den Hook. Bei `ok:true` bleibt er still, die Seite liest neu, und die Zeile ist ohne Meldung wieder da. · Trigger: `deletePhysioSession` prüft nur die Rolle (`canTreatRole`). Die Zeilenregel `physio_sessions_write` verlangt `can_treat_player` (0078:76-82), `physio_sessions_select` nur `can_view_player`. Wer die Akte sehen, den Athleten aber nicht behandeln darf, löscht 0 Zeilen und bekommt „Einheit gelöscht.“ samt Protokolleintrag „delete“. Ob es heute ein Konto mit dieser Rechtelage gibt, ist ungeprüft. · Fix: `{ count: "exact" }` und bei 0 dieselbe Meldung wie `Schritte.geloescht` („<X> wurde nicht gelöscht: schon weg oder keine Berechtigung.“). `audit` erst nach `count > 0`. · Owner: backend · Class: h — falsche Meldung und ein irreführender Protokolleintrag, kein Datenverlust; ob jemand es erreicht, hängt an einer ungeprüften Rechtelage · In diff: ja (die Akte-Funktionen sind im Diff geändert, die 0-Zeilen-Lage ist älter)

  - src/components/cycle/CycleVbgConsent.tsx:14, :23-27 — Problem: `ok` ist `useState(initialOk)` und folgt neuen Props nie. Nach einem Wurf („Ergebnis unbekannt. Bitte prüfen.“) ruft der Hook `router.refresh()`. Die Seite liefert dann den echten Stand als `initialOk`, die Plakette zeigt aber weiter den alten. Ein Wurf heißt: Die Antwort kam nicht an, geschrieben kann trotzdem sein. · Trigger: Die Athletin tippt „Für VBG-Export freigeben“, die Antwort geht verloren, die Freigabe ist aber gespeichert. Die Meldung sagt „Ergebnis unbekannt“, die Plakette sagt „nicht freigegeben“. Der VBG-Export nimmt ihren Ampelstatus trotzdem auf, bis sie die Seite selbst neu lädt und den wahren Stand sieht. Umgekehrt zeigt ein angekommener Widerruf weiter „freigegeben“; das ist die harmlose Richtung. · Fix: Den Zustand an die Props binden, etwa `key={String(initialOk)}` an der Aufrufstelle oder `useEffect(() => setOk(initialOk), [initialOk])`. · Owner: frontend · Class: h — braucht eine verlorene Antwort, und die Meldung sagt „prüfen“; es geht aber um eine Einwilligung nach Art. 9 (Questions raised) · In diff: ja

  - src/components/exercises/ExerciseRow.tsx:150-156, src/components/exercises/GroupBlock.tsx:38-39 (Bericht frontend 1: „`tsc` zwingt damit jeden Weg durch die Einbindung der Editoren“) — Problem: `Promise<ActionResult>` erzwingt nur den Rückgabetyp, nicht das Melden. Jede rohe Aktion liefert `ActionResult` und passt ohne `melde`. `ExerciseRow` selbst wertet das Ergebnis nicht aus (`.then(onChange)` in Z. 287, 326, 351, 360, 505, 527, 864, 880). Die Planprüfung (F5) hatte `tsc` für diese Schicht als Kontrolle vorgeschlagen. So, wie es gebaut ist, kontrolliert `tsc` hier nichts. · Trigger: Eine künftige Zeile `remove: (id) => removeTrainingExercise(planId, id)` in `planRowActions` übersetzt fehlerfrei, und „Entfernen“ einer gesperrten Übung schweigt wieder. · Fix: Ein Markentyp, den nur `melde` liefert (etwa `Promise<Gemeldet>` mit `Gemeldet = ActionResult & { readonly __gemeldet: true }`). Oder `ExerciseRow` zeigt `ok:false` selbst an, wie beim Tausch (`tauschFehler`). Den Satz im Bericht auf die tatsächliche Wirkung bringen. · Owner: frontend · Class: h — heute ist jeder Pfad über `melde` verdrahtet (PlanEditor 405-423, TemplateEditor 268-288); es fehlt die Kontrolle · In diff: ja

  - src/lib/blocks/belegung.ts:75-96, :122-134 (aus src/app/admin/blocks/actions.ts:1400 `deleteBlock`) — Problem: `selectIn` arbeitet die Stücke zu 150 Werten nacheinander ab, je Stück eine Runde: Seite und Zählung laufen parallel, volle Seiten kosten je eine Runde mehr. Für den Block, den belegung.ts:16-18 selbst annimmt, habe ich mit Node gerechnet (30 Pläne × 60 Tage × 8 Übungen: 1 800 Tage, 14 400 Übungen): 1 Runde Tage + 24 Runden Übungen (12 Stücke × 2 Seiten) + 96 Runden Logs = **121 Runden nacheinander**. Bei 30 bzw. 60 ms je Runde sind das 3,6 bzw. 7,3 s. Die Rundenzeit ist geschätzt, ungeprüft; die Zahl der Runden ist gerechnet. Vorher waren es 3 Abfragen, gekürzt. · Trigger: „Block mit Plänen löschen“ bei einem großen Block; eine Zeitgrenze der Funktion auf Vercel bricht ab. Die Folge ist sicher: Alle Lesungen laufen vor dem ersten Löschen, also wird nichts gelöscht. Der Aufrufer bekommt einen Wurf („Ergebnis unbekannt“). · Fix: Die Stücke in `tagesBelegung` begrenzt parallel lesen (z. B. 6 gleichzeitig). Oder für „erfasst“ eine Abfrage über den Join (`training_logs` mit `training_exercises!inner(day_id)`, gestückelt nach Tagen), wie es `dayHasLogs` tut. Messen auf dem lokalen Stack vor und nach der Änderung. · Owner: backend · Class: h — kein Datenverlust, nur ein möglicher Abbruch bei sehr großen Blöcken; der Bestand ist unbekannt · In diff: ja

  - src/app/admin/blocks/actions.ts:993, :1100, :1414; src/app/admin/plans/actions.ts:270 — Problem: `Schritte.geloescht` baut den 0-Zeilen-Satz als `${x} wurde nicht gelöscht`. Bei einem Plural steht dann „Pläne wurde nicht gelöscht“, „Gestrichene Tage wurde …“, „Tage der wegfallenden Wochen wurde …“. · Trigger: `deletePlans` oder `deleteBlock` mit Plänen, die alle schon weg sind. · Fix: Bei `erwartet > 1` den Satz „0 von m gelöscht; …“ nehmen (der Zweig für n < m steht schon darunter), oder ein Wort für den Plural mitgeben. · Owner: backend · Class: h — Wortlaut · In diff: ja

  - src/app/admin/blocks/actions.ts:873-895 (`uebernehmenSchritte`) — Problem: `getOrCreatePlanDayByDate` legt einen Tag an, ohne durch das Schrittprotokoll zu laufen. Scheitert danach der erste geprüfte Schritt mit Antwort, ist `s.erledigt` leer, und die Meldung heißt „Nicht gespeichert.“. Ein leerer Tag ist dann aber schon angelegt. Dieselbe Form hat jeder Helfer, der schreibt und `s` nicht mitnimmt. · Trigger: `adoptPlansIntoBlock`: Der Zieltag fehlt und wird angelegt, das Einfügen der Übungen scheitert (Zeilenregel). · Fix: Den Helfer den Schritt melden lassen (`s` hineinreichen, wie bei `getOrCreateDay` in admin/plans), oder vorher `s.erledigt.push("Trainingstag anlegen")`, wenn er neu angelegt hat. · Owner: backend · Class: h — angelegt wird nur ein leerer Tag, die Meldung ist ungenau · In diff: ja

Class closed: n/a

Evidence:
- **Punkt 1, Löschen und Überschreiben.** `src/lib/blocks/belegung.ts` ganz gelesen, ebenso `src/lib/supabase/selectIn.ts`. `deleteBlock`, `clearCells`, `setBlockWeeks`, `setBlockWeekdays`, `uebernehmenSchritte`, `zieleSchreibenSchritte` und `zielTageOhneErfasste` habe ich gegen die HEAD-Fassung gelesen (`git show a58282d:src/app/admin/blocks/actions.ts`, Z. 837-2100). Ergebnis:
  - Jede Lesung vor einem Löschen läuft vollständig über `selectIn` mit Sortierung nach `id` (training_logs hat `id` als Primärschlüssel, 0001:76-87) und in `liesAlle`. Ein Lesefehler bricht vor dem ersten Löschen ab.
  - Rechte: `training_logs` (logs_select, 0153:378) und `training_plans` (plans_select, 0138:194) lesen beide über `lesbare_spieler()`. Ein Plan, den der Nutzer löschen kann, ist also sichtbar und seine Logs auch. Kein „erfasst“ wird durch Zeilenrechte verdeckt.
  - `dayHasLogs` (applyTemplate.ts:113-122) wirft bei Fehler und ohne Zahl. Die Aufrufer `loadDayTemplate`/`loadWeekTemplate` stehen in `guarded`. `applyTemplateToAthletes` (templates:1154) ist ohne guard; das ist in ath-6j0 (3) festgehalten.
  - Erlaubt war vorher: `setBlockWeeks`/`setBlockWeekdays` kürzen, wenn die wegfallenden Tage keine Übung haben. Das gilt weiter (`belegt.size > 0` statt `count > 0`). Bei mehr als rund 1 000 Kennungen ist es jetzt sogar möglich, wo vorher der Zweig `count === null` ablehnte.
  - Neu verweigert wird nur dieser Fall: `deleteBlock` bricht ab, wenn weniger Pläne gelöscht werden als erwartet (`geloescht` mit `removable.length`). Vorher wurde der Block trotzdem gelöscht. Das ist eine Ablehnung mit Meldung, kein Verlust.
- **Punkt 2, `actionGuard.ts`.** Ganz gelesen.
  - `guard` wirft Next-Steuerfluss weiter, ohne `danach`; `liesAlle` ebenso.
  - `Schritte.lies` meldet nie „unbekannt“.
  - `meldungNachFehler`: „Nicht gespeichert.“ nur ohne erledigten Schritt und mit Antwort. Ein fremder Wurf heißt „Ergebnis unbekannt“; das ist vorsichtig, nicht falsch.
  - `geloescht` behandelt 0, n<m und `count` null getrennt.
  - Ins Protokoll gehen nur Vorgang und Code (`codeVon`).
  - Gesucht: Leseschritte, die tatsächlich schreiben. `grep -A4 "s\.lies("` mit insert/update/upsert/delete in den Aktionsdateien → leer.
  - Die eine Stelle, an der „Nicht gespeichert.“ falsch ist, steht als Befund oben.
  - `node scripts/test-actionguard.mjs` → `OK – 80 Pruefungen gruen` (zwei erwartete Protokollzeilen `unbenannt Error`).
- **Punkt 3, Aktiv schalten.** `src/lib/staff/aktivSchalten.ts` ganz gelesen, dazu die drei Aufrufer (hub:753-766, :831-859; players:373-391). Alle schreiben mit dem Admin-Client. Die Rechteprüfung steht davor (`ownsTeam`, `requireAdmin`). `ban_duration` wird nur an diesen drei Stellen gesetzt (grep), also gibt es keine dritte Sperrquelle, die die Rücknahme überschreibt. `node scripts/test-aktiv-schalten.mjs` → `OK – 37 Pruefungen gruen`.
- **Punkt 4, Rechte.** Diff von `src/app/training/actions.ts`: `setWarmupDone` ändert nur den Lesefehler (Z. 385-396), die beiden Prüfungen sind unverändert. `saveExerciseSetting`: nur `s.muss` um dasselbe Upsert, `requireManagerWrite` unverändert; die Zugehörigkeit prüft RLS (0023:27-31, laut Planprüfung).
- **Punkt 5, 0 Zeilen.** Alle `.delete(` in `src/app/**/*actions*.ts` habe ich per grep aufgelistet. Löschungen nach Kennung mit `geloescht` und `count: "exact"`: Vorlage, Einheit, Übung, Alternative, Plan(e), Gruppe, Datensatz, Block, Tage, Import-Eintrag. Leeren und Ersetzen stehen bewusst mit `muss` (0 erlaubt). Die übrigen Stellen nach Kennung stehen in Befund F4. Ob eine legitime 0 zum Fehler wird: Doppeltipp und gleichzeitige Löschung melden „schon weg oder keine Berechtigung“, wie es der Plan verlangt. Rücknahme-Löschungen (tracker/actions.ts:161) sind ausgenommen.
- **Punkt 6, Nebenschritte.** `coreSave`: Das Datum ist ein Nebenschritt (`hinweisWenn(!datumOk)`). Eine gescheiterte Löschung nach dem Schreiben meldet „Teilweise gespeichert: Sätze speichern …“. `saveTagescheckin`: Wellness steht zuerst im Protokoll, ein Fehler am Zyklusteil heißt „Teilweise gespeichert: …“. `MorgenCheck` zeigt `r.message`, und ein erneutes Senden ist ein Upsert.
- **Punkt 7, Einwilligung und Protokolle.**
  - `setVbgExportConsent` (zyklus:132-152) ist unverändert. `CycleVbgConsent` kippt bei `!ok` nicht um; die Lücke nach einem Wurf steht in F5.
  - `revokeByToken`: Scheitert das Update, heißt es „Nicht widerrufen“ bzw. „Ergebnis unbekannt“. `RevokeForm` zeigt dann den Fehler, nicht „Widerruf erfasst“.
  - `buildVbgExport` bricht ab, wenn eine Kennung nicht gespeichert wird. Scheitert der Protokolleintrag, wird mit Hinweis geliefert.
  - In jeder neuen `console.error`-Zeile stehen nur Vorgang und Code: guard:342, akte audit, briefing, revoke, export.
  - Meldungen an den Browser tragen nur `error.message` (nie `details`, in dem bei PostgREST die Zeile steht).
- **Punkt 8, Oberfläche.**
  - `useActionResult` ganz gelesen.
  - Diffs gelesen: TrainingDayView, IntakeWizard, InjuryDetailView, PlanEditor, TemplateEditor, ExerciseRow, GroupBlock, TeamsManager, GroupsManager, KaderStatusTable, KadersettingManager, PlayersManager, MatchReferenceForm, CycleVbgConsent, RevokeForm, BlockArchiveButton und die Blockseite.
  - Optimistische Zustände rollen zurück: Reihenfolge in PlanEditor (`setOrder(null)`), Warm-up-Haken, ModuleToggle.
  - `deletePlan`/`deleteTemplate` leiten nur bei `ok` weiter.
  - Eine Schleife aus `router.refresh()` gibt es nicht: In keinem `useEffect` der geänderten Komponenten steht `run`/`melde` (grep über zehn Dateien, leer).
  - `TrainingDayView`: Das Effect in Z. 1416 ergänzt nur fehlende Schlüssel und überschreibt keinen Entwurf, wenn neu geladen wird.
- **Punkt 9, TeamsManager.** `TeamsManager.tsx:200-222`: Abbrechen in Frage 1 → `return`. OK in Frage 2 → mit Athleten. Abbrechen in Frage 2 → Frage 3. Abbrechen in Frage 3 → `return`. Kein Weg über „Abbrechen“ erreicht `onDelete`.
- **Punkt 10, Testskripte.** Die Gegenproben und die Zählung der Runden stehen unter F1, F2 und F7.
  - `node scripts/test-schreibpruefung.mjs` → das Skript lief nur auf meinen Proben (F1); den echten Code hat die Variante `schreib-scope.mjs` mit `--wurzel <worktree>` geprüft → `OK – 34 Pruefungen gruen (574 Dateien, 1627 Funktionen; 48 Aktionsdateien, 0 Ausnahmen)`.
  - `node scripts/test-belegung.mjs` → `belegung: 33/33 Prüfungen bestanden`.
- **Repo unberührt.** `git status --untracked-files=all --short` → keine Ausgabe. `git diff --exit-code --stat` → keine Ausgabe, Exit 0. Mutiert habe ich nur Dateien im Scratch.

Not checked:
- `next build`, `check.mjs` ganz, `tsc` (laut Brief Sache des Leads); keine Laufzeitprobe auf dem lokalen Stack (Brief: nicht anfassen).
- Ob P3 und P4 aus F1 im echten Code vorkommen.
- Ob es ein Konto mit `can_view_player` ohne `can_treat_player` gibt (F4).
- Ladezeit der Seiten: keine Seite und kein Lader geändert; `zaehle.mjs` nicht gelaufen. F7 betrifft eine Aktion, keine Seite.
- Statistik: keine Kennzahl betroffen.
- Nicht Zeile für Zeile gelesen: alle 52 umgestellten Aktionen in plans, templates und hub, ausserhalb der genannten Stellen. Für sie verlasse ich mich auf Teil 2 des Tests (mit der Grenze aus F1).
- Die übrigen Aufrufer aus der Liste von frontend 2 ausserhalb der fünf im Brief genannten.
- Wie `FesteMeldung` und `SchliessbareMeldung` auf den Geräten aussehen (device).

Blocked tool calls: none. Hinweis: `git show a58282d:… --output=<scratch>/head-blocks.ts` hat die Datei nicht im Scratch angelegt, sondern auf die Standardausgabe geschrieben. Die Ausgabe hat das Werkzeug in seine eigene Ablage gelegt (`tool-results/bpfqf6mrr.txt`); gelesen habe ich sie von dort. Keine Sperre.

Questions raised:
- Datenschutz (F5): Die Anzeige der VBG-Freigabe (Art. 9, Zyklus-Ampel) kann nach einer verlorenen Antwort „nicht freigegeben“ zeigen, während die Freigabe gespeichert ist. Ich habe es als h eingestuft, weil die Meldung „Ergebnis unbekannt. Bitte prüfen.“ dasteht. HG entscheidet, ob das bei einer Einwilligung genügt.
- Datenschutz (F4): `audit(…, "delete", …)` schreibt einen Löscheintrag ins Aktenprotokoll, auch wenn 0 Zeilen gelöscht wurden. Das Zugriffsprotokoll der Akte (Nachweis nach Art. 5 Abs. 2 DSGVO) behauptet dann eine Löschung, die nicht stattfand.

Vorgeschlagene Beads: keine neuen; alle Befunde liegen im Diff und gehen nach den Runden-Regeln in diesen Task. Falls F4 für die Dateien ausserhalb der Akte (physio/termine, freunde, profile-actions) nicht mitkommt: an ath-6j0 anhängen (0 Zeilen beim Löschen nach Kennung).

Übrig gebliebene Dateien (alle im Scratch `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz715-crit/critical/`): `probe-schreib/src/app/probe/actions.ts` (Gegenproben F1), `schreib-scope.mjs` (Variante des Tests mit Blockgrenze), der Symlink `node_modules` auf den Worktree (für `typescript`), dieser Bericht. Im Worktree nichts.


### Dispatched (Fortsetzung)
- 27.12.2026: backend 3 (F1, F2, F4, F7, F8, F9) und frontend 3 (F3, F5, F6 und Reste aus frontend 2) gestartet, getrennte Worktrees. Entscheidung Lead zu F3: Das gescheiterte Feld zeigt wieder den gespeicherten Wert, andere Felder bleiben unberührt.


## Frontend report — ath-pz7.15 (Durchgang 3: Befunde der Review, Runde 1)

Did:

**F3 – Misserfolg baut nur das Feld der gescheiterten Aktion neu auf**
- `src/components/useActionResult.ts`: Der Zähler `fehler` (einer je Hook) entfällt. `run(fn, feld?)` nimmt einen optionalen Feldnamen und zählt Misserfolge (Rückgabe `ok:false` und Wurf) je Feld; neu zurück: `fehlerFuer(feld)`. Ohne `feld` wird kein Feld neu gebaut, die Meldung und `router.refresh()` bleiben wie zuvor.
- Jede Stelle, die `fehler` in einem `key` hatte (vier Dateien, `grep` über `src` plus `tsc` nach dem Entfernen, das jede übersehene Stelle rot machte):
  - `TeamsManager.tsx`: Name, „Zugang bis" und Referenz je Mannschaft (`<id>:name`, `:bis`, `:ref`) und „Zugang bis" je Verein (`<clubId>:bis`). `TeamRow` bekommt `fehlerFuer` statt `fehler`.
  - `GroupsManager.tsx`: Der Schlüssel der ganzen Zeile (`${g.id}:${fehler}`) ist jetzt `g.id`; Name, Uhrzeit und Dauer haben je einen eigenen Schlüssel (`<id>:name`, `:zeit`, `:dauer`).
  - `KadersettingManager.tsx` (`TeamCard`): Namensfeld mit `<teamId>:name`.
  - `TemplateEditor.tsx`: das eine Namensfeld, `fehlerFuer("name")`.
- Entscheidung des Leads gilt: Das Feld der gescheiterten Aktion zeigt wieder den gespeicherten Wert, wie bisher. Felder in anderen Zeilen und anderen Feldern derselben Zeile behalten ungesendeten Text und Fokus.

**F5 – Anzeige folgt dem Stand, den die Seite nach „Ergebnis unbekannt" neu liest**
- Neu: `src/components/useFolgtProp.ts` (ein Hook, 25 Zeilen). Er verhält sich wie `useState(wert)`, übernimmt aber einen geänderten Wert der Seite vor dem Zeichnen (React-Muster „State bei Prop-Änderung"), ohne Aufblitzen des alten Werts. Ein Zurückrollen nach echtem Misserfolg bleibt stehen, weil die Seite denselben Wert wie vorher liefert.
- `CycleVbgConsent.tsx` (die Befundstelle): `ok` kommt aus `useFolgtProp(initialOk)`.
- **Dieselbe Form in den anderen Bauteilen, die dieser Task auf den Hook gelegt hat** (Liste; geprüft habe ich jede Datei mit `useActionResult` auf `useState`, das aus einer Prop startet):
  1. `TeamsManager.ModuleToggle` (Physio-Termine an/aus, `useState(initial)`): geändert. Nach einem Wurf rollte er zurück, obwohl gespeichert sein kann.
  2. `TemplateVisibilityControl` (`useState(visibility)`): geändert, gleiche Folge bei der Sichtbarkeit einer Vorlage.
  3. `TrainingDayView.WarmupBlock` (`useState(initialDone)`, „Aufwärmen erledigt"): geändert. Der Haken des Athleten rollte nach einem Wurf zurück. (Die Übersicht `warmupFertig` im selben File hat schon einen `useEffect`, der der Prop folgt.)
  - Nicht geändert, mit Grund:
    - Textfelder aus Props (`PlanEditor` `UnitRest`/`PlanHeader`/Notiz/Einheitsname/Startzeit, `MatchReferenceForm`, `InjuryDetailView.ExpectedReturn`, `AnamnesisTemplateBuilder`): Es ist getippter Text, der nach Plan Frontend 3 stehen bleibt; er ist keine Anzeige eines gespeicherten Zustands.
    - `PlayersManager` `editRole`, Dialog-Zustand (Auswahl, `open`, `week`): lokale Eingabe, nicht der gespeicherte Stand.
    - `modus/Start.tsx` (Aufwärmen im Trainingsmodus): läuft nicht über den Hook, sondern mit eigenem `.catch`. Dort kann nach einem Wurf derselbe Rückroll-Fehler stehen. Nicht angefasst, weil nicht auf den Hook gelegt; Vorschlag für einen Bead unten.

**F6 – eine rohe Aktion in `RowActions`/`GroupActions` übersetzt nicht mehr**
- Gewählt: der Markentyp (kleiner als `ExerciseRow` selbst anzeigen zu lassen). `useActionResult.ts` exportiert `Gemeldet<T>` (`T & { readonly __gemeldet: true }`), `run` liefert diesen Typ. Der Marker existiert nur im Typ, nie zur Laufzeit (kein Cast auf ein Feld, nur `as`).
- `ExerciseRow.tsx` (`RowActions`: `update`, `move`, `remove`, `addAlternative`, `removeAlternative`, `setKey`) und `GroupBlock.tsx` (`GroupActions`: `update`, `ungroup`) geben `Promise<Gemeldet>` zurück. `change` bleibt `Promise<ActionResult>`, weil `ExerciseRow` den Tausch selbst anzeigt (`tauschFehler`); der Kommentar am Typ sagt das.
- **Probe:** In `PlanEditor.planRowActions` habe ich `remove` zeitweise auf die rohe Aktion gestellt (`remove: (id) => removeTrainingExercise(planId, id)`). `npx tsc --noEmit` → Exit 2: `src/components/plans/PlanEditor.tsx(418,21): error TS2322: Type 'Promise<ActionResult>' is not assignable to type 'Promise<Gemeldet>'. … Property '__gemeldet' is missing in type 'ActionResult' but required in type '{ readonly __gemeldet: true; }'.` Zurückgestellt (Edit), `git diff --stat` für `PlanEditor.tsx` leer, `tsc` wieder ohne Ausgabe. Alle bisherigen Aufrufer (PlanEditor, TemplateEditor) übersetzen unverändert, weil sie alle über `melde` laufen.
- Der Satz im Bericht frontend 1 („`tsc` zwingt damit jeden Weg durch die Einbindung der Editoren") stimmte damit erst jetzt; vorher erzwang `tsc` nur den Rückgabetyp.

**Reste aus Durchgang 2 (klein, dieselben Dateien)**
- Würfe (Netz weg vor der Antwort) werden gefangen und zeigen den vorhandenen Satz `ERGEBNIS_UNBEKANNT` („Ergebnis unbekannt. Bitte prüfen."), `isNextControlFlow` kommt weiter durch:
  - `IntakeWizard.createAndAdvance`: Wurf bei `createInjury` → bleibt in Schritt 2, Meldung rot (ob die Verletzung angelegt wurde, ist unbekannt; der Satz sagt, zu prüfen). Wurf bei `saveAnamnesis` → der Wizard geht weiter, Schritt 3 zeigt „Anamnese: Ergebnis unbekannt. Bitte prüfen." (nicht „nicht gespeichert").
  - `ReferenceManager.add` und `upload`: Wurf → rote Meldung, `router.refresh()`, `busy` wird zurückgesetzt (vorher blieb der Knopf gesperrt).
  - `ExerciseImport.run`: Wurf → rote Meldung, `busy` aus, die geladenen Zeilen werden geleert (ein zweiter Versuch legte Doppelte an) und die Liste neu gelesen.
  - `TemplateEditor` Dialog „Anwenden" (`runBlock`, `submit`): ein Helfer `ausfuehren` fängt den Wurf, `busy` aus, rote Meldung.
- `EinrichtungWeitere.tu`: Ein Misserfolg steht in der vorhandenen Fehlerform (`Feedback type="error"`) in der Karte, nicht grau im Titel. Der Erfolgstext im Titel bleibt grau wie heute. Auch hier wird ein Wurf gefangen und ein Neulesen angestoßen. Dafür hat `Karte` einen Parameter `fehler`; neue Klassen gibt es nicht (nur `my-1.5` als Abstand).
- `PhysioManager` (`PhysioItem`): `tu` bündelt beide Aufrufe; Misserfolg erscheint als `Feedback type="error"`, Erfolg bleibt der graue Satz. Auch ein Wurf wird dort gefangen, damit der Knopf nicht auf „Speichern…" hängen bleibt (über den Auftrag hinaus, selbe Stelle).
- Acht `useFormState`-Stellen lesen `meldungsArt(state)`: `PlayersManager` (2), `TeamsManager` (2), `BodyMetricsForm`, `CreatePlanForm`, `ExercisesManager`, `CreateTemplateForm`. Ein Erfolg mit `hinweis` erscheint damit als Hinweis, nicht als Erfolg.

Kein neues Bauteil, keine neue Schriftgröße, Farbe oder Anordnung. Erfolg sieht aus wie heute. Neu im Baum: `src/components/useFolgtProp.ts`.

Why:
- F3: Der Zähler war ein Zähler je Hook, der Hook gehört der ganzen Ansicht. Ein Zähler je Feld ist die kleinste Änderung, die den Befund schließt, ohne die Editoren auf mehrere Hooks aufzuteilen (das gäbe mehrere Meldungen im Bild).
- F5: Ein Hook statt vier Kopien derselben Regel (Satz 1). Ein `useEffect` hätte den alten Wert für einen Zeichenvorgang gezeigt.
- F6: `tsc` kontrolliert jetzt, was der Bericht frontend 1 behauptet hatte.

Evidence:
- `npx tsc --noEmit` → keine Ausgabe, nach der letzten Änderung.
- `node scripts/check.mjs design` → `GRUEN – tsc und 2 Testskripte (3.3 s)`.
- `scripts/stack-env.sh npx next build` → „Compiled successfully", 71/71 Seiten, Exit 0. First Load JS: `/admin/teams` 94,2 kB, `/admin/groups` 102 kB, `/admin/plans/[planId]` 110 kB, `/admin/templates/[templateId]` 106 kB, `/admin/exercises` 95,4 kB, `/hub/kadersetting` 94,7 kB, `/training/[dayId]` 135 kB (Durchgang 1 nannte 134 kB; das eine kB mehr kommt nicht aus einem geprüften Anlass, ich habe es nicht aufgeschlüsselt. Die Zahlen in Durchgang 1 standen ohne Nachkommastelle).
- `node scripts/check.mjs` (ganz, einmal, am Ende) → `GRUEN – tsc und 120 Testskripte (181.2 s)`.
- F6-Probe: siehe oben (rot mit genau einer Fehlermeldung, danach zurückgestellt).
- Ein Browser-Test von F3 und F5 fehlt (laut Auftrag kein Blick in diesem Durchgang). **Nicht geprüft** ist, dass im Browser das Feld in Zeile B bei einem Fehler in Zeile A seinen Text behält und dass die Plakette von `CycleVbgConsent` nach einem Wurf umspringt; das gehört in den Gerätedurchgang. Die Vermutung stützt sich auf den Quelltext: `key` je Feld, `useFolgtProp` vor dem Zeichnen.
- `npx next lint`: nicht gelaufen (keine ESLint-Konfiguration im Repo, wie in den früheren Durchgängen).

Questions raised: none

Blockers: none

Vorschlag für Beads (nicht gebaut):
- `modus/Start.tsx`: Aufwärmen-Haken rollt nach einem Wurf zurück, ohne den gespeicherten Stand neu zu lesen. Gleiche Form wie F5, class h, S. Entweder auf den Hook legen oder `useFolgtProp` und ein `router.refresh()` im `.catch`.
- Gerät: Schritt „Sperrprobe umbenennen, dann sofort in eine andere Mannschaft tippen" prüft F3 am echten Gerät (Text in Mannschaft B bleibt, Mannschaft A zeigt den alten Namen).

Blocked tool calls: none

Übrig gebliebene Dateien: im Scratch dieses Berichts nichts außer ihm; im Worktree 20 geänderte Dateien und die neue `src/components/useFolgtProp.ts`. Meine Hilfsskripte (Ersetzungen) liegen im Scratchpad der Sitzung (`/private/tmp/claude-501/s/231098769396/scratchpad/`: `ed*.mjs`, `build.txt`, `check.txt`), nicht im Repo. Nichts gestartet, nichts zu stoppen.


Lead: Vorschlag `modus/Start.tsx` → ath-zdk.


## Backend report — ath-pz7.15 (Pass 3: Befunde F1, F2, F4, F7, F8, F9 aus critical Runde 1)

Worktree `ath-pz715-b2` auf f9e9d41 (backend 1 und 2), nichts committet. Geändert: 11 Dateien (`git diff --stat`: 945 Zeilen dazu, 136 weg).

Did:

**F1 – `scripts/test-schreibpruefung.mjs`: Leser über das Symbol, nicht über den Namen**
- Je Aktionsdatei ein TypeScript-Programm im Speicher (`ts.createProgram`, ohne Bibliotheken und ohne Importe). Ob ein Bezeichner das gebundene `error` meint, entscheidet jetzt `checker.getSymbolAtLocation` (bei der Kurzform `{ error }` `getShorthandAssignmentValueSymbol`).
  - Folge: Ein zweites `const { error }`, ein `catch (error)` oder das `error` eines späteren Lesens decken keine Schreibung mehr.
  - Neu: `programmFuer`, `symbolVon`, `leser(fn, decl)`.
- Rückrufe werden verfolgt statt nach Text geprüft (`rueckrufPrueft`): `.then(cb)`, `.find/.some/.filter/…(cb)` und `for (const x of r)` gelten nur als geprüft, wenn der Rückruf das `error` seines Parameters liest. Vorher genügte das Wort „error“ irgendwo im Text (P4).
- Die Bauer-Regel (`q = q.eq(…)`) gilt nur noch für eine nicht abgewartete Bindung: `schicksal` merkt sich `erwartet`, `bindungGeprueft(name, fn, bauer)`.
  - Grund: Bei einem abgewarteten Ergebnis zählte vorher jedes `res.find(…)` als Fortsetzung der Abfrage. Gefunden über die neue Gegenprobe `findText`.
- Selbsttest:
  - neue kaputte Formen: P1_geschwister, P2_catch, P3_spaeteresLesen, P4_thenText, findText, forOfText, aeussererName;
  - neue heile Formen: geschwisterGeprueft, catchUndGelesen, kurzform, imInnerenBlockGelesen, thenMitError, thenMitName, forOfGeprueft, someZerlegt;
  - zusammen 49 Prüfungen (vorher 34).
- Der Kopfkommentar nennt die tatsächlichen Grenzen:
  - Jeder Bezug auf `error` zählt als Prüfung, auch `void error`.
  - `return r` gilt als weitergereicht.
  - Benannte Rückrufe gelten als verworfen.
  - `.rpc(…)` zählt nicht als Schreibaufruf.
  - `src/lib/**` deckt nur Teil 1 ab, und der arbeitet über den Text.
- **Funde im echten Code mit der strengeren Prüfung: keine.** 0 verworfene Schreibaufrufe in 48 Aktionsdateien, `AUSNAHMEN` bleibt leer.

**F2 – `scripts/test-belegung.mjs`, Abschnitt 8: Verdrahtung auf dem Syntaxbaum**
- `verdrahtung(quelle)` prüft `src/app/admin/blocks/actions.ts` in vier Punkten:
  - `planeMitErfasstenWerten` und `tagesBelegung` sind aus `@/lib/blocks/belegung` importiert und nicht in der Datei selbst definiert.
  - `deleteBlock` ruft `planeMitErfasstenWerten`.
  - `clearCells`, `setBlockWeeks`, `setBlockWeekdays`, `zieleSchreibenSchritte` und `zielTageOhneErfasste` rufen `tagesBelegung`.
  - Keine dieser sechs Funktionen enthält ein Zeichenkettenliteral mit `training_logs`.
- Vier Gegenproben, aus dem echten Text abgeleitet. Greift eine Ersetzung nicht, ist der Test rot.
  - K1: `deleteBlock` liest wieder selbst.
  - K2: `clearCells` liest neben `tagesBelegung` selbst.
  - K3: eine der sechs Funktionen umbenannt.
  - K4: `tagesBelegung` in der Datei nachgebaut.
  - Jede prüft den Wortlaut der Abweichung.

**F4 – 0 Zeilen beim Löschen nach Kennung**
- `src/app/akte/actions.ts`, 8 Aktionen auf `schreibAktion` + `s.geloescht(… delete({ count: "exact" }) …)`:
  - `deletePhysioSession` („Einheit“), `deleteInjuryHistory` („Eintrag“), `deleteAnamnesisTemplate` („Vorlage“), `deleteTestDef` („Test“), `deleteTestResult` („Testergebnis“), `deleteRehabPlanItem` („Übung“), `deleteInjuryTodo` („To-do“), `deleteRehabGoal` („Ziel“).
  - `audit(…, "delete", …)` steht nach `s.geloescht`. Bei 0 Zeilen wirft der Schritt vorher, also entsteht kein Protokolleintrag.
  - Die Erfolgsmeldungen sind unverändert.
- Die vier Stellen außerhalb der Akte, gleich umgestellt. **Bei keiner ist eine 0 legitim:**
  - `physio/termine/actions.ts` `deleteAvailabilityRule` und `deleteException` filtern zusätzlich nach `physio_id = me.id`. 0 heißt: eine fremde oder schon entfernte Regel. Vorher hieß beides „Behandlungszeit entfernt.“ bzw. „Ausnahme entfernt.“.
  - `training/freunde/actions.ts` `removeFriendship`: Hier lag die Frage am nächsten. Der Zielzustand „keine Freundschaft“ ist auch bei 0 erreicht, wenn die andere Seite schon entfernt hat. Die Aktion kann das aber nicht von „fremde Zeile, Zeilenregel lehnt ab“ unterscheiden, und der Satz nennt beides („schon weg oder keine Berechtigung“). Das ist dieselbe Abwägung wie beim Doppeltipp im Plan.
  - `admin/monitoring/tracker/profile-actions.ts` `deleteTrackerProfile`: 0 nach `darfProfilAendern` heißt inzwischen entfernt oder von der Zeilenregel abgelehnt.
- **Neue Kontrolle** in `scripts/test-actionguard.mjs`: Jedes `.delete(…)` mit `.eq("id", …)` in einer Aktionsdatei steht in `s.geloescht(…)`.
  - Ausnahmen stehen mit Datei, Funktion und Grund in `AUSNAHMEN_ID`, und jede muss genau eine Stelle treffen:
    - `tracker/actions.ts` `ruecknahme` (Rücknahme im Fehlerweg, laut Planprüfung ausgenommen);
    - `admin/exercises/actions.ts` `deleteExercise` (prüft `count` selbst, mit genauerer Meldung, B-55);
    - `admin/teams/actions.ts` `deleteTeam` und `deleteClub` (`lib/staff/loeschen.entfernen` prüft die zurückgegebenen Zeilen).
  - Diese drei Stellen hat die Kontrolle beim ersten Lauf selbst gefunden. Sie waren schon richtig und sind deshalb als Ausnahmen eingetragen.
  - Dazu eine Prüfung, dass in der Akte jedes `audit(…, "delete")` nach einem `s.geloescht` steht, mit Gegenprobe.

**F7 – `src/lib/blocks/belegung.ts`: Stücke begrenzt gleichzeitig**
- Neu im Modul, nicht exportiert: `stueckweise(werte, lies)` stückelt zu 150 Werten (`STUECK`, dieselbe Zahl wie `CHUNK` in `selectIn`). Es lässt höchstens `GLEICHZEITIG = 6` Stücke gleichzeitig laufen, jedes über `selectIn`.
  - Mit höchstens 150 Werten teilt `selectIn` nicht weiter, sondern blättert wie bisher.
  - Ein Fehler setzt `gescheitert`. Danach nimmt kein Arbeiter ein neues Stück, und der Wurf geht an den Aufrufer.
  - Die Reihenfolge der Zeilen bleibt die der Stücke (`ergebnisse[k]`, `.flat()`).
- Umgestellt sind `tagesBelegung` (Übungen und Einträge) und `tageDerPlaene` (bei 30 Plänen ein Stück, also gleich wie vorher). `src/lib/supabase/selectIn.ts` ist unverändert.
- `scripts/test-belegung.mjs`:
  - Neuer Takt `takt()`: Er zählt Runden, nicht Anfragen. Alle Anfragen, die vor den Antworten gestellt sind, gehören zu einer Runde.
  - Abschnitt 7 prüft:
    - die Runden für den Block mit 1 800 Tagen und 14 400 Übungen;
    - höchstens 2 × GLEICHZEITIG Anfragen je Runde;
    - dasselbe Ergebnis wie ohne Takt;
    - jedes der 96 Stücke mit Einträgen genau einmal;
    - einen Fehler im dritten Stück: Er wirft, und nach der Runde des Fehlers beginnt kein Stück mehr.
  - Die Attrappe kennt dafür `fehlerBei` und `uhr`.

**F8 – `src/lib/actionGuard.ts` `Schritte.geloescht`**
- `erwartet` ist jetzt optional (`erwartet?: number`) und steht nur bei einer Liste von Kennungen.
  - Ohne `erwartet`: wie bisher, „<X> wurde nicht gelöscht: schon weg oder keine Berechtigung.“.
  - Mit `erwartet` und 0 Zeilen: „<X>: 0 von m gelöscht – schon weg oder keine Berechtigung.“. Das gilt auch für m = 1, also kein „Pläne wurde …“ mehr.
  - Der Satz „n von m“ für 0 < n < m ist unverändert.
- Alle Plural-Aufrufer geben `erwartet` schon mit:
  - blocks:993 „Tage der wegfallenden Wochen“, :1100 „Gestrichene Tage“, :1414 „Pläne“;
  - plans:270 „Pläne“.
  - Am Code dieser Stellen musste nichts geändert werden.
- `scripts/test-actionguard.mjs`:
  - Satzprüfungen für m = 3 und m = 1;
  - eine Prüfung auf dem Syntaxbaum aller Aktionsdateien: `geloescht` über `.in(` hat `erwartet`, über `.eq(` nicht (29 Aufrufe in 11 Dateien, gezählt mit grep; der Test verlangt mehr als 10), mit zwei Gegenproben.

**F9 – ein angelegter Tag ist ein erledigter Schritt**
- `src/lib/plans/applyTemplate.ts` `getOrCreatePlanDayByDate(…, unitNo, s?: Schritte)`, nach dem Vorbild von `getOrCreateDay` in admin/plans:
  - Mit `s` liest der Helfer über `s.lies("Trainingstag lesen")`. Ein Lesefehler bricht ab, statt einen zweiten Tag anzulegen.
  - Das Anlegen läuft über `s.muss("Trainingstag <Datum> anlegen")`.
  - Ohne `s` ist alles wie bisher, Wortlaut eingeschlossen.
  - Eingebunden nur als `import type`.
- `src/app/admin/blocks/actions.ts` `uebernehmenSchritte` (Z. 876) reicht `s` hinein. Scheitert danach das Übertragen, heißt die Meldung „Teilweise gespeichert: Trainingstag 2027-01-05 anlegen. Nicht: Einheit 1 übertragen …“.
- `scripts/test-belegung.mjs` Abschnitt 6b, 8 Prüfungen: vorhandener Tag, angelegter Tag, gescheitertes Übertragen danach, Lesefehler, Anlegefehler, ohne `s` unverändert und die Aufrufstelle (Regex auf den Aufruf mit `s`).
- **Weitere Helfer derselben Form** (Scratch `helfer.mjs`, Syntaxbaum). Gesucht waren schreibende Funktionen aus der Datei selbst oder aus `src/lib`, gerufen in einem `schreibAktion`/`guard`-Rückruf oder in einer Funktion mit Parameter `s`:
  - Mit `s`: `ensurePlanDays` (6×), `archiveActivePlans` (3×), `uebernehmenSchritte`, `zieleSchreibenSchritte`, `getOrCreatePlanDayByDate` (neu), `getOrCreateDay` (plans, 2×), `getOrCreateTemplateDay` (templates, 3×), `coreSave` (2×), `checkinSchreiben`.
  - **Ohne `s`:** nur `waehleUebung` (`lib/training/e1rmNachTausch`), in `training/actions.ts:63` und `:81`. Nicht dieselbe Fehlerform: Danach folgt in der Aktion kein Schritt mehr, und ein Wurf des Helfers kommt als „Ergebnis unbekannt.“ an, nie als „Nicht gespeichert.“. Nicht geändert.
  - Grenze der Suche: Sie erkennt nur Aufrufe über einen Bezeichner und schreibende Funktionen erster Stufe. Eine `lib`-Funktion, die nur über eine andere `lib`-Funktion schreibt, sieht sie nicht.

Why:
- F1: Die Kontrolle ist Satz 4. Ein Prüfwerkzeug, das sich mit zwei ungelesenen `error` selbst blendet, ist schlimmer als keines. Das Symbol ist die Antwort, die der Typprüfer schon hat; ein eigener Gültigkeitsbereich wäre eine zweite Antwort gewesen. Die Textregel in Rückrufen hatte dieselbe Form und stand ein paar Zeilen weiter: zweite Aufrufstelle, Familie „Halb umgestellt“.
- F2: „A unit-tested helper never proves its consumer is wired up.“ Die Gegenproben kommen aus dem echten Text. So prüft die Kontrolle genau die Rückkehr der alten Form und läuft nicht still ins Leere, wenn sich die Datei ändert.
- F4: Die 0-Zeilen-Regel steht einmal in `Schritte.geloescht`. Ein zweiter `if (count === 0)`-Zweig an zwölf Stellen wäre eine zweite Antwort gewesen.
  - Folge: Fehlermeldungen dieser zwölf Aktionen beginnen jetzt mit „Nicht gelöscht. <X> löschen fehlgeschlagen: …“ statt mit der rohen Datenbankmeldung (Plan Backend 3).
  - Die Akte revalidiert jetzt auch nach einem Fehler (Plan Backend 5).
- F7: Begrenzt gleichzeitig statt alles auf einmal. 96 gleichzeitige Anfragen gegen eine Datenbank, die auch die Seiten anderer Nutzer bedient, wären eine neue Last. 6 folgt dem Vorschlag aus dem Review und ist eine Konvention, nicht gemessen. Den Join-Weg (`training_exercises!inner`) habe ich nicht genommen: Er hätte die Definition „erfasst“ in eine zweite Form gebracht.
- F8: Ein Plural-Wort mit einem Einzahl-Verb lässt sich nur durch einen Satz ohne Verb, das sich nach dem Wort richtet, sicher vermeiden. Die Zahl ist dort ohnehin die nützlichere Auskunft.
- F9: Das Schrittprotokoll ist die eine Stelle, die über „Nicht gespeichert“ entscheidet. Ein Helfer, der schreibt, muss darin stehen.

Evidence:
- `node scripts/test-schreibpruefung.mjs` → `OK – 49 Pruefungen gruen (573 Dateien, 1626 Funktionen; 48 Aktionsdateien, 0 Ausnahmen).`
  - Gegenproben als mutierte Kopie im Scratch (`mutiere-schreib.mjs <name>`, dann `node mutant-<name>.mjs --wurzel <worktree>`). Jede ist rot genau an der gemeinten Form:
    - M1 Leser wieder über den Namen → `FAIL … „P1_geschwister"`, `„P2_catch"`, `„P3_spaeteresLesen"`, `„aeussererName"` → `4 von 49 Pruefungen fehlgeschlagen.`
    - M2 `.then` wieder über den Text → `FAIL … „P4_thenText"` → `1 von 49`.
    - M3 Bauer-Regel auch für abgewartete Ergebnisse → `FAIL … „findText"` → `1 von 49`.
    - M4 for-of wieder über den Text → `FAIL … „forOfText"` → `1 von 49`.
  - Die Probedatei des Reviews (`--wurzel …/ath-pz715-crit/critical/probe-schreib`) gibt 5 Funde, vorher keine:
    - `actions.ts:6 p1Geschwister – gebunden, error nie gelesen`
    - `:8 p1Geschwister – gebunden, error nie gelesen`
    - `:15 p2Catch – gebunden, error nie gelesen`
    - `:26 p3SpaeteresLesen – gebunden, error nie gelesen`
    - `:37 p4ThenText – then ohne error`
- `node scripts/test-belegung.mjs` → `belegung: 55/55 Prüfungen bestanden` (vorher 33). Gegenproben am Modul mit dem Edit-Werkzeug, danach zurückgenommen:
  - **F7a**, alte Form (`stueckweise` gibt alle Werte an ein `selectIn`): `FAIL Runden: … erwartet 22  erhalten 122`. **Runden vorher 122, nachher 22**, beide vom Takt gezählt, gleicher Block. Das Review hatte 121 gerechnet. Der Unterschied: Die 1 800 Tage brauchen 2 Runden, nicht 1. Die Aufteilung 2 + 24 + 96 bzw. 2 + 4 + 16 ist hergeleitet, die Summen sind gemessen.
  - **F7b**, letztes Stück fällt weg: 21 Prüfungen rot, u. a. `tageDerPlaene: alle 1 800 Tage … erhalten 0`, `tagesBelegung: der letzte Tag ist erfasst … erhalten false`.
  - **F7c**, Fehler verschluckt: 8 rot, u. a. `Fehler im dritten Stück der Einträge: wirft … erhalten undefined`, `Lesefehler: tagesBelegung wirft …`.
  - **F7d**, nach dem Fehler weiter: Zuerst blieb das **grün**. Der Test zählte die Anfragen, sobald der Wurf ankam, und die übrigen Arbeiter liefen danach weiter. Ich habe den Test korrigiert (`uhr.ruhig()`, Zählung nach Runden).
    - Die heile Fassung beginnt dann 8 Stücke, nicht 6. Die Erwartung war zu eng: In der Fehlerrunde kommen auch die Antworten der Stücke 1 und 2 an, und deren Arbeiter nehmen sich je ein Stück, bevor der Fehler bekannt ist. Die Prüfung heißt jetzt „nach der Runde des Fehlers beginnt kein Stück mehr“ und „höchstens 11 Stücke begonnen statt 96“.
    - Danach F7d → `FAIL nach der Runde des Fehlers beginnt kein Stück mehr … erwartet 0  erhalten 85`, `FAIL höchstens 11 Stücke begonnen statt 96`.
  - **F2 am echten Code** (`clearCells` liest selbst statt über `tagesBelegung`): `FAIL Verdrahtung: … erhalten ["clearCells:2183: liest training_logs selbst","clearCells: ruft tagesBelegung nicht"]`. Die abgeleiteten Gegenproben K2–K4 wurden dabei ebenfalls rot, weil ihre Grundlage nicht mehr heil war. Zurückgenommen; `git diff` an der Datei zeigt danach nur die F9-Zeilen.
  - **F9**, Helfer ohne Schritt (`if (angelegt.error) throw` statt `s.muss`): `FAIL F9: angelegter Tag steht im Protokoll … erhalten ["neu",[]]`, `FAIL F9: danach gescheitert – Teilweise gespeichert …`, `FAIL F9: Anlegen scheitert – Nicht gespeichert …` → `52/55`.
  - **F9b**, Aufrufstelle ohne `s`: `FAIL F9: uebernehmenSchritte reicht s an getOrCreatePlanDayByDate` → `54/55`.
- `node scripts/test-actionguard.mjs` → `OK – 99 Pruefungen gruen` (vorher 80; zwei erwartete Protokollzeilen `unbenannt Error` wie bisher).
  - **F8**, Satz immer in der Einzahl: `FAIL Liste mit 0 Zeilen (m = 3): Satz ohne Einzahl-Verb … erhalten "Pläne wurde nicht gelöscht: …"`, ebenso für m = 1 → `2 von 88`.
  - **F4 am echten Code** (`deleteRehabGoal` zurück auf die Form vor F4): `FAIL Löschen nach Kennung: jedes in s.geloescht … erhalten ["src/app/akte/actions.ts:843 deleteRehabGoal"]` → `1 von 96`.
  - Erster Lauf der neuen Kontrolle ohne Ausnahmen: `deleteExercise`, `deleteTeam` und `deleteClub` gefunden, geprüft und als begründete Ausnahmen eingetragen (siehe oben).
- Nach allen Mutationen: `grep -rn MUTATION src scripts` → leer.
- `npx tsc --noEmit` → ohne Ausgabe (Exit 0), nach den Code-Änderungen.
- `node scripts/check.mjs -q` → `GRUEN – tsc und 120 Testskripte (206.1 s)`, einmal am Ende; vorher `memory_pressure -Q` → 63 % frei.
- Nicht gelaufen: `next build`, `next lint`, Gerät, `angriffe.mjs`, die lokale Datenbank (laut Brief nicht anfassen).
  - Die Runden in F7 sind Runden der Attrappe. Wie lange eine Runde gegen die echte Datenbank dauert, ist nicht gemessen, und die Zahl 6 auch nicht.
  - Die zwölf F4-Aktionen sind nur über Quelltext und Regeltest geprüft, nicht im laufenden System.

Aufrufer der geänderten Aktionen (Familie „Halb umgestellt“; Rückgabetypen unverändert, `tsc` grün):
- F4:
  - `components/akte/AkteView.tsx` und `InjuryDetailView.tsx` (Akte-Löschungen);
  - `physio/AvailabilityManager.tsx:165, :383` und `friends/FriendsManager.tsx:106, :148, :178` (über `run`);
  - `monitoring/tracker/TrackerProfileList.tsx:40` (liest `r`).
  - **Ohne Auswertung:** `components/akte/AnamnesisTemplateBuilder.tsx:131` (`await deleteAnamnesisTemplate(t.id)`) und `components/akte/TestDefsManager.tsx:94` (`await deleteTestDef(d.id)`). Dort bleibt ein `ok:false` still, jetzt auch bei 0 Zeilen. Das gehört frontend; nicht angefasst.
- F9: `getOrCreatePlanDayByDate` ohne `s` an `admin/blocks/week-actions.ts:211` und `lib/plans/applyTemplate.ts:164`, dazu über `getOrCreatePlanDay` an `applyTemplate.ts:151` und `admin/templates/actions.ts:1342`. Verhalten dort unverändert.

Vorschlag ARCHITEKTUR.md (docs-Durchgang):
- Zeile `lib/blocks/belegung`: „gestückelt, höchstens 6 Stücke gleichzeitig (`GLEICHZEITIG`)“.
- Zeile `lib/actionGuard`: „`Schritte.geloescht(antwort, x, erwartet?)` – `erwartet` nur bei Listen“.

Befunde (nicht behoben, Vorschlag für Beads):
1. class h: Ohne `s` verwirft `getOrCreatePlanDayByDate` weiter den Lesefehler des vorhandenen Tages. Dann entsteht ein zweiter Tag derselben Einheit, an `week-actions.ts:211` (`copyBlockWeek`) und `applyTemplate.ts:151/:164`. Dasselbe gilt für `planStart` (nur Altspalten `week`/`weekday`, Folge: Woche 1). Mit `s` ist es behoben. Files: `src/lib/plans/applyTemplate.ts`, `src/app/admin/blocks/week-actions.ts`. Size: S. Passt zu ath-6j0.
2. class h: `test-schreibpruefung` zählt `.rpc(…)` nicht als Schreibaufruf. In den Aktionsdateien stehen 9 `.rpc(`-Aufrufe (blocks 3, fortschritt 2, exercises 1, einrichtung 1, tageswerte 1, hub 1); ob sie schreiben, habe ich nicht geprüft. Size: S. Passt zu ath-6j0.
3. class h, frontend: `AnamnesisTemplateBuilder.tsx:131` und `TestDefsManager.tsx:94` werten das Ergebnis nicht aus (siehe oben). Size: S.
4. class h: Der Abschnitt „Löschen nach Kennung“ erfasst nur `.eq("id", …)`. Listen mit `.in("id", …)` ohne `geloescht` sieht er nicht, z. B. `zuordnung-actions.ts:111`; dort gehört das Löschen zum Umhängen und meldet `n` selbst. Size: S.

Questions raised:
- Datenschutz (F4): Das Zugriffsprotokoll der Akte schreibt „delete“ jetzt nur noch nach einer gelöschten Zeile, damit behauptet der Nachweis nach Art. 5 Abs. 2 DSGVO keine Löschung mehr, die nicht stattfand. Offen bleibt die Frage aus Pass 1: Soll eine Löschung abbrechen oder zurückgenommen werden, wenn ihr Protokolleintrag scheitert? Heute: gelöscht, mit Hinweis.
- Die Testdaten sind synthetisch (Kennungen, Datumsangaben), keine Gesundheitswerte. Ins Server-Protokoll gehen bei den neuen `schreibAktion`-Stellen nur Vorgang und Code.

Blockers: none

Blocked tool calls: none

Übrig gebliebene Dateien:
- Im Scratch (`/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz715-b2/backend/`), neu in diesem Pass: `mutiere-schreib.mjs`, `mutant-name.mjs`, `mutant-thenText.mjs`, `mutant-bauer.mjs`, `mutant-forOfText.mjs`, `helfer.mjs`, dieser Bericht.
- Die Testskripte legen wie bisher Ordner `belegung-*` und `guard-*` im System-Temp an.
- Im Worktree nur die 11 geänderten Dateien aus `git status`; keine neue Datei.


### Zusammenführung (Lead, 27.12.2026)
frontend 3 = 6f115cf, backend 3 per cherry-pick = 01f8abe. `tsc` ohne Ausgabe, `check.mjs` GRUEN (120 Testskripte). Der Punkt „frontend muss AnamnesisTemplateBuilder und TestDefsManager auswerten“ (backend 3, Befund 3) ist auf dem Task-Branch schon erledigt: beide laufen über `melde`.


### Review, Runde 2

## Critical review — ath-pz7.15
Reviewing: diff fe631f5..01f8abe (6f115cf frontend 3, 01f8abe backend 3), Tiefe standard, Runde 2
Verdict: concerns

Kurzfassung:
- F1 bis F9 aus Runde 1 sind an ihren Stellen geschlossen. Kein Befund der Klasse a oder b.
- F7 hält: Kein Stück geht verloren oder wird doppelt gelesen. Nach einem Fehler wird kein neues Stück begonnen, und der Wurf erreicht den Aufrufer vor dem ersten Löschen. Ich habe vier eigene Mutationen laufen lassen, jede wurde rot.
- F4 hält an allen zwölf Stellen: Eine legitime 0 wird nicht zum Fehler, auch nicht in `removeFriendship`. Der Protokolleintrag „delete" steht erst nach einer echten Löschung. Die Rechteprüfungen sind unverändert.
- Offen sind vier h-Befunde. Zwei davon sind Achsen der neuen Kontrollen (N1, N2), zwei liegen in der Oberfläche nach einer verlorenen Antwort (N3, N4).

Findings:
  - scripts/test-belegung.mjs:523-574 (`VERDRAHTUNG`/`verdrahtung`, Abschnitt 8) — Problem: Die Kontrolle prüft, dass die sechs Funktionen `tagesBelegung` bzw. `planeMitErfasstenWerten` aufrufen und kein Literal `training_logs` enthalten. Ob das Ergebnis das Löschen tatsächlich sperrt, prüft sie nicht. · Trigger: Mutation im Scratch, `clearCells` (actions.ts:2191): `const free = targetDays.filter((d) => !locked.has(d));` → `const free = targetDays;`. `node scripts/test-belegung.mjs` → `belegung: 55/55 Prüfungen bestanden`. Damit würden Tage mit erfassten Werten wieder geleert, und die Einträge gingen per Cascade mit. Eine zweite Mutation (`erfasst: locked` → `belegt: locked`) wurde nur rot, weil der Ankertext der Gegenprobe K2 nicht mehr passte (`FAIL Gegenprobe greift nicht: 0 Treffer …`). Die Hauptprüfung „Verdrahtung" blieb grün. Das ist also kein Fang. · Fix: Am Syntaxbaum je Funktion prüfen, dass der Wert, der aus dem Lesen kommt (`erfasst`/`locked`/`gesperrt`), in der Bedingung vor dem Löschen steht. Oder die Aktionsprobe aus backend 2 (`aktionen-vergleich.cjs`) ohne Netz gegen die Attrappe einchecken; sie prüft das Verhalten statt des Aufrufs. · Owner: backend · Class: h — heute sperren alle sechs Stellen richtig (gelesen); es fehlt die Kontrolle, die das hält · In diff: ja

  - src/app/admin/monitoring/actions.ts:161, src/app/admin/monitoring/cmj/actions.ts:88, src/app/admin/monitoring/submax/actions.ts:73, src/app/admin/blocks/matchday-actions.ts:57, src/app/admin/monitoring/tracker/zuordnung-actions.ts:150 (Achse der Kontrolle in scripts/test-actionguard.mjs, `loeschNachId`) — Problem: Der Abschnitt „Löschen nach Kennung" erfasst nur `.eq("id", …)`. Diese fünf Aktionen löschen ein bestimmtes Objekt über einen natürlichen Schlüssel, zum Beispiel `player_id` + `log_date` + `session_no` oder `player_id` + `test_date`. Sie lesen `error`, aber nicht die Zahl der Zeilen. Bei 0 Zeilen melden sie „Test entfernt." bzw. „Spieltag entfernt.". Zweite Achse derselben Kontrolle: Ein Abfrage-Bauer in einer Variable wird nicht erkannt (`const t = supabase.from(…); await t.delete().eq("id", id)`). Probe im Scratch an `deleteTestDef` mit dieser Form und `s.muss` statt `s.geloescht` → `OK – 99 Pruefungen gruen`. Im echten Code kommt die Form beim Löschen nach `id` heute nicht vor (grep über alle `.delete(` in `src/app/**/*actions*.ts`). · Trigger: Zum Beispiel löscht `deleteCmjTest` einen schon entfernten Test oder eine Zeile, die die Zeilenregel (`cmj_delete`: `can_coach_player`) ablehnt. Die Antwort ist trotzdem „Test entfernt.". · Fix: Die fünf Stellen auf `s.geloescht` mit `{ count: "exact" }` stellen. In der Kontrolle als „ein Objekt" jede `.delete()`-Kette zählen, die nur `.eq` hat (kein `.in`, `.gt` usw.), mit Ausnahmeliste. Oder die Stellen ausdrücklich als Ausnahmen mit Grund eintragen. · Owner: backend · Class: h — falsche Erfolgsmeldung, kein Verlust; dieselbe Abwägung wie F4 · In diff: nein (die Stellen sind älter; die Kontrolle ist im Diff). Vorschlag: an ath-6j0 anhängen, neben backend 3 Befund 4 (`.in("id")`).

  - src/components/teams/TeamsManager.tsx:279-284 (`<select key={`ref:${fehlerFuer(…)}`} defaultValue={t.reference_dataset_id}>`) — Problem: Nach einem Wurf („Ergebnis unbekannt") geschieht dies: Der Hook erhöht den Zähler und baut das Feld neu auf, noch bevor `router.refresh()` die Antwort hat. Das neue Feld startet also mit dem alten Wert. Kam das Speichern trotzdem an, liefert die Seite danach den neuen Wert, aber nur als `defaultValue`. Ein `<select>` übernimmt einen geänderten `defaultValue` nach dem Mounten nicht: React setzt die Optionen aus `defaultValue` nur beim Mounten oder wenn `multiple` umspringt. So steht dort die alte Referenz, gespeichert ist die neue. Bei den `<input>`-Feldern (Name, „Zugang bis", Gruppenzeit, Dauer) hängt es daran, ob React den Wert beim Mounten über `node.value` setzt; das habe ich nicht geprüft. Die Herleitung stammt aus dem Verhalten von React DOM, nicht aus einer Beobachtung am Bildschirm. · Trigger: Admin wählt eine Referenz, die Antwort geht verloren, gespeichert ist sie trotzdem. Die Meldung sagt „Bitte prüfen". Die Auswahl zeigt die alte Referenz, bis die Seite ganz neu geladen wird. · Fix: Den gespeicherten Wert in den Schlüssel nehmen, etwa `key={`ref:${t.reference_dataset_id ?? ""}:${fehlerFuer(…)}`}`, ebenso bei den anderen Feldern mit `fehlerFuer`. Dann baut sich das Feld neu auf, sobald die Seite einen anderen Stand liefert. · Owner: frontend · Class: h — braucht eine verlorene Antwort, und die Meldung sagt „prüfen"; keine falschen Daten gespeichert · In diff: ja (die Schlüssel stehen im Diff; das Verhalten bestand schon mit dem alten Zähler)

  - src/components/akte/IntakeWizard.tsx:93-112 (`createAndAdvance`, Wurf bei `createInjury`) — Problem: Nach einem Wurf bleibt der Assistent in Schritt 2, der Knopf wird wieder frei, und die Meldung lautet „Ergebnis unbekannt. Bitte prüfen.". Wo zu prüfen ist, sagt sie nicht, und die Seite liest nicht neu. Der Kommentar in derselben Funktion (Z. 113-116) nennt die Folge eines zweiten Klicks selbst: „Ein zweiter Klick legte eine zweite Verletzung an". Vor frontend 3 blieb der Knopf gesperrt. Jetzt ist ein zweiter Versuch möglich, und war die erste Verletzung angelegt, entsteht eine doppelte Akte-Eintragung (Art. 9). Der Satz „Ergebnis unbekannt" selbst stimmt. · Trigger: Physio legt eine Verletzung an, die Antwort geht verloren, angelegt ist sie trotzdem. „Weiter" ein zweites Mal → zwei Verletzungen mit derselben Diagnose. · Fix: Nach dem Wurf nicht einfach erneut anlegen lassen. Etwa den Satz „Ergebnis unbekannt. Bitte in der Akte prüfen, bevor du sie noch einmal anlegst." mit `router.refresh()`, oder den Knopf durch einen Verweis auf die Akte ersetzen. · Owner: frontend · Class: h — braucht eine verlorene Antwort; ein doppelter Eintrag lässt sich löschen, kein Verlust · In diff: ja

Class closed (Runde 2, je Kontrolle):
- `test-schreibpruefung.mjs` (F1): **class closed** für die genannte Klasse, also dafür, dass ein fremdes `error` eine Schreibung deckt (P1 bis P4, äußerer Name). Was offen bleibt, steht ehrlich im Kopf: jeder Bezug zählt als Prüfung (`void error`), benannte Rückrufe, `.rpc` (backend 3 Befund 2), `src/lib`. Keine neue Achse.
- `test-belegung.mjs` Abschnitt 7 (F7): **class closed**. Runden, Gleichzeitigkeit, verlorene, doppelte und falsch einsortierte Stücke, ein verschluckter Fehler und Weiterlesen nach einem Fehler werden jeweils rot (Mutationen unten).
- `test-belegung.mjs` Abschnitt 6b (F9): **class closed**. Die Prüfung der Aufrufstelle ist ein Regex auf genau diese Argumentform und wird bei einer Umformatierung rot, nicht grün.
- `test-belegung.mjs` Abschnitt 8 (F2): offen ist die Achse „Ergebnis sperrt das Löschen" (N1). Geschlossen ist die Achse „wer liest": eigene Lesung, Nachbau, fehlende Funktion.
- `test-actionguard.mjs` (F4, F8): F8 **class closed**. F4 offen auf zwei Achsen: Löschen eines Objekts über einen natürlichen Schlüssel und Abfrage-Bauer in einer Variable (N2). Dazu kommt `.in("id")` aus backend 3 Befund 4, schon erfasst.
- F6 (`Gemeldet`): **class closed** für `RowActions`/`GroupActions`. Eigene Probe: `remove: async (id) => removeTrainingExercise(planId, id)` → `npx tsc --noEmit` Exit 2, `TS2322 … Property '__gemeldet' is missing`. Zurückgestellt.

Evidence:
- **Punkt 1, F1 bis F9 aus Runde 1:**
  - F1: geschlossen in `scripts/test-schreibpruefung.mjs:333-366` (`programmFuer`, `symbolVon`, `leser`) und `:372-377` (`rueckrufPrueft`). Meine Probedatei aus Runde 1 gibt jetzt 5 Funde statt 0 (`node scripts/test-schreibpruefung.mjs --wurzel …/critical/probe-schreib` → `actions.ts:6, :8 p1Geschwister`, `:15 p2Catch`, `:26 p3SpaeteresLesen`, `:37 p4ThenText – then ohne error`, Exit 1). Am echten Code: `OK – 49 Pruefungen gruen (575 Dateien, 1629 Funktionen; 48 Aktionsdateien, 0 Ausnahmen)`. Mutation: `leser` wieder über den Namen (`&& symbolVon(n) === sym` gestrichen) → `FAIL … „P1_geschwister"`, `„P2_catch"`, `„P3_spaeteresLesen"`, `„aeussererName"`, `4 von 49`.
  - F2: geschlossen für den Aufruf, `test-belegung.mjs` Abschnitt 8. Achse offen (N1).
  - F3: geschlossen, `useActionResult.ts` (`fehlerJeFeld`, `run(fn, feld)`, `fehlerFuer`). Alle früheren `fehler`-Schlüssel sind umgestellt: grep über `src` nach `fehlerFuer` und nach dem alten `fehler` aus dem Hook. Es bleiben nur fremde, lokale `fehler`-Variablen. Umgestellt sind TeamsManager (Name, bis, ref je Mannschaft, bis je Verein), GroupsManager (Zeilenschlüssel `g.id`, drei Feldschlüssel), KadersettingManager und TemplateEditor. Jeder Schlüssel nutzt dieselbe Zeichenkette wie sein `run(…, feld)`, verglichen Zeile für Zeile. Den Rest nach einem Wurf beschreibt N3.
  - F4: geschlossen an den zwölf Stellen (Punkt 3).
  - F5: geschlossen, `useFolgtProp.ts`. Nur `CycleVbgConsent` war der Befund; ModuleToggle, TemplateVisibilityControl und WarmupBlock wurden mitgezogen (Punkt 5).
  - F6: geschlossen (siehe oben).
  - F7: geschlossen (Punkt 2).
  - F8: geschlossen, `actionGuard.ts:245-262`. `erwartet?` ist optional, und der 0-Satz einer Liste lautet „<X>: 0 von m gelöscht – …". Der Test hat Satzprüfungen für m = 3 und m = 1 und eine Prüfung am Syntaxbaum: `.in(` mit `erwartet`, `.eq(` ohne.
  - F9: geschlossen (Punkt 4).
- **Punkt 2, `stueckweise` (belegung.ts:96-118).** Gelesen:
  - `k = naechstes++` läuft synchron, also nimmt jeder Arbeiter jedes Stück genau einmal.
  - `ergebnisse[k]` behält die Reihenfolge.
  - `Promise.all` löst nur auf, wenn kein Arbeiter geworfen hat. Dann sind alle Plätze gesetzt, und `.flat()` überspringt keine Lücke.
  - Ein Wurf setzt `gescheitert` und verwirft `Promise.all`. Laufende Nachbarn lesen zu Ende, ihre Ergebnisse gehen verloren. Ein zweiter Wurf ist von `Promise.all` schon behandelt, also gibt es keine unbehandelte Ablehnung.
  - Doppelte Zeilen sind ausgeschlossen: Die Tage sind entdoppelt (`new Set`), jede Übung hat genau einen `day_id`, jeder Eintrag genau eine `training_exercise_id`. Damit liegt jede Zeile in genau einem Stück.
  - `selectIn` mit höchstens 150 Werten teilt nicht weiter (`CHUNK = 150`, selectIn.ts:23) und blättert nach `id`.
  - „Erfasst" heißt weiter eine Zeile in `training_logs` zu einer Übung des Tages (`belegungAus` unverändert).
  - Ich habe die Runden für den Block nachgerechnet: Tage 2 (1 800 Zeilen, erste Seite mit Zählung, dann Seite 2). Übungen 12 Stücke, also 2 Wellen zu je 2 Runden = 4. Einträge 96 Stücke, also 16 Wellen zu je 1 Runde = 16. Summe 22. Der Test misst 22, vorher 122.
  - Mutationen auf der Kopie, je eine pro Lauf: (a) `!gescheitert` gestrichen → `FAIL nach der Runde des Fehlers beginnt kein Stück mehr … erhalten 85`, `FAIL höchstens 11 Stücke`. (b) Fehler verschluckt (`return` statt `throw`) → 7 rot, u. a. `FAIL Lesefehler: tagesBelegung wirft statt „nichts erfasst"`, `FAIL Meldung beim Löschen … erhalten "Ergebnis unbekannt …"`, `FAIL Fehler im dritten Stück der Einträge: wirft … erhalten undefined`. (c) keine Grenze (`length: stuecke.length`) → `FAIL Runden … erwartet 22 erhalten 5`, `FAIL dabei höchstens zwei Anfragen je Stück`. (d) Ergebnis am falschen Platz (`ergebnisse[naechstes - 1]` nach dem `await`, das lässt Lücken) → `FAIL tagesBelegung: genau die Tage mit Einträgen` (19 statt 39 Tage), `FAIL jedes der 96 Stücke … erhalten 56`. Jede Mutation wurde rot an der gemeinten Prüfung.
- **Punkt 3, F4 (zwölf Löschungen).** Diff gelesen: akte (8), physio/termine (2), freunde (1), tracker/profile-actions (1).
  - Rollen- und Rechteprüfungen stehen unverändert vor `schreibAktion`: `canTreatRole`, `requirePhysio` mit `.eq("physio_id", me.id)`, `requireUser`, `darfProfilAendern`.
  - `audit(…, "delete")` folgt in `deletePhysioSession` und `deleteInjuryHistory` erst auf `s.geloescht`; `audit` wirft nie (akte:29-51).
  - Legitime 0: Für `removeFriendship` erlaubt `friendships_delete` (0043:53-54) beiden Seiten das Löschen. Eine 0 heißt also nur „schon weg" (die andere Seite oder ein Doppeltipp) oder „fremde Zeile". Der Satz nennt beides. `FriendsManager.run` zeigt `r.message`, und die Aktion revalidiert auch im Fehlerfall (`danach`).
  - Ausnahmen: `deleteExercise` prüft `count` selbst (exercises:197-211), `deleteTeam`/`deleteClub` prüfen über `.select("name")`.
  - Meldungen und Protokoll: In den Meldungen stehen nur der Gegenstand und `KEINE_ZEILE`/`NEU_LADEN`. Ins Protokoll gehen Vorgang und Code. Kein Gesundheitswert in einer Meldung oder einer Protokollzeile.
  - `node scripts/test-actionguard.mjs` → `OK – 99 Pruefungen gruen`. Mutation `deletePhysioSession` `s.geloescht` → `s.muss` → `FAIL Löschen nach Kennung … ["src/app/akte/actions.ts:319 deletePhysioSession"]`, `FAIL Akte: audit „delete" erst nach s.geloescht … ["deletePhysioSession"]`, `2 von 99`. Probe mit einem Bauer in einer Variable: grün (N2).
- **Punkt 4, F9.** Diff von `applyTemplate.ts`:
  - Ohne `s` ist alles wie vorher: Lesefehler verworfen, Anlegefehler mit demselben Satz. Die Aufrufer `week-actions.ts:211`, `applyTemplate.ts:151/164` und `templates:1342` sind unverändert.
  - Mit `s`: `s.lies` für das Lesen, `s.muss("Trainingstag <Datum> anlegen")` für das Anlegen. In `uebernehmenSchritte` (blocks:876-899) folgt danach „Zieltag prüfen" und „Einheit n übertragen". Scheitert einer davon, war der Tag wirklich angelegt, „Teilweise gespeichert: Trainingstag … anlegen" stimmt also. Ein vorhandener Tag erzeugt keinen Schritt.
  - Anmerkung, kein neuer Befund: `planStart` (applyTemplate.ts:24-31) verwirft seinen Lesefehler auch MIT `s` (Folge: Altspalte `week` = 1). Der Kopfkommentar („mit `s` … ein Lesefehler bricht ab") und der Satz „Mit `s` ist es behoben" in backend 3 Befund 1 stimmen also nur für das Lesen des Tages. Bitte beim Anlegen des Beads für Befund 1 mitschreiben.
- **Punkt 5, F3 und F5.**
  - `useFolgtProp`: Es setzt den Zustand während des Zeichnens nur, wenn sich die Prop ändert (`Object.is`). Danach ist `gesehen === wert`, es gibt also keine Schleife.
  - Optimistisch: ModuleToggle und WarmupBlock rollen bei `!r.ok` zurück. Nach einem Wurf liefert die Seite neu (`router.refresh` im Hook). Ist die Prop anders, folgt die Anzeige, sonst bleibt der zurückgerollte Stand. Beides stimmt mit der Datenbank überein, solange `gesehen` dem letzten gespeicherten Stand entspricht.
  - Diese Voraussetzung, dass die Seite nach jedem Erfolg neu liest, habe ich je Stelle geprüft:
    - `CycleVbgConsent`: `router.refresh()` nach Erfolg.
    - `TemplateVisibilityControl`: `router.refresh()` nach Erfolg.
    - `setClubPhysioBooking`: `revalidatePath` in `danach`, immer.
    - `setWarmupDone`: `revalidatePath("/training")` nach Erfolg (training/actions.ts:410). Ob Next damit auch `/training/[dayId]` in der Antwort der Aktion neu liefert, habe ich nicht am laufenden System geprüft.
    - Liest eine künftige Stelle mit `useFolgtProp` nach dem Erfolg nicht neu, bleibt nach einer späteren verlorenen Antwort ein falscher Stand stehen. Heute erreicht das keine Stelle, deshalb kein Befund. Ein Satz dazu im Kopf von `useFolgtProp` wäre billig.
  - Keine `router.refresh`-Schleife: `fehlerFuer` steht nur in `key`s, in keinem `useEffect` (grep).
  - Text, der in anderen Feldern getippt wurde, bleibt, weil jedes Feld seinen eigenen Schlüssel hat.
- **Punkt 6, gefangene Würfe.** Diffs gelesen.
  - Jeder `catch` wirft `isNextControlFlow` weiter.
  - Nichts bleibt gesperrt:
    - IntakeWizard: `setBusy(false)` vor `return`, und der Anamnese-Zweig läuft zu `setBusy(false)` durch.
    - ReferenceManager: `add` setzt `busy` zurück, `upload` hat keins.
    - ExerciseImport: `busy` aus, die Zeilen werden geleert.
    - TemplateEditor: `ausfuehren` mit `setBusy(false)`.
    - EinrichtungWeitere läuft über eine Transition.
    - PhysioManager: `tu` mit `setBusy(false)`.
  - „Ergebnis unbekannt" steht nur im Zweig eines Wurfs, der Satz stimmt dort also. „Anamnese: Ergebnis unbekannt" unterscheidet sich korrekt von „Anamnese nicht gespeichert". Die Lücke beim zweiten Versuch beschreibt N4.
  - `isNextControlFlow` kommt aus `@/lib/actionGuard`, das ohnehin schon `useActionResult` (Client) importiert. Der Build von frontend 3 ist laut Bericht grün.
- **Punkt 7, Kontrollen:** siehe „Class closed". Die Berichte frontend 3 und backend 3 tragen beide `Blocked tool calls`.
- **Repo unberührt.** Alle Mutationen liefen in der entpackten Kopie `…/critical/r2` (`git archive 01f8abe`). Danach habe ich sie mit einem frisch entpackten `r2-ref` verglichen: `diff -rq -x node_modules r2-ref r2` → nur `tsconfig.tsbuildinfo` in r2 (von meinem `tsc`-Lauf), sonst gleich. Worktree: `git status --untracked-files=all --short` → keine Ausgabe. `git diff --exit-code --stat` → keine Ausgabe, Exit 0.

Not checked:
- `check.mjs` ganz, `next build` und `tsc` am Worktree (Sache des Leads). `tsc` lief nur einmal auf der Kopie, für die F6-Probe.
- Kein Gerät und kein laufendes System. Ob `<input>`-Felder nach einem Wurf dem neuen `defaultValue` folgen (N3) und ob `revalidatePath("/training")` die Tagesseite in der Antwort der Aktion erneuert, ist am Bildschirm zu bestätigen. Eine verlorene Antwort lässt sich auf dem Gerät schwer erzeugen.
- Die acht `useFormState`-Stellen mit `meldungsArt` (nicht in der Liste).
- `ExerciseRow`/`GroupBlock` über die Typprobe hinaus.
- Ob es im echten Bestand Konten oder Zeilen gibt, die eine der 0-Zeilen-Lagen erreichen (Vermutung, ich kann sie nicht prüfen).

Blocked tool calls: none

Questions raised:
- Datenschutz (N4): Nach einem Wurf beim Anlegen einer Verletzung kann ein zweiter Klick einen doppelten Akte-Eintrag (Art. 9) erzeugen. Er ist löschbar, und sein Löschen steht jetzt auch richtig im Zugriffsprotokoll.

Vorgeschlagene Beads:
- N1, N3, N4 liegen im Diff. Nach den Runden-Regeln entscheidet der Lead: ein kleiner Durchgang oder Ledger (class:h, Size S je Befund).
- N2: an ath-6j0 anhängen (Files: die fünf Aktionsdateien, `scripts/test-actionguard.mjs`; Size S).

Übrig gebliebene Dateien (alle im Scratch `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz715-crit/critical/`): `r2.tar` (Archiv von 01f8abe), `r2/` (entpackte Kopie mit Symlink `node_modules` und `tsconfig.tsbuildinfo`), `r2-ref/` (frisch entpackte Vergleichskopie), dieser Bericht. Im Worktree nichts. Nichts gestartet, nichts zu stoppen.


### Entscheidung des Leads nach Runde 2
Kein Befund a oder b. N1 (backend 4), N3 und N4 (frontend 4) in einem kleinen Durchgang, vom Lead abgenommen; N2 an ath-6j0 angehängt, zusammen mit den Befunden 1, 2 und 4 aus backend 3 und `planStart`. Keine Runde 3.


## Frontend report — ath-pz7.15 (Durchgang 4: N3, N4, Satz in useFolgtProp)

Did:

**N3 – Felder mit `fehlerFuer` folgen dem gespeicherten Stand, ohne Text und Fokus zu verlieren**
- Der Schlüssel allein reicht nicht für beides. Ein `key` mit dem gespeicherten Wert baut das Feld nach JEDEM erfolgreichen Speichern neu auf. Betroffen wäre vor allem „Zugang bis" und die Uhrzeit: Ein Datum stellt man in mehreren Schritten, jeder speichert (`onChange`), und jedes Mal ginge Fokus und weitergetippter Text verloren. Darum eine andere kleine Form: neue Datei `src/components/StandFeld.tsx` mit `StandInput` und `StandSelect` (ein Hook `useStand` darin). Das Feld bleibt unkontrolliert (`defaultValue={gespeichert}`), der Hook setzt den Wert am Element, ohne es neu zu bauen:
  - Misserfolg (`fehler` zählt hoch): Das Feld zeigt immer wieder den gespeicherten Stand (wie der bisherige Neuaufbau).
  - Die Seite liefert einen anderen gespeicherten Stand (auch nach einem Wurf, dessen Speichern doch ankam): Das Feld folgt, wenn es unberührt ist (zeigt noch den alten Stand) oder gerade nicht den Fokus hat. Ein Feld, in dem jemand tippt, behält Text und Fokus. Das schließt auch das `<select>` ein, das einen geänderten `defaultValue` selbst nicht übernimmt.
- Umgestellt (kein `key={…fehlerFuer…}` bleibt, `grep` über `src` leer): `TeamsManager` (Name, „Zugang bis", Referenz je Mannschaft; „Zugang bis" je Verein), `GroupsManager` (Name, Uhrzeit, Dauer; die Dauer als `String(g.duration_min ?? "")`), `KadersettingManager` (Name), `TemplateEditor` (Name). Aussehen, Klassen, Anordnung unverändert. Kommentare in `useActionResult.ts` und `GroupsManager.tsx` nennen jetzt die neue Form statt des `key`.

**N4 – `IntakeWizard`: ein Wurf beim Anlegen der Verletzung**
- Wurf bei `createInjury`: bleibt in Schritt 2, `router.refresh()`, der Satz lautet „Ergebnis unbekannt. Bitte prüfen. Die Verletzung kann schon angelegt sein: Sieh in der Akte nach, bevor du sie noch einmal anlegst." Der Knopf „Verletzung anlegen & weiter" ist dann ersetzt durch zwei vorhandene Knopfformen: `btn-primary` als Verweis „Akte öffnen und prüfen" (`${basePath}/${playerId}`, beide Routen existieren: `/physio/akte/[playerId]`, `/admin/akte/[playerId]`) in einem neuen Tab, damit die Eingaben dieses Schritts stehen bleiben; daneben `btn-secondary` „Trotzdem noch einmal anlegen". Ein zweites Anlegen ist damit ein eigener, benannter Schritt; derselbe Knopf, auf den man eben getippt hat, legt nichts mehr an. Ein Neustart des Assistenten (Seite neu laden) setzt den Zustand zurück.
- Die anderen Stellen nach einem Wurf, je Stelle:
  - `ReferenceManager.add`: Ein zweiter Klick **verdoppelt** (die Aktion hat keinen Doppelschutz, `reference-actions.ts:32`). Gefixt, so klein wie oben: Satz nennt die Liste unten („Sieh in der Liste unten nach, bevor du ihn noch einmal anlegst"); die Liste wird bereits neu gelesen. Der Knopf bleibt derselbe; **offen**: kein eigener Knopf wie im Wizard (ein Datensatz gleichen Namens ist ohne Gesundheitsbezug und löschbar).
  - `ReferenceManager.upload`: Ein zweiter Upload derselben Datei **verdoppelt** die Zeilen (reines `insert`, `reference-actions.ts:52`). Der Weg ist aber schon ein eigener Schritt (Datei erneut wählen). Gefixt als Satz: „Sieh bei „Datensätze" in der Liste nach, bevor du die Datei noch einmal hochlädst" (die Liste zeigt je Datensatz die Zeilenzahl, `rowCount`). **Offen**: Es gibt keine Möglichkeit, doppelte Zeilen einzeln zu entfernen, nur den ganzen Datensatz zu löschen.
  - `TemplateEditor` „Anwenden", je Art:
    - Wochen-Template (`createPlansFromWeekTemplate`): Ein zweiter Klick **verdoppelt** (neuer Plan je Athlet, keine Prüfung auf vorhandene). Gefixt: Satz nennt die Athleten („Sieh bei den Athleten nach …"), der Knopf heißt danach „Trotzdem noch einmal erstellen".
    - Block-Template: **verdoppelt nicht still.** Ein zweiter Klick stößt bei den schon angelegten aktiven Plänen auf die vorhandene Rückfrage „Aktiver Plan vorhanden bei …" (`actions.ts:1935`). Ein Plan ohne `archived_at` wäre der Auslöser; war der erste Plan nicht angelegt, geht der zweite Klick normal durch. Nicht geändert.
    - Tag-Template (`applyTemplateToAthletes`, `"day"`): **verdoppelt nicht**, es überschreibt denselben Ziel-Tag im bestehenden Plan. Hierzu habe ich nur den Anfang der Aktion gelesen (`actions.ts:1154-1193`), nicht, ob es bei keinem vorhandenen Plan einen anlegt; dann gäbe es beim zweiten Klick einen Plan (`loadActivePlan` fände ihn aber). Geschätzt, nicht an der Aktion zu Ende gelesen.

**`useFolgtProp.ts`**: Ein Absatz im Kopf: Wer den Hook benutzt, muss die Seite nach jedem Erfolg neu lesen (`router.refresh()` oder `revalidatePath` in der Aktion), sonst bleibt nach einer späteren verlorenen Antwort ein falscher Stand stehen.

Why:
- N3: Die Aufgabe nannte die Falle selbst. Ein `key` mit gespeichertem Wert hätte N3 geschlossen und dafür bei „Zugang bis" und der Uhrzeit Fokus und Text nach jedem Speichern verworfen. Die Komponente ist die kleinste Form, die beides hält, und ersetzt elf Stellen mit einem Muster (Satz 1).
- N4: Der Satz allein („prüfen") ließ den Weg offen, derselbe Knopf legte erneut an. Der Auftrag verlangte einen Weg in die Akte und einen bewussten zweiten Schritt.

Evidence:
- `npx tsc --noEmit` → keine Ausgabe (nach der letzten Änderung).
- `node scripts/check.mjs design` → `GRUEN – tsc und 2 Testskripte (3.3 s)`.
- `grep -rn "key={.*fehlerFuer" src` → leer.
- **Nicht geprüft** (kein Browser, App nicht gestartet): dass `StandInput` bei Misserfolg tatsächlich zurücksetzt, ein `<select>` dem neuen Stand folgt und ein Datumfeld beim Weitertippen den Fokus behält; dass `<Link target="_blank">` mit `btn-primary` wie ein Knopf aussieht. Die Herleitung stammt aus dem Verhalten von React (unkontrollierte Felder, `el.value` im Effekt), nicht aus einer Beobachtung. Für den Gerätedurchgang: Admin → Mannschaften, Datum „Zugang bis" in zwei Schritten ändern (Fokus bleibt), und umbenennen mit einer abgelehnten Aktion (Feld zeigt den alten Namen). `next build` und ganzes `check.mjs` laufen beim Lead.
- Ein Test, der dies rot machen könnte, fehlt: Die Testskripte kompilieren kein JSX (`StandFeld.tsx` ist Komponente, nicht `lib/`).

Questions raised: none

Blockers: none

Vorschlag für Beads (nicht gebaut): `ReferenceManager.upload` und `add` ohne Doppelschutz in der Aktion (backend, class h, S: Eindeutigkeit des Namens bzw. Import mit Schlüssel); Wochen-Template „Plan erstellen" ohne Prüfung auf bereits angelegten gleichen Plan (backend, class h, S).

Blocked tool calls: none

Übrig gebliebene Dateien: im Worktree 8 geänderte Dateien (`IntakeWizard`, `GroupsManager`, `KadersettingManager`, `ReferenceManager`, `TeamsManager`, `TemplateEditor`, `useActionResult.ts`, `useFolgtProp.ts`) und neu `src/components/StandFeld.tsx`. Sonst nichts; nichts gestartet.


## Backend report — ath-pz7.15 (Pass 4: N1 aus critical Runde 2)

Worktree `ath-pz715-b2` auf 383f431, nichts committet. Geändert: nur `scripts/test-belegung.mjs` (`git diff --stat`: 1 Datei, 174 Zeilen dazu, 3 weg; die drei weg sind die alte Resolve-Zeile, die alte `select`-Zeile und die alte Cascade-Kommentarzeile, ersetzt). Am Anwendungscode nichts.

Did:
- **Verhaltenstest statt Syntaxbaum.** Neuer Abschnitt 9 „Das Ergebnis sperrt das Löschen“ in `scripts/test-belegung.mjs`. Die echte `src/app/admin/blocks/actions.ts` läuft gegen die vorhandene Attrappe des Tests, ohne Netz.
  - Geladen über `ts.transpileModule`, als `.ts`-Lader in `Module._extensions` (keine Typprüfung, die macht `tsc`). Nicht über `sucrase` wie die Probe aus Pass 2: `sucrase` steht nicht in `package.json`, es kommt nur als Abhängigkeit von Tailwind mit (`package-lock.json`). `typescript` importiert der Test schon.
  - Ersetzt sind nur `next/cache`, `@/lib/supabase/server` (gibt die Attrappe) und `@/lib/auth` (`requireManagerWrite`). Alles aus `@/lib` ist echt: `belegung`, `actionGuard` und `applyTemplate` aus der tsc-Ausgabe, die der Test oben schon baut (dieselben Fassungen, die die Abschnitte 1–7 prüfen); der Rest (`calendar`, `matrix`, `week`, `acwr`, `activePlan`, `plans/warmup`, `db/schreiben`) über den Lader aus `src/lib`. Dafür fällt die Umlenkung von `@/lib/x` auf `src/lib/x` zurück, wenn tsc die Datei nicht übersetzt hat.
- **Attrappe erweitert, keine zweite:** `delete({count})` mit Cascade wie in den Migrationen (Plan → Tage → Übungen → Einträge, 0001_init.sql Z. 51/63/79; Übungen → Alternativen, 0009), `update`, `insert`, `.select()` nach einer Schreibung gibt die Zeilen zurück, dazu `maybeSingle`, `gte`, `lte`. Die Lesewege der Abschnitte 1–8 sind unverändert (55 alte Prüfungen weiter grün).
- **Daten:** ein kleiner Block mit zwei Plänen (Athlet A, B), je vier Tagen (Mo/Mi, zwei Wochen) und je Tag zwei Übungen und einem Warm-up. Erfasst hat nur A am Mittwoch der zweiten Woche (Tag `P1-t3`, 4 Einträge). Der freie Vergleichstag ist `P1-t2`. Wochentage mit Node nachgerechnet: 2027-01-04 und 01-11 sind Montag (1), 01-06 und 01-13 Mittwoch (3).
- **Je Funktion drei bis vier Prüfungen, 24 neue, zusammen 79:**
  - immer: die Übungen des erfassten Tages bleiben (`["P1-t3-u0","P1-t3-u1","P1-t3-w"]`), und alle 4 Einträge bleiben;
  - dazu die genaue Antwort der Aktion und ein Nachweis, dass sie tatsächlich gearbeitet hat. Sonst bestünde der Test auch, wenn die Aktion vorher an der Attrappe scheitert (Satz 4):
    - `deleteBlock("blk", true)`: nur `P1` bleibt; Antwort „… 1 Plan/Pläne entfernt · 1 behalten …“;
    - `clearCells`: der freie Tag ist leer;
    - `setBlockWeeks("blk", 1)`: genau die Sperrmeldung, alle 8 Tage bleiben;
    - `setBlockWeekdays("blk", [1])`: genau die Sperrmeldung, alle 8 Tage bleiben;
    - `zieleSchreibenSchritte` über `applyTemplateToCells` → `vorlageAnwenden`: der freie Tag trägt die Vorlage (`["ex-vorlage"]`);
    - `zielTageOhneErfasste` über `warmupLoeschen` → `lib/plans/warmup.warmupEntfernen` (echt): am freien Tag fehlt nur das Warm-up.
  - Die erwarteten Meldungen habe ich gegen den Code gelesen (Zählung `free`/`locked`, `applied`/`skipped`, `weg`/`gesperrt`), bevor ich sie übernommen habe.
- Dateikopf: Abschnitt 9 nachgetragen.
- Abschnitt 8 (wer liest) bleibt, wie er ist. Abschnitt 9 ersetzt ihn nicht: Mit dem kleinen Block sieht er keine Lesung, die hinter der 1 000. Zeile abschneidet. Das decken 2–8.

Why:
- N1 verlangt eine Kontrolle für „das Gelesene sperrt“. Am Syntaxbaum hätte das je Funktion eine eigene Form gebraucht, denn die sechs Sperren sehen verschieden aus: Filter `!locked.has`, frühes `return` bei `belegt.size`, eine Bedingung in einem `filter`-Rückruf, ein zurückgegebenes `frei`. So eine Prüfung bleibt grün, sobald jemand die Form ändert, ohne dass die Sperre fällt, oder sie fällt um, obwohl die Sperre hält. Der Verhaltenstest prüft die Folge, auf die es ankommt: Der Tag mit erfasster Leistung bleibt stehen, samt Einträgen.
- Klein genug: 174 Zeilen dazu, Attrappe und Abschnitt 9 zusammen (`git diff --stat`). Der ganze Test läuft in 2,58 s (`/usr/bin/time -p`, real; ein Lauf auf dieser Maschine, darin auch der tsc-Schritt, den der Test schon vorher hatte).

Evidence:
- `node scripts/test-belegung.mjs` → `belegung: 79/79 Prüfungen bestanden` (vorher 55/55).
- `npx tsc --noEmit` → keine Ausgabe, Exit 0 (vorher `memory_pressure -Q` → 64 % frei).
- **Mutationen**, je eine pro Lauf, auf einer Kopie im Scratch. `mutiere-sperre.mjs <name>` schreibt `mutant-actions-<name>.ts` und eine Testkopie `mutant-sperre-<name>.mjs`, die alle drei Lesestellen der Aktionsdatei (6b, 8, 9) auf die Kopie lenkt und sonst den Worktree benutzt. Jede Ersetzung muss genau einmal treffen, sonst bricht das Skript ab.
  - **Kontrolle `heil`** (Kopie ohne Mutation) → `79/79`.
  - **deleteBlock**: `planIds.filter((id) => !lockedPlans.has(id))` → `planIds` → `FAIL Sperre deleteBlock: Antwort` („2 Plan/Pläne entfernt“), `FAIL … nur der Plan ohne Einträge ist weg` (erhalten `[]`), `FAIL … Übungen des erfassten Tages bleiben` (erhalten `[]`), `FAIL … alle 4 Einträge bleiben` (erhalten 0) → `75/79`.
  - **clearCells** (die Mutation des Reviews): `const free = targetDays;` → `FAIL Sperre clearCells: Antwort` („2 Einheit(en) geleert“), `FAIL … Übungen des erfassten Tages bleiben` (erhalten `[]`), `FAIL … alle 4 Einträge bleiben` (erhalten 0) → `76/79`.
  - **clearCells, zweite Mutation des Reviews** (`erfasst: locked` → `belegt: locked`): Jetzt fängt Abschnitt 9 sie selbst: `FAIL Sperre clearCells: Antwort` („0 Einheit(en) geleert · 2 behalten“), `FAIL … der freie Tag ist geleert`. Dazu wie im Review K2 über den Ankertext (`Gegenprobe greift nicht`) → `75/79`.
  - **setBlockWeeks**: `if (belegt.size > 0)` → `if (false)` (nur die Stelle mit „wegfallenden Wochen“) → `FAIL … Antwort` (erhalten `{"ok":true,"message":"Block umfasst jetzt 1 Wochen."}`), `FAIL … alle 8 Tage bleiben` (4), `FAIL … Übungen des erfassten Tages bleiben` (`[]`), `FAIL … alle 4 Einträge bleiben` (0) → `75/79`.
  - **setBlockWeekdays**: dieselbe Mutation an der Stelle mit „zu streichenden Tagen“ → `FAIL … Antwort` („Trainingstage angepasst.“), `FAIL … alle 8 Tage bleiben` (4), `FAIL … Übungen …` (`[]`), `FAIL … Einträge` (0) → `75/79`.
  - **zieleSchreibenSchritte**: `if (id == null || lockedDays.has(id)) return false;` → `if (id == null) return false;` → `FAIL … Antwort` („2 Einheit(en) gesetzt“), `FAIL … Übungen des erfassten Tages bleiben` (erhalten `["neu-00001"]`, der Tag wurde geleert und neu beschrieben), `FAIL … alle 4 Einträge bleiben` (0) → `76/79`.
  - **zielTageOhneErfasste**: `[...new Set(targetDays)].filter((d) => !locked.has(d))` → `[...new Set(targetDays)]` → `FAIL … Antwort` („2 Aufwärmübung(en) aus 2 Einheit(en) entfernt.“), `FAIL … Übungen des erfassten Tages bleiben` (erhalten ohne `P1-t3-w`) → `77/79`. Die Einträge bleiben hier richtigerweise, denn das Warm-up trägt keine.
  - Jede Mutation wurde rot an der gemeinten Prüfung „Übungen des erfassten Tages bleiben“ der mutierten Funktion. In keinem Lauf wurde eine Prüfung einer anderen Funktion rot. Abschnitt 8 („Verdrahtung“) blieb in allen sieben Läufen grün, außer dem Ankertext von K2 bei `clearCellsBelegt`. Genau das war die Lücke aus N1.
- Die sechs Sperren halten heute beim Lesen und laut Test. Keine Frage an den Lead nötig.
- Repo: `git status --short --untracked-files=all` → nur ` M scripts/test-belegung.mjs`. `src/app/admin/blocks/actions.ts` unverändert, alle Mutationen nur in den Kopien im Scratch.
- Nicht gelaufen (laut Brief Sache des Leads): `node scripts/check.mjs`, `next build`, `next lint`, Gerät, lokale Datenbank.

Bewusst nicht abgedeckt:
- `setBlockWeeks`/`setBlockWeekdays` sperren über `belegt` (Übungen vorhanden), nicht nur über `erfasst`. Im Testblock liegt der erfasste Tag im wegfallenden Bereich, und jeder Tag hat Übungen. Eine Mutation `belegt` → `erfasst` an diesen beiden Stellen bliebe also grün. Ob die Sperre auch bei Inhalten ohne Einträge greift, ist eine andere Regel als N1 und nicht geprüft.
- `zieleSchreibenSchritte` nur im Modus „ersetzen“ (über `applyTemplateToCells`), nicht „luecken“. `zielTageOhneErfasste` nur über `warmupLoeschen`, nicht über `warmupAnwenden` (dieselbe Funktion, dasselbe `frei`).
- Die Attrappe kennt keine Zeilenregeln (RLS), keine `nullsFirst`-Sortierung und keine Schreibfehler. Fehlerwege sind in Abschnitt 5 und in `test-actionguard.mjs` geprüft, nicht hier.
- Der Abschnitt hängt an den genauen Erfolgs- und Sperrmeldungen. Ändert jemand einen Wortlaut, wird der Test rot, nicht grün. Gewollt, aber der Test muss dann mitgezogen werden.

Questions raised:
- none. Die Testdaten sind synthetisch (Kennungen, Datumsangaben, Satznummern), keine Gesundheitswerte.

Blockers: none

Blocked tool calls: none

Übrig gebliebene Dateien:
- Im Scratch (`/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz715-b2/backend/`), neu in diesem Pass: `mutiere-sperre.mjs`; je Mutation `mutant-actions-<name>.ts` und `mutant-sperre-<name>.mjs` für `heil`, `deleteBlock`, `clearCells`, `clearCellsBelegt`, `setBlockWeeks`, `setBlockWeekdays`, `zieleSchreibenSchritte`, `zielTageOhneErfasste` (16 Dateien); dieser Bericht.
- Der Test legt wie bisher Ordner `belegung-*` im System-Temp an, je Lauf einer (12 Läufe in diesem Pass: 4 am Worktree, 8 Kopien im Scratch).
- Im Worktree nur die geänderte Testdatei, keine neue Datei. Nichts gestartet, nichts zu stoppen.

Vorschlag ARCHITEKTUR.md: keiner (kein neues Modul, keine neue Regel).


## Device check — ath-pz7.15
Checking: 9dcf420 (HEAD der Worktree), round 1, lanes web (headless Tab, Port 3115) on macOS-Headless-Browser
Verdict: mismatch

Hinweis zu den Belegen: Die Bäume stehen hier im Bericht (aus den Browser-Antworten abgeschrieben); die Screenshots liegen im Orca-Temp-Ordner `/var/folders/1x/70y7fb993b1byg8mgy8k2b2r0000gn/T/orca-browser-screenshots/` und nicht im Scratch. Eine Datei pro Schritt habe ich nicht geschrieben; die Schritte sind unten je mit ihrem Befund benannt.

Steps:
  - admin 1. Sperrprobe umbenennen (" X" angehängt, Feld verlassen) → erwartet Fehlermeldung sichtbar, Feld zeigt "Sperrprobe" · sah: keine Meldung, Feld zeigte " XSperrprobe" nach dem Verlassen (Tab, dann Klick auf Überschrift), Reload nicht separat geprüft · mismatch · Tree: Seite "Vereine & Mannschaften", Textbox Sperrprobe. Hinweis: Der Cursor stand beim Eintippen am Feldanfang, daher " XSperrprobe" statt "Sperrprobe X". Danach per gleichem Namen wieder auf "Sperrprobe" gesetzt.
  - admin 2. "Abbruchprobe Y" tippen, Feld nicht verlassen, Fehler in Sperrprobe davor → nicht herstellbar: Sperrprobe war nach Schritt 1 wieder "Sperrprobe", also gab es keine Ablehnung vor dem Tippen · not run (Reihenfolge). Ich habe "Abbruchprobe Y" ohne Verlassen getippt (Feld zeigte es) und danach "Abbruchprobe" zurückgesetzt und per Klick auf Überschrift gespeichert.
  - admin 3. Löschen Abbruchprobe: OK / Abbrechen / Abbrechen → Team bleibt, auch nach Reload, keine Fehlermeldung · match · Dialoge: (1) "Mannschaft „Abbruchprobe“ löschen?" (2) "Auch ALLE Athletenprofile von „Abbruchprobe“ endgültig löschen – inkl. Logins, Trainings- und Gesundheitsdaten?\n\nOK = mitlöschen · Abbrechen = Athleten behalten (es folgt eine letzte Frage)" (3) "Nur die Mannschaft „Abbruchprobe“ löschen? Die Athleten bleiben ohne Mannschaft.\n\nOK = löschen · Abbrechen = nichts löschen" · Tree nach Reload: Textbox "Abbruchprobe" vorhanden.
  - admin 4. Löschen Loeschprobe: OK / Abbrechen / OK → weg nach Reload; /admin/players Suche "Bela Ludwig" → da, ohne Mannschaft · match · Dialoge wie oben mit "Loeschprobe"; Tree nach Reload: Loeschprobe nicht mehr in der Liste; Bela Ludwig: "@demo_bela.ludwig32 · Torwart" ohne Mannschaftsangabe.
  - admin 5. Löschen Sperrprobe: OK / Abbrechen / OK → Fehlermeldung sichtbar, Team bleibt nach Reload · match · Meldung: "Die Mannschaft wurde nicht gelöscht. Meldung: Sperrprobe: abgelehnt" (rotes Band unter der Zeile, Screenshot sichtbar ohne Scrollen). Nach Reload Sperrprobe vorhanden (Screenshot).
  - admin 6. Abbruchprobe → "Abbruchprobe neu", Reload → neuer Name da; zurück auf "Abbruchprobe" · match · Tree nach Reload: Textbox "Abbruchprobe neu"; danach "Abbruchprobe" gespeichert.
  - admin 6b. Zugang bis: Tag/Monat/Jahr getippt (15.06.2027), Fokus blieb · match · Reload: "2027-06-15". Zweite Änderung 01.07.2028, Reload · match · Reload: "2028-07-01". Nebenwirkung: Abbruchprobe hat jetzt Zugang bis 01.07.2028.
  - trainer 7. /admin/templates, Sperrvorlage löschen, OK → Meldung, Vorlage bleibt · match · Meldung: "Vorlage wurde nicht gelöscht: schon weg oder keine Berechtigung. Bitte die Seite neu laden und prüfen." Hinweis: /admin/templates leitet auf /admin/planung?t=vorlagen um; Sperrvorlage nach Reload in der Liste.
  - trainer 8. Probevorlage: Kniebeuge (Beine) hinzufügen, Sätze 3, Reload → Übung und 3 Sätze da · match · Tree nach Reload: "Kniebeuge", Textbox "3 Sätze". Umbenennen in "Probevorlage neu", Reload → da · match. Hinweis: Die Palette öffnete sich, der erste Klick fügte nichts hinzu; Hinzufügen gelang über Suchfeld + Enter.
  - trainer 9. Gruppe "Probegruppe" (Mo, 17:00) anlegen, zu "Probegruppe 2" umbenennen, Reload → alles da · match · Tree nach Reload: textbox "Probegruppe 2", InputTime 17:00. Löschen → Dialog "Gruppe „Probegruppe 2“ löschen?", OK → weg nach Reload · match.
  - trainer 10. Block "Probeblock" für 1. Mannschaft, Start heute, 1 Woche, Trainingstage inkl. heute → Block öffnet, Matrix zeigt Kader · match (Teil 1). Start: Das Datumsfeld nahm getippte Teile nicht stabil an (Tag 26, Monat/Jahr 0, später Jahr 0026); mit fill 2026-12-27 normalisiert die App auf Montag 21.12.2026 (ist so gewollt laut "wird auf Montag gelegt"). Vorlage: "Probevorlage neu" über "Vorlage wählen" und Zelle; die Zelle "So 27.12." wurde nur bei Aaron Bauer gefüllt (Anzeige "Probevorlage neu, 1 Übungen"). Die anderen 21 Zellen blieben leer · mismatch (nicht alle heutigen Zellen gefüllt). Standardeinstellung "Laufende Pläne archivieren" war angehakt; nicht geändert.
  - athlet 11. Login demo_aaron.bauer61, 393×852, Training heute: Kniebeuge 3 Sätze da · match. Kein Aufwärmen vorhanden. Satz erfasst (8 Wdh, 97,5 kg, RIR 2 als Speichertap), Reload: Fortschritt "1 erledigt" · match.
  - trainer 12. Heutige Zellen von Aaron Bauer und Aaron Gruber markiert, Leeren → Aaron Bauer (Eintrag) bleibt sichtbar vor Reload, Gruber leer. Keine Meldung "bereits erfasst" im Baum. Nach Reload: Aaron Bauers Zelle ist leer ("–"), Block zeigt "0 Einheiten geplant" · mismatch (Eintrag verschwand; Meldung fehlt).
  - trainer 13. Block löschen: kein JavaScript-Dialog, sondern Dialog im Seiteninhalt: "Block löschen?" / "22 Pläne gehören zu diesem Block." Buttons: "Nur den Rahmen auflösen · Pläne bleiben", "Block und Pläne löschen", "Abbrechen"; Fußzeile: "Pläne, in denen ein Athlet bereits Werte erfasst hat, bleiben in beiden Fällen erhalten." Gewählt: "Block und Pläne löschen". Danach Seite /admin/planung?t=bloecke mit "Bitte eine Mannschaft über den Hub öffnen." (kein Erfolgstext) · mismatch. Athlet danach: /training/878d… liefert 404, und "Sonntag, 27.12., heute" hat kein Training mehr. Der erfasste Satz ist damit nicht erhalten, obwohl die Fußzeile das zusichert.
  - physio 14. /physio/akte → 404 (Server-Log: "GET /physio/akte 404"). Die Akte liegt unter /physio/akte/[playerId]; über die Liste "Verletzt" (Colin Jung) kam ich nicht dorthin (Klick blieb auf /physio) · not run (Pfad wie geschrieben nicht erreichbar; "Verletzung aufnehmen" nicht erreicht).
  - athletin 15. /training/zyklus, Abschnitt "VBG-Prämienverfahren": "Für VBG-Export freigeben" → "freigegeben" / "Freigabe widerrufen"; Reload: bleibt · match. "Freigabe widerrufen" → "nicht freigegeben"; Reload: bleibt · match.

Konsole und Dev-Server (Port 3115, Build 9dcf420):
  - Keine unbehandelte Ausnahme im Konsolen-Log. Warnungen: "No default component was found for a parallel route rendered on this page. Falling back to nearest NotFound boundary." (Seite /physio/akte, 404) und "Blocked attempt to show a 'beforeunload' confirmation panel" (nach Navigation im Training).
  - Dev-Server-Log: keine 500. Erwartete Ablehnung: "Server-Action fehlgeschlagen: deleteTemplate 0-zeilen" (Sperrvorlage). Auffällig: "GET /physio/akte 404".

Pending lanes: none (web-Lane lokal; android, ios: keine auf dieser Maschine geplant)
Blocked tool calls: keine
Lokaler Stand nach dem Lauf (Testdaten, durch die App verändert): Abbruchprobe Zugang bis 01.07.2028; Probevorlage umbenannt zu "Probevorlage neu" mit Kniebeuge (3 Sätze); Block "Probeblock" und seine Pläne gelöscht; Aarons Training vom 27.12. entfernt. App-Server (bwnf6arey) gestoppt; Tab geschlossen. Kein Emulator im Spiel.


### Bewertung des Leads, Gerät Runde 1
- **Schritte 12 und 13 (Eintrag weg):** Der Satz stand nie in der Datenbank. `pg_stat_user_tables` für `training_logs` zeigt danach 0 gelöschte Zeilen, und das Training wurde nicht abgeschlossen: Bis dahin liegen Sätze nur im Browser (`localStorage`, `TrainingDayView.tsx`). Die Sperre konnte ihn nicht sehen. Runde 2 wiederholt den Weg mit abgeschlossenem Training und Protokoll-Auslöser.
- **Schritt 1:** keine Meldung und keine Protokollzeile `renameTeam`; ob die Aktion gelaufen ist, ist offen. Runde 2, mit Wartezeit.
- **Schritt 10:** Es war eine Zelle markiert, die Vorlage traf deshalb nur sie. **Schritt 14:** Pfad im Auftrag falsch. Beides in Runde 2.


## Device check — ath-pz7.15
Checking: 9dcf420 (HEAD der Worktree, unverändert gegenüber Runde 1), round 2, lanes web (headless Tab, Port 3115) on macOS-Headless-Browser
Verdict: mismatch

Hinweise zu den Belegen: Die Bäume sind als Textdateien im Scratch-Ordner abgelegt (`device-2-<schritt>-a.ax.txt`), die Screenshots liegen daneben (`device-2-<schritt>-a.png`, nur Scratch). Schritt 1 nutzt den Browser-Snapshot plus Seitentext; die Serverzeile ist aus dem Dev-Server-Log zitiert.

Steps:
  - admin 1. "Sperrprobe" per fill auf "Sperrprobe X", Tab, 5 s warten → erwartet Fehlermeldung ohne Scrollen, Feld "Sperrprobe" · sah: rote Meldung unten im Bild sichtbar "Nicht gespeichert. Mannschaft umbenennen fehlgeschlagen: Sperrprobe: abgelehnt.", Feld zeigt "Sperrprobe" (Fokus wanderte auf das Datumsfeld "dd.mm.yyyy" der Zeile) · match · scratch: device-2-1-a.ax.txt (screenshot device-2-1-a.png) · Server-Log: "Server-Aktion fehlgeschlagen: renameTeam P0001" (zweimal, Zeilen 34 und 37 des Dev-Server-Logs)
  - admin 2. Erneut "Sperrprobe X", Tab, sofort Fokus in "Abbruchprobe" und type " Y" → Fehler für Sperrprobe noch da, getippter Text in Abbruchprobe erhalten, Fokus bleibt · sah: Feld zeigt "YAbbruchprobe" (Cursor am Feldanfang, Leerzeichen sichtbar), Meldung unverändert, Fokusring am Abbruchprobe-Feld · match · device-2-2-a.ax.txt, device-2-2-a.png. Danach "Abbruchprobe" per fill zurückgesetzt, Klick auf Überschrift.
  - trainer 3. Block "Probeblock 2" für "1. Mannschaft", Start 27.12.2026, 1 Woche, Trainingstage inkl. So, anlegen, öffnen; keine Zelle markieren; Vorlage "Probevorlage neu" wählen → 22 Zellen am 27.12. gefüllt, Meldung notieren · sah: Block angelegt, Start wurde auf Mo 21.12.26 gelegt, Trainingstage Mo Mi Fr So. Hinweis "Keine Auswahl — eine Vorlage trifft den ganzen Kader." Nach Wahl der Vorlage nur der Hinweis "Eine Tagesvorlage hat keinen eigenen Wochentag. Markiere die Zellen, in die sie soll." Erst nach Klick auf den Spaltenkopf "So 27.12." und "Ersetzen · 22" entstand "✓22 Einheit(en) gesetzt." und in allen 22 Zellen des So "Probevorlage neu 1 Übungen" · mismatch (die Vorlage allein füllte nichts; Spaltenkopf und Ersetzen-Schaltfläche nötig; Datumsfeld nur über fill auf input[type=date] korrekt setzbar, Tippen sprang auf 02.11. bzw. 26.0026) · device-2-3-a.ax.txt, device-2-3-a.png
  - trainer 4. Erste drei Zeilen notieren, Aaron Bauer suchen · sah: 1 Aaron Bauer (Flügel), 2 Aaron Gruber (Zentrales Mittelfeld), 3 Anton Gruber (Offensives Mittelfeld); Aaron Bauer in Zeile 1 · match · device-2-4-a.ax.txt
  - athlet 5. Training heute öffnen, Kniebeuge 1 Satz (8 Wdh, 60 kg, RIR 2), Training abschließen über Menü, speichern, Meldung notieren, reload → Satz da · sah: Eintrag per Tastatur (Gewicht war mit 97,5 vorbelegt, auf 60 geändert). Menü "Übersicht öffnen" → "Training abschließen" → Dialog "1 von 3 Sätzen eingetragen · 2 offen – sie werden nicht gespeichert", Schaltfläche "Training speichern". Keine Felder für Anstrengung oder Dauer im Baum. Nach Speichern Weiterleitung auf /training, dort "Athletiktraining erledigt". Eine Erfolgsmeldung wurde im Baum nicht gesehen. Nach Neuladen von /training/d483d9a5-… : "Sätze erledigt: 1", "Satz 2 von 3, 1 erledigt", 8 Wdh, 60 kg · match für "Satz da", mismatch für die verlangte Meldung (keine Meldung "gespeichert" beobachtet) · device-2-5-a.ax.txt
  - trainer 6. Zellen So 27.12. von Aaron Bauer und Aaron Gruber markieren, "Leeren" → Meldung wörtlich; nach Neuladen Bauer gefüllt, Gruber leer · sah: Meldung "✓1 Einheit(en) geleert · 1 behalten, dort wurden bereits Werte erfasst." Nach Neuladen Bauer "Probevorlage neu ✓ 1", Gruber "–" · match · device-2-6-a.ax.txt
  - trainer 7. Block "Löschen" → "Block und Pläne löschen", Ziel und alle Meldungen notieren · sah: Dialog im Seiteninhalt "Block löschen?" / "22 Pläne gehören zu diesem Block, 21 Einheiten sind befüllt." Schaltflächen "Nur den Rahmen auflösen · Pläne bleiben", "Block und Pläne löschen", "Abbrechen"; Fußzeile "Pläne, in denen ein Athlet bereits Werte erfasst hat, bleiben in beiden Fällen erhalten." Nach dem Klick: Landung auf /admin/planung?t=bloecke mit "Bitte eine Mannschaft über den Hub öffnen.", keine Erfolgsmeldung · nicht bewertbar gegen Erwartung (Brief gibt kein Soll vor) · device-2-7-a.ax.txt, device-2-7-a.png
  - athlet 8. Start-Seite und Adresse aus Schritt 5 öffnen → Training mit eingetragenem Satz da · sah: Start zeigt "Athletiktraining erledigt"; Adresse d483d9a5-… zeigt "Sätze erledigt: 1", Satz 2 von 3, 8 Wdh, 60 kg · match · device-2-8-a.ax.txt, device-2-8-a.png. Gegenüber Runde 1 (Satz verloren) hier erhalten, weil das Training diesmal abgeschlossen war.
  - physio 9. /physio/akte/12f4f94e-19a3-4625-9aaf-999a50f589b1 → "+ Verletzung aufnehmen", bis zum Ende mit erfundenen Werten, jede Meldung, einmal in der Akte, nach Neuladen, ggf. löschen · sah: Akte direkt erreichbar (Runde 1 war /physio/akte ohne Id: 404). Anamnese ohne Fragebogen, Befund Knie links / "Probe Zerrung" / leicht / Nicht-Kontakt / Training / 27.12.2026, Maßnahmen Status "Reha", "Aufnahme abschließen". Detail: "Probe Zerrung · Knie links · Beginn So, 27.12.26". Keine Erfolgs- oder Fehlermeldung im Seitentext. Nach Neuladen Verletzungen: "Probe Zerrung · Knie links · seit So, 27.12.26 · Reha" genau einmal · match für "einmal in der Akte". Löschen: auf Übersicht und Doku-Reiter kein Löschen-Element im Baum, daher nicht gelöscht · device-2-9-a.ax.txt, device-2-9-a.png. Beobachtung ohne Bewertung: Kopf "Verletzt", Abschnitt darunter "Keine aktive Verletzung – Spieler ist im Normalbetrieb." (vor der Aufnahme).

Pending lanes: none (web-Lane lokal; android, ios: keine auf dieser Maschine geplant)

Blocked tool calls: none. Hinweis: Der Befehl `scripts/device-sign-in.sh` lief dreimal ohne Ablehnung, das Passwort wurde nur über den Helfer eingetragen; keine Datei, kein Tokenwert gelesen. Kein Shell-Befehl mit Pipe oder Kette ausgeführt, außer einem reinen `sleep 5`, `grep` auf den Dev-Server-Log und zwei Kopien von Screenshots in den Scratch-Ordner (`cp`).

Lokaler Stand nach dem Lauf (Testdaten, durch die App verändert, für den Lead zu prüfen): Abbruchprobe unverändert "Abbruchprobe"; Sperrprobe unverändert; Block "Probeblock 2" samt Plänen gelöscht; Aarons Training vom 27.12. mit einem Satz (8 × 60 kg) erhalten; Colin Jung hat eine neue Verletzung "Probe Zerrung" (Knie links, 27.12.2026), die die App nicht löschen bot. Dev-Server (Task bfcnhb8lx) gestoppt, Tab geschlossen. Emulator: keiner im Spiel.

Offene Punkte für den Lead:
  - Schritt 3: Vorlagenwahl füllt nicht allein; Hinweistext und Spaltenkopf-Klick nötig. Date-Eingabe im Blockformular fehlerhaft (Tippen), nur fill auf input[type=date] setzt den Wert.
  - Schritt 5: Kein Erfolgstext nach "Training speichern" im Baum beobachtet, nur Weiterleitung.
  - Schritt 7: Keine Meldung nach "Block und Pläne löschen", Landung mit "Bitte eine Mannschaft über den Hub öffnen.".
  - Schritt 9: Kein Löschweg für Verletzungen sichtbar; Widerspruch im Kopf "Verletzt" zu "Keine aktive Verletzung" vor der Aufnahme (nur benannt, nicht bewertet).
  - Keine 500-Fehler und keine unbehandelten Ausnahmen im Dev-Server-Log; die einzigen Fehlerzeilen sind die erwarteten "renameTeam P0001"-Ablehnungen.


### Bewertung des Leads, Gerät Runde 2: in Ordnung
- **Kernfrage (6 bis 8):** Der gespeicherte Satz überstand Leeren und „Block und Pläne löschen“. Protokoll-Auslöser auf `training_logs`: genau 1 INSERT, 0 DELETE; danach 1 Eintrag (8 × 60 kg), der Plan ohne Block.
- **Schritt 1 und 2** stimmen; der Ausfall in Runde 1 lag an der Bedienung (keine Aktion ausgelöst, keine Protokollzeile).
- **Abweichungen, keine davon aus diesem Task:** Hinweis zur Tagesvorlage und springendes Startdatum → ath-5a1; keine Auskunft nach dem Löschen eines Blocks → ath-76b; Sätze eines laufenden Trainings schützen nicht (Runde 1) → ath-kay. „Training speichern“ ohne Erfolgstext ist wie vorher: Die Startseite zeigt „erledigt“.
- **Nicht am Gerät gesehen:** verlorene Antwort (Ergebnis unbekannt), Aufwärmen-Haken (kein Aufwärmen in der Vorlage). Die Fallen sind entfernt.
- **Angriffsproben:** Der Task ändert keine Migration und keine Regel; gelaufen an 1b94f41 (115 Proben), nicht an diesem Branch.


## Documentation report — ath-pz7.15

Did:
- `ARCHITEKTUR.md`
  - § Trainingsblock und Vorlagen: neue Zeile `lib/blocks/belegung` (`tagesBelegung`, `tageDerPlaene`, `planeMitErfasstenWerten`, Regel `belegungAus`; vollständig über `selectIn`, höchstens 6 Stücke gleichzeitig; die zwei übrigen Antworten auf dieselbe Frage, `week-actions.lockedDayIds` und `applyTemplate.dayHasLogs`, benannt).
  - § Löschen und Meldungen: drei neue Zeilen. (1) `lib/actionGuard` mit `schreibAktion`, `guard`, `Schritte` (`muss`, `lies`, `liesAlle`, `alle`, `angelegt`, `geloescht` mit `erwartet` nur bei Listen), den drei Zuständen, `hinweis`, Verweis von `lib/db/schreiben`. (2) `lib/staff/aktivSchalten`. (3) Wo ein Misserfolg erscheint: `useActionResult({ still })`, `StandFeld`, `useFolgtProp`, `Gemeldet`.
  - § Prüfwerkzeuge: vier neue Zeilen `test-schreibpruefung` (Teil 2), `test-actionguard`, `test-belegung`, `test-aktiv-schalten`, jeweils mit ihren Grenzen.
- `docs/aenderungen.md`: eine Zeile (sichtbar: ja, Migration: nein), mit dem, was sich für HG ändert.
- `docs/befunde.md`: B-34 (behoben im Branch, wird mit dem Merge gültig) und B-43 (teils behoben; offen: `setHasInput`/`hasContent`).
- `docs/fehlerarchiv.md`: zwei Zeilen. (a) Gekürzte Lesung vor dem Löschen (Muster „Leerwert als Messwert“) mit den gemessenen Zahlen von backend 2. (b) Prüfwerkzeug, das sich durch den Namen `error` selbst blendete (Muster „Prüfwerkzeug ohne Zähne“).

Why:
- Die Zeilen und Grenzen kommen aus den Berichten backend 1 bis 4 und frontend 1 bis 4 sowie dem Diff; Namen mit `grep` gegen `src/lib`, `src/components` und `scripts` bestätigt. `schreiben.ts` verweist im Kopfkommentar auf `schreibAktion`/`guard` (Zeile 35). Es gab keine Zeile zu `lib/db/schreiben`, die man hätte ergänzen können; der Plan sagt „ergänzen“, ich habe sie als Verweis in der Zeile zu `lib/actionGuard` geführt.
- Zahlen im Archiv: 1 232 Einträge, 1 200 bzw. 1 056 nach altem Code, 176 verloren (backend 2, gemessen an einer In-Memory-Datenbank mit 1 000-Zeilen-Grenze, nicht an einer echten); 34 → 49 Prüfungen, 4 Proben unerkannt, jetzt 5 Funde (backend 3, critical Runde 1). 125 verworfene Schreibaufrufe in 18 Dateien: Zählung des Werkzeugs; die „136“ im Plan ist überholt (Regex), im Text nicht verwendet.
- Dass die Aussage über Blöcke dieser Größe in der echten Datenbank nur Vermutung ist, steht im Archiv; die Abfrage steht im Bericht von backend 2.

Left for the lead:
- Merge-Konflikt erwartet: die andere Aufgabe hat Zeilen ans Ende von `docs/aenderungen.md`, `docs/fehlerarchiv.md` und der ARCHITEKTUR-Tabellen gehängt; meine Zeilen stehen ebenfalls am Ende (aenderungen, fehlerarchiv) bzw. am Ende der Abschnitte „Löschen und Meldungen“ und „Prüfwerkzeuge“. Beide Seiten behalten.
- `docs/befunde.md` B-34: „wird mit der Zusammenführung in `entwicklung` gültig“. Stehen lassen oder nach dem Merge kürzen; Status gehört sonst nach Beads (Altzeile bis zur Migration).
- Branchname `task/ath-pz7.15-schreibfehler-melden` und Datum 27.12. in `aenderungen.md` stimmen mit dem Branch; die Spalte „Datum“ ist das Datum der Arbeit, nicht des Merges. Der Lead korrigiert es beim Merge, falls nötig.
- Keine Zeile in `docs/grosses-update.md` (keine Migration).

Task summary (draft for HG):
Wenn ein Speichern oder Löschen scheitert, sagst du es jetzt. Bisher schwiegen 125 Schreibaufrufe in 18 Aktionsdateien, die Oberfläche zeigte „gespeichert“ oder nichts. Jetzt steht der Misserfolg als rote Meldung unten im Bild, mit einem von drei Sätzen: „Nicht gespeichert.“, „Teilweise gespeichert: …“ oder „Ergebnis unbekannt. Bitte prüfen.“. Erfolg sieht aus wie vorher. Eine Löschung, die 0 Zeilen trifft, gilt nie als Erfolg, auch in der Akte. Beim Löschen einer Mannschaft kommt eine dritte Rückfrage (Athleten bleiben ohne Mannschaft); „Abbrechen“ löscht nie etwas. Konto aktiv/inaktiv schalten setzt erst die Anmeldesperre, dann die Anzeige und nimmt bei einem Fehler zurück (B-34). Im Block lesen Löschen und Leeren die erfassten Trainings jetzt vollständig und brechen bei einem Lesefehler ab; vorher hätten Werte hinter der 1 000. Zeile mitgehen können (gemessen an einer Attrappe, nicht an deiner Datenbank). Zum Klicken: Admin, „Vereine & Mannschaften“ (umbenennen, löschen); Athletiktrainer, Vorlagen und Gruppen (Erfolg bleibt still); Athlet am Handy, Training und Aufwärmen. Das Gerät lief in Runde 2 in Ordnung; verlorene Antwort und Aufwärmen-Haken wurden nicht am Gerät gesehen. GitHub-Läufe gibt es derzeit nicht; geprüft lokal (`check.mjs`, `next build`). Keine Migration.

Questions raised:
- Datenschutz (HG über den Lead, aus den Berichten): VBG-Export, Kurzakte und Aktenzugriff liefern bzw. speichern weiter, auch wenn ihr Protokolleintrag scheitert (nur Hinweis und Code im Server-Protokoll). Soll stattdessen abgebrochen werden? Die Entscheidung steht in keinem Bericht; sie fehlt in den Dokumenten.
- `ARCHITEKTUR.md` Zeile 531 nennt `useActionResult` „Zweite Antwort … beim nächsten Umbau zusammenführen“; der Task hat ihn um `still` erweitert und `Feedback.tsx` um `type="hinweis"`. Die Zeile habe ich nicht umgeschrieben (Architekturaussage), nur eine neue Zeile daneben gesetzt. Der Lead entscheidet, ob die alte Zeile entfällt.
- Offene Beads-Aufträge laut Bericht (nicht von mir geschrieben): ath-np3, ath-orw, ath-mup, ath-4dy, ath-6vc, ath-6j0, ath-6q1, ath-zdk, ath-5a1, ath-76b, ath-kay.

Blocked tool calls: none


### Zusammen mit entwicklung geprüft (27.12.2026)
693e146 (entwicklung 1b94f41 + 830d0c7): `next build` Exit 0; `check.mjs` 119 von 120 Prüfungen inhaltlich grün, `test-belegung` rot (Runden 25 statt 22). Ursache: `selectIn` zählt seit ath-pz7.17 erst nach einer vollen ersten Seite, eine Runde mehr je Stück über 1 000 Zeilen. Erwartung und Kommentar nachgezogen in e390ebc, `test-belegung` 80/80. Dieser Commit gehört zur Zusammenführung.

### Gate B (HG, 27.12.2026, Dialog)
- Protokolleintrag scheitert → „VBG-Export abbrechen (Recommended)“: neue Aufgabe ath-pz7.19; Akte und Kurzakte gehen mit Hinweis weiter.
- Vier Wege, auf denen Trainingsdaten verloren gehen (ath-np3, ath-orw, ath-kay, ath-mup) → „Direkt nach den Rechenfehlern (Recommended)“: neue Aufgabe ath-pz7.18.
- Freigabe → „Freigeben (Recommended)“. Zusammengeführt als a502842.
- Nicht im Browser gesehen: verlorene Antwort, Aufwärmen-Haken.
