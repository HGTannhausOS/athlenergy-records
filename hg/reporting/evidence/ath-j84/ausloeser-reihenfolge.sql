-- Ausloeser 0133 beim Loeschen eines Betreuers mit Freigabe, ohne Protokollzeile:
-- schreibt er auto_revoke (dann haelt die Zeile das Konto), je nach Reihenfolge der Schluessel?
-- Lauf 1: wie angelegt (staff_teams-Schluessel aelter). Lauf 2: staff_teams-Schluessel neu angelegt (juenger).
\set B '00000000-0000-0000-0000-000000001401'
-- Lauf 1
begin;
insert into auth.users(id,instance_id,aud,role,email,raw_user_meta_data,raw_app_meta_data,created_at,updated_at)
values (:'B','00000000-0000-0000-0000-000000000000','authenticated','authenticated','probe-1401@example.invalid','{}','{}',now(),now());
update profiles set role='athletic_trainer' where id=:'B';
insert into staff_teams(profile_id, team_id) select :'B', team_id from profiles where role='player' and gender='female' and team_id is not null and username <> 'demo_aaron.mayer48' order by id limit 1;
insert into cycle_access_grants(player_id, staff_id, category) select id, :'B', 'detail' from profiles where role='player' and gender='female' and team_id = (select team_id from staff_teams where profile_id=:'B') and username <> 'demo_aaron.mayer48' order by id limit 1;
-- Spaete Pruefung abschalten, um zu sehen, was der Ausloeser schreibt
alter table cycle_access_log drop constraint cycle_access_log_staff_id_fkey;
delete from auth.users where id=:'B';
select 'ERG ' || 'staff_teams aelter' || ' auto_revoke=' || count(*) from cycle_access_log where staff_id=:'B';
rollback;
-- Lauf 2
begin;
alter table staff_teams drop constraint staff_teams_profile_id_fkey, add constraint staff_teams_profile_id_fkey foreign key (profile_id) references profiles(id) on delete cascade;
insert into auth.users(id,instance_id,aud,role,email,raw_user_meta_data,raw_app_meta_data,created_at,updated_at)
values (:'B','00000000-0000-0000-0000-000000000000','authenticated','authenticated','probe-1401@example.invalid','{}','{}',now(),now());
update profiles set role='athletic_trainer' where id=:'B';
insert into staff_teams(profile_id, team_id) select :'B', team_id from profiles where role='player' and gender='female' and team_id is not null and username <> 'demo_aaron.mayer48' order by id limit 1;
insert into cycle_access_grants(player_id, staff_id, category) select id, :'B', 'detail' from profiles where role='player' and gender='female' and team_id = (select team_id from staff_teams where profile_id=:'B') and username <> 'demo_aaron.mayer48' order by id limit 1;
alter table cycle_access_log drop constraint cycle_access_log_staff_id_fkey;
delete from auth.users where id=:'B';
select 'ERG ' || 'staff_teams juenger' || ' auto_revoke=' || count(*) from cycle_access_log where staff_id=:'B';
rollback;
