\set ON_ERROR_STOP 1
begin;
\echo '=== Katalog N0'
set local search_path to default;
select 'KAT-N0|' || replace(x, E'\n', ' ~ ') from (
select 'REGEL|' || tablename || '|' || policyname || '|' || permissive || '|' || roles::text || '|' || cmd || '|' || coalesce(qual, '') || '|' || coalesce(with_check, '')
  from pg_policies where schemaname = 'public'
union all
select 'FUNK|' || p.oid::regprocedure::text || '|' || md5(regexp_replace(btrim(p.prosrc), '\s+', ' ', 'g')) || '|' ||
       concat_ws(' | ', p.proowner::regrole::text, p.prosecdef::text, p.provolatile::text, p.proconfig::text, p.proacl::text)
  from pg_proc p where p.pronamespace = 'public'::regnamespace
union all
select 'TAB|' || c.oid::regclass::text || '|' || coalesce(c.relacl::text, '') || '|rls=' || c.relrowsecurity::text
  from pg_class c where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'v', 'm', 'S', 'p')
union all
select 'SPALTE|' || a.attrelid::regclass::text || '.' || a.attname || '|' || a.attacl::text
  from pg_attribute a join pg_class c on c.oid = a.attrelid
 where c.relnamespace = 'public'::regnamespace and a.attacl is not null and a.attacl <> '{}'
union all
select 'KOMM|' || c.relname || '.' || p.polname || '|' || d.description
  from pg_description d join pg_policy p on p.oid = d.objoid join pg_class c on c.oid = p.polrelid
 where d.classoid = 'pg_policy'::regclass and c.relnamespace = 'public'::regnamespace
) k(x) order by 1;
\echo '=== 0155_rueckweg.sql'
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
-- (begin entfernt)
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

-- (commit entfernt)

\echo '=== Schritt 1 R155'
set local search_path to default;
select 'S1-R155|' || q.migration || '|' || q.da from (
select v.migration, v.da
from (values
  ('0133', exists (select 1 from pg_trigger where tgname = 'cycle_freigaben_staff_teams')),
  ('0134', exists (select 1 from information_schema.columns where table_schema = 'public' and table_name = 'training_logs' and column_name = 'weight_left')),
  ('0135', to_regclass('public.training_absences') is not null),
  ('0136', exists (select 1 from information_schema.columns where table_schema = 'public' and table_name = 'monitoring_config' and column_name = 'acwr_player_entry' and column_default = 'false')),
  ('0137', (select count(*) from pg_proc where pronamespace = 'public'::regnamespace and prosecdef and proname in ('analytics_exercise_intro', 'analytics_load_buckets', 'analytics_player_load', 'analytics_player_buckets')) = 4),
  ('0138', exists (select 1 from pg_proc where pronamespace = 'public'::regnamespace and proname = 'lesbare_spieler')),
  ('0139', exists (select 1 from pg_trigger where tgname = 'trg_physio_appt_fest')),
  ('0140', exists (select 1 from pg_proc where pronamespace = 'public'::regnamespace and proname = 'handle_new_user' and position('''role''' in prosrc) = 0)),
  ('0141', exists (select 1 from pg_proc where pronamespace = 'public'::regnamespace and proname = 'cycle_can_see' and position('cycle_staff_zustaendig' in prosrc) > 0)),
  ('0142', exists (select 1 from pg_proc where pronamespace = 'public'::regnamespace and proname = 'handle_new_user' and not has_function_privilege('authenticated', oid, 'execute'))),
  ('0143', exists (select 1 from pg_proc where pronamespace = 'public'::regnamespace and proname = 'analytics_exercise_series')),
  ('0144', exists (select 1 from pg_proc where pronamespace = 'public'::regnamespace and proname = 'exercise_in_use')),
  ('0145', (select count(*) from pg_proc where pronamespace = 'public'::regnamespace and proname in ('athlet_uebungen', 'athlet_uebung_saetze')) = 2),
  ('0146', exists (select 1 from pg_proc where pronamespace = 'public'::regnamespace and proname = 'athlet_belastung')),
  ('0147', exists (select 1 from information_schema.columns where table_schema = 'public' and table_name = 'monitoring_config' and column_name = 'athlete_gps_visible')),
  ('0148', exists (select 1 from pg_policies where schemaname = 'public' and tablename = 'profiles' and policyname = 'profiles_select' and position('are_friends' in qual) = 0)),
  ('0149', exists (select 1 from information_schema.columns where table_schema = 'public' and table_name = 'diagnostics' and column_name = 'equipment_1_vendor')),
  ('0150', exists (select 1 from information_schema.columns where table_schema = 'public' and table_name = 'diagnostics' and column_name = 'cod_505_left')),
  ('0151', exists (select 1 from pg_proc where pronamespace = 'public'::regnamespace and proname = 'setze_tageswerte_einrichtung')),
  ('0152', exists (select 1 from information_schema.columns where table_schema = 'public' and table_name = 'load_entries' and column_name = 'session_no')),
  ('0153', exists (select 1 from pg_policies where schemaname = 'public' and tablename = 'load_entries' and policyname = 'load_entries_select' and position('betreute_spieler' in qual) > 0)),
  ('0154', (select count(*) from pg_policies where schemaname = 'public' and position('lesbare_spieler' in qual) > 0 and tablename in ('topup_runs', 'warmup_completions', 'exercise_selections', 'exercise_settings', 'training_notes', 'pain_reports')) = 6),
  ('0155', (not has_function_privilege('anon', 'public.lesbare_spieler()', 'execute') and not coalesce(has_function_privilege('anon', to_regprocedure('public.betreute_spieler()'), 'execute'), false) and not has_table_privilege('anon', 'public.profiles', 'select') and exists (select 1 from pg_default_acl where defaclrole = 'postgres'::regrole and defaclnamespace = 0 and defaclobjtype = 'f'))),
  ('0156', (select count(*) from pg_proc where pronamespace = 'public'::regnamespace and proname in ('athlet_belastung', 'set_player_meta') and position('Europe/Berlin' in prosrc) > 0 and position('current_date' in prosrc) = 0) = 2),
  ('0157', exists (select 1 from pg_proc where oid = to_regprocedure('public.block_week_cells(uuid, date, date)') and position('training_sessions' in prosrc) > 0)),
  ('0158', exists (select 1 from pg_proc where oid = to_regprocedure('public.can_plan_team(uuid)')) and coalesce((select position('can_plan_team' in prosrc) > 0 from pg_proc where oid = to_regprocedure('public.setze_tageswerte_einrichtung(uuid, boolean, boolean)')), false)),
  ('0159', exists (select 1 from pg_extension where extname = 'pg_cron') and coalesce((select position('token_expires_at' in prosrc) > 0 from pg_proc where oid = to_regprocedure('public.vbg_purge_consent_proof()')), false)),
  ('0160', not exists (select 1 from pg_policies where schemaname = 'public' and policyname in ('vbg_consents_write', 'vbg_export_log_insert')) and not has_table_privilege('authenticated', 'public.vbg_consents', 'select') and has_column_privilege('authenticated', 'public.vbg_consents', 'status', 'select') and not has_column_privilege('authenticated', 'public.vbg_consents', 'token', 'select')),
  ('0161', exists (select 1 from pg_proc where oid = to_regprocedure('public.can_enter_player(uuid)')) and (select count(*) from pg_policies where schemaname = 'public' and tablename in ('daily_loads', 'cmj_tests', 'submax_hr_tests') and cmd <> 'SELECT' and position('can_enter_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0) = 9 and not exists (select 1 from pg_policies where schemaname = 'public' and cmd <> 'SELECT' and policyname <> 'injury_notes_insert' and position('can_coach_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0) and (select count(*) from pg_proc where oid in (to_regprocedure('public.set_player_position(uuid, text)'), to_regprocedure('public.set_player_meta(uuid, date, boolean, integer, boolean)')) and position('can_coach_player' in prosrc) = 0) = 2),
  ('0164', coalesce((select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) = 'd8f8e1fefd9702f64dd6d460f3e89270' from pg_proc where oid = to_regprocedure('public.can_treat_player(uuid)')), false)),
  ('0165', coalesce((select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) = 'bf179c835f342473533df96047c13182' from pg_proc where oid = to_regprocedure('public.can_enter_player(uuid)')), false) and coalesce((select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) = '530224a955c7bf392cb06b07ae299644' from pg_proc where oid = to_regprocedure('public.can_edit_player_meta(uuid)')), false) and (select count(*) from pg_proc where oid in (to_regprocedure('public.set_player_position(uuid, text)'), to_regprocedure('public.set_player_meta(uuid, date, boolean, integer, boolean)')) and position('can_edit_player_meta' in prosrc) > 0 and position('can_coach_player' in prosrc) = 0 and position('can_enter_player' in prosrc) = 0) = 2 and not exists (select 1 from pg_policies where schemaname = 'public' and tablename = 'injury_events' and cmd <> 'SELECT') and (select count(*) from pg_policies where schemaname = 'public' and position('can_enter_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0) = 9),
  ('0166', not exists (select 1 from pg_policies where schemaname = 'public' and cmd = 'ALL' and tablename in ('anamnesis_records', 'anamnesis_templates', 'injuries', 'injury_history', 'injury_notes', 'injury_phases', 'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals', 'rehab_plan_checks', 'rehab_plan_items', 'rehab_test_defs', 'rehab_test_results')) and (select count(*) from pg_policies where schemaname = 'public' and cmd <> 'SELECT' and tablename in ('anamnesis_records', 'anamnesis_templates', 'injuries', 'injury_history', 'injury_notes', 'injury_phases', 'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals', 'rehab_plan_checks', 'rehab_plan_items', 'rehab_test_defs', 'rehab_test_results')) = 33 and not exists (select 1 from pg_policies where schemaname = 'public' and tablename in ('pain_reports', 'rehab_plan_checks') and cmd <> 'SELECT' and position('can_treat_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0) and exists (select 1 from pg_policies where schemaname = 'public' and tablename = 'injuries' and policyname = 'injuries_insert' and position('created_by' in coalesce(with_check, '')) > 0) and not has_table_privilege('authenticated', 'public.injuries', 'delete') and not has_table_privilege('authenticated', 'public.injury_notes', 'update') and has_column_privilege('authenticated', 'public.injury_notes', 'read_by', 'update'))
) as v(migration, da)
order by v.migration
) q;
\echo '=== Katalog R155'
set local search_path to default;
select 'KAT-R155|' || replace(x, E'\n', ' ~ ') from (
select 'REGEL|' || tablename || '|' || policyname || '|' || permissive || '|' || roles::text || '|' || cmd || '|' || coalesce(qual, '') || '|' || coalesce(with_check, '')
  from pg_policies where schemaname = 'public'
union all
select 'FUNK|' || p.oid::regprocedure::text || '|' || md5(regexp_replace(btrim(p.prosrc), '\s+', ' ', 'g')) || '|' ||
       concat_ws(' | ', p.proowner::regrole::text, p.prosecdef::text, p.provolatile::text, p.proconfig::text, p.proacl::text)
  from pg_proc p where p.pronamespace = 'public'::regnamespace
union all
select 'TAB|' || c.oid::regclass::text || '|' || coalesce(c.relacl::text, '') || '|rls=' || c.relrowsecurity::text
  from pg_class c where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'v', 'm', 'S', 'p')
union all
select 'SPALTE|' || a.attrelid::regclass::text || '.' || a.attname || '|' || a.attacl::text
  from pg_attribute a join pg_class c on c.oid = a.attrelid
 where c.relnamespace = 'public'::regnamespace and a.attacl is not null and a.attacl <> '{}'
union all
select 'KOMM|' || c.relname || '.' || p.polname || '|' || d.description
  from pg_description d join pg_policy p on p.oid = d.objoid join pg_class c on c.oid = p.polrelid
 where d.classoid = 'pg_policy'::regclass and c.relnamespace = 'public'::regnamespace
) k(x) order by 1;
\echo '=== ABBRUCH-PROBE 0166_rueckweg.sql'
savepoint abbruch_1;
\set ON_ERROR_STOP 0
-- Rueckweg zu 0166: Akte-Schreibregeln und Tabellenrechte wieder wie nach 0164.
--   - die `for all`-Regeln aus 0078 und 0080 (injuries_write, injury_phases_write,
--     physio_sessions_write, injury_history_write, anamnesis_records_write,
--     rehab_test_results_write, rehab_plan_items_write, rehab_plan_checks_write,
--     physio_recos_write, injury_todos_write, rehab_goals_write,
--     anamnesis_templates_write, rehab_test_defs_write), Wortlaut wie dort;
--   - injury_notes_update, pain_reports_insert, pain_reports_update wie 0078;
--   - authenticated bekommt DELETE auf injuries, injury_phases,
--     anamnesis_records, physio_recommendations, pain_reports,
--     rehab_plan_checks, injury_notes und UPDATE auf injury_notes zurueck; das
--     Spaltenrecht UPDATE (read_at, read_by) wird entzogen;
--   - die Kommentare von 0166 gehen mit ihren Regeln.
-- injury_notes_insert und alle Leseregeln fasst er nicht an.
--
-- ER OEFFNET ath-a3f UND ath-d1v WIEDER: Wer behandelt (Physio,
-- Athletiktrainer, Admin der Mannschaft), loescht danach ueber die
-- Schnittstelle wieder Verletzungen, Phasen, Anamnesen, Empfehlungen, aendert
-- Phasen, Behandlungen, Testergebnisse, Reha-Plan und jede Spalte einer Notiz,
-- schreibt Schmerzberichte und Reha-Haken fuer den Athleten; ein Admin loescht
-- wieder Standardvorlagen samt allen Boegen und Ergebnissen daran (die App
-- bietet nichts davon an). Ein Admin, Physio oder Athletiktrainer, der Subjekt
-- einer Akte ist und sich selbst behandeln kann, liest seine eigene Akte wieder.
-- Keine Daten gehen verloren.
--
-- SETZT VORAUS: den Stand nach 0166 (oder schon den vor 0166: zweiter Lauf),
-- je Tabelle. Sonst bricht die Datei ohne Aenderung ab. Haengt weder von
-- can_treat_player noch von 0155 ab: Er laeuft vor und nach den Rueckwegen 0164,
-- 0165 und 0155. Nach dem Rueckweg 0166 ist 0166 erneut einspielbar, solange
-- 0164 und 0155 stehen; ein erneutes 0164 oder 0154 laeuft nach ihm wieder.
-- Code: keiner noetig (die App braucht nichts, was 0166 genommen hat).
-- Darf zweimal laufen. 0155 muss danach nicht noch einmal laufen (gibt anon und
-- PUBLIC nichts).
-- (begin entfernt)
set local lock_timeout = '5s';
-- Der Vergleich mit den Listen liest Regeltexte, wie pg_policies sie zeigt;
-- die Namen darin haengen am search_path der Sitzung (Funktionen aus public
-- ohne Schema). Darum fest, wie 0154 (0153, critical r1 F5). Gefunden in der
-- Kette „0155 und 0166 in einer Transaktion“: 0155 setzt den search_path
-- lokal um, und 0166 brach ab (ath-a3f, storage 1).
set local search_path = public;

do $pruef$
declare
  vorher constant text[] := array[
    'anamnesis_records|anamnesis_records_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'anamnesis_templates|anamnesis_templates_write|ALL|PERMISSIVE|{public}|((owner_id = auth.uid()) OR is_strict_admin())|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'injuries|injuries_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'injury_history|injury_history_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'injury_notes|injury_notes_insert|INSERT|PERMISSIVE|{public}||((author_id = auth.uid()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_coach_player(i.player_id)))))',
    'injury_notes|injury_notes_update|UPDATE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id))))',
    'injury_phases|injury_phases_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_phases.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_phases.injury_id) AND can_treat_player(i.player_id))))',
    'injury_todos|injury_todos_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))',
    'pain_reports|pain_reports_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_treat_player(player_id))',
    'pain_reports|pain_reports_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_treat_player(player_id))|((player_id = auth.uid()) OR can_treat_player(player_id))',
    'physio_recommendations|physio_recos_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'physio_sessions|physio_sessions_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_goals|rehab_goals_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_plan_checks|rehab_plan_checks_write|ALL|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_treat_player(player_id))|((player_id = auth.uid()) OR can_treat_player(player_id))',
    'rehab_plan_items|rehab_plan_items_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_test_defs|rehab_test_defs_write|ALL|PERMISSIVE|{public}|((owner_id = auth.uid()) OR is_strict_admin())|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'rehab_test_results|rehab_test_results_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id))))'
  ];
  nachher constant text[] := array[
    'anamnesis_records|anamnesis_records_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (filled_by = ( SELECT auth.uid() AS uid)))',
    'anamnesis_records|anamnesis_records_update|UPDATE|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'anamnesis_templates|anamnesis_templates_delete|DELETE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|',
    'anamnesis_templates|anamnesis_templates_insert|INSERT|PERMISSIVE|{public}||(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'anamnesis_templates|anamnesis_templates_update|UPDATE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'injuries|injuries_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injuries|injuries_update|UPDATE|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'injury_history|injury_history_delete|DELETE|PERMISSIVE|{public}|can_treat_player(player_id)|',
    'injury_history|injury_history_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injury_notes|injury_notes_insert|INSERT|PERMISSIVE|{public}||((author_id = auth.uid()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_coach_player(i.player_id)))))',
    'injury_notes|injury_notes_update|UPDATE|PERMISSIVE|{public}|((is_athletic_trainer() OR is_strict_admin()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id)))))|((is_athletic_trainer() OR is_strict_admin()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id)))) AND (read_by = ( SELECT auth.uid() AS uid)))',
    'injury_phases|injury_phases_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_phases.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injury_todos|injury_todos_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))|',
    'injury_todos|injury_todos_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injury_todos|injury_todos_update|UPDATE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))',
    'pain_reports|pain_reports_insert|INSERT|PERMISSIVE|{public}||(player_id = ( SELECT auth.uid() AS uid))',
    'pain_reports|pain_reports_update|UPDATE|PERMISSIVE|{public}|(player_id = ( SELECT auth.uid() AS uid))|(player_id = ( SELECT auth.uid() AS uid))',
    'physio_recommendations|physio_recos_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'physio_recommendations|physio_recos_update|UPDATE|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'physio_sessions|physio_sessions_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id))))|',
    'physio_sessions|physio_sessions_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'rehab_goals|rehab_goals_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))|',
    'rehab_goals|rehab_goals_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'rehab_goals|rehab_goals_update|UPDATE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_plan_checks|rehab_plan_checks_insert|INSERT|PERMISSIVE|{public}||(player_id = ( SELECT auth.uid() AS uid))',
    'rehab_plan_checks|rehab_plan_checks_update|UPDATE|PERMISSIVE|{public}|(player_id = ( SELECT auth.uid() AS uid))|(player_id = ( SELECT auth.uid() AS uid))',
    'rehab_plan_items|rehab_plan_items_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id))))|',
    'rehab_plan_items|rehab_plan_items_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'rehab_test_defs|rehab_test_defs_delete|DELETE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|',
    'rehab_test_defs|rehab_test_defs_insert|INSERT|PERMISSIVE|{public}||(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'rehab_test_defs|rehab_test_defs_update|UPDATE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'rehab_test_results|rehab_test_results_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id))))|',
    'rehab_test_results|rehab_test_results_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))'
  ];
  tabellen constant text[] := array['anamnesis_records', 'anamnesis_templates', 'injuries', 'injury_history', 'injury_notes',
    'injury_phases', 'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals',
    'rehab_plan_checks', 'rehab_plan_items', 'rehab_test_defs', 'rehab_test_results'];
  tab text;
  ist text[];
  sv text[];
  sn text[];
  meldung text := '';
begin
  foreach tab in array tabellen loop
    ist := array(
      select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
             || regexp_replace(coalesce(qual, ''), '\s+', ' ', 'g') || '|' || regexp_replace(coalesce(with_check, ''), '\s+', ' ', 'g')
      from pg_policies where schemaname = 'public' and tablename = tab and cmd <> 'SELECT');
    sv := array(select x from unnest(vorher) x where split_part(x, '|', 1) = tab);
    sn := array(select x from unnest(nachher) x where split_part(x, '|', 1) = tab);
    if not ((ist @> sn and sn @> ist) or (ist @> sv and sv @> ist)) then
      meldung := meldung || format(E'\n  %s: unerwartet %s',
        tab, coalesce((select string_agg(split_part(x, '|', 2) || ' (' || split_part(x, '|', 3) || ')', ', ')
                       from unnest(ist) x where x <> all(sv) and x <> all(sn)), '-')
             || coalesce('; fehlt gegenueber nach 0166 ' || (select string_agg(split_part(x, '|', 2), ', ') from unnest(sn) x where x <> all(ist)), ''));
    end if;
  end loop;
  if meldung <> '' then
    raise exception '0166-Rueckweg abgebrochen: Die Schreibregeln entsprechen weder dem Stand nach noch dem vor 0166. Nichts wurde geaendert, Ausgabe an Claude.%', meldung;
  end if;

  drop table if exists pg_temp.vor_r0166_regeln;
  create temp table vor_r0166_regeln on commit drop as
  select tablename::text as tabelle, policyname::text as regel, permissive, roles::text as rollen, cmd,
         coalesce(qual, '') as qual, coalesce(with_check, '') as with_check
  from pg_policies where schemaname = 'public';
  drop table if exists pg_temp.vor_r0166_rechte;
  create temp table vor_r0166_rechte on commit drop as
  select c.relname::text as objekt, '' as teil, a.grantee, a.privilege_type, a.is_grantable
  from pg_class c, aclexplode(coalesce(c.relacl, acldefault(case when c.relkind = 'S' then 's'::"char" else 'r'::"char" end, c.relowner))) a
  where c.relnamespace = 'public'::regnamespace
  union all
  select c.relname::text, t.attname::text, a.grantee, a.privilege_type, a.is_grantable
  from pg_class c join pg_attribute t on t.attrelid = c.oid, aclexplode(nullif(t.attacl, '{}')) a
  where c.relnamespace = 'public'::regnamespace and t.attacl is not null;
end
$pruef$;

-- ---------- Regeln von 0166 weg ----------
drop policy if exists injuries_insert on public.injuries;
drop policy if exists injuries_update on public.injuries;
drop policy if exists injury_phases_insert on public.injury_phases;
drop policy if exists physio_sessions_insert on public.physio_sessions;
drop policy if exists physio_sessions_delete on public.physio_sessions;
drop policy if exists injury_history_insert on public.injury_history;
drop policy if exists injury_history_delete on public.injury_history;
drop policy if exists anamnesis_records_insert on public.anamnesis_records;
drop policy if exists anamnesis_records_update on public.anamnesis_records;
drop policy if exists rehab_test_results_insert on public.rehab_test_results;
drop policy if exists rehab_test_results_delete on public.rehab_test_results;
drop policy if exists rehab_plan_items_insert on public.rehab_plan_items;
drop policy if exists rehab_plan_items_delete on public.rehab_plan_items;
drop policy if exists physio_recos_insert on public.physio_recommendations;
drop policy if exists physio_recos_update on public.physio_recommendations;
drop policy if exists injury_todos_insert on public.injury_todos;
drop policy if exists injury_todos_update on public.injury_todos;
drop policy if exists injury_todos_delete on public.injury_todos;
drop policy if exists rehab_goals_insert on public.rehab_goals;
drop policy if exists rehab_goals_update on public.rehab_goals;
drop policy if exists rehab_goals_delete on public.rehab_goals;
drop policy if exists rehab_plan_checks_insert on public.rehab_plan_checks;
drop policy if exists rehab_plan_checks_update on public.rehab_plan_checks;
drop policy if exists anamnesis_templates_insert on public.anamnesis_templates;
drop policy if exists anamnesis_templates_update on public.anamnesis_templates;
drop policy if exists anamnesis_templates_delete on public.anamnesis_templates;
drop policy if exists rehab_test_defs_insert on public.rehab_test_defs;
drop policy if exists rehab_test_defs_update on public.rehab_test_defs;
drop policy if exists rehab_test_defs_delete on public.rehab_test_defs;
drop policy if exists injury_notes_update on public.injury_notes;
drop policy if exists pain_reports_insert on public.pain_reports;
drop policy if exists pain_reports_update on public.pain_reports;
-- zweiter Lauf: die alten Namen
drop policy if exists injuries_write on public.injuries;
drop policy if exists injury_phases_write on public.injury_phases;
drop policy if exists physio_sessions_write on public.physio_sessions;
drop policy if exists injury_history_write on public.injury_history;
drop policy if exists anamnesis_records_write on public.anamnesis_records;
drop policy if exists rehab_test_results_write on public.rehab_test_results;
drop policy if exists rehab_plan_items_write on public.rehab_plan_items;
drop policy if exists rehab_plan_checks_write on public.rehab_plan_checks;
drop policy if exists physio_recos_write on public.physio_recommendations;
drop policy if exists injury_todos_write on public.injury_todos;
drop policy if exists rehab_goals_write on public.rehab_goals;
drop policy if exists anamnesis_templates_write on public.anamnesis_templates;
drop policy if exists rehab_test_defs_write on public.rehab_test_defs;

