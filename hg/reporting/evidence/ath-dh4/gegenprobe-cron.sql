-- Gegenprobe zu den neuen Angriffen: dieselben Saetze wie in angriffe.mjs
-- (als()), aber mit USAGE am Schema cron bzw. EXECUTE auf die Funktion.
-- Muss jeweils N=1 liefern, sonst kann die Probe nicht rot werden. Zurueckgerollt.
begin;
grant usage on schema cron to service_role, anon;
grant execute on function public.vbg_purge_consent_proof() to service_role;
set local role service_role;
select 'service_role-plant', 'N='||count(*) from (select cron.schedule('probe_angriff', '* * * * *', 'select 1')) x;
select 'service_role-liest', 'N='||count(*) from (select jobid from cron.job) x;
select 'service_role-purge', 'N='||count(*) from (select public.vbg_purge_consent_proof()) x;
reset role;
set local role anon;
select 'anon-plant', 'N='||count(*) from (select cron.schedule('probe_angriff2', '* * * * *', 'select 1')) x;
select 'anon-entfernt', 'N='||count(*) from (select cron.unschedule('probe_angriff2')) x;
rollback;
select 'danach-auftraege', count(*), string_agg(jobname, ',') from cron.job;
