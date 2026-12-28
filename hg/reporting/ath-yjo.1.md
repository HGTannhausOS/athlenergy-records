# Report — ath-yjo.1

## Protocol
### Dispatched
- 28.12.2026: critical Planpruefung (deep), concerns, eingearbeitet
- 28.12.2026: backend 1
- 28.12.2026: critical Diff Runde 1 (deep)
- 28.12.2026: backend 2 (fuenf Befunde h aus Runde 1)
- 28.12.2026: critical Diff Runde 2 (Fixes)
- 28.12.2026: backend 3 (N1 bis N3, kleiner Durchgang, vom Lead geprueft)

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

## Backend report — ath-yjo.1 (Pass 2: Befunde F1–F5 aus critical Runde 1)
Did:
- **F1 `deleteBlock` / `reactivateBlockPlans`** (`src/app/admin/blocks/actions.ts`, `src/lib/auth/planZugang.ts`):
  - Der Lader liefert jetzt neben `ausgelasseneMitglieder` auch `ausgelassenePlaene` (die Pläne dieser Mitglieder in den Blöcken des Aufrufs).
  - Neu: `weiterAlsEinzelplanSatz({ athleten, plaene })` in `planZugang.ts`, z. B. „ Die 2 Pläne von 1 Athlet, der nicht mehr in einer Mannschaft ist, für die du planst, laufen als Einzelpläne weiter.“ `deleteBlock` hängt ihn in **beiden** Zweigen an (statt `ausgelassenSatz`, „Nicht geändert …“ war dort falsch).
  - Im Zweig ohne „Pläne löschen“ zählt die Zahl jetzt sichtbare und ausgelassene Pläne: `plans.length + ausgelassenePlaene`, mit Einzahl und Mehrzahl („1 Plan läuft als Einzelplan weiter“ / „n Pläne laufen als Einzelpläne weiter“). Vorher stand „Plan/Pläne“, und die Zahl war um die ausgelassenen zu klein.
  - Neu: `nurAusgelasseneSatz(n)`. `reactivateBlockPlans` sagt bei `plans.length === 0 && ausgelasseneMitglieder > 0` jetzt „Nichts geändert: Dieser Block hat nur Pläne von n Athleten, die nicht mehr in einer Mannschaft sind, für die du planst.“ statt „Dieser Block hat keine Pläne.“ plus Satz. Ohne ausgelassene Mitglieder bleibt „Dieser Block hat keine Pläne.“
- **F2 Zählung** (`planZugang.ts`): `ausgelasseneMitglieder = new Set(ausgelassen.map((m) => m.player_id)).size`, also Athleten statt Pläne. Der Satz lautet „… der/die nicht mehr in einer Mannschaft ist/sind, für die du planst“ und ist damit auch für einen Athleten ohne Mannschaft wahr. Die gemeinsame Wortfolge steht einmal in `wer(n)` und gilt für alle drei Sätze.
- **F3 mechanischer Test** (`scripts/test-plan-zugang-aufrufe.mjs`):
  - A3: Ausgewählt wird jeder Export: `export (async) function` und `export const|let|var NAME = …`. Pfeil- und Funktionsausdrücke werden mit Rumpf oder Ausdruck gelesen, auch mit Typ, der `=>` enthält. Ein Export, der keine lesbare Funktion ist, wird rot. `export { … }`, `export default`, `export *` und `export class|enum` werden ebenfalls rot.
  - A2: Nach `if (!x.ok)` muss sofort `return` folgen; `{ return` gilt auch.
  - A4: Bindung und Auswertung müssen auf der obersten Ebene des Rumpfs stehen. Eine neue Ausnahmeform `{ zweig: Grund }` erlaubt nur diesen einen Punkt. `setWarmupDone` steht mit Grund in der Liste: Der Selbst-Zweig hat keinen Betreuer, der Tag wird danach in beiden Zweigen gegen den Athleten geprüft. Bei `return guarded(async () => { … })` zählt die oberste Ebene des Rückrufs (nur in genau dieser Form). `guarded` ruft ihn immer genau einmal, und so prüfen `loadDayTemplate` und `loadWeekTemplate` heute. Steht vor dem `return guarded` noch etwas, wird es rot.
  - A5: Benannte Pfeil- und Funktionsausdrücke (`const weg = async () => …`) zählen auf jeder Ebene in `schreiber`. Mehrfache Namen werden als Liste geführt. Importe werden aus `@/…` und relativ (`./`, `../`) aufgelöst, nicht mehr nur aus `@/lib/`.
  - Je Form Selbsttests: künstliche Fälle und je eine Mutante an der echten Aktion `archiveBlock` (A2, A3, A4, A5). Jeder Fall liest das Urteil und prüft, dass die Bilanz rot wird.
  - Der Kopf nennt die neuen Regeln und was der Test weiter nicht sieht: Namensraum-Import, zweite Importebene, Pfeil mit Objekttyp als Rückgabetyp.
