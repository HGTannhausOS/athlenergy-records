-- Erkundung, rolled back: was pg_cron lokal anlegt und wer welche Rechte bekommt.
begin;
select 'vorher installiert', count(*) from pg_extension where extname = 'pg_cron';
create extension if not exists pg_cron;
select 'schema', n.nspname, e.extversion, pg_get_userbyid(e.extowner) from pg_extension e join pg_namespace n on n.oid = e.extnamespace where e.extname = 'pg_cron';
select 'nsp-acl', nspacl::text from pg_namespace where nspname = 'cron';
select 'fn', p.proname, pg_get_function_identity_arguments(p.oid), p.proacl::text, p.prosecdef from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'cron' order by 2,3;
select 'tab', c.relname, c.relkind, c.relacl::text from pg_class c join pg_namespace n on n.oid = c.relnamespace where n.nspname = 'cron' order by 2;
select 'priv', r, has_schema_privilege(r, 'cron', 'usage') as nutzung,
       has_function_privilege(r, 'cron.schedule(text,text,text)', 'execute') as plan,
       has_function_privilege(r, 'cron.unschedule(bigint)', 'execute') as entf,
       has_function_privilege(r, 'cron.unschedule(text)', 'execute') as entf_name
  from unnest(array['anon','authenticated','service_role','postgres']) r;
-- Versuch: Rechte entziehen
revoke all on schema cron from public, anon, authenticated, service_role;
revoke all on all functions in schema cron from public, anon, authenticated, service_role;
revoke all on all tables in schema cron from public, anon, authenticated, service_role;
revoke all on all sequences in schema cron from public, anon, authenticated, service_role;
select 'priv-nach', r, has_schema_privilege(r, 'cron', 'usage') as nutzung,
       has_function_privilege(r, 'cron.schedule(text,text,text)', 'execute') as plan,
       has_function_privilege(r, 'cron.unschedule(bigint)', 'execute') as entf,
       has_function_privilege(r, 'cron.unschedule(text)', 'execute') as entf_name
  from unnest(array['anon','authenticated','service_role','postgres']) r;
select 'fn-nach', p.proname, pg_get_function_identity_arguments(p.oid), p.proacl::text from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'cron' order by 2,3;
rollback;
