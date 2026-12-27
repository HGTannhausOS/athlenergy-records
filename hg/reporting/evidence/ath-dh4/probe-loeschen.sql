-- Probe ath-dh4: was vbg_purge_consent_proof() (0159) leert und was bleibt.
-- Nur Demo-Daten, alles in EINER Transaktion, am Ende zurueckgerollt.
-- IP-Adressen aus dem Dokumentationsbereich 192.0.2.0/24.
\set ON_ERROR_STOP 1
begin;

-- Spieler: A im Demo-Verein (Frist 365), C in einem Probeverein (Frist 30),
-- B ohne Mannschaft (dann 365 Tage).
create temp table probe_sp on commit drop as
select (select id from public.profiles where role::text = 'player' and team_id is not null order by id limit 1 offset 0) as a,
       (select id from public.profiles where role::text = 'player' and team_id is not null order by id limit 1 offset 1) as b,
       (select id from public.profiles where role::text = 'player' and team_id is not null order by id limit 1 offset 2) as c;
select 'spieler-da', (a is not null and b is not null and c is not null and a <> b and b <> c and a <> c) from probe_sp;
select 'frist-verein-a', s.proof_retention_days
  from probe_sp x join public.profiles p on p.id = x.a join public.teams t on t.id = p.team_id
  join public.vbg_controller_settings s on s.club_id = t.club_id;

insert into public.clubs (id, name) values ('00000000-0000-0000-0000-0000000000d1', 'Probeverein dh4');
insert into public.teams (id, name, club_id) values ('00000000-0000-0000-0000-0000000000d2', 'Probe dh4', '00000000-0000-0000-0000-0000000000d1');
insert into public.vbg_controller_settings (club_id, proof_retention_days) values ('00000000-0000-0000-0000-0000000000d1', 30);
update public.profiles set team_id = '00000000-0000-0000-0000-0000000000d2' where id = (select c from probe_sp);
update public.profiles set team_id = null where id = (select b from probe_sp);

-- nr | Spieler | status | granted_at | revoked_at | token_expires_at | guardian2_at | minor_cosign_at | ip | erwartet
create temp table probe_faelle (nr int, sp text, status text, granted int, revoked int, expires int, g2 int, minor int, nur_ua boolean, erwartet text, was text) on commit drop;
insert into probe_faelle values
  ( 1, 'a', 'granted', -400, null,  -390, null, null, false, 'leer',  'erteilt vor 400 Tagen, Frist 365'),
  ( 2, 'a', 'granted', -300, null,  -290, null, null, false, 'bleibt','erteilt vor 300 Tagen, Frist 365'),
  ( 3, 'a', 'revoked', -400,  -10,  -390, null, null, false, 'leer',  'erteilt vor 400, widerrufen vor 10 Tagen: Beginn granted_at'),
  ( 4, 'a', 'pending', null, null,  -380, null, null, false, 'leer',  'nur erste Unterschrift, Link vor 380 Tagen abgelaufen'),
  ( 5, 'a', 'pending', null, null,  -300, null, null, false, 'bleibt','nur erste Unterschrift, Link vor 300 Tagen abgelaufen'),
  ( 6, 'a', 'pending', null, null,     5, null, null, false, 'bleibt','Link noch 5 Tage offen'),
  ( 7, 'a', 'revoked', null, -370,  -390, null, null, false, 'leer',  'nie erteilt, widerrufen vor 370 Tagen'),
  ( 8, 'a', 'revoked', null, -100,  -400, null, null, false, 'bleibt','nie erteilt, Link vor 400 abgelaufen, aber widerrufen vor 100 Tagen'),
  ( 9, 'a', 'pending', null, null,  -400,  -50, null, false, 'bleibt','zweite Unterschrift vor 50 Tagen, Mitzeichnung fehlt'),
  (10, 'a', 'pending', null, null,  -380, null, -370, false, 'leer',  'Mitzeichnung vor 370, Link vor 380 abgelaufen'),
  (11, 'a', 'granted', -400, null,  -390, null, null, true,  'leer',  'nur Browserkennung, keine IP'),
  (12, 'c', 'granted',  -60, null,   -50, null, null, false, 'leer',  'Verein mit Frist 30: erteilt vor 60 Tagen'),
  (13, 'c', 'pending', null, null,   -20, null, null, false, 'bleibt','Verein mit Frist 30: Link vor 20 Tagen abgelaufen'),
  (14, 'b', 'granted', -200, null,  -190, null, null, false, 'bleibt','ohne Mannschaft (365): erteilt vor 200 Tagen'),
  (15, 'b', 'pending', null, null,  -366, null, null, false, 'leer',  'ohne Mannschaft (365): Link vor 366 Tagen abgelaufen'),
  (16, 'a', 'granted',  -60, null,   -50, null, null, false, 'bleibt','Demo-Verein (365): erteilt vor 60 Tagen, wie Nr. 12');

