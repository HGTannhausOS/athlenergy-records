# Bericht — ath-r3nh: Vorlage auf im Editor angelegten Tag

Plan: `../implementation_plan/ath-r3nh.md` · Sprint 2 · Freigabe HG 30.12.2026 bis 31.12. 01:00

## Dispatched
- critical: Plan, Runde 1 · dispatch ctx_91159df76b9e · worktree ath-r3nh-tag-datum → concerns, 6 Befunde, alle in den Plan übernommen
- backend: Durchgang 1 · dispatch ctx_1a7c3ce8f9a3 · worktree ath-r3nh-tag-datum → fertig, 882f3f0
- storage: Durchgang 1, 0177 · dispatch ctx_58dbc2945ec9 · worktree ath-r3nh-storage → fertig, 5f30d7b (Zusammenführung 184163f)
- critical: Diff, Runde 1 · dispatch ctx_b97a60b4d9eb · worktree ath-pz7-12-diff-r1 → concerns, 3 Befunde h, alle in der Aufgabe behoben (Durchgänge 2)
- backend: Durchgang 2 · dispatch ctx_3a752d696bb0 · worktree ath-r3nh-tag-datum → fertig
- storage: Durchgang 2 · dispatch ctx_f0a2eb5c7a83 · worktree ath-r3nh-storage → fertig, 902a7c9 (Reihenfolge: vor dem Code und danach noch einmal, vom Lead uebernommen)
- critical: Diff Runde 2 · dispatch ctx_55878a2a4175 · worktree ath-pz7-12-diff-r1 → pass (2 h, beide im docs-Durchgang; Lead: zweiter Lauf von 0177 als erste in Schritt 4)
- device: Runde 1, Port 3127 · dispatch ctx_6a912a30c8cd · worktree ath-r3nh-tag-datum → nicht gelaufen (Plan liess sich nicht anlegen); Lead legt Testplaene an
- device: Runde 2, Port 3127 · dispatch ctx_73fdb01a282d · worktree ath-r3nh-tag-datum → 7 von 8 match; Schritt 3 und Notiz vom Lead geklärt (unten)
- docs: Durchgang 1 · dispatch ctx_12bc8d19918a · worktree ath-r3nh-storage → fertig, a7d4f9d

## Findings routed
- backend: Meldungen beim Laden (h) → ath-60hu; storage: 0102 erneut (h) → ath-qw5x; Demobestand (b) → ath-0irq
- critical Diff 1, F1 (Datum passt nicht zum Platz) → 0177 richtet sie aus, storage 2; F2 (Satz statt Fehlerseite), F3 (Test) und Backend-Befund 6 (Zeichen) → backend 2
- Backend-Befunde 2, 4, 5 (h) → Ledger beim Abschluss
- storage: Demobestand ohne Datum, Sonntagsstart (b) → ath-0irq

## Berichte

## Critical review — ath-r3nh
Reviewing: plan at 63ee8ab, depth standard, round 1
Verdict: concerns

Findings:
  - src/app/admin/blocks/week-actions.ts:185-235 (Blockwoche kopieren) — Problem: Der Rückfall „Tag ohne Datum übernehmen“ öffnet hier einen Datenverlust. Die Sperrprüfung (`lockedDayIds`) bekommt nur Zieltage, die über `date` gefunden wurden. Danach holt `getOrCreatePlanDayByDate` den Zieltag und löscht dessen Übungen ohne zweite Prüfung („Zieltag leeren“). `training_logs.training_exercise_id` hat `on delete cascade` (0001_init.sql:79). Mit dem geplanten Rückfall in der lib-Funktion wird ein alter Tag ohne Datum, an dem der Athlet schon etwas eingetragen hat, übernommen und geleert, und seine Sätze sind weg. Heute scheitert derselbe Fall mit 23505 und es geht nichts verloren. · Trigger: Blockplan; ein Tag ohne Datum in der Zielwoche, im Editor angelegt (zweite Einheit, Wochentag außerhalb der Blocktage, Woche über `addPlanWeek`), mit Einträgen des Athleten; der Trainer kopiert eine Blockwoche auf diese Woche. · Fix: zuerst die Lücke in der Sperrprüfung schließen. Entweder schreibt die lib-Funktion beim Rückfall nur, wenn der Tag frei ist (`dayHasLogs`), sonst bricht sie mit einer Meldung ab, oder die Sperrprüfung der Datums-Wege bezieht die Tage ohne Datum mit ein. Oder der Rückfall entfällt, und Migration 0177 trägt die Daten nach, bevor der Code läuft. Testfall „Blockwoche auf einen Tag ohne Datum mit Einträgen kopieren“: Die Einträge bleiben. · Owner: backend · Class: a — Die Änderung des Plans macht den Fall erreichbar: Ein Trainer kopiert eine Blockwoche und löscht damit erfasste Sätze. · In diff: yes (Plan)

  - src/lib/plans/applyTemplate.ts:70-79, 115 — Problem: Die Umrechnung stimmt nur bei Plänen, die an einem Montag beginnen. `getOrCreatePlanDay` rechnet das Datum wie `dateForDay` (Start + Versatz). `getOrCreatePlanDayByDate` schreibt aber `weekday: weekdayOf(date)` und `week: blockWeekOf(...)`, also nach Kalender. `lib/week.ts:43-47` sagt, dass alte Wochentags-Pläne nicht auf einen Montag gelegt wurden, und 0102 hat ihre Daten mit Start + Versatz nachgetragen. Läuft `getOrCreateDay` künftig über die lib-Funktion, landet bei einem Plan mit Start Mittwoch die Übung aus dem Slot (Woche 1, Mo) in der Zeile (1, Mi). Der Editor zeigt sie dort, der Montag bleibt leer. Ist (1, Mi) schon belegt, kommt 23505. Wird der Rückfall über die abgeleitete Woche und den abgeleiteten Wochentag gesucht, trifft er einen falschen Tag und schreibt ihm ein fremdes Datum. · Trigger: ein Wochentags-Plan mit `start_date`, das kein Montag ist; Notiz, Übung oder Vorlage im Editor. · Fix: Woche und Wochentag für den Insert und für den Rückfall über die Umkehrung von `dateForDay` rechnen (Funktion in `lib/week.ts:78ff`), nicht über `blockWeekOf` und `weekdayOf`; oder `getOrCreatePlanDay` gibt den Slot weiter, den es schon kennt. Testfall mit einem Plan, der am Mittwoch beginnt. Ob es solche Pläne in der echten Datenbank gibt, ist eine Vermutung, ich kann sie nicht prüfen. Diese Abfrage bestätigt oder widerlegt sie: `select count(*) from training_plans where coalesce(mode,'weekday') <> 'unit' and extract(isodow from start_date) <> 1;` · Owner: backend · Class: a — Bei einem solchen Plan reicht ein Trainer, der im Editor eine Übung anlegt, damit sie am falschen Tag steht (heute schon über „Tag-Template laden“). · In diff: yes (Plan)

  - Plan, Context (Liste „Wer Tage anlegt“) — Problem: Die Liste ist unvollständig. Drei weitere Wege legen Tage eines Wochentags-Plans ohne `date` an: `addWeekdayUnit` (admin/plans/actions.ts:867-869, zweite Einheit im Editor), `createPlansFromWeekTemplate` (admin/templates/actions.ts:1909-1921) und `createPlansFromBlockTemplate` (admin/templates/actions.ts:2349-2360). Die beiden Vorlagen-Wege legen jeden Tag eines neuen Plans ohne Datum an. Ein Tag-Template auf einen solchen Plan zu laden, scheitert also genauso, und das Akzeptanzkriterium „Kein Weg legt … ohne Datum an“ bleibt verletzt. Auf der Seite der Datums-Wege fehlt der Sammel-Insert in `admin/blocks/actions.ts:2215-2240` (Vorlage auf Block): Er sucht über das Datum, legt fehlende Tage in einem Rutsch an und scheitert als Ganzes an `training_days_unique_slot`. Den Rückfall nennt der Plan nur für die lib-Funktion und `ensurePlanDays`. · Trigger: Plan aus einer Wochen- oder Block-Vorlage anlegen, dann ein Tag-Template laden; zweite Einheit hinzufügen, dann eine Vorlage mit zwei Einheiten auf Einheit 1 laden. · Fix: die drei Anleger in den Backend-Abschnitt aufnehmen (Datum mitschreiben, Start ist dort schon der Montag); den Sammel-Insert in den Rückfall oder die Migration einbeziehen. Testfälle je Weg. · Owner: backend · Class: a — Ein Trainer legt Pläne aus einer Vorlage an und kann danach kein Tag-Template laden. · In diff: yes (Plan)

  - src/lib/plans/applyTemplate.ts:98-117 — Problem: Einheiten-Pläne können über den Weg mit Datum eines bekommen. Die Regel „Einheiten-Pläne nie mit Datum“ steht im Plan nur bei `getOrCreateDay`. `getOrCreatePlanDay` (lib) prüft `mode` nicht. Der Editor zeigt „Tag-Template laden“ auch auf Einheit I eines Einheiten-Plans (PlanEditor.tsx:226-240 gibt `dayTemplates`, :907 `unitNo === 1`), und `applyTemplateToAthletes` (templates/actions.ts:1524) schreibt in den aktiven Plan, auch wenn das ein Einheiten-Plan ist. Heute ergibt das 23505, wenn der Plan an einem Montag beginnt. Beginnt er an einem anderen Tag (Einheiten-Pläne werden nicht auf den Montag gelegt, plans/actions.ts:76), entsteht eine zweite „Einheit I“ mit Datum. Mit dem geplanten Rückfall bekäme die echte Einheit I ein Datum. · Trigger: Einheiten-Plan, Einheit I, Tag-Template laden. · Fix: In `getOrCreatePlanDay` gleich mit dem Startdatum `mode` lesen (keine zusätzliche Runde); bei `unit` den Tag über Woche, Wochentag und Einheit suchen oder anlegen, ohne Datum und ohne Rückfall. Testfall „Tag-Template auf Einheit I eines Einheiten-Plans, Start Donnerstag“. · Owner: backend · Class: a — Erreichbar heute: Ein Trainer lädt ein Tag-Template auf Einheit I eines Einheiten-Plans. · In diff: yes (Plan)

  - Plan, Storage — Problem: Der Rückfall erreicht die Leser nicht, die Daten nachtragen schon. Gesucht wird nur, wenn eine Aktion einen Tag anfasst. Diese Leser übersehen alte Tage ohne Datum heute: (1) Blockansicht `block_week_cells` und `block_day_fill` (0174:176, 215, `d.date between …`). Der Tag fehlt in der Zelle, seine Übungen fehlen in der Zahl gefüllter Zellen, und `has_logs` fehlt, also wirkt die Zelle nicht gesperrt. (2) Blockwoche kopieren: Quelltage ohne Datum werden ohne Meldung nicht kopiert (week-actions.ts:158-181). (3) `adoptPlansIntoBlock` (blocks/actions.ts:1057): Ein Quelltag ohne Datum zählt als „außerhalb des Blocks“. Die Startseiten des Athleten und das Cockpit rechnen über `dateForDay(start, week, weekday)` (training/page.tsx:312, cockpit.ts:160). Sie übersehen nichts. · Trigger: ein Blockplan mit einem Editor-Tag aus der Zeit vor dem Fix. · Fix: 0177 zur Pflicht machen, nicht vom Backend-Bericht abhängig: Datum wie 0102 nachtragen, mit Zählabfrage und Rückweg. Der Rückfall bleibt nur als Netz für die Zeit, bis HG die Migration eingespielt hat. Dafür muss Befund 1 behoben sein. In 0177 vorher zählen, ob das nachgetragene Datum mit einer vorhandenen Zeile zusammenstößt (`uq_training_days_plan_date_unit`), etwa bei Plänen, die nicht am Montag beginnen. · Owner: storage (Lead entscheidet) · Class: a — Ein Trainer sieht in der Blockansicht einen Tag mit Übungen und Einträgen nicht. · In diff: yes (Plan)

  - Plan, Controls per layer — Problem: Die genannten Kontrollen fangen nur einen Teil. (a) Die Testskripte können `getOrCreateDay` nicht erreichen: Die Funktion ist privat in einer „use server“-Datei. Ob die Aktionen verdrahtet sind und ob die drei weiteren Anleger ein Datum schreiben, prüft kein Skript. Für das Kriterium „kein Weg ohne Datum“ gibt es also keine Kontrolle. (b) Die Attrappe muss beide Indizes nachbilden, mit `coalesce(unit_no,1)`: `training_days_unique_slot` (Plan, Woche, Wochentag, Einheit) und `uq_training_days_plan_date_unit` (Plan, Datum, Einheit, nur mit Datum). Sonst ist der Fall `unit_no` null in der Attrappe grün und im Stack rot. (c) In der Testliste fehlen: Plan mit Start, der kein Montag ist; Tag-Template auf einen Einheiten-Plan; Blockwoche auf einen Tag ohne Datum mit Einträgen; ein Slot mit einem Tag, dessen Datum abweicht (der Rückfall darf ihn nicht nehmen, die Meldung muss lesbar sein, nicht die rohe 23505). (d) Device-Schritt 5 prüft im Blockplan nichts: `ensurePlanDays` legt die Blocktage schon mit Datum an. Der Schritt braucht einen Wochentag außerhalb der Blocktage oder eine zweite Einheit. · Trigger: — · Fix: nach dem Device-Durchgang auf dem lokalen Stack die Zählabfrage aus dem Context laufen lassen, sie muss 0 ergeben (storage). Dazu im Testskript ein Suchlauf, der rot wird, wenn ein `from("training_days").insert(` in `src/app` ohne `date` außerhalb der Wege für Einheiten-Pläne steht; mit einer kaputten Fassung, damit er scheitern kann. Die Fälle aus (c) ergänzen. Schritt 5 wie in (d) genauer fassen. · Owner: Lead (Plan), backend, storage · Class: a — Ohne diese Kontrollen bleiben Befund 3 und 1 im fertigen Code unbemerkt. · In diff: yes (Plan)

Class closed: n/a

Evidence: gelesen an 63ee8ab: admin/plans/actions.ts:50-251, 640-873 (createPlan, addUnit, addUnitWeek, addPlanWeek, getOrCreateDay, findeTag, setDayNote, setDayStartTime, setUnitLabel, setUnitSymbol, addWeekdayUnit), dazu alle `.insert(`-Stellen der Datei; lib/plans/applyTemplate.ts:1-200; lib/blocks/calendar.ts:1-62; lib/week.ts:19-84; admin/blocks/actions.ts:420-669, 1030-1100, 2150-2240; admin/blocks/week-actions.ts:150-290; admin/templates/actions.ts:1213-1549, 1877-1921, 2300-2380; lib/blocks/belegung.ts:584-707; components/plans/PlanEditor.tsx:110-125, 225-250, 890-915; lib/cockpit.ts:140-168; training/page.tsx (grep); Migrationen 0001_init.sql:76-80, 0046:15-24, 0102 ganz, 0174 (grep `date`). Gesucht: `from("training_days")` und `.insert(` in src, `insert into … training_days` in supabase/migrations (keine Treffer in SQL), alle Aufrufer von `getOrCreatePlanDay`, `getOrCreatePlanDayByDate`, `applyTemplateDay` und `loadDayTemplate`. Keine Tests, keine Datenbank, keine App.

Not checked: ob `adoptPlansIntoBlock` und der Sammel-Insert (blocks/actions.ts:2216, `startByPlan` = Blockstart für jeden Plan) bei übernommenen Plänen mit eigenem Start falsche Wochen schreiben (Verdacht, vorbestehend, außerhalb der Liste); `copyWeek` und `kopiereTage` im Einzelnen (laufen über `getOrCreateDay`, Befunde 2 und 4 gelten dort mit); `lib/rollingPlan` über den Insert hinaus; Rechte und RLS (unverändert laut Plan).

Blocked tool calls: none

## Backend report — ath-r3nh (Durchgang 1)

Did:
- **Regel, rein:** `src/lib/plans/planTag.ts` (neu). `waehleTag` arbeitet in dieser Reihenfolge: ein Tag mit diesem Datum und dieser Einheit, dann ein alter Tag ohne Datum am Platz („nachtragen“), dann ein Tag mit anderem Datum am Platz („anderesDatum“, wird nicht genommen), sonst „neu“. Dazu `waehleEinheit` für Einheiten-Pläne (Woche, Wochentag, Einheit; `unit_no` null zählt als 1) und die Sätze `platzBelegtSatz`, `vorStartSatz`, `EINHEITEN_PLAN_OHNE_DATUM`. `src/lib/week.ts`: `platzAmDatum(start, iso)`, die Umkehrung von `dateForDay`. `slotAmDatum` in plans/actions ruft sie jetzt, statt selbst zu rechnen.
- **Lader:** `src/lib/plans/applyTemplate.ts`.
  - `holePlanTag` (Platz), `holePlanTagAmDatum` (Datum) und `holePlanTagAus` (mit vorgeladenen Zeilen) lesen `mode` in derselben Runde wie den Start. Ein Einheiten-Plan bekommt nie ein Datum; der Datumsweg lehnt ihn mit Satz ab.
  - Ein alter Tag bekommt sein Datum nachgetragen (`fuehreAus`). Ein Platz mit anderem Datum ergibt einen lesbaren Satz statt 23505.
  - `alteTageAmPlatz` und `datenNachtragen` decken die Sammelwege ab, `zieltagSperre` die späte Sperrprüfung.
  - Lesefehler werfen bzw. gehen über `s.lies`. `getOrCreatePlanDay(ByDate)` sind jetzt Hüllen.
- **Plan 1 (die vier Anleger):**
  - `getOrCreateDay` (plans/actions) ist eine Hülle um `getOrCreatePlanDay`; das eigene Insert ohne Datum ist weg.
  - `addWeekdayUnit` liest den Plan in derselben Runde und setzt `date` (bei `unit`: null).
  - `createPlansFromWeekTemplate` und `createPlansFromBlockTemplate` setzen `date: dateForDay(start, w, wd)`.
- **Plan 2:** Einheiten-Pläne über `waehleEinheit`, ohne zusätzliche Runde.
- **Plan 3:** Den Rückfall auf den alten Tag gibt es in jedem Tag-Finder, in `ensurePlanDays` und im Sammel-Insert von `zieleSchreibenSchritte`. Beide gehen jetzt über `alteTageAmPlatz`: Sie tragen alte Tage nach und lehnen einen Platz mit fremdem Datum vor dem ersten Schreiben ab.
- **Plan 4 (zuerst):** Jeder Weg, der einen Zieltag leert, prüft die Sperre genau dieser Zeile, bevor er leert:
  - `kopiereTage`, `applyDayTemplateForRoster` und `copyBlockWeek` nehmen die Zeilen am Zieldatum (bzw. die alten Tage) in die erste Sperrprüfung. Danach prüft `zieltagSperre` den tatsächlich gefundenen Tag noch einmal, wenn er nicht schon frei gelesen war.
  - `insertWarmupIntoPlanDay` prüft den gefundenen Tag, wenn er nicht unter den geprüften ist.
  - Bei `zieleSchreibenSchritte` kommen die alten Tage vor der Sperrprüfung in `existingDays`.
  - `applyTemplateToDayId` hat `dayHasLogs(destId)` schon vorher geprüft (unverändert).
- **Plan 5:** Ein Lesefehler bricht ab. Betroffen sind `holePlanTag*`, `alteTageAmPlatz` und `addWeekdayUnit` (neu: „Nicht gespeichert. Trainingstag lesen fehlgeschlagen: …“).
- **Plan 6 und die Kontrollen:** `scripts/test-tag-datum.mjs` (neu, 55 Prüfungen):
  - Teil A, die Regel: Umkehrung über 60 Starts × 70 Plätze = 4 200, über Monatsrand und Sommerzeit, dazu jeder Zweig von `waehleTag`/`waehleEinheit`.
  - Teil B, die Wege gegen eine Attrappe: Sie bildet `training_days_unique_slot` und `uq_training_days_plan_date_unit` nach (je `coalesce(unit_no,1)`, der Datumsindex nur bei `date` nicht null) und die Prüfregeln `week >= 1` und `weekday 1–7`. Fälle 1–13 aus dem Plan: Editor-Tag, dann Vorlage; Tag ohne Datum; zweite Einheit; `unit_no` null; Start am Mittwoch; Einheiten-Plan mit Start Donnerstag; Blockwoche auf alten Tag mit und ohne Eintrag; Platz mit anderem Datum; Pläne aus Wochen- und Blockvorlage; Blockvorlage (Sammel-Insert) auf alten Tag mit und ohne Eintrag und mit fremdem Datum; Wochentag im Block hinzufügen über einen alten Tag; Zieltag, den nur das Datum findet (copyDay, Kadervorlage, Vorlage laden); Lesefehler.
  - Teil C, der Suchlauf über den Syntaxbaum: Er wird rot bei jedem `.from("training_days").insert(…)` ohne `date` außerhalb von `createPlan`, `addUnit`, `addUnitWeek` (plans/actions) und `ensureRollingWeeks` (rollingPlan). Eine zweite Prüfung zeigt, dass genau diese vier ohne Datum einfügen; die Liste kann also nicht veralten. Selbsttest mit fünf Insert-Formen heil und kaputt (Literal, Kurzform, Variable, Parameter-Typ, `push`; `date` nur im Kommentar zählt nicht).
