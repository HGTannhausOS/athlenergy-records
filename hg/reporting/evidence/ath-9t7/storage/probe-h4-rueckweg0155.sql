\set ON_ERROR_ROLLBACK on
\pset pager off
\pset footer off
begin;
\set p '45c8a7fa-f3c1-488a-887f-fd360e7ff73d'
select (select id from public.profiles where role::text = 'physio' order by id limit 1) as physio,
       (select id from public.profiles where role::text = 'athletic_trainer' order by id limit 1) as at,
       (select id from public.profiles where role::text = 'admin' order by id limit 1) as admin,
       (select id from public.profiles where role::text = 'trainer' order by id limit 1) as trainer,
       (select id from public.profiles where role::text = 'player' and id <> :'p' order by id limit 1) as andere \gset
-- Freigabe nur in dieser Transaktion: Physio Tage und Verhuetung, AT nichts.
insert into public.cycle_access_grants (player_id, staff_id, category)
values (:'p', :'physio', 'detail'), (:'p', :'physio', 'contraceptive');
\echo ===== 0171 =====
-- ============================================================
-- 0171: Die Zyklus-Regel cycle_can_see ausdruecklich nur fuer authenticated
--       und service_role (ath-9t7)
-- ============================================================
-- ANLASS (ath-9t7, Aenderung nach Gate A, HG 29.12.2026 „Kleine Migration
-- 0171“): Der Lader der Zyklus-Karte in der Akte (getStaffCycleDetail,
-- src/lib/cycleFlagsServer.ts) fragt cycle_can_see(player, 'detail') jetzt
-- selbst per rpc, mit der Sitzung des Betreuers. Keine Migration nannte die
-- Funktion bisher in einem grant: 0086 und 0141 legen sie an und verlassen
-- sich auf das Standardrecht; 0155 gibt authenticated und service_role das
-- Recht nur ueber dynamisches SQL zurueck, und ob 0155 in der echten
-- Datenbank ist, ist nicht bekannt (am 28.12.2026 fehlte sie). Ohne das Recht
-- saehe die Akte auf JEDER Seite „Zyklusdaten konnten gerade nicht geladen
-- werden.“, und auch das Lesen der Zyklustabellen scheiterte (die Regeln
-- rufen dieselbe Funktion).
--
-- WAS 0171 AENDERT: nur die Rechteliste von public.cycle_can_see(uuid, text).
--   revoke von PUBLIC und anon, grant execute an authenticated und
--   service_role. Kein neuer Rumpf, keine Merkmale, keine Daten, keine Regel.
--   Rechte anderer Rollen, die dort selbst stehen (der Eigentuemer), bleiben.
--
-- WER DIE FUNKTION RUFT (lokal im Katalog nachgesehen, 29.12.2026, Bericht
-- storage ath-9t7 Durchgang 1):
--   - fuenf Leseregeln, alle `for select`, Rollen {public}:
--     cycle_checkins_staff_read, cycle_custom_symptoms_staff_read ('detail'),
--     cycle_checkin_symptoms_staff_read, cycle_bleeding_items_staff_read
--     ('detail', ueber cycle_checkins), cycle_settings_staff_read
--     ('contraceptive'). Eine Regel ruft die Funktion mit der Rolle des
--     Fragenden. Unter RLS lesen diese Tabellen mit SELECT-Recht lokal nur
--     authenticated (Athletin, Betreuer); postgres (Eigentuemer),
--     service_role, supabase_admin, supabase_etl_admin und
--     supabase_read_only_user umgehen RLS, pg_read_all_data meldet sich nicht
--     an (seine drei Mitglieder umgehen RLS).
--   - die App: getStaffCycleDetail per rpc, Sitzung des Betreuers
--     (authenticated).
--   - keine andere Funktion, keine Sicht, kein Ausloeser (prosrc,
--     pg_get_viewdef, pg_trigger: je 0 Treffer).
--   Danach verliert also niemand ein Recht, das er braucht: authenticated und
--   service_role behalten es (jetzt ausdruecklich), der Eigentuemer ohnehin.
--   Verlieren koennen es nur anon und, solange 0155 fehlt, die Systemrollen,
--   die es nur ueber PUBLIC hatten (dieselbe benannte Liste wie in 0155). Jede
--   ANDERE Rolle, die es verloere, bricht 0171 mit ihrem Namen ab.
--
-- REIHENFOLGE: VOR dem Code von ath-9t7 (Fahrplan Schritt 2, vor 0162). Der
-- Code braucht das Recht; die Migration braucht keinen Code und schadet dem
-- alten nicht (er ruft die Funktion nur ueber die Regeln, mit authenticated).
-- Zu 0155: frei, beide Reihenfolgen. Ohne 0155 nimmt 0171 PUBLIC und anon das
-- Recht an dieser einen Funktion; laeuft 0155 danach, findet sie dort nichts
-- mehr zu tun. Nach einem Rueckweg 0155, wenn 0155 VOR 0171 lief, haben anon
-- und PUBLIC das Recht aus der Sicherung von 0155 zurueck: danach 0171 noch
-- einmal. Ein erneutes 0086 oder 0141 (create or replace) laesst die
-- Rechteliste stehen. Zu 0170 (ath-l31): unabhaengig, andere Funktion.
--
-- ABBRUCH OHNE AENDERUNG (alles in einer Transaktion):
--   - public.cycle_can_see(uuid, text) fehlt, gibt nicht boolean zurueck oder
--     ist nicht security definer;
--   - es gibt in public eine weitere Funktion namens cycle_can_see (andere
--     Argumente: Die Regeln oder die App koennten die falsche treffen);
--   - wer einspielt, ist weder Eigentuemer der Funktion noch Superuser (ein
--     revoke ohne Wirkung gaebe nur eine WARNING);
--   - die Selbstpruefung meldet eine Abweichung.
--
-- SELBSTPRUEFUNG (nach revoke und grant, vor dem commit):
--   a) Rechteliste = vorher ohne PUBLIC und anon, dazu authenticated und
--      service_role mit EXECUTE (je Eintrag: Empfaenger und Recht).
--   b) wirksam: anon und PUBLIC fuehren sie nicht aus (auch nicht ueber eine
--      Mitgliedschaft); authenticated und service_role fuehren sie aus.
--   c) wirksam je Rolle ausser anon, vorher gegen nachher: Keine Rolle
--      gewinnt etwas ausser authenticated und service_role; verlieren darf
--      nur eine Systemrolle aus der Liste von 0155 oder eine pg_-Rolle, die
--      selbst nicht in der Rechteliste stand. Sie wird gemeldet, mit dem
--      Zusatz, ob sie eine der fuenf Tabellen unter RLS liest.
--
-- VORHER laufen lassen (aendert nichts), Ausgabe an mich (im Fahrplan als
-- Abfrage 0171-vorher):
--   select p.oid::regprocedure as funktion, pg_get_function_result(p.oid) as rueckgabe,
--          p.prosecdef as definer, p.proowner::regrole::text as eigentuemer,
--          coalesce(p.proacl::text, '(Standard)') as rechteliste,
--          has_function_privilege('anon', p.oid, 'EXECUTE') as anon_darf,
--          has_function_privilege('authenticated', p.oid, 'EXECUTE') as authenticated_darf,
--          has_function_privilege('service_role', p.oid, 'EXECUTE') as service_role_darf,
--          (select string_agg(r.rolname, ', ' order by r.rolname) from pg_roles r
--            where r.rolname not in ('anon', 'authenticated', 'service_role') and not r.rolsuper
--              and r.oid <> p.proowner and has_function_privilege(r.oid, p.oid, 'EXECUTE')
--              and not exists (select 1 from aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
--                              where a.grantee = r.oid)) as ohne_eigenen_eintrag
--   from pg_proc p
--   where p.proname = 'cycle_can_see' and p.pronamespace = 'public'::regnamespace;
--   Lokal (29.12.2026, nach 0155): eine Zeile cycle_can_see(uuid,text) |
--     boolean | t | postgres |
--     {postgres=X/postgres,authenticated=X/postgres,service_role=X/postgres} |
--     f | t | t | (leer).
--   Lokal zurueckgerollt mit der Rechteliste wie vor 0155 (Eigentuemer,
--     PUBLIC, anon, authenticated, service_role): f wird t bei anon_darf,
--     ohne_eigenen_eintrag nennt die Systemrollen, die es ueber PUBLIC haben
--     (Bericht storage ath-9t7 Durchgang 1).
--   Nicht einspielen, Ausgabe an mich, wenn: keine Zeile oder mehr als eine;
--     rueckgabe nicht boolean; definer f; eigentuemer nicht die Rolle, mit
--     der HG einspielt (im SQL-Editor postgres); ohne_eigenen_eintrag eine
--     Rolle nennt, die weder mit pg_ beginnt noch in dieser Liste steht:
--     authenticator, dashboard_user, pgbouncer, supabase_auth_admin,
--     supabase_etl_admin, supabase_functions_admin, supabase_privileged_role,
--     supabase_read_only_user, supabase_replication_admin,
--     supabase_storage_admin (0171 bricht dann mit ihrem Namen ab).
--
-- NACHHER laufen lassen: dieselbe Abfrage. Erwartet: anon_darf f,
--   authenticated_darf t, service_role_darf t, rechteliste ohne `=X/` fuer
--   anon und ohne einen Eintrag, der mit `=X/` beginnt (PUBLIC), mit
--   authenticated=X/… und service_role=X/…; ohne_eigenen_eintrag leer.
--
-- MELDUNGEN (NOTICE) eines Laufs, lokal: „0171: Rechteliste vorher …“, je
-- verlierende Systemrolle eine Zeile „0171: Ausnahme: …“ (lokal nach 0155
-- keine), Schluss „0171: cycle_can_see ausfuehren: authenticated,
-- service_role (dazu der Eigentuemer); anon und PUBLIC nicht. Selbstpruefung
-- ohne Abweichung.“ Ein zweiter Lauf meldet dasselbe und aendert nichts.
--
-- RUECKWEG: keine Datei. 0171 nimmt nur anon und PUBLIC ein Recht, das
-- niemand braucht; ein Rueckweg gaebe es anon zurueck. Verliert eine Rolle
-- ausser anon das Recht und braucht es doch, gezielt nur fuer sie:
-- `grant execute on function public.cycle_can_see(uuid, text) to <rolle>;`
-- (nie an anon oder PUBLIC). authenticated und service_role behalten es in
-- jedem Fall.
-- ============================================================


