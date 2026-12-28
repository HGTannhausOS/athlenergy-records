# Report — ath-yjo.1

## Protocol
### Dispatched
- 28.12.2026: critical Planpruefung (deep), concerns, eingearbeitet
- 28.12.2026: backend 1
- 28.12.2026: critical Diff Runde 1 (deep)
- 28.12.2026: backend 2 (fuenf Befunde h aus Runde 1)

### Specialist reports

## Backend report — ath-yjo.1

Did:
- **Regel** `darfTeamPlanen` + `PLAN_ABSAGE` in `src/lib/auth/teamZugang.ts`, die SQL-Bedingung von `can_plan_team` (0158) im Kommentar wörtlich zitiert; `darfTeamSehen` unverändert.
- **Lader** `src/lib/auth/planZugang.ts` (neu): `pruefePlanZugang(profil, frage)` mit den Arten athleten/plaene/tage/uebungen/alternativen/bloecke/mannschaften und `imPlan` (F2). Liest über den Admin-Client, nur Kennung und Mannschaft; alles in einem `Promise.all`; `selectIn` (Stücke zu 150, Seiten zu 1 000). Eine unbekannte Kennung heißt nein, eine leere Frage heißt nein, ein Lesefehler heißt `ZUGANG_LESEFEHLER`. Wirft nie. Bei Blöcken: Mitglieder, die inzwischen in einer Mannschaft sind, für die der Betreuer nicht plant, werden gezählt und sperren nicht (`ausgelasseneMitglieder`, `ausgelassenSatz`).
- **Mechanischer Test** `scripts/test-plan-zugang-aufrufe.mjs` (neu): JEDE `export async function` in jeder "use server"-Datei unter `admin/{plans,blocks,live,templates}` und `admin/monitoring/tracker`, dazu `training/actions.ts` saveDayLogsForPlayer/setWarmupDone. Er verlangt einen Prüfaufruf (`pruefePlanZugang` oder eine Trackerprüfung), sein Ergebnis gebunden, `if (!x.ok)` ausgewertet, beides vor dem ersten Schreiben. Als Schreiben zählt `.insert/.update/.upsert/.delete/.rpc(` (außer den lesenden RPCs `block_week_cells` und `block_day_fill`) und jede Funktion der Datei oder aus `@/lib`, die schreibt (Fixpunkt). 33 Ausnahmen mit Grund: 26 Vorlagen-Aktionen (`can_write_template`), listBlocks, loadBlock, getTrackerProfile, listTrackerProfiles, createDayTemplateFromPlanDay, savePlanAsBlockTemplate und ein Weiterleiter (applyTemplateToCells → vorlageAnwenden, geprüft, dass er weiterleitet und das Ziel prüft). Eine Ausnahme ohne Funktion wird rot, ebenso eine, deren Funktion inzwischen prüft.
- **Umgestellt** (Rollenwächter bleibt, danach `const zugang = await pruefePlanZugang(me, {...}); if (!zugang.ok) return zugang;` vor allem Schreiben):
  - `admin/plans/actions.ts`: 35 Aktionen (Abbildung wie in der Planprüfung; Tage, Übungen und Alternativen mit `imPlan`).
  - `ungroupTrainingExercises` und `updateTrainingGroup` (F1): Sie lesen jetzt die Übungen der Gruppe nur an Tagen DIESES Plans (`training_days!inner(plan_id)`, Riegel 1 000) und ändern nach Kennung in Stücken zu 150. Das Update-Objekt steht wörtlich am Aufrufort, damit test-e1rm-tausch es sieht.
  - Kommentar über `deletePlans` (vorher Zeile 324, „n von m“) neu gefasst.
  - `admin/blocks/actions.ts`: 14 schreibende Aktionen. Die blockweiten (reactivateBlockPlans, adoptPlansIntoBlock, setBlockWeeks, setBlockWeekdays, deleteBlock mit Plänen) hängen `ausgelassenSatz` an ihre Meldung.
  - `week-actions.copyBlockWeek`: Block plus genannte Athleten; ohne Auswahl der Satz.
  - `matchday-actions.ts`: interne Schreibwege `spieltagSetzen`/`spieltagEntfernen`; `toggleMatchDay` prüft einmal.
  - `admin/live/actions.ts`: 4 Aktionen; in `loescheEintraegeDerUebung` ersetzt die Planregel `darfAthlet`.
  - `admin/templates/actions.ts`: die 6 Plan-Schreiber.
  - `training/actions.ts`: nur die beiden Wächter und der Import (Zeile 5). Die alten Meldungen bleiben; ein Lesefehler wird als solcher durchgereicht.