- Angepasst, nicht von mir angelegt:
  - `scripts/test-zeichen-kopierwege.mjs`: Fundliste. `getOrCreateDay` und `getOrCreatePlanDayByDate` schreiben nicht mehr selbst; neue Schreibstellen sind `fuehreAus` und `datenNachtragen`. Die Erwartungen bleiben unverändert.
  - `scripts/test-belegung.mjs`:
    - Die F9-Attrappe liefert jetzt Zeilen als Liste und `mode`; die Erwartungen bleiben.
    - Ladezeit `copyDay` geht von 8 Abfragen/5 Runden auf 8/4, `copyWeek` von 9/6 auf 8/4. Grund: eine Abfrage mehr für die Plan-Köpfe, je Ziel eine Abfrage und eine Runde weniger.

Why:
- Die Tagesauswahl hat jetzt eine Antwort (`planTag` + `holePlanTag*`), statt dass vier Anleger und zwei Finder je ihre eigene haben. Der gemeldete 23505 kam von einem Finder über das Datum neben einem Anleger ohne Datum.
- Der Platz bleibt der angetippte. Das Datum kommt aus `dateForDay`/`platzAmDatum`, nicht aus dem Kalender (Fall 5: Start Mittwoch, Platz (1, 1) bekommt das Startdatum; ein Donnerstag über das Datum wird Platz (1, 2), nicht (1, 4)).
- Plan 4 zuerst: Der Datums-Rückfall findet Tage, die die Sperrprüfung vorher nicht sah. Ohne die zweite Prüfung würde ein alter Tag mit Sätzen geleert, und die Sätze gingen per Kaskade mit.
- **Reihenfolge zu 0177:** Der Code läuft vor und nach 0177. Vorher greift der Rückfall „nachtragen“, nachher findet das Datum den Tag direkt. Die Fälle 2, 3, 4, 7, 10 und 11 stellen den Stand vor 0177 nach, alle anderen den Stand nachher.

Bewusste Verhaltensänderungen (für HG, nichts Sichtbares außer Sätzen):
1. Ein Datum vor dem Planstart wird abgelehnt: „Nicht gespeichert: Der <Datum> liegt vor dem Start des Plans (<Start>).“ Vorher wurde die Woche auf 1 geklemmt, und der Tag landete auf einem falschen Platz.
2. Ein Weg mit Datum auf einem Einheiten-Plan wird abgelehnt: „Nicht gespeichert: Ein Einheiten-Plan hat keine Kalendertage. Bitte die Einheit im Plan-Editor wählen.“
3. Ein Platz, an dem ein Tag mit anderem Datum steht, ergibt den Satz „Nicht gespeichert: In Woche W, Mo steht schon ein Tag vom …, erwartet war der …. Der Tag wird nicht überschrieben; bitte die Seite neu laden und, wenn es bleibt, melden.“ Das gilt für Einzel-, Sammel- und ensure-Wege. Vorher kam eine 23505, bei Sammel-Inserts für das ganze Insert.
4. `addWeekdayUnit` bricht bei einem Lesefehler ab, statt „kein Tag“ anzunehmen.

Evidence:
- `node scripts/check.mjs tag-datum`: GRUEN – tsc und 1 Testskripte (24.4 s). Direkt: „OK – 55 Pruefungen gruen“.
- `node scripts/check.mjs kopierwege`: GRUEN (27.6 s). Vorher ROT, 10 von 77 (veraltete Fundliste).
- `node scripts/check.mjs belegung`: GRUEN (16.6 s). Vorher ROT (F9-Attrappe, Ladezeit).
- Vor dem Test-Neubau auf diesem Stand GRUEN: `plan-zugang` (2 Skripte), `week`, `schreibpruefung`, `actionguard`, `e1rm`, `beginn` (2), `einheit-datum`, `active-plan`, `konto-der-seite`.
- `npx tsc --noEmit`: keine Ausgabe.
- **Mutationen.** Jede einzeln eingebaut, gelaufen und zurückgesetzt; danach `grep` auf Reste (leer) und alles wieder grün:
  - M1, `holePlanTagAus` legt mit `date: null` an → rot: Fall 1 (×2), 2, 3 (alte Einheit 2), 4, 5 (Platz/Datum).
  - M2, `waehleTag`: ein alter Tag ohne Datum gilt als „neu“ → rot: Regel (×2), Fälle 2, 3, 4, 7 (×2), 10, 11. Vor der Korrektur brach das Skript bei Fall 7 mit einem Wurf ab; Fall 7 liest den Wurf jetzt als Antwort.
  - M3, Datumsweg nimmt den Kalender-Wochentag → rot: Fall 5 „Platz (1, 2), nicht der Kalender (1, 4)“.
  - M4, `mode === "unit"` übersehen → rot: Fall 6 (×2).
  - M5, Tag mit anderem Datum wird genommen → rot: Regel, Fall 8, Fall 10 (fremdes Datum).
  - M6, Wochenvorlage ohne `date` → rot: Fall 9 und Suchlauf (×2). Mit der ersten Fassung des Suchlaufs blieb er grün, weil der Typ der Variablen `date` trug. Korrigiert: Bei Variablen zählen nur Wert und `push`, beim Parameter der Typ. Dazu Selbsttest-Form e.
  - M7, Blockvorlage ohne `date` → rot: Fall 9 (Blockplan) und Suchlauf (×2).
  - M8, `addWeekdayUnit` ohne `date` → rot: Fall 3 „zweite Einheit: mit Datum“ und Suchlauf (×2).
  - M9, `zieltagSperre` immer null → rot: Fall 12 (Kadervorlage). copyDay blieb grün, weil schon die erste Sperrprüfung den Tag am Zieldatum sieht.
  - M10, in `kopiereTage` fehlen die Zeilen am Zieldatum in `zielTage` → grün (die späte Sperre springt ein). M10 + M9 zusammen → rot: Fall 12 copyDay und Kadervorlage. Jede der beiden Schichten schützt copyDay also allein.
  - M13, in `copyBlockWeek` fehlen die alten Tage in `zielTage` → grün (späte Sperre). Mit M9 zusammen → rot: Fall 7 mit Eintrag (×2) und Fall 12 (Kadervorlage).
  - M11, `gelesen` macht aus einem Fehler eine leere Liste → rot: Fall 13 (×2).
  - M12, `addWeekdayUnit` überliest den Lesefehler → rot: Fall 13 „zweite Einheit, Lesefehler“.
  - M14, Sammel-Insert: alter Tag fehlt in `existingDays` → rot: Fall 10 „MIT Eintrag: Satz bleibt“.
  - M15, `ensurePlanDays` ohne Rückfall → rot: Fall 11, mit „setBlockWeekdays 23505“ aus der Attrappe. Die Index-Nachbildung kann also scheitern.
- Aufrufer (`grep`, vollständig):
  - `getOrCreateDay`: plans/actions:711, 746, 768, 980 (Notiz, Zeichen, Übung; leeren nichts).
  - `getOrCreatePlanDay`: applyTemplate:403 (`applyTemplateDay` → `applyTemplateToDayId` prüft `dayHasLogs(destId)` vor dem Leeren).
  - `getOrCreatePlanDayByDate`: applyTemplate:416 (gleich) und blocks/actions:1079 (`adoptPlansIntoBlock`, schreibt nur in Tage ohne Übungen).
  - `holePlanTag`: templates:1689 (Warm-up, Sperre geprüft) und plans/actions:1994.
  - `holePlanTagAus`: plans/actions:1663, 1993.
  - `holePlanTagAmDatum`: week-actions:255.
  - `alteTageAmPlatz`: blocks/actions:551, 2164 und week-actions:207.
  - `zieltagSperre`: plans/actions:1666, 2001 und week-actions:256.
- Ungenutzte Importe in den 7 geänderten Dateien: keine (Node-Suchlauf). `npx next lint` lief nicht: Es fragt interaktiv nach einer Einrichtung, abgebrochen, nichts angelegt (`git status` unverändert).
- Nicht gelaufen: der volle `check.mjs`-Lauf, `next build`, die Datenbank und die App (laut Auftrag).

Zeilen für ARCHITEKTUR.md (docs-Durchgang):
- `| Welcher Trainingstag gehört zu Platz oder Datum eines Plans (alter Tag ohne Datum, anderes Datum, Einheiten-Plan)? | lib/plans/planTag (waehleTag, waehleEinheit; Regel) + lib/plans/applyTemplate (holePlanTag, holePlanTagAmDatum, holePlanTagAus, alteTageAmPlatz; Lader). Jeder Weg, der einen Tag anlegt oder sucht, geht hier durch (ath-r3nh). |`
- `| Welcher Platz (Woche, Wochentag) gehört zu einem Datum im Plan? | lib/week.platzAmDatum (Umkehrung von dateForDay; null vor dem Start) |`
- `| Darf ein Zieltag, den erst der Datums-Rückfall fand, geleert werden? | lib/plans/applyTemplate.zieltagSperre (dayHasLogs auf genau diese Zeile) |`

Findings (nicht im Code behoben):
1. **Klasse h:** Alte Tage mit Datum an einem fremden Platz werden über das Datum genommen. Gemeint sind Tage, die „Tag-Template laden“ früher auf Plänen ohne Montagsstart mit Kalender-Woche und -Wochentag anlegte. Der Editor zeigt einen solchen Tag am alten Platz. Grund für h: Ob es solche Zeilen gibt, ist eine Vermutung, die ich nicht prüfen kann. Diese Abfrage bestätigt oder widerlegt sie:
   `select count(*) from training_days d join training_plans p on p.id = d.plan_id where coalesce(p.mode,'weekday') <> 'unit' and d.date is not null and d.date <> p.start_date + ((d.week - 1) * 7 + (d.weekday - 1));`
   Ist sie > 0, wird es Klasse a (falscher Platz sichtbar). Size: M. Files: src/lib/plans/applyTemplate.ts, supabase/migrations (storage).
2. **Klasse h:** `findeTag`, `clearDay` und `createDayTemplateFromPlanDay` (plans/actions) suchen weiter nur über den Platz. Der Kommentar „wie getOrCreateDay ihn findet“ an `findeTag` stimmt nicht mehr genau. Sie legen nichts an, also kein 23505. Size: S. Files: src/app/admin/plans/actions.ts.
3. **Klasse h:** `copyBlockWeek` ist nicht über `guarded`/`schreibAktion` gekapselt. Ein geworfener lesbarer Satz (anderes Datum, Lesefehler) erreicht die Oberfläche als Next-Standardfehler (vorbestehend; der Test liest den Wurf deshalb als Antwort). Size: S. Files: src/app/admin/blocks/week-actions.ts.
4. **Klasse h:** `createPlansFromBlockTemplate` überliest Lesefehler (vorbestehend). Size: S. Files: src/app/admin/templates/actions.ts.
5. **Klasse h:** Die Blockwege nehmen Planstart = Blockstart an (`startByPlan ?? blockStart`, `block.start_date` in copyBlockWeek). Das gilt heute, weil Blockpläne am Blockstart beginnen. Size: S. Files: src/app/admin/blocks/actions.ts, week-actions.ts.
6. **Klasse h:** `applyDayTemplateForRoster` setzt `unit_symbol` der Platz-Zeilen auf null, bevor die späte Sperre einen Athleten überspringt. Den Fall „spät gesperrt“ gibt es erst mit dem Datums-Rückfall; Einträge gehen nicht verloren, nur das Zeichen. Size: S. Files: src/app/admin/plans/actions.ts.

Questions raised: keine. Datenschutz: Die Testdaten sind synthetisch und enthalten keine Gesundheitswerte.
Blockers: keine.
Blocked tool calls: keine. Hinweis: `npx next lint` startete eine interaktive Einrichtungsabfrage, die ohne Eingabe mit Exitcode 1 endete. Das war keine Sperre; nichts angelegt.
Leftovers: keine. Eine selbst angelegte Notizdatei im Scratchpad ist wieder gelöscht. Neu im Worktree und behalten: `src/lib/plans/planTag.ts`, `scripts/test-tag-datum.mjs`.

## Storage report — ath-r3nh (Durchgang 1: Migration 0177)

Did:
- `supabase/migrations/0177_tage_mit_datum.sql` (neu, 255 Zeilen). Traegt bei Tagen eines Wochentags-Plans (`coalesce(p.mode,'weekday') <> 'unit'`) ohne `date` das Datum `(p.start_date + ((d.week - 1) * 7 + (d.weekday - 1)))::date` nach, Ausdruck Zeichen fuer Zeichen aus dem Backfill von 0102 (0102:32-36). Die TS-Regel steht woertlich im Kopf (`src/lib/week.ts:66-76`, `dateForDay`: `offset = (week - 1) * 7 + (weekday - 1)`, `d.setDate(d.getDate() + offset)`). Ablauf in einer Transaktion: Vorpruefung (Tabellen, Spalte `date` als `date`, Index `uq_training_days_plan_date_unit`, sonst Abbruch ohne Aenderung) → `lock table training_days in share row exclusive mode` (lock_timeout 5 s) → Kandidaten in eine Hilfstabelle (`tage_0177`, on commit drop) mit `belegt_von` (Kennung eines vorhandenen Tags mit demselben Plan, Datum, `coalesce(unit_no,1)`) und `stoesst_im_lauf` (zwei Kandidaten mit demselben Schluessel) → ein `update … where date is null and belegt_von is null and not stoesst_im_lauf` → Meldung je stehen gebliebener Zeile (hoechstens 50, nur Kennungen, Woche, Wochentag, Einheit, Datum) → drei Selbstpruefungen (unten) → Schlussmeldung. Nichts wird geloescht oder zusammengelegt; ein Zusammenstoss bricht nicht ab.
- `supabase/rueckweg/0177_rueckweg.sql` (neu). **Er kann nachgetragene Daten nicht von anderen unterscheiden** und setzt darum nichts zurueck; die Datei ist eine reine Leseabfrage (Stand: Datum wie Start + Platz / Datum anders / ohne Datum). Begruendung und Folgen im Kopf der Datei und unten unter Why.
- `scripts/test-migrations.mjs`: keine Aenderung noetig (0177 legt keine Funktion an, gibt kein Recht, keine Uhr).
- Lokaler Stack: 0177 eingespielt und in `supabase_migrations.schema_migrations` (0177 `tage_mit_datum`), ueber eine Kopie von `supabase/` plus 0175/0176 im Scratch-Ordner (die CLI verweigert im Worktree, unten). Probe-Plaene entfernt. **Folge fuer den geteilten Stack:** Die 1 476 Demo-Tage (alle ohne Datum, siehe Befund 1) tragen jetzt ihr Datum.

Why:
- Die Regel ist die von 0102 und `dateForDay`, also die, mit der Startseite und Cockpit diese Zeilen heute schon datieren: Das angezeigte Datum aendert sich fuer keinen Tag. Plaene ohne Montagsstart bekommen Start + Versatz, nicht den Kalender-Wochentag (Plan-Befund 2 von critical).
- Zusammenstoss: Die Partition fuer `stoesst_im_lauf` kann bei stehendem `training_days_unique_slot` (0046) nicht anschlagen (Woche/Wochentag bestimmen das Datum eindeutig); die Datei verlaesst sich nicht darauf und laesst dann alle beteiligten Zeilen stehen (Probe T2 mit entferntem Index).
- Sperre: Ohne sie koennte die App zwischen Auswahl und Update einen Tag mit demselben Datum anlegen, und das Update braeche mit 23505 ab — genau der Abbruch, den die Vorgabe ausschliesst. Schreiben wartet die Dauer des Laufs (lokal 1 481 Zeilen, nicht gemessen; ungeprueft fuer die echte Groesse).
- Rueckweg: Nach 0177 traegt eine nachgetragene Zeile dasselbe Datum wie jede Zeile aus dem 0102-Backfill und jede, die die App ueber einen Datums-Weg angelegt hat (Montagsstart). Ein „`date = null`, wo `date = Start + Platz`“ loeschte auch diese; die Tage verschwaenden aus Blockansicht und Datums-Suche, die App legte daneben neue an oder scheiterte mit 23505. **Daraus folgt: 0177 ist fuer die Daten ein Weg ohne Rueckkehr.** Unschaedlich fuer den alten Code (gelesen, nicht im Lauf geprueft): `findeTag` (`admin/plans/actions.ts:674-696`) sucht weiter ueber Woche/Wochentag/Einheit, `getOrCreatePlanDayByDate` (`lib/plans/applyTemplate.ts:49-68`) ueber das Datum und findet den Tag jetzt, statt 23505 zu werfen. Ein Code-Rueckweg (2.7) braucht also keinen Datenrueckweg. Ein genauer Rueckweg ginge nur, wenn 0177 die Kennungen vorher festhielte (neue Tabelle mit Zeilenschutz und Rechten); nicht gebaut, siehe Questions raised.
- Reihenfolge zum Code: beide gehen (unten). 0177 vor dem Code hat einen Nebeneffekt zum Guten: Die Sperrpruefung von „Blockwoche kopieren“ (`lockedDayIds`, nur Tage mit Datum, critical Befund 1) sieht die nachgetragenen Tage dann auch im alten Code.

Interface:
- Keine neue Tabelle, Spalte, Funktion, Regel oder Rechte. Datenzustand nach 0177: Jede Zeile `public.training_days` eines Plans mit `mode <> 'unit'` hat `date = start_date + (week-1)*7 + (weekday-1)`, ausser den gemeldeten Zusammenstoessen (bleiben `date is null`). Einheiten-Plaene: `date` bleibt null.
- Fuer backend: Der Rueckfall „Tag am selben Platz mit `date` null“ bleibt fuer die Zeit bis zum Einspielen noetig und danach fuer die Zusammenstoss-Zeilen (dort steht am Platz `date` null, am Datum ein anderer Tag). Die Umkehrung von `dateForDay` ist die einzige Uebersetzung, die zu 0177 passt.

