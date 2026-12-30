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
\echo ===== Rechteliste wie vor 0155 hergestellt =====
grant execute on function public.cycle_can_see(uuid, text) to public, anon;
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



\echo ===== 0155 danach =====
-- ============================================================
-- Migration 0155: anon und PUBLIC ohne Rechte in public
-- ============================================================
-- ANLASS (ath-pz7.17, alte Zeile B-04, nur der Teil anon): Lokal hatte anon
-- am 27.12.2026 SELECT, INSERT, DELETE, TRUNCATE, REFERENCES, TRIGGER und
-- MAINTAIN auf 83 von 83 Tabellen (UPDATE auf 82) und Ausfuehrrecht auf 38
-- Funktionen ausdruecklich; PUBLIC auf 33 von 48 Funktionen. Gelesen wird
-- heute nichts, weil die Zeilenrechte greifen. Dieses Recht ist die zweite
-- Schicht darunter: Faellt eine Zeilenregel einmal aus oder wird eine Tabelle
-- ohne RLS angelegt, sieht ein Unangemeldeter trotzdem nichts.
--
-- WER anon BRAUCHT: niemand (Planpruefung critical ath-pz7.17, gelesen; lokal
-- nachgeprobt, Bericht storage). Die Seiten ohne Anmeldung (/einwilligung,
-- /widerruf, Beleg) laufen ueber den Dienstschluessel, die Anmeldung ueber
-- den Auth-Dienst, die Middleware ohne Datenbankabfrage.
--
-- WAS SICH AENDERT, alles in EINER Transaktion, und die Rechenarbeit in EINEM
-- Befehl (do-Block): Bricht irgendetwas ab, ist nichts geaendert.
--   1. Der Stand davor wird gesichert: relacl, attacl, proacl der Objekte in
--      public und die Standardrechte der Rolle postgres, in
--      rechte_sicherung.vor_0155 (eigenes Schema, nicht in der API, RLS an,
--      keine Rechte fuer anon, authenticated, service_role). Daraus stellt der
--      Rueckweg die Eintraege von anon und PUBLIC her. Ein zweiter Lauf sichert
--      nur Objekte, die noch nicht gesichert sind: Es bleibt der Stand vor dem
--      ERSTEN Lauf. Was Schritt 3 gibt, steht in rechte_sicherung.gegeben_0155;
--      der Rueckweg nimmt genau das zurueck.
--   2. Die wirksamen Rechte JEDER Rolle ausser anon auf jedes Objekt in public
--      werden festgehalten (Tabellen, Sichten, Spalten, Sequenzen, Funktionen,
--      das Schema, die Typen), dazu, welche Rolle in der Rechteliste einer
--      Funktion steht (fuer die Ausnahme in 5a).
--   3. authenticated und service_role bekommen ausdruecklich jedes Recht, das
--      sie nur ueber PUBLIC oder anon hatten: Sie haben es, stehen selbst
--      nicht in der Rechteliste, und PUBLIC oder anon steht dort mit diesem
--      Recht. Spaltenrechte nur, wo die Rolle das Recht nicht schon auf der
--      ganzen Tabelle hat (sonst gaebe es je Spalte ein ueberfluessiges
--      Recht). Lokal: kein einziges; auf der echten Datenbank ungeprueft,
--      deshalb ueber den Katalog. Zurueckgerollt nachgeprobt (ath-pz7.17,
--      storage Durchgang 2): je eine Funktion, Tabelle, Spalte und Sequenz,
--      bei denen authenticated nur ueber PUBLIC ging, ergaben „4 Rechte
--      ausdruecklich gegeben“, 5a ohne Abweichung, und der Rueckweg stellte
--      den Ausgangsstand wieder her.
--   4. Entzogen: alle Rechte von anon und PUBLIC auf Tabellen, Sichten,
--      Sequenzen, Spalten und Routinen in public. Standardrechte der Rolle
--      postgres: in public nichts mehr fuer anon und PUBLIC; GLOBAL kein
--      Ausfuehrrecht mehr fuer PUBLIC auf neue Funktionen (eine Ruecknahme
--      nur „in schema public“ wirkt gegen den eingebauten Standard nicht,
--      Postgres-Doku zu ALTER DEFAULT PRIVILEGES; Planpruefung F4).
--      NEBENWIRKUNG: Das gilt fuer jede Funktion, die postgres kuenftig in
--      IRGENDEINEM Schema anlegt, auch ueber ein spaeteres `create extension`.
--      Jede neue Funktion braucht deshalb ein ausdrueckliches `grant execute`
--      (scripts/test-migrations.mjs prueft das ab 0156).
--   5. Selbstpruefung, sonst Abbruch: wirksame Rechte jeder Rolle ausser anon
--      unveraendert, mit einer benannten Ausnahme (unten); anon hat auf kein
--      Objekt in public ein Recht, kein Eintrag fuer anon oder PUBLIC bleibt
--      stehen (auch keiner mit fremdem Vergeber: ein REVOKE ohne Wirkung gibt
--      nur eine WARNING, Planpruefung F5), und die Standardrechte stimmen.
--
-- AUSNAHMEN (benannt, nicht geaendert):
--   - NUR diese zehn Systemrollen von Supabase und die eingebauten pg_-Rollen
--     verlieren das Ausfuehrrecht auf Funktionen in public, die sie nur ueber
--     PUBLIC oder anon ausfuehren durften (sie stehen selbst nicht in deren
--     Rechteliste): authenticator, dashboard_user, pgbouncer,
--     supabase_auth_admin, supabase_etl_admin, supabase_functions_admin,
--     supabase_privileged_role, supabase_read_only_user,
--     supabase_replication_admin, supabase_storage_admin. Lokal (27.12.2026)
--     je 33 Funktionen, dazu 15 pg_-Rollen; die Liste meldet die Migration bei
--     jedem Lauf selbst, fuer supabase_auth_admin, supabase_storage_admin und
--     authenticator mit den Namen der Funktionen. Keine davon ruft eine
--     Funktion in public auf: Der Ausloeser auf auth.users ruft
--     handle_new_user, und ein Ausloeser prueft EXECUTE nicht (0142); Konto
--     anlegen, Passwort aendern und loeschen ueber den Auth-Dienst lokal
--     nachgeprobt (Bericht).
--     JEDE ANDERE Rolle (etwa eine, die HG oder ein Dienst auf der echten
--     Datenbank angelegt hat), die so ein Ausfuehrrecht verloere, bricht 0155
--     mit ihrem Namen ab (critical ath-pz7.17 N1); ebenso jede Rolle, die
--     ein Recht verloere, bei dem sie selbst in der Rechteliste stand, und
--     jede Rolle, die ein Tabellen-, Spalten- oder Sequenzrecht nur ueber
--     PUBLIC hatte (die Ausnahme gilt bewusst nur fuer Funktionen;
--     Entscheidung des Leads, ath-pz7.17).
--   - AUSNAHME VON DER AUSNAHME, Abbruch: Verliert supabase_auth_admin das
--     Ausfuehrrecht auf eine Funktion der Form f(jsonb) returns jsonb, bricht
--     0155 ab. So sieht jeder Auth-Hook von Supabase aus (Access Token, MFA,
--     Passwort, SMS, E-Mail, vor dem Anlegen); haengt einer nur an PUBLIC,
--     scheiterte nach 0155 jede Anmeldung. Keine der Funktionen in public hat
--     lokal diese Form (27.12.2026). Abhilfe: `grant execute on function
--     public.<hook>(jsonb) to supabase_auth_admin;`, dann 0155 noch einmal.
--   - USAGE auf das Schema public (PUBLIC und anon) und auf den Typ
--     public.user_role (PUBLIC, eingebauter Standard) bleibt. Ohne Rechte an
--     einem Objekt erlaubt es nur das Nachschlagen von Namen. Das Schema
--     gehoert pg_database_owner, nicht uns; CREATE hat dort weder anon noch
--     PUBLIC.
--   - Standardrechte, die nicht der Rolle postgres gehoeren (lokal:
--     supabase_admin in public gibt anon alles, was supabase_admin dort
--     anlegt), kann diese Migration nicht aendern. Sie meldet sie.
--   - Standardrechte von postgres in anderen Schemata (lokal: storage gibt
--     anon alles; Storage ist aus) liegen ausserhalb von public. Sie werden
--     gemeldet, nicht geaendert.
--
-- REIHENFOLGE: 0155 laeuft als LETZTE Migration des grossen Updates, nach
-- 0153 und 0154. 0138 und 0153 geben anon ausdruecklich Ausfuehrrecht
-- (0138:138-144, 0153:185): Nach JEDEM erneuten Einspielen von 0138 oder 0153
-- laeuft 0155 noch einmal (ein zweiter Lauf ist sicher). Zum Code: frei; kein
-- Code braucht anon.
--
-- Aendert keine Daten, nur Rechte. Ein zweiter Lauf aendert nichts.
--
-- VORHER laufen lassen (aendert nichts), Ausgabe an mich:
--   a) Wer spielt ein, und was hat anon oder PUBLIC heute, mit Vergeber und
--      Eigentuemer?
--   select current_user as ich,
--          (select rolsuper from pg_roles where rolname = current_user) as ich_superuser,
--          (select count(*) from pg_depend d where d.deptype = 'e'
--             and ((d.classid = 'pg_proc'::regclass and d.objid in (select oid from pg_proc where pronamespace = 'public'::regnamespace))
--               or (d.classid = 'pg_class'::regclass and d.objid in (select oid from pg_class where relnamespace = 'public'::regnamespace)))) as erweiterungsobjekte_in_public,
--          (select count(*) from pg_namespace s, aclexplode(coalesce(s.nspacl, acldefault('n', s.nspowner))) a
--             where s.nspname = 'public' and a.grantee in (0, 'anon'::regrole) and a.privilege_type = 'CREATE') as create_auf_public;
--
--   with e as (
--     select 'tabelle' as art, c.relkind::text as typ, c.relowner as eigentuemer, a.grantee, a.grantor, a.privilege_type
--     from pg_class c, aclexplode(coalesce(c.relacl, acldefault(case when c.relkind = 'S' then 's' else 'r' end::"char", c.relowner))) a
--     where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p', 'v', 'm', 'f', 'S')
--     union all
--     select 'spalte', c.relkind::text, c.relowner, a.grantee, a.grantor, a.privilege_type
--     from pg_class c join pg_attribute t on t.attrelid = c.oid, aclexplode(t.attacl) a
--     where c.relnamespace = 'public'::regnamespace and t.attacl is not null
--     union all
--     select 'funktion', p.prokind::text, p.proowner, a.grantee, a.grantor, a.privilege_type
--     from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
--     where p.pronamespace = 'public'::regnamespace
--   )
--   select art, typ, case grantee when 0 then 'PUBLIC' else grantee::regrole::text end as empfaenger,
--          grantor::regrole::text as vergeber, eigentuemer::regrole::text as eigentuemer,
--          privilege_type as recht, count(*) as anzahl
--   from e where grantee = 0 or grantee = 'anon'::regrole
--   group by 1, 2, 3, 4, 5, 6 order by 1, 2, 3, 4, 5, 6;
--
--   b) Standardrechte (wer neue Objekte automatisch wem gibt):
--   select d.defaclrole::regrole::text as rolle,
--          coalesce(nullif(d.defaclnamespace, 0)::regnamespace::text, '(alle Schemata)') as schema,
--          d.defaclobjtype::text as art, d.defaclacl::text as rechte
--   from pg_default_acl d order by 1, 2, 3;
--
--   c) Auth-Hook: Funktionen der Form f(jsonb) returns jsonb in public:
--   select p.oid::regprocedure as funktion,
--          has_function_privilege('supabase_auth_admin', p.oid, 'EXECUTE') as auth_admin_darf,
--          exists (select 1 from aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
--                  where a.grantee = 'supabase_auth_admin'::regrole) as ausdruecklich
--   from pg_proc p
--   where p.pronamespace = 'public'::regnamespace
--     and p.pronargs = 1 and p.proargtypes[0] = 'jsonb'::regtype and p.prorettype = 'jsonb'::regtype
--   order by 1;
--
--   d) Rollen ausserhalb der bekannten (critical ath-pz7.17 N1):
--   select rolname from pg_roles
--   where rolname !~ '^pg_'
--     and rolname not in ('anon', 'authenticated', 'authenticator', 'dashboard_user', 'pgbouncer', 'postgres',
--                         'service_role', 'supabase_admin', 'supabase_auth_admin', 'supabase_etl_admin',
--                         'supabase_functions_admin', 'supabase_privileged_role', 'supabase_read_only_user',
--                         'supabase_replication_admin', 'supabase_storage_admin')
--   order by 1;
--
--   Lokal (27.12.2026, vor 0155):
--     a) ich postgres | ich_superuser f | erweiterungsobjekte_in_public 0 |
--        create_auf_public 0
--        Rechte: tabelle r anon/postgres/postgres je 83 Tabellen SELECT, INSERT,
--        DELETE, TRUNCATE, REFERENCES, TRIGGER, MAINTAIN, UPDATE 82;
--        funktion f anon/postgres/postgres EXECUTE 38;
--        funktion f PUBLIC/postgres/postgres EXECUTE 33. Keine Spalte.
--     b) 27 Zeilen; fuer die Rolle postgres in public: r, S, f je mit anon;
--        keine globale Zeile fuer postgres.
--     c) 0 Zeilen.  d) 0 Zeilen.
--   Nicht einspielen, Ausgabe an mich, wenn:
--     - ich nicht postgres ist oder ich_superuser t;
--     - erweiterungsobjekte_in_public nicht 0 ist (Objekte einer Erweiterung
--       in public: ihre Rechte gehoeren der Erweiterung);
--     - create_auf_public nicht 0 ist (PUBLIC oder anon darf in public
--       anlegen; 0155 entzieht das nicht und braeche in 5b ab);
--     - a) eine Zeile tabelle (auch Typ S) oder spalte mit PUBLIC zeigt: Dann
--       hatten auch die Systemrollen dieses Recht ueber PUBLIC, und 0155
--       braeche in 5a ab (die Ausnahme gilt nur fuer Funktionen);
--     - a) einen anderen Vergeber oder Eigentuemer als postgres zeigt (0155
--       braeche ohnehin ab);
--     - c) eine Zeile zeigt: Dann gibt es vermutlich einen Auth-Hook; die
--       Funktionen, die er ruft, muessen geprueft werden. Steht dort
--       auth_admin_darf t und ausdruecklich f, braucht er vorher
--       `grant execute on function public.<name>(jsonb) to supabase_auth_admin;`,
--       sonst bricht 0155 ab. auth_admin_darf f: kein grant (0155 aendert
--       dort nichts);
--     - d) eine Zeile zeigt: Verloere diese Rolle EXECUTE, braeche 0155 mit
--       ihrem Namen ab; ob sie es braucht, wird vorher geklaert.
--
-- MELDUNGEN (NOTICE) eines Laufs, lokal 27.12.2026; ob der SQL-Editor sie
-- zeigt, ist ungeprueft, deshalb zaehlt die NACHHER-Abfrage:
--   - „spielt ein als postgres (superuser f)“
--   - „N Rechte ausdruecklich gegeben …“, davor je eine Zeile „grant …“.
--     Lokal 0. Live sind Zeilen moeglich (Rechte, die authenticated oder
--     service_role nur ueber PUBLIC hatten); jede ist in Ordnung.
--   - je Systemrolle „Ausnahme: <rolle> fuehrt N Funktionen in public nicht
--     mehr aus …“, lokal 25 Zeilen mit N = 33; bei supabase_auth_admin,
--     supabase_storage_admin und authenticator mit den Namen. In Ordnung;
--     eine andere Rolle kann hier nicht stehen (sie bricht 0155 ab).
--   - „nicht geaendert (ausserhalb): Standardrecht von postgres in storage …“
--     und „… von supabase_admin in public …“: bekannt, in Ordnung.
--   - „Hinweis: Standardrecht von postgres in public gibt <rolle> kein …“:
--     lokal keine. Kommt eine, bitte melden (neue Objekte braeuchten dann
--     ein ausdrueckliches grant; 0155 ist trotzdem richtig eingespielt).
--   - Schluss: „anon und PUBLIC ohne Rechte in public; Selbstpruefung ohne
--     Abweichung.“ Fehlt er, kam ein ERROR „0155 abgebrochen: …“: nichts
--     wurde geaendert, Meldung an mich.
--
-- NACHHER laufen lassen: Abfrage a) zweiter Teil. Erwartet: 0 Zeilen.
--   Abfrage b): fuer postgres in public r, S, f ohne anon; dazu eine globale
--   Zeile postgres | (alle Schemata) | f | {postgres=X/postgres}.
--
-- WANN: frei, in einer ruhigen Minute. Kommt „lock timeout“ oder „tuple
-- concurrently updated“, wurde nichts geaendert: noch einmal ausfuehren.
--
-- RUECKWEG: supabase/rueckweg/0155_rueckweg.sql stellt die Eintraege von anon
-- und PUBLIC aus der Sicherung her und nimmt zurueck, was Schritt 3 gegeben
-- hat (nie ein pauschales grant). Rechte anderer Rollen fasst er nicht an.
-- 0155 ist danach erneut einspielbar.
-- ============================================================