- **Tracker** (F6, F9): `src/lib/tracker/schreibrecht.ts` läuft über `requireManager` und ein ausdrückliches Admin-Nein (Satz statt Umleitung), danach `darfTeamPlanen`. Mannschaft und `staff_teams` werden gleichzeitig gelesen. Neu sind `darfSchreibenFuerAthlet(playerId)` (heutige `profiles.team_id`) und `darfImportAendern(uploadId)` (`tracker_uploads.team_id`); `darfProfilAendern` geht über denselben Weg. Ein Lesefehler der Mannschaft liefert `ZUGANG_LESEFEHLER` statt „fremd“. In `tracker/daten-actions.ts` ersetzen die Prüfungen `requireManagerWrite` (setMatchDay/deleteDay → `darfSchreiben`, setValue → `darfSchreibenFuerAthlet`, undoUpload → `darfImportAendern`); die Eingabeprüfung steht weiter davor.
- **Tests angepasst**:
  - `scripts/test-team-zugang.mjs`: 40er-Matrix, Gegenproben, 4 Mutationen.
  - `scripts/test-plan-zugang.mjs` (neu): Attrappe mit 1 000er-Seiten, 414 über 150 Kennungen, 416, Fehler als `{data:null,error}`, fehlende Zeilen; dazu der Trackerteil mit seinen Mutationen.
  - `scripts/test-belegung.mjs` und `scripts/test-einheit-datum.mjs`: `@/lib/auth/planZugang` antwortet nach `__darf`/`darf`, der Rest des Moduls ist echt; Gegenproben G5 und „ohne Mannschaftsprüfung“ auf den neuen Text; `pflicht` jetzt `pruefePlanZugang`.
  - `scripts/test-tracker-umhaengen.mjs`: Attrappe `requireManager`.

Why:
- Eine Antwort statt drei (F9): Plan-, Block-, Spieltags- und Trackeraktionen fragen dieselbe Regel wie die Datenbank (`can_plan_team`). Bisher sagte die Seh-Regel einem Athletiktrainer, der nur über `team_id` zugeordnet ist, „ja“, die Datenbank schrieb 0 Zeilen, und die Meldung war ein Erfolg (F5).
- Was ein eigener Betreuer heute darf, bleibt möglich (je Fall getestet):
  - archivierte Pläne und Blöcke;
  - Listen über zwei eigene Mannschaften;
  - ein Athlet aus einer anderen eigenen Mannschaft in einem Block;
  - ein Block mit einem Mitglied, das die Mannschaft gewechselt hat: erlaubt, das Mitglied wird gezählt und genannt.
- Für einen Athletiktrainer lesen die Zeilenrechte (`can_view_player` → `coaches_team`) gewechselte Mitglieder ohnehin nicht. Geändert wurden sie also schon vorher nicht, nur stillschweigend. Dass `deleteBlock` sie trotzdem vom Block löst, liegt am Fremdschlüssel (`on delete set null`, 0096).
- Runden (Skill ladezeit, aus dem Quelltext gezählt, nicht gemessen):
  - +0 Runden, wo eine erste Lesung vor dem Schreiben schon da war und die Prüfung mit ihr in ein `Promise.all` passt: addWeekdayUnit, ungroup/updateTrainingGroup, toggleMatchDay, copyBlockWeek, reactivateBlockPlans, adoptPlansIntoBlock, setBlockWeeks, setBlockWeekdays, addBlockMembers, unarchiveBlock, vorlageAnwenden, warmupAnwenden, loadDayTemplate, loadWeekTemplate, applyTemplateToAthletes, insertWarmupIntoPlanDay, createPlansFromBlockTemplate.
  - +1 Runde bei allen übrigen.
  - Der Lader selbst ist eine Runde (Test: 8 Anfragen, alle vor der ersten Antwort); über 150 Kennungen je Art kommen die Stücke von `selectIn` dazu.
  - Tracker: `darfProfilAendern` von 3 auf 2 Runden; die vier Datenaktionen von 1 (`requireManagerWrite`) auf 2 Runden, also +1 (auch setValue und undoUpload, weil Mannschaft und `staff_teams` gleichzeitig gelesen werden).

