create or replace function public.block_week_cells(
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
  unit_label     text,
  -- NEU (0163): Rueckgabespalte, als letzte
  begonnen       boolean
  -- Ende NEU (0163)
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
      or exists (select 1 from public.training_starts st2 where st2.training_exercise_id = e.id)
      or exists (select 1 from public.training_sessions s
                 where s.day_id = d.id
                   and (s.session_rpe is not null or s.duration_min > 0))
    )                                                             as has_logs,
    d.template_id,
    d.unit_label,
    -- NEU (0163, ath-pz7.20): Begonnen heisst, eine Uebung der Zelle traegt
    -- einen Beginn von heute (Berliner Tag der Meldung, 0162). Gesperrt, aber
    -- nicht erledigt; unabhaengig von has_logs. Ohne Uebung false, nie null.
    coalesce(bool_or(
      exists (select 1 from public.training_starts st
              where st.training_exercise_id = e.id
                and st.gemeldet_am = (now() at time zone 'Europe/Berlin')::date)
    ), false)                                                     as begonnen
    -- Ende NEU (0163)
  from public.training_days d
  join public.training_plans p on p.id = d.plan_id
  left join public.training_exercises e on e.day_id = d.id
  where p.block_id = p_block
    and d.date between p_from and p_to
  group by p.player_id, d.date, coalesce(d.unit_no, 1), d.template_id, d.unit_label
$$;