-- ---------- Regeln wie 0078 und 0080, Wortlaut von dort ----------
create policy injuries_write on public.injuries
  for all using ( public.can_treat_player(player_id) )
  with check ( public.can_treat_player(player_id) );
create policy physio_sessions_write on public.physio_sessions
  for all using (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  ) with check (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  );
create policy injury_notes_update on public.injury_notes
  for update using (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  ) with check (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  );
create policy injury_phases_write on public.injury_phases
  for all using (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  ) with check (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  );
create policy pain_reports_insert on public.pain_reports
  for insert with check ( player_id = auth.uid() or public.can_treat_player(player_id) );
create policy pain_reports_update on public.pain_reports
  for update using ( player_id = auth.uid() or public.can_treat_player(player_id) )
  with check ( player_id = auth.uid() or public.can_treat_player(player_id) );
create policy anamnesis_templates_write on public.anamnesis_templates
  for all using ( owner_id = auth.uid() or public.is_strict_admin() )
  with check ( (owner_id = auth.uid() and not is_standard) or public.is_strict_admin() );
create policy anamnesis_records_write on public.anamnesis_records
  for all using ( public.can_treat_player(player_id) )
  with check ( public.can_treat_player(player_id) );
create policy injury_history_write on public.injury_history
  for all using ( public.can_treat_player(player_id) )
  with check ( public.can_treat_player(player_id) );
create policy rehab_test_defs_write on public.rehab_test_defs
  for all using ( owner_id = auth.uid() or public.is_strict_admin() )
  with check ( (owner_id = auth.uid() and not is_standard) or public.is_strict_admin() );
create policy rehab_test_results_write on public.rehab_test_results
  for all using (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  ) with check (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  );
create policy rehab_plan_items_write on public.rehab_plan_items
  for all using (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  ) with check (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  );
create policy rehab_plan_checks_write on public.rehab_plan_checks
  for all using ( player_id = auth.uid() or public.can_treat_player(player_id) )
  with check ( player_id = auth.uid() or public.can_treat_player(player_id) );
create policy physio_recos_write on public.physio_recommendations
  for all using ( public.can_treat_player(player_id) )
  with check ( public.can_treat_player(player_id) );
create policy injury_todos_write on public.injury_todos
  for all using (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  ) with check (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  );
create policy rehab_goals_write on public.rehab_goals
  for all using (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  ) with check (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  );

-- ---------- Tabellenrechte von authenticated wie vor 0166 ----------
-- Erst das Spaltenrecht weg, dann das Tabellenrecht zurueck (ein Spaltenrecht
-- neben dem Tabellenrecht stoerte nicht, stuende aber als Rest in der Liste).
revoke update (read_at, read_by) on table public.injury_notes from authenticated;
grant update on table public.injury_notes to authenticated;
grant delete on table public.injuries, public.injury_phases, public.anamnesis_records,
  public.physio_recommendations, public.pain_reports, public.rehab_plan_checks, public.injury_notes
  to authenticated;

do $selbst$
declare
  vorher constant text[] := array[
    'anamnesis_records|anamnesis_records_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'anamnesis_templates|anamnesis_templates_write|ALL|PERMISSIVE|{public}|((owner_id = auth.uid()) OR is_strict_admin())|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'injuries|injuries_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'injury_history|injury_history_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'injury_notes|injury_notes_insert|INSERT|PERMISSIVE|{public}||((author_id = auth.uid()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_coach_player(i.player_id)))))',
    'injury_notes|injury_notes_update|UPDATE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id))))',
    'injury_phases|injury_phases_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_phases.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_phases.injury_id) AND can_treat_player(i.player_id))))',
    'injury_todos|injury_todos_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))',
    'pain_reports|pain_reports_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_treat_player(player_id))',
    'pain_reports|pain_reports_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_treat_player(player_id))|((player_id = auth.uid()) OR can_treat_player(player_id))',
    'physio_recommendations|physio_recos_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'physio_sessions|physio_sessions_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_goals|rehab_goals_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_plan_checks|rehab_plan_checks_write|ALL|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_treat_player(player_id))|((player_id = auth.uid()) OR can_treat_player(player_id))',
    'rehab_plan_items|rehab_plan_items_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_test_defs|rehab_test_defs_write|ALL|PERMISSIVE|{public}|((owner_id = auth.uid()) OR is_strict_admin())|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'rehab_test_results|rehab_test_results_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id))))'
  ];
  tabellen constant text[] := array['anamnesis_records', 'anamnesis_templates', 'injuries', 'injury_history', 'injury_notes',
    'injury_phases', 'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals',
    'rehab_plan_checks', 'rehab_plan_items', 'rehab_test_defs', 'rehab_test_results'];
  ohne_loeschen constant text[] := array['anamnesis_records', 'injuries', 'injury_notes', 'injury_phases', 'pain_reports',
    'physio_recommendations', 'rehab_plan_checks'];
  ist text[];
  abw text;
begin
  ist := array(
    select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
           || regexp_replace(coalesce(qual, ''), '\s+', ' ', 'g') || '|' || regexp_replace(coalesce(with_check, ''), '\s+', ' ', 'g')
    from pg_policies where schemaname = 'public' and tablename = any (tabellen) and cmd <> 'SELECT');
  if not (ist @> vorher and vorher @> ist) then
    raise exception E'0166-Rueckweg abgebrochen: Schreibregeln nicht wie vor 0166. Nichts wurde geaendert.\n  unerwartet: %\n  fehlt: %',
      coalesce((select string_agg(x, ' ; ') from unnest(ist) x where x <> all(vorher)), '-'),
      coalesce((select string_agg(x, ' ; ') from unnest(vorher) x where x <> all(ist)), '-');
  end if;

  select string_agg(format('%s.%s', x.tabelle, x.regel), ', ') into abw
  from (
    (select tabelle, regel, permissive, rollen, cmd, qual, with_check
       from pg_temp.vor_r0166_regeln where not (tabelle = any (tabellen) and cmd <> 'SELECT')
     except
     select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, '')
       from pg_policies where schemaname = 'public' and not (tablename = any (tabellen) and cmd <> 'SELECT'))
    union all
    (select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, '')
       from pg_policies where schemaname = 'public' and not (tablename = any (tabellen) and cmd <> 'SELECT')
     except
     select tabelle, regel, permissive, rollen, cmd, qual, with_check
       from pg_temp.vor_r0166_regeln where not (tabelle = any (tabellen) and cmd <> 'SELECT'))
  ) x;
  if abw is not null then
    raise exception '0166-Rueckweg abgebrochen: andere Regeln geaendert: %. Nichts wurde geaendert.', abw;
  end if;

  select string_agg(x, ', ') into abw from (
    select c.relname || ' ' || p.recht || ' fehlt' as x from pg_class c
      cross join unnest(array['SELECT', 'INSERT', 'UPDATE', 'DELETE']) p(recht)
    where c.relnamespace = 'public'::regnamespace and c.relname = any (tabellen)
      and not has_table_privilege('authenticated', c.oid, p.recht)
    union all
    select 'injury_notes.' || t.attname || ' Spaltenrecht bleibt' from pg_attribute t
    where t.attrelid = 'public.injury_notes'::regclass and t.attnum > 0 and not t.attisdropped
      and exists (select 1 from aclexplode(nullif(t.attacl, '{}')) a where a.grantee = 'authenticated'::regrole)
  ) y;
  if abw is not null then
    raise exception '0166-Rueckweg abgebrochen: Rechte nicht wie vor 0166: %. Nichts wurde geaendert.', abw;
  end if;

  -- Rechtelisten: nur die Eintraege von authenticated, die 0166 genommen bzw. gegeben hat.
  select string_agg(format('%s %s%s %s %s', x.seite, x.objekt, case when x.teil <> '' then '.' || x.teil else '' end,
                           case when x.grantee = 0 then 'PUBLIC' else x.grantee::regrole::text end, x.privilege_type), ', ') into abw
  from (
    (select 'weg' as seite, * from pg_temp.vor_r0166_rechte
     except
     select 'weg', c.relname::text, '', a.grantee, a.privilege_type, a.is_grantable
     from pg_class c, aclexplode(coalesce(c.relacl, acldefault(case when c.relkind = 'S' then 's'::"char" else 'r'::"char" end, c.relowner))) a
     where c.relnamespace = 'public'::regnamespace
     except
     select 'weg', c.relname::text, t.attname::text, a.grantee, a.privilege_type, a.is_grantable
     from pg_class c join pg_attribute t on t.attrelid = c.oid, aclexplode(nullif(t.attacl, '{}')) a
     where c.relnamespace = 'public'::regnamespace and t.attacl is not null)
    union all
    ((select 'dazu' as seite, c.relname::text as objekt, '' as teil, a.grantee, a.privilege_type, a.is_grantable
      from pg_class c, aclexplode(coalesce(c.relacl, acldefault(case when c.relkind = 'S' then 's'::"char" else 'r'::"char" end, c.relowner))) a
      where c.relnamespace = 'public'::regnamespace
      union all
      select 'dazu', c.relname::text, t.attname::text, a.grantee, a.privilege_type, a.is_grantable
      from pg_class c join pg_attribute t on t.attrelid = c.oid, aclexplode(nullif(t.attacl, '{}')) a
      where c.relnamespace = 'public'::regnamespace and t.attacl is not null)
     except
     select 'dazu', * from pg_temp.vor_r0166_rechte)
  ) x
  where not (x.grantee = 'authenticated'::regrole and (
          (x.seite = 'dazu' and x.teil = '' and x.privilege_type = 'DELETE' and x.objekt = any (ohne_loeschen))
       or (x.seite = 'dazu' and x.teil = '' and x.objekt = 'injury_notes' and x.privilege_type = 'UPDATE')
       or (x.seite = 'weg' and x.objekt = 'injury_notes' and x.teil in ('read_at', 'read_by') and x.privilege_type = 'UPDATE')));
  if abw is not null then
    raise exception '0166-Rueckweg abgebrochen: Rechtelisten anders als erwartet geaendert: %. Nichts wurde geaendert.', abw;
  end if;

  raise notice '0166-Rueckweg: Akte-Schreibregeln und Rechte wie nach 0164 (for all aus 0078/0080; DELETE und UPDATE fuer authenticated zurueck); alle anderen Regeln und Rechte unveraendert.';
end
$selbst$;

-- (commit entfernt)

select 'ABBRUCH-PROBE NICHT abgebrochen: 0166_rueckweg.sql lief durch';
rollback to savepoint abbruch_1;
\set ON_ERROR_STOP 1
select 'ABBRUCH-PROBE zurueck am Sicherungspunkt 1';
\echo '=== ABBRUCH-PROBE 0166_akte_nur_was_die_app_anbietet.sql'
savepoint abbruch_2;
\set ON_ERROR_STOP 0
-- ============================================================
-- 0166: Die Akte laesst ueber die Schnittstelle nur zu, was die App anbietet
--       (ath-a3f, mit ath-d1v)
-- ============================================================
-- WAS FALSCH WAR (nach 0164). Elf der dreizehn Akte-Tabellen hatten eine
-- Schreibregel `for all` mit can_treat_player (0078, 0080): Wer behandelt
-- (Physio, Athletiktrainer, Admin der Mannschaft), konnte damit ueber die
-- Schnittstelle JEDEN Befehl, auch die, die die App nie anbietet: eine
-- Verletzung, eine Phase, eine Anamnese, eine Empfehlung loeschen (ath-d1v),
-- Phasen, Behandlungen, Testergebnisse und Reha-Plan aendern. Auf
-- pain_reports und rehab_plan_checks schrieben Behandelnde Schmerzbericht und
-- Reha-Haken fuer den Athleten; die App laesst das nur den Athleten selbst.
-- injury_notes_update liess Physio, Athletiktrainer und Admin jede Spalte einer
-- Notiz aendern (auch den Text); die App setzt nur „gelesen“, und nur als
-- Athletiktrainer oder Admin. Dazu (P3): Ein Admin konnte die
-- Standard-Anamnesebogen und Standardtests loeschen, und mit ihnen ueber die
-- Kaskade jeden ausgefuellten Bogen und jedes Ergebnis daran.
-- HG 28.12.2026: „Beides sperren (Recommended)“; Gate A „Freigeben“; eigene
-- Akte (P2) „Ja, wie vorgesehen“; Standardvorlagen (P3) „Ja, gleich
-- mitnehmen“.
--
-- DER MASSSTAB – die Schreiber der App, woertlich. Einziger Schreiber dieser
-- Tabellen mit dem Nutzerzugang ist src/app/akte/actions.ts (gesucht: jedes
-- `.from("<Tabelle>")` in src, Schreibbefehle in src/lib, Funktionen und
-- Ausloeser der Datenbank; die Selbstpruefung 5 sucht die letzten beiden noch
-- einmal):
--
--   src/app/akte/actions.ts:15-18, vor jedem Schreiben der Behandelnden
--     (createInjury, updateInjury, updateVbgInjury, setInjuryPhase,
--     addPhysioSession, deletePhysioSession, addInjuryHistory,
--     deleteInjuryHistory, saveAnamnesis, Vorlagen und Tests, addTestResult,
--     deleteTestResult, addRehabPlanItem, deleteRehabPlanItem,
--     addRecommendation, setRecommendationActive, To-dos, Ziele):
--       function canTreatRole(p: Profile): boolean {
--         return p.role === "physio" || p.role === "athletic_trainer" || p.role === "admin";
--       }
--   Die Befehle je Tabelle (Aufrufe in actions.ts):
--     injuries                insert 117-134 · update 178, 224, 252 · kein delete
--     injury_phases           insert 139, 257 · kein update, kein delete
--     physio_sessions         insert 293-305 · delete 327 · kein update
--     injury_history          insert 407-421 · delete 440 · kein update
--     anamnesis_records       select 464, dann update 481-484 oder insert 485 · kein delete
--     rehab_test_results      insert 605-618 · delete 636 · kein update
--     rehab_plan_items        insert 662 · delete 687 · kein update
--     physio_recommendations  insert 703 · update 723-726 · kein delete
--     injury_todos            insert 749 · update 769-772 · delete 788
--     rehab_goals             insert 811 · update 832-835 · delete 851
--   Jedes Anlegen setzt den Eintragenden selbst (created_by: me.id in 131,
--   143, 260, 302, 418, 615, 669, 707, 754, 817; filled_by: me.id in 477).
--
--   src/app/akte/actions.ts:375-381 (markUebergabeRead), einziger Aendernde
--   von injury_notes:
--       if (me.role !== "athletic_trainer" && me.role !== "admin")
--         return { ok: false, message: "Keine Berechtigung." };
--       ...
--         .from("injury_notes")
--         .update({ read_at: new Date().toISOString(), read_by: me.id })
--   Angelegt wird eine Notiz in 352-361 (addInjuryNote, staffRole, auch der
--   Trainer); geloescht nie.
--
--   src/app/akte/actions.ts:867-869 und 885-895 (savePainReport), 903-904 und
--   921-929 (checkRehabToday), einzige Schreiber von pain_reports und
--   rehab_plan_checks:
--       if (me.role !== "player")
--         return { ok: false, message: "Nur Athleten." };
--       ...
--       supabase.from("pain_reports").upsert({ player_id: me.id, … },
--         { onConflict: "player_id,injury_id,report_date" })
--       supabase.from("rehab_plan_checks").upsert({ …, player_id: me.id, … },
--         { onConflict: "injury_id,player_id,check_date" })
--
--   Vorlagen: deleteAnamnesisTemplate (527-545) und deleteTestDef (576-588)
--   bietet die Oberflaeche nur fuer eigene Vorlagen an
--   (src/components/akte/AnamnesisTemplateBuilder.tsx:45 `own = templates
--   .filter((t) => t.owner_id === meId)`, Loeschen 126-139 nur in `own`;
--   Standard 71-97 „schreibgeschuetzt“, nur „Duplizieren & anpassen“;
--   src/components/akte/TestDefsManager.tsx:41, 214-216 `deletable` nur in
--   `own`, 226-228 Standard `deletable={false}`). Standardvorlagen haben
--   owner_id null (0078:176, 237). Geaendert wird eine Vorlage nur in
--   updateAnamnesisTemplate (510-525), aus dem Editor der eigenen Vorlage.
--
-- UEBERSETZT (je Tabelle und Befehl; „behandelt“ = can_treat_player aus 0164,
-- bei den Kind-Tabellen ueber die Verletzung, Bedingung Zeichen fuer Zeichen
-- wie in der `for all`-Regel davor; „selbst“ = created_by, bei
-- anamnesis_records filled_by, = (select auth.uid())):
--     Tabelle                 anlegen              aendern              loeschen
--     injuries                behandelt + selbst   behandelt            niemand
--     injury_phases           behandelt + selbst   niemand              niemand
--     physio_sessions         behandelt + selbst   niemand              behandelt
--     injury_history          behandelt + selbst   niemand              behandelt
--     anamnesis_records       behandelt + selbst   behandelt            niemand
--     rehab_test_results      behandelt + selbst   niemand              behandelt
--     rehab_plan_items        behandelt + selbst   niemand              behandelt
--     physio_recommendations  behandelt + selbst   behandelt            niemand
--     injury_todos            behandelt + selbst   behandelt            behandelt
--     rehab_goals             behandelt + selbst   behandelt            behandelt
--     injury_notes            wie bisher (0078)    AT/Admin, behandelt, niemand
--                                                  read_by = selbst,
--                                                  nur read_at, read_by
--     pain_reports            player_id = selbst   player_id = selbst   niemand
--     rehab_plan_checks       player_id = selbst   player_id = selbst   niemand
--   „niemand“ heisst: keine Regel fuer diesen Befehl. Lesen laeuft nur noch
--   ueber die Leseregeln (sie bleiben unveraendert). injury_notes_insert,
--   pain_reports_insert, pain_reports_update und injury_notes_update behalten
--   ihre Namen (0161, 0165 und Schritt 1 nennen injury_notes_insert).
--   Vorlagen (anamnesis_templates, rehab_test_defs): `for all` wird je Befehl
--   geteilt, die Bedingungen von heute bleiben, nur Aendern und Loeschen
--   verlangen dazu `not is_standard`. Das Aendern gehoert dazu: Sonst setzte
--   ein Admin is_standard auf false und loeschte danach (zwei Schritte).
--
-- ZWEITE SCHICHT, Tabellenrechte von authenticated:
--   - DELETE entzogen auf den sieben Tabellen ohne Loeschweg (injuries,
--     injury_phases, anamnesis_records, physio_recommendations, pain_reports,
--     rehab_plan_checks, injury_notes). Legt ein erneuter Teil von 0078 oder
--     0080 eine `for all`-Regel wieder an, loescht trotzdem niemand.
--   - injury_notes: Tabellenrecht UPDATE entzogen (das nimmt auch jedes
--     Spaltenrecht UPDATE mit), dann nur UPDATE (read_at, read_by). Den Text,
--     den Autor, die Art und die Verletzung einer Notiz aendert damit kein
--     Konto, auch nicht mit einer Regel, die die Zeile durchlaesst.
--   Nie `grant all` (gaebe TRUNCATE, ath-88g). service_role behaelt alles
--   (Saat, Dienstzugang der App). Kaskaden loeschen weiter: Sie laufen als
--   Eigentuemer der Tabelle, ohne Rechte- und Zeilenpruefung (Loeschen eines
--   Athleten samt Akte; Loeschen einer eigenen Vorlage samt ausgefuellter
--   Boegen bzw. Ergebnisse, wovor die App warnt: AnamnesisTemplateBuilder.tsx:131).
--
-- WER WAS DARF, ab 0166 (ueber die Schnittstelle):
--   Physio, Athletiktrainer, Admin, die den Athleten behandeln: was die Tabelle
--     oben sagt; Notiz „gelesen“ nur Athletiktrainer und Admin.
--   Trainer: legt weiter Akte-Notizen an (injury_notes_insert, can_coach_player),
--     sonst nichts (wie nach 0164).
--   Athlet: Schmerzbericht und Reha-Haken nur fuer sich (player_id), anlegen und
--     aendern; loeschen nicht.
--   Niemand: eine Verletzung, Phase, Anamnese, Empfehlung, einen Schmerzbericht,
--     einen Reha-Haken oder eine Notiz loeschen; eine Phase, Behandlung,
--     Vorgeschichte, ein Testergebnis oder eine Reha-Uebung aendern; eine
--     Standardvorlage aendern oder loeschen.
--   FOLGE, die HG kennt (Plan): Eine versehentlich angelegte Verletzung kann
--   auch ein Admin nicht loeschen, nur abschliessen. Die App bietet das schon
--   heute nicht an.
--
-- LESEN. Ein permissiver Wegfall fuegt keiner Lesemenge etwas hinzu. Die
-- `for all`-Regeln gaben bisher auch Lesen; jede ihrer Bedingungen steht in der
-- Leseregel (can_treat_player liegt ganz in can_view_player, 0015), AUSSER beim
-- eigenen Datensatz eines Kontos, das sich selbst behandeln koennte (jeder
-- Admin; Physio und Athletiktrainer mit staff_teams-Zeile auf der eigenen
-- profiles.team_id). Ist so ein Konto Subjekt einer Akte, liest es von ihr
-- NEUN Tabellen nicht mehr: injuries, physio_sessions, injury_phases,
-- anamnesis_records, injury_history, rehab_test_results, injury_todos,
-- rehab_goals (Leseregel `auth.uid() <> player_id`) und rehab_plan_items
-- (Unterabfrage auf injuries unter RLS). Es behaelt pain_reports,
-- rehab_plan_checks, physio_recommendations (eigener Zweig der Leseregel).
-- Gewollt (P2, HG 28.12.2026; 0078: „Subjekt sieht die Akte nicht direkt“),
-- wie beim Athleten in 0164. Auf den Vorlagen liegt die alte Bedingung
-- (owner_id = auth.uid() or is_strict_admin()) in der Leseregel: kein Verlust.
-- Lokal belegt mit einem Lesevergleich vor und nach 0166 (Bericht storage
-- ath-a3f): genau die vorher festgelegten Unterschiede.
--
-- GRENZEN, benannt (P4, P9; nicht Teil von 0166):
--   - Wer behandelt, kann ueber die Schnittstelle weiter jede Spalte einer
--     Zeile aendern, die er aendern darf (auch player_id einer Verletzung, einer
--     Empfehlung, einer Anamnese, injury_id eines To-dos). 0166 ist „je Tabelle
--     und Befehl“, nicht je Spalte (ausser injury_notes).
--   - Ein Athlet kann einen Schmerzbericht oder Reha-Haken an eine fremde oder
--     abgeschlossene Verletzung haengen, wenn er deren Kennung kennt, oder mit
--     injury_id leer anlegen; die App prueft beides mit dem Dienstzugang
--     (actions.ts:874-882, 910-918). Eigener Befund.
--   - Ein Admin loescht ueber die Schnittstelle weiter eine eigene Vorlage
--     eines anderen Kontos (is_strict_admin); die App bietet nur eigene an.
--
-- WAS 0166 TUT, eine Transaktion:
--   - Vorpruefung je Tabelle (sonst Abbruch ohne Aenderung);
--   - die Schreibregeln der 15 Tabellen: alte weg, neue je Befehl (zweiter Lauf
--     und der Stand „0166 plus wieder angelegtes `for all`“ enden gleich);
--   - Tabellenrechte von authenticated wie oben;
--   - Kommentare an den Regeln, die eine Rolle oder Spalte eingrenzen;
--   - Selbstpruefung (sonst Abbruch: dann ist nichts geaendert).
--
-- LAUFZEIT. Lesen wird eher billiger: Keine Leseabfrage fragt mehr eine
-- `for all`-Regel mit can_treat_player je Zeile (nicht gemessen). Schreiben
-- fragt dieselbe Funktion wie vorher, dazu `(select auth.uid())` einmal je
-- Abfrage.
--
-- ============================================================
-- REIHENFOLGE: nach 0164 und 0165 (Fahrplan Schritt 4), vor 0159. Setzt
-- 0155 (anon und PUBLIC ohne Rechte auf den 15 Tabellen) und 0164
-- (can_treat_player mit Rolle) voraus. Zum Code beliebig: Kein Weg der App
-- braucht, was 0166 nimmt (Tabelle oben, Planpruefung ath-a3f).
-- 0166 prueft vorher den Stand und bricht sonst ohne Aenderung ab:
--   - can_treat_player mit dem Rumpf aus 0164;
--   - anon und PUBLIC ohne Recht auf den 15 Tabellen (sonst erst 0155);
--   - authenticated hat, was die App braucht (Lesen und Anlegen auf allen 15,
--     Aendern und Loeschen wo die App es tut). Fehlt etwas, scheitert die App
--     schon heute; Abbruch mit dem Namen;
--   - je Tabelle die Schreibregeln wie vor 0166, wie nach 0166, oder wie nach
--     0166 plus die `for all`-Regel aus 0078/0080 (ein erneuter Teil davon):
--     Diese entfernt 0166.
-- NACH EINEM ERNEUTEN TEIL VON 0078 ODER 0080 (eine `…_write`-Regel): 0166
-- noch einmal. Schritt 1, Zeile 0166 zeigt dazwischen false.
-- EIN ERNEUTES 0164 ODER 0154 bricht nach 0166 ohne Aenderung ab (0164 zaehlt
-- vierzehn Regeln mit can_treat_player, 0154 heftet pain_reports_insert und
-- _update fest): erst Rueckweg 0166, dann die Datei, dann 0166.
-- Ein erneutes 0165 und der Rueckweg 0165 laufen nach 0166 durch (sie
-- vergleichen nur die eigenen Tabellen; injury_notes_insert bleibt).
-- RUECKWEG 0155 NACH 0166: Er gibt anon (und PUBLIC, falls dort vor 0155 etwas
-- stand) die alten Tabellenrechte zurueck; ueber PUBLIC haette authenticated
-- wieder DELETE und UPDATE auf injury_notes. Danach 0155 noch einmal, dann 0166
-- noch einmal (0155 gibt authenticated ausdruecklich, was es nur ueber PUBLIC
-- hatte; 0166 nimmt es wieder).
-- 0166 gibt anon und PUBLIC nichts; 0155 muss danach nicht noch einmal laufen.
-- Rueckweg: supabase/rueckweg/0166_rueckweg.sql – er OEFFNET ath-a3f und
-- ath-d1v wieder; unabhaengig von den Rueckwegen 0164, 0165 und 0155.
--
-- ============================================================
-- ABFRAGEN VOR DEM EINSPIELEN (aendern nichts, ohne Platzhalter; im SQL-Editor
-- laeuft alles als postgres und sieht alle Zeilen):
--
-- 1) Schreibregeln der 15 Tabellen heute:
--
--   select tablename, policyname, cmd from pg_policies
--   where schemaname = 'public' and cmd <> 'SELECT'
--     and tablename in ('anamnesis_records','anamnesis_templates','injuries','injury_history','injury_notes','injury_phases','injury_todos','pain_reports','physio_recommendations','physio_sessions','rehab_goals','rehab_plan_checks','rehab_plan_items','rehab_test_defs','rehab_test_results')
--   order by 1, 2;
--
-- Erwartet: 17 Zeilen. Dreizehn `…_write` mit ALL (auch physio_recos_write,
-- anamnesis_templates_write, rehab_test_defs_write), injury_notes_insert
-- INSERT, injury_notes_update UPDATE, pain_reports_insert INSERT,
-- pain_reports_update UPDATE. Jede andere Zeile: 0166 bricht ab; bitte melden.
--
-- 2) Tabellen- und Spaltenrechte der 15 Tabellen heute:
--
--   select c.relname as tabelle,
--          has_table_privilege('authenticated', c.oid, 'DELETE') as auth_loeschen,
--          has_table_privilege('authenticated', c.oid, 'UPDATE') as auth_aendern,
--          has_table_privilege('authenticated', c.oid, 'INSERT') as auth_anlegen,
--          has_table_privilege('anon', c.oid, 'SELECT') as anon_lesen,
--          coalesce((select string_agg(distinct a.privilege_type, ',') from aclexplode(c.relacl) a where a.grantee = 0), '-') as public_rechte,
--          coalesce((select string_agg(t.attname || '=' || t.attacl::text, ' ' order by t.attname) from pg_attribute t
--                    where t.attrelid = c.oid and t.attacl is not null), '-') as spaltenrechte
--   from pg_class c
--   where c.relnamespace = 'public'::regnamespace
--     and c.relname in ('anamnesis_records','anamnesis_templates','injuries','injury_history','injury_notes','injury_phases','injury_todos','pain_reports','physio_recommendations','physio_sessions','rehab_goals','rehab_plan_checks','rehab_plan_items','rehab_test_defs','rehab_test_results')
--   order by 1;
--
-- Erwartet (lokal so): 15 Zeilen, auth_loeschen, auth_aendern, auth_anlegen
-- ueberall true, anon_lesen false, public_rechte und spaltenrechte „-“. Nach
-- 0166 ist auth_loeschen false bei injuries, injury_phases, anamnesis_records,
-- physio_recommendations, pain_reports, rehab_plan_checks, injury_notes;
-- auth_aendern false bei injury_notes; spaltenrechte bei injury_notes
-- „read_at=… read_by=…“. Steht bei public_rechte etwas, oder ist anon_lesen
-- true: 0155 fehlt, 0166 bricht ab.
--
-- 3) Was 0166 betrifft, nur Anzahlen:
--
--   select x.tabelle, s.role::text as rolle_subjekt,
--          (s.role::text = 'admin' or (s.role::text in ('physio', 'athletic_trainer')
--             and exists (select 1 from public.staff_teams st where st.profile_id = s.id and st.team_id = s.team_id))) as kann_sich_selbst_behandeln,
--          count(*) as eintraege
--   from (
--     select 'injuries' as tabelle, player_id as subjekt from public.injuries
--     union all select 'pain_reports', player_id from public.pain_reports
--     union all select 'anamnesis_records', player_id from public.anamnesis_records
--     union all select 'injury_history', player_id from public.injury_history
--     union all select 'rehab_plan_checks', player_id from public.rehab_plan_checks
--     union all select 'physio_recommendations', player_id from public.physio_recommendations
--     union all select 'physio_sessions', i.player_id from public.physio_sessions c join public.injuries i on i.id = c.injury_id
--     union all select 'injury_notes', i.player_id from public.injury_notes c join public.injuries i on i.id = c.injury_id
--     union all select 'injury_phases', i.player_id from public.injury_phases c join public.injuries i on i.id = c.injury_id
--     union all select 'rehab_test_results', i.player_id from public.rehab_test_results c join public.injuries i on i.id = c.injury_id
--     union all select 'rehab_plan_items', i.player_id from public.rehab_plan_items c join public.injuries i on i.id = c.injury_id
--     union all select 'injury_todos', i.player_id from public.injury_todos c join public.injuries i on i.id = c.injury_id
--     union all select 'rehab_goals', i.player_id from public.rehab_goals c join public.injuries i on i.id = c.injury_id
--   ) x
--   join public.profiles s on s.id = x.subjekt
--   where s.role::text <> 'player'
--   group by 1, 2, 3
--   union all
--   select 'pain_reports (alle)', '-', null, count(*) from public.pain_reports
--   union all
--   select 'rehab_plan_checks (alle)', '-', null, count(*) from public.rehab_plan_checks
--   union all
--   select 'Standardvorlagen Anamnese / Boegen daran', '-', null,
--          (select count(*) from public.anamnesis_templates where is_standard) * 100000
--          + (select count(*) from public.anamnesis_records r join public.anamnesis_templates t on t.id = r.template_id where t.is_standard)
--   union all
--   select 'Standardtests / Ergebnisse daran', '-', null,
--          (select count(*) from public.rehab_test_defs where is_standard) * 100000
--          + (select count(*) from public.rehab_test_results r join public.rehab_test_defs d on d.id = r.test_def_id where d.is_standard)
--   order by 1, 2;
--
-- Erwartet: keine Zeile mit kann_sich_selbst_behandeln = true (Vermutung; ich
-- kann die echte Datenbank nicht pruefen, die Abfrage bestaetigt oder
-- widerlegt es). Eine solche Zeile: dieses Konto liest ab 0166 seine eigene
-- Akte in neun Tabellen nicht mehr (LESEN); bitte melden. Die Zeilen „(alle)“
-- zaehlen Schmerzberichte und Reha-Haken; WER sie eingetragen hat, zeigt keine
-- Spalte (player_id ist das Subjekt, es gibt keine Autorenspalte): Ob je ein
-- Behandelnder einen Schmerzbericht fuer einen Athleten eingetragen hat, sagt
-- keine Abfrage (Satz 3). Die beiden Vorlagen-Zeilen: Zahl der
-- Standardvorlagen mal 100000 plus Zahl der Boegen bzw. Ergebnisse daran
-- (was 0166 vor dem Loeschen schuetzt). Lokal gezaehlt: 100010 (1
-- Standardvorlage, 10 Boegen) und 1000008 (10 Standardtests, 8 Ergebnisse),
-- Schmerzberichte 150, Reha-Haken 0, keine Zeile mit Subjekt ausser Athlet.
--
-- WAS DIE SELBSTPRUEFUNG NICHT SIEHT: TRUNCATE (authenticated hat das Recht
-- auf allen 15 Tabellen weiter, TRUNCATE kennt keine Zeilenregel; ath-88g,
-- ueber die Schnittstelle nach heutigem Lesen nicht erreichbar, ungeprueft);
-- Spalten, die ein Behandelnder aendert (GRENZEN); Schreibwege in Funktionen
-- nur mit der Suche aus 0164 (kein dynamisches SQL, keine anderen Schemata).
-- Sie vergleicht Regeln mit zusammengefasstem Leerraum, so wie pg_policies sie
-- zeigt (lokal Postgres 17; die Version der echten Datenbank ist ungeprueft,
-- wie bei 0154 und 0165).
-- ============================================================