set local lock_timeout = '5s';

-- ---------- Vorpruefung und Stand vorher ----------
do $pruef$
declare
  regel regprocedure := to_regprocedure('public.cycle_can_see(uuid, text)');
  p record;
  andere text;
begin
  if regel is null then
    raise exception '0171 abgebrochen, nichts geaendert: public.cycle_can_see(uuid, text) fehlt. Ausgabe an mich.';
  end if;
  select string_agg(x.oid::regprocedure::text, ', ' order by x.oid::regprocedure::text) into andere
    from pg_proc x
   where x.pronamespace = 'public'::regnamespace and x.proname = 'cycle_can_see' and x.oid <> regel;
  if andere is not null then
    raise exception '0171 abgebrochen, nichts geaendert: Es gibt weitere Funktionen cycle_can_see (%). Ausgabe an mich.', andere;
  end if;
  select x.prorettype::regtype::text as rueckgabe, x.prosecdef, x.proowner,
         md5(regexp_replace(btrim(x.prosrc), '\s+', ' ', 'g')) as rumpf
    into p from pg_proc x where x.oid = regel;
  if p.rueckgabe <> 'boolean' or not p.prosecdef then
    raise exception '0171 abgebrochen, nichts geaendert: cycle_can_see(uuid, text) gibt % zurueck, security definer %; erwartet boolean und true (0141). Ausgabe an mich.', p.rueckgabe, p.prosecdef;
  end if;
  if not pg_has_role(current_user, p.proowner, 'USAGE')
     and not coalesce((select rolsuper from pg_roles where rolname = current_user), false) then
    raise exception '0171 abgebrochen, nichts geaendert: % ist weder Eigentuemer von cycle_can_see (%) noch Superuser; revoke und grant wirkten nicht.', current_user, p.proowner::regrole;
  end if;

  -- Rechteliste und wirksame Rechte jeder Rolle ausser anon, vorher.
  drop table if exists pg_temp.vor_0171_liste;
  create temp table vor_0171_liste on commit drop as
  select coalesce(x.proacl, acldefault('f', x.proowner))::text as acl,
         (select array_agg(distinct e order by e) from (
            select (case when a.grantee = 0 then 'PUBLIC' else a.grantee::regrole::text end) || ':' || a.privilege_type as e
              from aclexplode(coalesce(x.proacl, acldefault('f', x.proowner))) a) y) as rechte,
         (select array_agg(distinct a.grantee) from aclexplode(coalesce(x.proacl, acldefault('f', x.proowner))) a) as genannt
    from pg_proc x where x.oid = regel;
  drop table if exists pg_temp.vor_0171_rollen;
  create temp table vor_0171_rollen on commit drop as
  select r.oid as rid, r.rolname, has_function_privilege(r.oid, regel, 'EXECUTE') as darf
    from pg_roles r where r.rolname <> 'anon';

  raise notice '0171: Rechteliste vorher %; Rumpf %', (select acl from pg_temp.vor_0171_liste),
    case p.rumpf when '432a5b8477dfc0ec8785e5caf8140046' then 'wie 0141' else 'md5 ' || p.rumpf || ' (nicht der aus 0141; 0171 aendert ihn nicht)' end;
end
$pruef$;

