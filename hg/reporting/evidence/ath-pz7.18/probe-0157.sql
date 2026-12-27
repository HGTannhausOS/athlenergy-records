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

-- ---------- Die Fassung aus 0127, woertlich
create function pg_temp.alt(p_block uuid, p_from date, p_to date)
returns table (player_id uuid, day_date date, unit_no int, exercise_count int, warmup_count int,
               has_logs boolean, template_id uuid, unit_label text)
language sql stable security invoker set search_path = public
as $$
  select
    p.player_id,
    d.date                                                        as day_date,
    coalesce(d.unit_no, 1)                                        as unit_no,
    count(distinct e.id) filter (where not e.is_warmup)::int       as exercise_count,
    count(distinct e.id) filter (where e.is_warmup)::int           as warmup_count,
    count(l.id) filter (where not e.is_warmup) > 0                 as has_logs,
    d.template_id,
    d.unit_label
  from public.training_days d
  join public.training_plans p on p.id = d.plan_id
  left join public.training_exercises e on e.day_id = d.id
  left join public.training_logs l on l.training_exercise_id = e.id
  where p.block_id = p_block
    and d.date between p_from and p_to
  group by p.player_id, d.date, coalesce(d.unit_no, 1), d.template_id, d.unit_label
$$;
grant execute on function pg_temp.alt(uuid, date, date) to authenticated;

-- Referenz, anders gebaut: je Plantag drei Flags, dann je Zelle bool_or.
create temp view referenz as
select p.player_id, d.date as day_date, coalesce(d.unit_no, 1) as unit_no, d.template_id, d.unit_label,
       bool_or(
         d.id in (select e.day_id from training_exercises e join training_logs l on l.training_exercise_id = e.id)
         or d.id in (select s.day_id from training_sessions s where s.duration_min > 0 or s.session_rpe is not null)
         or d.id in (select e.day_id from training_exercises e join training_notes n on n.training_exercise_id = e.id where n.note <> '')
       ) as erfasst
from training_days d join training_plans p on p.id = d.plan_id
where p.block_id = '00000000-0000-0000-0000-0000000001b1' and d.date is not null
group by 1, 2, 3, 4, 5;

create temp table a as select * from pg_temp.alt('00000000-0000-0000-0000-0000000001b1', '2026-11-02', '2026-12-31');
create temp table n as select * from public.block_week_cells('00000000-0000-0000-0000-0000000001b1', '2026-11-02', '2026-12-31');

\echo '=== 1. Zeilen und Zaehler: alt gegen eingespielt (ganzer Block, 8 Wochen)'
-- Schluessel nullsicher: template_id und unit_label sind im Demobestand null.
create temp view paar as
select a.player_id, a.day_date, a.unit_no,
       a.exercise_count as a_ex, n.exercise_count as n_ex, a.warmup_count as a_wu, n.warmup_count as n_wu,
       a.has_logs as a_log, n.has_logs as n_log
from a join n on n.player_id = a.player_id and n.day_date = a.day_date and n.unit_no = a.unit_no
  and n.template_id is not distinct from a.template_id and n.unit_label is not distinct from a.unit_label;
select (select count(*) from a) as zeilen_alt, (select count(*) from n) as zeilen_neu,
       (select count(*) from paar) as paare,
       (select count(*) from (select player_id, day_date, unit_no, template_id, unit_label from a
          except select player_id, day_date, unit_no, template_id, unit_label from n) x) as schluessel_nur_alt,
       (select count(*) from (select player_id, day_date, unit_no, template_id, unit_label from n
          except select player_id, day_date, unit_no, template_id, unit_label from a) x) as schluessel_nur_neu,
       (select count(*) from paar where a_ex <> n_ex or a_wu <> n_wu) as zaehler_anders,
       (select count(*) from paar where a_log and not n_log) as erfasst_weggefallen,
       (select count(*) from paar where not a_log and n_log) as erfasst_dazu,
       (select count(*) from a where has_logs) as erfasst_alt,
       (select count(*) from n where has_logs) as erfasst_neu;

\echo '=== 2. eingespielt gegen Referenz der Regel (je Zelle)'
select count(*) as zellen,
       count(*) filter (where r.erfasst is distinct from n.has_logs) as abweichend
from n join referenz r on r.player_id = n.player_id and r.day_date = n.day_date and r.unit_no = n.unit_no
  and r.template_id is not distinct from n.template_id and r.unit_label is not distinct from n.unit_label;

\echo '=== 3. Faelle'
select f.nr, f.name, f.erwartet,
       a.has_logs as alt, n.has_logs as eingespielt,
       n.exercise_count as uebungen, n.warmup_count as warmup,
       case when n.has_logs is not distinct from f.erwartet then 'ok' else '!!! FALSCH' end as urteil
from fall f
join training_days d on d.id = f.day_id
left join a on a.player_id = f.player_id and a.day_date = d.date and a.unit_no = coalesce(d.unit_no, 1)
left join n on n.player_id = f.player_id and n.day_date = d.date and n.unit_no = coalesce(d.unit_no, 1)
order by f.nr;

\echo '=== 4. als Athletiktrainer (security invoker, Zeilenrechte aktiv)'
select set_config('request.jwt.claims', json_build_object('sub', (select id from profiles where role = 'athletic_trainer' order by id limit 1), 'role', 'authenticated')::text, true);
set local role authenticated;
create temp table n_at as select * from public.block_week_cells('00000000-0000-0000-0000-0000000001b1', '2026-11-02', '2026-12-31');
reset role;
select (select count(*) from n_at) as zeilen_at, (select count(*) from n) as zeilen_postgres,
       (select count(*) from (select * from n except all select * from n_at) x) as nur_postgres,
       (select count(*) from (select * from n_at except all select * from n) x) as nur_at;
\echo '=== 5. als Trainer (nur eigene Mannschaft)'
select set_config('request.jwt.claims', json_build_object('sub', (select id from profiles where role = 'trainer' and team_id is not null order by id limit 1), 'role', 'authenticated')::text, true);
set local role authenticated;
create temp table n_tr as select * from public.block_week_cells('00000000-0000-0000-0000-0000000001b1', '2026-11-02', '2026-12-31');
reset role;
select (select count(*) from n_tr) as zeilen_trainer,
       (select count(*) from n where player_id in (select id from profiles where team_id =
          (select team_id from profiles where role = 'trainer' and team_id is not null order by id limit 1))) as soll_eigene_mannschaft,
       (select count(*) from (select * from n_tr except all select * from n) x) as trainer_sieht_anders,
       (select count(*) from n_tr where player_id not in (select id from profiles where team_id =
          (select team_id from profiles where role = 'trainer' and team_id is not null order by id limit 1))) as fremde_zeilen;

rollback;
