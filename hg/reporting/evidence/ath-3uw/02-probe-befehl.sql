-- Probe 1: der Befehl aus docs/grosses-update.md, Abschnitt „ath-3uw“.
-- Alles in EINER Transaktion, am Ende rollback. Nur Demodaten (lokal).
-- Physio A = Demo-Physio (hat nur physio-v1). Physio B = der Demo-Trainer,
-- in dieser Transaktion zum Physio gemacht, mit physio-v2 schon bestaetigt.
\set ON_ERROR_STOP 1
\pset pager off
\set physio_a 'c08e1d21-bbd3-4b31-bb00-7757bdc38f17'
\set physio_b '56e230e5-0730-4460-99b7-524885dde24a'

\echo '=== Stand vor der Transaktion (Zaehlabfrage wie im Fahrplan) ==='
select coalesce(p.role::text, '(ohne Rolle)') as rolle,
  count(*) as profile,
  count(p.consent_accepted_at) as mit_zustimmung,
  count(*) filter (where p.role = 'physio' and p.consent_accepted_at is not null
    and not exists (select 1 from public.consent_records c
                    where c.profile_id = p.id and c.version = 'physio-v2')) as wird_geleert,
  count(*) filter (where exists (select 1 from public.consent_records c
                    where c.profile_id = p.id and c.version = 'physio-v2')) as mit_physio_v2,
  coalesce(sum((select count(*) from public.consent_records c where c.profile_id = p.id)), 0) as einwilligungen
from public.profiles p
group by 1 order by 1;

begin;

\echo '=== Vorbereitung: Physio B (physio-v2 bestaetigt) ==='
update public.profiles set role = 'physio' where id = :'physio_b';
insert into public.consent_records (profile_id, version, role_scope)
values (:'physio_b', 'physio-v2', 'physio');

\echo '=== Zaehlabfrage mit Physio A und B ==='
select coalesce(p.role::text, '(ohne Rolle)') as rolle,
  count(*) as profile,
  count(p.consent_accepted_at) as mit_zustimmung,
  count(*) filter (where p.role = 'physio' and p.consent_accepted_at is not null
    and not exists (select 1 from public.consent_records c
                    where c.profile_id = p.id and c.version = 'physio-v2')) as wird_geleert,
  count(*) filter (where exists (select 1 from public.consent_records c
                    where c.profile_id = p.id and c.version = 'physio-v2')) as mit_physio_v2,
  coalesce(sum((select count(*) from public.consent_records c where c.profile_id = p.id)), 0) as einwilligungen
from public.profiles p
group by 1 order by 1;

\echo '=== Gegenprobe: Befehl OHNE Ausschluss ueber consent_records (muss B mitnehmen: 2) ==='
savepoint gegenprobe;
with geleert as (
  update public.profiles p
  set consent_accepted_at = null
  where p.role = 'physio'
    and p.consent_accepted_at is not null
  returning 1
)
select count(*) as geleert from geleert;
rollback to savepoint gegenprobe;

\echo '=== Befehl, erster Lauf (erwartet 1: nur A) ==='
with geleert as (
  update public.profiles p
  set consent_accepted_at = null
  where p.role = 'physio'
    and p.consent_accepted_at is not null
    and not exists (
      select 1 from public.consent_records c
      where c.profile_id = p.id and c.version = 'physio-v2'
    )
  returning 1
)
select count(*) as geleert from geleert;

select id = :'physio_a' as ist_a, id = :'physio_b' as ist_b, consent_accepted_at is not null as hat_zustimmung
from public.profiles where id in (:'physio_a', :'physio_b') order by 1 desc;

\echo '=== Pruefabfrage nach dem ersten Lauf ==='
select coalesce(p.role::text, '(ohne Rolle)') as rolle,
  count(*) as profile,
  count(p.consent_accepted_at) as mit_zustimmung,
  count(*) filter (where p.role = 'physio' and p.consent_accepted_at is not null
    and not exists (select 1 from public.consent_records c
                    where c.profile_id = p.id and c.version = 'physio-v2')) as wird_geleert,
  count(*) filter (where exists (select 1 from public.consent_records c
                    where c.profile_id = p.id and c.version = 'physio-v2')) as mit_physio_v2,
  coalesce(sum((select count(*) from public.consent_records c where c.profile_id = p.id)), 0) as einwilligungen
