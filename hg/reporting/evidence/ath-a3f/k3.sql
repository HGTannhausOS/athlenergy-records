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
\echo '=== ABBRUCH-PROBE 0154_leserechte_trainingstabellen.sql'
savepoint abbruch_1;
\set ON_ERROR_STOP 0
-- ============================================================
-- Migration 0154: Leserechte von sechs Trainingstabellen einmal je Abfrage
-- ============================================================
-- ANLASS (ath-pz7.17, ath-dtd teilweise): Die Leseregeln von topup_runs,
-- warmup_completions, exercise_selections, exercise_settings, training_notes
-- und pain_reports fragen can_view_player JE ZEILE. Die Tabellen wachsen mit
-- jeder Trainingswoche. topup_runs und warmup_completions haben dazu eine
-- Schreibregel `for all`, die auch beim Lesen gilt und is_admin() je Zeile
-- fragt (fehlerarchiv v2.0.2). Muster: 0138, 0153.
--
-- WAS SICH AENDERT: nur, WIE OFT gefragt wird. Wer was darf, entscheidet
-- weiter can_view_player (ueber lesbare_spieler(), 0138).
--   Regel von heute (Datei:Zeile)                     -> Zielregel
--   topup_runs_select   can_view_player (0144:84)      -> selbst oder lesbare_spieler()
--   topup_runs_write    for all, is_admin() and can_view_player (0139:79)
--                       -> _insert, _update, _delete, Bedingung woertlich
--   warmup_completions_select can_view_player (0144:89)-> selbst oder lesbare_spieler()
--   warmup_completions_write  for all, wie topup (0139:88)
--                       -> _insert, _update, _delete, Bedingung woertlich
--   sel_select    can_view_player (0009:47)             -> selbst oder lesbare_spieler()
--   exset_select  can_view_player (0023:24)             -> selbst oder lesbare_spieler()
--   notes_select  can_view_player (0007:142)            -> selbst oder lesbare_spieler()
--   pain_reports_select player_id = auth.uid() or can_view_player (0078:165)
--                                                       -> selbst oder lesbare_spieler()
--   Alle uebrigen Regeln bleiben, wie sie sind. pain_reports bekommt KEINE
--   Loeschregel: Es gab nie eine, und eine „vervollstaendigende“ gaebe Athleten
--   und Physios das Loeschen von Gesundheitsdaten (Planpruefung F11).
--   Lesen geht niemandem verloren: Die Schreibbedingung `is_admin() and
--   can_view_player(player_id)` liegt in der Lesebedingung can_view_player.
--   lesbare_spieler() enthaelt das eigene Konto; „player_id = (select
--   auth.uid())“ steht trotzdem davor, damit der Athlet nach einem
--   Indexzugriff fertig ist (wie 0153).
--
-- GEPRUEFT (lokal, Demo-Daten, 27.12.2026): scripts/sicherheit/messwerte-rechte.mjs,
-- erweitert um die sechs Tabellen: 14 Rollen (anon eingeschlossen), 15 Tabellen, 210 Lesemengen und
-- 15 660 Schreibproben vorher und nachher gleich (0 Abweichungen), auch mit
-- allen Zugaengen abgelaufen. Gegenprobe mit absichtlich zu weiter Leseregel
-- auf topup_runs: rot (10 Konten sehen eine Zeile mehr). Zeiten mit erzeugten
-- Zeilen (zurueckgerollt, 15 006 topup_runs, 29 930 warmup_completions),
-- Median aus 5 Laeufen: topup_runs, Fenster der Mannschaft wie
-- lib/loadData.ts:174, 1 000 Zeilen, als Athletiktrainer 456,5 -> 6,4 ms;
-- `select *` je Tabelle vorher 253,5 bis 4 737,8 ms, nachher 1,3 bis 5,3 ms.
-- Vorher stand in jedem Plan eine can_-Funktion im Filter, nachher in keinem.
-- Lokale Zeiten vergleichen zwei Staende, sie sagen nichts ueber die echte
-- Datenbank.
--
-- VORAUSSETZUNG: 0138 (lesbare_spieler). Im Fahrplan laeuft 0154 nach 0153 und
-- VOR 0155 (Rechte von anon).
--
-- SELBSTPRUEFUNGEN, beide brechen die GANZE Migration ab, nichts wird geaendert:
--   1. lesbare_spieler() stimmt mit can_view_player ueberein, je Konto ueber
--      alle Profile, das eigene eingeschlossen. Konten wie in 0153: alle
--      Betreuer, je Mannschaft der Vertreter (kleinste id, auch ohne
--      Mannschaft), jedes Konto mit angenommener Freundschaft, 20 Athleten nach
--      md5(id). Gibt es Profile, aber kein geprueftes Konto: Abbruch. Ohne
--      Profile (frische Datenbank, CI, lokaler Reset): Hinweis, weiter.
--   2. Regelvergleich: Die Regeln der sechs Tabellen muessen Regel fuer Regel
--      dem Stand VOR oder dem Stand NACH 0154 entsprechen (Text aus pg_policies,
--      Postgres 17.6 lokal). Vorher -> einspielen, nachher -> „schon
--      eingespielt“, alles andere -> Abbruch mit Tabelle und Regeltext.
--
-- DAUER: lokal (Demo-Daten, 28 Konten, 86 Profile) dauerte ein ganzer Lauf
-- mit Selbstpruefung 433 bis 467 ms, gemessen mit docker exec drumherum, drei
-- Laeufe. Wie lange es mit HGs Daten dauert, ist ungeprueft; die Pruefung
-- waechst mit Konten mal Profilen.
--
-- Aendert keine Daten. Ein zweiter Lauf aendert nichts. Kein Code noetig; die
-- Reihenfolge zum Code ist frei.
--
-- VORHER laufen lassen (aendert nichts):
--   select
--     (select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
--       where n.nspname = 'public' and p.proname = 'lesbare_spieler') as lesbare_spieler,
--     (select count(*) from pg_policies where schemaname = 'public'
--       and tablename in ('topup_runs', 'warmup_completions', 'exercise_selections',
--                         'exercise_settings', 'training_notes', 'pain_reports')) as regeln,
--     (select count(*) from pg_policies where schemaname = 'public' and cmd = 'ALL'
--       and tablename in ('topup_runs', 'warmup_completions', 'exercise_selections',
--                         'exercise_settings', 'training_notes', 'pain_reports')) as regeln_for_all,
--     (select count(*) from pg_policies where schemaname = 'public' and cmd = 'DELETE'
--       and tablename = 'pain_reports') as pain_loeschregeln,
--     (select count(*) from pg_policies where schemaname = 'public' and position('lesbare_spieler' in qual) > 0
--       and tablename in ('topup_runs', 'warmup_completions', 'exercise_selections',
--                         'exercise_settings', 'training_notes', 'pain_reports')) as regeln_je_abfrage;
--
--   Soll VORHER:  lesbare_spieler 1 | regeln 19 | regeln_for_all 2 | pain_loeschregeln 0 | regeln_je_abfrage 0
--   Soll NACHHER: lesbare_spieler 1 | regeln 23 | regeln_for_all 0 | pain_loeschregeln 0 | regeln_je_abfrage 6
--   Ist lesbare_spieler nicht 1: zuerst 0138 einspielen.
--
-- WANN: in einer ruhigen Minute, nicht waehrend eines Trainings. Kommt „lock
-- timeout“ oder „deadlock detected“, wurde nichts geaendert: noch einmal
-- ausfuehren.
--
-- RUECKWEG: supabase/rueckweg/0154_rueckweg.sql (stellt die 19 Regeln von
-- heute woertlich wieder her, auch die beiden `for all`).
-- ============================================================

-- (begin entfernt)

-- Der Regelvergleich vergleicht Text aus pg_policies, und der haengt am
-- search_path der Sitzung (0153, critical r1 F5).
set local search_path = public;

-- ---------- 1. Selbstpruefung AUF DIESER Datenbank ----------
do $pruefung$
declare
  k record;
  f_sicht int;
  konten int := 0;
begin
  -- Kontenauswahl wie 0153 (dort begruendet): Vertreter je Mannschaft und
  -- Freundeskonten, sonst bleibt die Pruefung gegen eine falsch behandelte
  -- eigene Zeile gruen.
  for k in
    (select id from public.profiles where role::text <> 'player')
    union
    (select v.id from (select distinct on (p.team_id) p.team_id, p.id from public.profiles p order by p.team_id, p.id) v)
    union
    (select requester_id from public.friendships where status = 'accepted')
    union
    (select addressee_id from public.friendships where status = 'accepted')
    union
    (select id from public.profiles where role::text = 'player' order by md5(id::text) limit 20)
  loop
    perform set_config('request.jwt.claim.sub', k.id::text, true);
    perform set_config('request.jwt.claims', json_build_object('sub', k.id, 'role', 'authenticated')::text, true);
    with soll as materialized (
      select p.id, public.can_view_player(p.id) as sicht from public.profiles p
    ),
    ist as materialized (select x as id from public.lesbare_spieler() x)
    select count(*) filter (where s.sicht is distinct from (s.id in (select id from ist)))
      into f_sicht
    from soll s;
    if f_sicht > 0 then
      raise exception '0154 abgebrochen: Konto % saehe anders als bisher: lesbare_spieler weicht bei % Athleten von can_view_player ab. Nichts wurde geaendert.',
        k.id, f_sicht;
    end if;
    konten := konten + 1;
  end loop;
  perform set_config('request.jwt.claim.sub', '', true);
  perform set_config('request.jwt.claims', '', true);
  if konten = 0 then
    if exists (select 1 from public.profiles) then
      raise exception '0154 abgebrochen: Selbstpruefung ohne ein einziges Konto, obwohl es Profile gibt. Nichts wurde geaendert.';
    end if;
    raise notice '0154: keine Profile, die Selbstpruefung hat nichts zu pruefen.';
  else
    raise notice '0154: Selbstpruefung, % Konten geprueft, keine Abweichung.', konten;
  end if;
end
$pruefung$;

-- ---------- 2. Sperren ----------
set local lock_timeout = '5s';
lock table public.topup_runs, public.warmup_completions, public.exercise_selections,
  public.exercise_settings, public.training_notes, public.pain_reports
  in access exclusive mode;

