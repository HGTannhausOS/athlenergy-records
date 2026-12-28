-- Echter Lauf des Auftrags, Teil 2: Protokoll lesen, Zeitplan zurueck,
-- Probezeile weg.
\set ON_ERROR_STOP 1
select 'protokoll', d.runid, d.status, d.return_message, d.username, d.command, d.start_time, d.end_time
  from cron.job_run_details d join cron.job j on j.jobid = d.jobid
 where j.jobname = 'vbg_nachweise_loeschen' order by d.start_time;
select 'probezeile', proof_ip is null as ip_leer, proof_user_agent is null as ua_leer, signer_name, status, granted_at is not null as erteilt
  from public.vbg_consents where token = 'probe-dh4-lauf';
select 'demo-mit-nachweis', count(*) from public.vbg_consents where token <> 'probe-dh4-lauf' and (proof_ip is not null or proof_user_agent is not null);
begin;
select cron.alter_job((select jobid from cron.job where jobname = 'vbg_nachweise_loeschen'), schedule := '17 3 * * *');
delete from public.vbg_consents where token = 'probe-dh4-lauf';
commit;
select 'nachher', jobname, schedule, command, username, active from cron.job;
select 'probezeile-weg', count(*) from public.vbg_consents where token like 'probe-dh4-%';