-- (begin entfernt)
set local lock_timeout = '5s';
-- Der Vergleich mit den Listen liest Regeltexte, wie pg_policies sie zeigt;
-- die Namen darin haengen am search_path der Sitzung (Funktionen aus public
-- ohne Schema). Darum fest, wie 0154 (0153, critical r1 F5). Gefunden in der
-- Kette „0155 und 0166 in einer Transaktion“: 0155 setzt den search_path
-- lokal um, und 0166 brach ab (ath-a3f, storage 1).
set local search_path = public;

-- ---------- Vorher: Stand pruefen, sonst Abbruch ohne Aenderung ----------
do $pruef$
declare
  -- Je Schreibregel: Tabelle|Name|Befehl|permissive|Rollen|using|with check,
  -- wie pg_policies sie zeigt, Leerraum zu einem Zeichen zusammengefasst.
  vorher constant text[] := array[
    'anamnesis_records|anamnesis_records_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'anamnesis_templates|anamnesis_templates_write|ALL|PERMISSIVE|{public}|((owner_id = auth.uid()) OR is_strict_admin())|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'injuries|injuries_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'injury_history|injury_history_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'injury_notes|injury_notes_insert|INSERT|PERMISSIVE|{public}||((author_id = auth.uid()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_coach_player(i.player_id)))))',
    'injury_notes|injury_notes_update|UPDATE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id))))',
    'injury_phases|injury_phases_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_phases.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_phases.injury_id) AND can_treat_player(i.player_id))))',
    'injury_todos|injury_todos_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))',
    'pain_reports|pain_reports_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_treat_player(player_id))',
    'pain_reports|pain_reports_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_treat_player(player_id))|((player_id = auth.uid()) OR can_treat_player(player_id))',
    'physio_recommendations|physio_recos_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'physio_sessions|physio_sessions_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_goals|rehab_goals_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_plan_checks|rehab_plan_checks_write|ALL|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_treat_player(player_id))|((player_id = auth.uid()) OR can_treat_player(player_id))',
    'rehab_plan_items|rehab_plan_items_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_test_defs|rehab_test_defs_write|ALL|PERMISSIVE|{public}|((owner_id = auth.uid()) OR is_strict_admin())|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'rehab_test_results|rehab_test_results_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id))))'
  ];
  nachher constant text[] := array[
    'anamnesis_records|anamnesis_records_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (filled_by = ( SELECT auth.uid() AS uid)))',
    'anamnesis_records|anamnesis_records_update|UPDATE|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'anamnesis_templates|anamnesis_templates_delete|DELETE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|',
    'anamnesis_templates|anamnesis_templates_insert|INSERT|PERMISSIVE|{public}||(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'anamnesis_templates|anamnesis_templates_update|UPDATE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'injuries|injuries_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injuries|injuries_update|UPDATE|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'injury_history|injury_history_delete|DELETE|PERMISSIVE|{public}|can_treat_player(player_id)|',
    'injury_history|injury_history_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injury_notes|injury_notes_insert|INSERT|PERMISSIVE|{public}||((author_id = auth.uid()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_coach_player(i.player_id)))))',
    'injury_notes|injury_notes_update|UPDATE|PERMISSIVE|{public}|((is_athletic_trainer() OR is_strict_admin()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id)))))|((is_athletic_trainer() OR is_strict_admin()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id)))) AND (read_by = ( SELECT auth.uid() AS uid)))',
    'injury_phases|injury_phases_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_phases.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injury_todos|injury_todos_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))|',
    'injury_todos|injury_todos_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injury_todos|injury_todos_update|UPDATE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))',
    'pain_reports|pain_reports_insert|INSERT|PERMISSIVE|{public}||(player_id = ( SELECT auth.uid() AS uid))',
    'pain_reports|pain_reports_update|UPDATE|PERMISSIVE|{public}|(player_id = ( SELECT auth.uid() AS uid))|(player_id = ( SELECT auth.uid() AS uid))',
    'physio_recommendations|physio_recos_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'physio_recommendations|physio_recos_update|UPDATE|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'physio_sessions|physio_sessions_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id))))|',
    'physio_sessions|physio_sessions_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'rehab_goals|rehab_goals_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))|',
    'rehab_goals|rehab_goals_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'rehab_goals|rehab_goals_update|UPDATE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_plan_checks|rehab_plan_checks_insert|INSERT|PERMISSIVE|{public}||(player_id = ( SELECT auth.uid() AS uid))',
    'rehab_plan_checks|rehab_plan_checks_update|UPDATE|PERMISSIVE|{public}|(player_id = ( SELECT auth.uid() AS uid))|(player_id = ( SELECT auth.uid() AS uid))',
    'rehab_plan_items|rehab_plan_items_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id))))|',
    'rehab_plan_items|rehab_plan_items_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'rehab_test_defs|rehab_test_defs_delete|DELETE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|',
    'rehab_test_defs|rehab_test_defs_insert|INSERT|PERMISSIVE|{public}||(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'rehab_test_defs|rehab_test_defs_update|UPDATE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'rehab_test_results|rehab_test_results_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id))))|',
    'rehab_test_results|rehab_test_results_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))'
  ];
  tabellen constant text[] := array['anamnesis_records', 'anamnesis_templates', 'injuries', 'injury_history', 'injury_notes',
    'injury_phases', 'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals',
    'rehab_plan_checks', 'rehab_plan_items', 'rehab_test_defs', 'rehab_test_results'];
  -- Was die App mit dem Nutzerzugang braucht (Kopf, DER MASSSTAB).
  app_aendern constant text[] := array['anamnesis_records', 'anamnesis_templates', 'injuries', 'injury_todos',
    'pain_reports', 'physio_recommendations', 'rehab_goals', 'rehab_plan_checks'];
  app_loeschen constant text[] := array['anamnesis_templates', 'injury_history', 'injury_todos', 'physio_sessions',
    'rehab_goals', 'rehab_plan_items', 'rehab_test_defs', 'rehab_test_results'];
  treat_0164 constant text := 'd8f8e1fefd9702f64dd6d460f3e89270';
  tab text;
  ist text[];
  sv text[];
  sn text[];
  sw text[];
  meldung text := '';
  fehlt text;
  roh text;
begin
  -- can_treat_player wie nach 0164 (die neuen Regeln fragen sie).
  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into roh
  from pg_proc where oid = to_regprocedure('public.can_treat_player(uuid)');
  if roh is distinct from treat_0164 then
    raise exception '0166 abgebrochen: can_treat_player hat nicht den Rumpf aus 0164 (md5 %). Erst 0164 (nach einem erneuten Teil von 0078: Rueckweg 0166, 0164, 0166). Nichts wurde geaendert, Ausgabe an Claude.', coalesce(roh, 'fehlt');
  end if;
  if to_regprocedure('public.is_athletic_trainer()') is null or to_regprocedure('public.is_strict_admin()') is null
     or to_regprocedure('public.can_coach_player(uuid)') is null then
    raise exception '0166 abgebrochen: is_athletic_trainer, is_strict_admin oder can_coach_player fehlt. Nichts wurde geaendert, Ausgabe an Claude.';
  end if;

  -- anon und PUBLIC ohne Recht auf den 15 Tabellen (0155).
  select string_agg(distinct c.relname, ', ') into fehlt
  from pg_class c
  where c.relnamespace = 'public'::regnamespace and c.relname = any (tabellen)
    and (exists (select 1 from aclexplode(coalesce(c.relacl, acldefault('r', c.relowner))) a where a.grantee in (0, 'anon'::regrole))
         or exists (select 1 from pg_attribute t, aclexplode(nullif(t.attacl, '{}')) a
                    where t.attrelid = c.oid and t.attacl is not null and a.grantee in (0, 'anon'::regrole)));
  if fehlt is not null then
    raise exception '0166 abgebrochen: anon oder PUBLIC hat Rechte auf %. Erst 0155, dann 0166. Nichts wurde geaendert, Ausgabe an Claude.', fehlt;
  end if;

  -- Was die App braucht, muss authenticated haben; sonst scheitert die App
  -- schon heute, und 0166 waere nicht der Grund.
  select string_agg(x, ', ') into fehlt from (
    select c.relname || ' ' || p.recht as x
    from pg_class c cross join unnest(array['SELECT', 'INSERT']) p(recht)
    where c.relnamespace = 'public'::regnamespace and c.relname = any (tabellen)
      and not has_table_privilege('authenticated', c.oid, p.recht)
    union all
    select c.relname || ' UPDATE' from pg_class c
    where c.relnamespace = 'public'::regnamespace and c.relname = any (app_aendern)
      and not has_table_privilege('authenticated', c.oid, 'UPDATE')
    union all
    select c.relname || ' DELETE' from pg_class c
    where c.relnamespace = 'public'::regnamespace and c.relname = any (app_loeschen)
      and not has_table_privilege('authenticated', c.oid, 'DELETE')
    union all
    select 'injury_notes.' || s.spalte || ' UPDATE' from unnest(array['read_at', 'read_by']) s(spalte)
    where not has_column_privilege('authenticated', 'public.injury_notes', s.spalte, 'UPDATE')
    union all
    select t || ' fehlt' from unnest(tabellen) t where to_regclass('public.' || t) is null
  ) y;
  if fehlt is not null then
    raise exception '0166 abgebrochen: authenticated fehlt, was die App braucht: %. Nichts wurde geaendert, Ausgabe an Claude.', fehlt;
  end if;

  -- Schreibregeln je Tabelle: vorher, nachher (zweiter Lauf) oder nachher plus
  -- die `for all`-Regel aus 0078/0080 (ein erneuter Teil davon).
  drop table if exists pg_temp.vor_0166_stand;
  create temp table vor_0166_stand (tabelle text primary key, stand text not null) on commit drop;
  foreach tab in array tabellen loop
    ist := array(
      select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
             || regexp_replace(coalesce(qual, ''), '\s+', ' ', 'g') || '|' || regexp_replace(coalesce(with_check, ''), '\s+', ' ', 'g')
      from pg_policies where schemaname = 'public' and tablename = tab and cmd <> 'SELECT');
    sv := array(select x from unnest(vorher) x where split_part(x, '|', 1) = tab);
    sn := array(select x from unnest(nachher) x where split_part(x, '|', 1) = tab);
    sw := array(select x from unnest(vorher) x where split_part(x, '|', 1) = tab and split_part(x, '|', 3) = 'ALL');
    if ist @> sv and sv @> ist then
      insert into pg_temp.vor_0166_stand values (tab, 'vorher');
    elsif ist @> sn and sn @> ist then
      insert into pg_temp.vor_0166_stand values (tab, 'nachher');
    elsif cardinality(sw) > 0 and ist @> (sn || sw) and (sn || sw) @> ist then
      insert into pg_temp.vor_0166_stand values (tab, 'nachher und for all');
    else
      meldung := meldung || format(E'\n  %s: unerwartet %s; fehlt gegenueber vorher %s; fehlt gegenueber nachher %s',
        tab,
        coalesce((select string_agg(split_part(x, '|', 2) || ' (' || split_part(x, '|', 3) || ')', ', ') from unnest(ist) x where x <> all(sv) and x <> all(sn)), '-'),
        coalesce((select string_agg(split_part(x, '|', 2), ', ') from unnest(sv) x where x <> all(ist)), '-'),
        coalesce((select string_agg(split_part(x, '|', 2), ', ') from unnest(sn) x where x <> all(ist)), '-'));
    end if;
  end loop;
  if meldung <> '' then
    raise exception '0166 abgebrochen: Die Schreibregeln entsprechen weder dem Stand vor noch dem nach 0166 (Abfrage 1 im Kopf). Nichts wurde geaendert, Ausgabe an Claude.%', meldung;
  end if;
  raise notice '0166: Schreibregeln vorher: %',
    (select string_agg(stand || ' ' || n, ', ' order by stand) from (select stand, count(*) as n from pg_temp.vor_0166_stand group by stand) s);
  if exists (select 1 from pg_temp.vor_0166_stand where stand = 'nachher und for all') then
    raise notice '0166: entfernt die wieder angelegten for-all-Regeln auf: %',
      (select string_agg(tabelle, ', ' order by tabelle) from pg_temp.vor_0166_stand where stand = 'nachher und for all');
  end if;

  -- Stand fuer die Selbstpruefung: alle Regeln in public, alle Rechte in public.
  drop table if exists pg_temp.vor_0166_regeln;
  create temp table vor_0166_regeln on commit drop as
  select tablename::text as tabelle, policyname::text as regel, permissive, roles::text as rollen, cmd,
         coalesce(qual, '') as qual, coalesce(with_check, '') as with_check
  from pg_policies where schemaname = 'public';
  drop table if exists pg_temp.vor_0166_rechte;
  create temp table vor_0166_rechte on commit drop as
  select c.relname::text as objekt, '' as teil, a.grantee, a.privilege_type, a.is_grantable
  from pg_class c, aclexplode(coalesce(c.relacl, acldefault(case when c.relkind = 'S' then 's'::"char" else 'r'::"char" end, c.relowner))) a
  where c.relnamespace = 'public'::regnamespace
  union all
  select c.relname::text, t.attname::text, a.grantee, a.privilege_type, a.is_grantable
  from pg_class c join pg_attribute t on t.attrelid = c.oid, aclexplode(nullif(t.attacl, '{}')) a
  where c.relnamespace = 'public'::regnamespace and t.attacl is not null;
end
$pruef$;

