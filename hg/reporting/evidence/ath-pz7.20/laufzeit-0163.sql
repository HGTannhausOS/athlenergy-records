-- Testblock wie in ath-pz7.18 (probe-0157.sql), nur in der Transaktion:
-- Der Demobestand hat keinen Block. Ein Block ueber alle Plaene, alle Tage
-- datiert, 8 Wochen ab Montag 2026-11-30; Woche 5, Tag 1 ist 2026-12-28.
-- Dazu ein paar Saetze und Notizen, damit has_logs aus allen Quellen kommt.
insert into training_blocks(id, team_id, title, start_date, weeks_count)
select '00000000-0000-0000-0000-0000000001b2', id, 'Probe 0163', '2026-11-30', 8 from teams order by name limit 1;
update training_plans set block_id = '00000000-0000-0000-0000-0000000001b2';
update training_days set date = '2026-11-30'::date + (week - 1) * 7 + (weekday - 1);
insert into training_logs(player_id, training_exercise_id, log_date, set_nr, reps)
select p.player_id, e.id, d.date, 1, 5
from training_exercises e join training_days d on d.id = e.day_id join training_plans p on p.id = d.plan_id
where d.week = 2 and d.weekday = 3 and not e.is_warmup;
insert into training_notes(player_id, training_exercise_id, log_date, note)
select p.player_id, e.id, d.date, 'Probe'
from training_exercises e join training_days d on d.id = e.day_id join training_plans p on p.id = d.plan_id
where d.week = 3 and d.weekday = 2 and not e.is_warmup;
analyze training_days; analyze training_plans;
select 'TESTBLOCK tage=' || count(*) from training_days d join training_plans p on p.id = d.plan_id where p.block_id = '00000000-0000-0000-0000-0000000001b2';

create function pg_temp.bwc_0157(
  p_block uuid,
  p_from  date,
  p_to    date
)
returns table (
  player_id      uuid,
  day_date       date,
  unit_no        int,
  exercise_count int,
  warmup_count   int,
  has_logs       boolean,
  template_id    uuid,
  unit_label     text
)
language sql
stable
security invoker
set search_path = public
as $$
  select
    p.player_id,
    d.date                                                        as day_date,
    coalesce(d.unit_no, 1)                                        as unit_no,
    count(distinct e.id) filter (where not e.is_warmup)::int       as exercise_count,
    count(distinct e.id) filter (where e.is_warmup)::int           as warmup_count,
    -- Erfasst (ath-pz7.18): Satz an irgendeiner Zeile des Tages, auch
    -- Warm-up; Notiz mit Text an einer Zeile des Tages; Einheit des Tages mit
    -- Anstrengung oder Dauer > 0 (Bedingung woertlich aus 0146).
    bool_or(
      exists (select 1 from public.training_logs l
              where l.training_exercise_id = e.id)
      or exists (select 1 from public.training_notes n
                 where n.training_exercise_id = e.id and n.note <> '')
      or exists (select 1 from public.training_sessions s
                 where s.day_id = d.id
                   and (s.session_rpe is not null or s.duration_min > 0))
    )                                                             as has_logs,
    d.template_id,
    d.unit_label
  from public.training_days d
  join public.training_plans p on p.id = d.plan_id
  left join public.training_exercises e on e.day_id = d.id
  where p.block_id = p_block
    and d.date between p_from and p_to
  group by p.player_id, d.date, coalesce(d.unit_no, 1), d.template_id, d.unit_label
$$;
grant execute on function pg_temp.bwc_0157(uuid, date, date) to authenticated;
select 'MD5 alt ' || md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) from pg_proc where proname = 'bwc_0157';
select set_config('request.jwt.claims', json_build_object('sub', (select id from profiles where role = 'athletic_trainer' order by id limit 1), 'role', 'authenticated')::text, true);
set local role authenticated;

