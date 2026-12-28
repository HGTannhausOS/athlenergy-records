-- Katalog der Funktion und des Auftrags (aendert nichts)
select 'fn', md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')), proacl::text, proowner::regrole, prosecdef, proconfig::text,
       md5(obj_description(oid, 'pg_proc'))
  from pg_proc where oid = 'public.vbg_purge_consent_proof()'::regprocedure;
select 'ext', count(*) from pg_extension where extname = 'pg_cron';
select 'jobs', count(*), coalesce(string_agg(jobname || ' ' || schedule, ','), '-') from cron.job;
select 'cron-acl', nspacl::text from pg_namespace where nspname = 'cron';
