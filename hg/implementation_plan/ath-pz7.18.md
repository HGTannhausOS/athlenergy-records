# Implementation Plan — ath-pz7.18

## Task
Hat ein Athlet an einem Trainingstag etwas eingetragen, löscht oder überschreibt kein Weg der App diesen Tag. Heute prüfen das sieben Aktionen der Blockansicht und das Laden einer Vorlage, und nur auf Sätze; die Wege des Planeditors prüfen nichts.

## Context
- **HG 27.12.2026 (Dialog):** (1) Es sperren **Sätze, Dauer, Anstrengung, Notizen**; ein Warm-up-Haken und eine Übungswahl sperren nicht. (2) Bei Massenvorgängen werden Athleten mit Einträgen **ausgelassen**, danach steht da, bei wem nicht und warum. (3) Das laufende, noch nicht gespeicherte Training ist eine eigene Aufgabe (ath-pz7.20, danach).
- **HG 27.12.2026 (Gate A, freigegeben):** falsche Sätze über eine eigene Aktion „Einträge löschen“; `deleteExercise` wird bei Einträgen abgelehnt.
- Aufgenommen: ath-np3 (a, M), ath-orw (a, M). ath-mup ist abgetrennt (ath-pz7.21, Rat der Planprüfung). ath-kay geht nach ath-pz7.20.
- `src/lib/blocks/belegung.ts` (`tagesBelegung`, `planeMitErfasstenWerten`): die eine Regel seit ath-pz7.15; ihr Kopf nennt die offene Frage, die HG jetzt entschieden hat. Bericht `hg/reporting/ath-pz7.15.md`.
- `src/lib/actionGuard.ts` (`schreibAktion`, `Schritte`, `liesAlle`) für Meldungen und Teilerfolge.
- Datenbank: `training_logs`, `training_notes`, `exercise_selections` hängen per Cascade an `training_exercises`; `training_sessions`, `warmup_completions` an `training_days` (0001, 0003, 0009, 0074). Lesen dürfen Betreuer Sätze, Notizen und Einheiten derselben Athleten (`lesbare_spieler()`), an der lokalen Datenbank nachgesehen.
- `block_week_cells.has_logs` (0127) zählt nur Sätze ohne Warm-up-Zeilen; die Sperre zählt alle Sätze.
- Fehlerfamilien: „Halb umgestellt“, „Zweite Antwort auf dieselbe Frage“, „Gekürzte Lesung entscheidet über ein Löschen“.

**Wege, die löschen oder überschreiben** (gesucht an bbc2ae4 mit `grep` nach `.delete(` auf Plan-Tabellen; Backend zählt noch einmal, auch `update` auf `day_id`, `week`, `weekday`, `unit_no`, `date`):

| Weg | Heute |
|---|---|
| `plans/actions.ts`: `deletePlan`, `deletePlans`, `archivePlans` (künftige Wochen), `removeUnit`, `removeTrainingExercise`, `removeWarmupFromPlanDay`, `clearDay` | keine Sperre |
| `plans/actions.ts`: `clearDayForRoster`, `applyDayTemplateForRoster`, `copyDayCore` (→ `copyDay`, `copyWeek`, `copyWeekToFollowing`, `copyWeekForRoster`) | keine Sperre |
| `live/actions.ts`: `removeExerciseFromDay` (Regel „Übung“) | keine Sperre |
| `exercises/actions.ts`: `deleteExercise` (löscht per Cascade aus 0029 die Plan-Übungen aller Athleten samt Sätzen) | keine Sperre |
| `lib/plans/warmup.ts`: `warmupEntfernen` (→ `warmupLoeschen`, `warmupAnwenden`, `insertWarmupIntoPlanDay`) | keine Sperre |
| `lib/plans/applyTemplate.ts`: `dayHasLogs` | nur Sätze, eigene Regel |
| `blocks/week-actions.ts`: `lockedDayIds` | nur Sätze |
| `blocks/actions.ts`: `deleteBlock`, `zieleSchreibenSchritte`, `clearCells` | nur Sätze |
| `blocks/actions.ts`: `setBlockWeeks`, `setBlockWeekdays` | fragen nur `belegt`; eine Einheit an einem Tag ohne Übungen sieht niemand |

**Bewusst nicht Teil:** Athlet, Mannschaft oder Verein endgültig löschen (Löschrecht, muss alles mitnehmen); Übung im Plan tauschen (`tauschePlanUebung`, eigene Regel seit ath-pz7.13/16); eine Sperre in der Datenbank selbst: Zwischen Prüfen und Löschen bleibt ein kurzes Fenster, und wer direkt über die Schnittstelle löscht, wird nicht gebremst (Betreuer dürfen es per Zeilenrecht). Beides wird im Code-Kopf benannt.

**Planprüfung 27.12.2026** (critical, concerns, `evidence/ath-pz7.18/planpruefung-1.md`): alle Befunde übernommen, eingearbeitet unten. Die erste Fassung von Kriterium 1 („an einem Tag … löscht kein Weg der Tabelle etwas“) ist **gestrichen**: Sie verbot das erlaubte Löschen einer Übung ohne eigene Einträge.