from public.profiles p
group by 1 order by 1;

\echo '=== Befehl, zweiter Lauf sofort (erwartet 0) ==='
with geleert as (
  update public.profiles p
  set consent_accepted_at = null
  where p.role = 'physio'
    and p.consent_accepted_at is not null
    and not exists (
      select 1 from public.consent_records c
      where c.profile_id = p.id and c.version = 'physio-v2'
    )
  returning 1
)
select count(*) as geleert from geleert;

\echo '=== Physio A bestaetigt physio-v2 wie die Seite, mit eigenen Rechten ==='
select set_config('request.jwt.claims', json_build_object('sub', :'physio_a', 'role', 'authenticated')::text, true);
set local role authenticated;
select auth.uid() = :'physio_a' as uid_ist_a, current_user;
insert into public.consent_records (profile_id, version, role_scope)
values (:'physio_a', 'physio-v2', 'physio')
on conflict (profile_id, version) do nothing;
update public.profiles set consent_accepted_at = now() where id = :'physio_a' returning id = :'physio_a' as ist_a;
reset role;

\echo '=== Befehl, dritter Lauf nach der Bestaetigung (erwartet 0: A und B haben physio-v2) ==='
with geleert as (
  update public.profiles p
  set consent_accepted_at = null
  where p.role = 'physio'
    and p.consent_accepted_at is not null
    and not exists (
      select 1 from public.consent_records c
      where c.profile_id = p.id and c.version = 'physio-v2'
    )
  returning 1
)
select count(*) as geleert from geleert;

select coalesce(p.role::text, '(ohne Rolle)') as rolle,
  count(*) as profile,
  count(p.consent_accepted_at) as mit_zustimmung,
  count(*) filter (where p.role = 'physio' and p.consent_accepted_at is not null
    and not exists (select 1 from public.consent_records c
                    where c.profile_id = p.id and c.version = 'physio-v2')) as wird_geleert,
  count(*) filter (where exists (select 1 from public.consent_records c
                    where c.profile_id = p.id and c.version = 'physio-v2')) as mit_physio_v2,
  coalesce(sum((select count(*) from public.consent_records c where c.profile_id = p.id)), 0) as einwilligungen
from public.profiles p
group by 1 order by 1;

\echo '=== Rueckweg-Befehl (nur bei Code zurueck): A ohne Zustimmung, mit physio-v1 ==='
update public.profiles set consent_accepted_at = null where id = :'physio_a';
delete from public.consent_records where profile_id = :'physio_a' and version = 'physio-v2';
with zurueck as (
  update public.profiles p
  set consent_accepted_at = (
    select max(c.accepted_at) from public.consent_records c
    where c.profile_id = p.id and c.version = 'physio-v1'
  )
  where p.role = 'physio'
    and p.consent_accepted_at is null
    and exists (
      select 1 from public.consent_records c
      where c.profile_id = p.id and c.version = 'physio-v1'
    )
  returning 1
)
select count(*) as zurueck from zurueck;
select consent_accepted_at = (select accepted_at from public.consent_records
                              where profile_id = :'physio_a' and version = 'physio-v1') as zeit_aus_physio_v1
from public.profiles where id = :'physio_a';

rollback;

\echo '=== Stand nach dem rollback (muss gleich dem ersten sein) ==='
select coalesce(p.role::text, '(ohne Rolle)') as rolle,
  count(*) as profile,
  count(p.consent_accepted_at) as mit_zustimmung,
  count(*) filter (where p.role = 'physio' and p.consent_accepted_at is not null
    and not exists (select 1 from public.consent_records c
                    where c.profile_id = p.id and c.version = 'physio-v2')) as wird_geleert,
  count(*) filter (where exists (select 1 from public.consent_records c
                    where c.profile_id = p.id and c.version = 'physio-v2')) as mit_physio_v2,
  coalesce(sum((select count(*) from public.consent_records c where c.profile_id = p.id)), 0) as einwilligungen
from public.profiles p
group by 1 order by 1;