- **F4 Lader-Test** (`scripts/test-plan-zugang.mjs`):
  - Neue Fälle: „AT: eigene Alternative aus einem anderen eigenen Plan“ (L2, neue Zeile `alt-a2` an `xa2`); „unbekannter Plan/Tag/Plan-Übung/Alternative/Block“ je einmal; ein zweiter, archivierter Blockplan des Wechslers (`pwalt`) mit dem Ergebnis 1 Athlet und 2 Pläne; ein Block `blkOhne` mit zwei Plänen des Athleten ohne Mannschaft mit dem Ergebnis 1 Athlet und 2 Pläne (Admin 0/0); Satz-Fälle für alle drei Sätze.
  - Neue Mutanten in der Liste: L2 (Alternativen ohne `imPlan`), L5 (Blöcke ohne Vollständigkeit), dieselbe Vollständigkeit für Pläne, Tage, Plan-Übungen und Alternativen, und „Pläne statt Athleten gezählt“. Die vorhandene Mutante „Mitglieder gesperrt statt gezählt“ ist an die neue Rückgabe angepasst.
  - `scripts/test-team-zugang.mjs:172-177`: Der Kopfsatz sagt jetzt, dass die Matrix ihre Erwartung mit einer kurzen Fallunterscheidung rechnet, also einer zweiten Abschrift, und dass die Gegenproben darunter feste Werte haben.
- **F5 Stücke** (`src/lib/actionGuard.ts`, `src/app/admin/plans/actions.ts`):
  - Neu: `Schritte.stueckweise(ids, schreib, was, { einheit, groesse = 150 })`. Scheitert ein späteres Stück, kommt der geschriebene Teil gezählt ins Protokoll, und die Aktion bricht ab: „Teilweise gespeichert: Gruppe auflösen: 150 von 156 Übungen. Nicht: Gruppe auflösen, übrige 6 Übungen fehlgeschlagen: …“. Scheitert das erste Stück, bleibt es bei „Nicht gespeichert. Gruppe auflösen fehlgeschlagen: …“, und kein weiteres Stück wird gesendet. Geht alles gut, steht ein Schritt im Protokoll; bei leerer Liste keiner.
  - `ungroupTrainingExercises` und `updateTrainingGroup` rufen `stueckweise`. Die lokale Funktion `inStuecken` und der Import `type DbFehler` sind entfernt. Das Update-Objekt steht weiter wörtlich beim Aufrufer (`test-e1rm-tausch`).
  - Tests in `scripts/test-actionguard.mjs`: 9 Prüfungen (156 → 150 + 6; erstes, zweites und drittes Stück scheitert; ohne Antwort; Einzahl; leer; Schritt danach).
- **Folgeänderung, nötig für die neue Rückgabeform:** Die Attrappen von `pruefePlanZugang` in `scripts/test-belegung.mjs:1038` und `scripts/test-einheit-datum.mjs:99` geben jetzt auch `ausgelassenePlaene: 0` zurück. Ohne das läse `deleteBlock` dort `undefined` (ohne „Pläne löschen“ wäre die Zahl `NaN`).

Why:
- F1/F2: Ein Satz über den Zustand muss in jedem Zweig wahr sein (Satz 3, Regel der Meldungen in lib/actionGuard). Beim Löschen ändert der Fremdschlüssel auch die Pläne, die der Nutzer-Client nicht sieht. Darum braucht `deleteBlock` einen eigenen Satz und die Planzahl aus dem Lader: Nur der liest über den Admin-Client.
- F3: Kriterium 4 („Eine neue Aktion ohne Prüfung macht einen Test rot“) galt nur für eine Form. Jede Regel hat jetzt einen Selbsttest, und an der echten Aktion zeigt eine Mutante, dass der Test an dieser Form rot wird. Die Ausnahme für `setWarmupDone` ist auf den Zweig beschränkt (`{ zweig }`), damit sie keine andere Lücke deckt. Ein Selbsttest belegt das.
- F5: Der Zähler steht in `Schritte`, weil dort das Protokoll entsteht. So ist er ohne Datenbank testbar; `plans/actions.ts` lädt kein Testskript.
- Bewusst nicht geändert (Auftrag „nichts anderes“), aber dieselbe Form wie F1: `src/app/admin/blocks/week-actions.ts:138` `copyBlockWeek` meldet ohne Auswahl „Keine Athleten gewählt.“, wenn alle Mitglieder ausgelassen sind (`frame.plans` leer). Dann hängt auch kein `ausgelassenSatz` an. Vorschlag: dieselbe Weiche mit `nurAusgelasseneSatz` → Befund für den Lead (Klasse h: Wortlaut, Daten unberührt).

