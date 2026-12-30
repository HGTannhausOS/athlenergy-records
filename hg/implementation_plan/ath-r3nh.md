# Implementation Plan — ath-r3nh

## Task
Legt ein Trainer im Plan-Editor einen Tag von Hand an, lässt sich danach keine Vorlage auf diesen Tag laden. Der Tag wird ohne Datum gespeichert, die Suche nach dem Datum findet ihn nicht.

## Context
- HG 30.12.2026: in Sprint 2 aufgenommen. Am 30.12. lokal belegt: Editor-Tag `date` null, Suche leer, Anlegen 23505 (`training_days_unique_slot`). Derselbe Code steht in `main`.
- Migration 0102: `date` ist die Wahrheit, `week` und `weekday` werden nur daraus abgeleitet. Einheiten-Pläne (`mode = 'unit'`) haben bewusst **kein** Datum.
- Wer Tage eines Wochentags-Plans **ohne** `date` anlegt (falsch): `getOrCreateDay` (`admin/plans/actions.ts:652`), `addWeekdayUnit` (dort :867), `createPlansFromWeekTemplate` und `createPlansFromBlockTemplate` (`admin/templates/actions.ts:1909`, `:2349`). Jeder Plan aus einer Wochen- oder Block-Vorlage ist also betroffen.
- Ohne `date`, richtig so (Einheiten-Pläne): `createPlan`, `addUnit`, `addUnitWeek`, `lib/rollingPlan`.
- Mit `date`: `lib/plans/applyTemplate.getOrCreatePlanDayByDate`, `admin/blocks/actions.ensurePlanDays`, der Sammel-Insert `admin/blocks/actions.ts:2215-2240`.
- Leser, die alte Tage ohne Datum heute übersehen: die Blockansicht (`block_week_cells`, `block_day_fill`, 0174; ein Tag mit Einträgen wirkt dort nicht gesperrt), Blockwoche kopieren (Quelle), `adoptPlansIntoBlock`. Startseite und Cockpit rechnen über Start, Woche und Wochentag und übersehen nichts.
- Pläne ohne Montagsstart: 0102 trug Start + Versatz ein (`lib/week.dateForDay`); `getOrCreatePlanDayByDate` schreibt Woche und Wochentag nach Kalender. Beides passt nur beim Montagsstart zusammen. Abfrage (nur lesend): `select count(*) from training_plans where coalesce(mode,'weekday') <> 'unit' and extract(isodow from start_date) <> 1;`
- Vermutung zu echten Daten, ungeprüft: Es gibt Tage ohne Datum seit 0102. Zählabfrage (nur lesend): `select count(*) from training_days d join training_plans p on p.id = d.plan_id where d.date is null and coalesce(p.mode,'weekday') <> 'unit';`

## Overall goal
Jeder Tag eines Wochentags-Plans trägt sein Datum, egal wo er angelegt wird. Alte Tage ohne Datum werden gefunden statt doppelt angelegt.

