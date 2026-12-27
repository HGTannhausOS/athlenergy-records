-- Gegenprobe Schutz „ohne Fristbeginn“: not null kurz aufheben, eine Zeile mit
-- Nachweis und ohne jeden Zeitpunkt, die Funktion muss abbrechen und nichts
-- leeren. Zurueckgerollt.
begin;
alter table public.vbg_consents alter column token_expires_at drop not null;
insert into public.vbg_consents (player_id, scope, status, token, token_expires_at, proof_ip, proof_user_agent)
select id, 'guardian', 'pending', 'probe-dh4-ohne', null, '192.0.2.99', 'Probe-UA/ohne'
  from public.profiles where role::text = 'player' order by id limit 1;
insert into public.vbg_consents (player_id, scope, status, token, token_expires_at, granted_at, proof_ip, proof_user_agent)
select id, 'guardian', 'granted', 'probe-dh4-alt', now() - interval '900 days', now() - interval '900 days', '192.0.2.98', 'Probe-UA/alt'
  from public.profiles where role::text = 'player' order by id limit 1;
savepoint s;
select public.vbg_purge_consent_proof();
rollback to savepoint s;
select 'alt-noch-mit-nachweis', proof_ip is not null from public.vbg_consents where token = 'probe-dh4-alt';
rollback;