-- ---------- Schreibregeln: alte weg, neue je Befehl ----------
-- Die Vorpruefung hat jeden Stand erkannt; danach ist das Ergebnis immer
-- dasselbe (zweiter Lauf eingeschlossen).
drop policy if exists injuries_write on public.injuries;
drop policy if exists injury_phases_write on public.injury_phases;
drop policy if exists physio_sessions_write on public.physio_sessions;
drop policy if exists injury_history_write on public.injury_history;
drop policy if exists anamnesis_records_write on public.anamnesis_records;
drop policy if exists rehab_test_results_write on public.rehab_test_results;
drop policy if exists rehab_plan_items_write on public.rehab_plan_items;
drop policy if exists physio_recos_write on public.physio_recommendations;
drop policy if exists injury_todos_write on public.injury_todos;
drop policy if exists rehab_goals_write on public.rehab_goals;
drop policy if exists rehab_plan_checks_write on public.rehab_plan_checks;
drop policy if exists anamnesis_templates_write on public.anamnesis_templates;
drop policy if exists rehab_test_defs_write on public.rehab_test_defs;
drop policy if exists injury_notes_update on public.injury_notes;
drop policy if exists pain_reports_insert on public.pain_reports;
drop policy if exists pain_reports_update on public.pain_reports;
drop policy if exists injuries_insert on public.injuries;
drop policy if exists injuries_update on public.injuries;
drop policy if exists injury_phases_insert on public.injury_phases;
drop policy if exists physio_sessions_insert on public.physio_sessions;
drop policy if exists physio_sessions_delete on public.physio_sessions;
drop policy if exists injury_history_insert on public.injury_history;
drop policy if exists injury_history_delete on public.injury_history;
drop policy if exists anamnesis_records_insert on public.anamnesis_records;
drop policy if exists anamnesis_records_update on public.anamnesis_records;
drop policy if exists rehab_test_results_insert on public.rehab_test_results;
drop policy if exists rehab_test_results_delete on public.rehab_test_results;
drop policy if exists rehab_plan_items_insert on public.rehab_plan_items;
drop policy if exists rehab_plan_items_delete on public.rehab_plan_items;
drop policy if exists physio_recos_insert on public.physio_recommendations;
drop policy if exists physio_recos_update on public.physio_recommendations;
drop policy if exists injury_todos_insert on public.injury_todos;
drop policy if exists injury_todos_update on public.injury_todos;
drop policy if exists injury_todos_delete on public.injury_todos;
drop policy if exists rehab_goals_insert on public.rehab_goals;
drop policy if exists rehab_goals_update on public.rehab_goals;
drop policy if exists rehab_goals_delete on public.rehab_goals;
drop policy if exists rehab_plan_checks_insert on public.rehab_plan_checks;
drop policy if exists rehab_plan_checks_update on public.rehab_plan_checks;
drop policy if exists anamnesis_templates_insert on public.anamnesis_templates;
drop policy if exists anamnesis_templates_update on public.anamnesis_templates;
drop policy if exists anamnesis_templates_delete on public.anamnesis_templates;
drop policy if exists rehab_test_defs_insert on public.rehab_test_defs;
drop policy if exists rehab_test_defs_update on public.rehab_test_defs;
drop policy if exists rehab_test_defs_delete on public.rehab_test_defs;

-- Verletzung: anlegen und aendern, wer behandelt; nie loeschen (ath-d1v).
create policy injuries_insert on public.injuries for insert
  with check ( public.can_treat_player(player_id) and created_by = (select auth.uid()) );
create policy injuries_update on public.injuries for update
  using ( public.can_treat_player(player_id) ) with check ( public.can_treat_player(player_id) );

-- Phasenverlauf: nur anlegen (createInjury, setInjuryPhase).
create policy injury_phases_insert on public.injury_phases for insert
  with check ( exists ( select 1 from public.injuries i where i.id = injury_phases.injury_id and public.can_treat_player(i.player_id) )
               and created_by = (select auth.uid()) );

-- Behandlung, Vorgeschichte, Testergebnis, Reha-Uebung: anlegen und entfernen.
create policy physio_sessions_insert on public.physio_sessions for insert
  with check ( exists ( select 1 from public.injuries i where i.id = physio_sessions.injury_id and public.can_treat_player(i.player_id) )
               and created_by = (select auth.uid()) );
create policy physio_sessions_delete on public.physio_sessions for delete
  using ( exists ( select 1 from public.injuries i where i.id = physio_sessions.injury_id and public.can_treat_player(i.player_id) ) );

create policy injury_history_insert on public.injury_history for insert
  with check ( public.can_treat_player(player_id) and created_by = (select auth.uid()) );
create policy injury_history_delete on public.injury_history for delete
  using ( public.can_treat_player(player_id) );

create policy rehab_test_results_insert on public.rehab_test_results for insert
  with check ( exists ( select 1 from public.injuries i where i.id = rehab_test_results.injury_id and public.can_treat_player(i.player_id) )
               and created_by = (select auth.uid()) );
create policy rehab_test_results_delete on public.rehab_test_results for delete
  using ( exists ( select 1 from public.injuries i where i.id = rehab_test_results.injury_id and public.can_treat_player(i.player_id) ) );

create policy rehab_plan_items_insert on public.rehab_plan_items for insert
  with check ( exists ( select 1 from public.injuries i where i.id = rehab_plan_items.injury_id and public.can_treat_player(i.player_id) )
               and created_by = (select auth.uid()) );
create policy rehab_plan_items_delete on public.rehab_plan_items for delete
  using ( exists ( select 1 from public.injuries i where i.id = rehab_plan_items.injury_id and public.can_treat_player(i.player_id) ) );

-- Anamnese und Empfehlung: anlegen und aendern (saveAnamnesis zweimal,
-- setRecommendationActive); nie loeschen.
create policy anamnesis_records_insert on public.anamnesis_records for insert
  with check ( public.can_treat_player(player_id) and filled_by = (select auth.uid()) );
create policy anamnesis_records_update on public.anamnesis_records for update
  using ( public.can_treat_player(player_id) ) with check ( public.can_treat_player(player_id) );

create policy physio_recos_insert on public.physio_recommendations for insert
  with check ( public.can_treat_player(player_id) and created_by = (select auth.uid()) );
create policy physio_recos_update on public.physio_recommendations for update
  using ( public.can_treat_player(player_id) ) with check ( public.can_treat_player(player_id) );

-- To-do und Ziel: anlegen, abhaken, entfernen.
create policy injury_todos_insert on public.injury_todos for insert
  with check ( exists ( select 1 from public.injuries i where i.id = injury_todos.injury_id and public.can_treat_player(i.player_id) )
               and created_by = (select auth.uid()) );
create policy injury_todos_update on public.injury_todos for update
  using ( exists ( select 1 from public.injuries i where i.id = injury_todos.injury_id and public.can_treat_player(i.player_id) ) )
  with check ( exists ( select 1 from public.injuries i where i.id = injury_todos.injury_id and public.can_treat_player(i.player_id) ) );
create policy injury_todos_delete on public.injury_todos for delete
  using ( exists ( select 1 from public.injuries i where i.id = injury_todos.injury_id and public.can_treat_player(i.player_id) ) );

create policy rehab_goals_insert on public.rehab_goals for insert
  with check ( exists ( select 1 from public.injuries i where i.id = rehab_goals.injury_id and public.can_treat_player(i.player_id) )
               and created_by = (select auth.uid()) );
create policy rehab_goals_update on public.rehab_goals for update
  using ( exists ( select 1 from public.injuries i where i.id = rehab_goals.injury_id and public.can_treat_player(i.player_id) ) )
  with check ( exists ( select 1 from public.injuries i where i.id = rehab_goals.injury_id and public.can_treat_player(i.player_id) ) );
create policy rehab_goals_delete on public.rehab_goals for delete
  using ( exists ( select 1 from public.injuries i where i.id = rehab_goals.injury_id and public.can_treat_player(i.player_id) ) );

-- Notiz: „gelesen“ setzen nur Athletiktrainer und Admin, die behandeln, und
-- nur als sie selbst (markUebergabeRead). Welche Spalten: Tabellenrechte unten.
create policy injury_notes_update on public.injury_notes for update
  using ( (public.is_athletic_trainer() or public.is_strict_admin())
          and exists ( select 1 from public.injuries i where i.id = injury_notes.injury_id and public.can_treat_player(i.player_id) ) )
  with check ( (public.is_athletic_trainer() or public.is_strict_admin())
               and exists ( select 1 from public.injuries i where i.id = injury_notes.injury_id and public.can_treat_player(i.player_id) )
               and read_by = (select auth.uid()) );

-- Schmerzbericht und Reha-Haken: nur der Athlet fuer sich (savePainReport,
-- checkRehabToday; upsert = anlegen, am selben Tag aendern).
create policy pain_reports_insert on public.pain_reports for insert
  with check ( player_id = (select auth.uid()) );
create policy pain_reports_update on public.pain_reports for update
  using ( player_id = (select auth.uid()) ) with check ( player_id = (select auth.uid()) );

create policy rehab_plan_checks_insert on public.rehab_plan_checks for insert
  with check ( player_id = (select auth.uid()) );
create policy rehab_plan_checks_update on public.rehab_plan_checks for update
  using ( player_id = (select auth.uid()) ) with check ( player_id = (select auth.uid()) );

-- Vorlagen: Bedingungen wie 0078; Standardvorlagen aendert und loescht niemand.
create policy anamnesis_templates_insert on public.anamnesis_templates for insert
  with check ( (owner_id = auth.uid() and not is_standard) or public.is_strict_admin() );
create policy anamnesis_templates_update on public.anamnesis_templates for update
  using ( (owner_id = auth.uid() or public.is_strict_admin()) and not is_standard )
  with check ( (owner_id = auth.uid() and not is_standard) or public.is_strict_admin() );
create policy anamnesis_templates_delete on public.anamnesis_templates for delete
  using ( (owner_id = auth.uid() or public.is_strict_admin()) and not is_standard );

create policy rehab_test_defs_insert on public.rehab_test_defs for insert
  with check ( (owner_id = auth.uid() and not is_standard) or public.is_strict_admin() );
create policy rehab_test_defs_update on public.rehab_test_defs for update
  using ( (owner_id = auth.uid() or public.is_strict_admin()) and not is_standard )
  with check ( (owner_id = auth.uid() and not is_standard) or public.is_strict_admin() );
create policy rehab_test_defs_delete on public.rehab_test_defs for delete
  using ( (owner_id = auth.uid() or public.is_strict_admin()) and not is_standard );

-- ---------- Zweite Schicht: Tabellenrechte von authenticated ----------
revoke delete on table public.injuries, public.injury_phases, public.anamnesis_records,
  public.physio_recommendations, public.pain_reports, public.rehab_plan_checks, public.injury_notes
  from authenticated;
-- Entzieht auch jedes Spaltenrecht UPDATE; danach nur die zwei Spalten.
revoke update on table public.injury_notes from authenticated;
grant update (read_at, read_by) on table public.injury_notes to authenticated;

-- ---------- Kommentare ----------
comment on policy injury_notes_update on public.injury_notes is
  'Notiz als gelesen markieren: nur Athletiktrainer und Admin, die den Athleten '
  'behandeln (can_treat_player), read_by = selbst; Spaltenrecht nur read_at, '
  'read_by (markUebergabeRead, 0166, ath-a3f).';
comment on policy pain_reports_insert on public.pain_reports is
  'Schmerzbericht legt nur der Athlet fuer sich an (savePainReport, 0166, ath-a3f).';
comment on policy pain_reports_update on public.pain_reports is
  'Schmerzbericht aendert nur der Athlet (Upsert am selben Tag, 0166, ath-a3f).';
comment on policy rehab_plan_checks_insert on public.rehab_plan_checks is
  'Reha-Haken setzt nur der Athlet fuer sich (checkRehabToday, 0166, ath-a3f).';
comment on policy rehab_plan_checks_update on public.rehab_plan_checks is
  'Reha-Haken aendert nur der Athlet (Upsert am selben Tag, 0166, ath-a3f).';
comment on policy anamnesis_templates_delete on public.anamnesis_templates is
  'Eigene Vorlage loeschen (samt ausgefuellter Boegen, Kaskade); Standardvorlagen '
  'nie (0166, ath-a3f).';
comment on policy rehab_test_defs_delete on public.rehab_test_defs is
  'Eigenen Test loeschen (samt Ergebnissen, Kaskade); Standardtests nie (0166, ath-a3f).';

-- ---------- Selbstpruefung, sonst Abbruch ----------
do $selbst$
declare
  nachher constant text[] := array[
    'anamnesis_records|anamnesis_records_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (filled_by = ( SELECT auth.uid() AS uid)))',
    'anamnesis_records|anamnesis_records_update|UPDATE|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'anamnesis_templates|anamnesis_templates_delete|DELETE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|',
    'anamnesis_templates|anamnesis_templates_insert|INSERT|PERMISSIVE|{public}||(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'anamnesis_templates|anamnesis_templates_update|UPDATE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'injuries|injuries_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injuries|injuries_update|UPDATE|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'injury_history|injury_history_delete|DELETE|PERMISSIVE|{public}|can_treat_player(player_id)|',
    'injury_history|injury_history_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injury_notes|injury_notes_insert|INSERT|PERMISSIVE|{public}||((author_id = auth.uid()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_coach_player(i.player_id)))))',
    'injury_notes|injury_notes_update|UPDATE|PERMISSIVE|{public}|((is_athletic_trainer() OR is_strict_admin()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id)))))|((is_athletic_trainer() OR is_strict_admin()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id)))) AND (read_by = ( SELECT auth.uid() AS uid)))',
    'injury_phases|injury_phases_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_phases.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injury_todos|injury_todos_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))|',
    'injury_todos|injury_todos_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injury_todos|injury_todos_update|UPDATE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))',
    'pain_reports|pain_reports_insert|INSERT|PERMISSIVE|{public}||(player_id = ( SELECT auth.uid() AS uid))',
    'pain_reports|pain_reports_update|UPDATE|PERMISSIVE|{public}|(player_id = ( SELECT auth.uid() AS uid))|(player_id = ( SELECT auth.uid() AS uid))',
    'physio_recommendations|physio_recos_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'physio_recommendations|physio_recos_update|UPDATE|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'physio_sessions|physio_sessions_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id))))|',
    'physio_sessions|physio_sessions_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'rehab_goals|rehab_goals_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))|',
    'rehab_goals|rehab_goals_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'rehab_goals|rehab_goals_update|UPDATE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_plan_checks|rehab_plan_checks_insert|INSERT|PERMISSIVE|{public}||(player_id = ( SELECT auth.uid() AS uid))',
    'rehab_plan_checks|rehab_plan_checks_update|UPDATE|PERMISSIVE|{public}|(player_id = ( SELECT auth.uid() AS uid))|(player_id = ( SELECT auth.uid() AS uid))',
    'rehab_plan_items|rehab_plan_items_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id))))|',
    'rehab_plan_items|rehab_plan_items_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'rehab_test_defs|rehab_test_defs_delete|DELETE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|',
    'rehab_test_defs|rehab_test_defs_insert|INSERT|PERMISSIVE|{public}||(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'rehab_test_defs|rehab_test_defs_update|UPDATE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'rehab_test_results|rehab_test_results_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id))))|',
    'rehab_test_results|rehab_test_results_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))'
  ];
  tabellen constant text[] := array['anamnesis_records', 'anamnesis_templates', 'injuries', 'injury_history', 'injury_notes',
    'injury_phases', 'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals',
    'rehab_plan_checks', 'rehab_plan_items', 'rehab_test_defs', 'rehab_test_results'];
  akte constant text[] := array['anamnesis_records', 'injuries', 'injury_history', 'injury_notes', 'injury_phases',
    'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals', 'rehab_plan_checks',
    'rehab_plan_items', 'rehab_test_results'];
  ohne_loeschen constant text[] := array['anamnesis_records', 'injuries', 'injury_notes', 'injury_phases', 'pain_reports',
    'physio_recommendations', 'rehab_plan_checks'];
  app_aendern constant text[] := array['anamnesis_records', 'anamnesis_templates', 'injuries', 'injury_todos',
    'pain_reports', 'physio_recommendations', 'rehab_goals', 'rehab_plan_checks'];
  app_loeschen constant text[] := array['anamnesis_templates', 'injury_history', 'injury_todos', 'physio_sessions',
    'rehab_goals', 'rehab_plan_items', 'rehab_test_defs', 'rehab_test_results'];
  ist text[];
  abw text;
  n int;