-- ---------- Rechte ----------
-- Ausdruecklich (ath-9t7): Die App ruft cycle_can_see per rpc, die
-- Leseregeln der Zyklustabellen rufen sie mit der Rolle des Fragenden. Seit
-- 0155 hat jede Funktion, die die App ruft, ihr Recht in einer Datei
-- (scripts/test-migrations.mjs, Abschnitt 2).
revoke all on function public.cycle_can_see(uuid, text) from public, anon;
grant execute on function public.cycle_can_see(uuid, text) to authenticated, service_role;

-- ---------- Selbstpruefung ----------
do $selbst$
declare
  regel regprocedure := to_regprocedure('public.cycle_can_see(uuid, text)');
  ist text[];
  soll text[];
  r record;
  fehler text[] := '{}';
  -- Dieselben Systemrollen wie die Ausnahme in 0155 (Abschnitt 5a dort).
  system text[] := array['authenticator', 'dashboard_user', 'pgbouncer', 'supabase_auth_admin',
                         'supabase_etl_admin', 'supabase_functions_admin', 'supabase_privileged_role',
                         'supabase_read_only_user', 'supabase_replication_admin', 'supabase_storage_admin'];
begin
  -- a) Rechteliste: vorher ohne PUBLIC und anon, dazu authenticated und service_role
  select array_agg(distinct e order by e) into ist from (
    select (case when a.grantee = 0 then 'PUBLIC' else a.grantee::regrole::text end) || ':' || a.privilege_type as e
      from pg_proc x cross join lateral aclexplode(coalesce(x.proacl, acldefault('f', x.proowner))) a
     where x.oid = regel) y;
  select array_agg(distinct e order by e) into soll from (
    select unnest(v.rechte) as e from pg_temp.vor_0171_liste v
    union select 'authenticated:EXECUTE' union select 'service_role:EXECUTE'
  ) x where e not like 'PUBLIC:%' and e not like 'anon:%';
  if ist is distinct from soll then
    fehler := fehler || format('Rechteliste %s statt %s', ist, soll);
  end if;

  -- b) wirksam
  if has_function_privilege('anon', regel, 'EXECUTE') then
    fehler := fehler || 'anon fuehrt cycle_can_see weiter aus (Eintrag eines anderen Vergebers oder Mitgliedschaft)'::text;
  end if;
  if exists (select 1 from pg_proc x cross join lateral aclexplode(coalesce(x.proacl, acldefault('f', x.proowner))) a
              where x.oid = regel and a.grantee = 0) then
    fehler := fehler || 'PUBLIC steht weiter in der Rechteliste (Eintrag eines anderen Vergebers)'::text;
  end if;
  if not has_function_privilege('authenticated', regel, 'EXECUTE') then
    fehler := fehler || 'authenticated fuehrt cycle_can_see nicht aus'::text;
  end if;
  if not has_function_privilege('service_role', regel, 'EXECUTE') then
    fehler := fehler || 'service_role fuehrt cycle_can_see nicht aus'::text;
  end if;

  -- c) wirksam je Rolle, vorher gegen nachher
  for r in
    select v.rolname, v.darf as vorher, has_function_privilege(v.rid, regel, 'EXECUTE') as nachher,
           v.rid in (select unnest(l.genannt) from pg_temp.vor_0171_liste l) as genannt,
           -- Liest die Rolle eine der Zyklustabellen unter RLS? Dann ruft deren
           -- Leseregel cycle_can_see mit ihr.
           exists (select 1 from pg_roles ro
                    cross join unnest(array['public.cycle_checkins', 'public.cycle_custom_symptoms',
                                            'public.cycle_checkin_symptoms', 'public.cycle_bleeding_items',
                                            'public.cycle_settings']) t(name)
                    join pg_class c on c.oid = to_regclass(t.name)
                    where ro.oid = v.rid and not ro.rolsuper and not ro.rolbypassrls and c.relowner <> ro.oid
                      and c.relrowsecurity and has_table_privilege(ro.oid, c.oid, 'SELECT')) as liest_unter_rls
      from pg_temp.vor_0171_rollen v
     where v.darf is distinct from has_function_privilege(v.rid, regel, 'EXECUTE')
     order by v.rolname
  loop
    if r.nachher then
      if r.rolname not in ('authenticated', 'service_role') then
        fehler := fehler || format('%s fuehrt cycle_can_see neu aus', r.rolname);
      end if;
    elsif r.genannt or not (r.rolname ~ '^pg_' or r.rolname = any (system)) then
      fehler := fehler || format('%s verloere das Ausfuehrrecht auf cycle_can_see (stand selbst in der Liste: %s; liest Zyklustabellen unter RLS: %s). Ob sie es braucht, entscheidet HG; dann `grant execute on function public.cycle_can_see(uuid, text) to %s;` und 0171 noch einmal', r.rolname, r.genannt, r.liest_unter_rls, r.rolname);
    else
      raise notice '0171: Ausnahme: % fuehrt cycle_can_see nicht mehr aus (hatte es nur ueber PUBLIC oder anon; liest Zyklustabellen unter RLS: %).', r.rolname, r.liest_unter_rls;
    end if;
  end loop;

  if array_length(fehler, 1) > 0 then
    raise exception '0171 abgebrochen, nichts geaendert: %', array_to_string(fehler, '; ');
  end if;
  raise notice '0171: cycle_can_see ausfuehren: authenticated, service_role (dazu der Eigentuemer); anon und PUBLIC nicht. Selbstpruefung ohne Abweichung.';
end
$selbst$;



\echo ===== Rueckweg 0155 danach =====
-- Rueckweg zu 0155: stellt die Eintraege von anon und PUBLIC wieder her, die
-- 0155 vor ihrem ERSTEN Lauf in rechte_sicherung.vor_0155 gesichert hat, und
-- nimmt zurueck, was 0155 in Schritt 3 ausdruecklich gegeben hat
-- (rechte_sicherung.gegeben_0155). Nie ein pauschales grant: Ein
-- `grant all … to anon` gaebe anon und PUBLIC auch die Rechte zurueck, die
-- 0133–0152 einzeln entzogen haben (Planpruefung F6).
--
-- NUR anon und PUBLIC (critical ath-pz7.17 F4): Je gesichertem Objekt
-- (Tabelle, Spalte, Routine, Standardrecht der Rolle postgres) werden die
-- heutigen Eintraege von anon und PUBLIC mit den gesicherten verglichen
-- (Empfaenger, Recht, Weitergaberecht; der Vergeber bleibt aussen vor) und
-- genau der Unterschied gegeben oder entzogen. Eintraege anderer Rollen fasst
-- der Rueckweg nicht an: Aendert eine spaetere Migration ein Recht von
-- authenticated auf ein gesichertes Objekt, bleibt diese Aenderung stehen.
-- Danach prueft die Datei, dass jedes gesicherte Objekt bei anon und PUBLIC
-- wieder seinen Stand hat und keine Vergabe aus Schritt 3 mehr steht, sonst
-- Abbruch: Dann ist nichts geaendert.
--
-- Vergaben aus Schritt 3 werden entzogen, auch wenn eine spaetere Migration
-- dasselbe Recht derselben Rolle noch einmal ausdruecklich gegeben hat. Die
-- Rolle hat es danach wieder ueber PUBLIC oder anon wie vor 0155; wirksam
-- aendert sich fuer sie nichts.
--
-- Objekte, die es nicht mehr gibt, werden uebersprungen und gemeldet. Objekte,
-- die nach 0155 entstanden sind, fasst der Rueckweg nicht an.
-- Die Sicherung bleibt stehen: Ein zweiter Lauf aendert nichts, und 0155 ist
-- danach erneut einspielbar (sie sichert dann nichts neu, was schon gesichert
-- ist).
--
-- Kontrolle danach: die VORHER-Abfrage a) aus 0155 zeigt wieder die Rechte von
-- anon und PUBLIC wie vor 0155 (lokal 27.12.2026: 10 Zeilen, Tabellen 83/82,
-- Funktionen anon 38, PUBLIC 33).

