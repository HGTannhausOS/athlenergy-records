-- Gegenprobe zur VORHER-Abfrage (critical r2): Kann jede Spalte die Abweichung
-- zeigen? Drei Stoerungen in EINER Transaktion, am Ende rollback.
\set ON_ERROR_STOP 1
begin;
revoke execute on function public.lesbare_spieler() from anon, authenticated, public;
alter function public.lesbare_spieler_kraft() security invoker;
alter table public.profiles force row level security;
create role probe_ohne_bypass nologin;
grant usage on schema public to probe_ohne_bypass;
grant probe_ohne_bypass to postgres;
set local role probe_ohne_bypass;
   select p.proname, p.prosecdef,
          has_function_privilege('authenticated', p.oid, 'execute') as auth_exec,
          has_function_privilege('anon', p.oid, 'execute') as anon_exec,
          (select relforcerowsecurity from pg_class where oid = 'public.profiles'::regclass) as profiles_force,
          (select rolbypassrls from pg_roles where rolname = current_user) as ich_bypassrls
   from pg_proc p
   where p.pronamespace = 'public'::regnamespace
     and p.proname in ('lesbare_spieler', 'lesbare_spieler_kraft')
   order by p.proname;
reset role;
rollback;
-- Stand danach, nur lesend:
   select p.proname, p.prosecdef,
          has_function_privilege('authenticated', p.oid, 'execute') as auth_exec,
          has_function_privilege('anon', p.oid, 'execute') as anon_exec,
          (select relforcerowsecurity from pg_class where oid = 'public.profiles'::regclass) as profiles_force,
          (select rolbypassrls from pg_roles where rolname = current_user) as ich_bypassrls
   from pg_proc p
   where p.pronamespace = 'public'::regnamespace
     and p.proname in ('lesbare_spieler', 'lesbare_spieler_kraft')
   order by p.proname;
select count(*) as probe_rolle from pg_roles where rolname = 'probe_ohne_bypass';