-- ---------- 3. Regelvergleich, dann die Regeln ----------
do $regeln$
declare
  tabellen text[] := array['topup_runs', 'warmup_completions', 'exercise_selections',
                           'exercise_settings', 'training_notes', 'pain_reports'];
  -- Je Regel: Tabelle|Name|Befehl|permissive|Rollen|using|with check, wie pg_policies sie zeigt.
  soll_vorher text[] := array[
    'exercise_selections|sel_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'exercise_selections|sel_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_selections|sel_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'exercise_selections|sel_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_settings|exset_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'exercise_settings|exset_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_settings|exset_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'exercise_settings|exset_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'pain_reports|pain_reports_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_treat_player(player_id))',
    'pain_reports|pain_reports_select|SELECT|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_view_player(player_id))|',
    'pain_reports|pain_reports_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_treat_player(player_id))|((player_id = auth.uid()) OR can_treat_player(player_id))',
    'topup_runs|topup_runs_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'topup_runs|topup_runs_write|ALL|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|(is_admin() AND can_view_player(player_id))',
    'training_notes|notes_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'training_notes|notes_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'training_notes|notes_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'training_notes|notes_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'warmup_completions|warmup_completions_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'warmup_completions|warmup_completions_write|ALL|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|(is_admin() AND can_view_player(player_id))'
  ];
  soll_nachher text[] := array[
    'exercise_selections|sel_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'exercise_selections|sel_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_selections|sel_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'exercise_selections|sel_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_settings|exset_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'exercise_settings|exset_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_settings|exset_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'exercise_settings|exset_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'pain_reports|pain_reports_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_treat_player(player_id))',
    'pain_reports|pain_reports_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'pain_reports|pain_reports_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_treat_player(player_id))|((player_id = auth.uid()) OR can_treat_player(player_id))',
    'topup_runs|topup_runs_delete|DELETE|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|',
    'topup_runs|topup_runs_insert|INSERT|PERMISSIVE|{public}||(is_admin() AND can_view_player(player_id))',
    'topup_runs|topup_runs_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'topup_runs|topup_runs_update|UPDATE|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|(is_admin() AND can_view_player(player_id))',
    'training_notes|notes_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'training_notes|notes_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'training_notes|notes_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'training_notes|notes_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'warmup_completions|warmup_completions_delete|DELETE|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|',
    'warmup_completions|warmup_completions_insert|INSERT|PERMISSIVE|{public}||(is_admin() AND can_view_player(player_id))',
    'warmup_completions|warmup_completions_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'warmup_completions|warmup_completions_update|UPDATE|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|(is_admin() AND can_view_player(player_id))'
  ];
  tab text;
  ist text[];
  sv text[];
  sn text[];
  stand_je text[] := '{}';
  meldung text := '';
begin
  foreach tab in array tabellen loop
    ist := array(
      select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
             || coalesce(qual, '') || '|' || coalesce(with_check, '')
      from pg_policies where schemaname = 'public' and tablename = tab);
    sv := array(select x from unnest(soll_vorher) x where split_part(x, '|', 1) = tab);
    sn := array(select x from unnest(soll_nachher) x where split_part(x, '|', 1) = tab);
    if ist @> sv and sv @> ist then
      stand_je := stand_je || ('vorher:' || tab);
    elsif ist @> sn and sn @> ist then
      stand_je := stand_je || ('nachher:' || tab);
    else
      meldung := meldung || format(E'\n  %s: unerwartet %s; fehlt gegenueber vorher %s; fehlt gegenueber nachher %s',
        tab,
        coalesce((select string_agg(x, ' ; ') from unnest(ist) x where x <> all(sv) and x <> all(sn)), '-'),
        coalesce((select string_agg(split_part(x, '|', 2), ', ') from unnest(sv) x where x <> all(ist)), '-'),
        coalesce((select string_agg(split_part(x, '|', 2), ', ') from unnest(sn) x where x <> all(ist)), '-'));
    end if;
  end loop;

  if meldung <> '' then
    raise exception '0154 abgebrochen: Die Regeln entsprechen weder dem Stand vor noch dem nach 0154. Nichts wurde geaendert.%', meldung;
  end if;
  if (select count(*) from unnest(stand_je) x where x like 'nachher:%') = array_length(tabellen, 1) then
    raise notice '0154 ist schon eingespielt: Regeln wie nach 0154, nichts geaendert.';
    return;
  end if;
  if (select count(*) from unnest(stand_je) x where x like 'vorher:%') <> array_length(tabellen, 1) then
    raise exception '0154 abgebrochen: gemischter Stand (%). Nichts wurde geaendert.', array_to_string(stand_je, ', ');
  end if;

  -- ---------- Leseregeln ----------
  drop policy topup_runs_select on public.topup_runs;
  create policy topup_runs_select on public.topup_runs for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy warmup_completions_select on public.warmup_completions;
  create policy warmup_completions_select on public.warmup_completions for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy sel_select on public.exercise_selections;
  create policy sel_select on public.exercise_selections for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy exset_select on public.exercise_settings;
  create policy exset_select on public.exercise_settings for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy notes_select on public.training_notes;
  create policy notes_select on public.training_notes for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy pain_reports_select on public.pain_reports;
  create policy pain_reports_select on public.pain_reports for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );

  -- ---------- Schreibregeln `for all`: nur noch beim Schreiben, Bedingung woertlich ----------
  drop policy topup_runs_write on public.topup_runs;
  create policy topup_runs_insert on public.topup_runs for insert
    with check (public.is_admin() and public.can_view_player(player_id));
  create policy topup_runs_update on public.topup_runs for update
    using (public.is_admin() and public.can_view_player(player_id))
    with check (public.is_admin() and public.can_view_player(player_id));
  create policy topup_runs_delete on public.topup_runs for delete
    using (public.is_admin() and public.can_view_player(player_id));

  drop policy warmup_completions_write on public.warmup_completions;
  create policy warmup_completions_insert on public.warmup_completions for insert
    with check (public.is_admin() and public.can_view_player(player_id));
  create policy warmup_completions_update on public.warmup_completions for update
    using (public.is_admin() and public.can_view_player(player_id))
    with check (public.is_admin() and public.can_view_player(player_id));
  create policy warmup_completions_delete on public.warmup_completions for delete
    using (public.is_admin() and public.can_view_player(player_id));

  raise notice '0154: Regeln der sechs Tabellen umgestellt.';
end
$regeln$;

-- (commit entfernt)

select 'ABBRUCH-PROBE NICHT abgebrochen: 0154_leserechte_trainingstabellen.sql lief durch';
rollback to savepoint abbruch_1;
\set ON_ERROR_STOP 1
select 'ABBRUCH-PROBE zurueck am Sicherungspunkt 1';
\echo '=== ABBRUCH-PROBE 0154_rueckweg.sql'
savepoint abbruch_2;
\set ON_ERROR_STOP 0
-- Rueckweg zu 0154: die Leseregeln der sechs Trainingstabellen und die beiden
-- Schreibregeln `for all` wie vor der Migration, woertlich (Stand lokal aus
-- pg_policies, 27.12.2026; Quellen 0144:84/89, 0139:79/88, 0009:47, 0023:24,
-- 0007:142, 0078:165). Darf zweimal laufen. Die uebrigen Regeln der Tabellen
-- fasst 0154 nicht an, dieser Rueckweg auch nicht. pain_reports hat danach wie
-- vorher keine Loeschregel.
-- Kontrolle danach: die VORHER-Abfrage aus 0154 -> regeln 19, regeln_for_all 2,
-- pain_loeschregeln 0, regeln_je_abfrage 0. 0154 ist danach erneut einspielbar.
-- (begin entfernt)
set local lock_timeout = '5s';
lock table public.topup_runs, public.warmup_completions, public.exercise_selections,
  public.exercise_settings, public.training_notes, public.pain_reports
  in access exclusive mode;

drop policy if exists topup_runs_select on public.topup_runs;
create policy topup_runs_select on public.topup_runs for select using (public.can_view_player(player_id));
drop policy if exists warmup_completions_select on public.warmup_completions;
create policy warmup_completions_select on public.warmup_completions for select using (public.can_view_player(player_id));
drop policy if exists sel_select on public.exercise_selections;
create policy sel_select on public.exercise_selections for select using (public.can_view_player(player_id));
drop policy if exists exset_select on public.exercise_settings;
create policy exset_select on public.exercise_settings for select using (public.can_view_player(player_id));
drop policy if exists notes_select on public.training_notes;
create policy notes_select on public.training_notes for select using (public.can_view_player(player_id));
drop policy if exists pain_reports_select on public.pain_reports;
create policy pain_reports_select on public.pain_reports for select using (player_id = auth.uid() or public.can_view_player(player_id));

drop policy if exists topup_runs_insert on public.topup_runs; drop policy if exists topup_runs_update on public.topup_runs; drop policy if exists topup_runs_delete on public.topup_runs; drop policy if exists topup_runs_write on public.topup_runs;
create policy topup_runs_write on public.topup_runs for all
  using (public.is_admin() and public.can_view_player(player_id))
  with check (public.is_admin() and public.can_view_player(player_id));
drop policy if exists warmup_completions_insert on public.warmup_completions; drop policy if exists warmup_completions_update on public.warmup_completions; drop policy if exists warmup_completions_delete on public.warmup_completions; drop policy if exists warmup_completions_write on public.warmup_completions;
create policy warmup_completions_write on public.warmup_completions for all
  using (public.is_admin() and public.can_view_player(player_id))
  with check (public.is_admin() and public.can_view_player(player_id));
-- (commit entfernt)

select 'ABBRUCH-PROBE NICHT abgebrochen: 0154_rueckweg.sql lief durch';
rollback to savepoint abbruch_2;
\set ON_ERROR_STOP 1
select 'ABBRUCH-PROBE zurueck am Sicherungspunkt 2';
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

\echo '=== 0154_rueckweg.sql'
-- Rueckweg zu 0154: die Leseregeln der sechs Trainingstabellen und die beiden
-- Schreibregeln `for all` wie vor der Migration, woertlich (Stand lokal aus
-- pg_policies, 27.12.2026; Quellen 0144:84/89, 0139:79/88, 0009:47, 0023:24,
-- 0007:142, 0078:165). Darf zweimal laufen. Die uebrigen Regeln der Tabellen
-- fasst 0154 nicht an, dieser Rueckweg auch nicht. pain_reports hat danach wie
-- vorher keine Loeschregel.
-- Kontrolle danach: die VORHER-Abfrage aus 0154 -> regeln 19, regeln_for_all 2,
-- pain_loeschregeln 0, regeln_je_abfrage 0. 0154 ist danach erneut einspielbar.
-- (begin entfernt)
set local lock_timeout = '5s';
lock table public.topup_runs, public.warmup_completions, public.exercise_selections,
  public.exercise_settings, public.training_notes, public.pain_reports
  in access exclusive mode;

drop policy if exists topup_runs_select on public.topup_runs;
create policy topup_runs_select on public.topup_runs for select using (public.can_view_player(player_id));
drop policy if exists warmup_completions_select on public.warmup_completions;
create policy warmup_completions_select on public.warmup_completions for select using (public.can_view_player(player_id));
drop policy if exists sel_select on public.exercise_selections;
create policy sel_select on public.exercise_selections for select using (public.can_view_player(player_id));
drop policy if exists exset_select on public.exercise_settings;
create policy exset_select on public.exercise_settings for select using (public.can_view_player(player_id));
drop policy if exists notes_select on public.training_notes;
create policy notes_select on public.training_notes for select using (public.can_view_player(player_id));
drop policy if exists pain_reports_select on public.pain_reports;
create policy pain_reports_select on public.pain_reports for select using (player_id = auth.uid() or public.can_view_player(player_id));

drop policy if exists topup_runs_insert on public.topup_runs; drop policy if exists topup_runs_update on public.topup_runs; drop policy if exists topup_runs_delete on public.topup_runs; drop policy if exists topup_runs_write on public.topup_runs;
create policy topup_runs_write on public.topup_runs for all
  using (public.is_admin() and public.can_view_player(player_id))
  with check (public.is_admin() and public.can_view_player(player_id));
drop policy if exists warmup_completions_insert on public.warmup_completions; drop policy if exists warmup_completions_update on public.warmup_completions; drop policy if exists warmup_completions_delete on public.warmup_completions; drop policy if exists warmup_completions_write on public.warmup_completions;
create policy warmup_completions_write on public.warmup_completions for all
  using (public.is_admin() and public.can_view_player(player_id))
  with check (public.is_admin() and public.can_view_player(player_id));
-- (commit entfernt)