set local search_path = pg_catalog, pg_temp;
set local lock_timeout = '5s';

do $rueck$
declare
  s record;
  d record;
  g record;
  ziel text;      -- SQL-Text des Objekts fuer grant/revoke
  kind "char";    -- Objektart fuer acldefault
  eigner oid;
  -- '{}' heisst „keine Eintraege“; aclexplode bricht an einem leeren Feld
  -- ab, deshalb ueberall aclexplode(nullif(…, '{}')).
  ist aclitem[];
  soll aclitem[];
  befehle text[];
  b text;
  n int := 0;
  zurueck int := 0;
  fehlt int := 0;
  rest text := '';
  dschema text;
  dart text;
  dwort text;
  anon_oid oid := 'anon'::regrole;
begin
  if to_regclass('rechte_sicherung.vor_0155') is null then
    raise exception '0155-Rueckweg abgebrochen: keine Sicherung (rechte_sicherung.vor_0155). 0155 lief hier nie. Nichts wurde geaendert.';
  end if;

  for s in select * from rechte_sicherung.vor_0155 order by art, objekt, teil loop
    befehle := '{}';
    ist := null;
    -- ---------- Objekt finden, Ist und Soll bestimmen ----------
    if s.art in ('rel', 'att') then
      select c.relowner, case when c.relkind = 'S' then 's' else 'r' end,
             case when c.relkind = 'S' then 'sequence ' else 'table ' end || c.oid::regclass::text,
             case when s.art = 'rel' then c.relacl
                  else (select a.attacl from pg_attribute a where a.attrelid = c.oid and a.attname = s.teil and not a.attisdropped) end
        into eigner, kind, ziel, ist
      from pg_class c where c.oid = to_regclass(s.objekt);
      if not found or (s.art = 'att' and not exists (
          select 1 from pg_attribute a where a.attrelid = to_regclass(s.objekt) and a.attname = s.teil and not a.attisdropped)) then
        raise notice '0155-Rueckweg: % % % gibt es nicht mehr, uebersprungen.', s.art, s.objekt, s.teil;
        fehlt := fehlt + 1;
        continue;
      end if;
      if s.art = 'att' then
        -- Spalten haben keinen eingebauten Standard: NULL heisst „keine Spaltenrechte“.
        ist := coalesce(ist, '{}');
        soll := coalesce(s.acl, '{}');
      else
        ist := coalesce(ist, acldefault(kind, eigner));
        soll := coalesce(s.acl, acldefault(kind, eigner));
      end if;
    elsif s.art = 'proc' then
      select p.proowner, 'routine ' || p.oid::regprocedure::text, coalesce(p.proacl, acldefault('f', p.proowner))
        into eigner, ziel, ist
      from pg_proc p where p.oid = to_regprocedure(s.objekt);
      if not found then
        raise notice '0155-Rueckweg: Routine % gibt es nicht mehr, uebersprungen.', s.objekt;
        fehlt := fehlt + 1;
        continue;
      end if;
      soll := coalesce(s.acl, acldefault('f', eigner));
    else
      -- defacl: teil = '<schema oder leer>|<r|S|f|T|n>'
      dschema := split_part(s.teil, '|', 1);
      dart := split_part(s.teil, '|', 2);
      eigner := s.objekt::regrole;
      dwort := case dart when 'r' then 'tables' when 'S' then 'sequences' when 'f' then 'functions'
                         when 'T' then 'types' when 'n' then 'schemas' end;
      kind := case dart when 'S' then 's' else dart end::"char";
      select x.defaclacl into ist from pg_default_acl x
      where x.defaclrole = eigner and x.defaclobjtype = dart::"char"
        and x.defaclnamespace = case dschema when '' then 0::oid else dschema::regnamespace::oid end;
      -- Ohne Zeile gilt global der eingebaute Standard, je Schema nichts.
      if dschema = '' then
        ist := coalesce(ist, acldefault(kind, eigner));
        soll := coalesce(s.acl, acldefault(kind, eigner));
      else
        ist := coalesce(ist, '{}');
        soll := coalesce(s.acl, '{}');
      end if;
      ziel := format('alter default privileges for role %I%s', s.objekt,
                     case dschema when '' then '' else format(' in schema %I', dschema) end);
    end if;

    -- ---------- Unterschied bei anon und PUBLIC: erst entziehen, dann geben ----------
    for d in
      select 'weg' as richtung, x.grantee, x.privilege_type, x.is_grantable
      from aclexplode(nullif(ist, '{}')) x
      where x.grantee in (0, anon_oid)
        and not exists (select 1 from aclexplode(nullif(soll, '{}')) y
                        where y.grantee = x.grantee and y.privilege_type = x.privilege_type and y.is_grantable = x.is_grantable)
      union all
      select 'dazu', y.grantee, y.privilege_type, y.is_grantable
      from aclexplode(nullif(soll, '{}')) y
      where y.grantee in (0, anon_oid)
        and not exists (select 1 from aclexplode(nullif(ist, '{}')) x
                        where x.grantee = y.grantee and x.privilege_type = y.privilege_type and x.is_grantable = y.is_grantable)
      order by 1 desc
    loop
      -- regrole::text setzt Anfuehrungszeichen selbst, wo noetig (critical F10 d).
      if s.art = 'defacl' then
        b := format('%s %s %s on %s %s %s%s', ziel,
                    case d.richtung when 'weg' then 'revoke' else 'grant' end, d.privilege_type, dwort,
                    case d.richtung when 'weg' then 'from' else 'to' end,
                    case d.grantee when 0 then 'public' else d.grantee::regrole::text end,
                    case when d.richtung = 'dazu' and d.is_grantable then ' with grant option' else '' end);
      else
        b := format('%s %s%s on %s %s %s%s',
                    case d.richtung when 'weg' then 'revoke' else 'grant' end, d.privilege_type,
                    case when s.art = 'att' then format(' (%I)', s.teil) else '' end,
                    ziel,
                    case d.richtung when 'weg' then 'from' else 'to' end,
                    case d.grantee when 0 then 'public' else d.grantee::regrole::text end,
                    case when d.richtung = 'dazu' and d.is_grantable then ' with grant option' else '' end);
      end if;
      befehle := befehle || b;
    end loop;
    foreach b in array befehle loop
      execute b;
      n := n + 1;
    end loop;
  end loop;

  -- ---------- Was Schritt 3 gegeben hat, zuruecknehmen ----------
  -- Erst jetzt: PUBLIC und anon haben ihr Recht schon wieder, die Rolle ist
  -- also an keiner Stelle ohne. (Eine Sicherung aus einem 0155 ohne diese
  -- Tabelle gibt es nur lokal vor ath-pz7.17 Durchgang 2.)
  if to_regclass('rechte_sicherung.gegeben_0155') is not null then
    for g in select * from rechte_sicherung.gegeben_0155 order by art, objekt, teil, rolle, recht loop
      if (g.art in ('rel', 'seq', 'att') and to_regclass(g.objekt) is null)
         or (g.art = 'att' and not exists (select 1 from pg_attribute a where a.attrelid = to_regclass(g.objekt)
                                            and a.attname = g.teil and not a.attisdropped))
         or (g.art = 'proc' and to_regprocedure(g.objekt) is null)
         or to_regrole(g.rolle) is null then
        raise notice '0155-Rueckweg: gegeben % % % an % gibt es nicht mehr, uebersprungen.', g.art, g.objekt, g.teil, g.rolle;
        continue;
      end if;
      b := case g.art
             when 'rel'  then format('revoke %s on table %s from %I', g.recht, g.objekt, g.rolle)
             when 'att'  then format('revoke %s (%I) on table %s from %I', g.recht, g.teil, g.objekt, g.rolle)
             when 'seq'  then format('revoke %s on sequence %s from %I', g.recht, g.objekt, g.rolle)
             when 'proc' then format('revoke execute on routine %s from %I', g.objekt, g.rolle)
           end;
      raise notice '0155-Rueckweg: %', b;
      execute b;
      zurueck := zurueck + 1;
    end loop;
  end if;
  raise notice '0155-Rueckweg: % Rechte von anon und PUBLIC zurueckgestellt, % Vergaben aus Schritt 3 zurueckgenommen, % gesicherte Objekte gibt es nicht mehr.', n, zurueck, fehlt;

  -- ---------- Pruefung: anon und PUBLIC wieder wie gesichert ----------
  for s in select * from rechte_sicherung.vor_0155 order by art, objekt, teil loop
    if s.art = 'rel' then
      select coalesce(c.relacl, acldefault(case when c.relkind = 'S' then 's' else 'r' end::"char", c.relowner)),
             coalesce(s.acl, acldefault(case when c.relkind = 'S' then 's' else 'r' end::"char", c.relowner))
        into ist, soll from pg_class c where c.oid = to_regclass(s.objekt);
    elsif s.art = 'att' then
      select coalesce(a.attacl, '{}'), coalesce(s.acl, '{}') into ist, soll
      from pg_class c join pg_attribute a on a.attrelid = c.oid
      where c.oid = to_regclass(s.objekt) and a.attname = s.teil and not a.attisdropped;
    elsif s.art = 'proc' then
      select coalesce(p.proacl, acldefault('f', p.proowner)), coalesce(s.acl, acldefault('f', p.proowner))
        into ist, soll from pg_proc p where p.oid = to_regprocedure(s.objekt);
    else
      dschema := split_part(s.teil, '|', 1);
      dart := split_part(s.teil, '|', 2);
      eigner := s.objekt::regrole;
      kind := case dart when 'S' then 's' else dart end::"char";
      select x.defaclacl into ist from pg_default_acl x
      where x.defaclrole = eigner and x.defaclobjtype = dart::"char"
        and x.defaclnamespace = case dschema when '' then 0::oid else dschema::regnamespace::oid end;
      if not found then ist := null; end if;
      ist := coalesce(ist, case when dschema = '' then acldefault(kind, eigner) else '{}'::aclitem[] end);
      soll := coalesce(s.acl, case when dschema = '' then acldefault(kind, eigner) else '{}'::aclitem[] end);
    end if;
    if ist is null then continue; end if;  -- Objekt gibt es nicht mehr (oben gemeldet)
    if exists (
      (select x.grantee, x.privilege_type, x.is_grantable from aclexplode(nullif(ist, '{}')) x where x.grantee in (0, anon_oid)
       except
       select y.grantee, y.privilege_type, y.is_grantable from aclexplode(nullif(soll, '{}')) y where y.grantee in (0, anon_oid))
      union all
      (select y.grantee, y.privilege_type, y.is_grantable from aclexplode(nullif(soll, '{}')) y where y.grantee in (0, anon_oid)
       except
       select x.grantee, x.privilege_type, x.is_grantable from aclexplode(nullif(ist, '{}')) x where x.grantee in (0, anon_oid))
    ) then
      rest := rest || format(E'\n  %s %s %s: ist %s, soll %s', s.art, s.objekt, s.teil, ist, soll);
    end if;
    ist := null;
  end loop;

  -- ---------- Pruefung: keine Vergabe aus Schritt 3 steht noch ----------
  if to_regclass('rechte_sicherung.gegeben_0155') is not null then
    select rest || coalesce(string_agg(format(E'\n  gegeben %s %s %s an %s %s steht noch', v.art, v.objekt, v.teil, v.rolle, v.recht), ''), '')
      into rest
    from rechte_sicherung.gegeben_0155 v
    where to_regrole(v.rolle) is not null and (
      (v.art in ('rel', 'seq') and exists (
         select 1 from pg_class c, aclexplode(nullif(c.relacl, '{}')) x
         where c.oid = to_regclass(v.objekt) and x.grantee = to_regrole(v.rolle) and x.privilege_type = v.recht))
      or (v.art = 'att' and exists (
         select 1 from pg_attribute a, aclexplode(nullif(a.attacl, '{}')) x
         where a.attrelid = to_regclass(v.objekt) and a.attname = v.teil and not a.attisdropped
           and x.grantee = to_regrole(v.rolle) and x.privilege_type = v.recht))
      or (v.art = 'proc' and exists (
         select 1 from pg_proc p, aclexplode(nullif(p.proacl, '{}')) x
         where p.oid = to_regprocedure(v.objekt) and x.grantee = to_regrole(v.rolle) and x.privilege_type = v.recht)));
  end if;

  if rest <> '' then
    raise exception '0155-Rueckweg abgebrochen: Stand nicht wiederhergestellt. Nichts wurde geaendert.%', rest;
  end if;
  raise notice '0155-Rueckweg: anon und PUBLIC wieder wie vor 0155, keine Vergabe aus Schritt 3 steht mehr.';
