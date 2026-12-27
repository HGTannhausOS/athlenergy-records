-- Bestand: jede Stelle im Live-Katalog, die "heute" aus der Uhr der Datenbank liest.
-- Muster: current_date, now()/current_timestamp/localtimestamp als Datum, 'today'.
\echo === Funktionen (alle Schemata ausser System)
select n.nspname || '.' || p.proname || '(' || pg_get_function_identity_arguments(p.oid) || ')'
from pg_proc p join pg_namespace n on n.oid = p.pronamespace
where n.nspname not in ('pg_catalog','information_schema')
  and n.nspname not like 'pg_%'
  and n.nspname in ('public','auth','storage','extensions','graphql','graphql_public','realtime','vault','supabase_functions','net','pgsodium','supabase_migrations','_realtime','pgbouncer')
  and p.prosrc ~* '(current_date|now\s*\(\s*\)\s*::\s*date|current_timestamp\s*::\s*date|localtimestamp|''today''|date_trunc\s*\(\s*''day''|\(now\(\)\)::date)'
order by 1;
\echo === Funktionen in public mit now()/current_timestamp (zur Durchsicht)
select p.proname || '(' || pg_get_function_identity_arguments(p.oid) || ')'
from pg_proc p join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public' and p.prosrc ~* '(now\s*\(|current_timestamp|clock_timestamp|statement_timestamp|transaction_timestamp)'
order by 1;
\echo === Policies
select schemaname || '.' || tablename || ' / ' || policyname
from pg_policies
where coalesce(qual,'') || ' ' || coalesce(with_check,'') ~* '(current_date|now\s*\(|current_timestamp|localtimestamp|''today'')'
order by 1;
\echo === Views / Matviews
select n.nspname || '.' || c.relname
from pg_class c join pg_namespace n on n.oid = c.relnamespace
where c.relkind in ('v','m') and n.nspname = 'public'
  and pg_get_viewdef(c.oid) ~* '(current_date|now\s*\(|current_timestamp|localtimestamp|''today'')'
order by 1;
\echo === Spaltenvorgaben (public)
select c.relname || '.' || a.attname || ' = ' || pg_get_expr(d.adbin, d.adrelid)
from pg_attrdef d join pg_class c on c.oid = d.adrelid join pg_namespace n on n.oid = c.relnamespace
join pg_attribute a on a.attrelid = d.adrelid and a.attnum = d.adnum
where n.nspname = 'public'
  and pg_get_expr(d.adbin, d.adrelid) ~* '(current_date|CURRENT_DATE|now\(\)\)?::date|localtimestamp|''today'')'
order by 1;
\echo === Check-Constraints (public)
select conrelid::regclass || ' / ' || conname || ' : ' || pg_get_constraintdef(oid)
from pg_constraint
where contype = 'c' and connamespace = 'public'::regnamespace
  and pg_get_constraintdef(oid) ~* '(current_date|now\s*\(|current_timestamp|localtimestamp|''today'')'
order by 1;
\echo === Trigger-WHEN-Bedingungen (public)
select tgrelid::regclass || ' / ' || tgname
from pg_trigger t
where not tgisinternal and pg_get_triggerdef(t.oid) ~* '(current_date|now\s*\(|current_timestamp|localtimestamp)'
order by 1;
\echo === Funktionen mit festgesetzter TimeZone (proconfig)
select p.proname, p.proconfig from pg_proc p join pg_namespace n on n.oid=p.pronamespace
where n.nspname='public' and array_to_string(p.proconfig, ',') ~* 'timezone';
\echo === Rollen- oder Datenbank-Einstellung TimeZone
select coalesce(r.rolname,'(alle)') || ' / ' || coalesce(d.datname,'(alle)') || ' : ' || array_to_string(s.setconfig, ',')
from pg_db_role_setting s left join pg_roles r on r.oid = s.setrole left join pg_database d on d.oid = s.setdatabase
where array_to_string(s.setconfig, ',') ~* 'timezone';