\echo '=== 0154_leserechte_trainingstabellen.sql'
-- ============================================================
-- Migration 0154: Leserechte von sechs Trainingstabellen einmal je Abfrage
-- ============================================================
-- ANLASS (ath-pz7.17, ath-dtd teilweise): Die Leseregeln von topup_runs,
-- warmup_completions, exercise_selections, exercise_settings, training_notes
-- und pain_reports fragen can_view_player JE ZEILE. Die Tabellen wachsen mit
-- jeder Trainingswoche. topup_runs und warmup_completions haben dazu eine
-- Schreibregel `for all`, die auch beim Lesen gilt und is_admin() je Zeile
-- fragt (fehlerarchiv v2.0.2). Muster: 0138, 0153.
--
-- WAS SICH AENDERT: nur, WIE OFT gefragt wird. Wer was darf, entscheidet
-- weiter can_view_player (ueber lesbare_spieler(), 0138).
--   Regel von heute (Datei:Zeile)                     -> Zielregel
--   topup_runs_select   can_view_player (0144:84)      -> selbst oder lesbare_spieler()
--   topup_runs_write    for all, is_admin() and can_view_player (0139:79)
--                       -> _insert, _update, _delete, Bedingung woertlich
--   warmup_completions_select can_view_player (0144:89)-> selbst oder lesbare_spieler()
--   warmup_completions_write  for all, wie topup (0139:88)
--                       -> _insert, _update, _delete, Bedingung woertlich
--   sel_select    can_view_player (0009:47)             -> selbst oder lesbare_spieler()
--   exset_select  can_view_player (0023:24)             -> selbst oder lesbare_spieler()
--   notes_select  can_view_player (0007:142)            -> selbst oder lesbare_spieler()
--   pain_reports_select player_id = auth.uid() or can_view_player (0078:165)
--                                                       -> selbst oder lesbare_spieler()
--   Alle uebrigen Regeln bleiben, wie sie sind. pain_reports bekommt KEINE
--   Loeschregel: Es gab nie eine, und eine „vervollstaendigende“ gaebe Athleten
--   und Physios das Loeschen von Gesundheitsdaten (Planpruefung F11).
--   Lesen geht niemandem verloren: Die Schreibbedingung `is_admin() and
--   can_view_player(player_id)` liegt in der Lesebedingung can_view_player.
--   lesbare_spieler() enthaelt das eigene Konto; „player_id = (select
--   auth.uid())“ steht trotzdem davor, damit der Athlet nach einem
--   Indexzugriff fertig ist (wie 0153).
--
-- GEPRUEFT (lokal, Demo-Daten, 27.12.2026): scripts/sicherheit/messwerte-rechte.mjs,
-- erweitert um die sechs Tabellen: 14 Rollen (anon eingeschlossen), 15 Tabellen, 210 Lesemengen und
-- 15 660 Schreibproben vorher und nachher gleich (0 Abweichungen), auch mit
-- allen Zugaengen abgelaufen. Gegenprobe mit absichtlich zu weiter Leseregel
-- auf topup_runs: rot (10 Konten sehen eine Zeile mehr). Zeiten mit erzeugten
-- Zeilen (zurueckgerollt, 15 006 topup_runs, 29 930 warmup_completions),
-- Median aus 5 Laeufen: topup_runs, Fenster der Mannschaft wie
-- lib/loadData.ts:174, 1 000 Zeilen, als Athletiktrainer 456,5 -> 6,4 ms;
-- `select *` je Tabelle vorher 253,5 bis 4 737,8 ms, nachher 1,3 bis 5,3 ms.
-- Vorher stand in jedem Plan eine can_-Funktion im Filter, nachher in keinem.
-- Lokale Zeiten vergleichen zwei Staende, sie sagen nichts ueber die echte
-- Datenbank.
--
-- VORAUSSETZUNG: 0138 (lesbare_spieler). Im Fahrplan laeuft 0154 nach 0153 und
-- VOR 0155 (Rechte von anon).
--
-- SELBSTPRUEFUNGEN, beide brechen die GANZE Migration ab, nichts wird geaendert:
--   1. lesbare_spieler() stimmt mit can_view_player ueberein, je Konto ueber
--      alle Profile, das eigene eingeschlossen. Konten wie in 0153: alle
--      Betreuer, je Mannschaft der Vertreter (kleinste id, auch ohne
--      Mannschaft), jedes Konto mit angenommener Freundschaft, 20 Athleten nach
--      md5(id). Gibt es Profile, aber kein geprueftes Konto: Abbruch. Ohne
--      Profile (frische Datenbank, CI, lokaler Reset): Hinweis, weiter.
--   2. Regelvergleich: Die Regeln der sechs Tabellen muessen Regel fuer Regel
--      dem Stand VOR oder dem Stand NACH 0154 entsprechen (Text aus pg_policies,
--      Postgres 17.6 lokal). Vorher -> einspielen, nachher -> „schon
--      eingespielt“, alles andere -> Abbruch mit Tabelle und Regeltext.
--
-- DAUER: lokal (Demo-Daten, 28 Konten, 86 Profile) dauerte ein ganzer Lauf
-- mit Selbstpruefung 433 bis 467 ms, gemessen mit docker exec drumherum, drei
-- Laeufe. Wie lange es mit HGs Daten dauert, ist ungeprueft; die Pruefung
-- waechst mit Konten mal Profilen.
--
-- Aendert keine Daten. Ein zweiter Lauf aendert nichts. Kein Code noetig; die
-- Reihenfolge zum Code ist frei.
--
-- VORHER laufen lassen (aendert nichts):
--   select
--     (select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
--       where n.nspname = 'public' and p.proname = 'lesbare_spieler') as lesbare_spieler,
--     (select count(*) from pg_policies where schemaname = 'public'
--       and tablename in ('topup_runs', 'warmup_completions', 'exercise_selections',
--                         'exercise_settings', 'training_notes', 'pain_reports')) as regeln,
--     (select count(*) from pg_policies where schemaname = 'public' and cmd = 'ALL'
--       and tablename in ('topup_runs', 'warmup_completions', 'exercise_selections',
--                         'exercise_settings', 'training_notes', 'pain_reports')) as regeln_for_all,
--     (select count(*) from pg_policies where schemaname = 'public' and cmd = 'DELETE'
--       and tablename = 'pain_reports') as pain_loeschregeln,
--     (select count(*) from pg_policies where schemaname = 'public' and position('lesbare_spieler' in qual) > 0
--       and tablename in ('topup_runs', 'warmup_completions', 'exercise_selections',
--                         'exercise_settings', 'training_notes', 'pain_reports')) as regeln_je_abfrage;
--
--   Soll VORHER:  lesbare_spieler 1 | regeln 19 | regeln_for_all 2 | pain_loeschregeln 0 | regeln_je_abfrage 0
--   Soll NACHHER: lesbare_spieler 1 | regeln 23 | regeln_for_all 0 | pain_loeschregeln 0 | regeln_je_abfrage 6
--   Ist lesbare_spieler nicht 1: zuerst 0138 einspielen.
--
-- WANN: in einer ruhigen Minute, nicht waehrend eines Trainings. Kommt „lock
-- timeout“ oder „deadlock detected“, wurde nichts geaendert: noch einmal
-- ausfuehren.
--
-- RUECKWEG: supabase/rueckweg/0154_rueckweg.sql (stellt die 19 Regeln von
-- heute woertlich wieder her, auch die beiden `for all`).
-- ============================================================

-- (begin entfernt)

-- Der Regelvergleich vergleicht Text aus pg_policies, und der haengt am
-- search_path der Sitzung (0153, critical r1 F5).
set local search_path = public;

-- ---------- 1. Selbstpruefung AUF DIESER Datenbank ----------
do $pruefung$
declare
  k record;
  f_sicht int;
  konten int := 0;
begin
  -- Kontenauswahl wie 0153 (dort begruendet): Vertreter je Mannschaft und
  -- Freundeskonten, sonst bleibt die Pruefung gegen eine falsch behandelte
  -- eigene Zeile gruen.
  for k in
    (select id from public.profiles where role::text <> 'player')
    union
    (select v.id from (select distinct on (p.team_id) p.team_id, p.id from public.profiles p order by p.team_id, p.id) v)
    union
    (select requester_id from public.friendships where status = 'accepted')
    union
    (select addressee_id from public.friendships where status = 'accepted')
    union
    (select id from public.profiles where role::text = 'player' order by md5(id::text) limit 20)
  loop
    perform set_config('request.jwt.claim.sub', k.id::text, true);
    perform set_config('request.jwt.claims', json_build_object('sub', k.id, 'role', 'authenticated')::text, true);
    with soll as materialized (
      select p.id, public.can_view_player(p.id) as sicht from public.profiles p
    ),
    ist as materialized (select x as id from public.lesbare_spieler() x)
    select count(*) filter (where s.sicht is distinct from (s.id in (select id from ist)))
      into f_sicht
    from soll s;
    if f_sicht > 0 then
      raise exception '0154 abgebrochen: Konto % saehe anders als bisher: lesbare_spieler weicht bei % Athleten von can_view_player ab. Nichts wurde geaendert.',
        k.id, f_sicht;
    end if;
    konten := konten + 1;
  end loop;
  perform set_config('request.jwt.claim.sub', '', true);
  perform set_config('request.jwt.claims', '', true);
  if konten = 0 then
    if exists (select 1 from public.profiles) then
      raise exception '0154 abgebrochen: Selbstpruefung ohne ein einziges Konto, obwohl es Profile gibt. Nichts wurde geaendert.';
    end if;
    raise notice '0154: keine Profile, die Selbstpruefung hat nichts zu pruefen.';
  else
    raise notice '0154: Selbstpruefung, % Konten geprueft, keine Abweichung.', konten;
  end if;
end
$pruefung$;

-- ---------- 2. Sperren ----------
set local lock_timeout = '5s';
lock table public.topup_runs, public.warmup_completions, public.exercise_selections,
  public.exercise_settings, public.training_notes, public.pain_reports
  in access exclusive mode;

-- ---------- 3. Regelvergleich, dann die Regeln ----------
do $regeln$
declare
  tabellen text[] := array['topup_runs', 'warmup_completions', 'exercise_selections',
                           'exercise_settings', 'training_notes', 'pain_reports'];
  -- Je Regel: Tabelle|Name|Befehl|permissive|Rollen|using|with check, wie pg_policies sie zeigt.
  soll_vorher text[] := array[
    'exercise_selections|sel_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'exercise_selections|sel_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_selections|sel_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'exercise_selections|sel_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_settings|exset_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'exercise_settings|exset_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_settings|exset_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'exercise_settings|exset_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'pain_reports|pain_reports_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_treat_player(player_id))',
    'pain_reports|pain_reports_select|SELECT|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_view_player(player_id))|',
    'pain_reports|pain_reports_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_treat_player(player_id))|((player_id = auth.uid()) OR can_treat_player(player_id))',
    'topup_runs|topup_runs_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'topup_runs|topup_runs_write|ALL|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|(is_admin() AND can_view_player(player_id))',
    'training_notes|notes_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'training_notes|notes_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'training_notes|notes_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'training_notes|notes_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'warmup_completions|warmup_completions_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'warmup_completions|warmup_completions_write|ALL|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|(is_admin() AND can_view_player(player_id))'
  ];
  soll_nachher text[] := array[
    'exercise_selections|sel_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'exercise_selections|sel_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_selections|sel_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'exercise_selections|sel_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_settings|exset_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'exercise_settings|exset_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_settings|exset_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'exercise_settings|exset_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'pain_reports|pain_reports_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_treat_player(player_id))',
    'pain_reports|pain_reports_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'pain_reports|pain_reports_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_treat_player(player_id))|((player_id = auth.uid()) OR can_treat_player(player_id))',
    'topup_runs|topup_runs_delete|DELETE|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|',
    'topup_runs|topup_runs_insert|INSERT|PERMISSIVE|{public}||(is_admin() AND can_view_player(player_id))',
    'topup_runs|topup_runs_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'topup_runs|topup_runs_update|UPDATE|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|(is_admin() AND can_view_player(player_id))',
    'training_notes|notes_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'training_notes|notes_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'training_notes|notes_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'training_notes|notes_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'warmup_completions|warmup_completions_delete|DELETE|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|',
    'warmup_completions|warmup_completions_insert|INSERT|PERMISSIVE|{public}||(is_admin() AND can_view_player(player_id))',
    'warmup_completions|warmup_completions_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'warmup_completions|warmup_completions_update|UPDATE|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|(is_admin() AND can_view_player(player_id))'
  ];
  tab text;
  ist text[];
  sv text[];
  sn text[];
  stand_je text[] := '{}';
  meldung text := '';