Evidence (alle Läufe in diesem Worktree, je ein Befehl):
- `node scripts/test-plan-zugang-aufrufe.mjs`:
  - **vor** dem Umbau rot: „2 von 16 Pruefungen fehlgeschlagen“, „Offen (70)“. Liste: `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-yjo1/backend/aufrufe-rot-vorher.txt`. Der zweite rote Fall war die Mutation an `deletePlan`, die vor dem Umbau nicht greifen konnte.
  - Zwischendurch rot, wie gewollt: adoptPlansIntoBlock galt als „Prüfung erst nach dem ersten Schreiben“, weil `loadBlock` als Schreiber zählte (`.rpc(`). Behoben im Test, nicht im Code: Eine exportierte Aktion zählt nur, wenn sie selbst schreibt; dazu die lesenden RPCs. Je ein Selbsttest beweist, dass eine schreibende Aktion oder eine unbekannte RPC vor der Prüfung weiterhin rot wird.
  - Jetzt: „OK – 20 Pruefungen gruen, 112 Aktionen.“ Selbsttests: Lücke, Aufruf nur im Kommentar, Aufruf nur in einem Text, Ergebnis verworfen, gebunden ohne Auswertung, Prüfung nach dem Schreiben, Schreiben über einen lokalen Helfer, `Promise.all`, verwaiste und überholte Ausnahme, deletePlan ohne Prüfung → „kein Aufruf einer Prüfung“.
- `node scripts/test-plan-zugang.mjs`: „OK – 99 Pruefungen gruen.“ (70 Lader einschließlich 6 Mutationen, dazu 25 Trackerfälle und 4 Trackermutationen: Admin durch die Planregel, Lesefehler als „fremd“, Import ohne Mannschaft, nacheinander statt gleichzeitig; jede macht den genannten Fall rot).
- `node scripts/test-team-zugang.mjs`: „OK – 87 Pruefungen gruen.“
- `node scripts/test-actionguard.mjs`: „OK – 99 Pruefungen gruen“.
- `node scripts/test-schreibpruefung.mjs`: „OK – 49 Pruefungen gruen (587 Dateien, 1743 Funktionen; 48 Aktionsdateien, 0 Ausnahmen).“
- `node scripts/test-belegung.mjs`:
  - zuerst 239/249: G5 auf altem Text, Lesezählungen um die Prüfung erhöht, Absage-Fall;
  - nach der Anpassung der Attrappe 249/249;
  - „Server-Action fehlgeschlagen: copyWeek lesen“ ist der gewollte Lesefehlerfall (Zeile 1515).
- `node scripts/test-einheit-datum.mjs`: zuerst 8 von 285 rot (Attrappe `darfAthlet` griff nicht mehr), jetzt „285 Prüfungen bestanden“.
- `node scripts/test-e1rm-tausch.mjs`: zuerst „1 von 172“ rot. Mein Update-Objekt in einer Variablen (`gruppeAendern`) war für den Scanner nicht einsehbar. Code umgebaut (wörtliches Objekt), jetzt „OK – 172 Pruefungen gruen.“
- `node scripts/test-tracker-umhaengen.mjs`: „319 Pruefungen ok“.
- `node scripts/test-vbg-export-protokoll.mjs`: „OK – 39 Pruefungen gruen“.
- `node scripts/test-tote-namen.mjs`: „OK – 3 Pruefungen gruen.“
- Weitere Scanner, die den ganzen Quelltext lesen:
  - test-sicherheit: 10;
  - test-selectall: 142;
  - test-heute-berlin: 48;
  - test-staff-zuordnung: 39;
  - test-analyse-rechte: 19;
  - test-belege und test-design: „Ratsche haelt“.
