# Implementation Plan — ath-yjo.1

## Task
Jede Aktion, die Pläne, Plantage, Plan-Übungen, Blöcke oder Trackerwerte ändert, prüft selbst, ob der Athlet oder die Mannschaft zum Betreuer gehört. Heute prüft sie nur die Rolle.

## Context
- **HG 28.12.2026:** Mängelgruppe „Rechte (Recommended)“; Nachtlauf „Ja, nach der Gegenprüfung (Recommended)“; Gate B bei HG. Teil 1 von zwei; Teil 2 (ath-yjo.2, Datenbank und Prüfwerkzeuge) folgt nach ath-pow.
- **Folds:** ath-6q1 (b, M, darin ath-bv0), ath-3o5 (h, S).
- **Kein offenes Loch:** Die Zeilenregeln der Datenbank lehnen fremde Athleten heute ab. Es fehlt die zweite Schicht, und eine abgelehnte Änderung kann als „0 Zeilen“ oder mit einer irreführenden Meldung enden. Keine der betroffenen Dateien arbeitet mit dem Admin-Client (gesucht am 28.12.2026).
- **Bestand:** `lib/auth/teamZugang` (Regel) und `teamZugangServer` (`darfTeam`, `darfAthlet`, `darfAthleten`); `lib/tracker/schreibrecht.darfSchreiben`. Schon geprüft: `setDayStartTime`, `loescheEintraegeDerUebung`.
- **Falle, gelesen:** `darfTeam` lässt einen Athletiktrainer auch über seine eigene `team_id` zu. Die Datenbank (`can_plan_team`, 0158) verlangt beim Planen eine Zeile in `staff_teams`. Mit `darfAthlet` sagte die App „ja“ und die Datenbank schriebe nichts. Zum **Schreiben an Plänen** gilt darum dieselbe Bedingung wie in `can_plan_team`: Admin, oder Athletiktrainer mit `staff_teams`-Zeile.
- **Nicht dabei:** Aktionen, die nur eine Vorlage ändern (Regel ist dort der Eigentümer, `can_write_template`), der Übungskatalog, Seiten zum Lesen.
- **Planprüfung** (critical, deep, concerns, 10 Befunde, `evidence/ath-yjo.1/planpruefung-1.md`, dort die Tabelle „Kennungen je Aktion“): eingearbeitet unter „Festlegungen“; sie gelten vor den Aufgaben, wo beide sich widersprechen. **Gate A: vom Lead freigegeben am 28.12.2026 nach HGs Nachtlauf-Antwort.**
- **Sichtbare Änderung, im Bericht für HG:** Supersatz auflösen oder ändern wirkt künftig nur im Plan, in dem es geschieht (F1). Heute trifft es jeden Plan, der ihn aus derselben Vorlage oder Kopie hat.
- **Offen für HG (Zahl, hält nichts auf):** Q1 aus der Prüfung: gibt es Athletiktrainer mit `team_id` ohne passende `staff_teams`-Zeile? Sie könnten danach in der Live-Erfassung nicht mehr für diese Mannschaft eintragen, wie die Datenbank es schon vorsieht.
- Ledger: N 47/60 · G 0/15 (nach ath-5sf).

## Overall goal
Eine fremde Kennung in einem Aufruf ändert nichts und bekommt eine klare Absage, unabhängig von der Datenbankregel.

