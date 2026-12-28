-- ath-00y, Schritt 1: ansehen, aendert nichts. Erwartet: 1 Zeile (HGs Zaehlung 28.12.2026: 1 Fall, 1 Athlet).
select l.log_date as tag, pe.name as uebung_im_plan, ae.name as wert_steht_unter, e2.e1rm_value as maximalwert,
       count(*) as saetze, max(l.weight) as schwerstes_kg,
       exists (select 1 from public.training_logs l2
               join public.training_exercises t2 on t2.id = l2.training_exercise_id
               left join public.exercise_selections s2 on s2.training_exercise_id = l2.training_exercise_id and s2.player_id = l2.player_id
               where l2.player_id = l.player_id and l2.log_date = l.log_date and l2.training_exercise_id <> l.training_exercise_id
                 and coalesce(s2.exercise_id, t2.exercise_id) = a.exercise_id) as wert_kann_aus_anderer_uebung_stammen
from public.training_logs l
join public.training_exercises te on te.id = l.training_exercise_id
join public.exercises pe on pe.id = te.exercise_id
join public.training_exercise_alternatives a on a.training_exercise_id = l.training_exercise_id
join public.exercises ae on ae.id = a.exercise_id
join public.estimated_1rm e2 on e2.player_id = l.player_id and e2.log_date = l.log_date and e2.exercise_id = a.exercise_id
where not te.is_warmup and l.weight > 0 and l.reps > 0
  and coalesce(pe.category, 'strength') = 'strength' and not coalesce(pe.is_isometric, false)
  and not exists (select 1 from public.exercise_selections s where s.training_exercise_id = l.training_exercise_id and s.player_id = l.player_id)
  and not exists (select 1 from public.estimated_1rm e where e.player_id = l.player_id and e.log_date = l.log_date and e.exercise_id = te.exercise_id)
group by l.player_id, l.training_exercise_id, l.log_date, pe.name, ae.name, e2.e1rm_value, a.exercise_id
order by 1, 2, 3;
