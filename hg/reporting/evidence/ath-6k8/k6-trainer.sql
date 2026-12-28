-- K6 direkt, zurueckgerollt: Trainer mit staff_teams-Zeile zu einer anderen
-- Mannschaft (Aufbau wie Abschnitt 10), dieselbe Probezeile mit und ohne WHERE.
begin;
create policy zz_k6_update on public.daily_loads for update using (true) with check (public.can_view_player(player_id));
create temp table zz_k(tr uuid, pl uuid);
insert into zz_k select tr.id, (select p.id from profiles p where p.role = 'player' and p.team_id = t.id order by p.id limit 1)
  from profiles tr join lateral (select t.id from teams t where t.id <> tr.team_id and exists (select 1 from profiles p where p.role = 'player' and p.team_id = t.id) order by t.id limit 1) t on true
  where tr.role = 'trainer' and tr.team_id is not null order by tr.id limit 1;
insert into staff_teams(profile_id, team_id) select tr, (select team_id from profiles where id = pl) from zz_k;
insert into daily_loads(id,player_id,log_date,session_no,duration_min,rpe) select '00000000-0000-0000-0000-000161000001', pl, '2001-01-01', 1, 60, 5 from zz_k;
select 'Konten gefunden=' || count(*) from zz_k;
select set_config('request.jwt.claims', json_build_object('sub',(select tr from zz_k),'role','authenticated')::text, true);
set local role authenticated;
\echo --- mit WHERE:
savepoint a;
update daily_loads set duration_min = 61 where id = '00000000-0000-0000-0000-000161000001';
rollback to savepoint a;
\echo --- ohne WHERE:
update daily_loads set duration_min = 61;
rollback;