begin
  -- 1. Schreibregeln der 15 Tabellen genau wie nachher.
  ist := array(
    select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
           || regexp_replace(coalesce(qual, ''), '\s+', ' ', 'g') || '|' || regexp_replace(coalesce(with_check, ''), '\s+', ' ', 'g')
    from pg_policies where schemaname = 'public' and tablename = any (tabellen) and cmd <> 'SELECT');
  if not (ist @> nachher and nachher @> ist) then
    raise exception E'0166 abgebrochen: Schreibregeln der 15 Tabellen nicht wie erwartet. Nichts wurde geaendert.\n  unerwartet: %\n  fehlt: %',
      coalesce((select string_agg(x, ' ; ') from unnest(ist) x where x <> all(nachher)), '-'),
      coalesce((select string_agg(x, ' ; ') from unnest(nachher) x where x <> all(ist)), '-');
  end if;

  -- 2. Jede andere Regel in public (auch die Leseregeln der 15) Zeichen fuer
  -- Zeichen wie vorher.
  select string_agg(format('%s.%s (%s)', x.tabelle, x.regel, x.seite), ', ') into abw
  from (
    (select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'erwartet, fehlt' as seite
       from pg_temp.vor_0166_regeln where not (tabelle = any (tabellen) and cmd <> 'SELECT')
     except
     select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'erwartet, fehlt'
       from pg_policies where schemaname = 'public' and not (tablename = any (tabellen) and cmd <> 'SELECT'))
    union all
    (select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'unerwartet da'
       from pg_policies where schemaname = 'public' and not (tablename = any (tabellen) and cmd <> 'SELECT')
     except
     select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'unerwartet da'
       from pg_temp.vor_0166_regeln where not (tabelle = any (tabellen) and cmd <> 'SELECT'))
  ) x;
  if abw is not null then
    raise exception '0166 abgebrochen: Regeln ausserhalb der Schreibregeln der 15 Tabellen geaendert: %. Nichts wurde geaendert.', abw;
  end if;

  -- 3. Keine `for all` auf den 15 Tabellen; genau 22 Regeln fragen
  -- can_treat_player, alle auf den 13 Akte-Tabellen; Schreibregeln je Befehl
  -- auf den 13: 13 INSERT, 8 UPDATE, 6 DELETE (Zaehlung: Kopf, UEBERSETZT).
  if exists (select 1 from pg_policies where schemaname = 'public' and tablename = any (tabellen) and cmd = 'ALL') then
    raise exception '0166 abgebrochen: Eine for-all-Regel steht noch auf den 15 Tabellen. Nichts wurde geaendert.';
  end if;
  select count(*) into n from pg_policies
  where schemaname = 'public' and position('can_treat_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0;
  if n <> 22 or exists (select 1 from pg_policies where schemaname = 'public' and tablename <> all (akte)
                         and position('can_treat_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0) then
    raise exception '0166 abgebrochen: % statt 22 Regeln fragen can_treat_player, oder eine ausserhalb der Akte. Nichts wurde geaendert.', n;
  end if;
  select string_agg(cmd || '=' || k, ' ' order by cmd) into abw
  from (select cmd, count(*) as k from pg_policies where schemaname = 'public' and tablename = any (akte) and cmd <> 'SELECT' group by cmd) z;
  if abw is distinct from 'DELETE=6 INSERT=13 UPDATE=8' then
    raise exception '0166 abgebrochen: Schreibregeln der Akte je Befehl % statt DELETE=6 INSERT=13 UPDATE=8. Nichts wurde geaendert.', coalesce(abw, '-');
  end if;

  -- 4. Rechte, wirksam gelesen (Mitgliedschaft und PUBLIC eingeschlossen).
  select string_agg(x, ', ') into abw from (
    -- authenticated: kein DELETE, wo niemand loescht
    select c.relname || ' DELETE noch da' as x from pg_class c
    where c.relnamespace = 'public'::regnamespace and c.relname = any (ohne_loeschen)
      and has_table_privilege('authenticated', c.oid, 'DELETE')
    -- injury_notes: kein Tabellenrecht UPDATE, Spaltenrecht nur read_at, read_by
    union all
    select 'injury_notes Tabellenrecht UPDATE noch da' where has_table_privilege('authenticated', 'public.injury_notes', 'UPDATE')
    union all
    select 'injury_notes.' || t.attname || ' UPDATE ' || case when t.attname in ('read_at', 'read_by') then 'fehlt' else 'erlaubt' end
    from pg_attribute t
    where t.attrelid = 'public.injury_notes'::regclass and t.attnum > 0 and not t.attisdropped
      and has_column_privilege('authenticated', t.attrelid, t.attnum, 'UPDATE') <> (t.attname in ('read_at', 'read_by'))
    -- was die App braucht
    union all
    select c.relname || ' ' || p.recht || ' fehlt' from pg_class c cross join unnest(array['SELECT', 'INSERT']) p(recht)
    where c.relnamespace = 'public'::regnamespace and c.relname = any (tabellen)
      and not has_table_privilege('authenticated', c.oid, p.recht)
    union all
    select c.relname || ' UPDATE fehlt' from pg_class c
    where c.relnamespace = 'public'::regnamespace and c.relname = any (app_aendern)
      and not has_table_privilege('authenticated', c.oid, 'UPDATE')
    union all
    select c.relname || ' DELETE fehlt' from pg_class c
    where c.relnamespace = 'public'::regnamespace and c.relname = any (app_loeschen)
      and not has_table_privilege('authenticated', c.oid, 'DELETE')
    -- anon nichts, service_role alles, was Saat und Dienstzugang brauchen
    union all
    select 'anon ' || c.relname || ' ' || p.recht from pg_class c
      cross join unnest(array['SELECT', 'INSERT', 'UPDATE', 'DELETE', 'TRUNCATE', 'REFERENCES', 'TRIGGER']) p(recht)
    where c.relnamespace = 'public'::regnamespace and c.relname = any (tabellen)
      and has_table_privilege('anon', c.oid, p.recht)
    union all
    select 'service_role ' || c.relname || ' ' || p.recht || ' fehlt' from pg_class c
      cross join unnest(array['SELECT', 'INSERT', 'UPDATE', 'DELETE']) p(recht)
    where c.relnamespace = 'public'::regnamespace and c.relname = any (tabellen)
      and not has_table_privilege('service_role', c.oid, p.recht)
  ) y;
  if abw is not null then
    raise exception '0166 abgebrochen: Rechte nicht wie erwartet: %. Nichts wurde geaendert.', abw;
  end if;

  -- 5. Rechtelisten: Geaendert hat sich nur, was 0166 aendern soll
  -- (authenticated: DELETE auf den sieben, UPDATE auf injury_notes weg,
  -- UPDATE auf injury_notes.read_at und read_by dazu).
  drop table if exists pg_temp.nach_0166_rechte;
  create temp table nach_0166_rechte on commit drop as
  select c.relname::text as objekt, '' as teil, a.grantee, a.privilege_type, a.is_grantable
  from pg_class c, aclexplode(coalesce(c.relacl, acldefault(case when c.relkind = 'S' then 's'::"char" else 'r'::"char" end, c.relowner))) a
  where c.relnamespace = 'public'::regnamespace
  union all
  select c.relname::text, t.attname::text, a.grantee, a.privilege_type, a.is_grantable
  from pg_class c join pg_attribute t on t.attrelid = c.oid, aclexplode(nullif(t.attacl, '{}')) a
  where c.relnamespace = 'public'::regnamespace and t.attacl is not null;
  select string_agg(format('%s %s%s %s %s', x.seite, x.objekt, case when x.teil <> '' then '.' || x.teil else '' end,
                           case when x.grantee = 0 then 'PUBLIC' else x.grantee::regrole::text end, x.privilege_type), ', ') into abw
  from (
    (select 'weg' as seite, * from pg_temp.vor_0166_rechte except select 'weg', * from pg_temp.nach_0166_rechte)
    union all
    (select 'dazu', * from pg_temp.nach_0166_rechte except select 'dazu', * from pg_temp.vor_0166_rechte)
  ) x
  where not (x.grantee = 'authenticated'::regrole and (
          (x.seite = 'weg' and x.teil = '' and x.privilege_type = 'DELETE' and x.objekt = any (ohne_loeschen))
       or (x.seite = 'weg' and x.objekt = 'injury_notes' and x.privilege_type = 'UPDATE')
       or (x.seite = 'dazu' and x.objekt = 'injury_notes' and x.teil in ('read_at', 'read_by') and x.privilege_type = 'UPDATE')));
  if abw is not null then
    raise exception '0166 abgebrochen: Rechtelisten anders als erwartet geaendert: %. Nichts wurde geaendert.', abw;
  end if;

  -- 6. Kein Schreibweg an den Regeln vorbei (Grenzen: Kopf): kein nicht
  -- interner Ausloeser auf den 15 Tabellen, keine Funktion in public schreibt
  -- in eine davon; can_treat_player weiter wie 0164.
  select string_agg(tgrelid::regclass::text || '.' || tgname, ', ') into abw from pg_trigger
  where not tgisinternal and tgrelid in (select c.oid from pg_class c
                                          where c.relnamespace = 'public'::regnamespace and c.relname = any (tabellen));
  if abw is not null then
    raise exception '0166 abgebrochen: Ausloeser auf den Akte-Tabellen, die keine Migration kennt: %. Nichts wurde geaendert, Ausgabe an Claude.', abw;
  end if;
  select string_agg(p.oid::regprocedure::text, ', ') into abw from pg_proc p
  where p.pronamespace = 'public'::regnamespace
    and p.prosrc ~* ('(insert\s+into|update|delete\s+from|truncate|merge\s+into)\s+(only\s+)?(public\.)?(' || array_to_string(tabellen, '|') || ')\M');
  if abw is not null then
    raise exception '0166 abgebrochen: Funktionen schreiben in Akte-Tabellen: %. Ob sie ein Weg an den Regeln vorbei sind, klaert HG vorher. Nichts wurde geaendert, Ausgabe an Claude.', abw;
  end if;
  if (select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) from pg_proc
      where oid = to_regprocedure('public.can_treat_player(uuid)')) is distinct from 'd8f8e1fefd9702f64dd6d460f3e89270' then
    raise exception '0166 abgebrochen: can_treat_player nicht mehr wie 0164. Nichts wurde geaendert.';
  end if;

  raise notice '0166: Akte je Befehl wie die App (27 Schreibregeln auf 13 Tabellen, 22 mit can_treat_player; Vorlagen je Befehl, Standard nie aendern/loeschen); authenticated ohne DELETE auf 7 Tabellen, injury_notes nur read_at/read_by; alle anderen Regeln und Rechte unveraendert; Selbstpruefung ohne Abweichung.';
end
$selbst$;

-- (commit entfernt)

select 'ABBRUCH-PROBE NICHT abgebrochen: 0166_akte_nur_was_die_app_anbietet.sql lief durch';
rollback to savepoint abbruch_2;
\set ON_ERROR_STOP 1
select 'ABBRUCH-PROBE zurueck am Sicherungspunkt 2';
\echo '=== 0155_anon_ohne_rechte.sql'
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

-- (begin entfernt)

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

-- (commit entfernt)

\echo '=== Katalog N1'
set local search_path to default;
select 'KAT-N1|' || replace(x, E'\n', ' ~ ') from (
select 'REGEL|' || tablename || '|' || policyname || '|' || permissive || '|' || roles::text || '|' || cmd || '|' || coalesce(qual, '') || '|' || coalesce(with_check, '')
  from pg_policies where schemaname = 'public'
union all
select 'FUNK|' || p.oid::regprocedure::text || '|' || md5(regexp_replace(btrim(p.prosrc), '\s+', ' ', 'g')) || '|' ||
       concat_ws(' | ', p.proowner::regrole::text, p.prosecdef::text, p.provolatile::text, p.proconfig::text, p.proacl::text)
  from pg_proc p where p.pronamespace = 'public'::regnamespace
union all
select 'TAB|' || c.oid::regclass::text || '|' || coalesce(c.relacl::text, '') || '|rls=' || c.relrowsecurity::text
  from pg_class c where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'v', 'm', 'S', 'p')
union all
select 'SPALTE|' || a.attrelid::regclass::text || '.' || a.attname || '|' || a.attacl::text
  from pg_attribute a join pg_class c on c.oid = a.attrelid
 where c.relnamespace = 'public'::regnamespace and a.attacl is not null and a.attacl <> '{}'
union all
select 'KOMM|' || c.relname || '.' || p.polname || '|' || d.description
  from pg_description d join pg_policy p on p.oid = d.objoid join pg_class c on c.oid = p.polrelid
 where d.classoid = 'pg_policy'::regclass and c.relnamespace = 'public'::regnamespace
) k(x) order by 1;
\echo '=== 0166_rueckweg.sql'
-- Rueckweg zu 0166: Akte-Schreibregeln und Tabellenrechte wieder wie nach 0164.
--   - die `for all`-Regeln aus 0078 und 0080 (injuries_write, injury_phases_write,
--     physio_sessions_write, injury_history_write, anamnesis_records_write,
--     rehab_test_results_write, rehab_plan_items_write, rehab_plan_checks_write,
--     physio_recos_write, injury_todos_write, rehab_goals_write,
--     anamnesis_templates_write, rehab_test_defs_write), Wortlaut wie dort;
--   - injury_notes_update, pain_reports_insert, pain_reports_update wie 0078;
--   - authenticated bekommt DELETE auf injuries, injury_phases,
--     anamnesis_records, physio_recommendations, pain_reports,
--     rehab_plan_checks, injury_notes und UPDATE auf injury_notes zurueck; das
--     Spaltenrecht UPDATE (read_at, read_by) wird entzogen;
--   - die Kommentare von 0166 gehen mit ihren Regeln.
-- injury_notes_insert und alle Leseregeln fasst er nicht an.
--
-- ER OEFFNET ath-a3f UND ath-d1v WIEDER: Wer behandelt (Physio,
-- Athletiktrainer, Admin der Mannschaft), loescht danach ueber die
-- Schnittstelle wieder Verletzungen, Phasen, Anamnesen, Empfehlungen, aendert
-- Phasen, Behandlungen, Testergebnisse, Reha-Plan und jede Spalte einer Notiz,
-- schreibt Schmerzberichte und Reha-Haken fuer den Athleten; ein Admin loescht
-- wieder Standardvorlagen samt allen Boegen und Ergebnissen daran (die App
-- bietet nichts davon an). Ein Admin, Physio oder Athletiktrainer, der Subjekt
-- einer Akte ist und sich selbst behandeln kann, liest seine eigene Akte wieder.
-- Keine Daten gehen verloren.
--
-- SETZT VORAUS: den Stand nach 0166 (oder schon den vor 0166: zweiter Lauf),
-- je Tabelle. Sonst bricht die Datei ohne Aenderung ab. Haengt weder von
-- can_treat_player noch von 0155 ab: Er laeuft vor und nach den Rueckwegen 0164,
-- 0165 und 0155. Nach dem Rueckweg 0166 ist 0166 erneut einspielbar, solange
-- 0164 und 0155 stehen; ein erneutes 0164 oder 0154 laeuft nach ihm wieder.
-- Code: keiner noetig (die App braucht nichts, was 0166 genommen hat).
-- Darf zweimal laufen. 0155 muss danach nicht noch einmal laufen (gibt anon und
-- PUBLIC nichts).
-- (begin entfernt)
set local lock_timeout = '5s';
-- Der Vergleich mit den Listen liest Regeltexte, wie pg_policies sie zeigt;
-- die Namen darin haengen am search_path der Sitzung (Funktionen aus public
-- ohne Schema). Darum fest, wie 0154 (0153, critical r1 F5). Gefunden in der
-- Kette „0155 und 0166 in einer Transaktion“: 0155 setzt den search_path
-- lokal um, und 0166 brach ab (ath-a3f, storage 1).
set local search_path = public;

do $pruef$
declare
  vorher constant text[] := array[
    'anamnesis_records|anamnesis_records_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'anamnesis_templates|anamnesis_templates_write|ALL|PERMISSIVE|{public}|((owner_id = auth.uid()) OR is_strict_admin())|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'injuries|injuries_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'injury_history|injury_history_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'injury_notes|injury_notes_insert|INSERT|PERMISSIVE|{public}||((author_id = auth.uid()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_coach_player(i.player_id)))))',
    'injury_notes|injury_notes_update|UPDATE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id))))',
    'injury_phases|injury_phases_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_phases.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_phases.injury_id) AND can_treat_player(i.player_id))))',
    'injury_todos|injury_todos_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))',
    'pain_reports|pain_reports_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_treat_player(player_id))',
    'pain_reports|pain_reports_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_treat_player(player_id))|((player_id = auth.uid()) OR can_treat_player(player_id))',
    'physio_recommendations|physio_recos_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'physio_sessions|physio_sessions_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_goals|rehab_goals_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_plan_checks|rehab_plan_checks_write|ALL|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_treat_player(player_id))|((player_id = auth.uid()) OR can_treat_player(player_id))',
    'rehab_plan_items|rehab_plan_items_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_test_defs|rehab_test_defs_write|ALL|PERMISSIVE|{public}|((owner_id = auth.uid()) OR is_strict_admin())|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'rehab_test_results|rehab_test_results_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id))))'
  ];
  nachher constant text[] := array[
    'anamnesis_records|anamnesis_records_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (filled_by = ( SELECT auth.uid() AS uid)))',
    'anamnesis_records|anamnesis_records_update|UPDATE|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'anamnesis_templates|anamnesis_templates_delete|DELETE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|',
    'anamnesis_templates|anamnesis_templates_insert|INSERT|PERMISSIVE|{public}||(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'anamnesis_templates|anamnesis_templates_update|UPDATE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'injuries|injuries_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injuries|injuries_update|UPDATE|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'injury_history|injury_history_delete|DELETE|PERMISSIVE|{public}|can_treat_player(player_id)|',
    'injury_history|injury_history_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injury_notes|injury_notes_insert|INSERT|PERMISSIVE|{public}||((author_id = auth.uid()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_coach_player(i.player_id)))))',
    'injury_notes|injury_notes_update|UPDATE|PERMISSIVE|{public}|((is_athletic_trainer() OR is_strict_admin()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id)))))|((is_athletic_trainer() OR is_strict_admin()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id)))) AND (read_by = ( SELECT auth.uid() AS uid)))',
    'injury_phases|injury_phases_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_phases.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injury_todos|injury_todos_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))|',
    'injury_todos|injury_todos_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injury_todos|injury_todos_update|UPDATE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))',
    'pain_reports|pain_reports_insert|INSERT|PERMISSIVE|{public}||(player_id = ( SELECT auth.uid() AS uid))',
    'pain_reports|pain_reports_update|UPDATE|PERMISSIVE|{public}|(player_id = ( SELECT auth.uid() AS uid))|(player_id = ( SELECT auth.uid() AS uid))',
    'physio_recommendations|physio_recos_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'physio_recommendations|physio_recos_update|UPDATE|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'physio_sessions|physio_sessions_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id))))|',
    'physio_sessions|physio_sessions_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'rehab_goals|rehab_goals_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))|',
    'rehab_goals|rehab_goals_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'rehab_goals|rehab_goals_update|UPDATE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_plan_checks|rehab_plan_checks_insert|INSERT|PERMISSIVE|{public}||(player_id = ( SELECT auth.uid() AS uid))',
    'rehab_plan_checks|rehab_plan_checks_update|UPDATE|PERMISSIVE|{public}|(player_id = ( SELECT auth.uid() AS uid))|(player_id = ( SELECT auth.uid() AS uid))',
    'rehab_plan_items|rehab_plan_items_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id))))|',
    'rehab_plan_items|rehab_plan_items_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'rehab_test_defs|rehab_test_defs_delete|DELETE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|',
    'rehab_test_defs|rehab_test_defs_insert|INSERT|PERMISSIVE|{public}||(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'rehab_test_defs|rehab_test_defs_update|UPDATE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'rehab_test_results|rehab_test_results_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id))))|',
    'rehab_test_results|rehab_test_results_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))'
  ];
  tabellen constant text[] := array['anamnesis_records', 'anamnesis_templates', 'injuries', 'injury_history', 'injury_notes',
    'injury_phases', 'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals',
    'rehab_plan_checks', 'rehab_plan_items', 'rehab_test_defs', 'rehab_test_results'];
  tab text;
  ist text[];
  sv text[];
  sn text[];
  meldung text := '';
begin
  foreach tab in array tabellen loop
    ist := array(
      select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
             || regexp_replace(coalesce(qual, ''), '\s+', ' ', 'g') || '|' || regexp_replace(coalesce(with_check, ''), '\s+', ' ', 'g')
      from pg_policies where schemaname = 'public' and tablename = tab and cmd <> 'SELECT');
    sv := array(select x from unnest(vorher) x where split_part(x, '|', 1) = tab);
    sn := array(select x from unnest(nachher) x where split_part(x, '|', 1) = tab);
    if not ((ist @> sn and sn @> ist) or (ist @> sv and sv @> ist)) then
      meldung := meldung || format(E'\n  %s: unerwartet %s',
        tab, coalesce((select string_agg(split_part(x, '|', 2) || ' (' || split_part(x, '|', 3) || ')', ', ')
                       from unnest(ist) x where x <> all(sv) and x <> all(sn)), '-')
             || coalesce('; fehlt gegenueber nach 0166 ' || (select string_agg(split_part(x, '|', 2), ', ') from unnest(sn) x where x <> all(ist)), ''));
    end if;
  end loop;
  if meldung <> '' then
    raise exception '0166-Rueckweg abgebrochen: Die Schreibregeln entsprechen weder dem Stand nach noch dem vor 0166. Nichts wurde geaendert, Ausgabe an Claude.%', meldung;
  end if;

  drop table if exists pg_temp.vor_r0166_regeln;
  create temp table vor_r0166_regeln on commit drop as
  select tablename::text as tabelle, policyname::text as regel, permissive, roles::text as rollen, cmd,
         coalesce(qual, '') as qual, coalesce(with_check, '') as with_check
  from pg_policies where schemaname = 'public';
  drop table if exists pg_temp.vor_r0166_rechte;
  create temp table vor_r0166_rechte on commit drop as
  select c.relname::text as objekt, '' as teil, a.grantee, a.privilege_type, a.is_grantable
  from pg_class c, aclexplode(coalesce(c.relacl, acldefault(case when c.relkind = 'S' then 's'::"char" else 'r'::"char" end, c.relowner))) a
  where c.relnamespace = 'public'::regnamespace
  union all
  select c.relname::text, t.attname::text, a.grantee, a.privilege_type, a.is_grantable
  from pg_class c join pg_attribute t on t.attrelid = c.oid, aclexplode(nullif(t.attacl, '{}')) a
  where c.relnamespace = 'public'::regnamespace and t.attacl is not null;
end
$pruef$;

-- ---------- Regeln von 0166 weg ----------
drop policy if exists injuries_insert on public.injuries;
drop policy if exists injuries_update on public.injuries;
drop policy if exists injury_phases_insert on public.injury_phases;
drop policy if exists physio_sessions_insert on public.physio_sessions;
drop policy if exists physio_sessions_delete on public.physio_sessions;
drop policy if exists injury_history_insert on public.injury_history;
drop policy if exists injury_history_delete on public.injury_history;
drop policy if exists anamnesis_records_insert on public.anamnesis_records;
drop policy if exists anamnesis_records_update on public.anamnesis_records;
drop policy if exists rehab_test_results_insert on public.rehab_test_results;
drop policy if exists rehab_test_results_delete on public.rehab_test_results;
drop policy if exists rehab_plan_items_insert on public.rehab_plan_items;
drop policy if exists rehab_plan_items_delete on public.rehab_plan_items;
drop policy if exists physio_recos_insert on public.physio_recommendations;
drop policy if exists physio_recos_update on public.physio_recommendations;
drop policy if exists injury_todos_insert on public.injury_todos;
drop policy if exists injury_todos_update on public.injury_todos;
drop policy if exists injury_todos_delete on public.injury_todos;
drop policy if exists rehab_goals_insert on public.rehab_goals;
drop policy if exists rehab_goals_update on public.rehab_goals;
drop policy if exists rehab_goals_delete on public.rehab_goals;
drop policy if exists rehab_plan_checks_insert on public.rehab_plan_checks;
drop policy if exists rehab_plan_checks_update on public.rehab_plan_checks;
drop policy if exists anamnesis_templates_insert on public.anamnesis_templates;
drop policy if exists anamnesis_templates_update on public.anamnesis_templates;
drop policy if exists anamnesis_templates_delete on public.anamnesis_templates;
drop policy if exists rehab_test_defs_insert on public.rehab_test_defs;
drop policy if exists rehab_test_defs_update on public.rehab_test_defs;
drop policy if exists rehab_test_defs_delete on public.rehab_test_defs;
drop policy if exists injury_notes_update on public.injury_notes;
drop policy if exists pain_reports_insert on public.pain_reports;
drop policy if exists pain_reports_update on public.pain_reports;
-- zweiter Lauf: die alten Namen
drop policy if exists injuries_write on public.injuries;
drop policy if exists injury_phases_write on public.injury_phases;
drop policy if exists physio_sessions_write on public.physio_sessions;
drop policy if exists injury_history_write on public.injury_history;
drop policy if exists anamnesis_records_write on public.anamnesis_records;
drop policy if exists rehab_test_results_write on public.rehab_test_results;
drop policy if exists rehab_plan_items_write on public.rehab_plan_items;
drop policy if exists rehab_plan_checks_write on public.rehab_plan_checks;
drop policy if exists physio_recos_write on public.physio_recommendations;
drop policy if exists injury_todos_write on public.injury_todos;
drop policy if exists rehab_goals_write on public.rehab_goals;
drop policy if exists anamnesis_templates_write on public.anamnesis_templates;
drop policy if exists rehab_test_defs_write on public.rehab_test_defs;

-- ---------- Regeln wie 0078 und 0080, Wortlaut von dort ----------
create policy injuries_write on public.injuries
  for all using ( public.can_treat_player(player_id) )
  with check ( public.can_treat_player(player_id) );
create policy physio_sessions_write on public.physio_sessions
  for all using (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  ) with check (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  );
create policy injury_notes_update on public.injury_notes
  for update using (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  ) with check (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  );
create policy injury_phases_write on public.injury_phases
  for all using (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  ) with check (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  );
create policy pain_reports_insert on public.pain_reports
  for insert with check ( player_id = auth.uid() or public.can_treat_player(player_id) );
create policy pain_reports_update on public.pain_reports
  for update using ( player_id = auth.uid() or public.can_treat_player(player_id) )
  with check ( player_id = auth.uid() or public.can_treat_player(player_id) );
create policy anamnesis_templates_write on public.anamnesis_templates
  for all using ( owner_id = auth.uid() or public.is_strict_admin() )
  with check ( (owner_id = auth.uid() and not is_standard) or public.is_strict_admin() );
create policy anamnesis_records_write on public.anamnesis_records
  for all using ( public.can_treat_player(player_id) )
  with check ( public.can_treat_player(player_id) );
create policy injury_history_write on public.injury_history
  for all using ( public.can_treat_player(player_id) )
  with check ( public.can_treat_player(player_id) );
create policy rehab_test_defs_write on public.rehab_test_defs
  for all using ( owner_id = auth.uid() or public.is_strict_admin() )
  with check ( (owner_id = auth.uid() and not is_standard) or public.is_strict_admin() );
create policy rehab_test_results_write on public.rehab_test_results
  for all using (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  ) with check (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  );
create policy rehab_plan_items_write on public.rehab_plan_items
  for all using (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  ) with check (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  );
create policy rehab_plan_checks_write on public.rehab_plan_checks
  for all using ( player_id = auth.uid() or public.can_treat_player(player_id) )
  with check ( player_id = auth.uid() or public.can_treat_player(player_id) );
create policy physio_recos_write on public.physio_recommendations
  for all using ( public.can_treat_player(player_id) )
  with check ( public.can_treat_player(player_id) );
create policy injury_todos_write on public.injury_todos
  for all using (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  ) with check (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  );
create policy rehab_goals_write on public.rehab_goals
  for all using (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  ) with check (
    exists ( select 1 from public.injuries i
             where i.id = injury_id and public.can_treat_player(i.player_id) )
  );

-- ---------- Tabellenrechte von authenticated wie vor 0166 ----------
-- Erst das Spaltenrecht weg, dann das Tabellenrecht zurueck (ein Spaltenrecht
-- neben dem Tabellenrecht stoerte nicht, stuende aber als Rest in der Liste).
revoke update (read_at, read_by) on table public.injury_notes from authenticated;
grant update on table public.injury_notes to authenticated;
grant delete on table public.injuries, public.injury_phases, public.anamnesis_records,
  public.physio_recommendations, public.pain_reports, public.rehab_plan_checks, public.injury_notes
  to authenticated;

do $selbst$
declare
  vorher constant text[] := array[
    'anamnesis_records|anamnesis_records_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'anamnesis_templates|anamnesis_templates_write|ALL|PERMISSIVE|{public}|((owner_id = auth.uid()) OR is_strict_admin())|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'injuries|injuries_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'injury_history|injury_history_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'injury_notes|injury_notes_insert|INSERT|PERMISSIVE|{public}||((author_id = auth.uid()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_coach_player(i.player_id)))))',
    'injury_notes|injury_notes_update|UPDATE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id))))',
    'injury_phases|injury_phases_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_phases.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_phases.injury_id) AND can_treat_player(i.player_id))))',
    'injury_todos|injury_todos_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))',
    'pain_reports|pain_reports_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_treat_player(player_id))',
    'pain_reports|pain_reports_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_treat_player(player_id))|((player_id = auth.uid()) OR can_treat_player(player_id))',
    'physio_recommendations|physio_recos_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'physio_sessions|physio_sessions_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_goals|rehab_goals_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_plan_checks|rehab_plan_checks_write|ALL|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_treat_player(player_id))|((player_id = auth.uid()) OR can_treat_player(player_id))',
    'rehab_plan_items|rehab_plan_items_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_test_defs|rehab_test_defs_write|ALL|PERMISSIVE|{public}|((owner_id = auth.uid()) OR is_strict_admin())|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'rehab_test_results|rehab_test_results_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id))))'
  ];
  tabellen constant text[] := array['anamnesis_records', 'anamnesis_templates', 'injuries', 'injury_history', 'injury_notes',
    'injury_phases', 'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals',
    'rehab_plan_checks', 'rehab_plan_items', 'rehab_test_defs', 'rehab_test_results'];
  ohne_loeschen constant text[] := array['anamnesis_records', 'injuries', 'injury_notes', 'injury_phases', 'pain_reports',
    'physio_recommendations', 'rehab_plan_checks'];
  ist text[];
  abw text;
