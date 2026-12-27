begin;
do $$
declare
 u19 uuid := '39753151-5858-4cfa-839a-5eca4884a017';
 bd uuid := '37534220-8b34-474d-a182-61feb6aecf02'; kb uuid := '3661ab89-0585-4bbd-a3f7-153398c4a343'; kz uuid := '7803ffaa-ed41-41ca-b6f4-f31d28947422';
 pu uuid; b uuid; p uuid; d uuid; a record; w int; wd int; x uuid; y uuid; dt date;
begin
 insert into training_blocks(team_id,title,start_date,weeks_count,weekdays) values (u19,'Geräteprobe','2026-12-21',4,array[1,3]) returning id into b;
 insert into exercises(name,muscle_group,category,is_isometric,is_standard,is_unilateral,is_eccentric)
  select 'Probeübung mit Maximalwert',muscle_group,category,false,false,false,false from exercises where id=bd returning id into pu;
 for a in select id,name from profiles where team_id=u19 and name in ('Aaron Reinhardt','Bela Schön','Ben Berger','Colin Keller','Fabian Böhm') loop
  insert into training_plans(player_id,title,start_date,weeks_count,mode,block_id) values (a.id,'Geräteprobe','2026-12-21',4,'weekday',b) returning id into p;
  for w in 1..4 loop foreach wd in array array[1,3] loop
   dt := date '2026-12-21' + (w-1)*7 + (wd-1);
   insert into training_days(plan_id,week,weekday,unit_no,date) values (p,w,wd,1,dt) returning id into d;
   insert into training_exercises(day_id,exercise_id,sort_order,sets,is_warmup) values (d,kz,0,1,true);
   insert into training_exercises(day_id,exercise_id,sort_order,sets,reps_target,weight_target) values (d,bd,1,3,'8',60) returning id into x;
   insert into training_exercises(day_id,exercise_id,sort_order,sets,reps_target,weight_target) values (d,kb,2,3,'8',80) returning id into y;
   if a.name='Aaron Reinhardt' and dt='2026-12-28' then
     insert into training_logs(player_id,training_exercise_id,log_date,set_nr,weight,reps) select a.id,x,dt,n,60,8 from generate_series(1,3) n;
     insert into estimated_1rm(player_id,exercise_id,log_date,e1rm_value) values (a.id,bd,dt,76.00);
     insert into training_sessions(player_id,day_id,log_date,duration_min,session_rpe) values (a.id,d,dt,50,6);
   elsif a.name='Bela Schön' and dt='2026-12-28' then
     insert into training_sessions(player_id,day_id,log_date,duration_min) values (a.id,d,dt,45);
   elsif a.name='Ben Berger' and dt='2026-12-28' then
     insert into training_notes(player_id,training_exercise_id,log_date,note) values (a.id,x,dt,'Probenotiz');
   elsif a.name='Colin Keller' and dt='2026-12-28' then
     insert into warmup_completions(player_id,day_id,log_date,done) values (a.id,d,dt,true);
   elsif a.name='Bela Schön' and dt='2027-01-04' then
     insert into training_sessions(player_id,day_id,log_date,duration_min) values (a.id,d,dt,30);
   elsif a.name='Ben Berger' and dt='2027-01-06' then
     insert into training_logs(player_id,training_exercise_id,log_date,set_nr,weight,reps) select a.id,x,date '2026-12-30',n,55,8 from generate_series(1,2) n;
   elsif a.name='Bela Schön' and dt='2027-01-11' then
     delete from training_exercises where day_id=d;
     insert into training_sessions(player_id,day_id,log_date,duration_min) values (a.id,d,dt,60);
   end if;
  end loop; end loop;
  if a.name='Fabian Böhm' then insert into estimated_1rm(player_id,exercise_id,log_date,e1rm_value) values (a.id,pu,'2026-12-20',50.00); end if;
 end loop;
end $$;
commit;
