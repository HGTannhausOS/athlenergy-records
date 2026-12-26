-- critical r2: Stand nach allen Laeufen, nur lesend
begin read only;
select count(*) as regeln_neun, md5(string_agg(tablename||'|'||policyname||'|'||cmd||'|'||permissive||'|'||roles::text||'|'||coalesce(qual,'')||'|'||coalesce(with_check,''), E'\n' order by tablename, policyname)) as md5_neun
from pg_policies where schemaname='public' and tablename in ('training_sessions','training_logs','wellness_entries','hrv_entries','daily_loads','cmj_tests','submax_hr_tests','diagnostics','load_entries');
select count(*) as regeln_public from pg_policies where schemaname = 'public';
select (select count(*) from profiles) profile, (select count(*) from friendships) freundschaften, (select count(*) from staff_teams) staff_teams,
       (select count(*) from load_entries) load_entries, (select count(*) from profiles where team_id is null) ohne_mannschaft;
select count(*) as funktionen_public, md5(string_agg(pg_get_functiondef(p.oid), '' order by p.proname, p.oid)) as md5_funktionen
from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.prokind = 'f';
select position('addressee_id' in pg_get_functiondef('public.lesbare_spieler_kraft()'::regprocedure)) > 0 as kraft_beide_seiten;
rollback;