## Festlegungen aus der Planprüfung
1. **Regel (F4):** Der Admin-Zweig steht vor jeder Prüfung auf eine leere Mannschaft: Admin ja, auch ohne Mannschaft; Athletiktrainer ohne Mannschaft nein. Testmatrix: 5 Rollen × `staff_teams` ja/nein × `team_id` gleich/ungleich × Mannschaft leer. Dazu Lader: archivierter Plan und Block (erlaubt), gewechselter Athlet, Liste aus zwei eigenen Mannschaften (erlaubt).
2. **Weitere Kennungen (F2):** Alternative, Mannschaft direkt, Import. Nimmt eine Aktion eine Unterkennung, wird **sie** über ihren Plan geprüft, und `planId` muss dieser Plan sein.
3. **Gruppen (F1):** `ungroupTrainingExercises` und `updateTrainingGroup` ändern nur Übungen von Tagen dieses Plans. Test mit zwei Plänen und demselben `group_key`.
4. **Blöcke (F3):** Ganz abgelehnt wird nur wegen Kennungen **aus dem Aufruf**. Abgeleitete Mitglieder, die die Mannschaft gewechselt haben, werden ausgelassen und in der Meldung genannt; die übrigen gehen weiter. Testfall.
5. **Umstellen (F5, F7a):** auch `setDayStartTime`, `loescheEintraegeDerUebung` und in `training/actions.ts` `saveDayLogsForPlayer`, `setWarmupDone` für einen Athleten von `darfAthlet` auf die Planregel. Dort nur diese Aufrufe ändern: ath-laz.1 ändert dieselbe Datei auf eigenem Branch.
6. **Dazu (F7b):** `admin/blocks/matchday-actions.ts`. Nicht dabei: `setExerciseSelectionForPlayer`, `saveExerciseSetting` (Slot gehört zum Athleten?) und `import-actions.importiere` → eigener Befund; `ensureRollingWeeks` beim Laden → Ausnahme mit Grund.
7. **Tracker (F6):** Der Admin kann die Seite nicht öffnen, also gilt die Tracker-Regel (er bekommt eine Absage, keine Umleitung). Rollenwächter **ersetzen**, nicht ergänzen; Mannschaft und `staff_teams` gleichzeitig lesen.
8. **Eine Regel (F9):** `darfSchreiben` ruft den Athletiktrainer-Zweig der neuen Regel und sagt das Admin-Nein ausdrücklich.
9. **Mechanischer Test (F8):** **jede** exportierte Aktion der `"use server"`-Dateien unter `admin/{plans,blocks,live,templates}` und `admin/monitoring/tracker`, nicht nur die mit Rollenwächter, dazu die Live-Wege aus 5. Aufruf im Rumpf, Ergebnis ausgewertet, vor dem ersten Schreiben; Kommentare zählen nicht; Ausnahmen mit Grund, rot bei verwaister Ausnahme. Selbsttest: Lücke, Aufruf nur im Kommentar, Ergebnis verworfen.
10. **Runden:** Lader zusammen mit der ersten vorhandenen Lesung (`Promise.all`), wo keine Schreibung davor liegt.
11. **Gleichheit mit der Datenbank (F10):** Der Lead vergleicht am Ende lokal `can_plan_team` und die App-Regel für alle Demo-Konten und Mannschaften.

