-- ath-pz7.7: Kraftuebungen je Koerperregion. Liest nur, aendert nichts.
select coalesce(e.body_region, '(leer)') as region,
       count(*) as zeilen,
       count(distinct e.id) as uebungen
from public.training_exercises te
join public.exercises e on e.id = te.exercise_id
where e.category = 'strength' and not te.is_warmup
group by 1 order by 1;
