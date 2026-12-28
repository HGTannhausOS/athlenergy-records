-- Durchgang 3: Regeln und Tabellenrechte der vier Tabellen aus Abschnitt 10 (nur lesen).
select tablename, policyname, cmd, coalesce(qual,'-') as using_, coalesce(with_check,'-') as check_
  from pg_policies where schemaname='public' and tablename in ('daily_loads','cmj_tests','submax_hr_tests','injury_events')
  order by tablename, cmd, policyname;
select 'GRANT ' || table_name || ' ' || string_agg(privilege_type, ',' order by privilege_type)
  from information_schema.role_table_grants
  where table_schema='public' and grantee='authenticated' and table_name in ('daily_loads','cmj_tests','submax_hr_tests','injury_events')
  group by table_name order by table_name;
select 'can_view_player=' || count(*) from pg_proc where oid = to_regprocedure('public.can_view_player(uuid)');
select 'zz-Regeln=' || count(*) from pg_policies where policyname like 'zz%';
select 'Merkwert vorab: daily_loads 61=' || (select count(*) from daily_loads where duration_min=61)
  || ' cmj probe=' || (select count(*) from cmj_tests where note='probe');
