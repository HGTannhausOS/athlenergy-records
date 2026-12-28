-- Legt ein Athlet mit staff_teams-Zeile seiner Mannschaft eine Akte-Notiz zu einem Mitspieler an?
-- Stand 0164, zurueckgerollt, nur Zaehlungen. Gegenprobe: derselbe Athlet ohne Zuordnung.
begin;
create temp table w on commit drop as
  select a.id as pa, b.id as pb, a.team_id as t from public.profiles a join public.profiles b
    on b.team_id = a.team_id and b.id <> a.id and b.role = 'player'
  where a.role = 'player' and a.team_id is not null
    and not exists (select 1 from public.staff_teams s where s.profile_id in (a.id, b.id))
  order by a.id, b.id limit 1;
grant select on w to authenticated;
select 'paar=' || count(*) from w;
insert into public.injuries(id, player_id, body_code) select '00000000-0000-0000-0000-00016400c001', pa, 'probe' from w;
savepoint ohne;
select set_config('request.jwt.claims', json_build_object('sub', (select pb from w), 'role', 'authenticated')::text, true) is not null as angemeldet;
set local role authenticated;
\echo ohne Zuordnung:
insert into public.injury_notes(injury_id, author_id, text) select '00000000-0000-0000-0000-00016400c001', pb, 'Probe' from w;
rollback to savepoint ohne;
reset role;
insert into public.staff_teams(profile_id, team_id) select pb, t from w;
select set_config('request.jwt.claims', json_build_object('sub', (select pb from w), 'role', 'authenticated')::text, true) is not null as angemeldet;
set local role authenticated;
\echo mit Zuordnung:
insert into public.injury_notes(injury_id, author_id, text) select '00000000-0000-0000-0000-00016400c001', pb, 'Probe' from w;
rollback;