end
$rueck$;



\echo ===== Rechte nach Rueckweg 0155 (VORHER-Abfrage aus dem Kopf von 0171, unveraendert) =====
select p.oid::regprocedure as funktion, pg_get_function_result(p.oid) as rueckgabe,
       p.prosecdef as definer, p.proowner::regrole::text as eigentuemer,
       coalesce(p.proacl::text, '(Standard)') as rechteliste,
       has_function_privilege('anon', p.oid, 'EXECUTE') as anon_darf,
       has_function_privilege('authenticated', p.oid, 'EXECUTE') as authenticated_darf,
       has_function_privilege('service_role', p.oid, 'EXECUTE') as service_role_darf,
       (select string_agg(r.rolname, ', ' order by r.rolname) from pg_roles r
         where r.rolname not in ('anon', 'authenticated', 'service_role') and not r.rolsuper
           and r.oid <> p.proowner and has_function_privilege(r.oid, p.oid, 'EXECUTE')
           and not exists (select 1 from aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                           where a.grantee = r.oid)) as ohne_eigenen_eintrag
from pg_proc p
where p.proname = 'cycle_can_see' and p.pronamespace = 'public'::regnamespace;;
\echo ===== 0171 noch einmal =====
-- ============================================================
-- 0171: Die Zyklus-Regel cycle_can_see ausdruecklich nur fuer authenticated
--       und service_role (ath-9t7)
-- ============================================================
-- ANLASS (ath-9t7, Aenderung nach Gate A, HG 29.12.2026 „Kleine Migration
-- 0171“): Der Lader der Zyklus-Karte in der Akte (getStaffCycleDetail,
-- src/lib/cycleFlagsServer.ts) fragt cycle_can_see(player, 'detail') jetzt
-- selbst per rpc, mit der Sitzung des Betreuers. Keine Migration nannte die
-- Funktion bisher in einem grant: 0086 und 0141 legen sie an und verlassen
-- sich auf das Standardrecht; 0155 gibt authenticated und service_role das
-- Recht nur ueber dynamisches SQL zurueck, und ob 0155 in der echten
-- Datenbank ist, ist nicht bekannt (am 28.12.2026 fehlte sie). Ohne das Recht
-- saehe die Akte auf JEDER Seite „Zyklusdaten konnten gerade nicht geladen
-- werden.“, und auch das Lesen der Zyklustabellen scheiterte (die Regeln
-- rufen dieselbe Funktion).
--
-- WAS 0171 AENDERT: nur die Rechteliste von public.cycle_can_see(uuid, text).
--   revoke von PUBLIC und anon, grant execute an authenticated und
--   service_role. Kein neuer Rumpf, keine Merkmale, keine Daten, keine Regel.
--   Rechte anderer Rollen, die dort selbst stehen (der Eigentuemer), bleiben.
--
-- WER DIE FUNKTION RUFT (lokal im Katalog nachgesehen, 29.12.2026, Bericht
-- storage ath-9t7 Durchgang 1):
--   - fuenf Leseregeln, alle `for select`, Rollen {public}:
--     cycle_checkins_staff_read, cycle_custom_symptoms_staff_read ('detail'),
--     cycle_checkin_symptoms_staff_read, cycle_bleeding_items_staff_read
--     ('detail', ueber cycle_checkins), cycle_settings_staff_read
--     ('contraceptive'). Eine Regel ruft die Funktion mit der Rolle des
--     Fragenden. Unter RLS lesen diese Tabellen mit SELECT-Recht lokal nur
--     authenticated (Athletin, Betreuer); postgres (Eigentuemer),
--     service_role, supabase_admin, supabase_etl_admin und
--     supabase_read_only_user umgehen RLS, pg_read_all_data meldet sich nicht
--     an (seine drei Mitglieder umgehen RLS).
--   - die App: getStaffCycleDetail per rpc, Sitzung des Betreuers
--     (authenticated).
--   - keine andere Funktion, keine Sicht, kein Ausloeser (prosrc,
--     pg_get_viewdef, pg_trigger: je 0 Treffer).
--   Danach verliert also niemand ein Recht, das er braucht: authenticated und
--   service_role behalten es (jetzt ausdruecklich), der Eigentuemer ohnehin.
--   Verlieren koennen es nur anon und, solange 0155 fehlt, die Systemrollen,
--   die es nur ueber PUBLIC hatten (dieselbe benannte Liste wie in 0155). Jede
--   ANDERE Rolle, die es verloere, bricht 0171 mit ihrem Namen ab.
--
-- REIHENFOLGE: VOR dem Code von ath-9t7 (Fahrplan Schritt 2, vor 0162). Der
-- Code braucht das Recht; die Migration braucht keinen Code und schadet dem
-- alten nicht (er ruft die Funktion nur ueber die Regeln, mit authenticated).
-- Zu 0155: frei, beide Reihenfolgen. Ohne 0155 nimmt 0171 PUBLIC und anon das
-- Recht an dieser einen Funktion; laeuft 0155 danach, findet sie dort nichts
-- mehr zu tun. Nach einem Rueckweg 0155, wenn 0155 VOR 0171 lief, haben anon
-- und PUBLIC das Recht aus der Sicherung von 0155 zurueck: danach 0171 noch
-- einmal. Ein erneutes 0086 oder 0141 (create or replace) laesst die
-- Rechteliste stehen. Zu 0170 (ath-l31): unabhaengig, andere Funktion.
--
-- ABBRUCH OHNE AENDERUNG (alles in einer Transaktion):
--   - public.cycle_can_see(uuid, text) fehlt, gibt nicht boolean zurueck oder
--     ist nicht security definer;
--   - es gibt in public eine weitere Funktion namens cycle_can_see (andere
--     Argumente: Die Regeln oder die App koennten die falsche treffen);
--   - wer einspielt, ist weder Eigentuemer der Funktion noch Superuser (ein
--     revoke ohne Wirkung gaebe nur eine WARNING);
--   - die Selbstpruefung meldet eine Abweichung.
--
-- SELBSTPRUEFUNG (nach revoke und grant, vor dem commit):
--   a) Rechteliste = vorher ohne PUBLIC und anon, dazu authenticated und
--      service_role mit EXECUTE (je Eintrag: Empfaenger und Recht).
--   b) wirksam: anon und PUBLIC fuehren sie nicht aus (auch nicht ueber eine
--      Mitgliedschaft); authenticated und service_role fuehren sie aus.
--   c) wirksam je Rolle ausser anon, vorher gegen nachher: Keine Rolle
--      gewinnt etwas ausser authenticated und service_role; verlieren darf
--      nur eine Systemrolle aus der Liste von 0155 oder eine pg_-Rolle, die
--      selbst nicht in der Rechteliste stand. Sie wird gemeldet, mit dem
--      Zusatz, ob sie eine der fuenf Tabellen unter RLS liest.
--
-- VORHER laufen lassen (aendert nichts), Ausgabe an mich (im Fahrplan als
-- Abfrage 0171-vorher):
--   select p.oid::regprocedure as funktion, pg_get_function_result(p.oid) as rueckgabe,
--          p.prosecdef as definer, p.proowner::regrole::text as eigentuemer,
--          coalesce(p.proacl::text, '(Standard)') as rechteliste,
--          has_function_privilege('anon', p.oid, 'EXECUTE') as anon_darf,
--          has_function_privilege('authenticated', p.oid, 'EXECUTE') as authenticated_darf,
--          has_function_privilege('service_role', p.oid, 'EXECUTE') as service_role_darf,
--          (select string_agg(r.rolname, ', ' order by r.rolname) from pg_roles r
--            where r.rolname not in ('anon', 'authenticated', 'service_role') and not r.rolsuper
--              and r.oid <> p.proowner and has_function_privilege(r.oid, p.oid, 'EXECUTE')
--              and not exists (select 1 from aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
--                              where a.grantee = r.oid)) as ohne_eigenen_eintrag
--   from pg_proc p
--   where p.proname = 'cycle_can_see' and p.pronamespace = 'public'::regnamespace;
--   Lokal (29.12.2026, nach 0155): eine Zeile cycle_can_see(uuid,text) |
--     boolean | t | postgres |
--     {postgres=X/postgres,authenticated=X/postgres,service_role=X/postgres} |
--     f | t | t | (leer).
--   Lokal zurueckgerollt mit der Rechteliste wie vor 0155 (Eigentuemer,
--     PUBLIC, anon, authenticated, service_role): f wird t bei anon_darf,
--     ohne_eigenen_eintrag nennt die Systemrollen, die es ueber PUBLIC haben
--     (Bericht storage ath-9t7 Durchgang 1).
--   Nicht einspielen, Ausgabe an mich, wenn: keine Zeile oder mehr als eine;
--     rueckgabe nicht boolean; definer f; eigentuemer nicht die Rolle, mit
--     der HG einspielt (im SQL-Editor postgres); ohne_eigenen_eintrag eine
--     Rolle nennt, die weder mit pg_ beginnt noch in dieser Liste steht:
--     authenticator, dashboard_user, pgbouncer, supabase_auth_admin,
--     supabase_etl_admin, supabase_functions_admin, supabase_privileged_role,
--     supabase_read_only_user, supabase_replication_admin,
--     supabase_storage_admin (0171 bricht dann mit ihrem Namen ab).
--
-- NACHHER laufen lassen: dieselbe Abfrage. Erwartet: anon_darf f,
--   authenticated_darf t, service_role_darf t, rechteliste ohne `=X/` fuer
--   anon und ohne einen Eintrag, der mit `=X/` beginnt (PUBLIC), mit
--   authenticated=X/… und service_role=X/…; ohne_eigenen_eintrag leer.
--
-- MELDUNGEN (NOTICE) eines Laufs, lokal: „0171: Rechteliste vorher …“, je
-- verlierende Systemrolle eine Zeile „0171: Ausnahme: …“ (lokal nach 0155
-- keine), Schluss „0171: cycle_can_see ausfuehren: authenticated,
-- service_role (dazu der Eigentuemer); anon und PUBLIC nicht. Selbstpruefung
-- ohne Abweichung.“ Ein zweiter Lauf meldet dasselbe und aendert nichts.
--
-- RUECKWEG: keine Datei. 0171 nimmt nur anon und PUBLIC ein Recht, das
-- niemand braucht; ein Rueckweg gaebe es anon zurueck. Verliert eine Rolle
-- ausser anon das Recht und braucht es doch, gezielt nur fuer sie:
-- `grant execute on function public.cycle_can_see(uuid, text) to <rolle>;`
-- (nie an anon oder PUBLIC). authenticated und service_role behalten es in
-- jedem Fall.
-- ============================================================