begin
  foreach tab in array tabellen loop
    ist := array(
      select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
             || coalesce(qual, '') || '|' || coalesce(with_check, '')
      from pg_policies where schemaname = 'public' and tablename = tab);
    sv := array(select x from unnest(soll_vorher) x where split_part(x, '|', 1) = tab);
    sn := array(select x from unnest(soll_nachher) x where split_part(x, '|', 1) = tab);
    if ist @> sv and sv @> ist then
      stand_je := stand_je || ('vorher:' || tab);
    elsif ist @> sn and sn @> ist then
      stand_je := stand_je || ('nachher:' || tab);
    else
      meldung := meldung || format(E'\n  %s: unerwartet %s; fehlt gegenueber vorher %s; fehlt gegenueber nachher %s',
        tab,
        coalesce((select string_agg(x, ' ; ') from unnest(ist) x where x <> all(sv) and x <> all(sn)), '-'),
        coalesce((select string_agg(split_part(x, '|', 2), ', ') from unnest(sv) x where x <> all(ist)), '-'),
        coalesce((select string_agg(split_part(x, '|', 2), ', ') from unnest(sn) x where x <> all(ist)), '-'));
    end if;
  end loop;

  if meldung <> '' then
    raise exception '0154 abgebrochen: Die Regeln entsprechen weder dem Stand vor noch dem nach 0154. Nichts wurde geaendert.%', meldung;
  end if;
  if (select count(*) from unnest(stand_je) x where x like 'nachher:%') = array_length(tabellen, 1) then
    raise notice '0154 ist schon eingespielt: Regeln wie nach 0154, nichts geaendert.';
    return;
  end if;
  if (select count(*) from unnest(stand_je) x where x like 'vorher:%') <> array_length(tabellen, 1) then
    raise exception '0154 abgebrochen: gemischter Stand (%). Nichts wurde geaendert.', array_to_string(stand_je, ', ');
  end if;

  -- ---------- Leseregeln ----------
  drop policy topup_runs_select on public.topup_runs;
  create policy topup_runs_select on public.topup_runs for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy warmup_completions_select on public.warmup_completions;
  create policy warmup_completions_select on public.warmup_completions for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy sel_select on public.exercise_selections;
  create policy sel_select on public.exercise_selections for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy exset_select on public.exercise_settings;
  create policy exset_select on public.exercise_settings for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy notes_select on public.training_notes;
  create policy notes_select on public.training_notes for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy pain_reports_select on public.pain_reports;
  create policy pain_reports_select on public.pain_reports for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );

  -- ---------- Schreibregeln `for all`: nur noch beim Schreiben, Bedingung woertlich ----------
  drop policy topup_runs_write on public.topup_runs;
  create policy topup_runs_insert on public.topup_runs for insert
    with check (public.is_admin() and public.can_view_player(player_id));
  create policy topup_runs_update on public.topup_runs for update
    using (public.is_admin() and public.can_view_player(player_id))
    with check (public.is_admin() and public.can_view_player(player_id));
  create policy topup_runs_delete on public.topup_runs for delete
    using (public.is_admin() and public.can_view_player(player_id));

  drop policy warmup_completions_write on public.warmup_completions;
  create policy warmup_completions_insert on public.warmup_completions for insert
    with check (public.is_admin() and public.can_view_player(player_id));
  create policy warmup_completions_update on public.warmup_completions for update
    using (public.is_admin() and public.can_view_player(player_id))
    with check (public.is_admin() and public.can_view_player(player_id));
  create policy warmup_completions_delete on public.warmup_completions for delete
    using (public.is_admin() and public.can_view_player(player_id));

  raise notice '0154: Regeln der sechs Tabellen umgestellt.';
end
$regeln$;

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

\echo '=== 0154_leserechte_trainingstabellen.sql'
-- ============================================================
-- Migration 0154: Leserechte von sechs Trainingstabellen einmal je Abfrage
-- ============================================================
-- ANLASS (ath-pz7.17, ath-dtd teilweise): Die Leseregeln von topup_runs,
-- warmup_completions, exercise_selections, exercise_settings, training_notes
-- und pain_reports fragen can_view_player JE ZEILE. Die Tabellen wachsen mit
-- jeder Trainingswoche. topup_runs und warmup_completions haben dazu eine
-- Schreibregel `for all`, die auch beim Lesen gilt und is_admin() je Zeile
-- fragt (fehlerarchiv v2.0.2). Muster: 0138, 0153.
--
-- WAS SICH AENDERT: nur, WIE OFT gefragt wird. Wer was darf, entscheidet
-- weiter can_view_player (ueber lesbare_spieler(), 0138).
--   Regel von heute (Datei:Zeile)                     -> Zielregel
--   topup_runs_select   can_view_player (0144:84)      -> selbst oder lesbare_spieler()
--   topup_runs_write    for all, is_admin() and can_view_player (0139:79)
--                       -> _insert, _update, _delete, Bedingung woertlich
--   warmup_completions_select can_view_player (0144:89)-> selbst oder lesbare_spieler()
--   warmup_completions_write  for all, wie topup (0139:88)
--                       -> _insert, _update, _delete, Bedingung woertlich
--   sel_select    can_view_player (0009:47)             -> selbst oder lesbare_spieler()
--   exset_select  can_view_player (0023:24)             -> selbst oder lesbare_spieler()
--   notes_select  can_view_player (0007:142)            -> selbst oder lesbare_spieler()
--   pain_reports_select player_id = auth.uid() or can_view_player (0078:165)
--                                                       -> selbst oder lesbare_spieler()
--   Alle uebrigen Regeln bleiben, wie sie sind. pain_reports bekommt KEINE
--   Loeschregel: Es gab nie eine, und eine „vervollstaendigende“ gaebe Athleten
--   und Physios das Loeschen von Gesundheitsdaten (Planpruefung F11).
--   Lesen geht niemandem verloren: Die Schreibbedingung `is_admin() and
--   can_view_player(player_id)` liegt in der Lesebedingung can_view_player.
--   lesbare_spieler() enthaelt das eigene Konto; „player_id = (select
--   auth.uid())“ steht trotzdem davor, damit der Athlet nach einem
--   Indexzugriff fertig ist (wie 0153).
--
-- GEPRUEFT (lokal, Demo-Daten, 27.12.2026): scripts/sicherheit/messwerte-rechte.mjs,
-- erweitert um die sechs Tabellen: 14 Rollen (anon eingeschlossen), 15 Tabellen, 210 Lesemengen und
-- 15 660 Schreibproben vorher und nachher gleich (0 Abweichungen), auch mit
-- allen Zugaengen abgelaufen. Gegenprobe mit absichtlich zu weiter Leseregel
-- auf topup_runs: rot (10 Konten sehen eine Zeile mehr). Zeiten mit erzeugten
-- Zeilen (zurueckgerollt, 15 006 topup_runs, 29 930 warmup_completions),
-- Median aus 5 Laeufen: topup_runs, Fenster der Mannschaft wie
-- lib/loadData.ts:174, 1 000 Zeilen, als Athletiktrainer 456,5 -> 6,4 ms;
-- `select *` je Tabelle vorher 253,5 bis 4 737,8 ms, nachher 1,3 bis 5,3 ms.
-- Vorher stand in jedem Plan eine can_-Funktion im Filter, nachher in keinem.
-- Lokale Zeiten vergleichen zwei Staende, sie sagen nichts ueber die echte
-- Datenbank.
--
-- VORAUSSETZUNG: 0138 (lesbare_spieler). Im Fahrplan laeuft 0154 nach 0153 und
-- VOR 0155 (Rechte von anon).
--
-- SELBSTPRUEFUNGEN, beide brechen die GANZE Migration ab, nichts wird geaendert:
--   1. lesbare_spieler() stimmt mit can_view_player ueberein, je Konto ueber
--      alle Profile, das eigene eingeschlossen. Konten wie in 0153: alle
--      Betreuer, je Mannschaft der Vertreter (kleinste id, auch ohne
--      Mannschaft), jedes Konto mit angenommener Freundschaft, 20 Athleten nach
--      md5(id). Gibt es Profile, aber kein geprueftes Konto: Abbruch. Ohne
--      Profile (frische Datenbank, CI, lokaler Reset): Hinweis, weiter.
--   2. Regelvergleich: Die Regeln der sechs Tabellen muessen Regel fuer Regel
--      dem Stand VOR oder dem Stand NACH 0154 entsprechen (Text aus pg_policies,
--      Postgres 17.6 lokal). Vorher -> einspielen, nachher -> „schon
--      eingespielt“, alles andere -> Abbruch mit Tabelle und Regeltext.
--
-- DAUER: lokal (Demo-Daten, 28 Konten, 86 Profile) dauerte ein ganzer Lauf
-- mit Selbstpruefung 433 bis 467 ms, gemessen mit docker exec drumherum, drei
-- Laeufe. Wie lange es mit HGs Daten dauert, ist ungeprueft; die Pruefung
-- waechst mit Konten mal Profilen.
--
-- Aendert keine Daten. Ein zweiter Lauf aendert nichts. Kein Code noetig; die
-- Reihenfolge zum Code ist frei.
--
-- VORHER laufen lassen (aendert nichts):
--   select
--     (select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
--       where n.nspname = 'public' and p.proname = 'lesbare_spieler') as lesbare_spieler,
--     (select count(*) from pg_policies where schemaname = 'public'
--       and tablename in ('topup_runs', 'warmup_completions', 'exercise_selections',
--                         'exercise_settings', 'training_notes', 'pain_reports')) as regeln,
--     (select count(*) from pg_policies where schemaname = 'public' and cmd = 'ALL'
--       and tablename in ('topup_runs', 'warmup_completions', 'exercise_selections',
--                         'exercise_settings', 'training_notes', 'pain_reports')) as regeln_for_all,
--     (select count(*) from pg_policies where schemaname = 'public' and cmd = 'DELETE'
--       and tablename = 'pain_reports') as pain_loeschregeln,
--     (select count(*) from pg_policies where schemaname = 'public' and position('lesbare_spieler' in qual) > 0
--       and tablename in ('topup_runs', 'warmup_completions', 'exercise_selections',
--                         'exercise_settings', 'training_notes', 'pain_reports')) as regeln_je_abfrage;
--
--   Soll VORHER:  lesbare_spieler 1 | regeln 19 | regeln_for_all 2 | pain_loeschregeln 0 | regeln_je_abfrage 0
--   Soll NACHHER: lesbare_spieler 1 | regeln 23 | regeln_for_all 0 | pain_loeschregeln 0 | regeln_je_abfrage 6
--   Ist lesbare_spieler nicht 1: zuerst 0138 einspielen.
--
-- WANN: in einer ruhigen Minute, nicht waehrend eines Trainings. Kommt „lock
-- timeout“ oder „deadlock detected“, wurde nichts geaendert: noch einmal
-- ausfuehren.
--
-- RUECKWEG: supabase/rueckweg/0154_rueckweg.sql (stellt die 19 Regeln von
-- heute woertlich wieder her, auch die beiden `for all`).
-- ============================================================

