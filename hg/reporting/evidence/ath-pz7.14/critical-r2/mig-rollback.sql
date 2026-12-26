-- ============================================================
-- Migration 0153: Leserechte der Messwert-Tabellen einmal je Abfrage
-- ============================================================
-- ANLASS (ath-pz7.14, alte Zeile B-59): /hub brauchte lokal 818 ms (Median aus
-- 15 Aufrufen, Demo-Daten, 26.12.2026), davon in einem Einzellauf rund 850 von
-- 952 ms fuer training_sessions. Die Leseregeln der neun Tabellen unten fragen
-- can_view_player bzw. can_coach_player JE ZEILE. Fuenf davon hatten dazu eine
-- Schreibregel `for all`, die auch beim Lesen gilt (fehlerarchiv v2.0.2).
--
-- MESSUNG lokal (Demo-Daten, 26.12.2026), explain (analyze), "select * from
-- <tabelle>" als das jeweilige Konto, Ausfuehrungszeit, Median aus 5 Laeufen,
-- vorher -> nachher. training_logs hatte dafuer 24 600 Zeilen, die nur in der
-- Messtransaktion standen. Gleiche Zeilenzahl vorher und nachher.
--                      Athletiktrainer       Trainer            Athlet
--   training_sessions   159 -> 2,0 ms     146 -> 1,3 ms     155 -> 1,3 ms
--   wellness_entries    398 -> 2,0 ms     373 -> 1,4 ms     411 -> 1,8 ms
--   load_entries        280 -> 1,6 ms     592 -> 1,0 ms     582 -> 1,0 ms
--   training_logs      3250 -> 5,9 ms    2962 -> 3,3 ms    3240 -> 3,2 ms
-- Der Athlet auf den eigenen Zeilen (where player_id = <er selbst>): auf allen
-- neun Tabellen schneller, z. B. training_logs 15,5 -> 0,2 ms. Lokale Zahlen
-- vergleichen zwei Staende; ueber die echte Ladezeit sagen sie nichts.
--
-- WAS SICH AENDERT: nur, WIE OFT gefragt wird. Wer was darf, entscheiden
-- weiter can_view_player, can_coach_player, can_manage_player, are_friends.
--   - Lesen: training_sessions, training_logs, wellness_entries, hrv_entries,
--     daily_loads, cmj_tests, submax_hr_tests ueber lesbare_spieler() (0138);
--     diagnostics ueber lesbare_spieler_kraft() (0138, dazu Freunde);
--     load_entries ueber die neue betreute_spieler() (can_coach_player: Der
--     Athlet sieht seine eigenen Rohdaten weiterhin NICHT).
--   - Die fuenf Schreibregeln `for all` (cmj_write, daily_loads_write,
--     submax_write, diagnostics_write, load_entries_write) werden woertlich in
--     _insert, _update, _delete aufgeteilt. Die uebrigen Schreibregeln bleiben.
--   Lesen geht niemandem verloren: Jede Schreibbedingung ist auf diesen
--   Tabellen Teil der Lesebedingung (Planpruefung critical, 26.12.2026).
--
-- GEPRUEFT (lokal, Demo-Daten, scripts/sicherheit/messwerte-rechte.mjs):
-- 14 Rollen x 9 Tabellen, 126 Lesemengen und 9 396 Schreibproben vorher und
-- nachher, 0 Abweichungen.
--
-- VORAUSSETZUNG: 0138 ist eingespielt (lesbare_spieler, lesbare_spieler_kraft).
--
-- SELBSTPRUEFUNGEN, beide brechen die GANZE Migration ab, nichts wird geaendert:
--   1. lesbare_spieler, lesbare_spieler_kraft und betreute_spieler stimmen mit
--      can_view_player, can_view_player or are_friends und can_coach_player
--      ueberein, je Konto ueber alle Profile, das eigene eingeschlossen.
--      Geprueft werden diese Konten:
--        - alle Betreuerkonten (role <> 'player');
--        - je Mannschaft das Konto mit der kleinsten id, auch fuer die Gruppe
--          ohne Mannschaft. Warum: Die Mengenfunktionen fragen je Mannschaft
--          EIN Konto stellvertretend. Ob sie das eigene Konto richtig
--          behandeln, zeigt sich nur an diesem Vertreter; ohne ihn blieb die
--          Pruefung gruen, als betreute_spieler absichtlich can_view_player
--          fragte (Gegenprobe ath-pz7.14 Durchgang 2);
--        - jedes Konto mit angenommener Freundschaft, beide Seiten. Warum: Nur
--          an ihm zeigt sich, ob lesbare_spieler_kraft Freunden Diagnostik
--          richtig gibt (critical r1 F4);
--        - 20 Athleten, gewaehlt nach md5(id).
--      Gibt es Profile, aber kein geprueftes Konto: Abbruch. Gibt es keine
--      Profile (frische Datenbank, CI, lokaler Reset): Hinweis, weiter.
--   2. Regelvergleich: Die Regeln der neun Tabellen muessen Regel fuer Regel
--      (Name, Befehl, permissive, Rollen, using, with check) entweder dem Stand
--      VOR 0153 oder dem Stand NACH 0153 entsprechen. Vorher -> einspielen.
--      Nachher -> "schon eingespielt", nichts aendern. Alles andere bricht ab
--      und nennt Tabelle, Regel und gefundenen Text.
--      Der Solltext stammt aus pg_policies von Postgres 17.6 (lokal). Die
--      Version der echten Datenbank ist ungeprueft; schreibt sie die Regeln
--      anders, bricht der Vergleich ab, und es wurde nichts geaendert.
--      pg_policies schreibt einen Funktionsnamen nur ohne Schema, wenn der
--      search_path ihn findet. Deshalb setzt die Migration am Anfang
--      search_path = public selbst (critical r1 F5).
--
-- DAUER der Selbstpruefung 1: je geprueftes Konto drei Pruefaufrufe je
-- Profil. Lokal gemessen (Demo-Daten, 26.12.2026, Zahlen im Bericht storage
-- Durchgang 3): 86 Profile, 29 Konten, Median aus 3 Laeufen 920 ms,
-- also rund 0,37 ms je Konto und Profil. Hochgerechnet unter der ungeprueften
-- Annahme gleicher Kosten je Aufruf, Konten hoechstens Betreuer + Mannschaften
-- + 1 + 20 (+ 2 je Freundschaft): 300 Profile, 30 Betreuer, 15 Mannschaften
-- etwa 7 s; 500/50/25 etwa 18 s; 1000/80/40 etwa 52 s.
-- Die Selbstpruefung laeuft vor dem lock und haelt niemanden auf. Ob der
-- SQL-Editor eine Zeitgrenze hat, ist ungeprueft; laeuft sie ab, wird alles
-- zurueckgerollt. Vorher zaehlen (aendert nichts):
--   select count(*) as profile,
--          count(*) filter (where role::text <> 'player') as betreuer,
--          count(distinct team_id) as mannschaften,
--          (select count(*) from public.friendships where status = 'accepted') as freundschaften
--   from public.profiles;
--   Dauer etwa (betreuer + mannschaften + 21 + 2 x freundschaften) x profile
--   x 0,37 ms. Lokal: 86 | 4 | 5 | 0.
--
-- Aendert keine Daten. Ein zweiter Lauf aendert nichts. Kein neuer Code noetig;
-- die Reihenfolge zum Code ist frei. Live erst mit dem grossen Update (HG,
-- 26.12.2026).
--
-- VORHER laufen lassen (aendert nichts):
--   select
--     (select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
--       where n.nspname = 'public' and p.proname in ('lesbare_spieler', 'lesbare_spieler_kraft')) as funktionen_0138,
--     (select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
--       where n.nspname = 'public' and p.proname = 'betreute_spieler') as betreute_spieler,
--     (select count(*) from pg_policies where schemaname = 'public'
--       and tablename in ('training_sessions', 'training_logs', 'wellness_entries', 'hrv_entries', 'daily_loads',
--                         'cmj_tests', 'submax_hr_tests', 'diagnostics', 'load_entries')) as regeln,
--     (select count(*) from pg_policies where schemaname = 'public' and cmd = 'ALL'
--       and tablename in ('training_sessions', 'training_logs', 'wellness_entries', 'hrv_entries', 'daily_loads',
--                         'cmj_tests', 'submax_hr_tests', 'diagnostics', 'load_entries')) as regeln_for_all;
--
--   Soll VORHER:  funktionen_0138 2 | betreute_spieler 0 | regeln 26 | regeln_for_all 5
--   Soll NACHHER: funktionen_0138 2 | betreute_spieler 1 | regeln 36 | regeln_for_all 0
--   Ist funktionen_0138 nicht 2: zuerst 0138 einspielen.
--
-- WANN: in einer ruhigen Minute, nicht waehrend eines Trainings. Kommt „lock
-- timeout“ oder „deadlock detected“, wurde nichts geaendert: noch einmal
-- ausfuehren.
--
-- RUECKWEG, falls etwas fehlt: supabase/rueckweg/0153_rueckweg.sql (stellt die
-- Regeln von heute woertlich wieder her; betreute_spieler bleibt stehen).
-- ============================================================

