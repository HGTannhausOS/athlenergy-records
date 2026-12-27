-- Probe 0157 (ath-pz7.18, storage). Laeuft als postgres in EINER Transaktion
-- und wird zurueckgerollt. Vergleicht public.block_week_cells (was gerade
-- eingespielt ist) mit pg_temp.alt (Rumpf aus 0127, woertlich) und mit einer
-- unabhaengig gebauten Referenz der Regel je Plantag.
\set ON_ERROR_STOP 1
\pset pager off
begin;

-- ---------- Testblock: der Demobestand hat keinen Block und kaum Tage mit Datum
insert into training_blocks(id, team_id, title, start_date, weeks_count)
select '00000000-0000-0000-0000-0000000001b1', id, 'Probe 0157', '2026-11-02', 8 from teams order by name limit 1;
update training_plans set block_id = '00000000-0000-0000-0000-0000000001b1';
update training_days set date = '2026-11-02'::date + (week - 1) * 7 + (weekday - 1);

-- ---------- Faelle: je ein Plantag eines eigenen Athleten, vorher leer
create temp table fall (nr int, name text, erwartet boolean, day_id uuid, player_id uuid, te uuid, te_warm uuid);
with kandidaten as (
  select distinct on (p.player_id) p.player_id, d.id as day_id,
         (select e.id from training_exercises e where e.day_id = d.id and not e.is_warmup order by e.id limit 1) as te,
         (select e.id from training_exercises e where e.day_id = d.id and e.is_warmup order by e.id limit 1) as te_warm
  from training_days d join training_plans p on p.id = d.plan_id
  where d.week = 6 and d.weekday = 1
    and exists (select 1 from training_exercises e where e.day_id = d.id and e.is_warmup)
    and exists (select 1 from training_exercises e where e.day_id = d.id and not e.is_warmup)
  order by p.player_id, d.id
), nummeriert as (select row_number() over (order by player_id) as nr, * from kandidaten)
insert into fall
select k.nr, f.name, f.erwartet, k.day_id, k.player_id, k.te, k.te_warm
from nummeriert k
join (values
  (1, 'nur Saetze', true),
  (2, 'nur Warm-up-Saetze', true),
  (3, 'nur Dauer', true),
  (4, '0 Minuten ohne Anstrengung', false),
  (5, 'Einheit ohne Dauer und Anstrengung (null, null)', false),
  (6, 'nur Notiz', true),
  (7, 'leere Notiz', false),
  (8, 'nur Warm-up-Haken', false),
  (9, 'nur Anstrengung', true),
  (10, 'nichts', false),
  (11, 'Uebungswahl allein', false)
) as f(nr, name, erwartet) on f.nr = k.nr;

-- Fall 12: Einheit an einem Tag ohne Uebungen (neuer Plantag, Woche 8)
insert into training_days(id, plan_id, week, weekday, date)
select '00000000-0000-0000-0000-0000000001d1', p.id, 8, 2, '2026-11-02'::date + 7 * 7 + 1
from training_plans p where p.player_id = (select player_id from fall where nr = 1);
insert into fall values (12, 'Einheit an einem Tag ohne Uebungen', true, '00000000-0000-0000-0000-0000000001d1',
  (select player_id from fall where nr = 1), null, null);
-- Fall 13: derselbe Tag ohne Uebungen, ohne Einheit -> frei
insert into training_days(id, plan_id, week, weekday, date)
select '00000000-0000-0000-0000-0000000001d2', p.id, 8, 3, '2026-11-02'::date + 7 * 7 + 2
from training_plans p where p.player_id = (select player_id from fall where nr = 1);
insert into fall values (13, 'Tag ohne Uebungen, ohne Einheit', false, '00000000-0000-0000-0000-0000000001d2',
  (select player_id from fall where nr = 1), null, null);

-- Alle Eintraege an den Falltagen weg (der Demobestand hat Einheiten)
delete from training_sessions where day_id in (select day_id from fall);
delete from warmup_completions where day_id in (select day_id from fall);
delete from training_logs where training_exercise_id in (select id from training_exercises where day_id in (select day_id from fall));
delete from training_notes where training_exercise_id in (select id from training_exercises where day_id in (select day_id from fall));
delete from exercise_selections where training_exercise_id in (select id from training_exercises where day_id in (select day_id from fall));

insert into training_logs(player_id, training_exercise_id, log_date, set_nr, reps)
select player_id, te, date '2026-12-07', 1, 5 from fall where nr = 1
union all select player_id, te_warm, date '2026-12-07', 1, 10 from fall where nr = 2;
insert into training_sessions(player_id, day_id, log_date, duration_min, session_rpe)
select player_id, day_id, date '2026-12-07', 45::int, null::numeric from fall where nr = 3
union all select player_id, day_id, date '2026-12-07', 0, null from fall where nr = 4
union all select player_id, day_id, date '2026-12-07', null, null from fall where nr = 5
union all select player_id, day_id, date '2026-12-07', null, 7 from fall where nr = 9
union all select player_id, day_id, date '2026-12-22', 30, null from fall where nr = 12;
insert into training_notes(player_id, training_exercise_id, log_date, note)
select player_id, te, date '2026-12-07', 'Probe' from fall where nr = 6
union all select player_id, te, date '2026-12-07', '' from fall where nr = 7;
insert into warmup_completions(player_id, day_id, log_date, done)
select player_id, day_id, '2026-12-07', true from fall where nr = 8;
insert into exercise_selections(player_id, training_exercise_id, exercise_id)
select f.player_id, f.te, (select id from exercises order by id limit 1) from fall f where nr = 11;


\echo === Zaehlabfrage aus dem Kopf von 0157, unveraendert
select
  count(*)                                               as tage_in_bloecken,
  count(*) filter (where satz_training)                  as bisher_erfasst,
  count(*) filter (where satz or einheit or notiz)       as kuenftig_erfasst,
  count(*) filter (where satz and not satz_training)     as neu_nur_warmup_satz,
  count(*) filter (where einheit and not satz)           as neu_einheit_ohne_satz,
  count(*) filter (where notiz and not satz)             as neu_notiz_ohne_satz,
  count(*) filter (where einheit and not uebung)         as einheit_ohne_uebung,
  count(*) filter (where leere_einheit and not (satz or einheit or notiz)) as nur_leere_einheit_bleibt_frei,
  (select count(*) from pg_proc
    where oid = to_regprocedure('public.block_week_cells(uuid, date, date)')) as funktion_da
from (
  select
    exists (select 1 from public.training_exercises e where e.day_id = d.id) as uebung,
    exists (select 1 from public.training_logs l
            join public.training_exercises e on e.id = l.training_exercise_id
            where e.day_id = d.id and not e.is_warmup) as satz_training,
    exists (select 1 from public.training_logs l
            join public.training_exercises e on e.id = l.training_exercise_id
            where e.day_id = d.id) as satz,
    exists (select 1 from public.training_sessions s where s.day_id = d.id
            and (s.session_rpe is not null or s.duration_min > 0)) as einheit,
    exists (select 1 from public.training_sessions s where s.day_id = d.id
            and not coalesce(s.session_rpe is not null or s.duration_min > 0, false)) as leere_einheit,
    exists (select 1 from public.training_notes n
            join public.training_exercises e on e.id = n.training_exercise_id
            where e.day_id = d.id and n.note <> '') as notiz
  from public.training_days d
  join public.training_plans p on p.id = d.plan_id
  where p.block_id is not null and d.date is not null
) x;
rollback;