begin
  ist := array(
    select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
           || regexp_replace(coalesce(qual, ''), '\s+', ' ', 'g') || '|' || regexp_replace(coalesce(with_check, ''), '\s+', ' ', 'g')
    from pg_policies where schemaname = 'public' and tablename = any (tabellen) and cmd <> 'SELECT');
  if not (ist @> vorher and vorher @> ist) then
    raise exception E'0166-Rueckweg abgebrochen: Schreibregeln nicht wie vor 0166. Nichts wurde geaendert.\n  unerwartet: %\n  fehlt: %',
      coalesce((select string_agg(x, ' ; ') from unnest(ist) x where x <> all(vorher)), '-'),
      coalesce((select string_agg(x, ' ; ') from unnest(vorher) x where x <> all(ist)), '-');
  end if;

  select string_agg(format('%s.%s', x.tabelle, x.regel), ', ') into abw
  from (
    (select tabelle, regel, permissive, rollen, cmd, qual, with_check
       from pg_temp.vor_r0166_regeln where not (tabelle = any (tabellen) and cmd <> 'SELECT')
     except
     select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, '')
       from pg_policies where schemaname = 'public' and not (tablename = any (tabellen) and cmd <> 'SELECT'))
    union all
    (select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, '')
       from pg_policies where schemaname = 'public' and not (tablename = any (tabellen) and cmd <> 'SELECT')
     except
     select tabelle, regel, permissive, rollen, cmd, qual, with_check
       from pg_temp.vor_r0166_regeln where not (tabelle = any (tabellen) and cmd <> 'SELECT'))
  ) x;
  if abw is not null then
    raise exception '0166-Rueckweg abgebrochen: andere Regeln geaendert: %. Nichts wurde geaendert.', abw;
  end if;

  select string_agg(x, ', ') into abw from (
    select c.relname || ' ' || p.recht || ' fehlt' as x from pg_class c
      cross join unnest(array['SELECT', 'INSERT', 'UPDATE', 'DELETE']) p(recht)
    where c.relnamespace = 'public'::regnamespace and c.relname = any (tabellen)
      and not has_table_privilege('authenticated', c.oid, p.recht)
    union all
    select 'injury_notes.' || t.attname || ' Spaltenrecht bleibt' from pg_attribute t
    where t.attrelid = 'public.injury_notes'::regclass and t.attnum > 0 and not t.attisdropped
      and exists (select 1 from aclexplode(nullif(t.attacl, '{}')) a where a.grantee = 'authenticated'::regrole)
  ) y;
  if abw is not null then
    raise exception '0166-Rueckweg abgebrochen: Rechte nicht wie vor 0166: %. Nichts wurde geaendert.', abw;
  end if;

  -- Rechtelisten: nur die Eintraege von authenticated, die 0166 genommen bzw. gegeben hat.
  select string_agg(format('%s %s%s %s %s', x.seite, x.objekt, case when x.teil <> '' then '.' || x.teil else '' end,
                           case when x.grantee = 0 then 'PUBLIC' else x.grantee::regrole::text end, x.privilege_type), ', ') into abw
  from (
    (select 'weg' as seite, * from pg_temp.vor_r0166_rechte
     except
     select 'weg', c.relname::text, '', a.grantee, a.privilege_type, a.is_grantable
     from pg_class c, aclexplode(coalesce(c.relacl, acldefault(case when c.relkind = 'S' then 's'::"char" else 'r'::"char" end, c.relowner))) a
     where c.relnamespace = 'public'::regnamespace
     except
     select 'weg', c.relname::text, t.attname::text, a.grantee, a.privilege_type, a.is_grantable
     from pg_class c join pg_attribute t on t.attrelid = c.oid, aclexplode(nullif(t.attacl, '{}')) a
     where c.relnamespace = 'public'::regnamespace and t.attacl is not null)
    union all
    ((select 'dazu' as seite, c.relname::text as objekt, '' as teil, a.grantee, a.privilege_type, a.is_grantable
      from pg_class c, aclexplode(coalesce(c.relacl, acldefault(case when c.relkind = 'S' then 's'::"char" else 'r'::"char" end, c.relowner))) a
      where c.relnamespace = 'public'::regnamespace
      union all
      select 'dazu', c.relname::text, t.attname::text, a.grantee, a.privilege_type, a.is_grantable
      from pg_class c join pg_attribute t on t.attrelid = c.oid, aclexplode(nullif(t.attacl, '{}')) a
      where c.relnamespace = 'public'::regnamespace and t.attacl is not null)
     except
     select 'dazu', * from pg_temp.vor_r0166_rechte)
  ) x
  where not (x.grantee = 'authenticated'::regrole and (
          (x.seite = 'dazu' and x.teil = '' and x.privilege_type = 'DELETE' and x.objekt = any (ohne_loeschen))
       or (x.seite = 'dazu' and x.teil = '' and x.objekt = 'injury_notes' and x.privilege_type = 'UPDATE')
       or (x.seite = 'weg' and x.objekt = 'injury_notes' and x.teil in ('read_at', 'read_by') and x.privilege_type = 'UPDATE')));
  if abw is not null then
    raise exception '0166-Rueckweg abgebrochen: Rechtelisten anders als erwartet geaendert: %. Nichts wurde geaendert.', abw;
  end if;

  raise notice '0166-Rueckweg: Akte-Schreibregeln und Rechte wie nach 0164 (for all aus 0078/0080; DELETE und UPDATE fuer authenticated zurueck); alle anderen Regeln und Rechte unveraendert.';
end
$selbst$;

-- (commit entfernt)

\echo '=== 0155_rueckweg.sql'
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
-- (begin entfernt)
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

-- (commit entfernt)

\echo '=== Katalog RR'
set local search_path to default;
select 'KAT-RR|' || replace(x, E'\n', ' ~ ') from (
select 'REGEL|' || tablename || '|' || policyname || '|' || permissive || '|' || roles::text || '|' || cmd || '|' || coalesce(qual, '') || '|' || coalesce(with_check, '')
  from pg_policies where schemaname = 'public'
union all
select 'FUNK|' || p.oid::regprocedure::text || '|' || md5(regexp_replace(btrim(p.prosrc), '\s+', ' ', 'g')) || '|' ||
       concat_ws(' | ', p.proowner::regrole::text, p.prosecdef::text, p.provolatile::text, p.proconfig::text, p.proacl::text)
  from pg_proc p where p.pronamespace = 'public'::regnamespace
union all
select 'TAB|' || c.oid::regclass::text || '|' || coalesce(c.relacl::text, '') || '|rls=' || c.relrowsecurity::text
  from pg_class c where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'v', 'm', 'S', 'p')
union all
select 'SPALTE|' || a.attrelid::regclass::text || '.' || a.attname || '|' || a.attacl::text
  from pg_attribute a join pg_class c on c.oid = a.attrelid
 where c.relnamespace = 'public'::regnamespace and a.attacl is not null and a.attacl <> '{}'
union all
select 'KOMM|' || c.relname || '.' || p.polname || '|' || d.description
  from pg_description d join pg_policy p on p.oid = d.objoid join pg_class c on c.oid = p.polrelid
 where d.classoid = 'pg_policy'::regclass and c.relnamespace = 'public'::regnamespace
) k(x) order by 1;
\echo '=== 0155_anon_ohne_rechte.sql'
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

-- (begin entfernt)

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

-- (commit entfernt)

\echo '=== 0166_akte_nur_was_die_app_anbietet.sql'
-- ============================================================
-- 0166: Die Akte laesst ueber die Schnittstelle nur zu, was die App anbietet
--       (ath-a3f, mit ath-d1v)
-- ============================================================
-- WAS FALSCH WAR (nach 0164). Elf der dreizehn Akte-Tabellen hatten eine
-- Schreibregel `for all` mit can_treat_player (0078, 0080): Wer behandelt
-- (Physio, Athletiktrainer, Admin der Mannschaft), konnte damit ueber die
-- Schnittstelle JEDEN Befehl, auch die, die die App nie anbietet: eine
-- Verletzung, eine Phase, eine Anamnese, eine Empfehlung loeschen (ath-d1v),
-- Phasen, Behandlungen, Testergebnisse und Reha-Plan aendern. Auf
-- pain_reports und rehab_plan_checks schrieben Behandelnde Schmerzbericht und
-- Reha-Haken fuer den Athleten; die App laesst das nur den Athleten selbst.
-- injury_notes_update liess Physio, Athletiktrainer und Admin jede Spalte einer
-- Notiz aendern (auch den Text); die App setzt nur „gelesen“, und nur als
-- Athletiktrainer oder Admin. Dazu (P3): Ein Admin konnte die
-- Standard-Anamnesebogen und Standardtests loeschen, und mit ihnen ueber die
-- Kaskade jeden ausgefuellten Bogen und jedes Ergebnis daran.
-- HG 28.12.2026: „Beides sperren (Recommended)“; Gate A „Freigeben“; eigene
-- Akte (P2) „Ja, wie vorgesehen“; Standardvorlagen (P3) „Ja, gleich
-- mitnehmen“.
--
-- DER MASSSTAB – die Schreiber der App, woertlich. Einziger Schreiber dieser
-- Tabellen mit dem Nutzerzugang ist src/app/akte/actions.ts (gesucht: jedes
-- `.from("<Tabelle>")` in src, Schreibbefehle in src/lib, Funktionen und
-- Ausloeser der Datenbank; die Selbstpruefung 5 sucht die letzten beiden noch
-- einmal):
--
--   src/app/akte/actions.ts:15-18, vor jedem Schreiben der Behandelnden
--     (createInjury, updateInjury, updateVbgInjury, setInjuryPhase,
--     addPhysioSession, deletePhysioSession, addInjuryHistory,
--     deleteInjuryHistory, saveAnamnesis, Vorlagen und Tests, addTestResult,
--     deleteTestResult, addRehabPlanItem, deleteRehabPlanItem,
--     addRecommendation, setRecommendationActive, To-dos, Ziele):
--       function canTreatRole(p: Profile): boolean {
--         return p.role === "physio" || p.role === "athletic_trainer" || p.role === "admin";
--       }
--   Die Befehle je Tabelle (Aufrufe in actions.ts):
--     injuries                insert 117-134 · update 178, 224, 252 · kein delete
--     injury_phases           insert 139, 257 · kein update, kein delete
--     physio_sessions         insert 293-305 · delete 327 · kein update
--     injury_history          insert 407-421 · delete 440 · kein update
--     anamnesis_records       select 464, dann update 481-484 oder insert 485 · kein delete
--     rehab_test_results      insert 605-618 · delete 636 · kein update
--     rehab_plan_items        insert 662 · delete 687 · kein update
--     physio_recommendations  insert 703 · update 723-726 · kein delete
--     injury_todos            insert 749 · update 769-772 · delete 788
--     rehab_goals             insert 811 · update 832-835 · delete 851
--   Jedes Anlegen setzt den Eintragenden selbst (created_by: me.id in 131,
--   143, 260, 302, 418, 615, 669, 707, 754, 817; filled_by: me.id in 477).
--
--   src/app/akte/actions.ts:375-381 (markUebergabeRead), einziger Aendernde
--   von injury_notes:
--       if (me.role !== "athletic_trainer" && me.role !== "admin")
--         return { ok: false, message: "Keine Berechtigung." };
--       ...
--         .from("injury_notes")
--         .update({ read_at: new Date().toISOString(), read_by: me.id })
--   Angelegt wird eine Notiz in 352-361 (addInjuryNote, staffRole, auch der
--   Trainer); geloescht nie.
--
--   src/app/akte/actions.ts:867-869 und 885-895 (savePainReport), 903-904 und
--   921-929 (checkRehabToday), einzige Schreiber von pain_reports und
--   rehab_plan_checks:
--       if (me.role !== "player")
--         return { ok: false, message: "Nur Athleten." };
--       ...
--       supabase.from("pain_reports").upsert({ player_id: me.id, … },
--         { onConflict: "player_id,injury_id,report_date" })
--       supabase.from("rehab_plan_checks").upsert({ …, player_id: me.id, … },
--         { onConflict: "injury_id,player_id,check_date" })
--
--   Vorlagen: deleteAnamnesisTemplate (527-545) und deleteTestDef (576-588)
--   bietet die Oberflaeche nur fuer eigene Vorlagen an
--   (src/components/akte/AnamnesisTemplateBuilder.tsx:45 `own = templates
--   .filter((t) => t.owner_id === meId)`, Loeschen 126-139 nur in `own`;
--   Standard 71-97 „schreibgeschuetzt“, nur „Duplizieren & anpassen“;
--   src/components/akte/TestDefsManager.tsx:41, 214-216 `deletable` nur in
--   `own`, 226-228 Standard `deletable={false}`). Standardvorlagen haben
--   owner_id null (0078:176, 237). Geaendert wird eine Vorlage nur in
--   updateAnamnesisTemplate (510-525), aus dem Editor der eigenen Vorlage.
--
-- UEBERSETZT (je Tabelle und Befehl; „behandelt“ = can_treat_player aus 0164,
-- bei den Kind-Tabellen ueber die Verletzung, Bedingung Zeichen fuer Zeichen
-- wie in der `for all`-Regel davor; „selbst“ = created_by, bei
-- anamnesis_records filled_by, = (select auth.uid())):
--     Tabelle                 anlegen              aendern              loeschen
--     injuries                behandelt + selbst   behandelt            niemand
--     injury_phases           behandelt + selbst   niemand              niemand
--     physio_sessions         behandelt + selbst   niemand              behandelt
--     injury_history          behandelt + selbst   niemand              behandelt
--     anamnesis_records       behandelt + selbst   behandelt            niemand
--     rehab_test_results      behandelt + selbst   niemand              behandelt
--     rehab_plan_items        behandelt + selbst   niemand              behandelt
--     physio_recommendations  behandelt + selbst   behandelt            niemand
--     injury_todos            behandelt + selbst   behandelt            behandelt
--     rehab_goals             behandelt + selbst   behandelt            behandelt
--     injury_notes            wie bisher (0078)    AT/Admin, behandelt, niemand
--                                                  read_by = selbst,
--                                                  nur read_at, read_by
--     pain_reports            player_id = selbst   player_id = selbst   niemand
--     rehab_plan_checks       player_id = selbst   player_id = selbst   niemand
--   „niemand“ heisst: keine Regel fuer diesen Befehl. Lesen laeuft nur noch
--   ueber die Leseregeln (sie bleiben unveraendert). injury_notes_insert,
--   pain_reports_insert, pain_reports_update und injury_notes_update behalten
--   ihre Namen (0161, 0165 und Schritt 1 nennen injury_notes_insert).
--   Vorlagen (anamnesis_templates, rehab_test_defs): `for all` wird je Befehl
--   geteilt, die Bedingungen von heute bleiben, nur Aendern und Loeschen
--   verlangen dazu `not is_standard`. Das Aendern gehoert dazu: Sonst setzte
--   ein Admin is_standard auf false und loeschte danach (zwei Schritte).
--
-- ZWEITE SCHICHT, Tabellenrechte von authenticated:
--   - DELETE entzogen auf den sieben Tabellen ohne Loeschweg (injuries,
--     injury_phases, anamnesis_records, physio_recommendations, pain_reports,
--     rehab_plan_checks, injury_notes). Legt ein erneuter Teil von 0078 oder
--     0080 eine `for all`-Regel wieder an, loescht trotzdem niemand.
--   - injury_notes: Tabellenrecht UPDATE entzogen (das nimmt auch jedes
--     Spaltenrecht UPDATE mit), dann nur UPDATE (read_at, read_by). Den Text,
--     den Autor, die Art und die Verletzung einer Notiz aendert damit kein
--     Konto, auch nicht mit einer Regel, die die Zeile durchlaesst.
--   Nie `grant all` (gaebe TRUNCATE, ath-88g). service_role behaelt alles
--   (Saat, Dienstzugang der App). Kaskaden loeschen weiter: Sie laufen als
--   Eigentuemer der Tabelle, ohne Rechte- und Zeilenpruefung (Loeschen eines
--   Athleten samt Akte; Loeschen einer eigenen Vorlage samt ausgefuellter
--   Boegen bzw. Ergebnisse, wovor die App warnt: AnamnesisTemplateBuilder.tsx:131).
--
-- WER WAS DARF, ab 0166 (ueber die Schnittstelle):
--   Physio, Athletiktrainer, Admin, die den Athleten behandeln: was die Tabelle
--     oben sagt; Notiz „gelesen“ nur Athletiktrainer und Admin.
--   Trainer: legt weiter Akte-Notizen an (injury_notes_insert, can_coach_player),
--     sonst nichts (wie nach 0164).
--   Athlet: Schmerzbericht und Reha-Haken nur fuer sich (player_id), anlegen und
--     aendern; loeschen nicht.
--   Niemand: eine Verletzung, Phase, Anamnese, Empfehlung, einen Schmerzbericht,
--     einen Reha-Haken oder eine Notiz loeschen; eine Phase, Behandlung,
--     Vorgeschichte, ein Testergebnis oder eine Reha-Uebung aendern; eine
--     Standardvorlage aendern oder loeschen.
--   FOLGE, die HG kennt (Plan): Eine versehentlich angelegte Verletzung kann
--   auch ein Admin nicht loeschen, nur abschliessen. Die App bietet das schon
--   heute nicht an.
--
-- LESEN. Ein permissiver Wegfall fuegt keiner Lesemenge etwas hinzu. Die
-- `for all`-Regeln gaben bisher auch Lesen; jede ihrer Bedingungen steht in der
-- Leseregel (can_treat_player liegt ganz in can_view_player, 0015), AUSSER beim
-- eigenen Datensatz eines Kontos, das sich selbst behandeln koennte (jeder
-- Admin; Physio und Athletiktrainer mit staff_teams-Zeile auf der eigenen
-- profiles.team_id). Ist so ein Konto Subjekt einer Akte, liest es von ihr
-- NEUN Tabellen nicht mehr: injuries, physio_sessions, injury_phases,
-- anamnesis_records, injury_history, rehab_test_results, injury_todos,
-- rehab_goals (Leseregel `auth.uid() <> player_id`) und rehab_plan_items
-- (Unterabfrage auf injuries unter RLS). Es behaelt pain_reports,
-- rehab_plan_checks, physio_recommendations (eigener Zweig der Leseregel).
-- Gewollt (P2, HG 28.12.2026; 0078: „Subjekt sieht die Akte nicht direkt“),
-- wie beim Athleten in 0164. Auf den Vorlagen liegt die alte Bedingung
-- (owner_id = auth.uid() or is_strict_admin()) in der Leseregel: kein Verlust.
-- Lokal belegt mit einem Lesevergleich vor und nach 0166 (Bericht storage
-- ath-a3f): genau die vorher festgelegten Unterschiede.
--
-- GRENZEN, benannt (P4, P9; nicht Teil von 0166):
--   - Wer behandelt, kann ueber die Schnittstelle weiter jede Spalte einer
--     Zeile aendern, die er aendern darf (auch player_id einer Verletzung, einer
--     Empfehlung, einer Anamnese, injury_id eines To-dos). 0166 ist „je Tabelle
--     und Befehl“, nicht je Spalte (ausser injury_notes).
--   - Ein Athlet kann einen Schmerzbericht oder Reha-Haken an eine fremde oder
--     abgeschlossene Verletzung haengen, wenn er deren Kennung kennt, oder mit
--     injury_id leer anlegen; die App prueft beides mit dem Dienstzugang
--     (actions.ts:874-882, 910-918). Eigener Befund.
--   - Ein Admin loescht ueber die Schnittstelle weiter eine eigene Vorlage
--     eines anderen Kontos (is_strict_admin); die App bietet nur eigene an.
--
-- WAS 0166 TUT, eine Transaktion:
--   - Vorpruefung je Tabelle (sonst Abbruch ohne Aenderung);
--   - die Schreibregeln der 15 Tabellen: alte weg, neue je Befehl (zweiter Lauf
--     und der Stand „0166 plus wieder angelegtes `for all`“ enden gleich);
--   - Tabellenrechte von authenticated wie oben;
--   - Kommentare an den Regeln, die eine Rolle oder Spalte eingrenzen;
--   - Selbstpruefung (sonst Abbruch: dann ist nichts geaendert).
--
-- LAUFZEIT. Lesen wird eher billiger: Keine Leseabfrage fragt mehr eine
-- `for all`-Regel mit can_treat_player je Zeile (nicht gemessen). Schreiben
-- fragt dieselbe Funktion wie vorher, dazu `(select auth.uid())` einmal je
-- Abfrage.
--
-- ============================================================
-- REIHENFOLGE: nach 0164 und 0165 (Fahrplan Schritt 4), vor 0159. Setzt
-- 0155 (anon und PUBLIC ohne Rechte auf den 15 Tabellen) und 0164
-- (can_treat_player mit Rolle) voraus. Zum Code beliebig: Kein Weg der App
-- braucht, was 0166 nimmt (Tabelle oben, Planpruefung ath-a3f).
-- 0166 prueft vorher den Stand und bricht sonst ohne Aenderung ab:
--   - can_treat_player mit dem Rumpf aus 0164;
--   - anon und PUBLIC ohne Recht auf den 15 Tabellen (sonst erst 0155);
--   - authenticated hat, was die App braucht (Lesen und Anlegen auf allen 15,
--     Aendern und Loeschen wo die App es tut). Fehlt etwas, scheitert die App
--     schon heute; Abbruch mit dem Namen;
--   - je Tabelle die Schreibregeln wie vor 0166, wie nach 0166, oder wie nach
--     0166 plus die `for all`-Regel aus 0078/0080 (ein erneuter Teil davon):
--     Diese entfernt 0166.
-- NACH EINEM ERNEUTEN TEIL VON 0078 ODER 0080 (eine `…_write`-Regel): 0166
-- noch einmal. Schritt 1, Zeile 0166 zeigt dazwischen false.
-- EIN ERNEUTES 0164 ODER 0154 bricht nach 0166 ohne Aenderung ab (0164 zaehlt
-- vierzehn Regeln mit can_treat_player, 0154 heftet pain_reports_insert und
-- _update fest): erst Rueckweg 0166, dann die Datei, dann 0166.
-- Ein erneutes 0165 und der Rueckweg 0165 laufen nach 0166 durch (sie
-- vergleichen nur die eigenen Tabellen; injury_notes_insert bleibt).
-- RUECKWEG 0155 NACH 0166: Er gibt anon (und PUBLIC, falls dort vor 0155 etwas
-- stand) die alten Tabellenrechte zurueck; ueber PUBLIC haette authenticated
-- wieder DELETE und UPDATE auf injury_notes. Danach 0155 noch einmal, dann 0166
-- noch einmal (0155 gibt authenticated ausdruecklich, was es nur ueber PUBLIC
-- hatte; 0166 nimmt es wieder).
-- 0166 gibt anon und PUBLIC nichts; 0155 muss danach nicht noch einmal laufen.
-- Rueckweg: supabase/rueckweg/0166_rueckweg.sql – er OEFFNET ath-a3f und
-- ath-d1v wieder; unabhaengig von den Rueckwegen 0164, 0165 und 0155.
--
-- ============================================================
-- ABFRAGEN VOR DEM EINSPIELEN (aendern nichts, ohne Platzhalter; im SQL-Editor
-- laeuft alles als postgres und sieht alle Zeilen):
--
-- 1) Schreibregeln der 15 Tabellen heute:
--
--   select tablename, policyname, cmd from pg_policies
--   where schemaname = 'public' and cmd <> 'SELECT'
--     and tablename in ('anamnesis_records','anamnesis_templates','injuries','injury_history','injury_notes','injury_phases','injury_todos','pain_reports','physio_recommendations','physio_sessions','rehab_goals','rehab_plan_checks','rehab_plan_items','rehab_test_defs','rehab_test_results')
--   order by 1, 2;
--
-- Erwartet: 17 Zeilen. Dreizehn `…_write` mit ALL (auch physio_recos_write,
-- anamnesis_templates_write, rehab_test_defs_write), injury_notes_insert
-- INSERT, injury_notes_update UPDATE, pain_reports_insert INSERT,
-- pain_reports_update UPDATE. Jede andere Zeile: 0166 bricht ab; bitte melden.
--
-- 2) Tabellen- und Spaltenrechte der 15 Tabellen heute:
--
--   select c.relname as tabelle,
--          has_table_privilege('authenticated', c.oid, 'DELETE') as auth_loeschen,
--          has_table_privilege('authenticated', c.oid, 'UPDATE') as auth_aendern,
--          has_table_privilege('authenticated', c.oid, 'INSERT') as auth_anlegen,
--          has_table_privilege('anon', c.oid, 'SELECT') as anon_lesen,
--          coalesce((select string_agg(distinct a.privilege_type, ',') from aclexplode(c.relacl) a where a.grantee = 0), '-') as public_rechte,
--          coalesce((select string_agg(t.attname || '=' || t.attacl::text, ' ' order by t.attname) from pg_attribute t
--                    where t.attrelid = c.oid and t.attacl is not null), '-') as spaltenrechte
--   from pg_class c
--   where c.relnamespace = 'public'::regnamespace
--     and c.relname in ('anamnesis_records','anamnesis_templates','injuries','injury_history','injury_notes','injury_phases','injury_todos','pain_reports','physio_recommendations','physio_sessions','rehab_goals','rehab_plan_checks','rehab_plan_items','rehab_test_defs','rehab_test_results')
--   order by 1;
--
-- Erwartet (lokal so): 15 Zeilen, auth_loeschen, auth_aendern, auth_anlegen
-- ueberall true, anon_lesen false, public_rechte und spaltenrechte „-“. Nach
-- 0166 ist auth_loeschen false bei injuries, injury_phases, anamnesis_records,
-- physio_recommendations, pain_reports, rehab_plan_checks, injury_notes;
-- auth_aendern false bei injury_notes; spaltenrechte bei injury_notes
-- „read_at=… read_by=…“. Steht bei public_rechte etwas, oder ist anon_lesen
-- true: 0155 fehlt, 0166 bricht ab.
--
-- 3) Was 0166 betrifft, nur Anzahlen:
--
--   select x.tabelle, s.role::text as rolle_subjekt,
--          (s.role::text = 'admin' or (s.role::text in ('physio', 'athletic_trainer')
--             and exists (select 1 from public.staff_teams st where st.profile_id = s.id and st.team_id = s.team_id))) as kann_sich_selbst_behandeln,
--          count(*) as eintraege
--   from (
--     select 'injuries' as tabelle, player_id as subjekt from public.injuries
--     union all select 'pain_reports', player_id from public.pain_reports
--     union all select 'anamnesis_records', player_id from public.anamnesis_records
--     union all select 'injury_history', player_id from public.injury_history
--     union all select 'rehab_plan_checks', player_id from public.rehab_plan_checks
--     union all select 'physio_recommendations', player_id from public.physio_recommendations
--     union all select 'physio_sessions', i.player_id from public.physio_sessions c join public.injuries i on i.id = c.injury_id
--     union all select 'injury_notes', i.player_id from public.injury_notes c join public.injuries i on i.id = c.injury_id
--     union all select 'injury_phases', i.player_id from public.injury_phases c join public.injuries i on i.id = c.injury_id
--     union all select 'rehab_test_results', i.player_id from public.rehab_test_results c join public.injuries i on i.id = c.injury_id
--     union all select 'rehab_plan_items', i.player_id from public.rehab_plan_items c join public.injuries i on i.id = c.injury_id
--     union all select 'injury_todos', i.player_id from public.injury_todos c join public.injuries i on i.id = c.injury_id
--     union all select 'rehab_goals', i.player_id from public.rehab_goals c join public.injuries i on i.id = c.injury_id
--   ) x
--   join public.profiles s on s.id = x.subjekt
--   where s.role::text <> 'player'
--   group by 1, 2, 3
--   union all
--   select 'pain_reports (alle)', '-', null, count(*) from public.pain_reports
--   union all
--   select 'rehab_plan_checks (alle)', '-', null, count(*) from public.rehab_plan_checks
--   union all
--   select 'Standardvorlagen Anamnese / Boegen daran', '-', null,
--          (select count(*) from public.anamnesis_templates where is_standard) * 100000
--          + (select count(*) from public.anamnesis_records r join public.anamnesis_templates t on t.id = r.template_id where t.is_standard)
--   union all
--   select 'Standardtests / Ergebnisse daran', '-', null,
--          (select count(*) from public.rehab_test_defs where is_standard) * 100000
--          + (select count(*) from public.rehab_test_results r join public.rehab_test_defs d on d.id = r.test_def_id where d.is_standard)
--   order by 1, 2;
--
-- Erwartet: keine Zeile mit kann_sich_selbst_behandeln = true (Vermutung; ich
-- kann die echte Datenbank nicht pruefen, die Abfrage bestaetigt oder
-- widerlegt es). Eine solche Zeile: dieses Konto liest ab 0166 seine eigene
-- Akte in neun Tabellen nicht mehr (LESEN); bitte melden. Die Zeilen „(alle)“
-- zaehlen Schmerzberichte und Reha-Haken; WER sie eingetragen hat, zeigt keine
-- Spalte (player_id ist das Subjekt, es gibt keine Autorenspalte): Ob je ein
-- Behandelnder einen Schmerzbericht fuer einen Athleten eingetragen hat, sagt
-- keine Abfrage (Satz 3). Die beiden Vorlagen-Zeilen: Zahl der
-- Standardvorlagen mal 100000 plus Zahl der Boegen bzw. Ergebnisse daran
-- (was 0166 vor dem Loeschen schuetzt). Lokal gezaehlt: 100010 (1
-- Standardvorlage, 10 Boegen) und 1000008 (10 Standardtests, 8 Ergebnisse),
-- Schmerzberichte 150, Reha-Haken 0, keine Zeile mit Subjekt ausser Athlet.
--
-- WAS DIE SELBSTPRUEFUNG NICHT SIEHT: TRUNCATE (authenticated hat das Recht
-- auf allen 15 Tabellen weiter, TRUNCATE kennt keine Zeilenregel; ath-88g,
-- ueber die Schnittstelle nach heutigem Lesen nicht erreichbar, ungeprueft);
-- Spalten, die ein Behandelnder aendert (GRENZEN); Schreibwege in Funktionen
-- nur mit der Suche aus 0164 (kein dynamisches SQL, keine anderen Schemata).
-- Sie vergleicht Regeln mit zusammengefasstem Leerraum, so wie pg_policies sie
-- zeigt (lokal Postgres 17; die Version der echten Datenbank ist ungeprueft,
-- wie bei 0154 und 0165).
-- ============================================================

