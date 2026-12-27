# Report — ath-pz7.15

Plan: `hg/implementation_plan/ath-pz7.15.md`. Planprüfung: `evidence/ath-pz7.15/planpruefung-1.md`.

### Dispatched
- critical Planprüfung, 27.12.2026: concerns (4 b, 10 h), eingearbeitet
- backend 1, 27.12.2026: fertig, 3c66f75
- frontend 1 und backend 2 (Zeilengrenze vor dem Löschen), 27.12.2026: gestartet, getrennte Pfade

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
