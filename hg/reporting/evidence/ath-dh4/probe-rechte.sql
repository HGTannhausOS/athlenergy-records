-- Rechteprobe ath-dh4 nach 0159: jede Rolle der Datenbank (ohne die
-- eingebauten pg_*), Recht am Schema cron, an seinen Funktionen und Tabellen
-- und an vbg_purge_consent_proof. Aendert nichts.
select r.rolname as rolle,
       has_schema_privilege(r.oid, 'cron', 'usage') as cron_nutzung,
       has_function_privilege(r.oid, 'cron.schedule(text,text,text)', 'execute') as schedule,
       has_function_privilege(r.oid, 'cron.schedule(text,text)', 'execute') as schedule2,
       has_function_privilege(r.oid, 'cron.unschedule(bigint)', 'execute') as unschedule_id,
       has_function_privilege(r.oid, 'cron.unschedule(text)', 'execute') as unschedule_name,
       has_function_privilege(r.oid, 'cron.alter_job(bigint,text,text,text,text,boolean)', 'execute') as alter_job,
       has_function_privilege(r.oid, 'cron.schedule_in_database(text,text,text,text,text,boolean)', 'execute') as in_database,
       has_table_privilege(r.oid, 'cron.job', 'select') as job_lesen,
       has_table_privilege(r.oid, 'cron.job', 'insert,update,delete') as job_schreiben,
       has_table_privilege(r.oid, 'cron.job_run_details', 'select') as protokoll_lesen,
       has_function_privilege(r.oid, 'public.vbg_purge_consent_proof()', 'execute') as purge
from pg_roles r
where r.rolname not like 'pg\_%'
order by r.rolname;

select 'acl-schema', nspacl::text from pg_namespace where nspname = 'cron';
select 'acl-purge', proacl::text from pg_proc where oid = 'public.vbg_purge_consent_proof()'::regprocedure;
