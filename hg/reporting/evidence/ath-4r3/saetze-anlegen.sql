-- Synthetische Saetze fuer ath-4r3 (die Demodaten von 13555e0 haben keine).
-- Drei Spieler (je Mannschaft der kleinste), je drei Uebungen aus dem eigenen
-- Plan, zwei Tage, je drei Saetze. Die erste Uebung einseitig mit getrennten
-- Gewichten (weight_left/weight_right), damit Rueckweg 0134 und die
-- Uebungshistorie (0145) keine leere Menge pruefen. Erfundene Werte.
with spieler as (
  select distinct on (team_id) id as player_id
  from public.profiles
  where role::text = 'player' and team_id is not null
  order by team_id, id
  limit 3
),
uebung as (
  select s.player_id, te.id as te_id,
         row_number() over (partition by s.player_id order by te.id) as nr
  from spieler s
  join public.training_plans p on p.player_id = s.player_id
  join public.training_days d on d.plan_id = p.id
  join public.training_exercises te on te.day_id = d.id
)
insert into public.training_logs
  (player_id, training_exercise_id, log_date, set_nr, weight, reps, reps_left, reps_right, weight_left, weight_right)
select u.player_id, u.te_id, t.tag, s.satz,
       20 + 2.5 * s.satz,
       8,
       case when u.nr = 1 then 8 end,
       case when u.nr = 1 then 9 end,
       case when u.nr = 1 then 20 + 2.5 * s.satz end,
       case when u.nr = 1 then 21.5 + 2.5 * s.satz end
from uebung u
cross join (values (date '2026-12-01'), (date '2026-12-08')) as t(tag)
cross join generate_series(1, 3) as s(satz)
where u.nr <= 3;