set local lock_timeout = '5s';

-- ---------- Vorpruefung und Stand vorher ----------
do $pruef$
declare
  regel regprocedure := to_regprocedure('public.cycle_can_see(uuid, text)');
  p record;
  andere text;
begin
  if regel is null then
    raise exception '0171 abgebrochen, nichts geaendert: public.cycle_can_see(uuid, text) fehlt. Ausgabe an mich.';
  end if;
  select string_agg(x.oid::regprocedure::text, ', ' order by x.oid::regprocedure::text) into andere
    from pg_proc x
   where x.pronamespace = 'public'::regnamespace and x.proname = 'cycle_can_see' and x.oid <> regel;
  if andere is not null then
    raise exception '0171 abgebrochen, nichts geaendert: Es gibt weitere Funktionen cycle_can_see (%). Ausgabe an mich.', andere;
  end if;
  select x.prorettype::regtype::text as rueckgabe, x.prosecdef, x.proowner,
         md5(regexp_replace(btrim(x.prosrc), '\s+', ' ', 'g')) as rumpf
    into p from pg_proc x where x.oid = regel;
  if p.rueckgabe <> 'boolean' or not p.prosecdef then
    raise exception '0171 abgebrochen, nichts geaendert: cycle_can_see(uuid, text) gibt % zurueck, security definer %; erwartet boolean und true (0141). Ausgabe an mich.', p.rueckgabe, p.prosecdef;
  end if;
  if not pg_has_role(current_user, p.proowner, 'USAGE')
     and not coalesce((select rolsuper from pg_roles where rolname = current_user), false) then
    raise exception '0171 abgebrochen, nichts geaendert: % ist weder Eigentuemer von cycle_can_see (%) noch Superuser; revoke und grant wirkten nicht.', current_user, p.proowner::regrole;
  end if;

  -- Rechteliste und wirksame Rechte jeder Rolle ausser anon, vorher.
  drop table if exists pg_temp.vor_0171_liste;
  create temp table vor_0171_liste on commit drop as
  select coalesce(x.proacl, acldefault('f', x.proowner))::text as acl,
         (select array_agg(distinct e order by e) from (
            select (case when a.grantee = 0 then 'PUBLIC' else a.grantee::regrole::text end) || ':' || a.privilege_type as e
              from aclexplode(coalesce(x.proacl, acldefault('f', x.proowner))) a) y) as rechte,
         (select array_agg(distinct a.grantee) from aclexplode(coalesce(x.proacl, acldefault('f', x.proowner))) a) as genannt
    from pg_proc x where x.oid = regel;
  drop table if exists pg_temp.vor_0171_rollen;
  create temp table vor_0171_rollen on commit drop as
  select r.oid as rid, r.rolname, has_function_privilege(r.oid, regel, 'EXECUTE') as darf
    from pg_roles r where r.rolname <> 'anon';

  raise notice '0171: Rechteliste vorher %; Rumpf %', (select acl from pg_temp.vor_0171_liste),
    case p.rumpf when '432a5b8477dfc0ec8785e5caf8140046' then 'wie 0141' else 'md5 ' || p.rumpf || ' (nicht der aus 0141; 0171 aendert ihn nicht)' end;