begin;

-- Der Regelvergleich (4.) vergleicht Text aus pg_policies, und der haengt am
-- search_path der Sitzung: Mit pg_catalog allein stand dort
-- public.can_coach_player(...), und 0153 brach mit einer falschen Meldung ab
-- (critical r1 F5, m7). Alle Namen unten tragen ihr Schema.
set local search_path = public;

-- ---------- 1. Wen darf ich betreuen? EINMAL je Abfrage. ----------
create or replace function public.betreute_spieler()
returns setof uuid
language sql
stable
security definer
set search_path = public
as $$
  -- EINE Frage je Mannschaft, gestellt an can_coach_player selbst (die Regel
  -- steht weiter nur dort). Zulaessig, weil can_coach_player nur von der
  -- MANNSCHAFT des Athleten abhaengt (beide Teile lesen nur pl.team_id).
  -- Anders als lesbare_spieler(): Der Vertreter wird ueber ALLE Profile
  -- gewaehlt, das eigene eingeschlossen, und es gibt kein „ich selbst“ dazu.
  -- can_coach_player kennt kein „selbst“: Der Athlet sieht seine eigenen
  -- load_entries nicht. Ein Trainer allein in seiner Mannschaft dagegen darf
  -- sich selbst betreuen; schloesse der Vertreter ihn aus, fehlte er
  -- (Planpruefung critical ath-pz7.14, F1). Bekommt can_coach_player eine
  -- Bedingung am einzelnen Athleten, muss diese Funktion mitgehen.
  with vertreter as (
    select distinct on (p.team_id) p.team_id, p.id
    from public.profiles p
    order by p.team_id, p.id
  ),
  erlaubt as materialized (
    select v.team_id from vertreter v where public.can_coach_player(v.id)
  )
  select p.id
  from public.profiles p
  join erlaubt e on e.team_id is not distinct from p.team_id