Evidence (alle im Worktree, nacheinander):
- `node scripts/test-plan-zugang.mjs` → „OK – 120 Pruefungen gruen.“ (vorher 99). Darin rote Mutanten mit genau der genannten Prüfung (der Test liest, welche): L2 → „AT: eigene Alternative aus einem anderen eigenen Plan“; L5 → „AT: unbekannter Block“; Pläne/Tage/Übungen/Alternativen ohne Vollständigkeit → die jeweilige „unbekannt“-Prüfung; Zählung → „AT: Block mit zwei Plänen eines Athleten ohne Mannschaft: ein Athlet, zwei Pläne“. Erster Lauf nach der Änderung rot: „Mutation „Mitglieder gesperrt statt gezählt“ greift“, weil der Ersetzungstext alt war. Angepasst, danach grün.
- `node scripts/test-plan-zugang-aufrufe.mjs` → „OK – 52 Pruefungen gruen, 112 Aktionen.“ (vorher 20 Prüfungen, 112 Aktionen; die Zahl der Aktionen ist gleich, heute gibt es keine Exportform außer `export async function`).
  - Zwischenstand ohne die `guarded`-Regel und ohne die Ausnahme: rot mit genau drei Lücken: `loadDayTemplate` und `loadWeekTemplate` („Prüfung nur in einem Zweig“, Prüfung im `guarded`-Rückruf) sowie `setWarmupDone` (Selbst-Zweig). Die ersten beiden löst die `guarded`-Regel, das dritte die Ausnahme `{ zweig }`. Sonst gab es keinen Fehlalarm im heutigen Code.
  - Mutanten an den Regeln des Tests selbst (Kopien im Scratch, Läufer `mutiere-aufrufe.mjs`), alle Exit 1:
    - T1, A2 aus → die 2 künstlichen A2-Fälle und die Mutante an archiveBlock samt Bilanz werden rot.
    - T2, A4 aus → 4 künstliche A4-Fälle, die archiveBlock-Mutante samt Bilanz und „keine verwaiste oder überholte Ausnahme“ werden rot (setWarmupDone gälte dann als oben geprüft).
    - T3, `export const` nicht gewählt → 5 künstliche A3-Fälle und die archiveBlock-Mutante samt Bilanz werden rot.
    - T4, `export {}`/`default` nicht gewählt → der Fall „export { … } und export default sind rot“ wird rot.
    - T5, keine Pfeil-Helfer → 3 künstliche A5-Fälle und die archiveBlock-Mutante samt Bilanz werden rot.
    - T6, keine relativen Importe → „Schreiben über einen relativen Import“ wird rot.
    - T7, `guarded` nicht durchschaut → „keine Aktion ohne Mannschaftsprüfung“ (loadDayTemplate, loadWeekTemplate) und der guarded-Selbsttest werden rot.
- `node scripts/test-actionguard.mjs` → „OK – 108 Pruefungen gruen“; davor und danach stehen zwei Zeilen „Server-Action fehlgeschlagen: unbenannt Error“ (Protokoll des Moduls). Mutanten in `src/lib/actionGuard.ts`, je ein Lauf, danach mit Edit zurückgesetzt:
  - M1, altes `inStuecken`-Verhalten (`this.muss` je Stück): 5 rot, darunter „Stücke: zweites scheitert – n von m“ mit genau der Meldung aus critical F5: „Teilweise gespeichert: Gruppe auflösen. Nicht: Gruppe auflösen fehlgeschlagen: …“.
  - M2, ohne Abbruch nach dem gezählten Teil: 4 rot.
  - Nach dem Zurücksetzen wieder 108 grün. `git diff src/lib/actionGuard.ts` zeigt nur die neue Methode.
- `node scripts/test-team-zugang.mjs` → „OK – 87 Pruefungen gruen.“
- `node scripts/test-schreibpruefung.mjs` → „OK – 49 Pruefungen gruen (587 Dateien, 1744 Funktionen; 48 Aktionsdateien, 0 Ausnahmen).“
- `node scripts/test-e1rm-tausch.mjs` → „OK – 172 Pruefungen gruen.“
- Weitere Skripte, die eine geänderte Datei laden (`grep` nach actionGuard, planZugang, blocks/plans-Aktionen):
  - `test-belegung.mjs` → „belegung: 249/249 Prüfungen bestanden“;
  - `test-einheit-datum.mjs` → „285 Prüfungen bestanden“;
  - `test-loeschen.mjs` → „OK – 290“;
  - `test-rail.mjs` → „OK – 90“;
  - `test-aktiv-schalten.mjs` → „OK – 37“;
  - `test-tracker-umhaengen.mjs` → „319 Pruefungen ok“.
  - Die Zeilen „Server-Action fehlgeschlagen: …“ in belegung und einheit-datum stammen aus gewollten Fehlerfällen; beide Skripte melden grün.