end
$pruef$;

-- ---------- Rechte ----------
-- Ausdruecklich (ath-9t7): Die App ruft cycle_can_see per rpc, die
-- Leseregeln der Zyklustabellen rufen sie mit der Rolle des Fragenden. Seit
-- 0155 hat jede Funktion, die die App ruft, ihr Recht in einer Datei
-- (scripts/test-migrations.mjs, Abschnitt 2).
revoke all on function public.cycle_can_see(uuid, text) from public, anon;
grant execute on function public.cycle_can_see(uuid, text) to authenticated, service_role;

-- ---------- Selbstpruefung ----------
do $selbst$
declare
  regel regprocedure := to_regprocedure('public.cycle_can_see(uuid, text)');
  ist text[];
  soll text[];
  r record;
  fehler text[] := '{}';
  -- Dieselben Systemrollen wie die Ausnahme in 0155 (Abschnitt 5a dort).
  system text[] := array['authenticator', 'dashboard_user', 'pgbouncer', 'supabase_auth_admin',
                         'supabase_etl_admin', 'supabase_functions_admin', 'supabase_privileged_role',
                         'supabase_read_only_user', 'supabase_replication_admin', 'supabase_storage_admin'];
begin
  -- a) Rechteliste: vorher ohne PUBLIC und anon, dazu authenticated und service_role
  select array_agg(distinct e order by e) into ist from (
    select (case when a.grantee = 0 then 'PUBLIC' else a.grantee::regrole::text end) || ':' || a.privilege_type as e
      from pg_proc x cross join lateral aclexplode(coalesce(x.proacl, acldefault('f', x.proowner))) a
     where x.oid = regel) y;
  select array_agg(distinct e order by e) into soll from (
    select unnest(v.rechte) as e from pg_temp.vor_0171_liste v
    union select 'authenticated:EXECUTE' union select 'service_role:EXECUTE'
  ) x where e not like 'PUBLIC:%' and e not like 'anon:%';
  if ist is distinct from soll then
    fehler := fehler || format('Rechteliste %s statt %s', ist, soll);
  end if;

  -- b) wirksam
  if has_function_privilege('anon', regel, 'EXECUTE') then
    fehler := fehler || 'anon fuehrt cycle_can_see weiter aus (Eintrag eines anderen Vergebers oder Mitgliedschaft)'::text;
  end if;
  if exists (select 1 from pg_proc x cross join lateral aclexplode(coalesce(x.proacl, acldefault('f', x.proowner))) a
              where x.oid = regel and a.grantee = 0) then
    fehler := fehler || 'PUBLIC steht weiter in der Rechteliste (Eintrag eines anderen Vergebers)'::text;
  end if;
  if not has_function_privilege('authenticated', regel, 'EXECUTE') then
    fehler := fehler || 'authenticated fuehrt cycle_can_see nicht aus'::text;
  end if;
  if not has_function_privilege('service_role', regel, 'EXECUTE') then
    fehler := fehler || 'service_role fuehrt cycle_can_see nicht aus'::text;
  end if;

  -- c) wirksam je Rolle, vorher gegen nachher
  for r in
    select v.rolname, v.darf as vorher, has_function_privilege(v.rid, regel, 'EXECUTE') as nachher,
           v.rid in (select unnest(l.genannt) from pg_temp.vor_0171_liste l) as genannt,
           -- Liest die Rolle eine der Zyklustabellen unter RLS? Dann ruft deren
           -- Leseregel cycle_can_see mit ihr.
           exists (select 1 from pg_roles ro
                    cross join unnest(array['public.cycle_checkins', 'public.cycle_custom_symptoms',
                                            'public.cycle_checkin_symptoms', 'public.cycle_bleeding_items',
                                            'public.cycle_settings']) t(name)
                    join pg_class c on c.oid = to_regclass(t.name)
                    where ro.oid = v.rid and not ro.rolsuper and not ro.rolbypassrls and c.relowner <> ro.oid
                      and c.relrowsecurity and has_table_privilege(ro.oid, c.oid, 'SELECT')) as liest_unter_rls
      from pg_temp.vor_0171_rollen v
     where v.darf is distinct from has_function_privilege(v.rid, regel, 'EXECUTE')
     order by v.rolname
  loop
    if r.nachher then
      if r.rolname not in ('authenticated', 'service_role') then
        fehler := fehler || format('%s fuehrt cycle_can_see neu aus', r.rolname);
      end if;
    elsif r.genannt or not (r.rolname ~ '^pg_' or r.rolname = any (system)) then
      fehler := fehler || format('%s verloere das Ausfuehrrecht auf cycle_can_see (stand selbst in der Liste: %s; liest Zyklustabellen unter RLS: %s). Ob sie es braucht, entscheidet HG; dann `grant execute on function public.cycle_can_see(uuid, text) to %s;` und 0171 noch einmal', r.rolname, r.genannt, r.liest_unter_rls, r.rolname);
    else
      raise notice '0171: Ausnahme: % fuehrt cycle_can_see nicht mehr aus (hatte es nur ueber PUBLIC oder anon; liest Zyklustabellen unter RLS: %).', r.rolname, r.liest_unter_rls;
    end if;
  end loop;

  if array_length(fehler, 1) > 0 then
    raise exception '0171 abgebrochen, nichts geaendert: %', array_to_string(fehler, '; ');
  end if;
  raise notice '0171: cycle_can_see ausfuehren: authenticated, service_role (dazu der Eigentuemer); anon und PUBLIC nicht. Selbstpruefung ohne Abweichung.';
end
$selbst$;



\echo ===== Rechte nach 0171 erneut (VORHER-Abfrage aus dem Kopf von 0171, unveraendert) =====
select p.oid::regprocedure as funktion, pg_get_function_result(p.oid) as rueckgabe,
       p.prosecdef as definer, p.proowner::regrole::text as eigentuemer,
       coalesce(p.proacl::text, '(Standard)') as rechteliste,
       has_function_privilege('anon', p.oid, 'EXECUTE') as anon_darf,
       has_function_privilege('authenticated', p.oid, 'EXECUTE') as authenticated_darf,
       has_function_privilege('service_role', p.oid, 'EXECUTE') as service_role_darf,
       (select string_agg(r.rolname, ', ' order by r.rolname) from pg_roles r
         where r.rolname not in ('anon', 'authenticated', 'service_role') and not r.rolsuper
           and r.oid <> p.proowner and has_function_privilege(r.oid, p.oid, 'EXECUTE')
           and not exists (select 1 from aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                           where a.grantee = r.oid)) as ohne_eigenen_eintrag
from pg_proc p
where p.proname = 'cycle_can_see' and p.pronamespace = 'public'::regnamespace;;
rollback;
