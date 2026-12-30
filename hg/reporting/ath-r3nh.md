# Bericht — ath-r3nh: Vorlage auf im Editor angelegten Tag

Plan: `../implementation_plan/ath-r3nh.md` · Sprint 2 · Freigabe HG 30.12.2026 bis 31.12. 01:00

## Dispatched
- critical: Plan, Runde 1 · dispatch ctx_91159df76b9e · worktree ath-r3nh-tag-datum → concerns, 6 Befunde, alle in den Plan übernommen
- backend: Durchgang 1 · dispatch ctx_1a7c3ce8f9a3 · worktree ath-r3nh-tag-datum → fertig, 882f3f0
- storage: Durchgang 1, 0177 · dispatch ctx_58dbc2945ec9 · worktree ath-r3nh-storage → läuft
- critical: Diff, Runde 1 · dispatch ctx_b97a60b4d9eb · worktree ath-pz7-12-diff-r1 → läuft

## Findings routed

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