- `npx tsc --noEmit` → keine Ausgabe, Exit 0.
- Nicht gelaufen (Auftrag): `check.mjs`, `next build`, Stapel und lokale Datenbank, device. Die Meldungen von `deleteBlock` und `reactivateBlockPlans` sind nur über die Sätze im Lader-Test belegt. Die Aktionen selbst lädt kein Testskript mit gewechseltem Mitglied: `test-belegung` prüft `deleteBlock` nur mit `ausgelasseneMitglieder: 0`.
- Hinterlassen:
  - im Scratch `mutiere-aufrufe.mjs` und `mutante-aufrufe.mjs`;
  - im System-tmpdir die Ordner `plan-zugang-*` (2 Läufe) und `guard-*` (4 Läufe), die die Skripte selbst bei jedem Lauf anlegen.
  - Im Worktree nichts außer den 10 geänderten Dateien (`git status --short`).
- Für den docs-Durchgang: `Schritte.stueckweise` ist eine neue Antwort auf „Wie wird eine lange Kennungsliste geschrieben, und was sagt die Meldung bei einem Teilfehler?“ (`lib/actionGuard`). Eine Zeile in `ARCHITEKTUR.md`, falls sie dort fehlt.

Questions raised: none

Blockers: none

Blocked tool calls: none

## Backend report — ath-yjo.1 (Pass 3, nach critical Runde 2)

Did:
- **N1 `deleteBlock`.**
  - Die Meldung setzt jetzt die reine Funktion `deleteBlockMeldung` in `src/lib/auth/planZugang.ts` zusammen (neben den anderen Sätzen über Ausgelassene; neuer Import `anzahl`, `nichtGeaendertBei`, `type Ausgelassen` aus `lib/blocks/belegung`). Sie gibt `{ message, hinweis }` zurück.
  - `src/app/admin/blocks/actions.ts` ruft sie in `deleteBlock` und setzt `...hinweisWenn(meldung.hinweis)`. Der Import von `weiterAlsEinzelplanSatz` dort ist entfallen, der Kopfkommentar (Zeile 17–18) nennt jetzt `deleteBlockMeldung`.
  - `weiterAlsEinzelplanSatz` hat die neue Option `dazu`: „ Dazu läuft der Plan von … als Einzelplan weiter.“ bzw. „ Dazu laufen die n Pläne von … als Einzelpläne weiter.“
  - Ohne „Pläne löschen“ zählt die Zahl nur `plans.length`. Der Satz über die Ausgelassenen folgt als „Dazu …“.
  - Abweichung, die der Lead absegnen soll: Bei **0 sichtbaren** Plänen und Ausgelassenen > 0 steht der Satz allein, also „Block gelöscht. Der Plan von 1 Athlet, …, läuft als Einzelplan weiter.“ Sonst hieße es „0 Pläne laufen … weiter. Dazu läuft …“. Bei 0/0 bleibt „Block gelöscht. 0 Pläne laufen als Einzelpläne weiter.“ wie vorher.
  - Mit „Pläne löschen“: `hinweis` = `behaltenPlaene > 0` ODER Ausgelassene mit Plänen. Neu ist der zweite Teil.
- **Tests zu N1.**
  - `scripts/test-plan-zugang.mjs`: 12 neue Prüfungen. Zwei prüfen den Satz mit `dazu`, zehn die Meldung. Darunter sind alle sechs Fälle aus der Tabelle des Befunds (ohne: 0/0, 3 sichtbar mit 1/1, 0 sichtbar mit 1/1, 0 sichtbar mit 1 Athlet und 2 Plänen; mit: 3 entfernt mit 1/1, 0 entfernt mit 2/2). Dazu kommen vier Ränder: 1 sichtbar (Einzahl) mit 2 Athleten und 3 Plänen, „mit“ ohne Rest, 1 gesperrt ohne Ausgelassene, 2 gesperrt und 1 Ausgelassener.
  - Außerdem drei neue Mutanten in der Mutantenliste der Datei: Summe statt sichtbar, kein Hinweis für Ausgelassene, kein Sonderfall bei 0 sichtbar.
  - `scripts/test-belegung.mjs`: Die Attrappe von `pruefePlanZugang` liest jetzt `globalThis.__ausgelassen`. Standard ist 0/0, nach dem Fall wird er im `finally` zurückgesetzt. Neu ist ein Fall an der Aktion mit `ausgelassenePlaene = 1` für beide Zweige, mit 4 Prüfungen: Antwort und Planbestand ohne „Pläne löschen“; Antwort mit Hinweis und Planbestand mit „Pläne löschen“, Einträge geleert, also kein sichtbarer Plan gesperrt.
