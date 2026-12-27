-- Liest nur den Katalog und zaehlt; aendert nichts.
\pset pager off
select polname, polcmd, pg_get_expr(polqual, polrelid) as using_, pg_get_expr(polwithcheck, polrelid) as check_
from pg_policy where polrelid in ('public.consent_records'::regclass, 'public.akte_access_log'::regclass)
order by polrelid::regclass::text, polname;

select polname, polcmd, pg_get_expr(polqual, polrelid) as using_, pg_get_expr(polwithcheck, polrelid) as check_
from pg_policy where polrelid = 'public.profiles'::regclass and polcmd in ('w', '*')
order by polname;

select grantee, table_name, string_agg(privilege_type, ',' order by privilege_type) as rechte
from information_schema.role_table_grants
where table_schema = 'public' and table_name in ('consent_records', 'akte_access_log')
  and grantee in ('anon', 'authenticated', 'service_role', 'PUBLIC')
group by grantee, table_name order by table_name, grantee;

select grantee, column_name, privilege_type from information_schema.column_privileges
where table_schema = 'public' and table_name = 'profiles' and grantee = 'authenticated' and privilege_type = 'UPDATE'
order by column_name;

select tgname, pg_get_triggerdef(t.oid) from pg_trigger t
where tgrelid in ('public.consent_records'::regclass, 'public.akte_access_log'::regclass, 'public.profiles'::regclass)
  and not tgisinternal order by tgname;

select role, count(*) as profile, count(consent_accepted_at) as mit_zustimmung
from public.profiles group by role order by role;

select c.version, c.role_scope, p.role, count(*) from public.consent_records c
join public.profiles p on p.id = c.profile_id group by 1, 2, 3 order by 1, 2, 3;

select (select max(version) from supabase_migrations.schema_migrations) as letzte_migration,
       (select count(*) from supabase_migrations.schema_migrations) as migrationen;