-- Objektnamen in der Sicherung immer mit Schema, unabhaengig vom search_path
-- des Editors.
set local search_path = pg_catalog, pg_temp;
set local lock_timeout = '5s';

do $rechte$
declare
  -- MAINTAIN gibt es erst ab Postgres 17; die Version der echten Datenbank
  -- ist ungeprueft.
  tabrechte text[] := case when current_setting('server_version_num')::int >= 170000
    then array['SELECT', 'INSERT', 'UPDATE', 'DELETE', 'TRUNCATE', 'REFERENCES', 'TRIGGER', 'MAINTAIN']
    else array['SELECT', 'INSERT', 'UPDATE', 'DELETE', 'TRUNCATE', 'REFERENCES', 'TRIGGER'] end;
  q_eff text;
  r record;
  gegeben int := 0;
  meldung text;
  n int;
begin
  raise notice '0155: spielt ein als % (superuser %)', current_user,
    (select rolsuper from pg_roles where rolname = current_user);

  -- ---------- 1. Sicherung ----------
  create schema if not exists rechte_sicherung;
  revoke all on schema rechte_sicherung from public;
  create table if not exists rechte_sicherung.vor_0155 (
    art text not null,          -- rel | att | proc | defacl
    objekt text not null,       -- Tabelle, Routine (regprocedure) oder Rolle
    teil text not null,         -- Spalte; bei defacl Schema|Objektart; sonst ''
    acl aclitem[],              -- NULL: kein Eintrag, also der Standard
    gesichert_am timestamptz not null default now(),
    primary key (art, objekt, teil)
  );
  alter table rechte_sicherung.vor_0155 enable row level security;
  revoke all on table rechte_sicherung.vor_0155 from public, anon, authenticated, service_role;
  -- Was Schritt 3 ausdruecklich gibt: Der Rueckweg nimmt genau das zurueck
  -- (critical ath-pz7.17 F4), statt ganze Rechtelisten zurueckzuspielen.
  create table if not exists rechte_sicherung.gegeben_0155 (
    art text not null,          -- rel | att | seq | proc
    objekt text not null,       -- Tabelle, Sequenz oder Routine (regprocedure)
    teil text not null,         -- Spalte bei att, sonst ''
    rolle text not null,
    recht text not null,
    gegeben_am timestamptz not null default now(),
    primary key (art, objekt, teil, rolle, recht)
  );
  alter table rechte_sicherung.gegeben_0155 enable row level security;
  revoke all on table rechte_sicherung.gegeben_0155 from public, anon, authenticated, service_role;

  insert into rechte_sicherung.vor_0155 (art, objekt, teil, acl)
  select 'rel', format('%I.%I', 'public', c.relname), '', c.relacl
  from pg_class c
  where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p', 'v', 'm', 'f', 'S')
  union all
  select 'att', format('%I.%I', 'public', c.relname), a.attname, a.attacl
  from pg_class c join pg_attribute a on a.attrelid = c.oid
  where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p', 'v', 'm', 'f')
    and a.attnum > 0 and not a.attisdropped and a.attacl is not null
  union all
  select 'proc', p.oid::regprocedure::text, '', p.proacl
  from pg_proc p where p.pronamespace = 'public'::regnamespace
  union all
  -- Standardrechte der Rolle postgres: global und in public, je Objektart,
  -- auch die, die es (noch) nicht gibt (acl NULL).
  select 'defacl', 'postgres', s.schema || '|' || s.art,
         (select d.defaclacl from pg_default_acl d
           where d.defaclrole = 'postgres'::regrole and d.defaclobjtype = s.art::"char"
             and d.defaclnamespace = case s.schema when '' then 0::oid else 'public'::regnamespace::oid end)
  from (values ('', 'r'), ('', 'S'), ('', 'f'), ('', 'T'), ('', 'n'),
               ('public', 'r'), ('public', 'S'), ('public', 'f'), ('public', 'T')) s(schema, art)
  on conflict (art, objekt, teil) do nothing;

  -- ---------- 2. Wirksame Rechte jeder Rolle ausser anon ----------
  q_eff := format($q$
    with rollen as (select r.oid as rid, r.rolname from pg_roles r where r.rolname <> 'anon'),
    rel as (select c.oid, format('%%I.%%I', 'public', c.relname) as name from pg_class c
            where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p', 'v', 'm', 'f')),
    seq as (select c.oid, format('%%I.%%I', 'public', c.relname) as name from pg_class c
            where c.relnamespace = 'public'::regnamespace and c.relkind = 'S'),
    att as (select c.oid, a.attnum, format('%%I.%%I.%%I', 'public', c.relname, a.attname) as name
            from pg_class c join pg_attribute a on a.attrelid = c.oid
            where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p', 'v', 'm', 'f')
              and a.attnum > 0 and not a.attisdropped),
    fn as (select p.oid, p.oid::regprocedure::text as name from pg_proc p where p.pronamespace = 'public'::regnamespace),
    typ as (select t.oid, format_type(t.oid, null) as name from pg_type t
            where t.typnamespace = 'public'::regnamespace
              and (t.typrelid = 0 or (select c.relkind from pg_class c where c.oid = t.typrelid) = 'c'))
    select r.rolname, 'rel'::text as art, x.name as objekt, p.recht, has_table_privilege(r.rid, x.oid, p.recht) as hat
      from rollen r cross join rel x cross join unnest(%L::text[]) p(recht)
    union all
    select r.rolname, 'att', x.name, p.recht, has_column_privilege(r.rid, x.oid, x.attnum, p.recht)
      from rollen r cross join att x cross join unnest(array['SELECT', 'INSERT', 'UPDATE', 'REFERENCES']) p(recht)
    union all
    select r.rolname, 'seq', x.name, p.recht, has_sequence_privilege(r.rid, x.oid, p.recht)
      from rollen r cross join seq x cross join unnest(array['USAGE', 'SELECT', 'UPDATE']) p(recht)
    union all
    select r.rolname, 'proc', x.name, 'EXECUTE', has_function_privilege(r.rid, x.oid, 'EXECUTE')
      from rollen r cross join fn x
    union all
    select r.rolname, 'nsp', 'public', p.recht, has_schema_privilege(r.rid, 'public'::regnamespace, p.recht)
      from rollen r cross join unnest(array['USAGE', 'CREATE']) p(recht)
    union all
    select r.rolname, 'typ', x.name, 'USAGE', has_type_privilege(r.rid, x.oid, 'USAGE')
      from rollen r cross join typ x
  $q$, tabrechte);
  drop table if exists pg_temp.eff_vorher;
  execute 'create temp table eff_vorher on commit drop as ' || q_eff;

  -- Wer steht vorher selbst in der Rechteliste einer Funktion? Nur wer dort
  -- NICHT steht, hatte EXECUTE allein ueber PUBLIC oder anon; nur dessen
  -- Verlust ist die Ausnahme in 5a (critical ath-pz7.17 F3).
  drop table if exists pg_temp.genannt_vorher;
  create temp table genannt_vorher on commit drop as
    select distinct ro.rolname, p.oid::regprocedure::text as objekt
    from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
    join pg_roles ro on ro.oid = a.grantee
    where p.pronamespace = 'public'::regnamespace;

  -- ---------- 3. Ausdruecklich geben, wo PUBLIC oder anon der einzige Weg war ----------
  -- Nur fuer die beiden Rollen, mit denen die App spricht. Systemrollen sind
  -- die benannte Ausnahme oben. Vor dem Entzug, damit auch ein Abbruch
  -- dazwischen (gibt es im do-Block nicht) niemandem etwas naehme.
  -- Bedingung je Zweig: Die Rolle hat das Recht, steht selbst nicht in der
  -- Rechteliste, und PUBLIC oder anon steht dort mit genau diesem Recht.
  -- Spalten nur, wo die Rolle das Recht nicht auf der ganzen Tabelle hat:
  -- Sonst gibt es der erste Zweig, oder sie behaelt es ohnehin.
  for r in
    select 'rel' as art, format('%I.%I', 'public', c.relname) as objekt, '' as teil, ro.rolname, p.recht,
           format('grant %s on table %s to %I', p.recht, format('%I.%I', 'public', c.relname), ro.rolname) as cmd
    from pg_class c
    cross join pg_roles ro
    cross join unnest(tabrechte) p(recht)
    where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p', 'v', 'm', 'f')
      and ro.rolname in ('authenticated', 'service_role') and ro.oid <> c.relowner
      and has_table_privilege(ro.oid, c.oid, p.recht)
      and not exists (select 1 from aclexplode(coalesce(c.relacl, acldefault('r', c.relowner))) a
                      where a.grantee = ro.oid and a.privilege_type = p.recht)
      and exists (select 1 from aclexplode(coalesce(c.relacl, acldefault('r', c.relowner))) a
                  where a.grantee in (0, 'anon'::regrole) and a.privilege_type = p.recht)
    union all
    select 'att', format('%I.%I', 'public', c.relname), a.attname::text, ro.rolname, p.recht,
           format('grant %s (%I) on table %s to %I', p.recht, a.attname, format('%I.%I', 'public', c.relname), ro.rolname)
    from pg_class c
    join pg_attribute a on a.attrelid = c.oid and a.attnum > 0 and not a.attisdropped
    cross join pg_roles ro
    cross join unnest(array['SELECT', 'INSERT', 'UPDATE', 'REFERENCES']) p(recht)
    where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p', 'v', 'm', 'f')
      and a.attacl is not null
      and ro.rolname in ('authenticated', 'service_role') and ro.oid <> c.relowner
      and has_column_privilege(ro.oid, c.oid, a.attnum, p.recht)
      and not has_table_privilege(ro.oid, c.oid, p.recht)
      -- aclexplode bricht an einem leeren Feld '{}' ab, daher nullif.
      and not exists (select 1 from aclexplode(nullif(a.attacl, '{}')) x
                      where x.grantee = ro.oid and x.privilege_type = p.recht)
      and exists (select 1 from aclexplode(nullif(a.attacl, '{}')) x
                  where x.grantee in (0, 'anon'::regrole) and x.privilege_type = p.recht)
    union all
    select 'seq', format('%I.%I', 'public', c.relname), '', ro.rolname, p.recht,
           format('grant %s on sequence %s to %I', p.recht, format('%I.%I', 'public', c.relname), ro.rolname)
    from pg_class c
    cross join pg_roles ro
    cross join unnest(array['USAGE', 'SELECT', 'UPDATE']) p(recht)
    where c.relnamespace = 'public'::regnamespace and c.relkind = 'S'
      and ro.rolname in ('authenticated', 'service_role') and ro.oid <> c.relowner
      and has_sequence_privilege(ro.oid, c.oid, p.recht)
      and not exists (select 1 from aclexplode(coalesce(c.relacl, acldefault('s', c.relowner))) a
                      where a.grantee = ro.oid and a.privilege_type = p.recht)
      and exists (select 1 from aclexplode(coalesce(c.relacl, acldefault('s', c.relowner))) a
                  where a.grantee in (0, 'anon'::regrole) and a.privilege_type = p.recht)
    union all
    select 'proc', p.oid::regprocedure::text, '', ro.rolname, 'EXECUTE',
           format('grant execute on routine %s to %I', p.oid::regprocedure, ro.rolname)
    from pg_proc p
    cross join pg_roles ro
    where p.pronamespace = 'public'::regnamespace
      and ro.rolname in ('authenticated', 'service_role') and ro.oid <> p.proowner
      and has_function_privilege(ro.oid, p.oid, 'EXECUTE')
      and not exists (select 1 from aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                      where a.grantee = ro.oid and a.privilege_type = 'EXECUTE')
      and exists (select 1 from aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                  where a.grantee in (0, 'anon'::regrole) and a.privilege_type = 'EXECUTE')
  loop
    raise notice '0155: %', r.cmd;
    execute r.cmd;
    insert into rechte_sicherung.gegeben_0155 (art, objekt, teil, rolle, recht)
    values (r.art, r.objekt, r.teil, r.rolname, r.recht)
    on conflict (art, objekt, teil, rolle, recht) do nothing;
    gegeben := gegeben + 1;
  end loop;
  raise notice '0155: % Rechte ausdruecklich gegeben, die bisher nur ueber PUBLIC bestanden.', gegeben;

  -- ---------- 4. Entziehen ----------
  revoke all on all tables in schema public from anon, public;
  revoke all on all sequences in schema public from anon, public;
  revoke all on all routines in schema public from anon, public;
  -- Spaltenrechte einzeln: Ob das REVOKE auf die Tabelle sie mitnimmt, prueft
  -- die Selbstpruefung; hier wird es nicht vorausgesetzt.
  for r in
    select distinct format('revoke all (%I) on table %s from %s', a.attname, format('%I.%I', 'public', c.relname),
                           -- regrole::text setzt Anfuehrungszeichen schon selbst, wo noetig;
                           -- quote_ident darum haette doppelt gequotet (critical F10 d).
                           case x.grantee when 0 then 'public' else x.grantee::regrole::text end) as cmd
    from pg_class c join pg_attribute a on a.attrelid = c.oid, aclexplode(a.attacl) x
    where c.relnamespace = 'public'::regnamespace and a.attacl is not null
      and (x.grantee = 0 or x.grantee = 'anon'::regrole)
  loop
    execute r.cmd;
  end loop;

  alter default privileges for role postgres in schema public revoke all on tables from anon, public;
  alter default privileges for role postgres in schema public revoke all on sequences from anon, public;
  alter default privileges for role postgres in schema public revoke all on functions from anon, public;
  alter default privileges for role postgres in schema public revoke all on types from anon;
  alter default privileges for role postgres revoke all on tables from anon;
  alter default privileges for role postgres revoke all on sequences from anon;
  alter default privileges for role postgres revoke all on types from anon;
  alter default privileges for role postgres revoke all on functions from anon, public;

  -- ---------- 5. Selbstpruefung ----------
  drop table if exists pg_temp.eff_nachher;
  execute 'create temp table eff_nachher on commit drop as ' || q_eff;

  -- 5a. Keine Rolle ausser anon gewinnt oder verliert etwas. Einzige
  -- erlaubte Aenderung: die zehn genannten Systemrollen von Supabase und die
  -- eingebauten pg_-Rollen verlieren EXECUTE, das sie nur ueber PUBLIC oder
  -- anon hatten (sie standen selbst nicht in der Rechteliste). Jede andere
  -- Rolle bricht mit Namen ab, auch eine, die HG oder ein Dienst auf der
  -- echten Datenbank angelegt hat (critical ath-pz7.17 N1).
  -- Zuerst der Auth-Hook (Kopf, Ausnahme von der Ausnahme): Er ist der eine
  -- Verlust, nach dem die Anmeldung scheitert.
  select string_agg(v.objekt, ', ' order by v.objekt) into meldung
  from pg_temp.eff_vorher v
  join pg_temp.eff_nachher h using (rolname, art, objekt, recht)
  join pg_proc p on p.oid = to_regprocedure(v.objekt)
  where v.rolname = 'supabase_auth_admin' and v.art = 'proc' and v.hat and not h.hat
    and p.pronargs = 1 and p.proargtypes[0] = 'jsonb'::regtype and p.prorettype = 'jsonb'::regtype;
  if meldung is not null then
    raise exception E'0155 abgebrochen: supabase_auth_admin verloere das Ausfuehrrecht auf %, und so sieht ein Auth-Hook aus. Erst `grant execute on function <name>(jsonb) to supabase_auth_admin;`, dann 0155 noch einmal. Nichts wurde geaendert.', meldung;
  end if;

  select count(*), string_agg(z, E'\n  ' order by z) filter (where nr <= 20)
    into n, meldung
  from (
    select format('%s %s %s %s: vorher %s, nachher %s', v.rolname, v.art, v.objekt, v.recht, v.hat, h.hat) as z,
           row_number() over (order by v.rolname, v.art, v.objekt, v.recht) as nr
    from pg_temp.eff_vorher v
    full join pg_temp.eff_nachher h using (rolname, art, objekt, recht)
    where v.hat is distinct from h.hat
      and not (v.hat and not h.hat and v.art = 'proc'
               and (v.rolname ~ '^pg_'
                    or v.rolname in ('authenticator', 'dashboard_user', 'pgbouncer', 'supabase_auth_admin',
                                     'supabase_etl_admin', 'supabase_functions_admin', 'supabase_privileged_role',
                                     'supabase_read_only_user', 'supabase_replication_admin', 'supabase_storage_admin'))
               and not exists (select 1 from pg_temp.genannt_vorher g
                               where g.rolname = v.rolname and g.objekt = v.objekt))
  ) x;
  if n > 0 then
    raise exception E'0155 abgebrochen: % Rechte anderer Rollen haetten sich geaendert. Nichts wurde geaendert. (Verliert eine Rolle ausserhalb der genannten Systemrollen EXECUTE: Ausgabe an Claude; ob sie das Recht braucht, entscheidet HG, dann `grant execute on function <name> to <rolle>;` und 0155 noch einmal.)\n  %', n, meldung;
  end if;

  for r in
    select v.rolname, count(*) as anzahl,
           string_agg(v.objekt, ', ' order by v.objekt) as namen
    from pg_temp.eff_vorher v join pg_temp.eff_nachher h using (rolname, art, objekt, recht)
    where v.hat and not h.hat
    group by v.rolname order by v.rolname
  loop
    if r.rolname in ('supabase_auth_admin', 'supabase_storage_admin', 'authenticator') then
      -- Die drei Rollen, die Dienste von Supabase tragen: mit Namen, damit
      -- HG sieht, ob eine davon gebraucht wird (critical F3).
      raise notice '0155: Ausnahme: % fuehrt % Funktionen in public nicht mehr aus (hatte sie nur ueber PUBLIC oder anon): %', r.rolname, r.anzahl, r.namen;
    else
      raise notice '0155: Ausnahme: % fuehrt % Funktionen in public nicht mehr aus (hatte sie nur ueber PUBLIC oder anon).', r.rolname, r.anzahl;
    end if;
  end loop;

  -- 5b. Kein Eintrag fuer anon oder PUBLIC bleibt stehen, gleich welcher
  -- Vergeber (Schema und Typ: nur USAGE, benannte Ausnahme).
  select count(*), string_agg(z, E'\n  ' order by z) filter (where nr <= 20)
    into n, meldung
  from (
    select z, row_number() over (order by z) as nr from (
      select format('%s %s %s (Vergeber %s)', c.oid::regclass, case a.grantee when 0 then 'PUBLIC' else 'anon' end,
                    a.privilege_type, a.grantor::regrole) as z
      from pg_class c, aclexplode(coalesce(c.relacl, acldefault(case when c.relkind = 'S' then 's' else 'r' end::"char", c.relowner))) a
      where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p', 'v', 'm', 'f', 'S')
        and (a.grantee = 0 or a.grantee = 'anon'::regrole)
      union all
      select format('%s.%s %s %s (Vergeber %s)', c.oid::regclass, t.attname, case a.grantee when 0 then 'PUBLIC' else 'anon' end,
                    a.privilege_type, a.grantor::regrole)
      from pg_class c join pg_attribute t on t.attrelid = c.oid, aclexplode(t.attacl) a
      where c.relnamespace = 'public'::regnamespace and t.attacl is not null
        and (a.grantee = 0 or a.grantee = 'anon'::regrole)
      union all
      select format('%s %s %s (Vergeber %s)', p.oid::regprocedure, case a.grantee when 0 then 'PUBLIC' else 'anon' end,
                    a.privilege_type, a.grantor::regrole)
      from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
      where p.pronamespace = 'public'::regnamespace and (a.grantee = 0 or a.grantee = 'anon'::regrole)
      union all
      select format('Schema public %s %s', case a.grantee when 0 then 'PUBLIC' else 'anon' end, a.privilege_type)
      from pg_namespace s, aclexplode(coalesce(s.nspacl, acldefault('n', s.nspowner))) a
      where s.nspname = 'public' and (a.grantee = 0 or a.grantee = 'anon'::regrole) and a.privilege_type <> 'USAGE'
      union all
      select format('Typ %s %s %s', format_type(t.oid, null), case a.grantee when 0 then 'PUBLIC' else 'anon' end, a.privilege_type)
      from pg_type t, aclexplode(coalesce(t.typacl, acldefault('T', t.typowner))) a
      where t.typnamespace = 'public'::regnamespace and (a.grantee = 0 or a.grantee = 'anon'::regrole)
        and a.privilege_type <> 'USAGE'
      union all
      -- Standardrechte der Rolle postgres: keine Zeile darf anon nennen,
      -- PUBLIC nur USAGE auf Typen (eingebauter Standard).
      select format('Standardrecht postgres %s %s: %s %s',
                    coalesce(nullif(d.defaclnamespace, 0)::regnamespace::text, 'global'), d.defaclobjtype,
                    case a.grantee when 0 then 'PUBLIC' else 'anon' end, a.privilege_type)
      from pg_default_acl d, aclexplode(d.defaclacl) a
      where d.defaclrole = 'postgres'::regrole and (a.grantee = 0 or a.grantee = 'anon'::regrole)
        and d.defaclnamespace in (0, 'public'::regnamespace)
        and not (d.defaclobjtype = 'T' and a.grantee = 0 and a.privilege_type = 'USAGE')
      union all
      -- Ohne globale Zeile gilt der eingebaute Standard, und der gibt PUBLIC
      -- das Ausfuehrrecht auf jede neue Funktion.
      select 'Standardrecht postgres global f: keine Zeile, also PUBLIC EXECUTE eingebaut'
      where not exists (select 1 from pg_default_acl d
                        where d.defaclrole = 'postgres'::regrole and d.defaclnamespace = 0 and d.defaclobjtype = 'f')
      union all
      select format('anon erbt von %s', m.roleid::regrole) from pg_auth_members m where m.member = 'anon'::regrole
    ) y
  ) x;
  if n > 0 then
    raise exception E'0155 abgebrochen: % Rechte von anon oder PUBLIC bleiben stehen. Nichts wurde geaendert.\n  %', n, meldung;
  end if;

  -- 5c. anon wirksam (auch ueber Mitgliedschaften): auf nichts in public ein
  -- Recht. eff_* enthaelt anon nicht.
  select count(*) into n
  from (
    select 1 from pg_class c cross join unnest(tabrechte) p(recht)
    where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p', 'v', 'm', 'f')
      and has_table_privilege('anon', c.oid, p.recht)
    union all
    select 1 from pg_class c cross join unnest(array['SELECT', 'INSERT', 'UPDATE', 'REFERENCES']) p(recht)
    where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p', 'v', 'm', 'f')
      and has_any_column_privilege('anon', c.oid, p.recht)
    union all
    select 1 from pg_class c cross join unnest(array['USAGE', 'SELECT', 'UPDATE']) p(recht)
    where c.relnamespace = 'public'::regnamespace and c.relkind = 'S'
      and has_sequence_privilege('anon', c.oid, p.recht)
    union all
    select 1 from pg_proc p
    where p.pronamespace = 'public'::regnamespace and has_function_privilege('anon', p.oid, 'EXECUTE')
  ) x;
  if n > 0 then
    raise exception '0155 abgebrochen: anon hat wirksam noch % Rechte in public. Nichts wurde geaendert.', n;
  end if;

  -- Was ausserhalb liegt, nur melden: Standardrechte anderer Rollen in public
  -- (gehoeren nicht postgres) und Standardrechte von postgres in anderen
  -- Schemata (lokal: storage; Storage ist aus, Skill lokal).
  for r in
    select d.defaclrole::regrole::text as rolle,
           coalesce(nullif(d.defaclnamespace, 0)::regnamespace::text, 'global') as schema,
           string_agg(distinct d.defaclobjtype::text, ',') as arten
    from pg_default_acl d, aclexplode(d.defaclacl) a
    where (a.grantee = 0 or a.grantee = 'anon'::regrole)
      and ((d.defaclnamespace = 'public'::regnamespace and d.defaclrole <> 'postgres'::regrole)
        or (d.defaclrole = 'postgres'::regrole and d.defaclnamespace not in (0, 'public'::regnamespace)))
    group by 1, 2 order by 1, 2
  loop
    raise notice '0155: nicht geaendert (ausserhalb): Standardrecht von % in %, Arten %, gibt anon oder PUBLIC Rechte.', r.rolle, r.schema, r.arten;
  end loop;

  -- Bekommen authenticated und service_role NEUE Objekte von postgres in
  -- public weiter ueber ein Standardrecht? Bis 0155 ging EXECUTE auf neue
  -- Funktionen auch ueber PUBLIC; jetzt nur noch ueber das Standardrecht oder
  -- ein ausdrueckliches grant. Fehlt es, nur melden: Jede neue Funktion hat
  -- ab 0156 ihr grant in derselben Datei (scripts/test-migrations.mjs, 5).
  for r in
    select ro.rolname, s.art, s.recht
    from pg_roles ro
    cross join (values ('r', 'SELECT', 'Tabellen'), ('S', 'USAGE', 'Sequenzen'), ('f', 'EXECUTE', 'Funktionen'))
      s(typ, recht, art)
    where ro.rolname in ('authenticated', 'service_role')
      and not exists (select 1 from pg_default_acl d, aclexplode(d.defaclacl) a
                      where d.defaclrole = 'postgres'::regrole and d.defaclnamespace in (0, 'public'::regnamespace)
                        and d.defaclobjtype = s.typ::"char" and a.grantee = ro.oid and a.privilege_type = s.recht)
    order by 1, 2
  loop
    raise notice '0155: Hinweis: Standardrecht von postgres in public gibt % kein % auf neue %; jede neue braucht ein ausdrueckliches grant.', r.rolname, r.recht, r.art;
  end loop;

  raise notice '0155: anon und PUBLIC ohne Rechte in public; Selbstpruefung ohne Abweichung.';
end
$rechte$;



\echo ===== Rechte nach 0171 und 0155 (VORHER-Abfrage aus dem Kopf von 0171, unveraendert) =====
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