- **N2** `scripts/test-actionguard.mjs`: Neu ist der Fall „Stücke: mittleres scheitert – kein Stück danach, 150 von 301“, mit 301 Kennungen und den Antworten [okA, dbFehler, okA]. Erwartet werden die Meldung „… 150 von 301 Übungen. Nicht: Gruppe auflösen, übrige 151 Übungen fehlgeschlagen …“ und die Stücke `[150, 150]`.
- **N3** `scripts/test-plan-zugang-aufrufe.mjs`:
  - **V1:** Bindungen gelten nur mit `const`, mit Wortgrenze davor. Bei `let`/`var` (einfach oder im `Promise.all`) gibt es ein eigenes Urteil `MIT_LET` („Ergebnis mit let oder var gebunden – es lässt sich vor der Auswertung überschreiben“). Heute bindet keine ausgewählte Aktion mit `let`/`var` (grep, siehe Evidence).
  - **V2:** Ein neuer Importausdruck `IMPORT` liest `import f from`, `import f, { g } from` und `import { g } from`. `import type …` und `import * as` liest er nicht. `modulSchreiber` liefert `{ benannt, standard }`.
  - `defaultSchreibt` erkennt `export default (async) function`, einen Pfeil, `export default NAME` und `export { NAME as default }`. Eine andere Default-Form zählt als schreibend. Ein Modul ohne Default-Export schreibt darüber nicht.
  - Für Selbsttests nimmt `pruefeDateien(quellen, { module })` virtuelle Module an. Diese werden nie gecacht.
  - Nebenbei ist dabei eine Lücke an benannten Importen geschlossen: Die gemischte Form `import f, { g } from` wurde bisher gar nicht gelesen. Mutante V2c unten zeigt das.
  - **Z1:** Die Ausnahme für `setWarmupDone` trägt jetzt `wortlaut: ["let playerId = me.id;", "if (targetPlayerId) {"]`, `zweigKopf: "if (targetPlayerId) {"` und `nurImZweig: "playerId"`.
  - `bilanz` → `zweigGrundFehlt` verlangt:
    - beide Wortlaute im entkernten Rumpf, also ohne Kommentare,
    - die `const`-Bindung der Prüfung im Block hinter dem Kopf,
    - `playerId` außerhalb dieses Blocks nur bei seiner Deklaration gesetzt (`=`, `??=`, `||=`, `&&=`).
  - Selbsttests: 2 zu V1, 7 zu V2 (5 Default-Formen, die gemischte Form und als Gegenprobe ein lesender Default), 4 zu Z1 (der echte Rumpf ist erfüllt, die Mutante Z1 aus dem Review, `playerId` nach dem Zweig neu gesetzt, die Prüfung in einem anderen Zweig).
  - Kopf: V1, V2 und Z1 sind beschrieben. **V3, V4 und Z3 stehen jetzt ausdrücklich und mit diesen Namen** unter „WAS ER NICHT SIEHT“. Vorher standen V3 und V4 ohne Namen da, und Z3 war nur aus der Auswahlbeschreibung ablesbar. Neu genannt ist dort die offene Achse „Feld eines const-Ergebnisses verändert (`(zugang as any).ok = true`)“.
- `src/app/training/actions.ts` ist nicht berührt (`git status`).

Why: N1 verlangt, dass die Zahl nichts doppelt nennt. Die Zusammensetzung steckte in einer Server-Aktion, und die Testskripte erreichten den Zweig nicht (der Befund nennt test-belegung.mjs:1038). Als reine Funktion ist jede Zeile der Tabelle ohne Datenbank prüfbar. Der Fall in test-belegung belegt zusätzlich, dass die Aktion die Funktion richtig verdrahtet (Konventionen C: Ein getesteter Helfer beweist die Verdrahtung nicht). N2 und N3 sind die Fixes, die das Review vorschlägt. Bei Z1 binde ich nicht nur den Wortlaut, sondern auch die Lage der Prüfung und die Zuweisungen an `playerId`. Der Grund der Ausnahme hängt an allen dreien.