-- (begin entfernt)
set local lock_timeout = '5s';
-- Der Vergleich mit den Listen liest Regeltexte, wie pg_policies sie zeigt;
-- die Namen darin haengen am search_path der Sitzung (Funktionen aus public
-- ohne Schema). Darum fest, wie 0154 (0153, critical r1 F5). Gefunden in der
-- Kette „0155 und 0166 in einer Transaktion“: 0155 setzt den search_path
-- lokal um, und 0166 brach ab (ath-a3f, storage 1).
set local search_path = public;

-- ---------- Vorher: Stand pruefen, sonst Abbruch ohne Aenderung ----------
do $pruef$
declare
  -- Je Schreibregel: Tabelle|Name|Befehl|permissive|Rollen|using|with check,
  -- wie pg_policies sie zeigt, Leerraum zu einem Zeichen zusammengefasst.
  vorher constant text[] := array[
    'anamnesis_records|anamnesis_records_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'anamnesis_templates|anamnesis_templates_write|ALL|PERMISSIVE|{public}|((owner_id = auth.uid()) OR is_strict_admin())|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'injuries|injuries_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'injury_history|injury_history_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'injury_notes|injury_notes_insert|INSERT|PERMISSIVE|{public}||((author_id = auth.uid()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_coach_player(i.player_id)))))',
    'injury_notes|injury_notes_update|UPDATE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id))))',
    'injury_phases|injury_phases_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_phases.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_phases.injury_id) AND can_treat_player(i.player_id))))',
    'injury_todos|injury_todos_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))',
    'pain_reports|pain_reports_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_treat_player(player_id))',
    'pain_reports|pain_reports_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_treat_player(player_id))|((player_id = auth.uid()) OR can_treat_player(player_id))',
    'physio_recommendations|physio_recos_write|ALL|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'physio_sessions|physio_sessions_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_goals|rehab_goals_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_plan_checks|rehab_plan_checks_write|ALL|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_treat_player(player_id))|((player_id = auth.uid()) OR can_treat_player(player_id))',
    'rehab_plan_items|rehab_plan_items_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_test_defs|rehab_test_defs_write|ALL|PERMISSIVE|{public}|((owner_id = auth.uid()) OR is_strict_admin())|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'rehab_test_results|rehab_test_results_write|ALL|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id))))'
  ];
  nachher constant text[] := array[
    'anamnesis_records|anamnesis_records_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (filled_by = ( SELECT auth.uid() AS uid)))',
    'anamnesis_records|anamnesis_records_update|UPDATE|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'anamnesis_templates|anamnesis_templates_delete|DELETE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|',
    'anamnesis_templates|anamnesis_templates_insert|INSERT|PERMISSIVE|{public}||(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'anamnesis_templates|anamnesis_templates_update|UPDATE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'injuries|injuries_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injuries|injuries_update|UPDATE|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'injury_history|injury_history_delete|DELETE|PERMISSIVE|{public}|can_treat_player(player_id)|',
    'injury_history|injury_history_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injury_notes|injury_notes_insert|INSERT|PERMISSIVE|{public}||((author_id = auth.uid()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_coach_player(i.player_id)))))',
    'injury_notes|injury_notes_update|UPDATE|PERMISSIVE|{public}|((is_athletic_trainer() OR is_strict_admin()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id)))))|((is_athletic_trainer() OR is_strict_admin()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id)))) AND (read_by = ( SELECT auth.uid() AS uid)))',
    'injury_phases|injury_phases_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_phases.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injury_todos|injury_todos_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))|',
    'injury_todos|injury_todos_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injury_todos|injury_todos_update|UPDATE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))',
    'pain_reports|pain_reports_insert|INSERT|PERMISSIVE|{public}||(player_id = ( SELECT auth.uid() AS uid))',
    'pain_reports|pain_reports_update|UPDATE|PERMISSIVE|{public}|(player_id = ( SELECT auth.uid() AS uid))|(player_id = ( SELECT auth.uid() AS uid))',
    'physio_recommendations|physio_recos_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'physio_recommendations|physio_recos_update|UPDATE|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'physio_sessions|physio_sessions_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id))))|',
    'physio_sessions|physio_sessions_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'rehab_goals|rehab_goals_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))|',
    'rehab_goals|rehab_goals_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'rehab_goals|rehab_goals_update|UPDATE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_plan_checks|rehab_plan_checks_insert|INSERT|PERMISSIVE|{public}||(player_id = ( SELECT auth.uid() AS uid))',
    'rehab_plan_checks|rehab_plan_checks_update|UPDATE|PERMISSIVE|{public}|(player_id = ( SELECT auth.uid() AS uid))|(player_id = ( SELECT auth.uid() AS uid))',
    'rehab_plan_items|rehab_plan_items_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id))))|',
    'rehab_plan_items|rehab_plan_items_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'rehab_test_defs|rehab_test_defs_delete|DELETE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|',
    'rehab_test_defs|rehab_test_defs_insert|INSERT|PERMISSIVE|{public}||(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'rehab_test_defs|rehab_test_defs_update|UPDATE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'rehab_test_results|rehab_test_results_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id))))|',
    'rehab_test_results|rehab_test_results_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))'
  ];
  tabellen constant text[] := array['anamnesis_records', 'anamnesis_templates', 'injuries', 'injury_history', 'injury_notes',
    'injury_phases', 'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals',
    'rehab_plan_checks', 'rehab_plan_items', 'rehab_test_defs', 'rehab_test_results'];
  -- Was die App mit dem Nutzerzugang braucht (Kopf, DER MASSSTAB).
  app_aendern constant text[] := array['anamnesis_records', 'anamnesis_templates', 'injuries', 'injury_todos',
    'pain_reports', 'physio_recommendations', 'rehab_goals', 'rehab_plan_checks'];
  app_loeschen constant text[] := array['anamnesis_templates', 'injury_history', 'injury_todos', 'physio_sessions',
    'rehab_goals', 'rehab_plan_items', 'rehab_test_defs', 'rehab_test_results'];
  treat_0164 constant text := 'd8f8e1fefd9702f64dd6d460f3e89270';
  tab text;
  ist text[];
  sv text[];
  sn text[];
  sw text[];
  meldung text := '';
  fehlt text;
  roh text;
begin
  -- can_treat_player wie nach 0164 (die neuen Regeln fragen sie).
  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into roh
  from pg_proc where oid = to_regprocedure('public.can_treat_player(uuid)');
  if roh is distinct from treat_0164 then
    raise exception '0166 abgebrochen: can_treat_player hat nicht den Rumpf aus 0164 (md5 %). Erst 0164 (nach einem erneuten Teil von 0078: Rueckweg 0166, 0164, 0166). Nichts wurde geaendert, Ausgabe an Claude.', coalesce(roh, 'fehlt');
  end if;
  if to_regprocedure('public.is_athletic_trainer()') is null or to_regprocedure('public.is_strict_admin()') is null
     or to_regprocedure('public.can_coach_player(uuid)') is null then
    raise exception '0166 abgebrochen: is_athletic_trainer, is_strict_admin oder can_coach_player fehlt. Nichts wurde geaendert, Ausgabe an Claude.';
  end if;

  -- anon und PUBLIC ohne Recht auf den 15 Tabellen (0155).
  select string_agg(distinct c.relname, ', ') into fehlt
  from pg_class c
  where c.relnamespace = 'public'::regnamespace and c.relname = any (tabellen)
    and (exists (select 1 from aclexplode(coalesce(c.relacl, acldefault('r', c.relowner))) a where a.grantee in (0, 'anon'::regrole))
         or exists (select 1 from pg_attribute t, aclexplode(nullif(t.attacl, '{}')) a
                    where t.attrelid = c.oid and t.attacl is not null and a.grantee in (0, 'anon'::regrole)));
  if fehlt is not null then
    raise exception '0166 abgebrochen: anon oder PUBLIC hat Rechte auf %. Erst 0155, dann 0166. Nichts wurde geaendert, Ausgabe an Claude.', fehlt;
  end if;

  -- Was die App braucht, muss authenticated haben; sonst scheitert die App
  -- schon heute, und 0166 waere nicht der Grund.
  select string_agg(x, ', ') into fehlt from (
    select c.relname || ' ' || p.recht as x
    from pg_class c cross join unnest(array['SELECT', 'INSERT']) p(recht)
    where c.relnamespace = 'public'::regnamespace and c.relname = any (tabellen)
      and not has_table_privilege('authenticated', c.oid, p.recht)
    union all
    select c.relname || ' UPDATE' from pg_class c
    where c.relnamespace = 'public'::regnamespace and c.relname = any (app_aendern)
      and not has_table_privilege('authenticated', c.oid, 'UPDATE')
    union all
    select c.relname || ' DELETE' from pg_class c
    where c.relnamespace = 'public'::regnamespace and c.relname = any (app_loeschen)
      and not has_table_privilege('authenticated', c.oid, 'DELETE')
    union all
    select 'injury_notes.' || s.spalte || ' UPDATE' from unnest(array['read_at', 'read_by']) s(spalte)
    where not has_column_privilege('authenticated', 'public.injury_notes', s.spalte, 'UPDATE')
    union all
    select t || ' fehlt' from unnest(tabellen) t where to_regclass('public.' || t) is null
  ) y;
  if fehlt is not null then
    raise exception '0166 abgebrochen: authenticated fehlt, was die App braucht: %. Nichts wurde geaendert, Ausgabe an Claude.', fehlt;
  end if;

  -- Schreibregeln je Tabelle: vorher, nachher (zweiter Lauf) oder nachher plus
  -- die `for all`-Regel aus 0078/0080 (ein erneuter Teil davon).
  drop table if exists pg_temp.vor_0166_stand;
  create temp table vor_0166_stand (tabelle text primary key, stand text not null) on commit drop;
  foreach tab in array tabellen loop
    ist := array(
      select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
             || regexp_replace(coalesce(qual, ''), '\s+', ' ', 'g') || '|' || regexp_replace(coalesce(with_check, ''), '\s+', ' ', 'g')
      from pg_policies where schemaname = 'public' and tablename = tab and cmd <> 'SELECT');
    sv := array(select x from unnest(vorher) x where split_part(x, '|', 1) = tab);
    sn := array(select x from unnest(nachher) x where split_part(x, '|', 1) = tab);
    sw := array(select x from unnest(vorher) x where split_part(x, '|', 1) = tab and split_part(x, '|', 3) = 'ALL');
    if ist @> sv and sv @> ist then
      insert into pg_temp.vor_0166_stand values (tab, 'vorher');
    elsif ist @> sn and sn @> ist then
      insert into pg_temp.vor_0166_stand values (tab, 'nachher');
    elsif cardinality(sw) > 0 and ist @> (sn || sw) and (sn || sw) @> ist then
      insert into pg_temp.vor_0166_stand values (tab, 'nachher und for all');
    else
      meldung := meldung || format(E'\n  %s: unerwartet %s; fehlt gegenueber vorher %s; fehlt gegenueber nachher %s',
        tab,
        coalesce((select string_agg(split_part(x, '|', 2) || ' (' || split_part(x, '|', 3) || ')', ', ') from unnest(ist) x where x <> all(sv) and x <> all(sn)), '-'),
        coalesce((select string_agg(split_part(x, '|', 2), ', ') from unnest(sv) x where x <> all(ist)), '-'),
        coalesce((select string_agg(split_part(x, '|', 2), ', ') from unnest(sn) x where x <> all(ist)), '-'));
    end if;
  end loop;
  if meldung <> '' then
    raise exception '0166 abgebrochen: Die Schreibregeln entsprechen weder dem Stand vor noch dem nach 0166 (Abfrage 1 im Kopf). Nichts wurde geaendert, Ausgabe an Claude.%', meldung;
  end if;
  raise notice '0166: Schreibregeln vorher: %',
    (select string_agg(stand || ' ' || n, ', ' order by stand) from (select stand, count(*) as n from pg_temp.vor_0166_stand group by stand) s);
  if exists (select 1 from pg_temp.vor_0166_stand where stand = 'nachher und for all') then
    raise notice '0166: entfernt die wieder angelegten for-all-Regeln auf: %',
      (select string_agg(tabelle, ', ' order by tabelle) from pg_temp.vor_0166_stand where stand = 'nachher und for all');
  end if;

  -- Stand fuer die Selbstpruefung: alle Regeln in public, alle Rechte in public.
  drop table if exists pg_temp.vor_0166_regeln;
  create temp table vor_0166_regeln on commit drop as
  select tablename::text as tabelle, policyname::text as regel, permissive, roles::text as rollen, cmd,
         coalesce(qual, '') as qual, coalesce(with_check, '') as with_check
  from pg_policies where schemaname = 'public';
  drop table if exists pg_temp.vor_0166_rechte;
  create temp table vor_0166_rechte on commit drop as
  select c.relname::text as objekt, '' as teil, a.grantee, a.privilege_type, a.is_grantable
  from pg_class c, aclexplode(coalesce(c.relacl, acldefault(case when c.relkind = 'S' then 's'::"char" else 'r'::"char" end, c.relowner))) a
  where c.relnamespace = 'public'::regnamespace
  union all
  select c.relname::text, t.attname::text, a.grantee, a.privilege_type, a.is_grantable
  from pg_class c join pg_attribute t on t.attrelid = c.oid, aclexplode(nullif(t.attacl, '{}')) a
  where c.relnamespace = 'public'::regnamespace and t.attacl is not null;
end
$pruef$;

-- ---------- Schreibregeln: alte weg, neue je Befehl ----------
-- Die Vorpruefung hat jeden Stand erkannt; danach ist das Ergebnis immer
-- dasselbe (zweiter Lauf eingeschlossen).
drop policy if exists injuries_write on public.injuries;
drop policy if exists injury_phases_write on public.injury_phases;
drop policy if exists physio_sessions_write on public.physio_sessions;
drop policy if exists injury_history_write on public.injury_history;
drop policy if exists anamnesis_records_write on public.anamnesis_records;
drop policy if exists rehab_test_results_write on public.rehab_test_results;
drop policy if exists rehab_plan_items_write on public.rehab_plan_items;
drop policy if exists physio_recos_write on public.physio_recommendations;
drop policy if exists injury_todos_write on public.injury_todos;
drop policy if exists rehab_goals_write on public.rehab_goals;
drop policy if exists rehab_plan_checks_write on public.rehab_plan_checks;
drop policy if exists anamnesis_templates_write on public.anamnesis_templates;
drop policy if exists rehab_test_defs_write on public.rehab_test_defs;
drop policy if exists injury_notes_update on public.injury_notes;
drop policy if exists pain_reports_insert on public.pain_reports;
drop policy if exists pain_reports_update on public.pain_reports;
drop policy if exists injuries_insert on public.injuries;
drop policy if exists injuries_update on public.injuries;
drop policy if exists injury_phases_insert on public.injury_phases;
drop policy if exists physio_sessions_insert on public.physio_sessions;
drop policy if exists physio_sessions_delete on public.physio_sessions;
drop policy if exists injury_history_insert on public.injury_history;
drop policy if exists injury_history_delete on public.injury_history;
drop policy if exists anamnesis_records_insert on public.anamnesis_records;
drop policy if exists anamnesis_records_update on public.anamnesis_records;
drop policy if exists rehab_test_results_insert on public.rehab_test_results;
drop policy if exists rehab_test_results_delete on public.rehab_test_results;
drop policy if exists rehab_plan_items_insert on public.rehab_plan_items;
drop policy if exists rehab_plan_items_delete on public.rehab_plan_items;
drop policy if exists physio_recos_insert on public.physio_recommendations;
drop policy if exists physio_recos_update on public.physio_recommendations;
drop policy if exists injury_todos_insert on public.injury_todos;
drop policy if exists injury_todos_update on public.injury_todos;
drop policy if exists injury_todos_delete on public.injury_todos;
drop policy if exists rehab_goals_insert on public.rehab_goals;
drop policy if exists rehab_goals_update on public.rehab_goals;
drop policy if exists rehab_goals_delete on public.rehab_goals;
drop policy if exists rehab_plan_checks_insert on public.rehab_plan_checks;
drop policy if exists rehab_plan_checks_update on public.rehab_plan_checks;
drop policy if exists anamnesis_templates_insert on public.anamnesis_templates;
drop policy if exists anamnesis_templates_update on public.anamnesis_templates;
drop policy if exists anamnesis_templates_delete on public.anamnesis_templates;
drop policy if exists rehab_test_defs_insert on public.rehab_test_defs;
drop policy if exists rehab_test_defs_update on public.rehab_test_defs;
drop policy if exists rehab_test_defs_delete on public.rehab_test_defs;

-- Verletzung: anlegen und aendern, wer behandelt; nie loeschen (ath-d1v).
create policy injuries_insert on public.injuries for insert
  with check ( public.can_treat_player(player_id) and created_by = (select auth.uid()) );
create policy injuries_update on public.injuries for update
  using ( public.can_treat_player(player_id) ) with check ( public.can_treat_player(player_id) );

-- Phasenverlauf: nur anlegen (createInjury, setInjuryPhase).
create policy injury_phases_insert on public.injury_phases for insert
  with check ( exists ( select 1 from public.injuries i where i.id = injury_phases.injury_id and public.can_treat_player(i.player_id) )
               and created_by = (select auth.uid()) );

-- Behandlung, Vorgeschichte, Testergebnis, Reha-Uebung: anlegen und entfernen.
create policy physio_sessions_insert on public.physio_sessions for insert
  with check ( exists ( select 1 from public.injuries i where i.id = physio_sessions.injury_id and public.can_treat_player(i.player_id) )
               and created_by = (select auth.uid()) );
create policy physio_sessions_delete on public.physio_sessions for delete
  using ( exists ( select 1 from public.injuries i where i.id = physio_sessions.injury_id and public.can_treat_player(i.player_id) ) );

create policy injury_history_insert on public.injury_history for insert
  with check ( public.can_treat_player(player_id) and created_by = (select auth.uid()) );
create policy injury_history_delete on public.injury_history for delete
  using ( public.can_treat_player(player_id) );

create policy rehab_test_results_insert on public.rehab_test_results for insert
  with check ( exists ( select 1 from public.injuries i where i.id = rehab_test_results.injury_id and public.can_treat_player(i.player_id) )
               and created_by = (select auth.uid()) );
create policy rehab_test_results_delete on public.rehab_test_results for delete
  using ( exists ( select 1 from public.injuries i where i.id = rehab_test_results.injury_id and public.can_treat_player(i.player_id) ) );

create policy rehab_plan_items_insert on public.rehab_plan_items for insert
  with check ( exists ( select 1 from public.injuries i where i.id = rehab_plan_items.injury_id and public.can_treat_player(i.player_id) )
               and created_by = (select auth.uid()) );
create policy rehab_plan_items_delete on public.rehab_plan_items for delete
  using ( exists ( select 1 from public.injuries i where i.id = rehab_plan_items.injury_id and public.can_treat_player(i.player_id) ) );

