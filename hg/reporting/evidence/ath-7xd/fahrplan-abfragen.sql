-- Fahrplan-Abfragen 0169, lokal: Zaehlabfrage, Zeile 0169 aus Schritt 1 (je Stand), 0168-einstellung (neu), 0169-C.
-- Aendert nichts: alle Staende in zurueckgerollten Transaktionen.
\pset footer off
\echo '== 0169-vorher (Zaehlabfrage) =='
with h as (select (now() at time zone 'Europe/Berlin')::date as heute),
z as (
  select p.role::text as rolle, p.active, p.team_id,
         p.access_until as eigen, t.access_until as mannschaft,
         c.access_until as verein, pc.access_until as profil_verein
  from public.profiles p
  left join public.teams t on t.id = p.team_id
  left join public.clubs c on c.id = t.club_id
  left join public.clubs pc on pc.id = p.club_id
)
select h.heute,
       count(*) filter (where rolle = 'player') as athleten,
       count(*) filter (where rolle = 'player' and eigen < h.heute) as gesperrt_eigenes_datum,
       count(*) filter (where rolle = 'player' and mannschaft < h.heute) as gesperrt_mannschaft,
       count(*) filter (where rolle = 'player' and verein < h.heute) as gesperrt_verein,
       count(*) filter (where rolle = 'player' and (eigen < h.heute or mannschaft < h.heute or verein < h.heute)) as gesperrt_zusammen,
       count(*) filter (where rolle = 'player' and active and (eigen < h.heute or mannschaft < h.heute or verein < h.heute)) as davon_aktiv,
       count(*) filter (where rolle = 'player' and h.heute in (eigen, mannschaft, verein) and not coalesce(eigen < h.heute or mannschaft < h.heute or verein < h.heute, false)) as letzter_gueltiger_tag_heute,
       count(*) filter (where rolle <> 'player' and (eigen < h.heute or mannschaft < h.heute or verein < h.heute)) as andere_rollen_vergangenes_datum,
       (select string_agg(r || ': ' || n, ', ' order by r) from (select rolle as r, count(*) as n from z where rolle <> 'player' and (eigen < h.heute or mannschaft < h.heute or verein < h.heute) group by rolle) x) as andere_rollen_je_rolle,
       count(*) filter (where rolle = 'player' and team_id is null and profil_verein < h.heute) as ohne_mannschaft_profilverein_abgelaufen,
       count(*) filter (where rolle = 'player' and team_id is null and profil_verein < h.heute and not coalesce(eigen < h.heute, false)) as davon_bleiben_frei
from z cross join h group by h.heute;

\echo '== 0169-vorher mit Fristen (zurueckgerollt): ein Athlet eigenes Datum gestern, eine Mannschaft gestern, ein Athlet heute; Trainer gestern; ohne Mannschaft mit Profilverein gestern =='
begin;
create temp table probe_konten as
  select p.id, p.team_id, row_number() over (order by p.id) as nr
    from public.profiles p where p.role::text = 'player' and p.team_id is not null order by p.id limit 4;
update public.profiles set access_until = (now() at time zone 'Europe/Berlin')::date - 1 where id = (select id from probe_konten where nr = 1);
update public.profiles set access_until = (now() at time zone 'Europe/Berlin')::date where id = (select id from probe_konten where nr = 4);
update public.profiles set access_until = (now() at time zone 'Europe/Berlin')::date - 1 where id = (select id from public.profiles where role::text = 'trainer' order by id limit 1);
update public.teams set access_until = (now() at time zone 'Europe/Berlin')::date - 1 where id = (select team_id from probe_konten where nr = 2);
insert into public.clubs (id, name, access_until) values ('00000000-0000-0000-0000-0000000c0169', 'zz-zaehlprobe', (now() at time zone 'Europe/Berlin')::date - 1);
update public.profiles set team_id = null, club_id = '00000000-0000-0000-0000-0000000c0169'
 where id = (select p.id from public.profiles p where p.role::text = 'player' and p.team_id is not null and p.team_id not in (select team_id from probe_konten where nr = 2) and p.id not in (select id from probe_konten) order by p.id limit 1);
select (select count(*) from public.profiles where team_id = (select team_id from probe_konten where nr = 2) and role::text = 'player') as athleten_in_abgelaufener_mannschaft,
       (select team_id = (select team_id from probe_konten where nr = 2) from probe_konten where nr = 4) as nr4_in_derselben,
       (select team_id = (select team_id from probe_konten where nr = 2) from probe_konten where nr = 1) as nr1_in_derselben;