Evidence (alle im Worktree, nacheinander):
- `node scripts/test-plan-zugang.mjs` → „OK – 135 Pruefungen gruen.“ Vorher waren es 120, neu sind 2 + 10 + 3.
- `node scripts/test-plan-zugang-aufrufe.mjs` → „OK – 65 Pruefungen gruen, 112 Aktionen.“ Vorher waren es 52, neu sind 2 + 7 + 4. Es sind weiter 112 Aktionen, die Repo-Prüfung „keine Aktion ohne Mannschaftsprüfung“ ist grün.
- `node scripts/test-actionguard.mjs` → „OK – 109 Pruefungen gruen“, vorher 108. Die zwei erwarteten Zeilen „Server-Action fehlgeschlagen: unbenannt Error“ stehen dabei.
- `node scripts/test-belegung.mjs` → „belegung: 253/253 Prüfungen bestanden“, dazu die erwartete Zeile „Server-Action fehlgeschlagen: copyWeek lesen“.
- `node scripts/test-schreibpruefung.mjs` → „OK – 49 Pruefungen gruen (587 Dateien, 1745 Funktionen; 48 Aktionsdateien, 0 Ausnahmen).“
- `npx tsc --noEmit` → keine Ausgabe, Exit 0.
- Rot gegen kaputt (Satz 4), je Lauf eine Mutante, gelesen wurde die rote Prüfung:
  - N1 an der Aktion, vorübergehend in `actions.ts` gesetzt und mit Edit zurückgenommen: `...hinweisWenn(withPlans && keptPlaene > 0)` → Exit 1, „FAIL deleteBlock mit „Pläne löschen“, ein Wechsler, nichts gesperrt: Antwort mit Hinweis“ (erhalten ohne `hinweis`). `sichtbar: plans.length + zugang.ausgelassenePlaene` → Exit 1, „FAIL deleteBlock ohne „Pläne löschen“, ein Wechsler: Antwort“ (erhalten „3 Pläne laufen …“).
  - N1 an der Funktion: Die drei neuen Mutanten in test-plan-zugang laufen bei jedem Lauf mit und sind im Gesamtergebnis grün, also hat jede ihre genannte Prüfung rot gemacht.
  - N2, S6: Die Ersetzung aus `mutiere-stuecke-r2.mjs --s6` habe ich vorübergehend in `src/lib/actionGuard.ts` gesetzt und mit Edit zurückgenommen. `git diff --stat -- src/lib/actionGuard.ts` ist danach leer. Ergebnis: Exit 1, „1 von 109 Pruefungen fehlgeschlagen“, „FAIL Stücke: mittleres scheitert – kein Stück danach, 150 von 301“, erhalten `[…, [150,150,1]]`. Die Meldung war unter S6 dieselbe, gefangen hat der Teil `stuecke`: Nach dem Fehler wurde ein drittes Stück geschrieben.
  - N3: Läufer `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-yjo1/backend/mutiere-aufrufe-r3.mjs`. Er schreibt je Mutante eine Kopie des Tests mit `root` auf den Worktree nach `aufrufe-mutante.mjs` (gleicher Ordner) und führt sie aus. Ergebnisse:
    - V1 (`let` angenommen) → Exit 1, „Selbsttest V1: let, danach überschrieben“
    - V1b (`let` im Promise.all) → Exit 1, „Selbsttest V1: let im Promise.all“
    - V2 (Default nicht gezählt) → Exit 1, die 5 Default-Formen
    - V2b (unlesbarer Default nicht schreibend) → Exit 1, „Selbsttest V2: unlesbarer Default zählt als schreibend“
    - V2c (alter Importausdruck) → Exit 1, die 5 Default-Formen und „gemischter Import, benannter Schreiber“
    - Z1 (Grund nicht geprüft) → Exit 1, alle 3 Z1-Mutanten
    - Z1b (`nurImZweig` aus) → Exit 1, „playerId nach dem Zweig neu gesetzt“
    - Z1c (Block hinter dem Kopf aus) → Exit 1, „Prüfung in einem anderen Zweig“
- Leser und Aufrufer (grep): `weiterAlsEinzelplanSatz` hat Leser nur noch in planZugang.ts selbst und in test-plan-zugang. `deleteBlockMeldung` wird nur in blocks/actions.ts:1622 gerufen. `anzahl` und `nichtGeaendertBei` braucht blocks/actions.ts weiter (2332 ff.), der Import bleibt. `let`/`var`-Bindungen einer Prüfung in den fünf Ordnern und in training/actions.ts: 0 Treffer.

Not run (Auftrag): `check.mjs`, `next build`, die lokale Datenbank. Device lief nicht (Rolle).

Questions raised:
- Wortlaut bei 0 sichtbaren Plänen ohne „Pläne löschen“ (siehe Did): Der Satz über die Ausgelassenen steht dann ohne „0 Pläne … Dazu“. Wenn der Lead das wörtliche „Dazu …“ auch dort will, geht der Sonderfall in `deleteBlockMeldung` und seine Mutante in test-plan-zugang weg, und der Testfall ändert seine Erwartung. → offen, nicht gefragt (kleine Wortwahl, nach Brief kein Review mehr).
- Für den Lead oder docs: `ARCHITEKTUR.md` hat keine Zeile zu `lib/auth/planZugang` (grep: 0 Treffer, weder `planZugang` noch `weiterAlsEinzelplan`). Wenn das Modul in dieser Aufgabe neu ist, fehlt seine Zeile. Ich habe sie nicht geschrieben, `ARCHITEKTUR.md` gehört nicht zu meinen Pfaden.
- Weiter offen und nicht Teil dieses Passes: Archivierte Pläne zählen in der Meldung als „laufen weiter“ (im Review am Rande genannt, schon vor der Aufgabe so).