- `node scripts/ladezeit/zaehle.mjs`: keine Ausgabe. Es ist nur ein Modul ohne Hauptprogramm (keine `process.argv`, kein `console.log`). Gezählt hat sein Läufer `node scripts/test-ladezeit.mjs`: „Ladezeit-Ratsche haelt (88 Seiten, 274 Runden, 741 Abfragen, 336 ohne Riegel …)“. Er zählt Seiten, keine Aktionen; die Runden der Aktionen stehen oben unter Why.
- `npx tsc --noEmit`: keine Ausgabe, zuletzt nach allen Änderungen.
- **Nicht gelaufen**, laut Auftrag: `check.mjs`, `next build`, alles gegen die lokale Datenbank (keine Probe der Rechte am Stapel), device.
- Aufrufer (grep der Importe der geänderten Aktionsdateien):
  - blocks/[blockId]/page.tsx, planung/BlocksTab.tsx;
  - components/blocks/{BlockDeleteButton,BlockArchiveButton,BlockCreateForm,BlockMatrix};
  - components/plans/{SavePlanAsBlockButton,RosterDayClear,PlanList,CreatePlanForm,RosterWeekCopy,PlanEditor};
  - components/training/{TrainingDayView,start/AbsageZeile,modus/Start};
  - components/templates/{CreateTemplateForm,TemplateVisibilityControl,TemplateEditor,TemplateList};
  - components/live/LiveExerciseManager;
  - components/monitoring/tracker/{RawDataView,UploadHistory};
  - lib/trainingDay.ts; monitoring/tageswerte-actions.ts.
  - Keine Signatur hat sich geändert (`SpieltagEingabe` hat dieselbe Form); Rückgabetypen gleich; `tsc` grün. Kein Aufrufer musste geändert werden.
  - Aufrufer der Trackerprüfungen: zuordnung-actions (2), tracker/actions (6), profile-actions (2), daten-actions (4).
- **Sichtbar für HG** (Meldungen, keine Oberfläche):
  1. Gruppe auflösen und ändern wirkt nur noch im eigenen Plan, nicht mehr in jedem Plan mit demselben `group_key` (F1). Innerhalb des Plans weiterhin über alle Wochen.
  2. Blockweite Aktionen nennen gewechselte Mitglieder: „ Nicht geändert bei 1 Athlet, der inzwischen in einer Mannschaft ist, für die du nicht planst.“
  3. Eine fremde oder unbekannte Kennung in einer Liste lehnt den ganzen Aufruf ab, mit `PLAN_ABSAGE`; früher gab es Teil-Erfolg oder „n von m“.
  4. Ein Athletiktrainer nur über `team_id` bekommt eine Absage statt einer falschen Erfolgsmeldung (setDayStartTime, Einträge löschen, Live-Speichern, Warm-up).
  5. Trackerdaten: Admin und Trainer bekommen den NUR_AT-Satz statt einer Umleitung oder eines Schreibens per HTTP. Ein Mitglied lösen, das die Mannschaft gewechselt hat, wird abgelehnt (vorher: 0 Zeilen, „Aus dem Block gelöst.“).
  6. `applyTemplateToAthletes` ohne Athleten sagt „Keine Athleten gewählt.“ statt „0 Athleten aktualisiert.“
  7. `loescheEintraegeDerUebung` mit unbekannter Übung sagt „Kein Zugriff auf diesen Athleten.“ statt „Übung nicht gefunden.“ Ein Lesefehler der Prüfung sagt „Nicht gespeichert: Die Berechtigung ließ sich nicht prüfen. Bitte erneut versuchen.“