-- (begin entfernt)

-- Der Regelvergleich vergleicht Text aus pg_policies, und der haengt am
-- search_path der Sitzung (0153, critical r1 F5).
set local search_path = public;

-- ---------- 1. Selbstpruefung AUF DIESER Datenbank ----------
do $pruefung$
declare
  k record;
  f_sicht int;
  konten int := 0;
begin
  -- Kontenauswahl wie 0153 (dort begruendet): Vertreter je Mannschaft und
  -- Freundeskonten, sonst bleibt die Pruefung gegen eine falsch behandelte
  -- eigene Zeile gruen.
  for k in
    (select id from public.profiles where role::text <> 'player')
    union
    (select v.id from (select distinct on (p.team_id) p.team_id, p.id from public.profiles p order by p.team_id, p.id) v)
    union
    (select requester_id from public.friendships where status = 'accepted')
    union
    (select addressee_id from public.friendships where status = 'accepted')
    union
    (select id from public.profiles where role::text = 'player' order by md5(id::text) limit 20)
  loop
    perform set_config('request.jwt.claim.sub', k.id::text, true);
    perform set_config('request.jwt.claims', json_build_object('sub', k.id, 'role', 'authenticated')::text, true);
    with soll as materialized (
      select p.id, public.can_view_player(p.id) as sicht from public.profiles p
    ),
    ist as materialized (select x as id from public.lesbare_spieler() x)
    select count(*) filter (where s.sicht is distinct from (s.id in (select id from ist)))
      into f_sicht
    from soll s;
    if f_sicht > 0 then
      raise exception '0154 abgebrochen: Konto % saehe anders als bisher: lesbare_spieler weicht bei % Athleten von can_view_player ab. Nichts wurde geaendert.',
        k.id, f_sicht;
    end if;
    konten := konten + 1;
  end loop;
  perform set_config('request.jwt.claim.sub', '', true);
  perform set_config('request.jwt.claims', '', true);
  if konten = 0 then
    if exists (select 1 from public.profiles) then
      raise exception '0154 abgebrochen: Selbstpruefung ohne ein einziges Konto, obwohl es Profile gibt. Nichts wurde geaendert.';
    end if;
    raise notice '0154: keine Profile, die Selbstpruefung hat nichts zu pruefen.';
  else
    raise notice '0154: Selbstpruefung, % Konten geprueft, keine Abweichung.', konten;
  end if;
end
$pruefung$;

-- ---------- 2. Sperren ----------
set local lock_timeout = '5s';
lock table public.topup_runs, public.warmup_completions, public.exercise_selections,
  public.exercise_settings, public.training_notes, public.pain_reports
  in access exclusive mode;

-- ---------- 3. Regelvergleich, dann die Regeln ----------
do $regeln$
declare
  tabellen text[] := array['topup_runs', 'warmup_completions', 'exercise_selections',
                           'exercise_settings', 'training_notes', 'pain_reports'];
  -- Je Regel: Tabelle|Name|Befehl|permissive|Rollen|using|with check, wie pg_policies sie zeigt.
  soll_vorher text[] := array[
    'exercise_selections|sel_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'exercise_selections|sel_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_selections|sel_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'exercise_selections|sel_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_settings|exset_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'exercise_settings|exset_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_settings|exset_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'exercise_settings|exset_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'pain_reports|pain_reports_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_treat_player(player_id))',
    'pain_reports|pain_reports_select|SELECT|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_view_player(player_id))|',
    'pain_reports|pain_reports_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_treat_player(player_id))|((player_id = auth.uid()) OR can_treat_player(player_id))',
    'topup_runs|topup_runs_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'topup_runs|topup_runs_write|ALL|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|(is_admin() AND can_view_player(player_id))',
    'training_notes|notes_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'training_notes|notes_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'training_notes|notes_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'training_notes|notes_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'warmup_completions|warmup_completions_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'warmup_completions|warmup_completions_write|ALL|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|(is_admin() AND can_view_player(player_id))'
  ];
  soll_nachher text[] := array[
    'exercise_selections|sel_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'exercise_selections|sel_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_selections|sel_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'exercise_selections|sel_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_settings|exset_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'exercise_settings|exset_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_settings|exset_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'exercise_settings|exset_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'pain_reports|pain_reports_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_treat_player(player_id))',
    'pain_reports|pain_reports_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'pain_reports|pain_reports_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_treat_player(player_id))|((player_id = auth.uid()) OR can_treat_player(player_id))',
    'topup_runs|topup_runs_delete|DELETE|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|',
    'topup_runs|topup_runs_insert|INSERT|PERMISSIVE|{public}||(is_admin() AND can_view_player(player_id))',
    'topup_runs|topup_runs_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'topup_runs|topup_runs_update|UPDATE|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|(is_admin() AND can_view_player(player_id))',
    'training_notes|notes_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'training_notes|notes_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'training_notes|notes_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'training_notes|notes_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'warmup_completions|warmup_completions_delete|DELETE|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|',
    'warmup_completions|warmup_completions_insert|INSERT|PERMISSIVE|{public}||(is_admin() AND can_view_player(player_id))',
    'warmup_completions|warmup_completions_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'warmup_completions|warmup_completions_update|UPDATE|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|(is_admin() AND can_view_player(player_id))'
  ];
  tab text;
  ist text[];
  sv text[];
  sn text[];
  stand_je text[] := '{}';
  meldung text := '';
begin
  foreach tab in array tabellen loop
    ist := array(
      select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
             || coalesce(qual, '') || '|' || coalesce(with_check, '')
      from pg_policies where schemaname = 'public' and tablename = tab);
    sv := array(select x from unnest(soll_vorher) x where split_part(x, '|', 1) = tab);
    sn := array(select x from unnest(soll_nachher) x where split_part(x, '|', 1) = tab);
    if ist @> sv and sv @> ist then
      stand_je := stand_je || ('vorher:' || tab);
    elsif ist @> sn and sn @> ist then
      stand_je := stand_je || ('nachher:' || tab);
    else
      meldung := meldung || format(E'\n  %s: unerwartet %s; fehlt gegenueber vorher %s; fehlt gegenueber nachher %s',
        tab,
        coalesce((select string_agg(x, ' ; ') from unnest(ist) x where x <> all(sv) and x <> all(sn)), '-'),
        coalesce((select string_agg(split_part(x, '|', 2), ', ') from unnest(sv) x where x <> all(ist)), '-'),
        coalesce((select string_agg(split_part(x, '|', 2), ', ') from unnest(sn) x where x <> all(ist)), '-'));
    end if;
  end loop;

  if meldung <> '' then
    raise exception '0154 abgebrochen: Die Regeln entsprechen weder dem Stand vor noch dem nach 0154. Nichts wurde geaendert.%', meldung;
  end if;
  if (select count(*) from unnest(stand_je) x where x like 'nachher:%') = array_length(tabellen, 1) then
    raise notice '0154 ist schon eingespielt: Regeln wie nach 0154, nichts geaendert.';
    return;
  end if;
  if (select count(*) from unnest(stand_je) x where x like 'vorher:%') <> array_length(tabellen, 1) then
    raise exception '0154 abgebrochen: gemischter Stand (%). Nichts wurde geaendert.', array_to_string(stand_je, ', ');
  end if;

  -- ---------- Leseregeln ----------
  drop policy topup_runs_select on public.topup_runs;
  create policy topup_runs_select on public.topup_runs for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy warmup_completions_select on public.warmup_completions;
  create policy warmup_completions_select on public.warmup_completions for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy sel_select on public.exercise_selections;
  create policy sel_select on public.exercise_selections for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy exset_select on public.exercise_settings;
  create policy exset_select on public.exercise_settings for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy notes_select on public.training_notes;
  create policy notes_select on public.training_notes for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy pain_reports_select on public.pain_reports;
  create policy pain_reports_select on public.pain_reports for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );

  -- ---------- Schreibregeln `for all`: nur noch beim Schreiben, Bedingung woertlich ----------
  drop policy topup_runs_write on public.topup_runs;
  create policy topup_runs_insert on public.topup_runs for insert
    with check (public.is_admin() and public.can_view_player(player_id));
  create policy topup_runs_update on public.topup_runs for update
    using (public.is_admin() and public.can_view_player(player_id))
    with check (public.is_admin() and public.can_view_player(player_id));
  create policy topup_runs_delete on public.topup_runs for delete
    using (public.is_admin() and public.can_view_player(player_id));

  drop policy warmup_completions_write on public.warmup_completions;
  create policy warmup_completions_insert on public.warmup_completions for insert
    with check (public.is_admin() and public.can_view_player(player_id));
  create policy warmup_completions_update on public.warmup_completions for update
    using (public.is_admin() and public.can_view_player(player_id))
    with check (public.is_admin() and public.can_view_player(player_id));
  create policy warmup_completions_delete on public.warmup_completions for delete
    using (public.is_admin() and public.can_view_player(player_id));

  raise notice '0154: Regeln der sechs Tabellen umgestellt.';
end
$regeln$;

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
\echo '=== 0154_rueckweg.sql'
-- Rueckweg zu 0154: die Leseregeln der sechs Trainingstabellen und die beiden
-- Schreibregeln `for all` wie vor der Migration, woertlich (Stand lokal aus
-- pg_policies, 27.12.2026; Quellen 0144:84/89, 0139:79/88, 0009:47, 0023:24,
-- 0007:142, 0078:165). Darf zweimal laufen. Die uebrigen Regeln der Tabellen
-- fasst 0154 nicht an, dieser Rueckweg auch nicht. pain_reports hat danach wie
-- vorher keine Loeschregel.
-- Kontrolle danach: die VORHER-Abfrage aus 0154 -> regeln 19, regeln_for_all 2,
-- pain_loeschregeln 0, regeln_je_abfrage 0. 0154 ist danach erneut einspielbar.
-- (begin entfernt)
set local lock_timeout = '5s';
lock table public.topup_runs, public.warmup_completions, public.exercise_selections,
  public.exercise_settings, public.training_notes, public.pain_reports
  in access exclusive mode;

drop policy if exists topup_runs_select on public.topup_runs;
create policy topup_runs_select on public.topup_runs for select using (public.can_view_player(player_id));
drop policy if exists warmup_completions_select on public.warmup_completions;
create policy warmup_completions_select on public.warmup_completions for select using (public.can_view_player(player_id));
drop policy if exists sel_select on public.exercise_selections;
create policy sel_select on public.exercise_selections for select using (public.can_view_player(player_id));
drop policy if exists exset_select on public.exercise_settings;
create policy exset_select on public.exercise_settings for select using (public.can_view_player(player_id));
drop policy if exists notes_select on public.training_notes;
create policy notes_select on public.training_notes for select using (public.can_view_player(player_id));
drop policy if exists pain_reports_select on public.pain_reports;
create policy pain_reports_select on public.pain_reports for select using (player_id = auth.uid() or public.can_view_player(player_id));