Blockers: none

Blocked tool calls: none

Hinterlassen außerhalb des Projekts: `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-yjo1/backend/{mutiere-aufrufe-r3.mjs, aufrufe-mutante.mjs}`. Die zweite Datei ist die Kopie der letzten Mutante (Z1c). Außerdem legen test-plan-zugang.mjs und test-actionguard.mjs bei jedem Lauf selbst Ordner im tmpdir an (`plan-zugang-*`, `guard-*`). Gelöscht habe ich nichts. Im Worktree sind nur die sechs genannten Dateien geändert (`git status --short`): scripts/test-actionguard.mjs, scripts/test-belegung.mjs, scripts/test-plan-zugang-aufrufe.mjs, scripts/test-plan-zugang.mjs, src/app/admin/blocks/actions.ts, src/lib/auth/planZugang.ts.

### Review

Runde 1 (deep) an 8792ec8: concerns, 5 h, alle im Diff, Backend 2. Voller Bericht: `evidence/ath-yjo.1/critical-1.md`.

Runde 2 an 551ebd9: concerns, 3 h (N1 Zahl in der Meldung von deleteBlock, N2 Testfall, N3 offene Achsen der Kontrolle), keine Klasse a. Voller Bericht: `evidence/ath-yjo.1/critical-2.md`. N1, N2 und aus N3 die Achsen V1, V2, Z1 behebt Backend 3; V3, V4 und Z3 bleiben im Kopf des Tests benannt.

### Regelvergleich des Leads (28.12.2026, Festlegung 11 / F10, 551ebd9, lokale Datenbank)

`evidence/ath-yjo.1/regelvergleich.mjs`: `darfTeamPlanen` gegen `can_plan_team` in 30 Rollenlagen (5 Rollen, mit/ohne `team_id`, mit/ohne `staff_teams`) gegen jede Mannschaft und null: 180 Vergleiche, 0 Abweichungen. Der echte Lader ueber PostgREST, jede Kennungsart eigen, unbekannt und fremd, dazu eine eigene Alternative mit `imPlan`: 23 weitere Vergleiche, 0 Abweichungen. Die zwei angelegten Zeilen sind wieder entfernt.

Backend 3 am Diff geprueft (Lead): N1 bis N3 erledigt. Wortlaut bei 0 sichtbaren Plaenen (Satz ueber die Ausgelassenen steht allein) angenommen.

### Browser-Messung (Lead, 28.12.2026)
Gebaute App an 020fa41, Athletiktrainer, 1180x820, eigener Kader (U19), nur an einem eigenen Probe-Block; Bestand danach wie vorher. Wie erwartet: Block anlegen (2 Plaene), Tagesvorlage auf die ganze Woche (28 Uebungen, andere Woche unberuehrt), Woche uebertragen (28), Zellen leeren (0, andere Woche unberuehrt), Notiz an einem Tag, Block mit Plaenen loeschen.
Die ersten drei Laeufe waren rot durch das Skript (keine Zellen markiert, Notizfeld liegt im Menue, zu frueh gezaehlt); der vierte lief durch. Ausgabe des vierten: `evidence/ath-yjo.1/browser-planung.txt`.
Nicht gemessen: Einzelplaene „Kader: Woche kopieren“ und „Kader: Tag leeren“, Desktop-Breite.
Woche uebertragen dauerte 6,0 s fuer 14 Tage (Rechner stark belastet, ein Lauf): die Aktion schreibt Tag fuer Tag nacheinander, schon vor dieser Aufgabe. Eigener Befund.

## Documentation report — ath-yjo.1

Did:
- `ARCHITEKTUR.md`, Abschnitt „Wer ist das, und was darf er?“:
  - neue Zeile „Wer darf an diesem Plan, Block, dieser Vorlage schreiben?“ (nach der Zeile zu `can_plan_team`): `darfTeamPlanen` (`lib/auth/teamZugang`), `PLAN_ABSAGE`, Lader `pruefePlanZugang` (`lib/auth/planZugang`), die Sätze über ausgelassene Mitglieder, Abgrenzung zu `darfAthlet`/`darfTeam`/`teamAbsageFuer` (Sehen) und zu `lib/tracker/schreibrecht`, Vorlagen (`can_write_template`), ein Satz zum mechanischen Test (sieht den Prüfaufruf vor dem ersten Schreiben, nicht ob die richtigen Kennungen geprüft werden).
  - Zeile „Darf dieser Benutzer hier schreiben?“ (Tracker): die vier Funktionen von `schreibrecht`, Regel dahinter, Admin-Nein.
  - Zeile zu `lib/actionGuard`: `Schritte.stueckweise` ergänzt.
