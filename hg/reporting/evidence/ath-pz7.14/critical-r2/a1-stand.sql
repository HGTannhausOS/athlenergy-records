-- critical r2: Stand lesen, nichts aendern
begin read only;
select p.proname, p.prosecdef, p.proconfig, pg_get_userbyid(p.proowner) as owner,
       has_function_privilege('authenticated', p.oid, 'execute') as auth_exec,
       has_function_privilege('anon', p.oid, 'execute') as anon_exec
from pg_proc p join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and p.proname in ('lesbare_spieler','lesbare_spieler_kraft','betreute_spieler','can_view_player','can_coach_player','can_manage_player','coaches_team','are_friends','is_strict_admin')
order by 1;
select c.relname, c.relrowsecurity, c.relforcerowsecurity, pg_get_userbyid(c.relowner) as owner
from pg_class c join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public' and c.relname in ('profiles','friendships','load_entries','diagnostics','staff_teams')
order by 1;
select rolname, rolsuper, rolbypassrls from pg_roles where rolname in ('postgres','authenticated','anon','service_role','supabase_admin');
select count(*) as profile, count(*) filter (where role::text <> 'player') as betreuer,
       count(distinct team_id) as mannschaften,
       count(*) filter (where team_id is null) as ohne_mannschaft,
       (select count(*) from public.friendships where status = 'accepted') as freundschaften
from public.profiles;
select pg_get_functiondef('public.lesbare_spieler()'::regprocedure);
select pg_get_functiondef('public.lesbare_spieler_kraft()'::regprocedure);
select pg_get_functiondef('public.are_friends(uuid,uuid)'::regprocedure);
select pg_get_functiondef('public.can_view_player(uuid)'::regprocedure);
select pg_get_functiondef('public.can_coach_player(uuid)'::regprocedure);
select pg_get_functiondef('public.coaches_team(uuid)'::regprocedure);
select column_name, data_type, udt_name from information_schema.columns where table_schema='public' and table_name='friendships' order by ordinal_position;
select conname, pg_get_constraintdef(oid) from pg_constraint where conrelid = 'public.friendships'::regclass;
select tgname, pg_get_triggerdef(oid) from pg_trigger where tgrelid = 'public.friendships'::regclass and not tgisinternal;
show search_path;
rollback;