with h as (select (now() at time zone 'Europe/Berlin')::date as heute),
z as (
  select p.role::text as rolle, p.active, p.team_id,
         p.access_until as eigen, t.access_until as mannschaft,
         c.access_until as verein, pc.access_until as profil_verein
  from public.profiles p
  left join public.teams t on t.id = p.team_id
  left join public.clubs c on c.id = t.club_id
  left join public.clubs pc on pc.id = p.club_id
)
select h.heute,
       count(*) filter (where rolle = 'player') as athleten,
       count(*) filter (where rolle = 'player' and eigen < h.heute) as gesperrt_eigenes_datum,
       count(*) filter (where rolle = 'player' and mannschaft < h.heute) as gesperrt_mannschaft,
       count(*) filter (where rolle = 'player' and verein < h.heute) as gesperrt_verein,
       count(*) filter (where rolle = 'player' and (eigen < h.heute or mannschaft < h.heute or verein < h.heute)) as gesperrt_zusammen,
       count(*) filter (where rolle = 'player' and active and (eigen < h.heute or mannschaft < h.heute or verein < h.heute)) as davon_aktiv,
       count(*) filter (where rolle = 'player' and h.heute in (eigen, mannschaft, verein) and not coalesce(eigen < h.heute or mannschaft < h.heute or verein < h.heute, false)) as letzter_gueltiger_tag_heute,
       count(*) filter (where rolle <> 'player' and (eigen < h.heute or mannschaft < h.heute or verein < h.heute)) as andere_rollen_vergangenes_datum,
       (select string_agg(r || ': ' || n, ', ' order by r) from (select rolle as r, count(*) as n from z where rolle <> 'player' and (eigen < h.heute or mannschaft < h.heute or verein < h.heute) group by rolle) x) as andere_rollen_je_rolle,
       count(*) filter (where rolle = 'player' and team_id is null and profil_verein < h.heute) as ohne_mannschaft_profilverein_abgelaufen,
       count(*) filter (where rolle = 'player' and team_id is null and profil_verein < h.heute and not coalesce(eigen < h.heute, false)) as davon_bleiben_frei
from z cross join h group by h.heute;
-- Gegenrechnung mit der Regel selbst (zugang_abgelaufen, Verein der Mannschaft): muss gesperrt_zusammen sein.
select count(*) as gesperrt_nach_regel
  from public.profiles p left join public.teams t on t.id = p.team_id left join public.clubs c on c.id = t.club_id
 where public.zugang_abgelaufen(p.role::text, p.access_until, t.access_until, c.access_until, now());
rollback;

\echo '== Schritt 1, Zeile 0169: jetzt (0169 eingespielt) =='
select ('0169', coalesce((select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) = '529a7ab3e0ba630e2717ed414e279556' from pg_proc where oid = to_regprocedure('public.zugang_pruefen()')), false) and to_regprocedure('public.zugang_abgelaufen(text, date, date, date, timestamptz)') is not null and not coalesce(has_function_privilege('authenticated', to_regprocedure('public.zugang_abgelaufen(text, date, date, date, timestamptz)'), 'execute'), true)) as zeile;

\echo '== Schritt 1, Zeile 0169: Rumpf wie 0168 (erneutes 0168 oder Rueckweg 0169), zurueckgerollt =='
begin;
create or replace function public.zugang_pruefen()
returns void
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  -- lib/auth/zugangGesperrt, kontoGesperrt, erste Bedingung (deaktiviert):
  -- `konto.active === false`. Die Frist steht ab 0169 daneben.
  -- Keine Zeile sperrt nicht (lib/auth leitet dann auf /login).
  if exists (select 1 from public.profiles where id = auth.uid() and active = false) then
    raise sqlstate 'PT403' using message = 'Konto deaktiviert';
  end if;