## Agent tasks
### Frontend
not needed for this task
### Backend
1. **Ein Weg:** Wochentags-Pläne legen Tage nur mit Datum an, alle vier Anleger oben. Woche und Wochentag bleiben dabei der Platz, den der Trainer angetippt hat; das Datum folgt aus `dateForDay` und seiner Umkehrung, nicht aus dem Kalender. Ein Plan mit Start am Mittwoch bekommt die Übung am angetippten Platz.
2. **Einheiten-Pläne nie mit Datum:** `getOrCreatePlanDay` liest `mode` zusammen mit dem Start (keine weitere Runde) und sucht bei `unit` über Woche, Wochentag und Einheit.
3. **Rückfall für alte Tage:** Kein Tag mit diesem Datum, aber einer am selben Platz mit `date` null → diesen nehmen und das Datum nachtragen. Steht am Platz ein Tag mit **anderem** Datum: nicht nehmen, lesbarer Satz statt 23505. Gilt auch für `ensurePlanDays` und den Sammel-Insert.
4. **Kein Eintrag geht verloren:** Jeder Weg, der einen Zieltag leert, prüft die Sperre an genau der Zeile, die er leert, unmittelbar davor (Blockwoche kopieren tut das heute nur für Tage mit Datum). Sätze des Athleten hängen per Cascade an den Übungen.
5. Ein Lesefehler bricht ab, er heißt nicht „kein Tag“.
6. Suchlauf im Testskript: rot, sobald ein Insert in `training_days` ohne `date` außerhalb der Wege für Einheiten-Pläne steht.
### Storage
Migration 0177, Pflicht: Datum wie 0102 nachtragen (nur Wochentags-Pläne), Zählabfrage, Rückweg. Stößt ein Datum mit einem vorhandenen Tag zusammen (`uq_training_days_plan_date_unit`), bleibt die Zeile unverändert und wird gezählt, nichts wird gelöscht oder zusammengelegt. Code und Migration funktionieren in beiden Reihenfolgen.
### Critical
Review depth: standard — jeder Weg, der Tage anlegt oder sucht.
Look at:
- kein zweiter Tag desselben Platzes, kein überschriebener Tag mit Einträgen;
- Einheiten-Pläne unverändert;
- jeder Aufrufer von `getOrCreateDay`.
### Device check
Lanes: web, Port 3127.
Steps:
  1. Plan-Editor, leerer Tag: Übung anlegen, dann Vorlage auf denselben Tag laden → geladen, keine Fehlermeldung.
  2. Leerer Tag: nur Notiz schreiben, dann Vorlage laden → geladen, die Notiz wie bei einem Tag mit Datum behandelt.
  3. Zweite Einheit am Tag → ebenso.
  4. Einheiten-Plan: Einheit anlegen und Übung eintragen → wie vorher.
  5. Blockplan, Wochentag außerhalb der Blocktage: Übung im Editor anlegen → der Tag steht in der Blockansicht.
  6. Plan aus einer Wochen-Vorlage anlegen, dann ein Tag-Template laden → geladen.
  7. Einheiten-Plan: Tag-Template auf Einheit I laden → geladen, keine zweite Einheit I.
### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/grosses-update.md` (Zählabfrage).

## Controls per layer
- **Regel und Aktionen:** Testskript mit Attrappe, die `training_days_unique_slot` und den Datums-Index nachbildet; je Fall eine kaputte Fassung. Die Attrappe bildet beide Indizes nach, mit `coalesce(unit_no,1)`. Fälle: Editor-Tag dann Vorlage; Tag ohne Datum; zweite Einheit; `unit_no` null; Start am Mittwoch; Einheiten-Plan mit Start Donnerstag; Blockwoche auf einen Tag ohne Datum **mit Einträgen** (Einträge bleiben); Platz mit abweichendem Datum.
- **Datenbank:** ein Lauf gegen den lokalen Stack mit Wegwerf-Plan (vorher 23505, nachher geladen). Nach dem Gerätetest ergibt die Zählabfrage aus dem Kontext 0.

## Sequencing
backend und storage gleichzeitig → critical → device → docs. Berührt `admin/plans/`, `admin/templates/`, `admin/blocks/actions.ts`, `week-actions.ts` und `lib/plans/applyTemplate.ts`, sonst niemand in diesem Sprint.

## Acceptance criteria
- [ ] Eine Vorlage lässt sich auf jeden im Editor angelegten Tag laden.
- [ ] Kein Weg legt für einen Wochentags-Plan einen Tag ohne Datum an.
- [ ] Alte Tage ohne Datum werden gefunden, nicht verdoppelt.

## Gate A decisions
HG 30.12.2026: „Yes darfst du“ zu „Darf ich die 7 offenen Aufgaben aus Sprint 2 bis 01:00 ohne weitere Rückfrage nach geprüftem Plan bauen, nach `entwicklung` übernehmen und hochladen?“

critical Plan-Runde 1 (30.12.2026): concerns, 6 Befunde, alle übernommen; die Aufgabe ist damit größer als M.

Nachtrag nach critical Diff-Runde 1 (Lead, 30.12.2026): 0177 richtet auch Tage aus, deren Datum nicht zu Woche und Wochentag passt (nur bei Plänen ohne Montagsstart möglich). Es gilt der Platz, also der Tag, den Trainer und Athlet heute sehen. Zusammenstöße bleiben unverändert und werden gemeldet; altes und neues Datum stehen in der Ausgabe.
