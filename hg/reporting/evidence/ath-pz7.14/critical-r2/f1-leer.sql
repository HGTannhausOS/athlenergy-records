-- critical r2 F1: profiles leer (wie frische Datenbank), dann der Block; zurueckgerollt.
begin;
set local search_path = public;
set local session_replication_role = replica;
delete from friendships;
delete from staff_teams;
delete from profiles;
set local session_replication_role = origin;
select (select count(*) from profiles) as profile, (select count(*) from friendships) as freundschaften;