Questions raised:
- Gesundheitsdaten (Art. 9): Der Lader liest über den Admin-Client (Service-Rolle), aber nur Kennungen, `player_id`, `plan_id`, `team_id` und `staff_teams`, keine Werte, nichts im Protokoll. Die Trackerprüfung liest über den Nutzer-Client. Keine neue Lesung von Gesundheitswerten. → für critical zur Bestätigung.
- Nicht im Auftrag, als Befund-Beads vorgeschlagen (Lead entscheidet Klasse):
  - `training/actions.setExerciseSelectionForPlayer` und `saveExerciseSetting` (Trainerpfad) prüfen nur die Rolle, die Mannschaft nur die Zeilenregel. Eine Ablehnung kommt je nach Weg still an; vorgeschlagen Klasse b, weil der Auftrag die Datei ausdrücklich nur an zwei Stellen freigab (ath-laz.1 ändert sie).
  - `admin/monitoring/import-actions.importiere` und `gespeicherteWerte`: nur `requireManagerWrite`, die Mannschaft wird nicht geprüft (cmj_tests, diagnostics, tracker_name_map). Gesundheitsnahe Diagnostik, vorgeschlagen Klasse a/b, critical möge einordnen.
  - `lib/rollingPlan.ensureRollingWeeks` schreibt beim Seitenaufbau (`training/page.tsx:288` mit dem Admin-Client, `admin/plans/[planId]/page.tsx:134`); keine Aktion, vom Test nicht erfasst.
  - `lib/data/teams.staffTeamIds` verschluckt seinen Lesefehler (keine Zeilen). Im Trackerweg heißt ein Fehler deshalb „fremd“ statt „nicht prüfbar“; der Lader liest `staff_teams` selbst und unterscheidet. Pfad gehört storage; Klasse h.
  - Gruppe auflösen nur im Tag (statt im Plan) bräuchte eine Tageskennung vom Editor (frontend); Klasse h.
  - Der mechanische Test sieht nicht, ob die RICHTIGEN Kennungen geprüft werden (bleibt critical). `LESE_RPC` muss eine neue lesende RPC aufnehmen, sonst wird er rot; das ist die sichere Richtung. Klasse h.
  - test-belegung und test-einheit-datum zählen die eine Runde der Prüfung nicht mit (dort ist sie eine Attrappe); die Runde belegt test-plan-zugang. Klasse h.
- ARCHITEKTUR.md (docs-Durchgang): neue Zeile für `lib/auth/planZugang` (Planregel, Lader); die Zeilen zu `teamZugang` und `schreibrecht` (Zeilen 28 und 399) sagen je, wovon sie sich unterscheiden (F9).

Blockers: none

Blocked tool calls: none. Kein Aufruf wurde verweigert. Abweichung von der Sitzungsregel: Ein Bash-Aufruf enthielt zwei Befehle, einer davon mit Pipe (`node --input-type=module -e … | head -0` und danach `grep … | awk`, nur lesend; `head` brach mit „illegal line count“ ab, es wurde nichts geschrieben). Sonst nur einzelne Befehle; Änderungen mit Edit/Write und `python3`-Skripten, die genau benannte Textstellen ersetzen. Angelegt außerhalb des Worktrees: `/private/tmp/claude-501/s/041693705656/scratchpad/live.txt` (Platzhalter, ohne Inhalt von Belang) und `aufrufe-rot-vorher.txt` im Scratch-Ordner. Die Mutationstests schreiben wie die bestehenden Tests in ein `mkdtemp`-Verzeichnis unter tmpdir.

#### Anmerkung des Leads

Der Hinweis, `import-actions.importiere` und `gespeicherteWerte` prueften die Mannschaft nicht, stimmt nicht: beide rufen `teamAbsageFuer` (Zeilen 61 und 204), also die Seh-Regel, nicht die Planregel. Uebungswahl und Import stehen schon in ath-nbe.

### Review

Runde 1 (deep) an 8792ec8: concerns, 5 h, alle im Diff, Backend 2. Voller Bericht: `evidence/ath-yjo.1/critical-1.md`.