$$;

revoke all on function public.betreute_spieler() from public;
grant execute on function public.betreute_spieler() to anon, authenticated, service_role;

-- ---------- 2. Selbstpruefung AUF DIESER Datenbank ----------
do $pruefung$
declare
  k record;
  f_sicht int;
  f_kraft int;
  f_betreut int;
  konten int := 0;
begin
  -- Dazu je Mannschaft das Konto, das dort Vertreter ist (kleinste id). Nur an
  -- ihm zeigt sich, ob eine Menge das eigene Konto richtig behandelt: Mit
  -- allen Betreuern und 20 zufaelligen Athleten blieb die Pruefung lokal
  -- gruen, als betreute_spieler absichtlich can_view_player fragte (ath-pz7.14,
  -- Gegenprobe Durchgang 2). Dazu jedes Konto mit angenommener Freundschaft:
  -- Nur an ihm zeigt sich, ob lesbare_spieler_kraft Freunden Diagnostik gibt;
  -- ohne diese Konten blieb die Pruefung gruen, als lesbare_spieler_kraft die
  -- Freunde absichtlich vergass (critical r1 F4, m5).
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
      select p.id,
             public.can_view_player(p.id) as sicht,
             public.are_friends(p.id, auth.uid()) as freund,
             public.can_coach_player(p.id) as betreut
      from public.profiles p
    ),
    ist as materialized (select x as id from public.lesbare_spieler() x),
    ist_kraft as materialized (select x as id from public.lesbare_spieler_kraft() x),
    ist_betreut as materialized (select x as id from public.betreute_spieler() x)
    select count(*) filter (where s.sicht is distinct from (s.id in (select id from ist))),
           count(*) filter (where (s.sicht or s.freund) is distinct from (s.id in (select id from ist_kraft))),
           count(*) filter (where s.betreut is distinct from (s.id in (select id from ist_betreut)))
      into f_sicht, f_kraft, f_betreut
    from soll s;
    if f_sicht + f_kraft + f_betreut > 0 then
      raise exception '0153 abgebrochen: Konto % saehe anders als bisher: lesbare_spieler % Athleten, lesbare_spieler_kraft %, betreute_spieler %. Nichts wurde geaendert.',
        k.id, f_sicht, f_kraft, f_betreut;
    end if;
    konten := konten + 1;
  end loop;
  perform set_config('request.jwt.claim.sub', '', true);
  perform set_config('request.jwt.claims', '', true);
  -- Eine frische Datenbank (CI, lokaler Reset) hat beim Einspielen keine
  -- Profile; dort gibt es nichts zu pruefen. Gibt es Profile und trotzdem kein
  -- Konto, ist die Auswahl oben kaputt (critical r1 F1, m8).
  if konten = 0 then
    if exists (select 1 from public.profiles) then
      raise exception '0153 abgebrochen: Selbstpruefung ohne ein einziges Konto, obwohl es Profile gibt. Nichts wurde geaendert.';
    end if;
    raise notice '0153: keine Profile, die Selbstpruefung hat nichts zu pruefen.';
  else
    raise notice '0153: Selbstpruefung, % Konten geprueft, keine Abweichung.', konten;
  end if;