-- Anamnese und Empfehlung: anlegen und aendern (saveAnamnesis zweimal,
-- setRecommendationActive); nie loeschen.
create policy anamnesis_records_insert on public.anamnesis_records for insert
  with check ( public.can_treat_player(player_id) and filled_by = (select auth.uid()) );
create policy anamnesis_records_update on public.anamnesis_records for update
  using ( public.can_treat_player(player_id) ) with check ( public.can_treat_player(player_id) );

create policy physio_recos_insert on public.physio_recommendations for insert
  with check ( public.can_treat_player(player_id) and created_by = (select auth.uid()) );
create policy physio_recos_update on public.physio_recommendations for update
  using ( public.can_treat_player(player_id) ) with check ( public.can_treat_player(player_id) );

-- To-do und Ziel: anlegen, abhaken, entfernen.
create policy injury_todos_insert on public.injury_todos for insert
  with check ( exists ( select 1 from public.injuries i where i.id = injury_todos.injury_id and public.can_treat_player(i.player_id) )
               and created_by = (select auth.uid()) );
create policy injury_todos_update on public.injury_todos for update
  using ( exists ( select 1 from public.injuries i where i.id = injury_todos.injury_id and public.can_treat_player(i.player_id) ) )
  with check ( exists ( select 1 from public.injuries i where i.id = injury_todos.injury_id and public.can_treat_player(i.player_id) ) );
create policy injury_todos_delete on public.injury_todos for delete
  using ( exists ( select 1 from public.injuries i where i.id = injury_todos.injury_id and public.can_treat_player(i.player_id) ) );

create policy rehab_goals_insert on public.rehab_goals for insert
  with check ( exists ( select 1 from public.injuries i where i.id = rehab_goals.injury_id and public.can_treat_player(i.player_id) )
               and created_by = (select auth.uid()) );
create policy rehab_goals_update on public.rehab_goals for update
  using ( exists ( select 1 from public.injuries i where i.id = rehab_goals.injury_id and public.can_treat_player(i.player_id) ) )
  with check ( exists ( select 1 from public.injuries i where i.id = rehab_goals.injury_id and public.can_treat_player(i.player_id) ) );
create policy rehab_goals_delete on public.rehab_goals for delete
  using ( exists ( select 1 from public.injuries i where i.id = rehab_goals.injury_id and public.can_treat_player(i.player_id) ) );

-- Notiz: „gelesen“ setzen nur Athletiktrainer und Admin, die behandeln, und
-- nur als sie selbst (markUebergabeRead). Welche Spalten: Tabellenrechte unten.
create policy injury_notes_update on public.injury_notes for update
  using ( (public.is_athletic_trainer() or public.is_strict_admin())
          and exists ( select 1 from public.injuries i where i.id = injury_notes.injury_id and public.can_treat_player(i.player_id) ) )
  with check ( (public.is_athletic_trainer() or public.is_strict_admin())
               and exists ( select 1 from public.injuries i where i.id = injury_notes.injury_id and public.can_treat_player(i.player_id) )
               and read_by = (select auth.uid()) );

-- Schmerzbericht und Reha-Haken: nur der Athlet fuer sich (savePainReport,
-- checkRehabToday; upsert = anlegen, am selben Tag aendern).
create policy pain_reports_insert on public.pain_reports for insert
  with check ( player_id = (select auth.uid()) );
create policy pain_reports_update on public.pain_reports for update
  using ( player_id = (select auth.uid()) ) with check ( player_id = (select auth.uid()) );

create policy rehab_plan_checks_insert on public.rehab_plan_checks for insert
  with check ( player_id = (select auth.uid()) );
create policy rehab_plan_checks_update on public.rehab_plan_checks for update
  using ( player_id = (select auth.uid()) ) with check ( player_id = (select auth.uid()) );

-- Vorlagen: Bedingungen wie 0078; Standardvorlagen aendert und loescht niemand.
create policy anamnesis_templates_insert on public.anamnesis_templates for insert
  with check ( (owner_id = auth.uid() and not is_standard) or public.is_strict_admin() );
create policy anamnesis_templates_update on public.anamnesis_templates for update
  using ( (owner_id = auth.uid() or public.is_strict_admin()) and not is_standard )
  with check ( (owner_id = auth.uid() and not is_standard) or public.is_strict_admin() );
create policy anamnesis_templates_delete on public.anamnesis_templates for delete
  using ( (owner_id = auth.uid() or public.is_strict_admin()) and not is_standard );

create policy rehab_test_defs_insert on public.rehab_test_defs for insert
  with check ( (owner_id = auth.uid() and not is_standard) or public.is_strict_admin() );
create policy rehab_test_defs_update on public.rehab_test_defs for update
  using ( (owner_id = auth.uid() or public.is_strict_admin()) and not is_standard )
  with check ( (owner_id = auth.uid() and not is_standard) or public.is_strict_admin() );
create policy rehab_test_defs_delete on public.rehab_test_defs for delete
  using ( (owner_id = auth.uid() or public.is_strict_admin()) and not is_standard );

-- ---------- Zweite Schicht: Tabellenrechte von authenticated ----------
revoke delete on table public.injuries, public.injury_phases, public.anamnesis_records,
  public.physio_recommendations, public.pain_reports, public.rehab_plan_checks, public.injury_notes
  from authenticated;
-- Entzieht auch jedes Spaltenrecht UPDATE; danach nur die zwei Spalten.
revoke update on table public.injury_notes from authenticated;
grant update (read_at, read_by) on table public.injury_notes to authenticated;

-- ---------- Kommentare ----------
comment on policy injury_notes_update on public.injury_notes is
  'Notiz als gelesen markieren: nur Athletiktrainer und Admin, die den Athleten '
  'behandeln (can_treat_player), read_by = selbst; Spaltenrecht nur read_at, '
  'read_by (markUebergabeRead, 0166, ath-a3f).';
comment on policy pain_reports_insert on public.pain_reports is
  'Schmerzbericht legt nur der Athlet fuer sich an (savePainReport, 0166, ath-a3f).';
comment on policy pain_reports_update on public.pain_reports is
  'Schmerzbericht aendert nur der Athlet (Upsert am selben Tag, 0166, ath-a3f).';
comment on policy rehab_plan_checks_insert on public.rehab_plan_checks is
  'Reha-Haken setzt nur der Athlet fuer sich (checkRehabToday, 0166, ath-a3f).';
comment on policy rehab_plan_checks_update on public.rehab_plan_checks is
  'Reha-Haken aendert nur der Athlet (Upsert am selben Tag, 0166, ath-a3f).';
comment on policy anamnesis_templates_delete on public.anamnesis_templates is
  'Eigene Vorlage loeschen (samt ausgefuellter Boegen, Kaskade); Standardvorlagen '
  'nie (0166, ath-a3f).';
comment on policy rehab_test_defs_delete on public.rehab_test_defs is
  'Eigenen Test loeschen (samt Ergebnissen, Kaskade); Standardtests nie (0166, ath-a3f).';

-- ---------- Selbstpruefung, sonst Abbruch ----------
do $selbst$
declare
  nachher constant text[] := array[
    'anamnesis_records|anamnesis_records_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (filled_by = ( SELECT auth.uid() AS uid)))',
    'anamnesis_records|anamnesis_records_update|UPDATE|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'anamnesis_templates|anamnesis_templates_delete|DELETE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|',
    'anamnesis_templates|anamnesis_templates_insert|INSERT|PERMISSIVE|{public}||(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'anamnesis_templates|anamnesis_templates_update|UPDATE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'injuries|injuries_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injuries|injuries_update|UPDATE|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'injury_history|injury_history_delete|DELETE|PERMISSIVE|{public}|can_treat_player(player_id)|',
    'injury_history|injury_history_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injury_notes|injury_notes_insert|INSERT|PERMISSIVE|{public}||((author_id = auth.uid()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_coach_player(i.player_id)))))',
    'injury_notes|injury_notes_update|UPDATE|PERMISSIVE|{public}|((is_athletic_trainer() OR is_strict_admin()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id)))))|((is_athletic_trainer() OR is_strict_admin()) AND (EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_notes.injury_id) AND can_treat_player(i.player_id)))) AND (read_by = ( SELECT auth.uid() AS uid)))',
    'injury_phases|injury_phases_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_phases.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injury_todos|injury_todos_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))|',
    'injury_todos|injury_todos_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'injury_todos|injury_todos_update|UPDATE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = injury_todos.injury_id) AND can_treat_player(i.player_id))))',
    'pain_reports|pain_reports_insert|INSERT|PERMISSIVE|{public}||(player_id = ( SELECT auth.uid() AS uid))',
    'pain_reports|pain_reports_update|UPDATE|PERMISSIVE|{public}|(player_id = ( SELECT auth.uid() AS uid))|(player_id = ( SELECT auth.uid() AS uid))',
    'physio_recommendations|physio_recos_insert|INSERT|PERMISSIVE|{public}||(can_treat_player(player_id) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'physio_recommendations|physio_recos_update|UPDATE|PERMISSIVE|{public}|can_treat_player(player_id)|can_treat_player(player_id)',
    'physio_sessions|physio_sessions_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id))))|',
    'physio_sessions|physio_sessions_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = physio_sessions.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'rehab_goals|rehab_goals_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))|',
    'rehab_goals|rehab_goals_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'rehab_goals|rehab_goals_update|UPDATE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_goals.injury_id) AND can_treat_player(i.player_id))))',
    'rehab_plan_checks|rehab_plan_checks_insert|INSERT|PERMISSIVE|{public}||(player_id = ( SELECT auth.uid() AS uid))',
    'rehab_plan_checks|rehab_plan_checks_update|UPDATE|PERMISSIVE|{public}|(player_id = ( SELECT auth.uid() AS uid))|(player_id = ( SELECT auth.uid() AS uid))',
    'rehab_plan_items|rehab_plan_items_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id))))|',
    'rehab_plan_items|rehab_plan_items_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_plan_items.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))',
    'rehab_test_defs|rehab_test_defs_delete|DELETE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|',
    'rehab_test_defs|rehab_test_defs_insert|INSERT|PERMISSIVE|{public}||(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'rehab_test_defs|rehab_test_defs_update|UPDATE|PERMISSIVE|{public}|(((owner_id = auth.uid()) OR is_strict_admin()) AND (NOT is_standard))|(((owner_id = auth.uid()) AND (NOT is_standard)) OR is_strict_admin())',
    'rehab_test_results|rehab_test_results_delete|DELETE|PERMISSIVE|{public}|(EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id))))|',
    'rehab_test_results|rehab_test_results_insert|INSERT|PERMISSIVE|{public}||((EXISTS ( SELECT 1 FROM injuries i WHERE ((i.id = rehab_test_results.injury_id) AND can_treat_player(i.player_id)))) AND (created_by = ( SELECT auth.uid() AS uid)))'
  ];
  tabellen constant text[] := array['anamnesis_records', 'anamnesis_templates', 'injuries', 'injury_history', 'injury_notes',
    'injury_phases', 'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals',
    'rehab_plan_checks', 'rehab_plan_items', 'rehab_test_defs', 'rehab_test_results'];
  akte constant text[] := array['anamnesis_records', 'injuries', 'injury_history', 'injury_notes', 'injury_phases',
    'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals', 'rehab_plan_checks',
    'rehab_plan_items', 'rehab_test_results'];
  ohne_loeschen constant text[] := array['anamnesis_records', 'injuries', 'injury_notes', 'injury_phases', 'pain_reports',
    'physio_recommendations', 'rehab_plan_checks'];
  app_aendern constant text[] := array['anamnesis_records', 'anamnesis_templates', 'injuries', 'injury_todos',
    'pain_reports', 'physio_recommendations', 'rehab_goals', 'rehab_plan_checks'];
  app_loeschen constant text[] := array['anamnesis_templates', 'injury_history', 'injury_todos', 'physio_sessions',
    'rehab_goals', 'rehab_plan_items', 'rehab_test_defs', 'rehab_test_results'];
  ist text[];
  abw text;
  n int;
begin
  -- 1. Schreibregeln der 15 Tabellen genau wie nachher.
  ist := array(
    select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
           || regexp_replace(coalesce(qual, ''), '\s+', ' ', 'g') || '|' || regexp_replace(coalesce(with_check, ''), '\s+', ' ', 'g')
    from pg_policies where schemaname = 'public' and tablename = any (tabellen) and cmd <> 'SELECT');
  if not (ist @> nachher and nachher @> ist) then
    raise exception E'0166 abgebrochen: Schreibregeln der 15 Tabellen nicht wie erwartet. Nichts wurde geaendert.\n  unerwartet: %\n  fehlt: %',
      coalesce((select string_agg(x, ' ; ') from unnest(ist) x where x <> all(nachher)), '-'),
      coalesce((select string_agg(x, ' ; ') from unnest(nachher) x where x <> all(ist)), '-');
  end if;

  -- 2. Jede andere Regel in public (auch die Leseregeln der 15) Zeichen fuer
  -- Zeichen wie vorher.
  select string_agg(format('%s.%s (%s)', x.tabelle, x.regel, x.seite), ', ') into abw
  from (
    (select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'erwartet, fehlt' as seite
       from pg_temp.vor_0166_regeln where not (tabelle = any (tabellen) and cmd <> 'SELECT')
     except
     select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'erwartet, fehlt'
       from pg_policies where schemaname = 'public' and not (tablename = any (tabellen) and cmd <> 'SELECT'))
    union all
    (select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'unerwartet da'
       from pg_policies where schemaname = 'public' and not (tablename = any (tabellen) and cmd <> 'SELECT')
     except
     select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'unerwartet da'
       from pg_temp.vor_0166_regeln where not (tabelle = any (tabellen) and cmd <> 'SELECT'))
  ) x;
  if abw is not null then
    raise exception '0166 abgebrochen: Regeln ausserhalb der Schreibregeln der 15 Tabellen geaendert: %. Nichts wurde geaendert.', abw;
  end if;

  -- 3. Keine `for all` auf den 15 Tabellen; genau 22 Regeln fragen
  -- can_treat_player, alle auf den 13 Akte-Tabellen; Schreibregeln je Befehl
  -- auf den 13: 13 INSERT, 8 UPDATE, 6 DELETE (Zaehlung: Kopf, UEBERSETZT).
  if exists (select 1 from pg_policies where schemaname = 'public' and tablename = any (tabellen) and cmd = 'ALL') then
    raise exception '0166 abgebrochen: Eine for-all-Regel steht noch auf den 15 Tabellen. Nichts wurde geaendert.';
  end if;
  select count(*) into n from pg_policies
  where schemaname = 'public' and position('can_treat_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0;
  if n <> 22 or exists (select 1 from pg_policies where schemaname = 'public' and tablename <> all (akte)
                         and position('can_treat_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0) then
    raise exception '0166 abgebrochen: % statt 22 Regeln fragen can_treat_player, oder eine ausserhalb der Akte. Nichts wurde geaendert.', n;
  end if;
  select string_agg(cmd || '=' || k, ' ' order by cmd) into abw
  from (select cmd, count(*) as k from pg_policies where schemaname = 'public' and tablename = any (akte) and cmd <> 'SELECT' group by cmd) z;
  if abw is distinct from 'DELETE=6 INSERT=13 UPDATE=8' then
    raise exception '0166 abgebrochen: Schreibregeln der Akte je Befehl % statt DELETE=6 INSERT=13 UPDATE=8. Nichts wurde geaendert.', coalesce(abw, '-');
  end if;

  -- 4. Rechte, wirksam gelesen (Mitgliedschaft und PUBLIC eingeschlossen).
  select string_agg(x, ', ') into abw from (
    -- authenticated: kein DELETE, wo niemand loescht
    select c.relname || ' DELETE noch da' as x from pg_class c
    where c.relnamespace = 'public'::regnamespace and c.relname = any (ohne_loeschen)
      and has_table_privilege('authenticated', c.oid, 'DELETE')
    -- injury_notes: kein Tabellenrecht UPDATE, Spaltenrecht nur read_at, read_by
    union all
    select 'injury_notes Tabellenrecht UPDATE noch da' where has_table_privilege('authenticated', 'public.injury_notes', 'UPDATE')
    union all
    select 'injury_notes.' || t.attname || ' UPDATE ' || case when t.attname in ('read_at', 'read_by') then 'fehlt' else 'erlaubt' end
    from pg_attribute t
    where t.attrelid = 'public.injury_notes'::regclass and t.attnum > 0 and not t.attisdropped
      and has_column_privilege('authenticated', t.attrelid, t.attnum, 'UPDATE') <> (t.attname in ('read_at', 'read_by'))
    -- was die App braucht
    union all
    select c.relname || ' ' || p.recht || ' fehlt' from pg_class c cross join unnest(array['SELECT', 'INSERT']) p(recht)
    where c.relnamespace = 'public'::regnamespace and c.relname = any (tabellen)
      and not has_table_privilege('authenticated', c.oid, p.recht)
    union all
    select c.relname || ' UPDATE fehlt' from pg_class c
    where c.relnamespace = 'public'::regnamespace and c.relname = any (app_aendern)
      and not has_table_privilege('authenticated', c.oid, 'UPDATE')
    union all
    select c.relname || ' DELETE fehlt' from pg_class c
    where c.relnamespace = 'public'::regnamespace and c.relname = any (app_loeschen)
      and not has_table_privilege('authenticated', c.oid, 'DELETE')
    -- anon nichts, service_role alles, was Saat und Dienstzugang brauchen
    union all
    select 'anon ' || c.relname || ' ' || p.recht from pg_class c
      cross join unnest(array['SELECT', 'INSERT', 'UPDATE', 'DELETE', 'TRUNCATE', 'REFERENCES', 'TRIGGER']) p(recht)
    where c.relnamespace = 'public'::regnamespace and c.relname = any (tabellen)
      and has_table_privilege('anon', c.oid, p.recht)
    union all
    select 'service_role ' || c.relname || ' ' || p.recht || ' fehlt' from pg_class c
      cross join unnest(array['SELECT', 'INSERT', 'UPDATE', 'DELETE']) p(recht)
    where c.relnamespace = 'public'::regnamespace and c.relname = any (tabellen)
      and not has_table_privilege('service_role', c.oid, p.recht)
  ) y;
  if abw is not null then
    raise exception '0166 abgebrochen: Rechte nicht wie erwartet: %. Nichts wurde geaendert.', abw;
  end if;

  -- 5. Rechtelisten: Geaendert hat sich nur, was 0166 aendern soll
  -- (authenticated: DELETE auf den sieben, UPDATE auf injury_notes weg,
  -- UPDATE auf injury_notes.read_at und read_by dazu).
  drop table if exists pg_temp.nach_0166_rechte;
  create temp table nach_0166_rechte on commit drop as
  select c.relname::text as objekt, '' as teil, a.grantee, a.privilege_type, a.is_grantable
  from pg_class c, aclexplode(coalesce(c.relacl, acldefault(case when c.relkind = 'S' then 's'::"char" else 'r'::"char" end, c.relowner))) a
  where c.relnamespace = 'public'::regnamespace
  union all
  select c.relname::text, t.attname::text, a.grantee, a.privilege_type, a.is_grantable
  from pg_class c join pg_attribute t on t.attrelid = c.oid, aclexplode(nullif(t.attacl, '{}')) a
  where c.relnamespace = 'public'::regnamespace and t.attacl is not null;
  select string_agg(format('%s %s%s %s %s', x.seite, x.objekt, case when x.teil <> '' then '.' || x.teil else '' end,
                           case when x.grantee = 0 then 'PUBLIC' else x.grantee::regrole::text end, x.privilege_type), ', ') into abw
  from (
    (select 'weg' as seite, * from pg_temp.vor_0166_rechte except select 'weg', * from pg_temp.nach_0166_rechte)
    union all
    (select 'dazu', * from pg_temp.nach_0166_rechte except select 'dazu', * from pg_temp.vor_0166_rechte)
  ) x
  where not (x.grantee = 'authenticated'::regrole and (
          (x.seite = 'weg' and x.teil = '' and x.privilege_type = 'DELETE' and x.objekt = any (ohne_loeschen))
       or (x.seite = 'weg' and x.objekt = 'injury_notes' and x.privilege_type = 'UPDATE')
       or (x.seite = 'dazu' and x.objekt = 'injury_notes' and x.teil in ('read_at', 'read_by') and x.privilege_type = 'UPDATE')));
  if abw is not null then
    raise exception '0166 abgebrochen: Rechtelisten anders als erwartet geaendert: %. Nichts wurde geaendert.', abw;
  end if;

  -- 6. Kein Schreibweg an den Regeln vorbei (Grenzen: Kopf): kein nicht
  -- interner Ausloeser auf den 15 Tabellen, keine Funktion in public schreibt
  -- in eine davon; can_treat_player weiter wie 0164.
  select string_agg(tgrelid::regclass::text || '.' || tgname, ', ') into abw from pg_trigger
  where not tgisinternal and tgrelid in (select c.oid from pg_class c
                                          where c.relnamespace = 'public'::regnamespace and c.relname = any (tabellen));
  if abw is not null then
    raise exception '0166 abgebrochen: Ausloeser auf den Akte-Tabellen, die keine Migration kennt: %. Nichts wurde geaendert, Ausgabe an Claude.', abw;
  end if;
  select string_agg(p.oid::regprocedure::text, ', ') into abw from pg_proc p
  where p.pronamespace = 'public'::regnamespace
    and p.prosrc ~* ('(insert\s+into|update|delete\s+from|truncate|merge\s+into)\s+(only\s+)?(public\.)?(' || array_to_string(tabellen, '|') || ')\M');
  if abw is not null then
    raise exception '0166 abgebrochen: Funktionen schreiben in Akte-Tabellen: %. Ob sie ein Weg an den Regeln vorbei sind, klaert HG vorher. Nichts wurde geaendert, Ausgabe an Claude.', abw;
  end if;
  if (select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) from pg_proc
      where oid = to_regprocedure('public.can_treat_player(uuid)')) is distinct from 'd8f8e1fefd9702f64dd6d460f3e89270' then
    raise exception '0166 abgebrochen: can_treat_player nicht mehr wie 0164. Nichts wurde geaendert.';
  end if;

  raise notice '0166: Akte je Befehl wie die App (27 Schreibregeln auf 13 Tabellen, 22 mit can_treat_player; Vorlagen je Befehl, Standard nie aendern/loeschen); authenticated ohne DELETE auf 7 Tabellen, injury_notes nur read_at/read_by; alle anderen Regeln und Rechte unveraendert; Selbstpruefung ohne Abweichung.';
end
$selbst$;

-- (commit entfernt)

\echo '=== Katalog N2'
set local search_path to default;
select 'KAT-N2|' || replace(x, E'\n', ' ~ ') from (
select 'REGEL|' || tablename || '|' || policyname || '|' || permissive || '|' || roles::text || '|' || cmd || '|' || coalesce(qual, '') || '|' || coalesce(with_check, '')
  from pg_policies where schemaname = 'public'
union all
select 'FUNK|' || p.oid::regprocedure::text || '|' || md5(regexp_replace(btrim(p.prosrc), '\s+', ' ', 'g')) || '|' ||
       concat_ws(' | ', p.proowner::regrole::text, p.prosecdef::text, p.provolatile::text, p.proconfig::text, p.proacl::text)
  from pg_proc p where p.pronamespace = 'public'::regnamespace
union all
select 'TAB|' || c.oid::regclass::text || '|' || coalesce(c.relacl::text, '') || '|rls=' || c.relrowsecurity::text
  from pg_class c where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'v', 'm', 'S', 'p')
union all
select 'SPALTE|' || a.attrelid::regclass::text || '.' || a.attname || '|' || a.attacl::text
  from pg_attribute a join pg_class c on c.oid = a.attrelid
 where c.relnamespace = 'public'::regnamespace and a.attacl is not null and a.attacl <> '{}'
union all
select 'KOMM|' || c.relname || '.' || p.polname || '|' || d.description
  from pg_description d join pg_policy p on p.oid = d.objoid join pg_class c on c.oid = p.polrelid
 where d.classoid = 'pg_policy'::regclass and c.relnamespace = 'public'::regnamespace
) k(x) order by 1;
rollback;
\echo '=== zurueckgerollt'