## Agent tasks
### Frontend
Not needed for this task.
### Backend
1. **Regel** in `lib/auth/teamZugang`: „darf für diese Mannschaft planen“, wörtlich nach `can_plan_team` (Bedingung im Kommentar zitieren). `darfTeamSehen` bleibt unverändert.
2. **Lader** in `lib/auth/planZugang.ts`: vom Aufruf zur Mannschaft, je einmal für Athleten, Pläne, Plantage, Plan-Übungen und Blöcke, immer für eine **Liste** (Sammelaktionen: eine Abfrage für alle, über `selectIn`). Eine unbekannte Kennung ist ein Nein, ein Lesefehler auch. Eine Absage für „gibt es nicht“ und „gehört dir nicht“ (wie `teamAbsage`).
3. **Aufruf** in allen schreibenden Aktionen von `admin/plans/actions.ts`, `admin/blocks/actions.ts`, `admin/blocks/week-actions.ts`, `admin/live/actions.ts` und in den Aktionen von `admin/templates/actions.ts`, die in Pläne schreiben. Geprüft wird **jede** Kennung des Aufrufs: Quelle und Ziel beim Kopieren, jeder Athlet einer Sammelaktion, Block und Mitglieder.
4. **Sammelaktionen:** Gehört eine Kennung nicht dazu, wird nichts geändert. Vor dem ersten Schreiben prüfen.
5. **Zusammengehörigkeit:** Nimmt eine Aktion Plan und Tag (oder Athlet und Plan), gehört der Tag zu diesem Plan. Wo das heute fehlt, mitprüfen.
6. **Tracker** (`tracker/daten-actions.ts`): `setMatchDay`, `deleteDay`, `setValue`, `undoUpload` über `darfSchreiben`; beim Wert über die Mannschaft des Athleten, beim Import über die des Imports. **Vorher nachsehen**, ob der Admin diese Seite heute benutzen kann (`darfSchreiben` lehnt ihn ab). Wenn ja: nicht aussperren, sondern die Regel aus 1 nehmen und im Bericht nennen.
7. **Rückgabe** in der Form, die die Aktion schon hat; keine Weiterleitung, kein Wurf (`actionGuard`).
8. **Tests:** Regel je Rolle mit Gegenproben (Athletiktrainer nur mit `team_id` → nein); Lader mit unbekannter Kennung, gemischter Liste, Lesefehler, mehr als 1 000 Kennungen. **Mechanisch:** Jede exportierte Aktion mit `requireManagerWrite` in den genannten Dateien ruft einen Lader aus 2 oder steht mit Grund in einer Ausnahmeliste; Selbsttest mit eingepflanzter Lücke. Zeile in `ARCHITEKTUR.md` schreibt der docs-Durchgang.
### Storage
Not needed for this task (keine Migration).
### Critical
Review depth: deep.
- Regel gleich `can_plan_team`, Rolle für Rolle.
- Jede Kennung jeder Aktion geprüft, Quelle und Ziel; Prüfung vor dem ersten Schreiben.
- Keine Aktion verliert etwas, das heute erlaubt ist (Admin, Athletiktrainer mit mehreren Mannschaften, Athlet ohne Mannschaft, archivierte Pläne und Blöcke).
- Mechanischer Test: kann rot werden, Ausnahmeliste begründet.
- Runden: höchstens eine zusätzliche Runde je Aktion, bei Sammelaktionen nicht je Athlet.
### Device check
Not needed: sichtbar ist nur eine Absage, die über die Oberfläche nicht erreichbar ist. Der Lead prüft lokal am Browser, dass Tag ändern, Woche kopieren, Vorlage anwenden und Block-Zellen leeren für den eigenen Kader weiter gehen.
### Documentation
`ARCHITEKTUR.md` (Frage „Wer darf an diesem Plan schreiben?“), `docs/aenderungen.md`.

## Controls per layer
- Regel: Testskript mit Gegenproben. Lader: Attrappe mit fremder, unbekannter und gemischter Kennung. Aufruf in jeder Aktion: mechanischer Test (belegt den Aufruf, nicht die richtige Kennung; die prüft critical). Datenbank: `angriffe.mjs` unverändert grün. Bedienung: Browser des Leads.

## Sequencing
Eigener Branch von `entwicklung`, unabhängig von den anderen Nachtaufgaben (andere Dateien). Backend, critical, Browser, docs, Abschlusslauf. ath-pz7.20 ändert später dieselben Aktionen und baut darauf auf.

## Acceptance criteria
- [ ] Jede schreibende Plan-, Block-, Live- und Tracker-Aktion prüft Rolle und Mannschaft selbst.
- [ ] Die App-Regel zum Planen gibt für jede Rolle dieselbe Antwort wie `can_plan_team`.
- [ ] Eine Sammelaktion mit einer fremden Kennung ändert nichts.
- [ ] Eine neue Aktion ohne Prüfung macht einen Test rot.
- [ ] Was der eigene Betreuer heute kann, kann er weiter.