do $m$
declare t0 timestamptz; i int; ms_alt numeric[] := '{}'; ms_neu numeric[] := '{}'; z_alt int; z_neu int; z_beg int;
begin
  perform count(*) from pg_temp.bwc_0157('00000000-0000-0000-0000-0000000001b2', '2026-11-30', '2027-01-24');
  perform count(*) from public.block_week_cells('00000000-0000-0000-0000-0000000001b2', '2026-11-30', '2027-01-24');
  for i in 1..15 loop
    t0 := clock_timestamp();
    select count(*) into z_alt from pg_temp.bwc_0157('00000000-0000-0000-0000-0000000001b2', '2026-11-30', '2027-01-24');
    ms_alt := ms_alt || round(extract(epoch from clock_timestamp() - t0) * 1000, 2);
    t0 := clock_timestamp();
    select count(*), count(*) filter (where begonnen) into z_neu, z_beg from public.block_week_cells('00000000-0000-0000-0000-0000000001b2', '2026-11-30', '2027-01-24');
    ms_neu := ms_neu || round(extract(epoch from clock_timestamp() - t0) * 1000, 2);
  end loop;
  raise notice 'LAUFZEIT ohne Beginne | Zellen alt % neu %, begonnen % | alt Median % ms (min %, max %) | neu Median % ms (min %, max %)', z_alt, z_neu, z_beg,
    (select x from unnest(ms_alt) x order by x offset 7 limit 1), (select min(x) from unnest(ms_alt) x), (select max(x) from unnest(ms_alt) x),
    (select x from unnest(ms_neu) x order by x offset 7 limit 1), (select min(x) from unnest(ms_neu) x), (select max(x) from unnest(ms_neu) x);
end
$m$;
reset role;
-- Beginne an allen Uebungen ohne Warm-up der Tage von heute (Woche 5, Tag 1) und der Tage der Woche 5
insert into training_starts(training_exercise_id, player_id)
select e.id, p.player_id from training_exercises e join training_days d on d.id = e.day_id join training_plans p on p.id = d.plan_id
 where d.week = 5 and not e.is_warmup;
analyze training_starts;
select 'BEGINNE ' || count(*) || ', davon heute ' || count(*) filter (where gemeldet_am = (now() at time zone 'Europe/Berlin')::date) from training_starts;
set local role authenticated;

do $m$
declare t0 timestamptz; i int; ms_alt numeric[] := '{}'; ms_neu numeric[] := '{}'; z_alt int; z_neu int; z_beg int;
begin
  perform count(*) from pg_temp.bwc_0157('00000000-0000-0000-0000-0000000001b2', '2026-11-30', '2027-01-24');
  perform count(*) from public.block_week_cells('00000000-0000-0000-0000-0000000001b2', '2026-11-30', '2027-01-24');
  for i in 1..15 loop
    t0 := clock_timestamp();
    select count(*) into z_alt from pg_temp.bwc_0157('00000000-0000-0000-0000-0000000001b2', '2026-11-30', '2027-01-24');
    ms_alt := ms_alt || round(extract(epoch from clock_timestamp() - t0) * 1000, 2);
    t0 := clock_timestamp();
    select count(*), count(*) filter (where begonnen) into z_neu, z_beg from public.block_week_cells('00000000-0000-0000-0000-0000000001b2', '2026-11-30', '2027-01-24');
    ms_neu := ms_neu || round(extract(epoch from clock_timestamp() - t0) * 1000, 2);
  end loop;
  raise notice 'LAUFZEIT mit Beginnen | Zellen alt % neu %, begonnen % | alt Median % ms (min %, max %) | neu Median % ms (min %, max %)', z_alt, z_neu, z_beg,
    (select x from unnest(ms_alt) x order by x offset 7 limit 1), (select min(x) from unnest(ms_alt) x), (select max(x) from unnest(ms_alt) x),
    (select x from unnest(ms_neu) x order by x offset 7 limit 1), (select min(x) from unnest(ms_neu) x), (select max(x) from unnest(ms_neu) x);
end
$m$;