Evidence (lokaler Stack, 30.12.2026; Dateien im Scratch-Ordner):
- Erwartung unabhaengig von SQL gerechnet: `erwartung.mjs` (dateForDay und dateKey woertlich abgeschrieben, `TZ=Europe/Berlin`): M Mi E1 2027-01-06, M Mi E2 2027-01-06, M Do leer 2027-01-07, W Platz 1/1 2027-01-06, W Platz 1/3 waere 2027-01-08; Sommerzeit-Kontrolle (Start 2027-03-21, Woche 2, Wochentag 1) 2027-03-28.
- Probe-Plaene (`probe-anlegen.sql`, Demo-Athlet): M Montag 2027-01-04 (Platz 1/3 Einheit 1, Platz 1/3 Einheit 2, Platz 1/4 `unit_no` null, Platz 2/1 schon mit Datum 2027-01-11); W Mittwoch 2027-01-06 (Platz 1/1 ohne Datum; Platz 1/3 ohne Datum, stoesst an einen Tag 1/5 mit Datum 2027-01-08, wie ihn der Datums-Weg mit Kalender-Wochentag schreibt); U Einheiten-Plan Donnerstag 2027-01-07 (Einheit 1 und 2 ohne Datum).
- Zaehlabfrage 0177-A (woertlich aus dem Migrationskopf extrahiert, `zaehlabfrage-0177-A.sql`) **vorher**: ohne_datum 1481, wird_nachgetragen 1480, bleibt_stoesst_an_vorhandenen 1, bleibt_stoesst_im_lauf 0, davon_in_plaenen_ohne_montagsstart 1478, plaene_betroffen 84, wochentagsplaene_ohne_montagsstart 83, einheitenplan_tage_bleiben_ohne_datum 2, einheitenplan_tage_mit_datum 0. Nachgerechnet: 1 476 Demo + 5 Probe = 1 481; 1 476 + 4 = 1 480; 1 476 + 2 (W) = 1 478; 82 + 2 = 84 Plaene; 82 + W = 83.
- Erster Lauf: `supabase migration up --workdir <scratch>/stack` → „Applying migration 0177_tage_mit_datum.sql … Migrations applied“. Stand danach (`probe-stand.sql`): M 1/3/1 2027-01-06, M 1/3/2 2027-01-06, M 1/4/leer 2027-01-07, M 2/1/1 2027-01-11 (unveraendert), W 1/1/1 2027-01-06, W 1/3/1 **leer** (Zusammenstoss), W 1/5/1 2027-01-08 (unveraendert), U beide leer — jedes Datum gleich der Node-Rechnung. Zaehlabfrage danach: ohne_datum 1, wird_nachgetragen 0, bleibt_stoesst_an_vorhandenen 1, Einheiten-Spalten 2 / 0 wie vorher.
- Meldungen eines ersten Laufs (zurueckgerollt nachgestellt, T1: M a01–a03 und W b01 wieder ohne Datum): „0177: bleibt ohne Datum: Tag 0177d000-…-b02 (Plan 0177a000-…-0b, Woche 1, Wochentag 3, Einheit 1) – 2027-01-08 hat schon Tag 0177d000-…-b03“, Schluss „0177: 5 Tage ohne Datum in Wochentags-Plaenen; 4 nachgetragen (davon 1 in Plaenen ohne Montagsstart); 1 bleiben ohne Datum, weil das Datum im Plan schon belegt ist; 0 bleiben, weil zwei Zeilen dieses Laufs dasselbe Datum bekaemen; Einheiten-Plaene unberuehrt; Selbstpruefung ohne Abweichung.“
- Zweiter Lauf (psql, ganze Datei): dieselbe Zeile fuer b02, Schluss „1 Tage ohne Datum …; 0 nachgetragen …; 1 bleiben …“, COMMIT, nichts geaendert.
- T2 Zusammenstoss im Lauf (zurueckgerollt, `training_days_unique_slot` nur in der Transaktion entfernt, zwei Zeilen M 2/3/1 ohne Datum): beide gemeldet „2027-01-13 bekaeme noch eine Zeile dieses Laufs“, Schluss „3 Tage …; 0 nachgetragen; 1 … belegt; 2 bleiben, weil zwei Zeilen dieses Laufs …; Selbstpruefung ohne Abweichung“, beide ohne Datum. Index danach wieder da (Katalog gelesen).
- Mutanten (je eine Zeile geaendert, `diff` gelesen; zurueckgerollt), jede rot an der gemeinten Stelle:
  - T3 ohne `and t.belegt_von is null` → `ERROR: duplicate key value violates unique constraint "uq_training_days_plan_date_unit"`, Key (…0b, 2027-01-08, 1). Belegt: Ohne den Ausschluss bricht die Migration ab.
  - T4 `set date = t.neues_datum + 1` → Selbstpruefung 2: „0177 abgebrochen: 1 nachgetragen, davon 1 mit anderem Datum als Start + Platz; erwartet 1.“
  - T5 ohne Filter auf Einheiten-Plaene → Selbstpruefung 3: „Tage mit Datum in Einheiten-Plaenen vorher 0, nachher 2.“
  - T6 laesst Plaene ohne Montagsstart still aus → Selbstpruefung 1: „2 Tage ohne Datum uebrig, erwartet 1 (die gemeldeten).“
  - Grenze: Selbstpruefung 2 rechnet mit derselben Formel wie das Update; dass die Formel stimmt, belegt nicht sie, sondern der Vergleich mit `dateForDay` in Node oben.
- Rueckweg-Datei gelaufen: datum_wie_start_und_platz 1481, datum_anders 1 (W b03), ohne_datum 1 (W b02); aendert nichts.
- Aufgeraeumt: `delete from training_plans where id in (…3 Probe-Plaene…) and title like 'ath-r3nh Probe %'` → DELETE 3, Probe-Tage uebrig 0. Zaehlabfrage danach: alles 0, wochentagsplaene_ohne_montagsstart 82. Hilfsdateien im Container (`/tmp/r3nh-0177`) entfernt.
- `node scripts/check.mjs migrations` → Typen ok; test-migrations 1 von 544 rot: „0177_tage_mit_datum.sql steht weder in der Marke „auf main“ noch in der Übersicht“ (erwartet; der Fahrplan gehoert dem docs-Durchgang). Mit einer Kopie des Fahrplans, in der die Zeile und der Haken unten stehen: `FAHRPLAN=<scratch>/fahrplan-kopie.md node scripts/test-migrations.mjs` → „OK – 544 Pruefungen gruen (175 Migrationen)“.
- Nicht gelaufen: `next build`, `angriffe.mjs`, `datenschutz/pruefe.mjs` (keine Rechte- oder Regelaenderung), ein Lauf von null an (`db reset` ist verboten, der Stack ist geteilt), die Laufzeit auf echter Groesse, der neue Code von backend gegen 0177.

### Fuer `docs/grosses-update.md` (docs-Durchgang, einfuegefertig)

Reihenfolge zum Code: **frei, beide gehen.** Empfohlen: **nach** dem Code von ath-r3nh, in Schritt 4 nach 0174. Laeuft 0177 vor dem Code, legt der alte Code weiter Tage ohne Datum an: dann nach dem Code 0177 **noch einmal** (Zaehlabfrage danach `wird_nachgetragen` 0). Ein Ausloeser, eine Funktion oder ein Recht haengt nicht daran; 0155 muss danach nicht laufen.

1) Abschnitt 2, Einleitung: „35 Migrationen“ → „36“, die Zaehlung „0133–0174“ → „0133–0174 und 0177“ (0175 und 0176 kommen aus anderen Zweigen dazu; die Zahl stimmt erst, wenn deren Zeilen auch stehen — vor dem Einfuegen gegen die Dateien im Ordner zaehlen). Absatz am Ende der Probenliste:

```
**0177 kam danach dazu** (ath-r3nh), ebenfalls nicht im Ablauf geprobt: lokal
auf dem Stand nach 0176 eingespielt (Demobestand: 1 476 Tage ohne Datum, alle
nachgetragen), mit drei Wegwerf-Plänen (Start Montag, Start Mittwoch mit einem
Zusammenstoß, Einheiten-Plan); jedes nachgetragene Datum gleich `dateForDay`;
zweiter Lauf ohne Änderung; zurückgerollt geprobt: Zusammenstoß zweier Zeilen
desselben Laufs (ohne `training_days_unique_slot`) und vier verstümmelte
Fassungen (jede bricht an der gemeinten Stelle ab) (Abschnitt „0177“).
```

2) Uebersicht 2.1, Zeile direkt nach der Zeile 0174 (an der Kopie geprueft):

```
| 0177 | Jeder Tag eines Wochentags-Plans trägt sein Datum: Tage ohne `date` (seit 0102 von Editor, zweiter Einheit und Plänen aus Wochen- und Block-Vorlagen angelegt) bekommen `start_date + (week − 1) · 7 + (weekday − 1)`, wie 0102 und `dateForDay`; Einheiten-Pläne nicht. Stößt das Datum mit einem vorhandenen Tag zusammen (`uq_training_days_plan_date_unit`), bleibt die Zeile ohne Datum und wird mit Kennung gemeldet; nichts wird gelöscht oder zusammengelegt | **zum Code frei** (ath-r3nh), empfohlen **nach** dem Code in Schritt 4 nach 0174; lief sie vor dem Code, nach dem Code **noch einmal** (der alte Code legt weiter Tage ohne Datum an) | 0102 (auf `main`; bricht ohne Spalte oder Index ohne Änderung ab) | **ja**: `date` wird nachgetragen (Zählabfrage 0177-A: `wird_nachgetragen`) | keiner, der Daten zurücksetzt: `0177_rueckweg.sql` zeigt nur den Stand (Abschnitt „0177“); nachgetragene Daten sind von anderen nicht zu unterscheiden |
```

3) Abschnitt 2.5, Ueberschrift und „Reihenfolge:“ um 0177 nach 0174 ergaenzen; Haken direkt nach dem Haken 0174 (an der Kopie geprueft):

```
- [ ] 0177 nach Abschnitt „0177“ unten, Schritte 0177-A bis 0177-C:
      `supabase/migrations/0177_tage_mit_datum.sql`. Zum Code frei; hier
      nach dem Code von ath-r3nh (Schritt 3), damit danach kein Tag ohne
      Datum mehr entsteht. Nicht zwischen 0157, 0163 und 0174.
```

4) Abschnitt 2.6: 0177 in die Liste „brauchen keinen bestimmten Code“ (mit „0177: setzt nichts zurück“), und Zeile der Rueckweg-Tabelle (nach 0174):

```
| 0177 | – (Abschnitt „0177“); keine Datei, die etwas zurücksetzt | nichts: Die nachgetragenen Daten bleiben. Sie sind von den Daten aus 0102 und aus der App nicht zu unterscheiden; ein Zurücksetzen „`date` leer, wo `date` = Start + Platz“ nähme auch diese und ließe die Tage aus Blockansicht und Datums-Suche verschwinden. Der alte Code kommt mit den Daten zurecht (sucht Editor-Tage über Woche/Wochentag/Einheit, Datums-Tage über das Datum). `supabase/rueckweg/0177_rueckweg.sql` ist nur eine Leseabfrage des Stands |
```

5) Neuer Abschnitt nach „## 0174 …“:

````
## 0177 – Jeder Tag eines Wochentags-Plans trägt sein Datum (ath-r3nh)

Was sich ändert: Tage eines Wochentags-Plans ohne Datum (`training_days.date`
leer) bekommen das Datum, das 0102 ihnen gegeben hätte: Start + (Woche − 1) · 7
+ (Wochentag − 1) Tage, auch bei Plänen, die nicht am Montag beginnen (wie
`dateForDay`, also wie Startseite und Cockpit sie heute schon datieren).
Einheiten-Pläne bleiben ohne Datum. Gibt es das Datum im Plan für dieselbe
Einheit schon, bleibt die Zeile ohne Datum, die Migration meldet sie mit
Kennung und zählt sie; nichts wird gelöscht oder zusammengelegt, die Migration
bricht deswegen nicht ab. Während des Laufs wartet Schreiben auf
`training_days` (Sperre, höchstens 5 s Warten auf sie, sonst Abbruch ohne
Änderung: einfach noch einmal). Keine Rechte, keine Funktion, keine Regel.

Reihenfolge: **zum Code frei.** Hier nach dem Code von ath-r3nh in Schritt 4
(nach 0174). Lief 0177 schon vor dem Code: nach dem Code noch einmal, der alte
Code legt bis dahin weiter Tage ohne Datum an. Darf beliebig oft laufen.
Setzt 0102 voraus (auf `main`). Rückweg: keiner, der Daten zurücksetzt
(`supabase/rueckweg/0177_rueckweg.sql` zeigt nur den Stand; Begründung dort
und in 2.6).

### Schritt 0177-A – Zählabfrage vor dem Einspielen (HG, ändert nichts)

Dieselbe Abfrage steht im Kopf der Migration.

<!-- abfrage: 0177 -->
```sql
with kandidat as (
  select d.id, d.plan_id, coalesce(d.unit_no, 1) as einheit,
         (p.start_date + ((d.week - 1) * 7 + (d.weekday - 1)))::date as neues_datum,
         extract(isodow from p.start_date) <> 1 as kein_montagsstart
    from public.training_days d
    join public.training_plans p on p.id = d.plan_id
   where d.date is null
     and coalesce(p.mode, 'weekday') <> 'unit'
), markiert as (
  select k.*,
         exists (select 1 from public.training_days o
                  where o.plan_id = k.plan_id and o.date = k.neues_datum
                    and coalesce(o.unit_no, 1) = k.einheit) as stoesst_an_vorhandenen,
         count(*) over (partition by k.plan_id, k.neues_datum, k.einheit) > 1 as stoesst_im_lauf
    from kandidat k
)
select
  count(*)                                                                    as ohne_datum,
  count(*) filter (where not stoesst_an_vorhandenen and not stoesst_im_lauf) as wird_nachgetragen,
  count(*) filter (where stoesst_an_vorhandenen)                             as bleibt_stoesst_an_vorhandenen,
  count(*) filter (where stoesst_im_lauf)                                    as bleibt_stoesst_im_lauf,
  count(*) filter (where kein_montagsstart)                                  as davon_in_plaenen_ohne_montagsstart,
  count(distinct plan_id)                                                    as plaene_betroffen,
  (select count(*) from public.training_plans
    where coalesce(mode, 'weekday') <> 'unit'
      and extract(isodow from start_date) <> 1)                              as wochentagsplaene_ohne_montagsstart,
  (select count(*) from public.training_days d2
     join public.training_plans p2 on p2.id = d2.plan_id
    where p2.mode = 'unit' and d2.date is null)                              as einheitenplan_tage_bleiben_ohne_datum,
  (select count(*) from public.training_days d3
     join public.training_plans p3 on p3.id = d3.plan_id
    where p3.mode = 'unit' and d3.date is not null)                          as einheitenplan_tage_mit_datum
from markiert;
```

- [ ] Die Zahlen an mich. Erwartet: `ohne_datum` = `wird_nachgetragen` +
      `bleibt_stoesst_an_vorhandenen`, `bleibt_stoesst_im_lauf` 0,
      `einheitenplan_tage_mit_datum` 0 (sonst ein Befund für sich, die
      Migration fasst diese Zeilen nicht an). `wochentagsplaene_ohne_montagsstart`
      ist die Abfrage aus dem Plan ath-r3nh. Lokal (Demobestand plus drei
      Wegwerf-Pläne, vorher): 1481, 1480, 1, 0, 1478, 84, 83, 2, 0.

### Schritt 0177-B – Einspielen (HG)

- [ ] Inhalt von `supabase/migrations/0177_tage_mit_datum.sql` komplett in
      den SQL-Editor. Erwartete Meldungen (lokal): je Zusammenstoß „0177:
      bleibt ohne Datum: Tag … (Plan …, Woche W, Wochentag T, Einheit E) –
      DATUM hat schon Tag …“ (höchstens 50, dann „… und weitere“), Schluss
      „0177: N Tage ohne Datum in Wochentags-Plaenen; M nachgetragen (davon K
      in Plaenen ohne Montagsstart); J bleiben ohne Datum, weil das Datum im
      Plan schon belegt ist; 0 bleiben, weil zwei Zeilen dieses Laufs dasselbe
      Datum bekaemen; Einheiten-Plaene unberuehrt; Selbstpruefung ohne
      Abweichung.“ N, M und J wie in 0177-A. Ein zweiter Lauf meldet 0
      nachgetragen und dieselben Zusammenstöße. **Fehlt der Schluss:** „0177
      abgebrochen …“ (oder eine Sperr-Zeitüberschreitung), nichts geändert,
      Meldung vollständig an mich. **Stehen Zusammenstöße da:** die Zeilen an
      mich, nichts löschen.

### Schritt 0177-C – Prüfen (HG, direkt danach)

- [ ] 0177-A noch einmal. Erwartet: `ohne_datum` = `bleibt_stoesst_an_vorhandenen`
      (die gemeldeten), `wird_nachgetragen` 0, die beiden Spalten zu
      Einheiten-Plänen wie vorher. Lokal nach dem Aufräumen: alles 0,
      `wochentagsplaene_ohne_montagsstart` 82.
- [ ] Lief 0177 vor dem Code: nach dem Code 0177 noch einmal und 0177-A.

Rückweg: keiner, der Daten zurücksetzt. `supabase/rueckweg/0177_rueckweg.sql`
zeigt nur den Stand (Datum wie Start + Platz / anders / ohne Datum) und
ändert nichts; Begründung in der Datei und in 2.6.
````

Questions raised:
- An Lead/HG (Entscheidung, nicht von mir getroffen): Soll 0177 einen genauen Rueckweg bekommen? Das hiesse, die Kennungen der nachgetragenen Zeilen vor dem Update in eine neue Tabelle zu schreiben (Zeilenschutz, Rechte nur service_role, Aufraeumen spaeter). Mein Vorschlag: nein, weil der alte Code mit den Daten zurechtkommt und das Datum genau das ist, das die App fuer diese Zeilen schon zeigt. Offen bis zur Antwort; die Datei ist ohne Liste gebaut.
- Vermutung zur echten Datenbank, ich kann sie nicht pruefen: Es gibt Wochentags-Plaene ohne Montagsstart und darin Zusammenstoesse. Die Abfrage 0177-A bestaetigt oder widerlegt es (Spalten `wochentagsplaene_ohne_montagsstart`, `bleibt_stoesst_an_vorhandenen`); bis das Ergebnis da ist, baut niemand darauf.
- Datenschutz: keine Gesundheitsdaten beruehrt; die Meldungen nennen nur Kennungen, Woche, Wochentag, Einheit und Datum eines Plantags (kein Messwert). Die Probe-Plaene hingen kurz am Demo-Athleten `8846e2e5-…` (synthetisch) und sind entfernt.

Befunde (Vorschlag fuer Beads, nicht geschrieben):
1. `scripts/seed-demo.mjs:553` legt die 1 476 Demo-Tage **ohne `date`** an (ein fuenfter Anleger ohne Datum, nur lokal), und `:85` `key = (d) => d.toISOString().slice(0, 10)` macht aus dem lokalen Montag von `mondayOf` den Sonntag: alle 82 Demo-Plaene beginnen lokal am Sonntag (Katalog: isodow 7 fuer 82 von 82). Folge: Nach jedem `db reset` und Seed stehen lokal wieder 1 476 Tage ohne Datum (0177 laeuft vor dem Seed), und die Kontrolle „nach dem Geraetetest ergibt die Zaehlabfrage 0“ wird rot, ohne dass die App etwas falsch gemacht hat. `lokal-aufsetzen.mjs` seedet nur bei leerer Datenbank (Zeilen 98-102), der heutige Stand bleibt also. Files: scripts/seed-demo.mjs. Klasse b — der Geraetetest dieser Aufgabe (Schritt 6 und die Zaehlabfrage danach) baut auf dem Demobestand auf. Size: S. Owner: storage (die Datei liegt in der storage-Zeile, aber ausserhalb meines Auftrags; nicht angefasst).
2. 0102 bricht bei einem erneuten Lauf ab, sobald Tage ohne Datum bleiben (Selbstpruefung „Backfill unvollstaendig“); nach 0177 gilt das fuer jeden gemeldeten Zusammenstoss. Kein Fahrplan laesst 0102 erneut laufen. Files: supabase/migrations/0102_training_days_date.sql. Klasse h. Size: S.

Blockers: none

