-- Probe 2: Zustimmen als Physio, zweimal, mit den Rechten des Physios –
-- dieselben zwei Schreibschritte wie src/app/consent/physio/page.tsx:
--   1. consent_records: upsert ignoreDuplicates -> INSERT ... ON CONFLICT (profile_id, version) DO NOTHING
--   2. profiles: update consent_accepted_at ... select("id") -> UPDATE ... RETURNING id
-- So laeuft eine PostgREST-Anfrage: Rolle authenticated, Anspruch `sub` in
-- request.jwt.claims, RLS greift. Eine Transaktion, am Ende rollback.
\pset pager off
\set physio 'c08e1d21-bbd3-4b31-bb00-7757bdc38f17'

\echo '=== Stand vor der Transaktion ==='
select version, role_scope from public.consent_records where profile_id = :'physio' order by version;
select consent_accepted_at is not null as hat_zustimmung from public.profiles where id = :'physio';

\set ON_ERROR_STOP 1
begin;

\echo '=== Ausgangslage nach dem Befehl beim grossen Update: Zustimmung leer ==='
update public.profiles set consent_accepted_at = null where id = :'physio';

select set_config('request.jwt.claims', json_build_object('sub', :'physio', 'role', 'authenticated')::text, true);
set local role authenticated;
select auth.uid() = :'physio' as uid_ist_physio, current_user;

\echo '=== Klick 1, Schritt 1: Nachweis (erwartet INSERT 0 1) ==='
insert into public.consent_records (profile_id, version, role_scope)
values (:'physio', 'physio-v2', 'physio')
on conflict (profile_id, version) do nothing;

\echo '=== Teilerfolg: Schritt 2 gilt als gescheitert (Zustimmung bleibt leer) ==='
reset role;
update public.profiles set consent_accepted_at = null where id = :'physio';
set local role authenticated;

\echo '=== Klick 2, Schritt 1: Zeile physio-v2 steht schon (erwartet INSERT 0 0, kein Fehler) ==='
insert into public.consent_records (profile_id, version, role_scope)
values (:'physio', 'physio-v2', 'physio')
on conflict (profile_id, version) do nothing;

\echo '=== Klick 2, Schritt 2: Zustimmung (erwartet 1 Zeile) ==='
update public.profiles set consent_accepted_at = now() where id = :'physio' returning id = :'physio' as ist_physio;

\echo '=== Klick 3 (zweite Bestaetigung bei schon offener Zustimmung): beide Schritte gelingen ==='
insert into public.consent_records (profile_id, version, role_scope)
values (:'physio', 'physio-v2', 'physio')
on conflict (profile_id, version) do nothing;
update public.profiles set consent_accepted_at = now() where id = :'physio' returning id = :'physio' as ist_physio;

\echo '=== Was der Physio selbst sieht ==='
select version, role_scope from public.consent_records where profile_id = :'physio' order by version;

\echo '=== Gegenprobe a: alte upsert-Form (DO UPDATE) mit physio-v2, Zeile steht (muss scheitern) ==='
\set ON_ERROR_STOP 0
savepoint alt_v2;
insert into public.consent_records (profile_id, version, role_scope)
values (:'physio', 'physio-v2', 'physio')
on conflict (profile_id, version) do update
  set profile_id = excluded.profile_id, version = excluded.version, role_scope = excluded.role_scope;
rollback to savepoint alt_v2;

\echo '=== Gegenprobe b: alter Code (physio-v1, DO UPDATE), Zeile physio-v1 steht (muss scheitern) ==='
savepoint alt_v1;
insert into public.consent_records (profile_id, version, role_scope)
values (:'physio', 'physio-v1', 'physio')
on conflict (profile_id, version) do update
  set profile_id = excluded.profile_id, version = excluded.version, role_scope = excluded.role_scope;
rollback to savepoint alt_v1;
\set ON_ERROR_STOP 1

\echo '=== Gegenprobe c: Nachweis fuer ein fremdes Profil (muss an der Insert-Regel scheitern) ==='
\set ON_ERROR_STOP 0
savepoint fremd;
insert into public.consent_records (profile_id, version, role_scope)
values ('a050886a-b439-45a8-b3cf-85913cbc1e93', 'physio-v2', 'physio')
on conflict (profile_id, version) do nothing;
rollback to savepoint fremd;
\set ON_ERROR_STOP 1

select current_user as noch_als;
reset role;
rollback;

\echo '=== Stand nach dem rollback (muss gleich dem ersten sein) ==='
select version, role_scope from public.consent_records where profile_id = :'physio' order by version;
select consent_accepted_at is not null as hat_zustimmung from public.profiles where id = :'physio';