end
$pruefung$;

-- ---------- 3. Sperren ----------
-- Nach 5 s Warten gibt die Migration auf, statt alle Leseabfragen hinter sich
-- zu stauen (wie 0138).
set local lock_timeout = '5s';
lock table public.training_sessions, public.training_logs, public.wellness_entries, public.hrv_entries,
  public.daily_loads, public.cmj_tests, public.submax_hr_tests, public.diagnostics, public.load_entries
  in access exclusive mode;

-- ---------- 4. Regelvergleich, dann die Regeln ----------
do $regeln$
declare
  tabellen text[] := array['training_sessions', 'training_logs', 'wellness_entries', 'hrv_entries', 'daily_loads',
                           'cmj_tests', 'submax_hr_tests', 'diagnostics', 'load_entries'];
  -- Je Regel: Tabelle|Name|Befehl|permissive|Rollen|using|with check, wie pg_policies sie zeigt.
  soll_vorher text[] := array[
    'cmj_tests|cmj_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'cmj_tests|cmj_write|ALL|PERMISSIVE|{public}|can_coach_player(player_id)|can_coach_player(player_id)',
    'daily_loads|daily_loads_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'daily_loads|daily_loads_write|ALL|PERMISSIVE|{public}|can_coach_player(player_id)|can_coach_player(player_id)',
    'diagnostics|diagnostics_select|SELECT|PERMISSIVE|{public}|(can_view_player(player_id) OR are_friends(player_id, auth.uid()))|',
    'diagnostics|diagnostics_write|ALL|PERMISSIVE|{public}|can_manage_player(player_id)|can_manage_player(player_id)',
    'hrv_entries|hrv_delete|DELETE|PERMISSIVE|{public}|(player_id = auth.uid())|',
    'hrv_entries|hrv_insert|INSERT|PERMISSIVE|{public}||(player_id = auth.uid())',
    'hrv_entries|hrv_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'hrv_entries|hrv_update|UPDATE|PERMISSIVE|{public}|(player_id = auth.uid())|(player_id = auth.uid())',
    'load_entries|load_entries_select|SELECT|PERMISSIVE|{public}|can_coach_player(player_id)|',
    'load_entries|load_entries_write|ALL|PERMISSIVE|{public}|can_manage_player(player_id)|can_manage_player(player_id)',
    'submax_hr_tests|submax_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'submax_hr_tests|submax_write|ALL|PERMISSIVE|{public}|can_coach_player(player_id)|can_coach_player(player_id)',
    'training_logs|logs_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'training_logs|logs_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'training_logs|logs_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'training_logs|logs_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'training_sessions|sessions_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'training_sessions|sessions_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'training_sessions|sessions_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'training_sessions|sessions_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'wellness_entries|wellness_delete|DELETE|PERMISSIVE|{public}|(player_id = auth.uid())|',
    'wellness_entries|wellness_insert|INSERT|PERMISSIVE|{public}||(player_id = auth.uid())',
    'wellness_entries|wellness_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'wellness_entries|wellness_update|UPDATE|PERMISSIVE|{public}|(player_id = auth.uid())|(player_id = auth.uid())'
  ];
  soll_nachher text[] := array[
    'cmj_tests|cmj_delete|DELETE|PERMISSIVE|{public}|can_coach_player(player_id)|',
    'cmj_tests|cmj_insert|INSERT|PERMISSIVE|{public}||can_coach_player(player_id)',
    'cmj_tests|cmj_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'cmj_tests|cmj_update|UPDATE|PERMISSIVE|{public}|can_coach_player(player_id)|can_coach_player(player_id)',
    'daily_loads|daily_loads_delete|DELETE|PERMISSIVE|{public}|can_coach_player(player_id)|',
    'daily_loads|daily_loads_insert|INSERT|PERMISSIVE|{public}||can_coach_player(player_id)',
    'daily_loads|daily_loads_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'daily_loads|daily_loads_update|UPDATE|PERMISSIVE|{public}|can_coach_player(player_id)|can_coach_player(player_id)',
    'diagnostics|diagnostics_delete|DELETE|PERMISSIVE|{public}|can_manage_player(player_id)|',
    'diagnostics|diagnostics_insert|INSERT|PERMISSIVE|{public}||can_manage_player(player_id)',
    'diagnostics|diagnostics_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler_kraft() AS lesbare_spieler_kraft)))|',
    'diagnostics|diagnostics_update|UPDATE|PERMISSIVE|{public}|can_manage_player(player_id)|can_manage_player(player_id)',
    'hrv_entries|hrv_delete|DELETE|PERMISSIVE|{public}|(player_id = auth.uid())|',
    'hrv_entries|hrv_insert|INSERT|PERMISSIVE|{public}||(player_id = auth.uid())',
    'hrv_entries|hrv_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'hrv_entries|hrv_update|UPDATE|PERMISSIVE|{public}|(player_id = auth.uid())|(player_id = auth.uid())',
    'load_entries|load_entries_delete|DELETE|PERMISSIVE|{public}|can_manage_player(player_id)|',
    'load_entries|load_entries_insert|INSERT|PERMISSIVE|{public}||can_manage_player(player_id)',
    'load_entries|load_entries_select|SELECT|PERMISSIVE|{public}|(player_id IN ( SELECT betreute_spieler() AS betreute_spieler))|',
    'load_entries|load_entries_update|UPDATE|PERMISSIVE|{public}|can_manage_player(player_id)|can_manage_player(player_id)',
    'submax_hr_tests|submax_delete|DELETE|PERMISSIVE|{public}|can_coach_player(player_id)|',
    'submax_hr_tests|submax_insert|INSERT|PERMISSIVE|{public}||can_coach_player(player_id)',
    'submax_hr_tests|submax_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'submax_hr_tests|submax_update|UPDATE|PERMISSIVE|{public}|can_coach_player(player_id)|can_coach_player(player_id)',
    'training_logs|logs_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'training_logs|logs_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'training_logs|logs_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'training_logs|logs_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'training_sessions|sessions_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'training_sessions|sessions_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'training_sessions|sessions_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'training_sessions|sessions_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'wellness_entries|wellness_delete|DELETE|PERMISSIVE|{public}|(player_id = auth.uid())|',
    'wellness_entries|wellness_insert|INSERT|PERMISSIVE|{public}||(player_id = auth.uid())',
    'wellness_entries|wellness_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'wellness_entries|wellness_update|UPDATE|PERMISSIVE|{public}|(player_id = auth.uid())|(player_id = auth.uid())'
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
    raise exception '0153 abgebrochen: Die Regeln entsprechen weder dem Stand vor noch dem nach 0153. Nichts wurde geaendert.%', meldung;
  end if;
  if (select count(*) from unnest(stand_je) x where x like 'nachher:%') = array_length(tabellen, 1) then
    raise notice '0153 ist schon eingespielt: Regeln wie nach 0153, nichts geaendert.';
    return;
  end if;
  if (select count(*) from unnest(stand_je) x where x like 'vorher:%') <> array_length(tabellen, 1) then
    raise exception '0153 abgebrochen: gemischter Stand (%). Nichts wurde geaendert.', array_to_string(stand_je, ', ');
  end if;

  -- ---------- Leseregeln ----------
  drop policy sessions_select on public.training_sessions;
  create policy sessions_select on public.training_sessions for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy logs_select on public.training_logs;
  create policy logs_select on public.training_logs for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy wellness_select on public.wellness_entries;
  create policy wellness_select on public.wellness_entries for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy hrv_select on public.hrv_entries;
  create policy hrv_select on public.hrv_entries for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy daily_loads_select on public.daily_loads;
  create policy daily_loads_select on public.daily_loads for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy cmj_select on public.cmj_tests;
  create policy cmj_select on public.cmj_tests for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy submax_select on public.submax_hr_tests;
  create policy submax_select on public.submax_hr_tests for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy diagnostics_select on public.diagnostics;
  create policy diagnostics_select on public.diagnostics for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler_kraft())
  );
  -- Ohne „ich selbst“: can_coach_player kennt es nicht (0147: GPS fuer den
  -- Athleten nur ueber den Schalter, nicht ueber diese Tabelle).
  drop policy load_entries_select on public.load_entries;
  create policy load_entries_select on public.load_entries for select using (
    player_id in (select public.betreute_spieler())
  );

  -- ---------- Schreibregeln: nur noch beim Schreiben, Bedingungen woertlich ----------
  drop policy cmj_write on public.cmj_tests;
  create policy cmj_insert on public.cmj_tests for insert with check (public.can_coach_player(player_id));
  create policy cmj_update on public.cmj_tests for update using (public.can_coach_player(player_id)) with check (public.can_coach_player(player_id));
  create policy cmj_delete on public.cmj_tests for delete using (public.can_coach_player(player_id));

  drop policy daily_loads_write on public.daily_loads;
  create policy daily_loads_insert on public.daily_loads for insert with check (public.can_coach_player(player_id));
  create policy daily_loads_update on public.daily_loads for update using (public.can_coach_player(player_id)) with check (public.can_coach_player(player_id));
  create policy daily_loads_delete on public.daily_loads for delete using (public.can_coach_player(player_id));

  drop policy submax_write on public.submax_hr_tests;
  create policy submax_insert on public.submax_hr_tests for insert with check (public.can_coach_player(player_id));
  create policy submax_update on public.submax_hr_tests for update using (public.can_coach_player(player_id)) with check (public.can_coach_player(player_id));
  create policy submax_delete on public.submax_hr_tests for delete using (public.can_coach_player(player_id));

  drop policy diagnostics_write on public.diagnostics;
  create policy diagnostics_insert on public.diagnostics for insert with check (public.can_manage_player(player_id));
  create policy diagnostics_update on public.diagnostics for update using (public.can_manage_player(player_id)) with check (public.can_manage_player(player_id));
  create policy diagnostics_delete on public.diagnostics for delete using (public.can_manage_player(player_id));

  drop policy load_entries_write on public.load_entries;
  create policy load_entries_insert on public.load_entries for insert with check (public.can_manage_player(player_id));
  create policy load_entries_update on public.load_entries for update using (public.can_manage_player(player_id)) with check (public.can_manage_player(player_id));
  create policy load_entries_delete on public.load_entries for delete using (public.can_manage_player(player_id));

  raise notice '0153: Regeln der neun Tabellen umgestellt.';
end
$regeln$;

rollback;