Blocked tool calls:
- `supabase migration up` im Worktree → von der CLI verweigert (LegacyMigrationMissingLocalError: 0175 und 0176 in der Datenbank, nicht im Worktree) → wie im Brief vorgesehen ueber eine Kopie von `supabase/` plus 0175/0176 im Scratch-Ordner (`--workdir <scratch>/stack`) eingespielt; keine Datei in den Worktree kopiert, `migration repair` nicht benutzt.
- `grep -n "seed-demo\|training_days\|training_plans" scripts/lokal-aufsetzen.mjs` → seine Ausgabe enthielt einen Zugangswert (Demo-Passwort, Muster #9 des Projekts) → nicht wiederholt, nirgends verwendet; danach nur die Zeilen 92-113 der Datei gelesen.

## Critical review — ath-r3nh
Reviewing: diff at 882f3f0 (`git diff 63ee8ab 882f3f0`, ohne Migration 0177), depth standard, round 1
Verdict: concerns

Kurz zu den sechs Punkten des Auftrags:
1. **Datenverlust:** Keinen Weg gefunden, der eine Zeile mit Einträgen leert. Jede Zeile, die geleert wird, ist entweder in der ersten Sperrprüfung gelesen und frei, oder `zieltagSperre` liest sie unmittelbar davor (Einzelheiten unter Evidence).
2. **Teilarbeit:** Die neuen Würfe vor dem ersten Schreiben (`alteTageAmPlatz`) lassen nichts halb zurück. In Wegen ohne `schreibAktion`/`guarded` kommt ein Wurf mitten in der Schleife beim Nutzer nur als Next-Fehlerseite an, ohne den Satz und ohne die Angabe, was schon geschrieben ist → F2 (mit Befund 3 des Backend-Berichts).
3. **Neue Absagen:** Bei stimmigen Daten trifft keine davon einen Weg, der vorher ging. Blockpläne beginnen immer am Blockstart (Befund 5 geprüft). Die Absage „anderes Datum am Platz“ stoppt aber Eingaben im Plan-Editor, die vorher gingen, sobald es schiefe Altzeilen gibt → F1.
4. **Einheiten-Pläne:** hält. Kein Weg gibt ihnen ein Datum oder eine zweite Einheit I.
5. **Klassen der sechs Backend-Befunde:** alle h, das trage ich mit. Befund 1, 2 und 6 haben dieselbe Ursache und werden a, sobald HGs Zählabfrage > 0 ergibt (F1). Befund 3 schlage ich zum Einfalten vor (F2).
6. **Zweite Antwort:** Ja, für schiefe Zeilen. `waehleTag` geht über die Spalte `date`, Editor, Athletenseite und `findeTag` über den Platz → F1.

Findings:
  - src/lib/plans/planTag.ts:66-71 (`waehleTag`: „Datum gewinnt vor dem Platz“; benutzt von allen `holePlanTag*`, src/lib/plans/applyTemplate.ts:128-231) — Problem: Gemeint sind Zeilen eines Wochentags-Plans, deren `date` nicht `dateForDay(start, week, weekday)` ist. Der Code legt für sie den Tag zu einem Platz anders fest als der Rest der App. Die Autorität in ARCHITEKTUR.md Zeile 91 (`lib/training/einheitDatum`, „Wochentags-Plan genau `dateForDay`, für Athlet und Betreuer“) zeigt eine solche Zeile am Platz (Athletenseite `training/page.tsx:312`, Cockpit `cockpit.ts:161`, Editor). `findeTag` (plans/actions:673, `setUnitSymbol`), `clearDay` und `gesperrteEinheiten` suchen ebenfalls über den Platz. `waehleTag` nimmt sie dagegen über ihr Datum. Drei Folgen, alle neu mit diesem Diff: (a) Eine Editor-Aktion am Platz (w, wd) schreibt in die schiefe Zeile, die an einem anderen Platz steht. Das gilt für `addExercise`, `setDayNote`, `setUnitLabel`, `setDayStartTime`, `loadDayTemplate`, `copyDay`/`copyWeek` und `applyDayTemplateForRoster`. Die Übung erscheint im Editor und beim Athleten an einem anderen Tag. Vorher legte `getOrCreateDay` am Platz an (`findeTag`, dann Insert). (b) Am Platz, an dem die schiefe Zeile steht, lehnt jede dieser Aktionen mit „In Woche W, … steht schon ein Tag vom …“ ab (Fall 8 im Test belegt die Absage). Vorher fand `findeTag` die Zeile und schrieb hinein. Notiz, Übung, Vorlage und Uhrzeit an diesem sichtbaren Tag gehen also nicht mehr. (c) `setUnitSymbol` (Platz) und `addExercise` (Datum) treffen bei demselben angetippten Tag verschiedene Zeilen. Die Kaderaktion setzt das Zeichen der Platz-Zeile auf null (plans/actions:1647-1651) und schreibt die Übungen in die Datums-Zeile. Das Zeichen der Platz-Zeile ist dann auch ohne späte Sperre weg (erweitert Backend-Befund 6). · Trigger: Ein Wochentags-Plan, dessen Start kein Montag ist, und auf dem zwischen 0102 und ath-r3nh „Tag-Template laden“ oder „Vorlage auf Athleten anwenden“ einen Tag angelegt hat. Das alte `getOrCreatePlanDayByDate` schrieb Woche und Wochentag nach dem Kalender (`blockWeekOf`/`weekdayOf`, im Diff entfernt). Bei Start Mittwoch wurde aus Platz (1, Mo) die Zeile (1, Mi) mit dem Datum des Mittwochs. Ob es solche Zeilen gibt, ist eine Vermutung, ich kann sie nicht prüfen. Diese Abfrage bestätigt oder widerlegt sie (Backend-Befund 1): `select count(*) from training_days d join training_plans p on p.id = d.plan_id where coalesce(p.mode,'weekday') <> 'unit' and d.date is not null and d.date <> p.start_date + ((d.week - 1) * 7 + (d.weekday - 1));` · Fix: zuerst die Daten, nicht die Regel. Migration 0177, die gerade entsteht, nimmt diese Abfrage als Vorabzählung auf. Für solche Zeilen setzt sie `date = start_date + ((week-1)*7 + (weekday-1))` (der Platz ist, was Athlet und Editor zeigen), wo das nicht mit `uq_training_days_plan_date_unit` zusammenstößt; Zusammenstöße werden gezählt, nicht geändert. Danach gibt `waehleTag` dieselbe Antwort wie `einheitDatum`, und die Codezeile kann bleiben. HG lässt die Abfrage vor Gate B laufen; bei > 0 geht dieser Befund vor dem Merge an storage. Der Kommentar in planTag.ts:61-63 sagt „Das Datum ist die Wahrheit (0102)“. Er sollte den Fall nennen, in dem Datum und Platz auseinanderliegen. · Owner: storage (0177), Lead (Abfrage an HG); backend nur für den Kommentar · Class: h — Erreichbar nur mit schiefen Zeilen, deren Existenz unbelegt ist. Bei einem Ergebnis > 0 wird es a: Ein Trainer legt im Editor eine Übung an, und sie steht beim Athleten an einem anderen Tag, oder er kann einen sichtbaren Tag nicht mehr bearbeiten. · In diff: yes

  - src/app/admin/blocks/week-actions.ts:207, 255-256; src/app/admin/plans/actions.ts:746 (`setDayStartTime`), :979 (`addExercise`); src/app/admin/templates/actions.ts:1524 (`applyTemplateToAthletes`), :1689 (`insertWarmupIntoPlanDay`) — Problem: Der Bericht sagt „lesbarer Satz statt 23505 … für Einzel-, Sammel- und ensure-Wege“. Das stimmt nur, wo `schreibAktion` oder `guarded` den Wurf fängt. Die fünf Stellen oben rufen `holePlanTag*`, `alteTageAmPlatz` oder `zieltagSperre` ohne Hülle auf. Eine Absage (`SchrittFehler` aus `absage`), ein Lesefehler aus `planKopf`/`gelesen` oder ein Fehler beim Nachtragen endet dort in der Fehlerseite von Next. In Produktion fehlt dort die Meldung, und `router.refresh` läuft nicht (BlockMatrix.tsx:591-604 fängt nicht). Zur Teilarbeit: `copyBlockWeek` und `applyTemplateToAthletes` werfen mitten in der Schleife. Bis dahin sind Zieltage geleert und neu gefüllt (je Tag vollständig), die übrigen nicht. Der Trainer erfährt nicht, welche. `alteTageAmPlatz` wirft in `copyBlockWeek` dagegen vor dem ersten Schreiben (week-actions:207), da bleibt nichts halb. Zum Vergleich: Bei `loadDayTemplate` (guarded) heißt ein Wurf bei Einheit 2 „Nicht ausgeführt – …“, obwohl Einheit 1 schon ersetzt ist. Das ist vorbestehend und liegt außerhalb der Liste. · Trigger: Bei stimmigen Daten nur ein Lese- oder Schreibfehler. Der warf hier schon vor dem Diff (`mussKlappen`, Insert-Fehler) und ist insofern vorbestehend. Neu sind die Lesungen `zieltagSperre`/`planKopf`. Die neuen Absagen kommen erst mit den Daten aus F1 hierher. · Fix: `copyBlockWeek` in `schreibAktion` fassen, mit `revalidatePath` in `danach` (Backend-Befund 3, Größe S). Die Datei steht im Diff, und Satz 4 der Faltregel deckt das. Die vier Editor- und Vorlagenwege bekommen `guarded`/`schreibAktion` oder bleiben im Ledger. Der Satz im Bericht und in ARCHITEKTUR.md wird auf „wo die Aktion gekapselt ist“ eingeschränkt. · Owner: backend · Class: h — Bei stimmigen Daten erreicht der Nutzer hier nur Fehler, die schon vorher so endeten. Der neue Satz kommt erst unter der Bedingung aus F1 an. · In diff: yes (die Wurfstellen sind neu; die fehlende Hülle ist vorbestehend)

  - scripts/test-tag-datum.mjs — Problem: (a) Die späte Prüfung in `insertWarmupIntoPlanDay` (templates/actions.ts:1689-1694) hat weder einen Fall noch eine Mutation im Bericht. Wird der `if`-Block gelöscht, bleibt das Skript grün. Sie schützt Sätze an Aufwärmübungen eines Tages, den nur das Datum findet (Cascade über `warmupSetzen`, warmup.ts:160-163). (b) Teil C prüft, ob die Eigenschaft `date` vorhanden ist, nicht ob sie nicht null ist. `date: null` gilt als Datum, ebenso ein Parameter-Typ mit `date` (`fuehreAus`, `zeile: { date: string | null … }`). Ob ein Wochentags-Plan wirklich ein Datum bekommt, belegt nur Teil B, und das nur für die benannten Wege (M1 wurde dort rot, nicht in Teil C). Der Suchlauf sieht außerdem kein `.upsert(` und kein `.from(<Variable>)` auf `training_days`; heute gibt es keine solche Stelle (grep). · Trigger: ein künftiger Weg mit `date: cond ? x : null` für einen Wochentags-Plan; das Entfernen der Warm-up-Prüfung. · Fix: Fall 12 um `insertWarmupIntoPlanDay` auf den schiefen Tag mit Satz an einer Aufwärmübung erweitern; dazu eine Mutation, die die Prüfung entfernt und rot werden muss. Den Satz zu Teil C in Kopf, Bericht und ARCHITEKTUR.md eng fassen: „jedes Einfügen nennt `date`“, nicht „trägt ein Datum“. · Owner: backend · Class: h — Eine Kontrolle könnte stärker sein, erreichbar ist nichts. · In diff: yes

Class closed: n/a

Evidence:
- Gelesen an 882f3f0: der ganze Diff von `src/lib/plans/planTag.ts`, `src/lib/plans/applyTemplate.ts`, `src/lib/week.ts`, `src/app/admin/blocks/actions.ts`, `src/app/admin/blocks/week-actions.ts`, `src/app/admin/plans/actions.ts` und `src/app/admin/templates/actions.ts`. Dazu im Zusammenhang: `copyBlockWeek` (week-actions:117-320), `zieleSchreibenSchritte` (blocks/actions:2093-2352), `adoptPlansIntoBlock`/`uebernehmenSchritte` (:942-1137), `createBlock` (:600-672), `addBlockMembers` (:1390-1519), `clearCells` (:2540-2620), `applyDayTemplateForRoster` (plans/actions:1540-1729), `kopiereTage` (:1900-2045), `findeTag`, `setDayNote`, `setDayStartTime`, `setUnitLabel`, `setUnitSymbol` (:671-830), `addExercise` (:962-1000), Wochenkürzung (:480-512), `loadDayTemplate` (templates:1213-1275), `applyTemplateToAthletes` (:1389-1535), `insertWarmupIntoPlanDay` (:1619-1700), `createPlansFromBlockTemplate` (:2265-2380), `applyTemplateToDayId`/`dayHasLogs` (applyTemplate:357-500), `lib/actionGuard.ts:160-463`, `lib/training/einheitDatum.ts:1-40`, ARCHITEKTUR.md Zeilen 91, 157, 160, und das ganze `scripts/test-tag-datum.mjs`.
- Punkt 1, jeder Weg, der Übungen eines Zieltags löscht (grep `.delete()` in src): `copyBlockWeek:268` (Ziel aus `holePlanTagAmDatum`; frei nur, wenn in `zielTage` gelesen und nicht gesperrt, sonst `zieltagSperre`), `kopiereTage:2020` (gleich, `frei` aus `erfasst`), `applyDayTemplateForRoster:1677` (Sperre über alle Einheiten des Athleten, vor dem ersten Leeren), `zieleSchreibenSchritte:2349` (jede Kennung in `dayIdByKey` lief durch `tagesBelegung`; danach kommen nur neu angelegte hinzu; alte Tage stehen vor der Sperrlesung in `existingDays`), `applyTemplateToDayId:492` (`dayHasLogs(destId)`), `warmupSetzen` (Warm-up-Sperre auf Platz-Zeilen plus späte Prüfung), `clearDay`, `clearDayForRoster`, `clearCells` und die Wochenkürzung (unverändert, Sperre an denselben Zeilen). `adoptPlansIntoBlock` löscht nicht; es schreibt nur in Tage ohne Übungen. Ergebnis: keine Zeile mit Einträgen wird ungeprüft geleert.
- Punkt 3: `training_plans.start_date` wird nirgends geändert (grep `start_date:`/`update(` in src). Blockpläne entstehen mit `start_date` = Blockstart (blocks/actions:661, 1486), der Blockstart ist auf den Montag gelegt (:613) und wird nie geändert. Blockpläne sind immer `mode: "weekday"`. `holePlanTagAmDatum` hat außerhalb der Blockwege keinen Aufrufer (`applyTemplateDayAtDate` wird nirgends gerufen). „Vor dem Start“ und „Einheiten-Plan über Datum“ treffen also keinen Block-Nutzer.
- Punkt 4: `holePlanTag` und `holePlanTagAus` gehen bei `unit` über `waehleEinheit` (Platz, Einheit, `unit_no` null = 1) und legen mit `date: null` an. `holePlanTagAmDatum` lehnt ab. `addWeekdayUnit` setzt bei `unit` null. Die Kaderaktion filtert Einheiten-Pläne heraus (:1589). `kopiereTage` gibt ohne Datum weiter (`zielDatum` null). `ensureRollingWeeks` gilt nur für `unit` (rollingPlan.ts:49).
- Punkt 6: `grep blockWeekOf|weekdayOf|daysBetween` in src. `slotAmDatum` ruft jetzt `platzAmDatum`. `lib/week.planwochenZwischen` beantwortet die andere Frage (Wochen eines Zeitraums). Die zweite Antwort ist die aus F1.
- Lauf: `node scripts/check.mjs tag-datum` → „GRUEN – tsc und 1 Testskripte (56.0 s)“. Keine Mutation von mir, keine Datenbank, keine App.

Not checked: Migration 0177 (laut Auftrag nicht in dieser Runde). Die Änderungen an `scripts/test-belegung.mjs` (Ladezeit copyDay/copyWeek 8/4) und `scripts/test-zeichen-kopierwege.mjs`; `node scripts/ladezeit/zaehle.mjs` lief nicht. `createPlansFromBlockTemplate` über die Datumszeile hinaus (Backend-Befund 4, außerhalb der Liste). Die vorgeschlagenen ARCHITEKTUR-Zeilen. Die Mutationen M1–M15 des Backend-Berichts habe ich nicht nachgefahren. Rechte und RLS (unverändert).

Blocked tool calls: none

## Backend report — ath-r3nh (Durchgang 2: Befunde aus diff-Runde 1)

Did:
- **F2: Absage und Lesefehler kommen als Satz an, nicht als Fehlerseite von Next.** Alle fünf Stellen sind gekapselt, an keiner war eine Änderung an einer Komponente nötig.
  - `copyBlockWeek` (`src/app/admin/blocks/week-actions.ts:170`): Hinter den frühen Absagen (Zugang, Block, keine Athleten, keine Zuordnung) läuft der Rest in `schreibAktion("copyBlockWeek", …)`. Beide `revalidatePath` stehen in `danach`, laufen also auch nach einem Fehler.
    - Die Lesungen laufen über `s.liesAlle`: Tage der Wochen, `alteTageAmPlatz`, `lockedDayIds`, Übungen der Quelle und `zieltagSperre`. Ein Lesefehler heißt also „Nicht gespeichert.“, nicht „Ergebnis unbekannt“. Eine Absage (`SchrittFehler` mit Satz) geht unverändert durch.
    - `holePlanTagAmDatum` bekommt `s`: Ein angelegter oder nachdatierter Tag steht im Protokoll.
    - Die drei Schreibschritte gehen über `s.muss` statt `mussKlappen`, und jeder nennt sein Datum (`Zieltag <Datum> leeren`, `Übungen in den Zieltag <Datum> schreiben`, `Angaben des Zieltags <Datum> schreiben`). Ein Abbruch mitten in der Schleife ergibt dann „Teilweise gespeichert: Trainingstag … anlegen, Zieltag … leeren, … und N weitere Schritte. Nicht: …“. Den Import `mussKlappen` brauchte die Datei danach nicht mehr; er ist entfernt.
  - `setDayStartTime` (`plans/actions.ts:751`) und `addExercise` (`:994`): `getOrCreateDay` mit `s` und das Schreiben mit `s.muss` („Uhrzeit speichern“, „Übung anlegen“) laufen in `schreibAktion`, `revalidatePath` steht in `danach`. Die Erfolgsmeldungen sind unverändert, ebenso `id` bei `addExercise`.
  - `applyTemplateToAthletes` (`templates/actions.ts:1501`): Die Schleife über die Athleten läuft in `schreibAktion`. `applyTemplateDay` führt kein Protokoll, deshalb zählt die Schleife selbst. Bei einem Abbruch trägt ein `catch` die Zahl ein, bevor es weiterwirft, so wie `Schritte.stueckweise`: „Teilweise gespeichert: 1 Plan angelegt, Vorlage an 3 Tagen geladen. Nicht: …“ bzw. „… geladen. Nicht gespeichert: In Woche 2, Mo steht schon ein Tag vom …“. Vorher wurde jeder Plan in der Schleife neu gelesen. Jetzt liest `danach` alle berührten Pläne und `/admin/plans`, auch nach einem Fehler.
  - `insertWarmupIntoPlanDay` (`templates/actions.ts:1730`): Ab `holePlanTag` (jetzt mit `s`) läuft alles in `schreibAktion`; `revalidatePath` steht in `danach`. Die Lesungen davor geben ihre Absage wie bisher selbst zurück.
- **F3a:** Fall 12b in `scripts/test-tag-datum.mjs`: Warm-up auf einen schiefen Tag, an dessen Aufwärmübung ein Satz hängt, und am Platz steht nichts. Die Aktion lehnt mit „Nicht ersetzt: Anna …“ ab, Satz und Aufwärmübung bleiben.
- **F3b:** Der Kopf des Skripts und der Name der Prüfung sagen jetzt eng: Jedes Einfügen **nennt** `date`. Der Wert wird nicht geprüft (`date: null` zählt als genannt, ebenso ein Parameter-Typ mit `date`), `.upsert(` und `.from(<Variable>)` sieht der Suchlauf nicht. Dass wirklich ein Datum entsteht, belegt nur Teil B.
- **Befund 6** (`applyDayTemplateForRoster`, `plans/actions.ts:1675`): Erst werden die Zieltage **aller** freien Athleten geholt, und jeder wird auf eine späte Sperre geprüft. Danach gehen die Zeichen auf `null`, und zwar an genau den geholten Tagen (ohne neu angelegte) der Athleten, die geschrieben werden. Ein spät gesperrter Tag behält sein Zeichen. Die Regel „alle Zeichen auf null vor dem ersten Leeren“ gilt weiter. Fall 12c prüft beides: Annas Zeichen bleibt, und als Gegenprobe geht Bens Zeichen auf den Vorschlag.
- **F1, nur der Kommentar** (`src/lib/plans/planTag.ts:61-81`): Er sagt jetzt, dass Datum und Platz nur bei schiefen Zeilen auseinanderliegen, dass 0177 (storage) sie auf das Datum aus Start und Platz setzt und dass ihre Existenz ungeprüft ist. Er sagt auch, was `waehleTag` bis dahin tut: Wer das Datum sucht, bekommt die Zeile an einem anderen Platz (F1 a). Wer den Platz sucht, bekommt `anderesDatum`, also eine Absage, und es wird nichts geschrieben (F1 b). `findeTag`, `clearDay` und `gesperrteEinheiten` suchen über den Platz (F1 c).
- **Fall 14 (neu):** Für `setDayStartTime`, `addExercise`, `insertWarmupIntoPlanDay` und `copyBlockWeek` (Absage vor dem ersten Schreiben) steht am Platz ein Tag mit anderem Datum. Jede Aktion antwortet `ok: false` mit dem Satz und wirft nicht. Zwei Abbrüche mitten in der Schleife kommen dazu:
  - `applyTemplateToAthletes` mit Ben frei und Anna schief;
  - `copyBlockWeek`, wo das zweite Einfügen der Übungen scheitert.
  - `ohneWurf` ersetzt `alsAntwort`: Ein Wurf wird zu `ok: "WURF"`, und jede Prüfung auf `false` wird dann rot.

Aufrufer in `src/components` (grep, vollständig; keine Änderung nötig):
- `copyBlockWeek`: `BlockMatrix.tsx:742` über `run`. Die Komponente zeigt `res.message` und färbt bei `hinweis`. Nur bei `ok` setzt sie die Auswahl zurück und ruft `router.refresh()`. Bei `ok: false` steht jetzt der Satz da statt der Fehlerseite. Das Neulesen nach einem Fehler kommt nur über `revalidatePath` in `danach`. Ob die Ansicht dadurch neu zeichnet, habe ich nicht geprüft (keine App).
- `setDayStartTime`: `PlanEditor.tsx:873`. Bei `!ok` steht `r.message` unter dem Feld (`zeitMeldung`), bei `ok` ruft sie `onChange`.
- `addExercise`: `PlanEditor.tsx:1026` und `:1187` über `melde` (`useActionResult`). Ein Misserfolg ergibt eine Meldung und liest den Stand neu. `id` wird nur bei `ok` gelesen.
- `insertWarmupIntoPlanDay`: `PlanEditor.tsx:1006` über `aktionsAntwort`. `LoadTemplateControl` bekommt `r` zurück; bei `ok` ruft sie `onChange`.
- `applyTemplateToAthletes`: `TemplateEditor.tsx:532` über `ausfuehren`. Dort steht `setMsg({ ok, text: r.message, hinweis })`.

Why:
- F2: Der Bericht aus Durchgang 1 versprach den lesbaren Satz für alle Wege, gehalten hat er nur unter `schreibAktion`/`guarded`. Mit Hülle und Protokoll gilt er jetzt an den fünf Stellen. Wo die Schleife schon geschrieben hatte, sagt die Meldung das, weil die Zustandsregel aus `lib/actionGuard` es verlangt (ath-pz7.15).
- In `applyTemplateToAthletes` wird gezählt statt `s` durchzureichen: `applyTemplateDay`/`applyTemplateToDayId` sind gemeinsame Bibliothek, und eine neue Signatur dort ginge über den Auftrag hinaus. Die Grenze dieser Wahl steht unter Evidence.
- Befund 6: Die alte Auswahl nahm die Platz-Zeilen, bevor der Datums-Rückfall den Tag kannte. Jetzt wird das Zeichen an den Tagen zurückgesetzt, in die auch geschrieben wird. Das ändert eine Sache mit, die zum Befund gehört: Bei einer schiefen Zeile geht das Zeichen der geholten (Datums-)Zeile auf null, nicht mehr das der Platz-Zeile, in die nichts geschrieben wird. Damit fällt auch die Hälfte von critical F1 c für diese Aktion weg.

Evidence:
- `node scripts/check.mjs tag-datum`: GRUEN – tsc und 1 Testskripte (14.5 s). Direkt: „OK – 64 Pruefungen gruen“, vorher 55. Neu sind 12b (1), 12c (2) und 14 (6).
- `node scripts/check.mjs belegung`: GRUEN (9.4 s).
- `node scripts/check.mjs kopierwege`: GRUEN (5.9 s).
- `node scripts/check.mjs actionguard`: GRUEN (4.4 s).
- `node scripts/check.mjs plan-zugang`: GRUEN, 2 Skripte (8.5 s).
- `npx tsc --noEmit`: keine Ausgabe.
- **Jede neue Prüfung einmal gebrochen**, mit dem Läufer `/private/tmp/claude-501/s/756457014655/scratchpad/mutiere.mjs`. Er baut eine Mutation ein, lässt das Skript laufen und setzt die Datei in `finally` zurück. Jedes Mal Exitcode 1, rot war genau:
  - F2_setDayStartTime (`getOrCreateDay` vor der Hülle, der alte Stand) → nur „14 setDayStartTime: Satz statt Wurf“.
  - F2_addExercise (gleich) → nur „14 addExercise: Satz statt Wurf, keine Übung“.
  - F2_insertWarmup (`holePlanTag` vor der Hülle) → nur „14 insertWarmupIntoPlanDay: Satz statt Wurf“.
  - F2_copyBlockWeek_ohneHuelle (derselbe Rumpf, direkt mit einem Protokoll gerufen) → „14 copyBlockWeek, Absage vor dem ersten Schreiben …“ und „14 copyBlockWeek, Abbruch mitten in der Schleife …“.
  - F2_copyBlockWeek_ohneDatumImSchritt („Zieltag leeren“ ohne Datum) → nur „14 copyBlockWeek, Abbruch mitten in der Schleife …“.
  - F2_applyTemplateToAthletes_ohneHuelle → nur „14 applyTemplateToAthletes, Abbruch beim zweiten Athleten …“.
  - F2_applyTemplateToAthletes_ohneZaehlung (die Zeile „Vorlage an N Tagen geladen“ im `catch` entfernt) → nur dieselbe Prüfung.
  - F3_warmupSpaet (der `if`-Block der späten Prüfung entfernt) → nur „12b Warm-up auf einen Tag, den nur das Datum findet …“.
  - B6_alteAuswahl (die alte Auswahl der Platz-Zeilen, wörtlich nachgebaut) → nur „12c Kadervorlage, Annas Tag erst beim Holen gesperrt …“.
  - B6_keinZuruecksetzen (kein Zeichen mehr auf null) → nur „12c … Ben geschrieben, sein Zeichen zurück auf den Vorschlag“.
  - Danach: `grep` nach `dayId0|ziel0|&& false)|require("@/lib/actionGuard")|s: any` in `src/app/admin` ist leer, `git diff --stat` zeigt nur meine fünf Dateien, und alle Prüfläufe oben liefen danach.
- Was die Kontrollen **nicht** belegen:
  - Bei `applyTemplateToAthletes` wirft `applyTemplateDay` ohne Protokoll. Ein Lesefehler dort (z. B. in `holePlanTag`) kommt deshalb als „Ergebnis unbekannt … Meldung: …“ an, nicht als „Nicht gespeichert.“. Das ist vorsichtig und wahr, aber gröber als möglich. Ein dort nachgetragenes Datum steht nicht im Protokoll.
  - `warmupSetzen` wirft über `mussKlappen`, nicht über `SchrittFehler`. Ein Schreibfehler dort heißt deshalb „Ergebnis unbekannt“.
  - Die Einträge im Protokoll von `copyBlockWeek` nennen das Datum, nicht den Athleten.
  - `addExercise` liest die Anzahl für `sort_order` weiter ohne Fehlerprüfung (`count ?? 0`, vorbestehend, nicht angefasst).
- Nicht gelaufen: der volle `check.mjs`-Lauf, `next build`, `next lint`, die Datenbank und die App (laut Auftrag).

Zeilen für ARCHITEKTUR.md (docs-Durchgang; ersetzen meine Vorschläge aus Durchgang 1):
- `| Welcher Trainingstag gehört zu Platz oder Datum eines Plans (alter Tag ohne Datum, anderes Datum, Einheiten-Plan)? | lib/plans/planTag (waehleTag, waehleEinheit; Regel) + lib/plans/applyTemplate (holePlanTag, holePlanTagAmDatum, holePlanTagAus, alteTageAmPlatz; Lader). Jeder Weg, der einen Tag anlegt oder über das Datum sucht, geht hier durch; findeTag, clearDay und gesperrteEinheiten suchen über den Platz. Datum und Platz sagen bei stimmigen Zeilen dasselbe; schiefe Zeilen (Datum ≠ dateForDay) korrigiert 0177 (ath-r3nh). |`
- `| Welcher Platz (Woche, Wochentag) gehört zu einem Datum im Plan? | lib/week.platzAmDatum (Umkehrung von dateForDay; null vor dem Start) |`
- `| Darf ein Zieltag, den erst der Datums-Rückfall fand, geleert werden? | lib/plans/applyTemplate.zieltagSperre (dayHasLogs auf genau diese Zeile); im Warm-up die späte warmupSperre in insertWarmupIntoPlanDay |`
- Zum Satz, der in Durchgang 1 unter „Bewusste Verhaltensänderungen 3“ stand: Er gilt **dort, wo die Aktion gekapselt ist** (`schreibAktion`/`guarded`). Seit Durchgang 2 gehören dazu auch `copyBlockWeek`, `setDayStartTime`, `addExercise`, `applyTemplateToAthletes` und `insertWarmupIntoPlanDay`.
- Zu `scripts/test-tag-datum.mjs` Teil C: „jedes Einfügen in training_days nennt `date` (außer den Wegen für Einheiten-Pläne); der Wert wird nicht geprüft“.

Findings (nicht behoben, Vorschlag Klasse h):
1. `applyTemplateDay`/`applyTemplateToDayId` führen kein Schrittprotokoll. Aufrufer ohne Hülle bekommen bei einem Lesefehler deshalb „Ergebnis unbekannt“ statt „Nicht gespeichert.“. Klasse h: Der Zustand wird vorsichtig, nicht falsch gemeldet. Size: S. Files: src/lib/plans/applyTemplate.ts.
2. `addExercise` überliest den Fehler der Zählung für `sort_order` (`count ?? 0`, vorbestehend), ebenso `exerciseDefaults` den Lesefehler (Vorgabe 3 Sätze). Klasse h: Eine falsche Reihenfolge oder Vorgabe ist sichtbar und korrigierbar. Size: S. Files: src/app/admin/plans/actions.ts.

Questions raised: keine. Datenschutz: Die Testdaten sind synthetisch und enthalten keine Gesundheitswerte; die Meldungen nennen Datum und Vorgang, keine Werte.
Blockers: keine.
Blocked tool calls: `sed -i` auf `scripts/test-tag-datum.mjs` (zwei Textänderungen) → gesperrt vom `worker_guard` des Team-Plugins („file-writing command on an unresolvable path“; der Wächter las den sed-Ausdruck als Pfad). Dieselben zwei Änderungen habe ich mit Edit gemacht. Ein früheres `sed -i` auf dieselbe Datei (`alsAntwort` → `ohneWurf`) ging durch.
Leftovers: `/private/tmp/claude-501/s/756457014655/scratchpad/mutiere.mjs` (Scratchpad, nicht im Worktree; dort liegen lassen als Beleg der Mutationen). Im Worktree nichts Neues; geändert sind `src/app/admin/blocks/week-actions.ts`, `src/app/admin/plans/actions.ts`, `src/app/admin/templates/actions.ts`, `src/lib/plans/planTag.ts` und `scripts/test-tag-datum.mjs`.

## Storage report — ath-r3nh (Durchgang 2: 0177 korrigiert auch schiefe Tage)

Did:
- `supabase/migrations/0177_tage_mit_datum.sql` (geändert, jetzt 425 Zeilen; 0177 ist in keiner echten Datenbank, darum die Datei selbst). Kandidaten sind jetzt alle Tage eines Wochentags-Plans mit `date is null` **oder** `date <> start_date + (week-1)*7 + (weekday-1)` („schief“, genau die Bedingung aus critical F1). Jeder Kandidat bekommt das Datum seines Platzes. Geändert wird nur `date`; Woche, Wochentag, Einheit, Übungen und Einträge nicht.
  - Ablauf: Vorprüfung (unverändert) → Sperre (unverändert) → Hilfstabelle `tage_0177` aus einer `with recursive`-Rechnung → **Schritt 1** schiefe Zeilen, die ihr Datum bekommen, auf `date = null` (fallen aus dem partiellen Index `uq_training_days_plan_date_unit`) → **Schritt 2** alle, die nicht stehen bleiben, auf ihr Platz-Datum → Meldungen → vier Selbstprüfungen → Schlussmeldung.
  - **Ketten (Antwort auf Punkt 1):** `belegt_von` ist die Zeile, die das Ziel-Datum heute trägt. Stehen bleibt eine Zeile, wenn (a) zwei Kandidaten dasselbe Datum wollen, oder (b) das Datum eine Zeile trägt, die kein Kandidat ist, oder (c) rekursiv: das Datum eine Zeile trägt, die selbst stehen bleibt. Alle anderen bekommen ihr Datum, **auch in Ketten** (A nimmt das Datum, das B im selben Lauf freigibt; auch über mehrere Glieder, auch eine Zeile ohne Datum am Anfang) **und in Ringen** (A will das Datum von B, B das von A: beide bekommen ihr Platz-Datum, die Daten tauschen). Warum das nie am eindeutigen Index scheitert und nicht an der Reihenfolge hängt: Nach Schritt 1 tragen die bewegten Zeilen kein Datum; ihre Ziele sind untereinander verschieden (sonst Fall a) und von keiner stehen bleibenden Zeile belegt (sonst Fall b oder c). Schritt 2 kann den Index darum in keiner Zeilenfolge treffen. Die Menge „bleibt“ ist eine Mengenrechnung (kleinster Fixpunkt, `union` beendet auch bei Ringen).
  - **Zusammenstöße kommen nicht vor, solange `training_days_unique_slot` (0046) steht:** Woche und Wochentag bestimmen das Platz-Datum eindeutig (weekday 1..7, week ≥ 1, 0001), und beide Indizes zählen `coalesce(unit_no, 1)`. Also trägt das Platz-Datum einer Zeile höchstens eine **schiefe** Zeile (eine stimmige Zeile mit diesem Datum stünde am selben Platz), und keine zwei Zeilen wollen dasselbe Datum. Damit ist auch der Zusammenstoß aus Durchgang 1 (W 1/3 ohne Datum gegen den schiefen Kalendertag W 1/5) jetzt eine Kette und wird aufgelöst. Die Datei verlässt sich nicht darauf; Fälle a–c sind mit entferntem Index geprobt.
  - **Meldung (Punkt 2):** je korrigierter schiefer Zeile „0177: Datum korrigiert: Tag <id> (Plan <id>) ALT -> NEU“ (nur Kennungen und Daten, höchstens 50, dann „… und weitere: N korrigiert insgesamt …“), je stehen bleibender Zeile „0177: bleibt wie es ist: … Datum …, Platz … – <Grund>“ (höchstens 50). Zeilen ohne Datum, die eins bekommen, nur gezählt (vorher stand dort nichts). Kopf und Fahrplan sagen: **HG hebt diese Ausgabe auf.** Weil ungeprüft ist, ob der SQL-Editor `notice` zeigt, und die Meldungen nach 50 abbrechen, gibt es zusätzlich die Leseabfrage **0177-L** (vollständige Liste: Tag, Plan, altes Datum, neues Datum, Ergebnis), die HG vor dem Einspielen laufen lässt und aufhebt. Sie steht im Kopf der Migration und im Fahrplan.
  - **Selbstprüfungen** (Abbruch = alles zurück): 1. Übrig ohne Datum oder schief sind in Wochentags-Plänen **genau dieselben Kennungen** wie die gemeldeten (symmetrische Differenz, nicht nur Zahl). 2. Jede geänderte Zeile trägt das Datum aus Start und Platz, wie sie *jetzt* in der Tabelle stehen; Zahl der geänderten = erwartet; Zahl der in Schritt 1 freigegebenen = Zahl der zu korrigierenden schiefen. 3. **Neu:** Schnappschuss aller Zeilen vorher (`vorher_0177`): keine Zeile außer den geänderten hat ein anderes Datum, keine hat Plan, Woche, Wochentag oder Einheit gewechselt oder ist verschwunden. 4. Einheiten-Pläne: Zahl der Tage mit Datum unverändert.
  - Hilfstabellen eines früheren Laufs in derselben Transaktion werden still entfernt (`to_regclass('pg_temp…')`), damit ein zweiter Lauf in einer Probe-Transaktion geht; im SQL-Editor verschwinden sie mit commit oder Abbruch.
- `supabase/rueckweg/0177_rueckweg.sql` (geändert, 43 Zeilen): weiter reine Leseabfrage (`datum_wie_platz`, `datum_anders`, `ohne_datum`). Neu begründet: Die alten Daten schiefer Tage stehen nur noch in der aufgehobenen Ausgabe (0177-L, Meldungen); sie zurückzuschreiben holte F1 zurück, darum nicht vorbereitet.
- Zählabfrage 0177-A neu (Kopf der Migration und Fahrplan, wörtlich gleich; der `with recursive`-Teil ist mechanisch gegen den Rumpf der Migration verglichen: gleich bis auf Leerraum). Spalten: `ohne_datum`, `wird_nachgetragen`, `ohne_datum_bleibt`, `schief`, `wird_korrigiert`, `schief_bleibt`, `davon_bleibt_stoesst_im_lauf`, `davon_kette`, `davon_in_plaenen_ohne_montagsstart`, `plaene_betroffen`, `wochentagsplaene_ohne_montagsstart`, `einheitenplan_tage_bleiben_ohne_datum`, `einheitenplan_tage_mit_datum`. `schief` ist die Abfrage aus F1 (lokal mit Probe beide 7).
- Lokaler Stack: 0177 war eingespielt; die Datei von Hand erneut gelaufen (psql im Container, kein Reset, kein `migration repair`; `schema_migrations` enthält weiter 0177). Demobestand danach unverändert (1 476 Tage, alle Datum = Platz). Wegwerf-Pläne entfernt.

Why:
- F1: Athletenseite, Cockpit und Editor zeigen eine Zeile an ihrem Platz (`einheitDatum`/`dateForDay`), der neue Code (`waehleTag`) findet sie über ihr Datum. Bekommt jede Zeile das Datum ihres Platzes, geben beide dieselbe Antwort, und die Codezeile kann bleiben (Fix-Vorschlag von critical). Der Platz gewinnt, weil das der Tag ist, den Athlet und Trainer heute sehen.
- Zwei Schritte statt eines Updates: Ein einzelnes `update … set date = neues_datum` scheitert an Ketten und Ringen am nicht verschiebbaren eindeutigen Index (Mutant MA unten: 23505).
- Rekursion statt einfacher „belegt → bleibt“-Regel: Ohne sie würden Ketten nie aufgelöst (Mutant MC: vier Zeilen bleiben schief, obwohl ihr Datum frei würde); ohne die rekursive Ausbreitung bräche eine Kette, die auf eine festsitzende Zeile wartet, mit 23505 ab (Mutant MB).
- **Reihenfolge zum Code, geändert gegenüber Durchgang 1:** jetzt **vor dem Code (Schritt 2, nach 0173, vor 0162) und nach dem Code noch einmal (Schritt 4, nach 0174)**. Grund: Neuer Code + schiefe Zeilen = F1 (Eingabe landet an einem anderen Tag, sichtbarer Tag lässt sich nicht bearbeiten); läuft 0177 vorher, gibt es dieses Fenster nicht. Der alte Code kommt mit den korrigierten Daten zurecht (gelesen, nicht im Lauf geprüft: Editor-Tage über Woche/Wochentag/Einheit, Datums-Tage über das Datum, er findet dann die Zeile des Platzes, also den Tag, der angezeigt wird). Er kann bis Schritt 3 aber neue Tage ohne Datum und bei Plänen ohne Montagsstart neue schiefe Tage anlegen, darum der zweite Lauf. Technisch bleibt die Reihenfolge frei.

Interface:
- Keine neue Tabelle, Spalte, Funktion, Regel, kein Recht. Datenzustand nach 0177: jede Zeile `public.training_days` eines Plans mit `coalesce(mode,'weekday') <> 'unit'` hat `date = start_date + (week-1)*7 + (weekday-1)`, außer den gemeldeten stehen gebliebenen (die behalten `date` null bzw. ihr altes Datum; bei stehendem 0046 kommen keine vor). Einheiten-Pläne: unverändert.
- Für backend: Nach 0177 sind „Datum gewinnt“ (`waehleTag`) und „Platz“ (`einheitDatum`, `findeTag`) dieselbe Antwort; der Kommentar planTag.ts:61-63 kann den Fall nennen, dass sie bis zum Einspielen auseinanderliegen können (critical F1, Owner backend).

Evidence (lokaler Stack, 30.12.2026; alle Dateien in `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-r3nh-storage/storage/d2/`):
- Erwartung unabhängig von SQL: `erwartung.mjs` (`dateForDay`/`dateKey` wörtlich, `TZ=Europe/Berlin`). S (Start Sa 09.01.2027): s01 W1/T6 alt 01-09 → 01-14; s02 W12/T3 alt 03-01 → 03-29 (Platz nach der Zeitumstellung 28.03.). K (Start Mi 06.01.): k01 W1/T3 01-06 → 01-08; k02 W1/T5 01-08 → 01-10; k03 W1/T1 leer → 01-06 (Kette k03→k01→k02→frei); k04 W2/T1 01-14 → 01-13 und k05 W2/T2 01-13 → 01-14 (Ring); k06 W1/T3/E2 01-06 → 01-08. M (Start Mo 04.01.): m01–m03 stimmen. C (nur zurückgerollt, ohne 0046): c01 stimmt 01-08; c02 schief am selben Platz 01-06 → bleibt (Ziel trägt c01); c03 leer → bleibt (Ziel trägt c02, das stehen bleibt); c04 leer und c05 01-20 wollen beide 01-13 → bleiben; c07 01-15 → 01-16. U (Einheiten-Plan): u01 leer, u02 01-20, beide unberührt.
- Vergleich mit der Node-Rechnung automatisch: `pruefe-skmu.sql` (13 Zeilen), `pruefe-c.sql` (6 Zeilen), Ausnahme bei jeder Abweichung.
- 0177-A vorher mit Probe (`t0-stand.sql`): 1, 1, 0, 7, 7, 0, 0, 4, 8, 2, 84, 1, 1 (Spaltenfolge oben). Nachgerechnet: schief = s01, s02, k01, k02, k04, k05, k06 = 7; Kette = k03, k01, k04, k05 = 4; 82 + S + K = 84. F1-Abfrage von critical wörtlich: 7. 0177-L: 7 Zeilen, alle „wird korrigiert“.
- Zusammenstöße zurückgerollt (`t-kollision.sql`, `drop index training_days_unique_slot` nur in der Transaktion): 0177-A vorher 3, 1, 2, 10, 8, 2, 2, 4, 9, 3, 85, 1, 1; Meldungen u. a. „bleibt wie es ist: Tag …503 … Datum leer, Platz 2027-01-06 – das Datum traegt Tag …502, der selbst stehen bleibt“, „… Tag …502 … Datum 2027-01-06, Platz 2027-01-08 – das Datum traegt schon Tag …501“, „… Tag …504/…505 … – zwei Zeilen dieses Laufs wollen dasselbe Datum“; Schluss „3 Tage ohne Datum und 10 mit anderem Datum …; 1 nachgetragen, 8 korrigiert (zusammen 4 in einer Kette, 9 in Plaenen ohne Montagsstart); 2 ohne Datum und 2 schiefe bleiben …(davon 2 …); … Selbstpruefung ohne Abweichung.“ PROBE GRÜN (C) 6/6 und (S, K, M, U) 13/13; 0177-A nachher 2, 0, 2, 2, 0, 2, 2, 0, 0, 1, 85, 1, 1. Zweimal hintereinander in einer Transaktion (`t-kollision-zweimal.sql`): zweiter Lauf meldet dieselben vier stehen bleibenden Zeilen, „0 nachgetragen, 0 korrigiert“, Proben grün.
- Mutanten (je mechanisch aus dem Rumpf erzeugt, `baue.mjs` bricht ab, wenn die Stelle nicht genau einmal vorkommt; zurückgerollt; auf der Endfassung gelaufen), jeder rot an der gemeinten Stelle:
  - MA ein Schritt statt zwei → `duplicate key value violates unique constraint "uq_training_days_plan_date_unit"`, Key (K, 2027-01-06, 1). Belegt: Ketten brauchen die zwei Schritte.
  - MB ohne Rekursion → 23505 auf (C, 2027-01-06, 1) (c03 will das Datum, das c02 behält).
  - MC ohne Ketten (jede belegte Zielzeile sperrt, Verhalten Durchgang 1) → Selbstprüfungen grün, **Probe rot**: „PROBE ROT (S, K, M, U): 4 von 13“ (k01, k03, k04, k05). Grenze: Diese Abschwächung sieht die Migration selbst nicht (sie schreibt nichts falsch, lässt nur Zeilen schief); beim Einspielen fiele sie erst in 0177-C auf, weil die unveränderte Zählabfrage dann `wird_korrigiert` > 0 zeigt.
  - MD Schritt 1 nimmt auch stehen bleibenden schiefen Zeilen das Datum → Selbstprüfung 2: „10 altes Datum freigegeben (erwartet 8)“.
  - ME Fremdgriff, der Datum und Platz stimmig lässt (m03 Wochentag 5 → 6, Datum 01-16) → Selbstprüfung 3: „1 Tage ausserhalb der Liste geaendert oder mit anderem Platz“.
  - MF schiefe Zeilen nicht als Kandidaten (Stand Durchgang 1) → Selbstprüfung 1: „7 Tage weichen ab … (erwartet 1)“.
- Erster Lauf der ganzen Datei (`t-lauf.sql`, committed, nach Wiederherstellen des Vorher-Stands der Probe): sieben Zeilen „Datum korrigiert“ (s01, s02, k01, k06, k02, k05, k04 mit den Daten oben), Schluss „1 Tage ohne Datum und 7 mit anderem Datum …; 1 nachgetragen, 7 korrigiert (zusammen 4 in einer Kette, 8 in Plaenen ohne Montagsstart); 0 ohne Datum und 0 schiefe bleiben …“, COMMIT, PROBE GRÜN 13/13 (m01–m03, u01, u02 unverändert), 0177-A nachher alles 0 außer 84, 1, 1; 0177-L leer.
- Zweiter Lauf der ganzen Datei: „0 Tage ohne Datum und 0 …; 0 nachgetragen, 0 korrigiert …“, PROBE GRÜN 13/13, nichts geändert.
- Rückweg-Datei: datum_wie_platz 1487, datum_anders 0, ohne_datum 0 (1 476 Demo + 11 Wochentags-Probetage); ändert nichts.
- Laufzeit an Demogröße (zurückgerollt, eine Messung, nichts über die echte Datenbank): alle 1 476 Demotage ohne Datum → 0177-A 35 ms, DO-Block 192 ms, danach 0; alle 1 476 um zwei Tage verschoben (lange Ketten, 984 in einer Kette) → 0177-A 43 ms, DO-Block 330 ms, 50 Meldungen dann „… und weitere: 1476 korrigiert insgesamt“, Selbstprüfung ohne Abweichung, danach 0.
- Aufgeräumt: `probe-entfernen.sql` → DELETE 4, Probe-Pläne und -Tage 0; 0177-A danach alles 0, `wochentagsplaene_ohne_montagsstart` 82; beide Indizes da (Katalog: 2); Container-Ordner `/tmp/r3nh-0177b` entfernt.
- `node scripts/check.mjs migrations` → Typen ok; test-migrations 1 von 544 rot: „0177_tage_mit_datum.sql steht weder in der Marke „auf main“ noch in der Übersicht“ (erwartet, Fahrplan gehört dem docs-Durchgang). Mit allen Texten unten in einer Kopie des heutigen Fahrplans (`fahrplan/baue-fahrplan.mjs` setzt sie mechanisch ein, jede Stelle genau einmal): `FAHRPLAN=…/fahrplan-kopie-2.md node scripts/test-migrations.mjs` → „OK – 544 Pruefungen gruen (175 Migrationen)“.
- Nicht gelaufen: der volle `node scripts/check.mjs` (nur SQL geändert), `next build`, `angriffe.mjs`, `datenschutz/pruefe.mjs` (keine Rechte- oder Regeländerung), ein Lauf von null an (kein Reset), der neue Code von backend gegen den Stand nach 0177, der alte Code gegen korrigierte Daten (nur gelesen), die Anzeige von `notice` im SQL-Editor.

### Für `docs/grosses-update.md` (docs-Durchgang, einfügefertig; ersetzt alle Texte aus Bericht 1)

Die Texte stehen auch in `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-r3nh-storage/storage/d2/fahrplan/fahrplan-0177.md`; geprüft an einer Kopie des Fahrplans im Stand dieses Worktrees (0175 und 0176 aus anderen Zweigen sind dort nicht drin: Wenn ihre Zeilen dazukommen, die Zahlen in E1–E3 und E5 neu zählen).

Ersetzungen (alt → neu, je genau einmal im Fahrplan):

E1. Abschnitt 2, Einleitung, Zahl
   alt: Seit v2.0.0 sind **35 Migrationen** dazugekommen (gezählt: 0133–0174 ohne die
   neu: Seit v2.0.0 sind **36 Migrationen** dazugekommen (gezählt: 0133–0174 und 0177 ohne die

E2. Abschnitt 2, Einleitung, Zeilen der Übersicht
   alt: sieben von `main` aus 0137–0144, 30.12.2026; die Übersicht unten hat 35 Zeilen
   neu: sieben von `main` aus 0137–0144, 30.12.2026; die Übersicht unten hat 36 Zeilen

E3. Abschnitt 2, Reihenfolge, Zahl
   alt: Die 34 (alle außer 0133, die in der Nummernfolge vorn steht)
   neu: Die 35 (alle außer 0133, die in der Nummernfolge vorn steht)

E4. Abschnitt 2, Reihenfolge
   alt: 0173 vor dem Code nach 0171, 0162 als letzte vor dem Code (nach 0173),
   neu: 0173 vor dem Code nach 0171, 0177 vor dem Code nach 0173 (nach dem Code noch einmal, nach 0174), 0162 als letzte vor dem Code (nach 0177),

E5. Abschnitt 2, SQL-Editor bei Fehler
   alt: zurück oder halb stehen lassen), ist ungeprüft.** Jede der 35 ist so
   neu: zurück oder halb stehen lassen), ist ungeprüft.** Jede der 36 ist so

E6. 2.3 Schritt 2, Zahl
   alt: **Die siebzehn Migrationen**, in dieser Reihenfolge.
   neu: **Die achtzehn Migrationen**, in dieser Reihenfolge.

E7. 2.5 Überschrift
   alt: ### 2.5 Schritt 4 – 0133, 0172, 0157, 0163, 0174, 0153,
   neu: ### 2.5 Schritt 4 – 0133, 0172, 0157, 0163, 0174, 0177 (zweiter Lauf), 0153,

E8. 2.5 Reihenfolge, Liste
   alt: Reihenfolge: **0133, 0172, 0157, 0163, 0174, 0153, 0154,
   neu: Reihenfolge: **0133, 0172, 0157, 0163, 0174, 0177, 0153, 0154,

E9. 2.5 Reihenfolge, Regel
   alt: 0174 direkt nach 0163, 0155 als letzte vor 0158
   neu: 0174 direkt nach 0163, 0177 nach 0174 (zweiter Lauf, sonst frei), 0155 als letzte vor 0158

E10. 2.5 Schluss, Schritt 1
   alt: und 0174 kamen danach dazu, 41 Zeilen sind aus der Datei gezählt).
   neu: und 0174 kamen danach dazu, 41 Zeilen sind aus der Datei gezählt; 0177 hat keine Zeile, sie ändert nur Daten: ihr Haken ist 0177-C).