Ledger: N 27/60 · G: Durchgang ist auf den 28.12.2026 geplant (HG).

## Overall goal
Eine Regel „an diesem Tag steht etwas vom Athleten“, von jedem löschenden Weg gefragt, vor dem ersten Löschen.

## Agent tasks
### Storage
1. Migration **0157**: `block_week_cells.has_logs` antwortet wie die neue Regel (Sätze jeder Zeile des Tages, auch Warm-up; Einheit; Notiz), über drei `exists`-Unterabfragen, keine neuen Joins. `create or replace`, `security invoker`, Rückgabespalten und Rechte unverändert. Der Kopf zitiert die bewusst geänderte Absicht aus 0127. Reihenfolge: **Code zuerst** (sonst zeigt die Ansicht gesperrt, was der alte Code noch leert). Rückweg, Zählabfrage, Eintrag in `docs/grosses-update.md` mit Reihenfolge zum Code.
2. Laufzeit der Funktion vorher/nachher am größten Demoblock, mit dem Satz, dass sie über die echte Datenbank nichts sagt.
3. Probe in `scripts/sicherheit/angriffe.mjs`: Wer einen Trainingstag löschen darf (Athletiktrainer, Trainer, Admin), sieht Sätze, Einheit und Notiz dieses Tages. Sonst läse sich ein fehlendes Leserecht als „frei“.

### Backend
1. **Regel** in `lib/blocks/belegung.ts`: `erfasst` = Satz ODER Einheit nach dem Wortlaut von 0146 (`session_rpe is not null or duration_min > 0`) ODER Zeile in `training_notes` mit `note <> ''` (Text wird nicht geladen; Trainertexte in `training_exercises.note` und `training_days.note` zählen nicht). Einheiten werden über die **Tageskennungen** gelesen, auch für Tage ohne Übungen; die frühe Rückkehr entfällt dafür. Sätze und Notizen laufen unter einer gemeinsamen Grenze, Einheiten neben den Übungen; Runden im Test gezählt. Der Kopf nennt die Invariante „wer löschen darf, darf alle drei Quellen lesen“ und die beiden Grenzen aus „Bewusst nicht Teil“. Alle Sperren werden vor dem ersten Schreiben gelesen; ein Lesefehler ändert nichts.
2. **Alle Wege** der Tabelle fragen diese Regel; `dayHasLogs` und `lockedDayIds` rufen sie, statt selbst zu lesen.
3. **Einzelner Tag, Einheit, Übung, Plan:** abgelehnt, nichts geändert. Sätze: „Nicht gelöscht: {Name} hat an diesem Tag schon etwas eingetragen.“ Beim Plan: „Nicht gelöscht: In diesem Plan stehen schon Einträge. Du kannst ihn archivieren.“ Bei einer Übung sperrt nur, was an **dieser** Übung hängt (Sätze, Notiz); Dauer und Anstrengung des Tages nicht, sie bleiben beim Löschen einer Übung erhalten.
4. **Mehrere (Kader, Wochen, Pläne):** gesperrt ist der Athlet an diesem Datum, sobald eine seiner Einheiten sperrt; für ihn wird weder ein Tag angelegt noch Notiz, Vorlage oder Übung geschrieben. Der Rest wird geändert. `copyWeekForRoster` nimmt nur laufende Pläne (`activePlansOf`), wie `clearDayForRoster`. `setBlockWeeks` und `setBlockWeekdays` gelten für alle und lehnen deshalb als Ganzes ab, über `belegt ∪ erfasst`. Meldung: „12 Trainingstage geleert. Nicht geändert bei: A, B, C und 2 weiteren – dort ist schon etwas eingetragen.“ (höchstens drei Namen). Bei Wochenkopie eines Plans statt Namen die Tage. Nur gesperrte: `ok: false`.
5. `archivePlans`: künftige Wochen bis zur letzten mit Einträgen bleiben, `weeks_count` folgt.
6. `copyDayCore` und `applyDayTemplateForRoster`: Lesefehler an Quelle oder Vorlage brechen vor dem Leeren ab; `copyWeek` und `copyWeekToFollowing` melden Teilerfolge ehrlich statt immer Erfolg; Tage und Übungen über `selectIn`, wo mehr als 1 000 möglich sind.
7. **Korrekturweg:** neue Betreuer-Aktion „Einträge dieser Übung löschen“ (ein Athlet, ein Tag, eine Übung): löscht Sätze und Notiz dieses Slots und führt den e1RM nach (vorhandene Funktion aus `e1rmNachTausch`). Rolle **und** Zugehörigkeit geprüft. Danach lässt sich die Übung entfernen.
8. **`deleteExercise`:** abgelehnt, solange an einer Plan-Übung ein Satz oder eine Notiz hängt.
9. **Tests:** `test-belegung.mjs` um die drei Quellen und um die Verdrahtung **aller** Wege der Tabelle erweitern: Ein neuer `.delete(` auf `training_days`, `training_exercises`, `training_plans`, `exercises` ohne die Regel davor macht den Test rot, Ausnahmen nur in einer Liste mit Grund (Grenze: ob dieselben Kennungen gefragt werden, sieht der Test nicht). `KASKADE` der Attrappe um `training_sessions`, `training_notes`, `warmup_completions`, `exercise_selections`, `exercises` ergänzen und gegen die Migrationen prüfen; je Quelle eine Gegenprobe, auch (0 Minuten, keine Anstrengung) und „Einheit an einem Tag ohne Übungen“.

