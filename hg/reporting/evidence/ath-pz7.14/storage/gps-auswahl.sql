-- ath-pz7.14 Durchgang 3 (F2): Haengt die Wahl des GPS-Probeathleten an `spieler`?
-- In der Transaktion verliert `spieler` (kleinste id, wie angriffe.mjs Z. 29) seine
-- load_entries, wie in einem CI-Lauf, in dem er in U17/U21/U21 Frauen liegt. Rollback.
begin;
select 'spieler=' || id || ' team=' || (select name from teams where id = p.team_id) || ' load=' || (select count(*) from load_entries where player_id = p.id)
  from profiles p where role='player' and team_id is not null order by id limit 1;
delete from load_entries where player_id = (select id from profiles where role='player' and team_id is not null order by id limit 1);
select 'spieler load danach=' || count(*) from load_entries where player_id = (select id from profiles where role='player' and team_id is not null order by id limit 1);
select 'gpsSpieler=' || le.player_id || ' team=' || (select name from teams t where t.id = p.team_id) || ' load=' || (select count(*) from load_entries x where x.player_id = le.player_id)
  from load_entries le join profiles p on p.id=le.player_id
  join staff_teams st on st.team_id=p.team_id and st.profile_id=(select id from profiles where role='athletic_trainer' order by id limit 1)
  where p.role='player' order by le.player_id limit 1;
rollback;
