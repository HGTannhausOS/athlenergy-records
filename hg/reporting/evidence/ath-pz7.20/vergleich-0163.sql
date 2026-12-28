-- Unabhaengiger Vergleich 0157 gegen 0163 am Testblock (nach testblock.sql,
-- als postgres, zurueckgerollt): pg_temp.bwc_0157 = Rumpf aus 0157 woertlich
-- (md5 wird ausgegeben); die acht alten Spalten Zeile fuer Zeile, in beiden
-- Richtungen (except all), ohne Beginn, mit Beginnen von heute, mit Beginnen
-- von gestern. `begonnen` gegen eine anders gebaute Referenz je Zelle.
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
select 'MD5 alt ' || md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) from pg_proc where proname = 'bwc_0157';

create temp view alt_v as
  select player_id, day_date, unit_no, exercise_count, warmup_count, has_logs, template_id, unit_label
  from pg_temp.bwc_0157('00000000-0000-0000-0000-0000000001b2', '-infinity', 'infinity');
create temp view neu_v as
  select player_id, day_date, unit_no, exercise_count, warmup_count, has_logs, template_id, unit_label, begonnen
  from public.block_week_cells('00000000-0000-0000-0000-0000000001b2', '-infinity', 'infinity');
create temp view ref_v as
  select distinct p.player_id, d.date as day_date, coalesce(d.unit_no, 1) as unit_no, d.template_id, d.unit_label
  from training_days d join training_plans p on p.id = d.plan_id
  join training_exercises e on e.day_id = d.id
  join training_starts st on st.training_exercise_id = e.id
  where p.block_id = '00000000-0000-0000-0000-0000000001b2'
    and st.gemeldet_am = (now() at time zone 'Europe/Berlin')::date;
create temp view bericht_v as
select 'alt ohne neu ' || (select count(*) from (select * from alt_v except all select player_id, day_date, unit_no, exercise_count, warmup_count, has_logs, template_id, unit_label from neu_v) x)
  || ' | neu ohne alt ' || (select count(*) from (select player_id, day_date, unit_no, exercise_count, warmup_count, has_logs, template_id, unit_label from neu_v except all select * from alt_v) x)
  || ' | Zellen ' || (select count(*) from neu_v)
  || ' | has_logs ' || (select count(*) from neu_v where has_logs)
  || ' | begonnen ' || (select count(*) from neu_v where begonnen)
  || ' | begonnen null ' || (select count(*) from neu_v where begonnen is null)
  || ' | begonnen ohne Referenz ' || (select count(*) from (select player_id, day_date, unit_no, template_id, unit_label from neu_v where begonnen except select * from ref_v) x)
  || ' | Referenz ohne begonnen ' || (select count(*) from (select * from ref_v except select player_id, day_date, unit_no, template_id, unit_label from neu_v where begonnen) x) as zeile;

select 'OHNE BEGINN: ' || zeile from bericht_v;

insert into training_starts(training_exercise_id, player_id)
select e.id, p.player_id from training_exercises e join training_days d on d.id = e.day_id join training_plans p on p.id = d.plan_id
 where d.week = 5 and not e.is_warmup;
select 'MIT BEGINNEN HEUTE (' || (select count(*) from training_starts) || '): ' || zeile from bericht_v;

alter table training_starts disable trigger training_starts_tag;
update training_starts set gemeldet_am = (now() at time zone 'Europe/Berlin')::date - 1;
alter table training_starts enable trigger training_starts_tag;
select 'MIT BEGINNEN GESTERN: ' || zeile from bericht_v;
