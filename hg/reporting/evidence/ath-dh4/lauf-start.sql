-- Echter Lauf des Auftrags, Teil 1: eine faellige Probezeile (Demo-Spieler,
-- IP aus 192.0.2.0/24) und der Auftrag kurz auf jede Minute.
\set ON_ERROR_STOP 1
begin;
insert into public.vbg_consents (player_id, scope, status, token, token_expires_at, granted_at, signer_name, signer_relation, proof_ip, proof_user_agent, purposes)
select id, 'guardian', 'granted', 'probe-dh4-lauf', now() - interval '390 days', now() - interval '400 days', 'Probe Person', 'mutter', '192.0.2.10', 'Probe-UA/lauf', array['vbg']
  from public.profiles where role::text = 'player' and team_id is not null order by id limit 1;
select cron.alter_job((select jobid from cron.job where jobname = 'vbg_nachweise_loeschen'), schedule := '* * * * *');
commit;
select 'start', now(), (select schedule from cron.job where jobname = 'vbg_nachweise_loeschen'),
       (select count(*) from cron.job_run_details);