### Frontend
1. Die Aufrufer (`RosterDayClear`, `RosterWeekCopy`, `PlanList`, `PlanEditor`, Blockansicht) zeigen die neuen Meldungen über die vorhandenen Bauteile, auch lange mit Namen; kein neues Design.
2. Rückfragen sagen die Wahrheit: „Bestehende Übungen werden ersetzt. Tage mit Einträgen bleiben unverändert.“
3. **„Einträge löschen“** in der Live-Erfassung an einer Übung mit Einträgen, neben „Übung entfernen“, im vorhandenen Stil, mit Rückfrage: „{n} Sätze von {Name} bei {Übung} endgültig löschen?“
4. Was die Blockansicht als erfasst zeigt, folgt 0157; Beschriftung nur ändern, wenn sie „Sätze“ sagt.

### Critical
Review depth: standard — endgültiges Löschen erbrachter Leistung.
Look at:
- `lib/blocks/belegung.ts` — jede der drei Quellen sperrt; leere Zeilen (0 Minuten ohne Anstrengung, leere Notiz) sperren nicht fälschlich; ein Lesefehler oder eine fehlende Leseberechtigung wird nie zu „frei“.
- alle Wege der Tabelle — kein Löschen vor der Prüfung; kein Weg fehlt.
- `archivePlans`, `restorePlans` — keine Woche mit Einträgen verschwindet.
- Kaderwege — ausgelassen heißt vollständig unverändert (auch Tagesnotiz, Vorlage, Einheiten 1..n).
- „Einträge löschen“ — nur dieser Slot, Rolle und Zugehörigkeit, e1RM danach richtig.
- 0157 — gleiche Antwort wie die Regel in TypeScript, gleiche Zählwerte, gleiche Rechte.

### Device check
Lane web, Athletiktrainer 1180×820. Startdaten legt der Lead an (vier Athleten: Sätze, nur Dauer, nur Notiz, nur Warm-up-Haken).
1. „Training fällt aus“ für alle vier → drei Namen als nicht geändert, der vierte geleert.
2. Plan mit Einträgen löschen → abgelehnt mit Hinweis auf Archivieren; Plan ohne Einträge löschen → weg.
3. Einheit und Übung mit Einträgen löschen → abgelehnt; Übung ohne Einträge am selben Tag → weg.
4. Woche auf eine Woche mit Einträgen kopieren → Tag mit Einträgen unverändert, die Meldung nennt ihn.
5. Blockansicht: Tag nur mit Dauer ist als erfasst gezeigt und gesperrt; Block kürzen über diesen Tag → abgelehnt.
6. Live: Übung mit Sätzen entfernen → abgelehnt; „Einträge löschen“, dann entfernen → weg, Dauer des Tages steht noch.

### Documentation
`ARCHITEKTUR.md` (Zeilen 126 und 560), `docs/aenderungen.md`, `docs/grosses-update.md` (0157), `docs/fehlerarchiv.md` (eine Zeile, „Halb umgestellt“). Köpfe von `belegung.ts` und `deleteBlock` durch Backend.

## Sequencing
Storage und Backend gleichzeitig in getrennten Worktrees (keine gemeinsamen Dateien) → Frontend → Critical → Fixes → Device → Docs → Abschluss.

## Controls per layer
- Regel: `test-belegung` mit Attrappe, je Quelle eine Gegenprobe.
- Verdrahtung: Syntaxbaum-Test über alle löschenden Wege.
- Datenbank: Abgleich 0157 gegen die TypeScript-Regel an Demodaten mit allen vier Fällen.
- Oberfläche: Device-Schritte 1 bis 6. Offen: das Zeitfenster zwischen Prüfen und Löschen hat keine Kontrolle.

## Acceptance criteria
- Kein Weg der App löscht oder überschreibt einen Satz, eine Notiz oder eine Einheit mit Dauer > 0 oder Anstrengung, noch den Tag oder Plan, an dem sie hängen. Ausnahmen: „Bewusst nicht Teil“ und die ausdrückliche Aktion „Einträge löschen“.
- Eine Übung ohne eigene Sätze und Notiz lässt sich löschen; ein Tag nur mit Warm-up-Haken oder Übungswahl lässt sich leeren.
- Kadervorgänge ändern alle übrigen Athleten und nennen, bei wem nicht und warum; Blocklänge und Wochentage gelten ganz oder gar nicht.
- Alle Sperren werden vor dem ersten Schreiben gelesen; ein Lesefehler ändert nichts.
