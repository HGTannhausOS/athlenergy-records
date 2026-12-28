-- ath-j84, Planpruefung F1/F2. Nur lokale Demo-Datenbank, alles zurueckgerollt.
\set ON_ERROR_STOP off
\pset format unaligned
\pset tuples_only on
\set VERBOSITY terse

\echo '== A: Betreuer mit bestehender Zyklus-Freigabe loeschen (heutige Schluessel, 0133 da)'
begin;
create temp table k as
  select st.profile_id as staff, p.id as spieler
  from staff_teams st join profiles s on s.id = st.profile_id and s.role = 'athletic_trainer'
  join profiles p on p.team_id = st.team_id and p.role = 'player' limit 1;
select 'Paar gefunden: ' || count(*) from k;
delete from cycle_access_grants g using k where g.staff_id = k.staff;
insert into cycle_access_grants (player_id, staff_id, category)
  select spieler, staff, (select (regexp_matches(pg_get_constraintdef(oid), '''([a-z_]+)''::text'))[1]
    from pg_constraint where conrelid = 'public.cycle_access_grants'::regclass and contype = 'c' limit 1) from k;
select 'Freigaben: ' || count(*) from cycle_access_grants g join k on g.staff_id = k.staff;
delete from auth.users where id = (select staff from k);
select 'Loeschen lief durch, Profil noch da: ' || count(*) from profiles p join k on p.id = k.staff;
rollback;

\echo '== B: Reihenfolge der Ausloeser auf profiles fuer akte_access_log, heute'
select t.tgname || ' | ' || c.conname || ' | ' || c.confdeltype::text from pg_trigger t join pg_constraint c on c.oid = t.tgconstraint
where t.tgrelid = 'public.profiles'::regclass and c.conrelid = 'public.akte_access_log'::regclass and c.confrelid = 'public.profiles'::regclass and t.tgname like 'RI_ConstraintTrigger_a%' order by t.tgname collate "C";

\echo '== C: Athlet ist selbst Akteur; actor_id auf NO ACTION, Schluessel actor NACH player angelegt'
begin;
create temp table a as select id from profiles where role = 'player' limit 1;
alter table akte_access_log drop constraint akte_access_log_actor_id_fkey;
alter table akte_access_log add constraint akte_access_log_actor_id_fkey foreign key (actor_id) references profiles(id) on delete no action;
insert into akte_access_log (actor_id, player_id, action) select id, id, 'view' from a;
delete from auth.users where id = (select id from a);
select 'C geloescht, Profil noch da: ' || count(*) from profiles p join a on a.id = p.id;
rollback;

\echo '== D: wie C, aber player_id danach neu angelegt (Pruefung sortiert VOR der Kaskade)'
begin;
create temp table a as select id from profiles where role = 'player' limit 1;
alter table akte_access_log drop constraint akte_access_log_actor_id_fkey;
alter table akte_access_log add constraint akte_access_log_actor_id_fkey foreign key (actor_id) references profiles(id) on delete no action;
alter table akte_access_log drop constraint akte_access_log_player_id_fkey;
alter table akte_access_log add constraint akte_access_log_player_id_fkey foreign key (player_id) references profiles(id) on delete cascade;
insert into akte_access_log (actor_id, player_id, action) select id, id, 'view' from a;
delete from auth.users where id = (select id from a);
select 'D geloescht, Profil noch da: ' || count(*) from profiles p join a on a.id = p.id;
rollback;

\echo '== E: wie D, actor_id deferrable initially deferred, am Ende erzwungen'
begin;
create temp table a as select id from profiles where role = 'player' limit 1;
alter table akte_access_log drop constraint akte_access_log_actor_id_fkey;
alter table akte_access_log add constraint akte_access_log_actor_id_fkey foreign key (actor_id) references profiles(id) on delete no action deferrable initially deferred;
alter table akte_access_log drop constraint akte_access_log_player_id_fkey;
alter table akte_access_log add constraint akte_access_log_player_id_fkey foreign key (player_id) references profiles(id) on delete cascade;
insert into akte_access_log (actor_id, player_id, action) select id, id, 'view' from a;
delete from auth.users where id = (select id from a);
set constraints all immediate;
select 'E geloescht, Profil noch da: ' || count(*) from profiles p join a on a.id = p.id;
rollback;

\echo '== F: Betreuer als Akteur an fremder Akte, deferred: muss am Ende scheitern'
begin;
create temp table k as select (select id from profiles where role = 'physio' limit 1) staff, (select id from profiles where role = 'player' limit 1) spieler;
alter table akte_access_log drop constraint akte_access_log_actor_id_fkey;
alter table akte_access_log add constraint akte_access_log_actor_id_fkey foreign key (actor_id) references profiles(id) on delete no action deferrable initially deferred;
insert into akte_access_log (actor_id, player_id, action) select staff, spieler, 'view' from k;
delete from auth.users where id = (select staff from k);
set constraints all immediate;
rollback;
\echo '== Stand danach (muss gleich bleiben)'
select 'Profile ' || (select count(*) from profiles) || ', Protokoll ' || (select count(*) from akte_access_log) || ', Freigaben ' || (select count(*) from cycle_access_grants);
