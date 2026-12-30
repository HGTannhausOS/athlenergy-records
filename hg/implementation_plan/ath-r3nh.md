# Implementation Plan — ath-r3nh

## Task
Legt ein Trainer im Plan-Editor einen Tag von Hand an, lässt sich danach keine Vorlage auf diesen Tag laden. Der Tag wird ohne Datum gespeichert, die Suche nach dem Datum findet ihn nicht.

## Context
- HG 30.12.2026: in Sprint 2 aufgenommen. Am 30.12. lokal belegt: Editor-Tag `date` null, Suche leer, Anlegen 23505 (`training_days_unique_slot`). Derselbe Code steht in `main`.
- Migration 0102: `date` ist die Wahrheit, `week` und `weekday` werden nur daraus abgeleitet. Einheiten-Pläne (`mode = 'unit'`) haben bewusst **kein** Datum.
- Wer Tage anlegt (gelesen an 63ee8ab):
  - ohne `date`, bei Wochentags-Plänen falsch: `getOrCreateDay` in `admin/plans/actions.ts:652` (Notiz, Uhrzeit, Name, Übung, Tag kopieren, Warm-up);
  - ohne `date`, richtig so: `createPlan`, `addUnit`, `addUnitWeek`, `lib/rollingPlan` (nur Einheiten-Pläne);
  - mit `date`: `lib/plans/applyTemplate.getOrCreatePlanDayByDate`, `admin/blocks/actions.ensurePlanDays`.
- Wer über `date` sucht: dieselben zwei, `admin/blocks/actions.ts:2240`, `lib/blocks/belegung.ts:600`, die Blockansicht (`block_week_cells`). Ein Editor-Tag ohne Datum fehlt also vermutlich auch in der Blockansicht.
- `createPlan` legt den Start von Wochentags-Plänen auf den Montag. Ob andere Wege (`templates/actions`, `blocks/actions`) das auch tun, ist zu lesen: Die Umrechnung in `getOrCreatePlanDay` setzt einen Montag voraus.
- Vermutung zu echten Daten, ungeprüft: Es gibt Tage ohne Datum seit 0102. Zählabfrage (nur lesend): `select count(*) from training_days d join training_plans p on p.id = d.plan_id where d.date is null and coalesce(p.mode,'weekday') <> 'unit';`

## Overall goal
Jeder Tag eines Wochentags-Plans trägt sein Datum, egal wo er angelegt wird. Alte Tage ohne Datum werden gefunden statt doppelt angelegt.

## Agent tasks
### Frontend
not needed for this task
### Backend
- Ein Weg legt Tage an: `getOrCreateDay` (plans) ruft für Wochentags-Pläne die Funktion in `lib/plans/applyTemplate`; für Einheiten-Pläne bleibt es bei Woche und Nummer ohne Datum.
- Suche über das Datum mit Rückfall: Kein Tag mit diesem Datum, aber einer desselben Plans mit passender Woche, passendem Wochentag und passender Einheit **und `date` null** → diesen nehmen und sein Datum nachtragen. Nie einen Tag mit einem anderen Datum. Gilt auch in `ensurePlanDays`.
- Einheiten-Pläne bekommen nie ein Datum.
- Ein Lesefehler bricht ab, er heißt nicht „kein Tag“.
- Tests mit kaputten Fassungen: Editor-Tag, dann Vorlage; Tag ohne Datum aus alter Zeit; zweite Einheit; Einheiten-Plan.
### Storage
Migration **nur**, wenn backend zeigt, dass der Rückfall nicht reicht (Leser, die alte Tage nicht finden, etwa die Blockansicht). Dann 0177: `date` für Wochentags-Pläne nachtragen wie 0102, mit Zählabfrage und Rückweg. Entscheidung des Leads nach dem Backend-Bericht.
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
  5. Der in 1 angelegte Tag steht in der Blockansicht, wenn der Plan zu einem Block gehört.
### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/grosses-update.md` (Zählabfrage).

## Controls per layer
- **Regel und Aktionen:** Testskript mit Attrappe, die `training_days_unique_slot` und den Datums-Index nachbildet; je Fall eine kaputte Fassung.
- **Datenbank:** ein Lauf gegen den lokalen Stack mit Wegwerf-Plan (vorher 23505, nachher geladen).

## Sequencing
backend → (storage, falls nötig) → critical → device → docs. Berührt `admin/plans/actions.ts` und `lib/plans/applyTemplate.ts`, sonst niemand in diesem Sprint.

## Acceptance criteria
- [ ] Eine Vorlage lässt sich auf jeden im Editor angelegten Tag laden.
- [ ] Kein Weg legt für einen Wochentags-Plan einen Tag ohne Datum an.
- [ ] Alte Tage ohne Datum werden gefunden, nicht verdoppelt.

## Gate A decisions
HG 30.12.2026: „Yes darfst du“ zu „Darf ich die 7 offenen Aufgaben aus Sprint 2 bis 01:00 ohne weitere Rückfrage nach geprüftem Plan bauen, nach `entwicklung` übernehmen und hochladen?“
