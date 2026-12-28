-- Zustand nach 0159 (aendert nichts)
select 'migration', version, name from supabase_migrations.schema_migrations where version = '0159';
select 'ext', e.extversion, e.extnamespace::regnamespace, e.extowner::regrole from pg_extension e where extname = 'pg_cron';
select 'fn', md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')), proacl::text, proowner::regrole, prosecdef, proconfig::text
  from pg_proc where oid = 'public.vbg_purge_consent_proof()'::regprocedure;
select 'job', jobid, jobname, schedule, command, username, active, database from cron.job order by jobid;
select 'cron-tz', current_setting('cron.timezone', true), current_setting('cron.database_name', true);