end
$$;
select ('0169', coalesce((select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) = '529a7ab3e0ba630e2717ed414e279556' from pg_proc where oid = to_regprocedure('public.zugang_pruefen()')), false) and to_regprocedure('public.zugang_abgelaufen(text, date, date, date, timestamptz)') is not null and not coalesce(has_function_privilege('authenticated', to_regprocedure('public.zugang_abgelaufen(text, date, date, date, timestamptz)'), 'execute'), true)) as zeile;
\echo '== 0168-einstellung (neu) in diesem Stand: rumpf muss 0168 sein =='
select exists (select 1 from pg_roles r cross join lateral unnest(r.rolconfig) c where r.rolname = 'authenticator' and c = 'pgrst.db_pre_request=public.zugang_pruefen') as einstellung_steht,
       to_regprocedure('public.zugang_pruefen()') is not null as funktion_da,
       coalesce(has_function_privilege('authenticated', to_regprocedure('public.zugang_pruefen()'), 'execute'), false) as authenticated_darf,
       coalesce(has_function_privilege('service_role', to_regprocedure('public.zugang_pruefen()'), 'execute'), false) as service_role_darf,
       coalesce(has_function_privilege('anon', to_regprocedure('public.zugang_pruefen()'), 'execute'), false) as anon_darf,
       (select case md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) when '529a7ab3e0ba630e2717ed414e279556' then '0169' when '1fcb9898e2288e46c8270b60fdcabd96' then '0168' when '146a45ea30f8dae1a12a7f337b266f44' then '0168' else 'unbekannt' end
          from pg_proc where oid = to_regprocedure('public.zugang_pruefen()')) as rumpf;
rollback;

\echo '== Schritt 1, Zeile 0169: authenticated darf zugang_abgelaufen, zurueckgerollt =='
begin;
grant execute on function public.zugang_abgelaufen(text, date, date, date, timestamptz) to authenticated;
select ('0169', coalesce((select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) = '529a7ab3e0ba630e2717ed414e279556' from pg_proc where oid = to_regprocedure('public.zugang_pruefen()')), false) and to_regprocedure('public.zugang_abgelaufen(text, date, date, date, timestamptz)') is not null and not coalesce(has_function_privilege('authenticated', to_regprocedure('public.zugang_abgelaufen(text, date, date, date, timestamptz)'), 'execute'), true)) as zeile;
rollback;

\echo '== 0168-einstellung (neu), jetzt: rumpf muss 0169 sein =='
select exists (select 1 from pg_roles r cross join lateral unnest(r.rolconfig) c where r.rolname = 'authenticator' and c = 'pgrst.db_pre_request=public.zugang_pruefen') as einstellung_steht,
       to_regprocedure('public.zugang_pruefen()') is not null as funktion_da,
       coalesce(has_function_privilege('authenticated', to_regprocedure('public.zugang_pruefen()'), 'execute'), false) as authenticated_darf,
       coalesce(has_function_privilege('service_role', to_regprocedure('public.zugang_pruefen()'), 'execute'), false) as service_role_darf,
       coalesce(has_function_privilege('anon', to_regprocedure('public.zugang_pruefen()'), 'execute'), false) as anon_darf,
       (select case md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) when '529a7ab3e0ba630e2717ed414e279556' then '0169' when '1fcb9898e2288e46c8270b60fdcabd96' then '0168' when '146a45ea30f8dae1a12a7f337b266f44' then '0168' else 'unbekannt' end
          from pg_proc where oid = to_regprocedure('public.zugang_pruefen()')) as rumpf;

\echo '== 0169-C, jetzt =='
select coalesce((select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) = '529a7ab3e0ba630e2717ed414e279556' from pg_proc where oid = to_regprocedure('public.zugang_pruefen()')), false) as rumpf_0169,
       to_regprocedure('public.zugang_abgelaufen(text, date, date, date, timestamptz)') is not null as regel_da,
       coalesce((select not prosecdef and provolatile = 'i' from pg_proc where oid = to_regprocedure('public.zugang_abgelaufen(text, date, date, date, timestamptz)')), false) as regel_rein,
       coalesce((select string_agg(r, ', ') from unnest(array['anon', 'authenticated', 'service_role', 'authenticator']) r
                  where has_function_privilege(r, to_regprocedure('public.zugang_abgelaufen(text, date, date, date, timestamptz)'), 'execute')), 'keine') as regel_ausfuehren_duerfen,
       public.zugang_abgelaufen('player', (now() at time zone 'Europe/Berlin')::date - 1, null, null, now()) as gestern_gesperrt,
       public.zugang_abgelaufen('player', (now() at time zone 'Europe/Berlin')::date, null, null, now()) as heute_gesperrt;
