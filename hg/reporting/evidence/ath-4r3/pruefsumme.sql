-- Zahl und Pruefsumme der Saetze. „grund“ ueber die Spalten, die es schon vor
-- 0134 gab; „seiten“ ueber weight_left/weight_right, nur wenn es sie gibt.
select count(*) as saetze,
       count(*) filter (where reps_left is not null) as einseitig,
       md5(string_agg(concat_ws('|', id, player_id, training_exercise_id, log_date, set_nr, weight, reps, rpe,
                                created_at, distance, pace, duration, reps_left, reps_right), ';' order by id)) as grund
from public.training_logs;
do $$
declare r record;
begin
  if exists (select 1 from information_schema.columns where table_schema = 'public'
             and table_name = 'training_logs' and column_name = 'weight_left') then
    execute $q$select count(*) filter (where weight_left is not null or weight_right is not null) as n,
                      md5(string_agg(concat_ws('|', id, weight_left, weight_right), ';' order by id)) as s
               from public.training_logs$q$ into r;
    raise notice 'seiten: % Saetze mit Seitengewicht, Pruefsumme %', r.n, r.s;
  else
    raise notice 'seiten: Spalten weight_left/weight_right gibt es nicht';
  end if;
end $$;
