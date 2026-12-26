-- critical r2 F2: Auswahl gpsSpieler (Abfrage woertlich aus angriffe.mjs an 96fd5f1) und beide Proben unter heiler und kaputter Regel; zurueckgerollt.
begin;
create temp table g as
  select (select id from profiles where role='athletic_trainer' order by id limit 1) as at,
         (select id from profiles where role='player' and team_id is not null order by id limit 1) as spieler;
alter table g add column gps1 uuid, add column gps2 uuid;
update g set gps1 = (select le.player_id from load_entries le join profiles p on p.id=le.player_id join staff_teams st on st.team_id=p.team_id and st.profile_id=g.at where p.role='player' order by 1 limit 1);
-- Der kleinste Spieler verliert seine load_entries (wie in einer CI, in der er in U17/U21 liegt); Auswahl neu
delete from load_entries where player_id = (select spieler from g);
update g set gps2 = (select le.player_id from load_entries le join profiles p on p.id=le.player_id join staff_teams st on st.team_id=p.team_id and st.profile_id=g.at where p.role='player' order by 1 limit 1);
select gps1 = spieler as gps1_ist_spieler, gps2 = spieler as gps2_ist_spieler,
       (select count(*) from load_entries where player_id = g.spieler) as spieler_load,
       (select count(*) from load_entries where player_id = g.gps2) as gps2_load
from g;
select t.name, count(distinct le.player_id) as kandidaten
from load_entries le join profiles p on p.id=le.player_id join teams t on t.id=p.team_id
join staff_teams st on st.team_id=p.team_id and st.profile_id=(select at from g)
where p.role='player' group by t.name order by t.name;
create or replace function pg_temp.zaehle(wer uuid, ziel uuid) returns bigint language plpgsql as $$
declare n bigint;
begin
  perform set_config('request.jwt.claims', json_build_object('sub', wer, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.load_entries where player_id = ziel;
  execute 'reset role';
  return n;
end $$;
-- Probe-Nachbau an gps2: "Spieler liest eigene" muss 0 sein, "AT liest betreuten" > 0
select 'heil' as stand, pg_temp.zaehle(gps2, gps2) as spieler_sieht_eigene, pg_temp.zaehle(at, gps2) as at_sieht from g;
alter policy load_entries_select on public.load_entries using (true);
select 'using(true)' as stand, pg_temp.zaehle(gps2, gps2) as spieler_sieht_eigene, pg_temp.zaehle(at, gps2) as at_sieht from g;
alter policy load_entries_select on public.load_entries using (false);
select 'using(false)' as stand, pg_temp.zaehle(gps2, gps2) as spieler_sieht_eigene, pg_temp.zaehle(at, gps2) as at_sieht from g;
rollback;
