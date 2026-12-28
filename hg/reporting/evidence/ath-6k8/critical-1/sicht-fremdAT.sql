-- Sieht ein Athletiktrainer ohne Zuordnung zur Mannschaft des Athleten die
-- Probezeile? Wie Abschnitt 10 „Athletiktrainer einer anderen Mannschaft“,
-- aber mit einem beliebigen AT mit >= 2 Zuordnungen. Zurueckgerollt.
begin;
create temp table k as
  select st.profile_id as at, st.team_id as t,
         (select id from profiles where role = 'player' and team_id = st.team_id order by id limit 1) as p
  from staff_teams st join profiles a on a.id = st.profile_id
  where a.role = 'athletic_trainer'
    and (select count(*) from staff_teams s2 where s2.profile_id = st.profile_id) >= 2
    and exists (select 1 from profiles where role = 'player' and team_id = st.team_id)
  order by 1, 2 limit 1;
select 'konto gefunden: ' || count(*) from k;
insert into daily_loads(id,player_id,log_date,session_no,duration_min,rpe) select '00000000-0000-0000-0000-000161000001', p, '2001-01-01', 1, 60, 5 from k;
insert into cmj_tests(id,player_id,test_date,jump_height_avg) select '00000000-0000-0000-0000-000161000001', p, '2001-01-01', 30 from k;
insert into submax_hr_tests(id,player_id,test_date,speed_or_load,hrex_bpm) select '00000000-0000-0000-0000-000161000001', p, '2001-01-01', 10, 150 from k;
insert into injury_events(id,player_id,event_date,status) select '00000000-0000-0000-0000-000161000001', p, '2001-01-01', 'injured' from k;
delete from staff_teams where profile_id = (select at from k) and team_id = (select t from k);
select 'uebrige Zuordnungen: ' || count(*) from staff_teams where profile_id = (select at from k);
select set_config('request.jwt.claims', json_build_object('sub', at, 'role', 'authenticated')::text, true) is not null as angemeldet from k;
set local role authenticated;
select 'sieht daily_loads: ' || count(*) from daily_loads where id = '00000000-0000-0000-0000-000161000001';
select 'sieht cmj_tests: ' || count(*) from cmj_tests where id = '00000000-0000-0000-0000-000161000001';
select 'sieht submax_hr_tests: ' || count(*) from submax_hr_tests where id = '00000000-0000-0000-0000-000161000001';
select 'sieht injury_events: ' || count(*) from injury_events where id = '00000000-0000-0000-0000-000161000001';
reset role;
select 'Gegenprobe postgres sieht daily_loads: ' || count(*) from daily_loads where id = '00000000-0000-0000-0000-000161000001';
rollback;
