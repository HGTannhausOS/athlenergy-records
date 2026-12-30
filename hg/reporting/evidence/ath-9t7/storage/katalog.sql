-- Nur lesen: Stand von cycle_can_see und wer sie ruft (storage ath-9t7, Durchgang 1)
\pset pager off
select p.oid::regprocedure as funktion, p.proowner::regrole as eigentuemer, p.prosecdef, p.provolatile,
       p.proconfig, pg_get_function_result(p.oid) as rueckgabe, p.proacl
from pg_proc p where p.proname = 'cycle_can_see';

select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) as rumpf_md5 from pg_proc where oid = to_regprocedure('public.cycle_can_see(uuid, text)');

-- Regeln, die sie rufen
select schemaname, tablename, policyname, cmd, roles
from pg_policies where coalesce(qual, '') ~ 'cycle_can_see' or coalesce(with_check, '') ~ 'cycle_can_see'
order by 1, 2, 3;

-- Funktionen, die sie im Rumpf nennen
select p.oid::regprocedure, p.prosecdef from pg_proc p
where p.prosrc ~ 'cycle_can_see' and p.proname <> 'cycle_can_see' order by 1;

-- Sichten, die sie nennen
select c.oid::regclass from pg_class c where c.relkind in ('v', 'm') and pg_get_viewdef(c.oid) ~ 'cycle_can_see';

-- Ausloeser (trigger) auf Funktionen, die sie nennen
select t.tgrelid::regclass, t.tgname, t.tgfoid::regprocedure from pg_trigger t join pg_proc p on p.oid = t.tgfoid where p.prosrc ~ 'cycle_can_see';

-- Wer darf sie heute ausfuehren (wirksam)
select r.rolname, has_function_privilege(r.oid, 'public.cycle_can_see(uuid, text)'::regprocedure, 'EXECUTE') as darf
from pg_roles r order by 1;

-- Migrationsverlauf: letzte Eintraege
select version, name from supabase_migrations.schema_migrations order by version desc limit 4;