drop policy if exists topup_runs_insert on public.topup_runs; drop policy if exists topup_runs_update on public.topup_runs; drop policy if exists topup_runs_delete on public.topup_runs; drop policy if exists topup_runs_write on public.topup_runs;
create policy topup_runs_write on public.topup_runs for all
  using (public.is_admin() and public.can_view_player(player_id))
  with check (public.is_admin() and public.can_view_player(player_id));
drop policy if exists warmup_completions_insert on public.warmup_completions; drop policy if exists warmup_completions_update on public.warmup_completions; drop policy if exists warmup_completions_delete on public.warmup_completions; drop policy if exists warmup_completions_write on public.warmup_completions;
create policy warmup_completions_write on public.warmup_completions for all
  using (public.is_admin() and public.can_view_player(player_id))
  with check (public.is_admin() and public.can_view_player(player_id));
-- (commit entfernt)

\echo '=== ABBRUCH-PROBE 0154_leserechte_trainingstabellen.sql'
savepoint abbruch_3;
\set ON_ERROR_STOP 0
-- ============================================================
-- Migration 0154: Leserechte von sechs Trainingstabellen einmal je Abfrage
-- ============================================================
-- ANLASS (ath-pz7.17, ath-dtd teilweise): Die Leseregeln von topup_runs,
-- warmup_completions, exercise_selections, exercise_settings, training_notes
-- und pain_reports fragen can_view_player JE ZEILE. Die Tabellen wachsen mit
-- jeder Trainingswoche. topup_runs und warmup_completions haben dazu eine
-- Schreibregel `for all`, die auch beim Lesen gilt und is_admin() je Zeile
-- fragt (fehlerarchiv v2.0.2). Muster: 0138, 0153.
--
-- WAS SICH AENDERT: nur, WIE OFT gefragt wird. Wer was darf, entscheidet
-- weiter can_view_player (ueber lesbare_spieler(), 0138).
--   Regel von heute (Datei:Zeile)                     -> Zielregel
--   topup_runs_select   can_view_player (0144:84)      -> selbst oder lesbare_spieler()
--   topup_runs_write    for all, is_admin() and can_view_player (0139:79)
--                       -> _insert, _update, _delete, Bedingung woertlich
--   warmup_completions_select can_view_player (0144:89)-> selbst oder lesbare_spieler()
--   warmup_completions_write  for all, wie topup (0139:88)
--                       -> _insert, _update, _delete, Bedingung woertlich
--   sel_select    can_view_player (0009:47)             -> selbst oder lesbare_spieler()
--   exset_select  can_view_player (0023:24)             -> selbst oder lesbare_spieler()
--   notes_select  can_view_player (0007:142)            -> selbst oder lesbare_spieler()
--   pain_reports_select player_id = auth.uid() or can_view_player (0078:165)
--                                                       -> selbst oder lesbare_spieler()
--   Alle uebrigen Regeln bleiben, wie sie sind. pain_reports bekommt KEINE
--   Loeschregel: Es gab nie eine, und eine „vervollstaendigende“ gaebe Athleten
--   und Physios das Loeschen von Gesundheitsdaten (Planpruefung F11).
--   Lesen geht niemandem verloren: Die Schreibbedingung `is_admin() and
--   can_view_player(player_id)` liegt in der Lesebedingung can_view_player.
--   lesbare_spieler() enthaelt das eigene Konto; „player_id = (select
--   auth.uid())“ steht trotzdem davor, damit der Athlet nach einem
--   Indexzugriff fertig ist (wie 0153).
--
-- GEPRUEFT (lokal, Demo-Daten, 27.12.2026): scripts/sicherheit/messwerte-rechte.mjs,
-- erweitert um die sechs Tabellen: 14 Rollen (anon eingeschlossen), 15 Tabellen, 210 Lesemengen und
-- 15 660 Schreibproben vorher und nachher gleich (0 Abweichungen), auch mit
-- allen Zugaengen abgelaufen. Gegenprobe mit absichtlich zu weiter Leseregel
-- auf topup_runs: rot (10 Konten sehen eine Zeile mehr). Zeiten mit erzeugten
-- Zeilen (zurueckgerollt, 15 006 topup_runs, 29 930 warmup_completions),
-- Median aus 5 Laeufen: topup_runs, Fenster der Mannschaft wie
-- lib/loadData.ts:174, 1 000 Zeilen, als Athletiktrainer 456,5 -> 6,4 ms;
-- `select *` je Tabelle vorher 253,5 bis 4 737,8 ms, nachher 1,3 bis 5,3 ms.
-- Vorher stand in jedem Plan eine can_-Funktion im Filter, nachher in keinem.
-- Lokale Zeiten vergleichen zwei Staende, sie sagen nichts ueber die echte
-- Datenbank.
--
-- VORAUSSETZUNG: 0138 (lesbare_spieler). Im Fahrplan laeuft 0154 nach 0153 und
-- VOR 0155 (Rechte von anon).
--
-- SELBSTPRUEFUNGEN, beide brechen die GANZE Migration ab, nichts wird geaendert:
--   1. lesbare_spieler() stimmt mit can_view_player ueberein, je Konto ueber
--      alle Profile, das eigene eingeschlossen. Konten wie in 0153: alle
--      Betreuer, je Mannschaft der Vertreter (kleinste id, auch ohne
--      Mannschaft), jedes Konto mit angenommener Freundschaft, 20 Athleten nach
--      md5(id). Gibt es Profile, aber kein geprueftes Konto: Abbruch. Ohne
--      Profile (frische Datenbank, CI, lokaler Reset): Hinweis, weiter.
--   2. Regelvergleich: Die Regeln der sechs Tabellen muessen Regel fuer Regel
--      dem Stand VOR oder dem Stand NACH 0154 entsprechen (Text aus pg_policies,
--      Postgres 17.6 lokal). Vorher -> einspielen, nachher -> „schon
--      eingespielt“, alles andere -> Abbruch mit Tabelle und Regeltext.
--
-- DAUER: lokal (Demo-Daten, 28 Konten, 86 Profile) dauerte ein ganzer Lauf
-- mit Selbstpruefung 433 bis 467 ms, gemessen mit docker exec drumherum, drei
-- Laeufe. Wie lange es mit HGs Daten dauert, ist ungeprueft; die Pruefung
-- waechst mit Konten mal Profilen.
--
-- Aendert keine Daten. Ein zweiter Lauf aendert nichts. Kein Code noetig; die
-- Reihenfolge zum Code ist frei.
--
-- VORHER laufen lassen (aendert nichts):
--   select
--     (select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
--       where n.nspname = 'public' and p.proname = 'lesbare_spieler') as lesbare_spieler,
--     (select count(*) from pg_policies where schemaname = 'public'
--       and tablename in ('topup_runs', 'warmup_completions', 'exercise_selections',
--                         'exercise_settings', 'training_notes', 'pain_reports')) as regeln,
--     (select count(*) from pg_policies where schemaname = 'public' and cmd = 'ALL'
--       and tablename in ('topup_runs', 'warmup_completions', 'exercise_selections',
--                         'exercise_settings', 'training_notes', 'pain_reports')) as regeln_for_all,
--     (select count(*) from pg_policies where schemaname = 'public' and cmd = 'DELETE'
--       and tablename = 'pain_reports') as pain_loeschregeln,
--     (select count(*) from pg_policies where schemaname = 'public' and position('lesbare_spieler' in qual) > 0
--       and tablename in ('topup_runs', 'warmup_completions', 'exercise_selections',
--                         'exercise_settings', 'training_notes', 'pain_reports')) as regeln_je_abfrage;
--
--   Soll VORHER:  lesbare_spieler 1 | regeln 19 | regeln_for_all 2 | pain_loeschregeln 0 | regeln_je_abfrage 0
--   Soll NACHHER: lesbare_spieler 1 | regeln 23 | regeln_for_all 0 | pain_loeschregeln 0 | regeln_je_abfrage 6
--   Ist lesbare_spieler nicht 1: zuerst 0138 einspielen.
--
-- WANN: in einer ruhigen Minute, nicht waehrend eines Trainings. Kommt „lock
-- timeout“ oder „deadlock detected“, wurde nichts geaendert: noch einmal
-- ausfuehren.
--
-- RUECKWEG: supabase/rueckweg/0154_rueckweg.sql (stellt die 19 Regeln von
-- heute woertlich wieder her, auch die beiden `for all`).
-- ============================================================

-- (begin entfernt)

-- Der Regelvergleich vergleicht Text aus pg_policies, und der haengt am
-- search_path der Sitzung (0153, critical r1 F5).
set local search_path = public;

-- ---------- 1. Selbstpruefung AUF DIESER Datenbank ----------
do $pruefung$
declare
  k record;
  f_sicht int;
  konten int := 0;
begin
  -- Kontenauswahl wie 0153 (dort begruendet): Vertreter je Mannschaft und
  -- Freundeskonten, sonst bleibt die Pruefung gegen eine falsch behandelte
  -- eigene Zeile gruen.
  for k in
    (select id from public.profiles where role::text <> 'player')
    union
    (select v.id from (select distinct on (p.team_id) p.team_id, p.id from public.profiles p order by p.team_id, p.id) v)
    union
    (select requester_id from public.friendships where status = 'accepted')
    union
    (select addressee_id from public.friendships where status = 'accepted')
    union
    (select id from public.profiles where role::text = 'player' order by md5(id::text) limit 20)
  loop
    perform set_config('request.jwt.claim.sub', k.id::text, true);
    perform set_config('request.jwt.claims', json_build_object('sub', k.id, 'role', 'authenticated')::text, true);
    with soll as materialized (
      select p.id, public.can_view_player(p.id) as sicht from public.profiles p
    ),
    ist as materialized (select x as id from public.lesbare_spieler() x)
    select count(*) filter (where s.sicht is distinct from (s.id in (select id from ist)))
      into f_sicht
    from soll s;
    if f_sicht > 0 then
      raise exception '0154 abgebrochen: Konto % saehe anders als bisher: lesbare_spieler weicht bei % Athleten von can_view_player ab. Nichts wurde geaendert.',
        k.id, f_sicht;
    end if;
    konten := konten + 1;
  end loop;
  perform set_config('request.jwt.claim.sub', '', true);
  perform set_config('request.jwt.claims', '', true);
  if konten = 0 then
    if exists (select 1 from public.profiles) then
      raise exception '0154 abgebrochen: Selbstpruefung ohne ein einziges Konto, obwohl es Profile gibt. Nichts wurde geaendert.';
    end if;
    raise notice '0154: keine Profile, die Selbstpruefung hat nichts zu pruefen.';
  else
    raise notice '0154: Selbstpruefung, % Konten geprueft, keine Abweichung.', konten;
  end if;
end
$pruefung$;

-- ---------- 2. Sperren ----------
set local lock_timeout = '5s';
lock table public.topup_runs, public.warmup_completions, public.exercise_selections,
  public.exercise_settings, public.training_notes, public.pain_reports
  in access exclusive mode;

