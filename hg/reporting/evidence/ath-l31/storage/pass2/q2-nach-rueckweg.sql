\set ON_ERROR_STOP on
begin;
set local lock_timeout = '5s';
-- Rueckweg zu 0170: are_friends wieder wie in 0139 (Rumpf Zeichen fuer
-- Zeichen wie die Datei 0139 im Repo, md5 cd5615a9…), konto_gesperrt
-- entfernt. Bestaetigte Freunde lesen die Kraft- und Testwerte eines
-- gesperrten Kontos danach wieder (ath-l31 offen); die Vergleichsseite zeigt
-- dann wieder Werte statt „gerade kein Vergleich“.
--
-- BLEIBT: die Rechte von are_friends (CREATE OR REPLACE behaelt die
-- Rechteliste; ausfuehren duerfen authenticated und service_role, wie vor
-- 0170 auch), zugang_pruefen und zugang_abgelaufen (0169) unberuehrt.
--
-- SETZT VORAUS: are_friends ist da, und ihr Rumpf ist der aus 0170 oder schon
-- der aus 0139 (dann zweiter Lauf: aendert am Rumpf nichts, entfernt eine
-- uebrig gebliebene konto_gesperrt). Sonst Abbruch ohne Aenderung. Code:
-- keiner bestimmt (die Seite ruft are_friends mit und ohne 0170).
--
-- REIHENFOLGE: VOR dem Rueckweg 0169 (der bricht ab, solange konto_gesperrt
-- da ist, weil konto_gesperrt zugang_abgelaufen ruft).
--
-- VERLOREN: nichts, beide Funktionen speichern nichts. Darf zweimal laufen.
-- 0170 ist danach erneut einspielbar.
--
-- Kontrolle danach: Abfrage 0170-rueckweg im Fahrplan (Abschnitt 0170,
-- unter „Rueckweg zuerst“) -> rumpf_0139 t, rumpf_0170 f,
-- freunde_ausfuehren_duerfen „authenticated, service_role“,
-- sperre_funktionen 0. NICHT 0170-c: die ruft konto_gesperrt auf und bricht
-- nach dem Rueckweg mit „function … does not exist“ ab (Review ath-l31 r1,
-- Befund 4).
-- (begin der Datei entfernt)
set local lock_timeout = '5s';

do $pruef$
declare
  rumpf text;
begin
  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into rumpf
    from pg_proc where oid = to_regprocedure('public.are_friends(uuid, uuid)');
  if rumpf is null then
    raise exception '0170-Rueckweg abgebrochen, nichts geaendert: public.are_friends(uuid, uuid) fehlt. Ausgabe an mich.';
  end if;
  if rumpf not in ('f33862c4eae955ae8b18352928b7002c', 'cd5615a9e7c6707a5a3d4000bc03d12e') then
    raise exception '0170-Rueckweg abgebrochen, nichts geaendert: Der Rumpf von are_friends ist keiner aus dem Repo (md5 %). Ausgabe an mich.', rumpf;
  end if;

  drop table if exists pg_temp.vor_0170_rueckweg;
  create temp table vor_0170_rueckweg on commit drop as
  select concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                   p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                   p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                   pg_get_function_arguments(p.oid), pg_get_function_result(p.oid)) as merkmale
    from pg_proc p where p.oid = to_regprocedure('public.are_friends(uuid, uuid)');

  raise notice '0170-Rueckweg: Rumpf von are_friends vorher %', case rumpf
    when 'f33862c4eae955ae8b18352928b7002c' then '0170' else 'schon 0139 (zweiter Lauf)' end;
end
$pruef$;