insert into public.vbg_consents (player_id, scope, status, token, token_expires_at, granted_at, revoked_at,
                                 guardian2_at, minor_cosign_at, signer_name, signer_relation, proof_ip, proof_user_agent,
                                 purposes, created_at)
select case f.sp when 'a' then x.a when 'b' then x.b else x.c end, 'guardian', f.status,
       'probe-dh4-' || lpad(f.nr::text, 2, '0'),
       now() + make_interval(days => f.expires),
       case when f.granted is null then null else now() + make_interval(days => f.granted) end,
       case when f.revoked is null then null else now() + make_interval(days => f.revoked) end,
       case when f.g2 is null then null else now() + make_interval(days => f.g2) end,
       case when f.minor is null then null else now() + make_interval(days => f.minor) end,
       'Probe Person', 'mutter',
       case when f.nur_ua then null else '192.0.2.' || f.nr end, 'Probe-UA/' || f.nr,
       array['vbg'], now() - interval '800 days'
from probe_faelle f cross join probe_sp x;

-- Einwilligung ohne die zwei Nachweisspalten, je Zeile, VORHER
create temp table probe_vorher on commit drop as
select id, md5((to_jsonb(c) - 'proof_ip' - 'proof_user_agent')::text) as rest,
       proof_ip is not null or proof_user_agent is not null as nachweis
from public.vbg_consents c;

-- HGs Abfrage (Kopf von 0159, woertlich), VOR dem Lauf
\echo === HG-Abfrage vorher
select c.status,
       c.granted_at is not null as erteilt,
       count(*) as mit_nachweis,
       count(*) filter (where coalesce(c.granted_at,
                greatest(c.guardian2_at, c.minor_cosign_at, c.revoked_at, c.token_expires_at))
              < now() - make_interval(days => coalesce((
                  select s.proof_retention_days
                    from public.vbg_controller_settings s
                    join public.profiles p on p.id = c.player_id
                    join public.teams t on t.id = p.team_id
                   where s.club_id = t.club_id), 365))) as erster_lauf_leert,
       count(*) filter (where coalesce(c.granted_at,
                greatest(c.guardian2_at, c.minor_cosign_at, c.revoked_at, c.token_expires_at)) is null) as ohne_fristbeginn
from public.vbg_consents c
where c.proof_ip is not null or c.proof_user_agent is not null
group by 1, 2
order by 1, 2;

\echo === Funktion
select 'funktion-leert', public.vbg_purge_consent_proof();

\echo === je Fall
select f.nr, f.erwartet,
       case when c.proof_ip is null and c.proof_user_agent is null then 'leer' else 'bleibt' end as ergebnis,
       case when f.erwartet = case when c.proof_ip is null and c.proof_user_agent is null then 'leer' else 'bleibt' end
            then 'ok' else '!!! FALSCH' end as pruefung,
       f.was
from probe_faelle f join public.vbg_consents c on c.token = 'probe-dh4-' || lpad(f.nr::text, 2, '0')
order by f.nr;

\echo === Demo-Zeilen (nicht Probe)
select 'demo', count(*) as zeilen, count(*) filter (where c.proof_ip is not null or c.proof_user_agent is not null) as mit_nachweis_nachher,
       count(*) filter (where v.nachweis) as mit_nachweis_vorher
from public.vbg_consents c join probe_vorher v on v.id = c.id where c.token not like 'probe-dh4-%';

\echo === Einwilligung sonst unveraendert (alle Zeilen, ohne die zwei Spalten)
select 'rest-gleich', count(*) filter (where v.rest = md5((to_jsonb(c) - 'proof_ip' - 'proof_user_agent')::text)) as gleich,
       count(*) as zeilen
from public.vbg_consents c join probe_vorher v on v.id = c.id;

\echo === zweiter Lauf direkt danach
select 'zweiter-lauf-leert', public.vbg_purge_consent_proof();

rollback;