-- ---------- 3. Regelvergleich, dann die Regeln ----------
do $regeln$
declare
  tabellen text[] := array['topup_runs', 'warmup_completions', 'exercise_selections',
                           'exercise_settings', 'training_notes', 'pain_reports'];
  -- Je Regel: Tabelle|Name|Befehl|permissive|Rollen|using|with check, wie pg_policies sie zeigt.
  soll_vorher text[] := array[
    'exercise_selections|sel_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'exercise_selections|sel_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_selections|sel_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'exercise_selections|sel_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_settings|exset_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'exercise_settings|exset_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_settings|exset_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'exercise_settings|exset_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'pain_reports|pain_reports_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_treat_player(player_id))',
    'pain_reports|pain_reports_select|SELECT|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_view_player(player_id))|',
    'pain_reports|pain_reports_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_treat_player(player_id))|((player_id = auth.uid()) OR can_treat_player(player_id))',
    'topup_runs|topup_runs_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'topup_runs|topup_runs_write|ALL|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|(is_admin() AND can_view_player(player_id))',
    'training_notes|notes_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'training_notes|notes_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'training_notes|notes_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'training_notes|notes_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'warmup_completions|warmup_completions_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'warmup_completions|warmup_completions_write|ALL|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|(is_admin() AND can_view_player(player_id))'
  ];
  soll_nachher text[] := array[
    'exercise_selections|sel_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'exercise_selections|sel_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_selections|sel_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'exercise_selections|sel_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_settings|exset_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'exercise_settings|exset_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_settings|exset_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'exercise_settings|exset_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'pain_reports|pain_reports_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_treat_player(player_id))',
    'pain_reports|pain_reports_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'pain_reports|pain_reports_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_treat_player(player_id))|((player_id = auth.uid()) OR can_treat_player(player_id))',
    'topup_runs|topup_runs_delete|DELETE|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|',
    'topup_runs|topup_runs_insert|INSERT|PERMISSIVE|{public}||(is_admin() AND can_view_player(player_id))',
    'topup_runs|topup_runs_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'topup_runs|topup_runs_update|UPDATE|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|(is_admin() AND can_view_player(player_id))',
    'training_notes|notes_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'training_notes|notes_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'training_notes|notes_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'training_notes|notes_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'warmup_completions|warmup_completions_delete|DELETE|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|',
    'warmup_completions|warmup_completions_insert|INSERT|PERMISSIVE|{public}||(is_admin() AND can_view_player(player_id))',
    'warmup_completions|warmup_completions_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'warmup_completions|warmup_completions_update|UPDATE|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|(is_admin() AND can_view_player(player_id))'
  ];
  tab text;
  ist text[];
  sv text[];
  sn text[];
  stand_je text[] := '{}';
  meldung text := '';
begin
  foreach tab in array tabellen loop
    ist := array(
      select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
             || coalesce(qual, '') || '|' || coalesce(with_check, '')
      from pg_policies where schemaname = 'public' and tablename = tab);
    sv := array(select x from unnest(soll_vorher) x where split_part(x, '|', 1) = tab);
    sn := array(select x from unnest(soll_nachher) x where split_part(x, '|', 1) = tab);
    if ist @> sv and sv @> ist then
      stand_je := stand_je || ('vorher:' || tab);
    elsif ist @> sn and sn @> ist then
      stand_je := stand_je || ('nachher:' || tab);
    else
      meldung := meldung || format(E'\n  %s: unerwartet %s; fehlt gegenueber vorher %s; fehlt gegenueber nachher %s',
        tab,
        coalesce((select string_agg(x, ' ; ') from unnest(ist) x where x <> all(sv) and x <> all(sn)), '-'),
        coalesce((select string_agg(split_part(x, '|', 2), ', ') from unnest(sv) x where x <> all(ist)), '-'),
        coalesce((select string_agg(split_part(x, '|', 2), ', ') from unnest(sn) x where x <> all(ist)), '-'));
    end if;
  end loop;

  if meldung <> '' then
    raise exception '0154 abgebrochen: Die Regeln entsprechen weder dem Stand vor noch dem nach 0154. Nichts wurde geaendert.%', meldung;
  end if;
  if (select count(*) from unnest(stand_je) x where x like 'nachher:%') = array_length(tabellen, 1) then
    raise notice '0154 ist schon eingespielt: Regeln wie nach 0154, nichts geaendert.';
    return;
  end if;
  if (select count(*) from unnest(stand_je) x where x like 'vorher:%') <> array_length(tabellen, 1) then
    raise exception '0154 abgebrochen: gemischter Stand (%). Nichts wurde geaendert.', array_to_string(stand_je, ', ');
  end if;

  -- ---------- Leseregeln ----------
  drop policy topup_runs_select on public.topup_runs;
  create policy topup_runs_select on public.topup_runs for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy warmup_completions_select on public.warmup_completions;
  create policy warmup_completions_select on public.warmup_completions for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy sel_select on public.exercise_selections;
  create policy sel_select on public.exercise_selections for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy exset_select on public.exercise_settings;
  create policy exset_select on public.exercise_settings for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy notes_select on public.training_notes;
  create policy notes_select on public.training_notes for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy pain_reports_select on public.pain_reports;
  create policy pain_reports_select on public.pain_reports for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );

  -- ---------- Schreibregeln `for all`: nur noch beim Schreiben, Bedingung woertlich ----------
  drop policy topup_runs_write on public.topup_runs;
  create policy topup_runs_insert on public.topup_runs for insert
    with check (public.is_admin() and public.can_view_player(player_id));
  create policy topup_runs_update on public.topup_runs for update
    using (public.is_admin() and public.can_view_player(player_id))
    with check (public.is_admin() and public.can_view_player(player_id));
  create policy topup_runs_delete on public.topup_runs for delete
    using (public.is_admin() and public.can_view_player(player_id));

  drop policy warmup_completions_write on public.warmup_completions;
  create policy warmup_completions_insert on public.warmup_completions for insert
    with check (public.is_admin() and public.can_view_player(player_id));
  create policy warmup_completions_update on public.warmup_completions for update
    using (public.is_admin() and public.can_view_player(player_id))
    with check (public.is_admin() and public.can_view_player(player_id));
  create policy warmup_completions_delete on public.warmup_completions for delete
    using (public.is_admin() and public.can_view_player(player_id));

  raise notice '0154: Regeln der sechs Tabellen umgestellt.';
end
$regeln$;

-- (commit entfernt)

select 'ABBRUCH-PROBE NICHT abgebrochen: 0154_leserechte_trainingstabellen.sql lief durch';
rollback to savepoint abbruch_3;
\set ON_ERROR_STOP 1
select 'ABBRUCH-PROBE zurueck am Sicherungspunkt 3';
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

\echo '=== 0154_leserechte_trainingstabellen.sql'
-- ============================================================
-- Migration 0154: Leserechte von sechs Trainingstabellen einmal je Abfrage
-- ============================================================
-- ANLASS (ath-pz7.17, ath-dtd teilweise): Die Leseregeln von topup_runs,
-- warmup_completions, exercise_selections, exercise_settings, training_notes
-- und pain_reports fragen can_view_player JE ZEILE. Die Tabellen wachsen mit
-- jeder Trainingswoche. topup_runs und warmup_completions haben dazu eine
-- Schreibregel `for all`, die auch beim Lesen gilt und is_admin() je Zeile
-- fragt (fehlerarchiv v2.0.2). Muster: 0138, 0153.
--
-- WAS SICH AENDERT: nur, WIE OFT gefragt wird. Wer was darf, entscheidet
-- weiter can_view_player (ueber lesbare_spieler(), 0138).
--   Regel von heute (Datei:Zeile)                     -> Zielregel
--   topup_runs_select   can_view_player (0144:84)      -> selbst oder lesbare_spieler()
--   topup_runs_write    for all, is_admin() and can_view_player (0139:79)
--                       -> _insert, _update, _delete, Bedingung woertlich
--   warmup_completions_select can_view_player (0144:89)-> selbst oder lesbare_spieler()
--   warmup_completions_write  for all, wie topup (0139:88)
--                       -> _insert, _update, _delete, Bedingung woertlich
--   sel_select    can_view_player (0009:47)             -> selbst oder lesbare_spieler()
--   exset_select  can_view_player (0023:24)             -> selbst oder lesbare_spieler()
--   notes_select  can_view_player (0007:142)            -> selbst oder lesbare_spieler()
--   pain_reports_select player_id = auth.uid() or can_view_player (0078:165)
--                                                       -> selbst oder lesbare_spieler()
--   Alle uebrigen Regeln bleiben, wie sie sind. pain_reports bekommt KEINE
--   Loeschregel: Es gab nie eine, und eine „vervollstaendigende“ gaebe Athleten
--   und Physios das Loeschen von Gesundheitsdaten (Planpruefung F11).
--   Lesen geht niemandem verloren: Die Schreibbedingung `is_admin() and
--   can_view_player(player_id)` liegt in der Lesebedingung can_view_player.
--   lesbare_spieler() enthaelt das eigene Konto; „player_id = (select
--   auth.uid())“ steht trotzdem davor, damit der Athlet nach einem
--   Indexzugriff fertig ist (wie 0153).
--
-- GEPRUEFT (lokal, Demo-Daten, 27.12.2026): scripts/sicherheit/messwerte-rechte.mjs,
-- erweitert um die sechs Tabellen: 14 Rollen (anon eingeschlossen), 15 Tabellen, 210 Lesemengen und
-- 15 660 Schreibproben vorher und nachher gleich (0 Abweichungen), auch mit
-- allen Zugaengen abgelaufen. Gegenprobe mit absichtlich zu weiter Leseregel
-- auf topup_runs: rot (10 Konten sehen eine Zeile mehr). Zeiten mit erzeugten
-- Zeilen (zurueckgerollt, 15 006 topup_runs, 29 930 warmup_completions),
-- Median aus 5 Laeufen: topup_runs, Fenster der Mannschaft wie
-- lib/loadData.ts:174, 1 000 Zeilen, als Athletiktrainer 456,5 -> 6,4 ms;
-- `select *` je Tabelle vorher 253,5 bis 4 737,8 ms, nachher 1,3 bis 5,3 ms.
-- Vorher stand in jedem Plan eine can_-Funktion im Filter, nachher in keinem.
-- Lokale Zeiten vergleichen zwei Staende, sie sagen nichts ueber die echte
-- Datenbank.
--
-- VORAUSSETZUNG: 0138 (lesbare_spieler). Im Fahrplan laeuft 0154 nach 0153 und
-- VOR 0155 (Rechte von anon).
--
-- SELBSTPRUEFUNGEN, beide brechen die GANZE Migration ab, nichts wird geaendert:
--   1. lesbare_spieler() stimmt mit can_view_player ueberein, je Konto ueber
--      alle Profile, das eigene eingeschlossen. Konten wie in 0153: alle
--      Betreuer, je Mannschaft der Vertreter (kleinste id, auch ohne
--      Mannschaft), jedes Konto mit angenommener Freundschaft, 20 Athleten nach
--      md5(id). Gibt es Profile, aber kein geprueftes Konto: Abbruch. Ohne
--      Profile (frische Datenbank, CI, lokaler Reset): Hinweis, weiter.
--   2. Regelvergleich: Die Regeln der sechs Tabellen muessen Regel fuer Regel
--      dem Stand VOR oder dem Stand NACH 0154 entsprechen (Text aus pg_policies,
--      Postgres 17.6 lokal). Vorher -> einspielen, nachher -> „schon
--      eingespielt“, alles andere -> Abbruch mit Tabelle und Regeltext.
--
-- DAUER: lokal (Demo-Daten, 28 Konten, 86 Profile) dauerte ein ganzer Lauf
-- mit Selbstpruefung 433 bis 467 ms, gemessen mit docker exec drumherum, drei
-- Laeufe. Wie lange es mit HGs Daten dauert, ist ungeprueft; die Pruefung
-- waechst mit Konten mal Profilen.
--
-- Aendert keine Daten. Ein zweiter Lauf aendert nichts. Kein Code noetig; die
-- Reihenfolge zum Code ist frei.
--
-- VORHER laufen lassen (aendert nichts):
--   select
--     (select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
--       where n.nspname = 'public' and p.proname = 'lesbare_spieler') as lesbare_spieler,
--     (select count(*) from pg_policies where schemaname = 'public'
--       and tablename in ('topup_runs', 'warmup_completions', 'exercise_selections',
--                         'exercise_settings', 'training_notes', 'pain_reports')) as regeln,
--     (select count(*) from pg_policies where schemaname = 'public' and cmd = 'ALL'
--       and tablename in ('topup_runs', 'warmup_completions', 'exercise_selections',
--                         'exercise_settings', 'training_notes', 'pain_reports')) as regeln_for_all,
--     (select count(*) from pg_policies where schemaname = 'public' and cmd = 'DELETE'
--       and tablename = 'pain_reports') as pain_loeschregeln,
--     (select count(*) from pg_policies where schemaname = 'public' and position('lesbare_spieler' in qual) > 0
--       and tablename in ('topup_runs', 'warmup_completions', 'exercise_selections',
--                         'exercise_settings', 'training_notes', 'pain_reports')) as regeln_je_abfrage;
--
--   Soll VORHER:  lesbare_spieler 1 | regeln 19 | regeln_for_all 2 | pain_loeschregeln 0 | regeln_je_abfrage 0
--   Soll NACHHER: lesbare_spieler 1 | regeln 23 | regeln_for_all 0 | pain_loeschregeln 0 | regeln_je_abfrage 6
--   Ist lesbare_spieler nicht 1: zuerst 0138 einspielen.
--
-- WANN: in einer ruhigen Minute, nicht waehrend eines Trainings. Kommt „lock
-- timeout“ oder „deadlock detected“, wurde nichts geaendert: noch einmal
-- ausfuehren.
--
-- RUECKWEG: supabase/rueckweg/0154_rueckweg.sql (stellt die 19 Regeln von
-- heute woertlich wieder her, auch die beiden `for all`).
-- ============================================================