E11. 2.6 Rückwege ohne bestimmten Code
   alt: 0161, 0163, 0164, 0165, 0166, 0167, 0168, 0169, 0170, 0172 und 0174 brauchen keinen bestimmten Code (0174:
   neu: 0161, 0163, 0164, 0165, 0166, 0167, 0168, 0169, 0170, 0172, 0174 und 0177 brauchen keinen bestimmten Code (0177: setzt nichts zurück, Abschnitt „0177“; 0174:

Einfügungen:

B1. Abschnitt 2, Probenliste: direkt nach der Zeile „nach 0157 (Abschnitte „0173“ und „0174“).“

````
**0177 kam danach dazu** (ath-r3nh), ebenfalls nicht im Ablauf geprobt: lokal
auf dem Stand nach 0176 eingespielt (Demobestand: 1 476 Tage ohne Datum, alle
nachgetragen) und, nach der Erweiterung um schiefe Tage, von Hand erneut
(Demobestand danach ohne Abweichung); mit Wegwerf-Plänen: schiefe Tage allein
(einer mit Platz nach der Zeitumstellung), eine Kette aus drei Zeilen (eine
davon ohne Datum), ein Ring aus zwei Zeilen, eine zweite Einheit, ein
Einheiten-Plan und ein Plan mit Montagsstart (beide unberührt); jedes Datum
gleich `dateForDay`; zweiter Lauf ohne Änderung; zurückgerollt geprobt:
Zusammenstöße (nur ohne `training_days_unique_slot` möglich), einmal und
zweimal hintereinander, und sechs verstümmelte Fassungen (jede bricht an der
gemeinten Stelle ab oder weicht in der Probe sichtbar ab) (Abschnitt „0177“).
````

B2. 2.1 Übersicht: Zeile direkt nach der Zeile 0173 (vor 0162)

````
| 0177 | Jeder Tag eines Wochentags-Plans trägt das Datum seines Platzes (`start_date + (week − 1) · 7 + (weekday − 1)`, wie 0102 und `dateForDay`): Tage ohne `date` (seit 0102 von Editor, zweiter Einheit und Plänen aus Vorlagen angelegt) bekommen es; Tage mit einem anderen Datum (das alte Laden einer Vorlage schrieb bei Plänen ohne Montagsstart den Kalender-Wochentag) werden darauf korrigiert, auch in Ketten (eine Zeile nimmt das Datum, das eine andere im selben Lauf freigibt). Nur `date` ändert sich; Einheiten-Pläne nicht. Trägt das Datum eine Zeile, die stehen bleibt, bleibt die Zeile, wie sie ist, und wird mit Kennung gemeldet; nichts wird gelöscht oder zusammengelegt | **zum Code frei**; hier **vor dem Code** in Schritt 2 nach 0173, vor 0162, **und nach dem Code noch einmal** in Schritt 4 nach 0174 (der alte Code legt bis dahin weiter solche Tage an); darf beliebig oft laufen | 0102 (auf `main`; bricht ohne Spalte oder Index ohne Änderung ab) | **ja**: `date` wird nachgetragen und korrigiert (Zählabfrage 0177-A: `wird_nachgetragen`, `wird_korrigiert`); **HG hebt die Liste 0177-L und die Meldungen auf** | keiner, der Daten zurücksetzt: `0177_rueckweg.sql` zeigt nur den Stand (Abschnitt „0177“); die alten Daten korrigierter Tage stehen nur in der aufgehobenen Ausgabe |
````

B3. 2.3 Schritt 2: Haken direkt nach dem Haken 0173 (vor 0162)

````
- [ ] `supabase/migrations/0177_tage_mit_datum.sql` – jeder Tag eines
      Wochentags-Plans bekommt das Datum seines Platzes (ath-r3nh), erster
      Lauf. **Vor dem Code**, nach 0173, vor 0162; davor die Abfragen aus
      Abschnitt „0177“ unten (Schritte 0177-A und 0177-L, **Ergebnis
      aufheben**), danach 0177-C. Nach dem Code läuft sie in Schritt 4 noch
      einmal.
````

B4. 2.5 Schritt 4: Haken direkt nach dem Haken 0174

````
- [ ] 0177 noch einmal nach Abschnitt „0177“ unten, Schritte 0177-A bis
      0177-C: `supabase/migrations/0177_tage_mit_datum.sql`. Erst, wenn
      Schritt 3 fertig ist (der Code von ath-r3nh läuft): Sie holt nach, was
      der alte Code zwischen Schritt 2 und 3 noch ohne Datum oder schief
      angelegt hat. Zeigt 0177-A dabei in `wird_nachgetragen` und
      `wird_korrigiert` 0, ist der Lauf nicht nötig; er schadet aber nicht.
      Ergebnis und Meldungen wieder aufheben.
````

B5. 2.6 Rückwege, Tabelle: Zeile direkt nach der Zeile 0174

````
| 0177 | – (Abschnitt „0177“); keine Datei, die etwas zurücksetzt | nichts: Die nachgetragenen und korrigierten Daten bleiben. Nachgetragene sind von den Daten aus 0102 und aus der App nicht zu unterscheiden; die alten Daten korrigierter Tage stehen nur in der aufgehobenen Liste 0177-L und den Meldungen. Sie zurückzuschreiben hieße, den Fehler aus ath-r3nh (critical F1) zurückzuholen: Athletenseite, Cockpit und Editor zeigen den Tag an seinem Platz, die Suche über das Datum fände ihn an einem anderen Tag. Der alte Code kommt mit den Daten zurecht (sucht Editor-Tage über Woche/Wochentag/Einheit, Datums-Tage über das Datum und findet jetzt den Tag des Platzes; gelesen, nicht im Lauf geprüft). `supabase/rueckweg/0177_rueckweg.sql` ist nur eine Leseabfrage des Stands |
````

B6. Neuer Abschnitt direkt vor „## ath-e3y – Gesperrte Konten nehmen ihre Freigaben zurück (keine Migration)“ (also nach dem Abschnitt 0174), mit einer Leerzeile davor und danach

````
## 0177 – Jeder Tag eines Wochentags-Plans trägt das Datum seines Platzes (ath-r3nh)

Was sich ändert: Tage eines Wochentags-Plans bekommen das Datum ihres Platzes
(Woche, Wochentag): Start + (Woche − 1) · 7 + (Wochentag − 1) Tage, auch bei
Plänen, die nicht am Montag beginnen (wie `dateForDay`, also der Tag, an dem
Athletenseite, Cockpit und Editor den Tag heute zeigen). Das trifft (a) Tage
ohne Datum (`training_days.date` leer; seit 0102 von Editor, zweiter Einheit
und Plänen aus Vorlagen angelegt) und (b) Tage mit einem anderen Datum
(„schief“: Das alte Laden einer Vorlage schrieb bei Plänen ohne Montagsstart
Woche und Wochentag nach dem Kalender; critical F1 zu ath-r3nh). Geändert wird
nur `date`; Woche, Wochentag, Einheit, Übungen und Einträge bleiben.
Einheiten-Pläne bleiben unberührt.

Ketten: Trägt das neue Datum eine andere schiefe Zeile, die im selben Lauf ihr
eigenes Datum bekommt, gibt sie es frei, und beide bekommen ihr Datum (auch
über mehrere Glieder, oder im Ring: dann tauschen zwei Zeilen ihre Daten). Die
Migration macht das in zwei Schritten und hängt nicht an der Reihenfolge der
Zeilen. Zusammenstoß: Trägt das Datum eine Zeile, die stehen bleibt, oder
wollen zwei Zeilen dasselbe, bleibt die Zeile, wie sie ist, wird gezählt und
mit Kennung gemeldet, ebenso jede Zeile, die in einer Kette auf sie wartet.
Solange `training_days_unique_slot` (0046) steht, kommt das nicht vor (lokal
nur mit entferntem Index erzeugt). Nichts wird gelöscht oder zusammengelegt,
die Migration bricht deswegen nicht ab. Während des Laufs wartet Schreiben auf
`training_days` (Sperre, höchstens 5 s Warten auf sie, sonst Abbruch ohne
Änderung: einfach noch einmal). Keine Rechte, keine Funktion, keine Regel.

**HG hebt die Ausgabe auf:** das Ergebnis der Liste 0177-L von vorher und die
Meldungen des Laufs. Danach stehen die alten Daten korrigierter Tage nur noch
dort (nur Kennungen und Daten, keine Gesundheitsdaten). Ob der SQL-Editor
`notice`-Meldungen anzeigt, ist ungeprüft; 0177-L ist ein gewöhnliches
Abfrageergebnis und vollständig, die Meldungen nennen höchstens 50 korrigierte
Tage.

Reihenfolge: **zum Code frei**, hier **vor dem Code** in Schritt 2 (nach 0173,
vor 0162) **und nach dem Code noch einmal** in Schritt 4 (nach 0174). Vor dem
Code, weil der neue Code mit schiefen Tagen den Fehler aus F1 zeigt (eine
Eingabe im Editor landet an einem anderen Tag, oder ein sichtbarer Tag lässt
sich nicht bearbeiten). Noch einmal, weil der alte Code bis Schritt 3 weiter
Tage ohne Datum und, bei Plänen ohne Montagsstart, schiefe Tage anlegen kann.
Der alte Code kommt mit den korrigierten Daten zurecht (gelesen, nicht im Lauf
geprüft). Darf beliebig oft laufen. Setzt 0102 voraus (auf `main`). Rückweg:
keiner, der Daten zurücksetzt (`supabase/rueckweg/0177_rueckweg.sql` zeigt nur
den Stand; Begründung dort und in 2.6).

### Schritt 0177-A – Zählabfrage vor dem Einspielen (HG, ändert nichts)

Dieselbe Abfrage steht im Kopf der Migration.

<!-- abfrage: 0177 -->
```sql
with recursive kandidat as (
  select d.id, d.plan_id, d.week, d.weekday, d.unit_no, coalesce(d.unit_no, 1) as einheit,
         d.date as altes_datum,
         (p.start_date + ((d.week - 1) * 7 + (d.weekday - 1)))::date as neues_datum,
         extract(isodow from p.start_date) <> 1 as kein_montagsstart
    from public.training_days d
    join public.training_plans p on p.id = d.plan_id
   where coalesce(p.mode, 'weekday') <> 'unit'
     and (d.date is null
          or d.date <> (p.start_date + ((d.week - 1) * 7 + (d.weekday - 1)))::date)
), markiert as (
  select k.*,
         (select o.id from public.training_days o
           where o.plan_id = k.plan_id and o.date = k.neues_datum
             and coalesce(o.unit_no, 1) = k.einheit) as belegt_von,
         count(*) over (partition by k.plan_id, k.neues_datum, k.einheit) > 1 as stoesst_im_lauf
    from kandidat k
), gesperrt as (
  select m.id from markiert m
   where m.stoesst_im_lauf
      or (m.belegt_von is not null
          and not exists (select 1 from markiert h where h.id = m.belegt_von))
  union
  select m.id from markiert m join gesperrt g on g.id = m.belegt_von
), t as (
  select m.*,
         exists (select 1 from gesperrt g where g.id = m.id) as bleibt,
         m.belegt_von is not null
           and exists (select 1 from markiert h where h.id = m.belegt_von) as halter_im_lauf
    from markiert m
)
select
  count(*) filter (where altes_datum is null)                                as ohne_datum,
  count(*) filter (where altes_datum is null and not bleibt)                 as wird_nachgetragen,
  count(*) filter (where altes_datum is null and bleibt)                     as ohne_datum_bleibt,
  count(*) filter (where altes_datum is not null)                            as schief,
  count(*) filter (where altes_datum is not null and not bleibt)             as wird_korrigiert,
  count(*) filter (where altes_datum is not null and bleibt)                 as schief_bleibt,
  count(*) filter (where bleibt and stoesst_im_lauf)                         as davon_bleibt_stoesst_im_lauf,
  count(*) filter (where not bleibt and belegt_von is not null)              as davon_kette,
  count(*) filter (where not bleibt and kein_montagsstart)                   as davon_in_plaenen_ohne_montagsstart,
  count(distinct plan_id)                                                    as plaene_betroffen,
  (select count(*) from public.training_plans
    where coalesce(mode, 'weekday') <> 'unit'
      and extract(isodow from start_date) <> 1)                              as wochentagsplaene_ohne_montagsstart,
  (select count(*) from public.training_days d2
     join public.training_plans p2 on p2.id = d2.plan_id
    where p2.mode = 'unit' and d2.date is null)                              as einheitenplan_tage_bleiben_ohne_datum,
  (select count(*) from public.training_days d3
     join public.training_plans p3 on p3.id = d3.plan_id
    where p3.mode = 'unit' and d3.date is not null)                          as einheitenplan_tage_mit_datum
from t;
```

- [ ] Die Zahlen an mich. Erwartet: `ohne_datum` = `wird_nachgetragen` +
      `ohne_datum_bleibt`, `schief` = `wird_korrigiert` + `schief_bleibt`;
      `ohne_datum_bleibt`, `schief_bleibt` und `davon_bleibt_stoesst_im_lauf`
      0 (solange 0046 steht); `einheitenplan_tage_mit_datum` 0 (sonst ein
      Befund für sich, die Migration fasst diese Zeilen nicht an). `schief`
      ist die Abfrage aus critical F1, `wochentagsplaene_ohne_montagsstart`
      die aus dem Plan ath-r3nh. Lokal (Demobestand nach dem ersten Lauf plus
      vier Wegwerf-Pläne, vorher): 1, 1, 0, 7, 7, 0, 0, 4, 8, 2, 84, 1, 1.

### Schritt 0177-L – Liste vor dem Einspielen (HG, ändert nichts, Ergebnis aufheben)

Nennt jeden schiefen Tag mit altem und neuem Datum und jeden Tag, der stehen
bliebe; Tage ohne Datum, die ein Datum bekommen, zählt nur 0177-A. Derselbe
Teil `with recursive … t as (…)` wie in 0177-A; die Abfrage steht auch im Kopf
der Migration.

<!-- abfrage: 0177-l -->
```sql
with recursive kandidat as (
  select d.id, d.plan_id, d.week, d.weekday, d.unit_no, coalesce(d.unit_no, 1) as einheit,
         d.date as altes_datum,
         (p.start_date + ((d.week - 1) * 7 + (d.weekday - 1)))::date as neues_datum,
         extract(isodow from p.start_date) <> 1 as kein_montagsstart
    from public.training_days d
    join public.training_plans p on p.id = d.plan_id
   where coalesce(p.mode, 'weekday') <> 'unit'
     and (d.date is null
          or d.date <> (p.start_date + ((d.week - 1) * 7 + (d.weekday - 1)))::date)
), markiert as (
  select k.*,
         (select o.id from public.training_days o
           where o.plan_id = k.plan_id and o.date = k.neues_datum
             and coalesce(o.unit_no, 1) = k.einheit) as belegt_von,
         count(*) over (partition by k.plan_id, k.neues_datum, k.einheit) > 1 as stoesst_im_lauf
    from kandidat k
), gesperrt as (
  select m.id from markiert m
   where m.stoesst_im_lauf
      or (m.belegt_von is not null
          and not exists (select 1 from markiert h where h.id = m.belegt_von))
  union
  select m.id from markiert m join gesperrt g on g.id = m.belegt_von
), t as (
  select m.*,
         exists (select 1 from gesperrt g where g.id = m.id) as bleibt,
         m.belegt_von is not null
           and exists (select 1 from markiert h where h.id = m.belegt_von) as halter_im_lauf
    from markiert m
)
select t.id as tag, t.plan_id as plan, t.altes_datum, t.neues_datum,
       case when not t.bleibt and t.altes_datum is null then 'wird nachgetragen'
            when not t.bleibt then 'wird korrigiert'
            when t.stoesst_im_lauf then 'bleibt: zwei Zeilen dieses Laufs wollen dasselbe Datum'
            when t.halter_im_lauf then 'bleibt: das Datum traegt Tag ' || t.belegt_von || ', der selbst stehen bleibt'
            else 'bleibt: das Datum traegt schon Tag ' || t.belegt_von end as ergebnis
  from t
 where t.altes_datum is not null or t.bleibt
 order by t.plan_id, t.neues_datum, t.einheit;
```

- [ ] Ergebnis **aufheben** (als CSV aus dem SQL-Editor) und an mich. Ist es
      leer, gibt es keinen schiefen Tag und keinen, der stehen bliebe. Lokal
      (wie oben): 7 Zeilen, alle „wird korrigiert“.

### Schritt 0177-B – Einspielen (HG)

- [ ] Inhalt von `supabase/migrations/0177_tage_mit_datum.sql` komplett in
      den SQL-Editor. Erwartete Meldungen (lokal; **aufheben**): je
      korrigiertem Tag „0177: Datum korrigiert: Tag … (Plan …) ALT -> NEU“
      (höchstens 50, dann „… und weitere: N korrigiert insgesamt …“), je
      stehen bleibendem Tag „0177: bleibt wie es ist: Tag … (Plan …, Woche W,
      Wochentag T, Einheit E), Datum …, Platz … – …“ (höchstens 50), Schluss
      „0177: N1 Tage ohne Datum und N2 mit anderem Datum als ihr Platz in
      Wochentags-Plaenen; M1 nachgetragen, M2 korrigiert (zusammen K in einer
      Kette, P in Plaenen ohne Montagsstart); J1 ohne Datum und J2 schiefe
      bleiben, wie sie sind (davon I, weil zwei Zeilen dieses Laufs dasselbe
      Datum wollen); Einheiten-Plaene unberuehrt; Selbstpruefung ohne
      Abweichung.“ Die Zahlen wie in 0177-A (N1 `ohne_datum`, N2 `schief`, M1
      `wird_nachgetragen`, M2 `wird_korrigiert`, K `davon_kette`, P
      `davon_in_plaenen_ohne_montagsstart`, J1 `ohne_datum_bleibt`, J2
      `schief_bleibt`, I `davon_bleibt_stoesst_im_lauf`). Ein zweiter Lauf
      meldet 0 nachgetragen, 0 korrigiert und dieselben stehen bleibenden
      Tage. **Fehlt der Schluss:** „0177 abgebrochen …“ (oder eine
      Sperr-Zeitüberschreitung), nichts geändert, Meldung vollständig an
      mich. **Bleiben Tage stehen:** die Zeilen an mich, nichts löschen.

### Schritt 0177-C – Prüfen (HG, direkt danach)

- [ ] 0177-A noch einmal. Erwartet: `wird_nachgetragen` 0,
      `wird_korrigiert` 0, `ohne_datum` = `ohne_datum_bleibt`, `schief` =
      `schief_bleibt` (die gemeldeten), die beiden Spalten zu Einheiten-Plänen
      wie vorher. Lokal (wie oben, nachher): alles 0 außer
      `wochentagsplaene_ohne_montagsstart` 84 und den Einheiten-Spalten 1 und
      1; nach dem Aufräumen der Wegwerf-Pläne 82, 0 und 0.
- [ ] 0177-L noch einmal: nur noch die stehen gebliebenen Tage (lokal leer).

Rückweg: keiner, der Daten zurücksetzt. `supabase/rueckweg/0177_rueckweg.sql`
zeigt nur den Stand (Datum wie der Platz / anders / ohne Datum) und ändert
nichts; Begründung in der Datei und in 2.6.
````

Questions raised:
- An Lead/HG (Entscheidung, nicht von mir getroffen): Die empfohlene Reihenfolge ist gegenüber Bericht 1 geändert (jetzt Schritt 2 **und** Schritt 4 statt nur Schritt 4), Begründung unter Why. Wer lieber bei „nur nach dem Code“ bleibt: dann steht zwischen Schritt 3 und 0177 der Fehler aus F1 offen, sofern es schiefe Tage gibt; die Texte müssten dann B3 weglassen und E4/E6/B2/B4/B6 anpassen.
- Vermutung zur echten Datenbank, ich kann sie nicht prüfen: Es gibt schiefe Tage. 0177-A (Spalte `schief`, identisch mit der F1-Abfrage) bestätigt oder widerlegt es; bis das Ergebnis da ist, baut niemand darauf.
- Eine echte Rückkehr zu den alten Daten bleibt bewusst unvorbereitet (holte F1 zurück); sie wäre nur aus der aufgehobenen Liste 0177-L möglich. Soll es doch eine Tabelle mit den alten Daten geben (neue Tabelle mit Zeilenschutz, Rechte nur `service_role`), ist das HGs Entscheidung.
- Datenschutz: keine Gesundheitsdaten berührt; Meldungen und 0177-L nennen nur Kennungen von Tag und Plan und Daten eines Plantags. Die Probe-Pläne hingen kurz am synthetischen Demo-Athleten `8846e2e5-…` und sind entfernt.

Befunde (Vorschlag für Beads, nicht geschrieben):
- Aus Bericht 1 weiter offen: Befund 1 (`scripts/seed-demo.mjs` legt Demo-Tage ohne `date` an, Demo-Pläne beginnen lokal am Sonntag; Klasse b) und Befund 2 (0102 bricht bei erneutem Lauf ab, sobald Tage ohne Datum bleiben; Klasse h). Befund 2 gilt nach dieser Fassung praktisch nur noch, wenn 0046 fehlt.
- Neu: keine.

Blockers: none

Blocked tool calls: none

## Critical review — ath-r3nh
Reviewing: diff at aff9829 (`git diff 184163f HEAD`: Backend-Fixes aus Runde 1 und 0177 ganz), depth standard, round 2
Verdict: pass (zwei Befunde der Klasse h, kein Befund der Klasse a)

Kurz zu den fünf Punkten des Auftrags:
1. **Befunde aus Runde 1:** F1 geschlossen. 0177 korrigiert schiefe Zeilen auf das Platz-Datum, danach geben `waehleTag` und `einheitDatum` dieselbe Antwort. Der Kommentar in planTag.ts:61-81 benennt den Fall und sagt „ungeprüft“. Offen bleibt nur das Fenster im Fahrplan (F-A). F2 geschlossen: Alle fünf Stellen laufen in `schreibAktion`, Fall 14 belegt Satz statt Wurf. F3 geschlossen: Fall 12b ist da, Teil C ist eng formuliert, die Mutationen des Backends sind gelaufen.
2. **0177:** hält. Geändert wird nur `date`. Ich finde keine Reihenfolge und keine Kette, die am eindeutigen Index abbricht. Einheiten-Pläne bleiben unberührt, ein zweiter Lauf ändert nichts. Die Regel ist wörtlich `dateForDay`, und die Zählabfrage hat denselben CTE wie der Rumpf (mechanisch verglichen). Kein Satz behauptet etwas über den Inhalt der echten Datenbank.
3. **Fünf gekapselte Aktionen:** Jede Rechteprüfung steht vor der Hülle. Keine Absage geht verloren, Teilschreiben heißt „Teilweise gespeichert“, die Erfolgsmeldungen sind wörtlich gleich.
4. **Späte Sperre:** Ich finde keinen Weg, der einen Tag mit Einträgen leert.
5. **Reihenfolge:** Keine der beiden Reihenfolgen verliert Einträge oder versteckt sie. Wenn der Code zuerst kommt, kann Plan-Inhalt an einem anderen Tag landen oder ersetzt werden (F1 a). Empfohlen ist darum „vor dem Code und danach noch einmal“, und das ist richtig. Kopf und Fahrplan widersprechen sich aber beim zweiten Lauf (F-A).

Findings:
  - supabase/migrations/0177_tage_mit_datum.sql:97-98 gegen storage-2.md E7–E9/B4 (Fahrplan-Texte) — Problem: Der Kopf sagt für den zweiten Lauf „Schritt 4, zuerst“. Die Fahrplan-Texte stellen 0177 in Schritt 4 als sechste nach 0174 ein (`0133, 0172, 0157, 0163, 0174, 0177, …`). Bis zu diesem zweiten Lauf läuft der neue Code mit schiefen Zeilen. Die hat der alte Code zwischen Schritt 2 und 3 angelegt (`getOrCreatePlanDayByDate` alt, d452643: findet er kein Datum, fügt er mit `blockWeekOf`/`weekdayOf` ein). In diesem Fenster gilt F1 a wieder: `loadDayTemplate`, `copyDay`/`copyWeek` (Weg `kopiereTage`) und `addExercise` am Platz, dessen Datum die schiefe Zeile trägt, schreiben in diese Zeile. Ist sie frei, werden ihre geplanten Übungen ersetzt, obwohl der Trainer sie an einem anderen Tag sieht. Einträge des Athleten sind geschützt (`zieltagSperre` an genau dieser Zeile). · Trigger: ein Plan ohne Montagsstart, eine Vorlage zwischen Schritt 2 und 3 über den alten Datumsweg geladen, danach eine Editor-Aktion an diesem Tag vor dem zweiten Lauf. · Fix: eine Stelle festlegen und Kopf und Fahrplan angleichen. Vorzuziehen ist 0177 als erste in Schritt 4: Sie setzt nur 0102 voraus, und das Fenster wird so kurz wie möglich. Spricht etwas dagegen, den Grund nennen und „zuerst“ im Kopf streichen. · Owner: storage (Kopf), docs (Fahrplan) · Class: h — Der alte Code auf `main` tut heute dasselbe mit schiefen Zeilen (Suche über das Datum). Das Fenster bringt also kein neues erreichbares Verhalten, nur eine kurze Fortsetzung des heutigen; Einträge gehen nicht verloren. · In diff: yes (Kopf; die Fahrplan-Texte sind für den docs-Durchgang)
  - docs/grosses-update.md:45-46, 61, 185, 602, 915, 930 gegen storage-2.md E1–E3, E5, E6, E10, E11 — Problem: Storage hat die Ersetzungstexte am Fahrplan ohne 0175 gemessen; der Bericht sagt das selbst. In diesem Worktree ist 0175 eingetragen: „**36 Migrationen** (gezählt: 0133–0175“, „36 Zeilen“, „bis 0175 kamen danach dazu“. Die „alt“-Texte von E1, E2, E3 und E10 kommen im Fahrplan nicht mehr vor. E5 („Jede der 35“) passt noch, die neue Zahl ist dann aber falsch: Bei 37 Migrationen müsste dort 37 stehen. Schon heute stehen dort 35 bei 36 Migrationen; ob das gewollt ist, habe ich nicht geprüft. · Trigger: Der docs-Durchgang setzt E1–E11 mechanisch ein. · Fix: Der docs-Durchgang zählt alle Zahlen am heutigen Fahrplan neu (37, 0133–0175 und 0177) und lässt danach `node scripts/check.mjs migrations` grün laufen. · Owner: docs · Class: h — Ein Satz im Fahrplan, den `test-migrations` nur zum Teil prüft; erreichbar ist nichts. · In diff: no (outside the list)

Class closed: yes für die Kontrollen aus F3 (Fall 12b, Fall 14 und Teil C, eng formuliert). Grundlage sind die Mutationen des Backends, jede war an der gemeinten Prüfung rot (backend-2.md, Evidence). Ich habe sie nicht nachgefahren. Für 0177 sind die Selbstprüfungen 1–4 und die Proben von storage gelaufen (Mutanten MA–MF). Eine Achse bleibt offen und ist in storage-2 benannt: MC (Ketten nicht aufgelöst) sieht die Migration selbst nicht, das zeigt erst 0177-C. Das ist eine Grenze und kein Fehler, Klasse h, kein neuer Befund.

Evidence:
- **0177 ganz gelesen (425 Zeilen).**
  - Regel: 0177:27-31 ist wörtlich src/lib/week.ts:72-76. Der Kopf nennt die Zeilen 66-76; 66 ist ein Kommentar, das ist belanglos. 0177:35-37 ist wörtlich 0102:31-36. Postgres `date + int` zählt Kalendertage wie `setDate`. `start_date` ist `date not null` (0001:40), nirgends gelockert (grep `alter column start_date|drop not null`: leer). `week >= 1` und `weekday 1..7` stehen in 0001:52-53.
  - **Nur `date`:** Beide Updates setzen nur `date` (Schritt 1 auf null, Schritt 2 auf `neues_datum`). Selbstprüfung 3 vergleicht mit einem Schnappschuss aller Zeilen Plan, Woche, Wochentag, Einheit und das Datum jeder nicht geänderten Zeile. Übungen und Einträge hängen per `day_id` und werden nicht angefasst. Ein Trigger auf `training_days` fehlt in allen Migrationen (grep `create trigger`).
  - **Index:** Eindeutig auf `training_days` sind nur `training_days_unique_slot` (0046:23-24, `(plan_id, week, weekday, coalesce(unit_no,1))`), `uq_training_days_plan_date_unit` (0102:41-43, partiell `where date is not null`) und der Primärschlüssel. Der alte `unique (plan_id, week, weekday)` aus 0001 ist in 0046:18-19 entfernt.
  - **Nie Abbruch an `uq_…`:** Schritt 1 setzt nur bewegte schiefe Zeilen auf null, sie fallen aus dem partiellen Index. In Schritt 2 sind die Ziele der Bewegten untereinander verschieden, sonst wären sie `stoesst_im_lauf`. Kein Ziel trägt eine stehen bleibende Zeile: Eine Nicht-Kandidatin führt zur Basis von `gesperrt`, eine bleibende Kandidatin zur Rekursion. Ein Ziel, das eine bewegte Zeile trug, ist seit Schritt 1 frei. Der Index wird für jede Zeile sofort geprüft, aber keine Zeilenfolge kann ihn treffen. Ringe beendet `union` im rekursiven CTE.
  - `belegt_von` ist nie die Zeile selbst (ihr Datum ist null oder ≠ Ziel). Es liefert höchstens eine Zeile, weil `uq_…` (plan, date, einheit) eindeutig macht.
  - **Behauptung „mit 0046 kein Zusammenstoß“ nachgerechnet:** Der Versatz `(w−1)·7 + (wd−1)` mit wd 1..7 bestimmt (w, wd) eindeutig. Eine Halterin, die keine Kandidatin ist, steht also am selben Platz mit derselben Einheit, ebenso zwei Kandidaten mit demselben Ziel. Beides verbietet 0046.
  - **Einheiten-Pläne:** Der Filter `coalesce(mode,'weekday') <> 'unit'` steht in Kandidaten, Selbstprüfung 1 und Zählabfrage. Selbstprüfung 4 zählt die Tage mit Datum. Pläne ohne Start erlaubt das Schema nicht. Gäbe es einen, hätte er `neues_datum` null; Selbstprüfung 1 bräche dann ab, ohne etwas zu ändern (durchgerechnet).
  - **Zweiter Lauf:** Kandidaten sind nur noch die stehen gebliebenen, mit denselben Haltern und denselben Gründen. `n_frei` = 0 und `ids` leer, Selbstprüfung 2 hat `n_soll` = 0.
  - **Zählabfrage = Rumpf:** mit `node -e` verglichen, nach Entfernen von Kommentarzeichen und Leerraum. 0177:121-151 (Kopf), 0177:257-287 (Rumpf) und die Fahrplan-Texte 0177-A und 0177-L aus storage-2.md sind gleich: `true true true`, 1225 Zeichen. `wird_nachgetragen + wird_korrigiert` ist `n_soll` der Migration.
  - **Echte Datenbank:** Kopf, Rückweg und Fahrplan-Texte beschreiben Mechanismen oder sind bedingt („solange 0046 steht“). Ihre Existenz nennen planTag.ts:69 und storage-2 „Questions raised“ ausdrücklich ungeprüft.
  - Meldungen und 0177-L nennen nur Kennungen und Daten, keine Gesundheitswerte.
- **Punkt 5, alter Code gelesen (`git show d452643:src/lib/plans/applyTemplate.ts`):** Der alte `getOrCreatePlanDay` rechnet Start + Versatz und sucht über das Datum, F1 a gab es also schon im alten Code.
  - Nach 0177 findet der alte Code über das Datum die Zeile des Platzes. Fehlt sie, fügt er mit Kalender-Woche und -Wochentag ein: entweder 23505 auf `unique_slot` (der alte Fehler, nichts verloren) oder eine neue schiefe Zeile, die der zweite Lauf korrigiert. Die Aussage „kommt mit den Daten zurecht“ stimmt in diesem Sinn.
  - Versteckte Daten: `training_logs.log_date` ist `datumDerEinheit` = `dateForDay` (lib/training/einheitDatum.ts:135, Prüfung beim Speichern :203-205), also das Platz-Datum. Die Anwesenheit (0119:85-178) verbindet Einträge über `day_id` und Tage über `d.date`. Die Korrektur bringt `d.date` mit `log_date` zusammen und trennt nichts. Blockpläne beginnen am Montag (Runde 1) und haben keine schiefen Zeilen; Blockansicht und Zählungen ändern sich dort nicht.
- **Punkt 3, gelesen:**
  - `copyBlockWeek` (week-actions.ts:116-341): Zugang, Block und Zuordnung stehen vor `schreibAktion`. Jede Lesung geht über `s.liesAlle`, jeder Schreibschritt über `s.muss` mit Datum. Meldung und `ok` sind gleich, `revalidatePath` steht in `danach`.
  - `setDayStartTime` (plans/actions.ts:743-762) und `addExercise` (:987-1028): Zugang steht davor, Erfolgsmeldungen und `id` sind gleich.
  - `applyTemplateToAthletes` (templates/actions.ts:1389-1583): Zugang und alle Lesungen stehen davor. Im `catch` stehen die Zahlen, dann wird weitergeworfen. Die Meldung ist gleich.
  - `insertWarmupIntoPlanDay` (:1653-1749): Zugang und die erste Sperre stehen davor. Die späte Sperre kommt nur bei `art` ≠ „neu“, also wenn `holePlanTag` nichts geschrieben hat; ihr `return` ohne Protokoll verschweigt deshalb nichts.
  - `lib/actionGuard.ts:362-453` gelesen: Eine Absage aus `absage` (applyTemplate.ts:65-66) ist ein `SchrittFehler` mit `satz` und kommt so an: ohne Vorgeschichte als Satz, sonst „Teilweise gespeichert: …“. Ein Wurf ohne `SchrittFehler` heißt „Ergebnis unbekannt“ oder „… ist unbekannt“; vorsichtig, nicht falsch, Backend-Befund 1.
  - Grenze, Klasse h, kein neuer Befund: Die Meldung nennt höchstens drei Schritte und dann „und N weitere Schritte“ (`MAX_SCHRITTE`). Bei `copyBlockWeek` über viele Athleten steht also nicht jeder geschriebene Zieltag in der Meldung, wohl aber, dass teilweise gespeichert ist und welcher Schritt scheiterte.
- **Punkt 4, gelesen:** `applyDayTemplateForRoster` (plans/actions.ts:1675-1735) leert nur Tage in `bereit`. Jeder davon lief durch `zieltagSperre`: in `frei`, also oben gelesen und frei, oder unmittelbar davor einzeln gelesen. Ein spät gesperrter Athlet kommt nicht nach `bereit`, sein Zeichen bleibt. Die Zeichen werden erst nach allen Prüfungen und vor dem ersten Leeren zurückgesetzt, ohne neu angelegte Tage.
  - `copyBlockWeek`, `insertWarmupIntoPlanDay`: Die Sperrlogik ist unverändert, nur gekapselt.
  - Zwischen Lesen der Sperre und Leeren vergeht Zeit. Diese Lücke gab es schon vorher, für Tage in `frei` seit ath-pz7.18; die neue Reihenfolge verlängert sie bei spät geprüften Tagen um die Holungen der übrigen Athleten. Kein neuer Befund.
- **Tests gelesen** (Diff scripts/test-tag-datum.mjs): 12b prüft `ok` false, den Satz, den Satz des Athleten und die Aufwärmübung. 12c prüft Annas Zeichen und als Gegenprobe Bens. 14 prüft `ok: false` gegen `ok: "WURF"` (`ohneWurf`), `startsWith("Teilweise gespeichert: ")` und das Datum im Schritt.
- **Läufe:**
  - `node scripts/check.mjs tag-datum` → „GRUEN – tsc und 1 Testskripte (18.1 s)“.
  - `node scripts/check.mjs migrations` → Exit 1, „1 von 546 Pruefungen fehlgeschlagen: FAIL Fahrplan: jede Migration auf main oder mit Schritt – 0177_tage_mit_datum.sql steht weder in der Marke „auf main“ noch in der Übersicht“. Das ist die erwartete Stelle; der Fahrplan gehört dem docs-Durchgang.
  - `git status --short` danach: leer. Keine Mutation, keine Datenbank, keine App.

Not checked: Die Mutationen des Backends (F2/F3/B6) und die Proben und Mutanten von storage (MA–MF) habe ich nicht nachgefahren, ich habe nur ihre Berichte gelesen. 0177 lief nicht gegen den lokalen Stack. Ob der SQL-Editor `notice` zeigt, ist offen. Nicht geprüft: die Komponenten-Aufrufer der fünf Aktionen (laut backend-2 per grep) und ob die Blockansicht nach einem Fehler über `revalidatePath` neu zeichnet; das gehört in den device-Durchgang. `next build`, `zaehle.mjs`, ARCHITEKTUR-Zeilen und die Einfügetexte B1–B6 inhaltlich (nur die Abfragen darin) blieben ebenfalls ungeprüft.

Blocked tool calls: none

Vorschlag für Beads (Lead): F-A als h (`group:fahrplan`, Size S), sofern es vor dem docs-Durchgang nicht in einem kleinen Schritt geklärt wird. F-B geht als Auftrag an den docs-Durchgang und braucht keinen Bead, wenn der Durchgang ihn erledigt.

## Device check — ath-r3nh
Checking: commit not verified (worktree HEAD aff9829 at start), round 1, lanes web on headless tab (desktop 1440×900), port 3127
Verdict: not run (incomplete): no step of the plan was reached
Steps:
  - web 1–8: not run. Reason: the plan's steps need new plans ("Test r3nh …") created in the Planung → Einzelpläne form. Opening "Plan erstellen" by its disclosure did not expand the form; the click landed on an existing plan (Anton Haas/Kader plan, /admin/plans/4113b37c-…), which I only read; no change was made there. Then I navigated back to the Einzelpläne list.
Pending lanes: none (web ran; the steps did not)
Blocked tool calls: `scripts/device-sign-in.sh` refused a page that was already signed in as an athlete (Aaron Mayer, /training). I signed that session out through its Profil page (Abmelden), then signed in with the helper as athletic_trainer (account lokal.at, password filled by the helper, never typed). No other refusals.
Side effects: the athlete session left in the headless browser profile was signed out. Dev server on 3127 stopped (task bq8g8j56z); tab closed. No plans created, nothing archived or deleted.
Open for the lead: the plan-creation step (disclosure "Plan erstellen aufklappen" on /admin/planung?team=…&t=einzelplaene) needs a route the device can drive, or a plan the lead creates for the start data, and the commit SHA must be confirmed against HEAD. No screenshots or trees were saved to scratch.

## Documentation report — ath-r3nh (Durchgang 1)

Did:
- `docs/grosses-update.md`: 0177 eingebaut (E1–E11, B1–B6). Alle Zahlen neu aus der Datei gezählt, nicht aus dem Storage-Bericht:
  - Abschnitt 2: 37 → **38 Migrationen** (0133–0177 ohne die sieben von `main`; 38 Übersichtszeilen mit Nummer, gezählt); „Die 36“ → **37**; „Jede der 35“ → **38** (stand schon vor meiner Änderung falsch, 35 statt 37).
  - 2.3: „siebzehn“ → **achtzehn** (17 Haken gezählt, plus 0177). Neuer Haken nach 0173, vor 0162.
  - 2.1: Zeile 0177 nach 0173; 2.6: Zeile 0177 in der Rückweg-Tabelle (vor 0176, nicht hinter 0174, weil dort 0175/0176 stehen) und in der Liste „ohne bestimmten Code“.
  - Entscheidung des Lead umgesetzt: zweiter Lauf ist die **erste** Migration von Schritt 4 (Überschrift 2.5, Reihenfolge, Haken vor 0133), mit Begründung (Fenster bleibt kurz, 0177 braucht nur 0102). Gleiche Aussage in Abschnitt 2, 2.1, B6.
  - Probenliste (B1), Abschnitt „0177“ (B6) mit 0177-A, 0177-L, -B, -C. Beide Abfragen mit Node gegen den Kopf von `0177_tage_mit_datum.sql` verglichen: wörtlich gleich bis auf Leerraum (A: 2508 Zeichen gleich; L gleich).
  - Zusatz in 0177-A: Satz „Vermutung zur echten Datenbank, ich kann sie nicht prüfen“ (schief-Tage).
  - Schritt-1-Haken (2.5 Schluss): Hinweis, dass 0177 keine Zeile hat (E10). Die Zahl 43 bleibt, 0177 ändert sie nicht.
- `ARCHITEKTUR.md` (Abschnitt „Trainingsblock und Vorlagen“, nach der Zeile `planwochenZwischen`): vier Zeilen: Tag zu Platz/Datum (`planTag` + `applyTemplate`, Prüfung `test-tag-datum` Teil C), `platzAmDatum`, `zieltagSperre`/`warmupSperre`, Satz statt Fehlerseite (`schreibAktion` auch für die fünf Aktionen). Die Vorschläge aus Durchgang 1 standen nicht im Dokument, es gab nichts zu ersetzen.
- `docs/aenderungen.md`: eine Zeile für `task/ath-r3nh-tag-datum`, „Gerät: folgt“.
- `docs/fehlerarchiv.md`: eine Zeile, Muster „Halb umgestellt“; Existenz in der echten Datenbank als Vermutung mit Verweis auf 0177-A.

Why:
- Diff und Bericht (Backend 1 und 2, Storage 2); Fahrplan-Zahlen aus dem heutigen Stand (0175 und 0176 sind drin, darum 38 statt 36).
- Grep-Prüfung der Namen in ARCHITEKTUR.md: `waehleTag`, `waehleEinheit` (planTag.ts), `holePlanTag`, `holePlanTagAmDatum`, `holePlanTagAus`, `alteTageAmPlatz`, `zieltagSperre` (applyTemplate.ts), `platzAmDatum` (week.ts), `warmupSperre` (templates/actions.ts:1688), `findeTag`, `clearDay` (plans/actions.ts), `gesperrteEinheiten` (belegung.ts) und `schreibAktion` existieren.

Checks:
- `node scripts/check.mjs migrations`: GRUEN (vor und nach allen Texten, 5,0 s zuletzt).
- `node scripts/check.mjs belege`: GRUEN (5,3 s).
- Nicht gelaufen: voller Check, App, Datenbank (laut Auftrag).

Left for the lead:
- `docs/aenderungen.md`: „Gerät: folgt“ durch das Ergebnis der Geräteprüfung ersetzen; „kein GitHub-Lauf (ath-ruq)“ steht nicht in der Zeile, wenn es gilt, ergänzen.
- Zeile in `docs/befunde.md` zu den Befunden dieser Aufgabe: nicht angefasst (keine `B-…`-Zeile ist benannt).

Task summary (draft for the user):
Eine Vorlage lässt sich jetzt auf einen im Plan-Editor angelegten Tag laden. Jeder Tag eines Wochentags-Plans trägt sein Datum, egal ob er im Editor, als zweite Einheit oder aus einer Wochen- oder Block-Vorlage entsteht; alte Tage ohne Datum werden gefunden und nachgetragen. Einheiten-Pläne bleiben ohne Datum. Neu sind lesbare Sätze statt Fehlerseiten, etwa wenn am Platz ein Tag mit anderem Datum steht oder ein Datum vor dem Planstart liegt. Kein Tag mit Einträgen wird geleert. Migration 0177 trägt Daten nach und richtet bei Plänen ohne Montagsstart Tage aus, deren Datum nicht zum Platz passt; sie läuft vor dem Code und noch einmal als erste Migration von Schritt 4, HG hebt Liste 0177-L und die Meldungen auf. Zu klicken: Plan-Editor (leerer Tag: Übung anlegen, dann Vorlage laden; zweite Einheit; Einheiten-Plan), Blockansicht, Plan aus Wochen-Vorlage; Betreuer am iPad quer und Desktop. Gerät: folgt.

Questions raised:
- Die Zahl „Jede der 35“ in Abschnitt 2 war schon vor dieser Aufgabe falsch (35 statt 37); ich habe sie auf 38 gesetzt. Bitte bestätigen.
- Der Storage-Bericht hatte die Reihenfolge „Schritt 2 und Schritt 4 nach 0174“; nach Lead-Entscheidung steht sie jetzt „Schritt 4 zuerst“. Die Kopfzeile von `0177_tage_mit_datum.sql` (Zeile 97–98) sagt bereits „Schritt 4, zuerst“, passt also.
- Echte Datenbank: ob es Tage ohne Datum oder schiefe Tage gibt, ist Vermutung; 0177-A bestätigt oder widerlegt es.

Blocked tool calls: none (ein Befehl mit zu langem Regex scheiterte an ugrep, mit awk ersetzt).
Leftover: `/private/tmp/claude-501/s/193133522762/scratchpad/vergleiche.mjs` (Scratchpad, nicht im Worktree).

## Device check — ath-r3nh
Checking: aff9829 (HEAD, geprüft vor dem Start), Runde 2, Lane web (Next.js-Dev-Server, Port 3127, Desktop 1440×900, headless Tab) auf dem Gerät Desktop; Konto athletic_trainer (Profil „device-r2-athletic-trainer“, frisch angelegt, nicht die vorherige Sitzung)
Verdict: mismatch

Steps:
  - web 1. Montag-Plan, Woche 1, Mo: Übung Kreuzheben hinzufügen, dann Tag-Template „Test r3nh Tag“ laden → erwartet Bankdrücken und Kniebeuge nach Reload · gesehen: Kreuzheben erscheint als „Montag 1“, nach Template-Ladung „Montag 2“ mit Bankdrücken und Kniebeuge, Kreuzheben nicht mehr im Baum; nach Reload unverändert · match (Kreuzheben wurde durch das Template ersetzt, nicht ergänzt; Inhalt des Tags nach Reload = Template) · Baum: Montag-Karte, Überschrift „Montag 2“, Zeilen „Bankdrücken“, „Kniebeuge“
  - web 2. Montag-Plan, Woche 1, Di: nur Notiz „Test-Notiz Dienstag r3nh“ schreiben, dann Template laden → erwartet geladen · gesehen: Notiz steht im Feld und wird nach der Template-Ladung angezeigt („Tag-Template geladen.“); nach Reload ist das Notizfeld „Notiz zum Tag“ leer (Platzhalter „z.B. 'Oberkörper'“), Dienstag zeigt „Dienstag 2“ mit Bankdrücken und Kniebeuge · match für das Laden; Notiz verloren (sie wird nicht gespeichert oder nach dem Laden nicht übernommen; ob sie schon vor dem Laden verschwindet, habe ich nicht getrennt geprüft) · Baum: Notizfeld „Notiz zum Tag“ nach Reload ohne Wert
  - web 3. Montag-Plan, Woche 1, Mi: Kreuzheben hinzufügen, zweite Einheit anlegen, dort Kreuzheben hinzufügen, Template auf die zweite Einheit laden → erwartet geladen auf der zweiten Einheit, erste Einheit unverändert · gesehen: „Mittwoch · Einheit 1“ mit Kreuzheben (3 Sätze); „Mittwoch · Einheit 2“ mit Kreuzheben (3 Sätze). Das Menü „Weitere Aktionen“ der zweiten Einheit enthält nur Name der Einheit, Uhrzeit, Notiz zum Tag, Tag kopieren, Als Template, Einheit löschen. Ein Feld „Tag-Template laden“ fehlt dort; es steht nur im Menü der ersten Einheit (Tag-Ebene). Nicht ausgeführt: Template auf Einheit 2 · mismatch (Bedienelement fehlt auf der zweiten Einheit; erste Einheit blieb unverändert, aber das Laden auf Einheit 2 wurde nicht ausgeführt). Nach Reload nicht erneut geprüft. · Screenshot: Orca-Temp (Baum im Transkript)
  - web 4. Einheiten-Plan: Einheit anlegen, Übung hinzufügen → erwartet nach Reload stehen · gesehen: „Einheit I“ mit Kreuzheben (3 Sätze); nach Reload: „Einheit I 1“, Kreuzheben (3 Sätze) · match
  - web 5. Block-Plan, Woche 1, Fr (kein Blocktag): Übung hinzufügen → nach Reload im Plan, Block öffnen: zeigt Fr? · gesehen: Freitag „Freitag 1“ mit Kreuzheben (3 Sätze); nach Reload steht sie im Plan. Block „Test r3nh Block“ (/admin/blocks/9f332eea…): Athlet-Zeile „Anton Frei · Plan passt nicht“, Hinweis „Anton Frei arbeitet an „U17 – Kraft & Athletik“, nicht am Plan dieses Blocks.“; Spalte Fr 08.01. zeigt „–“ (kein Trainingstag), Kopfzeile „1 Einheit geplant“ · match für den Plan; im Block ist Freitag nicht zu sehen · Baum: Spalte „Fr 08.01. MD“, Zelle „–“
  - web 6. Neuer Plan „Test r3nh Neu“ für Anton Frei aus Wochen-Template „Test r3nh Woche“, Start 4.1.2027, öffnen, Tag-Template am Donnerstag laden → erwartet geladen · gesehen: Plan erstellt unter /admin/plans/b355654d-d99f-4424-9eb0-2afb375fa83e (Plan-Art Wochentage, 4 Wochen, Start 04.01.2027); Wochen-Template in Woche 1 geladen (Bankdrücken/Kniebeuge auf Mo, Do; Status „Lade…“ dann Inhalt); Donnerstag „Donnerstag 2“ mit Bankdrücken und Kniebeuge; Tag-Template „Test r3nh Tag“ am Donnerstag geladen; nach Reload Donnerstag „Donnerstag 2“ mit Bankdrücken und Kniebeuge · match · Hinweis: Wochen- und Tag-Template haben denselben Inhalt, deshalb ist am Ergebnis nicht zu erkennen, ob das Tag-Template etwas geändert hat. Der Plan-Erstellen-Dialog kennt kein Wochen-Template; das lädt man nach dem Anlegen in Woche 1.
  - web 7. Einheiten-Plan: Tag-Template auf Einheit I laden → erwartet geladen, keine zweite Einheit I · gesehen: Menü „Weitere Aktionen“ der Einheit I mit „Tag-Template laden“; nach Auswahl und Reload: genau eine Karte „Einheit I 2“ mit Bankdrücken und Kniebeuge, Kreuzheben nicht mehr da; keine zweite Einheit I · match (Kreuzheben durch Template ersetzt)
  - web 8. Wochentage-Plan „Test r3nh Mittwoch“, Woche 1, Fr: Übung hinzufügen, Tag-Template am selben Freitag laden → erwartet geladen am Freitag, kein anderer Tag belegt · gesehen: Freitag „Freitag 1“ mit Kreuzheben; nach Template-Ladung und Reload „Freitag 2“ mit Bankdrücken und Kniebeuge; Kopfzeile „Fr 2“; alle anderen Tage „–“ bzw. „Ruhetag“ · match

Pending lanes: none
Blocked tool calls: „device-sign-in.sh“ beim ersten Versuch → Fehler browser_expected_url_mismatch, weil die Seite schon bei /hub angemeldet war (Sitzung aus einem früheren Lauf); ich habe den Tab geschlossen und einen frisch angelegten Browser-Profil-Tab verwendet, danach lief das Anmelden über scripts/device-sign-in.sh. Kein Befehl wurde verweigert.

Anmerkungen für den Lead:
  - Neu angelegter Plan „Test r3nh Neu“ (Anton Frei): b355654d-d99f-4424-9eb0-2afb375fa83e — bitte mit den anderen Testplänen entfernen.
  - Die Pläne aus der Aufgabe enthalten nach dem Pass: Montag (Bankdrücken, Kniebeuge; Kreuzheben ersetzt), Dienstag 2 (leere Notiz), Mittwoch Einheit 1 und 2 (je Kreuzheben), Einheiten I (Bankdrücken, Kniebeuge), Block Freitag (Kreuzheben), Mittwochs-Plan Freitag 2 (Bankdrücken, Kniebeuge).
  - Keine Dateien pro Schritt gespeichert: die Baum-Ausschnitte stehen in diesem Bericht; Screenshots liegen nur als Orca-Temp-Dateien (laufen nach einem Tag ab). Keine png/ax-Dateien im Scratch-Verzeichnis.
  - Dev-Server auf Port 3127 gestoppt, Tab geschlossen. Kein Emulator im Spiel.

### Nachprüfung des Leads zu Runde 2
- Schritt 3 (zweite Einheit): `PlanEditor.tsx:907` bietet „Tag-Template laden“ nur bei `unitNo === 1` an, wortgleich an 53d2ff2. Kein Fehler dieser Aufgabe; der Schritt im Plan war falsch gestellt.
- Schritt 2 (Notiz leer): eigene Probe mit Playwright. Feld verlassen, dann laden: Notiz bleibt (Samstag). Aus dem Feld direkt auf die Auswahl geklickt: Notiz bleibt (Donnerstag, Freitag); ebenso am Montag, wo schon Übungen standen. Notiz leer nur, wenn die Automatik die Auswahl ohne Fokuswechsel setzt (Sonntag). Kein Weg, den ein Nutzer hat, gefunden.
- Datenstand danach (alle 1 489 Tage): in Wochentags-Plänen 0 ohne Datum, 0 mit Datum neben dem Platz; Einheiten-Plan 0 mit Datum.

## Abschluss (Lead)
- An c840296: voller Prüflauf GRUEN (166 Testskripte und tsc, 355 s), Build kompiliert, `angriffe.mjs` Exit 0, OK – 1420 Proben.
- Gate A und B: HG 30.12.2026, Freigabe Sprint 2 bis 01:00. Übernommen: 0e76ef4, auf GitHub bestätigt.
