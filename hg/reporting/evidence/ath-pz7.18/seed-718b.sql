begin;
do $$ declare d uuid; pl uuid; x uuid; k uuid; bd uuid := '37534220-8b34-474d-a182-61feb6aecf02'; kb uuid := '3661ab89-0585-4bbd-a3f7-153398c4a343';
begin
 select player_id into pl from training_plans where id='9bd1e755-af78-4f3e-8181-4e42ed6b374b';
 select id into d from training_days where plan_id='9bd1e755-af78-4f3e-8181-4e42ed6b374b' and date='2026-12-30';
 delete from training_logs where training_exercise_id in (select id from training_exercises where day_id=d);
 delete from training_notes where training_exercise_id in (select id from training_exercises where day_id=d);
 delete from training_sessions where day_id=d; delete from estimated_1rm where player_id=pl and log_date='2026-12-30';
 select id into x from training_exercises where day_id=d and exercise_id=bd; select id into k from training_exercises where day_id=d and exercise_id=kb;
 insert into training_logs(player_id,training_exercise_id,log_date,set_nr,weight,reps,rpe) select pl,x,'2026-12-30',n,60,8,8 from generate_series(1,3) n;
 insert into training_logs(player_id,training_exercise_id,log_date,set_nr,weight,reps,rpe) select pl,k,'2026-12-30',n,25,8,8 from generate_series(1,3) n;
 insert into estimated_1rm(player_id,exercise_id,log_date,e1rm_value) values (pl,bd,'2026-12-30',80),(pl,kb,'2026-12-30',33);
 insert into training_sessions(player_id,day_id,log_date,duration_min,session_rpe) values (pl,d,'2026-12-30',50,6);
end $$; commit;