-- (begin entfernt)

-- Der Regelvergleich vergleicht Text aus pg_policies, und der haengt am
-- search_path der Sitzung (0153, critical r1 F5).
set local search_path = public;

-- ---------- 1. Selbstpruefung AUF DIESER Datenbank ----------
do $pruefung$
declare
  k record;
  f_sicht int;
  konten int := 0;
begin
  -- Kontenauswahl wie 0153 (dort begruendet): Vertreter je Mannschaft und
  -- Freundeskonten, sonst bleibt die Pruefung gegen eine falsch behandelte
  -- eigene Zeile gruen.
  for k in
    (select id from public.profiles where role::text <> 'player')
    union
    (select v.id from (select distinct on (p.team_id) p.team_id, p.id from public.profiles p order by p.team_id, p.id) v)
    union
    (select requester_id from public.friendships where status = 'accepted')
    union
    (select addressee_id from public.friendships where status = 'accepted')
    union
    (select id from public.profiles where role::text = 'player' order by md5(id::text) limit 20)
  loop
    perform set_config('request.jwt.claim.sub', k.id::text, true);
    perform set_config('request.jwt.claims', json_build_object('sub', k.id, 'role', 'authenticated')::text, true);
    with soll as materialized (
      select p.id, public.can_view_player(p.id) as sicht from public.profiles p
    ),
    ist as materialized (select x as id from public.lesbare_spieler() x)
    select count(*) filter (where s.sicht is distinct from (s.id in (select id from ist)))
      into f_sicht
    from soll s;
    if f_sicht > 0 then
      raise exception '0154 abgebrochen: Konto % saehe anders als bisher: lesbare_spieler weicht bei % Athleten von can_view_player ab. Nichts wurde geaendert.',
        k.id, f_sicht;
    end if;
    konten := konten + 1;
  end loop;
  perform set_config('request.jwt.claim.sub', '', true);
  perform set_config('request.jwt.claims', '', true);
  if konten = 0 then
    if exists (select 1 from public.profiles) then
      raise exception '0154 abgebrochen: Selbstpruefung ohne ein einziges Konto, obwohl es Profile gibt. Nichts wurde geaendert.';
    end if;
    raise notice '0154: keine Profile, die Selbstpruefung hat nichts zu pruefen.';
  else
    raise notice '0154: Selbstpruefung, % Konten geprueft, keine Abweichung.', konten;
  end if;
end
$pruefung$;

-- ---------- 2. Sperren ----------
set local lock_timeout = '5s';
lock table public.topup_runs, public.warmup_completions, public.exercise_selections,
  public.exercise_settings, public.training_notes, public.pain_reports
  in access exclusive mode;

-- ---------- 3. Regelvergleich, dann die Regeln ----------
do $regeln$
declare
  tabellen text[] := array['topup_runs', 'warmup_completions', 'exercise_selections',
                           'exercise_settings', 'training_notes', 'pain_reports'];
  -- Je Regel: Tabelle|Name|Befehl|permissive|Rollen|using|with check, wie pg_policies sie zeigt.
  soll_vorher text[] := array[
    'exercise_selections|sel_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'exercise_selections|sel_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_selections|sel_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'exercise_selections|sel_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_settings|exset_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'exercise_settings|exset_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_settings|exset_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'exercise_settings|exset_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'pain_reports|pain_reports_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_treat_player(player_id))',
    'pain_reports|pain_reports_select|SELECT|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_view_player(player_id))|',
    'pain_reports|pain_reports_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_treat_player(player_id))|((player_id = auth.uid()) OR can_treat_player(player_id))',
    'topup_runs|topup_runs_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'topup_runs|topup_runs_write|ALL|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|(is_admin() AND can_view_player(player_id))',
    'training_notes|notes_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'training_notes|notes_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'training_notes|notes_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'training_notes|notes_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'warmup_completions|warmup_completions_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'warmup_completions|warmup_completions_write|ALL|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|(is_admin() AND can_view_player(player_id))'
  ];
  soll_nachher text[] := array[
    'exercise_selections|sel_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'exercise_selections|sel_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_selections|sel_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'exercise_selections|sel_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_settings|exset_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'exercise_settings|exset_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'exercise_settings|exset_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'exercise_settings|exset_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'pain_reports|pain_reports_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_treat_player(player_id))',
    'pain_reports|pain_reports_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'pain_reports|pain_reports_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_treat_player(player_id))|((player_id = auth.uid()) OR can_treat_player(player_id))',
    'topup_runs|topup_runs_delete|DELETE|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|',
    'topup_runs|topup_runs_insert|INSERT|PERMISSIVE|{public}||(is_admin() AND can_view_player(player_id))',
    'topup_runs|topup_runs_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'topup_runs|topup_runs_update|UPDATE|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|(is_admin() AND can_view_player(player_id))',
    'training_notes|notes_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'training_notes|notes_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'training_notes|notes_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'training_notes|notes_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'warmup_completions|warmup_completions_delete|DELETE|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|',
    'warmup_completions|warmup_completions_insert|INSERT|PERMISSIVE|{public}||(is_admin() AND can_view_player(player_id))',
    'warmup_completions|warmup_completions_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'warmup_completions|warmup_completions_update|UPDATE|PERMISSIVE|{public}|(is_admin() AND can_view_player(player_id))|(is_admin() AND can_view_player(player_id))'
  ];
  tab text;
  ist text[];
  sv text[];
  sn text[];
  stand_je text[] := '{}';
  meldung text := '';
begin
  foreach tab in array tabellen loop
    ist := array(
      select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
             || coalesce(qual, '') || '|' || coalesce(with_check, '')
      from pg_policies where schemaname = 'public' and tablename = tab);
    sv := array(select x from unnest(soll_vorher) x where split_part(x, '|', 1) = tab);
    sn := array(select x from unnest(soll_nachher) x where split_part(x, '|', 1) = tab);
    if ist @> sv and sv @> ist then
      stand_je := stand_je || ('vorher:' || tab);
    elsif ist @> sn and sn @> ist then
      stand_je := stand_je || ('nachher:' || tab);
    else
      meldung := meldung || format(E'\n  %s: unerwartet %s; fehlt gegenueber vorher %s; fehlt gegenueber nachher %s',
        tab,
        coalesce((select string_agg(x, ' ; ') from unnest(ist) x where x <> all(sv) and x <> all(sn)), '-'),
        coalesce((select string_agg(split_part(x, '|', 2), ', ') from unnest(sv) x where x <> all(ist)), '-'),
        coalesce((select string_agg(split_part(x, '|', 2), ', ') from unnest(sn) x where x <> all(ist)), '-'));
    end if;
  end loop;

  if meldung <> '' then
    raise exception '0154 abgebrochen: Die Regeln entsprechen weder dem Stand vor noch dem nach 0154. Nichts wurde geaendert.%', meldung;
  end if;
  if (select count(*) from unnest(stand_je) x where x like 'nachher:%') = array_length(tabellen, 1) then
    raise notice '0154 ist schon eingespielt: Regeln wie nach 0154, nichts geaendert.';
    return;
  end if;
  if (select count(*) from unnest(stand_je) x where x like 'vorher:%') <> array_length(tabellen, 1) then
    raise exception '0154 abgebrochen: gemischter Stand (%). Nichts wurde geaendert.', array_to_string(stand_je, ', ');
  end if;

  -- ---------- Leseregeln ----------
  drop policy topup_runs_select on public.topup_runs;
  create policy topup_runs_select on public.topup_runs for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy warmup_completions_select on public.warmup_completions;
  create policy warmup_completions_select on public.warmup_completions for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy sel_select on public.exercise_selections;
  create policy sel_select on public.exercise_selections for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy exset_select on public.exercise_settings;
  create policy exset_select on public.exercise_settings for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy notes_select on public.training_notes;
  create policy notes_select on public.training_notes for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy pain_reports_select on public.pain_reports;
  create policy pain_reports_select on public.pain_reports for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );

  -- ---------- Schreibregeln `for all`: nur noch beim Schreiben, Bedingung woertlich ----------
  drop policy topup_runs_write on public.topup_runs;
  create policy topup_runs_insert on public.topup_runs for insert
    with check (public.is_admin() and public.can_view_player(player_id));
  create policy topup_runs_update on public.topup_runs for update
    using (public.is_admin() and public.can_view_player(player_id))
    with check (public.is_admin() and public.can_view_player(player_id));
  create policy topup_runs_delete on public.topup_runs for delete
    using (public.is_admin() and public.can_view_player(player_id));

  drop policy warmup_completions_write on public.warmup_completions;
  create policy warmup_completions_insert on public.warmup_completions for insert
    with check (public.is_admin() and public.can_view_player(player_id));
  create policy warmup_completions_update on public.warmup_completions for update
    using (public.is_admin() and public.can_view_player(player_id))
    with check (public.is_admin() and public.can_view_player(player_id));
  create policy warmup_completions_delete on public.warmup_completions for delete
    using (public.is_admin() and public.can_view_player(player_id));

  raise notice '0154: Regeln der sechs Tabellen umgestellt.';
end
$regeln$;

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

\echo '=== Katalog N3'
set local search_path to default;
select 'KAT-N3|' || replace(x, E'\n', ' ~ ') from (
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