-- are_friends wie in 0139 (Rumpf woertlich)
create or replace function public.are_friends(p1 uuid, p2 uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select auth.uid() in (p1, p2) and exists (
    select 1 from public.friendships f
    where f.status = 'accepted'
      and ((f.requester_id = p1 and f.addressee_id = p2)
        or (f.requester_id = p2 and f.addressee_id = p1))
  );
$$;

comment on function public.are_friends(uuid, uuid) is null;

-- Erst nach dem Ersetzen: are_friends ruft sie dann nicht mehr.
drop function if exists public.konto_gesperrt(uuid);

do $selbst$
declare
  p record;
  fehler text[] := '{}';
begin
  select concat_ws(' | ', x.proowner::regrole::text, x.prokind::text, x.prolang::text, x.prosecdef::text,
                   x.provolatile::text, x.proisstrict::text, x.proparallel::text, x.proleakproof::text,
                   x.procost::text, x.prorows::text, x.proconfig::text, x.proacl::text,
                   pg_get_function_arguments(x.oid), pg_get_function_result(x.oid)) as merkmale,
         md5(regexp_replace(btrim(x.prosrc), '\s+', ' ', 'g')) as rumpf
    into p from pg_proc x where x.oid = to_regprocedure('public.are_friends(uuid, uuid)');
  if p.merkmale is distinct from (select merkmale from pg_temp.vor_0170_rueckweg) then
    fehler := fehler || format(E'Merkmale von are_friends geaendert\n  vorher:  %s\n  nachher: %s', (select merkmale from pg_temp.vor_0170_rueckweg), p.merkmale);
  end if;
  if p.rumpf <> 'cd5615a9e7c6707a5a3d4000bc03d12e' then
    fehler := fehler || format('Rumpf von are_friends ist nicht der aus 0139 (md5 %s)', p.rumpf);
  end if;
  if exists (select 1 from pg_proc where pronamespace = 'public'::regnamespace and proname = 'konto_gesperrt') then
    fehler := fehler || 'konto_gesperrt ist noch da'::text;
  end if;
  if cardinality(fehler) > 0 then
    raise exception '0170-Rueckweg abgebrochen, nichts geaendert: %', array_to_string(fehler, '; ');
  end if;
  raise notice '0170-Rueckweg: are_friends wie 0139 (Merkmale und Rechte wie vorher), konto_gesperrt entfernt.';
end
$selbst$;

-- (commit der Datei entfernt)

select 'Stand: nach dem Rueckweg (zurueckgerollt)' as stand;
select coalesce((select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) = 'cd5615a9e7c6707a5a3d4000bc03d12e' from pg_proc where oid = to_regprocedure('public.are_friends(uuid, uuid)')), false) as rumpf_0139,
       coalesce((select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) = 'f33862c4eae955ae8b18352928b7002c' from pg_proc where oid = to_regprocedure('public.are_friends(uuid, uuid)')), false) as rumpf_0170,
       coalesce((select string_agg(r, ', ' order by r) from unnest(array['anon', 'authenticated', 'service_role']) r
                  where has_function_privilege(r, to_regprocedure('public.are_friends(uuid, uuid)'), 'execute')), 'keine') as freunde_ausfuehren_duerfen,
       (select count(*) from pg_proc where pronamespace = 'public'::regnamespace and proname = 'konto_gesperrt') as sperre_funktionen;
-- 0170-C nach dem Rueckweg: muss mit „function … does not exist“ abbrechen (Befund 4)
\set ON_ERROR_STOP off
select coalesce((select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) = 'f33862c4eae955ae8b18352928b7002c' from pg_proc where oid = to_regprocedure('public.are_friends(uuid, uuid)')), false) as rumpf_0170,
       coalesce((select string_agg(r, ', ' order by r) from unnest(array['anon', 'authenticated', 'service_role']) r
                  where has_function_privilege(r, to_regprocedure('public.are_friends(uuid, uuid)'), 'execute')), 'keine') as freunde_ausfuehren_duerfen,
       to_regprocedure('public.konto_gesperrt(uuid)') is not null as sperre_da,
       coalesce((select not prosecdef and provolatile = 's' from pg_proc where oid = to_regprocedure('public.konto_gesperrt(uuid)')), false) as sperre_ohne_definer,
       coalesce((select string_agg(r, ', ' order by r) from unnest(array['anon', 'authenticated', 'service_role', 'authenticator']) r
                  where has_function_privilege(r, to_regprocedure('public.konto_gesperrt(uuid)'), 'execute')), 'keine') as sperre_ausfuehren_duerfen,
       (select count(*) from public.profiles where public.konto_gesperrt(id)) as gesperrte_konten,
       (select count(*) from public.friendships where status = 'accepted' and (public.konto_gesperrt(requester_id) or public.konto_gesperrt(addressee_id))) as bestaetigt_gesperrt,
       public.konto_gesperrt(null) as ohne_konto_gesperrt;
rollback;
