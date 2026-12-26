-- critical r2 F1: genau ein Profil (ein Spieler, Mannschaft gesetzt), dann der Block; zurueckgerollt.
-- Frage: Kommt die Schleife mit einem einzigen Profil auf >= 1 Konto?
begin;
set local search_path = public;
set local session_replication_role = replica;
delete from friendships;
delete from staff_teams;
delete from profiles where id <> (select id from profiles where role::text = 'player' and team_id is not null order by id limit 1);
set local session_replication_role = origin;
select count(*) as profile from profiles;
