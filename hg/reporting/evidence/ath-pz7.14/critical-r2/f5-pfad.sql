-- critical r2 F5: Text aus pg_policies der neun Tabellen unter drei search_path; nur lesend.
begin read only;
select 'standard' as pfad, current_setting('search_path') as sp, count(*), md5(string_agg(tablename||'|'||policyname||'|'||cmd||'|'||permissive||'|'||roles::text||'|'||coalesce(qual,'')||'|'||coalesce(with_check,''), E'\n' order by tablename, policyname))
from pg_policies where schemaname='public' and tablename in ('training_sessions','training_logs','wellness_entries','hrv_entries','daily_loads','cmj_tests','submax_hr_tests','diagnostics','load_entries');
set local search_path = public;
select 'public' as pfad, current_setting('search_path') as sp, count(*), md5(string_agg(tablename||'|'||policyname||'|'||cmd||'|'||permissive||'|'||roles::text||'|'||coalesce(qual,'')||'|'||coalesce(with_check,''), E'\n' order by tablename, policyname))
from pg_policies where schemaname='public' and tablename in ('training_sessions','training_logs','wellness_entries','hrv_entries','daily_loads','cmj_tests','submax_hr_tests','diagnostics','load_entries');
set local search_path = pg_catalog;
select 'pg_catalog' as pfad, current_setting('search_path') as sp, count(*), md5(string_agg(tablename||'|'||policyname||'|'||cmd||'|'||permissive||'|'||roles::text||'|'||coalesce(qual,'')||'|'||coalesce(with_check,''), E'\n' order by tablename, policyname))
from pg_policies where schemaname='public' and tablename in ('training_sessions','training_logs','wellness_entries','hrv_entries','daily_loads','cmj_tests','submax_hr_tests','diagnostics','load_entries');
rollback;