- `docs/aenderungen.md`: eine Zeile (28.12.), Sichtbar „ja“, Migration „nein“.
- `docs/fehlerarchiv.md`: zwei Zeilen. (1) Ursprungsfehler, Muster „Oberfläche mit Sperre verwechselt“. (2) Was critical in Runde 1 und 2 an der Kontrolle und der Meldung fand, Muster „Prüfwerkzeug ohne Zähne“.

Why:
- Zahlen aus dem Bericht: 112 Aktionen und 33 Ausnahmen (Backend 1), 5 Befunde h in Runde 1 und 3 in Runde 2, 180 Vergleiche mit 0 Abweichungen (Lead, Regelvergleich), Stand `8792ec8`/`551ebd9`. Nichts neu gerechnet; die 33 Ausnahmen und die 112 Aktionen stammen aus Backend 1, Backend 2 und 3 melden weiter 112 Aktionen. Ob sich die 33 Ausnahmen durch die `{ zweig }`-Ausnahme von `setWarmupDone` geändert haben, steht im Bericht nicht; ungeprüft.
- Die sichtbaren Punkte der Aufenthaltsmeldungen kommen aus „Sichtbar für HG“ (Backend 1) und Backend 2/3 (`deleteBlockMeldung`).
- Geprüft per `git grep`: `darfSchreibenFuerAthlet`, `darfImportAendern`, `deleteBlockMeldung`, `stueckweise`, `ausgelasseneMitglieder` stehen in `src/lib`; `darfTeamPlanen`, `PLAN_ABSAGE`, `pruefePlanZugang`, `ZUGANG_LESEFEHLER`, `ausgelassenSatz`, `nurAusgelasseneSatz`, `weiterAlsEinzelplanSatz` stehen per `grep -n "^export"` in `teamZugang.ts` und `planZugang.ts`; `darfAthlet`, `darfTeam`, `teamAbsageFuer` in `teamZugangServer.ts`.
- Die Zeilen von `ARCHITEKTUR.md` zu `teamZugang` fehlten bisher ganz (kein Treffer für `teamZugang`); der Unterschied zu `darfAthlet` steht jetzt in der neuen Zeile.

Left for the lead: keine Statuswörter. Das Fehlerarchiv trägt „lokal“ statt eines Ergebnisses; CI und Gate B schreibt der Lead.

Task summary (draft for the user):
- Jede schreibende Aktion an Plänen, Blöcken, Live-Erfassung und Tracker-Werten prüft jetzt selbst Rolle und Mannschaft, nach derselben Regel wie die Datenbank (`can_plan_team`).
- Eine fremde oder unbekannte Kennung wird mit einem Satz abgelehnt, nichts wird geändert; vorher gab es Teil-Erfolg, „n von m“ oder eine falsche Erfolgsmeldung.
- Blockaktionen nennen gewechselte Athleten; Supersatz auflösen oder ändern wirkt nur im eigenen Plan (vorher in jedem Plan mit demselben Schlüssel).
- Zum Anklicken: Tag ändern, Woche kopieren, Vorlage anwenden und Block-Zellen leeren als Athletiktrainer des eigenen Kaders (iPad quer, Desktop); sie gehen weiter. Keine Migration.
- Lokal gelaufen: Testskripte der Berichte und Regelvergleich (180 Lagen, 0 Abweichungen); `check.mjs`, `next build`, Browser und Datenbankprobe laufen noch.

Questions raised:
- Backend 1 meldete, `ARCHITEKTUR.md` Zeilen 28 und 399 sollten sagen, wovon sie sich unterscheiden; Zeile 28 (SQL) habe ich nicht verändert, die Abgrenzung steht in der neuen Zeile.
- Der Bericht nennt als offene Befunde (keine Dokumentation von mir): `staffTeamIds` verschluckt Lesefehler, archivierte Pläne zählen in der Meldung als „laufen weiter“, `copyBlockWeek` sagt bei lauter Ausgelassenen „Keine Athleten gewählt.“. Ob sie als Beads angelegt sind, weiß ich nicht.
- `docs/befunde.md`: keine Zeile geprüft; ich habe keine `B-…`-Zeile gefunden, die diese Aufgabe erwähnt (nicht gesucht über die Dateinamen der Aufgabe hinaus).

Blocked tool calls: none. Ein Edit-Aufruf war ein Versehen (leere Ersetzung, abgelehnt, ohne Wirkung); ein Edit schlug fehl, weil der gesuchte Text im Fehlerarchiv anders lautete, und lief mit dem richtigen Text.


### CI (lokaler Ersatz, GitHub startet keine Laeufe)
An bf2cdf0, 28.12.2026: `tsc` Exit 0; alle 131 Testskripte in drei Teilen, 0 rot; `next build` Exit 0. Keine Migration, darum kein Lauf mit Datenbank von null.
Bereit fuer Gate B.
