-- storage ath-wam Durchgang 2: Was braucht `alter role X set ...` fuer eine
-- Rolle ohne superuser? Alles zurueckgerollt. Laeuft als supabase_admin.
\set ON_ERROR_STOP 0
select current_user as ich, session_user as sitzung, current_setting('server_version') as version;
select r.rolname as mitglied, g.rolname as rolle, m.admin_option, m.set_option, m.inherit_option, gr.rolname as grantor
  from pg_auth_members m join pg_roles r on r.oid = m.member join pg_roles g on g.oid = m.roleid join pg_roles gr on gr.oid = m.grantor
 where g.rolname = 'authenticator';
select rolname, rolsuper, rolcreaterole from pg_roles where rolname in ('postgres', 'authenticator', 'supabase_admin');
show supautils.reserved_roles;
show supautils.privileged_role;

-- A. Wegwerfrolle ziel_0168 (von supabase_admin angelegt), Wegwerfrolle
--    wer_0168 mit CREATEROLE, ohne Mitgliedschaft in ziel_0168.
begin;
create role ziel_0168 nologin;
create role wer_0168 nologin createrole;
grant wer_0168 to supabase_admin;
set local role wer_0168;
select 'A1 ohne ADMIN OPTION' as fall;
savepoint a1;
alter role ziel_0168 set pgrst.probe_0168 = 'x';
rollback to savepoint a1;
reset role;
grant ziel_0168 to wer_0168 with admin option;
set local role wer_0168;
select 'A2 mit ADMIN OPTION' as fall;
savepoint a2;
alter role ziel_0168 set pgrst.probe_0168 = 'x';
select 'A2 geht: ' || array_to_string(setconfig, ',') from pg_db_role_setting where setrole = 'ziel_0168'::regrole;
rollback to savepoint a2;
rollback;

-- B. authenticator selbst: postgres ohne ADMIN OPTION (supautils?)
begin;
select 'B0 vorher' as fall, admin_option from pg_auth_members where roleid = 'authenticator'::regrole and member = 'postgres'::regrole;
revoke admin option for authenticator from postgres granted by supabase_admin;
select 'B1 nach revoke' as fall, admin_option from pg_auth_members where roleid = 'authenticator'::regrole and member = 'postgres'::regrole;
set local role postgres;
savepoint b1;
alter role authenticator set pgrst.probe_0168 = 'x';
select 'B1 geht: ' || array_to_string(setconfig, ',') from pg_db_role_setting where setrole = 'authenticator'::regrole and setdatabase = 0;
rollback to savepoint b1;
rollback;

-- C. authenticator, postgres mit ADMIN OPTION (heutiger Stand)
begin;
set local role postgres;
alter role authenticator set pgrst.probe_0168 = 'x';
select 'C geht: ' || array_to_string(setconfig, ',') from pg_db_role_setting where setrole = 'authenticator'::regrole and setdatabase = 0;
rollback;

select 'nachher' as fall, array_to_string(setconfig, ',') from pg_db_role_setting where setrole = 'authenticator'::regrole and setdatabase = 0;
select count(*) as wegwerfrollen from pg_roles where rolname in ('ziel_0168', 'wer_0168');
