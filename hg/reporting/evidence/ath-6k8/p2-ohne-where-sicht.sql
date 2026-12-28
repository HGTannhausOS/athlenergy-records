-- Durchgang 2: Was ein UPDATE/DELETE OHNE WHERE als Athletiktrainer ohne eine
-- seiner Zuordnungen trifft. Erwartung: genau die daily_loads der Athleten
-- seiner uebrigen staff_teams-Mannschaften, kein Fehler; zurueckgerollt.
\set ON_ERROR_STOP 1
begin;
create temp table w as
  select st.profile_id as at, min(st.team_id::text)::uuid as weg
  from staff_teams st join profiles p on p.id = st.profile_id
  where p.role = 'athletic_trainer'
  group by st.profile_id having count(*) >= 2
  order by 1 limit 1;
grant select on w to authenticated;
delete from staff_teams s using w where s.profile_id = w.at and s.team_id = w.weg;
select 'SOLL-UPDATE=' || count(*) from daily_loads d join profiles p on p.id = d.player_id
  where p.team_id in (select team_id from staff_teams where profile_id = (select at from w));
select 'GESAMT=' || count(*) from daily_loads;
select set_config('request.jwt.claims', json_build_object('sub', (select at from w), 'role', 'authenticated')::text, true);
set local role authenticated;
\echo 'als Athletiktrainer ohne WHERE:'
update daily_loads set duration_min = 61;
delete from daily_loads;
reset role;
select 'NACH-DELETE-UEBRIG=' || count(*) from daily_loads;
rollback;
