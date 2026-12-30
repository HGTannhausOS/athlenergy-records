\set ON_ERROR_STOP on
begin;
set local lock_timeout = '5s';

alter table public.teams alter column club_id drop not null;
update public.teams set club_id = null;
select 'Setup: Mannschaften mit Verein ' || count(*) filter (where club_id is not null) || ' von ' || count(*) as setup from public.teams;
select 'Setup: Athleten mit Mannschaft ' || count(*) as setup from public.profiles where role::text = 'player' and team_id is not null;
-- ============================================================
-- 0170: Freunde lesen nichts, solange eines der beiden Konten gesperrt ist
--       (ath-l31)
-- ============================================================
-- WAS FALSCH WAR (Bead ath-l31). Ein gesperrtes Konto (deaktiviert, 0168,
-- oder mit abgelaufenem Zugang, 0169) kommt an keine Seite mehr und kann
-- seine Freundschaften nicht beenden. Bestaetigte Freunde lasen seine Kraft-
-- und Testwerte (estimated_1rm, diagnostics) trotzdem weiter: Beide
-- Leseregeln fragen ueber lesbare_spieler_kraft (0138, 0153) are_friends, und
-- are_friends fragte nur nach `status = 'accepted'`. Lokal ueber HTTP
-- gemessen vor 0170 (scripts/sicherheit/freunde-gesperrt.mjs): Ein Freund las
-- bei deaktiviertem Konto, eigenem Datum gestern, Mannschaft gestern und
-- Verein gestern je 1 von 1 Zeile beider Tabellen, are_friends wahr.
-- HG 29.12.2026: „Datenbank sperrt“, nicht nur die Knoepfe der App.
--
-- WAS 0170 AENDERT:
--   1. Neue Funktion public.konto_gesperrt(p_konto uuid) → boolean, nie null:
--      dieselbe Antwort wie zugang_pruefen (0169) fuer dieses Konto. Sie liest
--      Profil, Mannschaft und Verein genau wie zugang_pruefen und ruft dieselbe
--      Regel zugang_abgelaufen (0169) mit now(). Kein security definer
--      (Planpruefung c2-2): Gerufen wird sie nur aus are_friends, das als
--      security definer mit den Rechten des Eigentuemers laeuft; ausfuehren
--      darf sie nur der Eigentuemer, also kann niemand fremde Sperren erfragen.
--   2. public.are_friends(p1, p2) wie in 0139, dazu: keines der beiden Konten
--      ist gesperrt. Merkmale bleiben (security definer, stable, search_path,
--      Argumente, Rueckgabe). Ausdrueckliches Recht danach (c2-1): revoke von
--      PUBLIC und anon, execute fuer authenticated und service_role. So stand
--      es schon (lokal vorher: postgres, authenticated, service_role); die
--      Vergleichsseite ruft are_friends kuenftig selbst per rpc.
--   3. zugang_pruefen bleibt Zeichen fuer Zeichen unveraendert (Plan: sein
--      Rumpf ist in 0169 und im Fahrplan festgeschrieben, er laeuft vor jeder
--      Anfrage).
--
-- DIESELBE FRAGE STEHT DAMIT IN SQL ZWEIMAL („ist dieses Konto gesperrt?“:
-- zugang_pruefen und konto_gesperrt; dazu kontoGesperrt in der App). Geteilt
-- wird die Frist (zugang_abgelaufen), doppelt steht die Zusammensetzung.
-- Wachen: die Selbstpruefung unten (jede Datenbank, beim Einspielen),
-- scripts/test-migrations.mjs Abschnitt 9 (eine spaetere Migration, die
-- zugang_pruefen oder zugang_abgelaufen aendert, ohne konto_gesperrt in
-- derselben Datei zu ersetzen, ist rot, und umgekehrt) und
-- scripts/sicherheit/angriffe.mjs Abschnitt 2b (jede Sperrart, in jedem Lauf).
--
-- DIE REGEL, woertlich:
--   App (src/lib/auth/zugangGesperrt.ts, kontoGesperrt):
--     return konto.active === false || zugangAbgelaufen({ ...fristAusProfil(konto), heute });
--   fristAusProfil: `const team = zeile.team_id ? erstes(zeile.teams) : null;`,
--     Mannschaft `team?.access_until ?? null`, Verein
--     `erstes(team?.clubs)?.access_until ?? null` (Verein UNTER der Mannschaft).
--   Datenbank (0169, zugang_pruefen):
--     select p.active, p.role::text as rolle, p.access_until as eigen,
--            t.access_until as mannschaft, c.access_until as verein
--       into z
--       from public.profiles p
--       left join public.teams t on t.id = p.team_id
--       left join public.clubs c on c.id = t.club_id
--      where p.id = auth.uid();
--     if not found then return; end if;
--     if z.active = false then raise … 'Konto deaktiviert'; end if;
--     if public.zugang_abgelaufen(z.rolle, z.eigen, z.mannschaft, z.verein, now()) then raise … 'Zugang abgelaufen'; end if;
-- UEBERSETZT (konto_gesperrt):
--   - dieselbe Abfrage mit `where p.id = p_konto` statt auth.uid();
--   - `if not found then return` → keine Zeile: false (frei; auch p_konto null);
--   - `z.active = false` → `p.active is false`: null sperrt nicht, wie dort
--     (ein `if` mit null wirft nicht) und wie `=== false` in der App;
--   - Frist: derselbe Aufruf zugang_abgelaufen(…, now()), nie null;
--   - beides mit `or`; coalesce(…, false) nur fuer „keine Zeile“.
--
-- GRENZEN:
--   - Was ein Freund daraus schliessen kann (HG 29.12.2026, in Ordnung):
--     bestaetigte Freundschaft und „gerade kein Vergleich“ heisst gesperrt.
--     Er kann are_friends(A, sich) auch selbst rufen. Den Grund (deaktiviert
--     oder abgelaufen) erfaehrt er nicht.
--   - Eine Anfrage, die das gesperrte Konto vorher gesendet hat, kann der
--     Freund annehmen; gelesen wird erst nach dem Entsperren.
--   - Ist der LESENDE gesperrt, lehnt PostgREST vorher mit PT403 ab (0168,
--     0169); die Regel sagt dann ebenfalls nein (angriffe.mjs, in SQL).
--   - Die App liest Mannschaft und Verein unter den Leseregeln, die Datenbank
--     ohne (wie 0169).
--   - Nicht erfasst: Server-Code mit dem Dienstschluessel (die Freundesliste
--     liest Spitznamen so; keine Messwerte), eine direkte Verbindung.
--
-- REIHENFOLGE: NACH 0169 (bricht sonst ohne Aenderung ab, s. u.), in Schritt
-- 4 direkt hinter 0169 und 0169-C. Zum Code frei: Die Vergleichsseite ruft
-- are_friends, das es mit und ohne 0170 gibt (mit authenticated-Recht auf der
-- Datenbank, lokal belegt); vor 0170 sagt es auch bei gesperrtem Konto ja.
-- **Ein erneutes 0168 nimmt die Frist aus zugang_pruefen (danach 0169 noch
-- einmal, Fahrplan); konto_gesperrt behaelt sie, bis 0169 wieder laeuft. Ein
-- erneutes 0139 oder 0043 schreibt are_friends ohne Sperre zurueck: danach
-- 0170 noch einmal.**
--
-- RUECKWEG: supabase/rueckweg/0170_rueckweg.sql. are_friends wieder wie 0139
-- (Rumpf Zeichen fuer Zeichen), konto_gesperrt entfernt, Rechte bleiben. Der
-- Rueckweg von 0169 bricht ab, solange konto_gesperrt da ist (sonst scheiterte
-- danach jedes Lesen ueber Freunde an der fehlenden zugang_abgelaufen): erst
-- dieser, dann der von 0169.
--
-- ABBRUCH OHNE AENDERUNG (alles in einer Transaktion):
--   - 0169 fehlt: zugang_abgelaufen fehlt oder hat nicht den Rumpf aus 0169,
--     oder zugang_pruefen hat nicht den Rumpf aus 0169 (nach einem erneuten
--     0168: erst 0169 noch einmal);
--   - are_friends fehlt, oder ihr Rumpf ist weder der aus 0139 noch der aus
--     0170 (zweiter Lauf);
--   - es gibt eine andere Funktion namens konto_gesperrt, oder konto_gesperrt
--     hat einen fremden Rumpf;
--   - die Selbstpruefung meldet eine Abweichung.
--
-- SELBSTPRUEFUNG (Planpruefung c2-4), ohne bleibende Aenderung an Daten:
--   a) are_friends: Merkmale wie vorher, Rumpf aus dem Repo, Rechteliste =
--      vorher ohne PUBLIC und anon, dazu authenticated und service_role.
--   b) konto_gesperrt: kein security definer, stable, search_path=public,
--      boolean, Rumpf aus dem Repo; kein Ausfuehrrecht fuer anon,
--      authenticated, service_role, authenticator und PUBLIC.
--   c) Feste Faelle, unabhaengig von den Daten, je in einem Unterblock, den
--      sein Abbruch zuruecknimmt (wie 0169): an EINEM Athleten mit Mannschaft
--      und Verein werden gesetzt: profiles.active, profiles.access_until,
--      teams.access_until, clubs.access_until, und fuer „ohne Mannschaft“
--      profiles.team_id und profiles.club_id (dabei laeuft der Ausloeser
--      cycle_freigaben_profile_wechsel aus 0133 mit und wird mit dem
--      Unterblock zurueckgenommen; Abfrage 0170-ausloeser im Fahrplan). Je Fall:
--      konto_gesperrt = erwartet = Wurf von zugang_pruefen unter der Sitzung
--      des Kontos. Faelle: frei; deaktiviert; eigenes Datum gestern; eigenes
--      Datum heute (letzter gueltiger Tag, frei); Mannschaft gestern; Verein
--      gestern; deaktiviert und abgelaufen; ohne Mannschaft mit eigenem Datum
--      gestern; ohne Mannschaft, nur profiles.club_id abgelaufen (frei); ohne
--      Mannschaft, frei; Betreuer mit eigenem Datum und Mannschaft gestern
--      (frei); Kennung ohne Profil (frei); null (frei).
--      Gegenprobe im Bericht storage ath-l31: `join` statt `left join`,
--      Verein ueber profiles.club_id, ohne `active` → je Abbruch mit dem Fall.
--   d) are_friends an einem zweiten Athleten B, Freundschaft A–B nur im
--      Unterblock: frei wahr in beide Richtungen, fuer einen Dritten falsch;
--      A deaktiviert falsch fuer A und fuer B; B abgelaufen falsch fuer A und
--      fuer B; lesbare_spieler_kraft als B enthaelt A nur, wenn A frei ist.
--   e) Jedes vorhandene Konto: konto_gesperrt = Wurf von zugang_pruefen. Jede
--      bestaetigte Freundschaft, als jede der beiden Seiten: are_friends =
--      (keine Seite gesperrt), also alte Regel und keiner gesperrt.
--   Ohne jedes Profil (frische Datenbank, CI): Meldung, weiter. Gibt es
--   Profile, aber keinen Athleten mit Mannschaft und Verein: Abbruch (die
--   festen Faelle blieben ungeprueft). Nach dem Schema im Repo heisst das:
--   kein einziger Athlet in einer Mannschaft. teams.club_id ist seit 0007
--   `not null references public.clubs`, jede Mannschaft hat also einen
--   Verein (Review ath-l31 r1, Befund 3; ueber die echte Datenbank sagt das
--   nichts). Der Abbruch aendert nichts (eine Transaktion).
--
-- ZUSATZZEIT: je are_friends zwei Zugriffe ueber Primaerschluessel mehr
-- (profiles, teams, clubs je Konto); lokal gemessen im Bericht storage
-- ath-l31 (unter Last, vorher und nachher kurz hintereinander).
--
-- ZAEHLABFRAGE (vorher, aendert nichts; im Fahrplan als 0170-vorher).
-- Bestaetigte Freundschaften, von denen ein Freund ab 0170 nichts mehr liest,
-- getrennt nach deaktiviert und abgelaufen (eine Freundschaft kann in beiden
-- Spalten stehen), und die, die bleiben. Die Frist steht hier ausgeschrieben
-- wie in 0169-vorher, damit die Abfrage auch ohne zugang_abgelaufen laeuft:
--   with h as (select (now() at time zone 'Europe/Berlin')::date as heute),
--   k as (
--     select p.id, p.active is false as deaktiviert,
--            (p.role::text = 'player' and (p.access_until < h.heute or t.access_until < h.heute or c.access_until < h.heute)) is true as abgelaufen
--     from public.profiles p
--     left join public.teams t on t.id = p.team_id
--     left join public.clubs c on c.id = t.club_id
--     cross join h
--   ),
--   f as (
--     select fr.status,
--            coalesce(ka.deaktiviert, false) or coalesce(kb.deaktiviert, false) as deaktiviert,
--            coalesce(ka.abgelaufen, false) or coalesce(kb.abgelaufen, false) as abgelaufen
--     from public.friendships fr
--     left join k ka on ka.id = fr.requester_id
--     left join k kb on kb.id = fr.addressee_id
--   )
--   select count(*) as alle,
--          count(*) filter (where status = 'accepted') as bestaetigt,
--          count(*) filter (where status = 'accepted' and deaktiviert) as bestaetigt_deaktiviert,
--          count(*) filter (where status = 'accepted' and abgelaufen) as bestaetigt_abgelaufen,
--          count(*) filter (where status = 'accepted' and (deaktiviert or abgelaufen)) as bestaetigt_gesperrt,
--          count(*) filter (where status = 'accepted' and not (deaktiviert or abgelaufen)) as bestaetigt_bleibt,
--          count(*) filter (where status <> 'accepted' and (deaktiviert or abgelaufen)) as offen_mit_gesperrtem
--   from f;
--   Lokal (Demodaten, 29.12.2026): 0 Freundschaften, alle Spalten 0. In einer
--   zurueckgerollten Probe mit 6 Freundschaften (5 bestaetigt; je ein Konto
--   deaktiviert, mit eigenem Datum gestern, in einer Mannschaft von gestern)
--   6 | 5 | 1 | 3 | 4 | 1 | 1, und konto_gesperrt zaehlt dieselben 4 gesperrten.
--   Auf der echten Datenbank Vermutung, bis HG sie laufen laesst.
-- ============================================================

-- (begin der Datei entfernt)
set local lock_timeout = '5s';

-- ---------- Vorpruefung ----------
-- Rumpf „wie im Repo“: md5 des Rumpfs mit zusammengefasstem Leerraum (wie
-- 0156, 0169). Bekannt: zugang_pruefen und zugang_abgelaufen aus 0169;
-- are_friends aus 0139 (cd5615a9…) und aus 0170 (zweiter Lauf).
do $pruef$
declare
  rumpf text;
  andere text;
begin
  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into rumpf
    from pg_proc where oid = to_regprocedure('public.zugang_abgelaufen(text, date, date, date, timestamptz)');
  if rumpf is distinct from '324f01071488afeba4069835f33a6708' then
    raise exception '0170 abgebrochen, nichts geaendert: zugang_abgelaufen fehlt oder hat nicht den Rumpf aus 0169 (md5 %). Erst 0169 (Fahrplan, Abschnitt 0169).', coalesce(rumpf, 'fehlt');
  end if;
  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into rumpf
    from pg_proc where oid = to_regprocedure('public.zugang_pruefen()');
  if rumpf is distinct from '529a7ab3e0ba630e2717ed414e279556' then
    raise exception '0170 abgebrochen, nichts geaendert: zugang_pruefen hat nicht den Rumpf aus 0169 (md5 %). Nach einem erneuten 0168 erst 0169 noch einmal; sonst Ausgabe an mich.', coalesce(rumpf, 'fehlt');
  end if;

  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into rumpf
    from pg_proc where oid = to_regprocedure('public.are_friends(uuid, uuid)');
  if rumpf is null then
    raise exception '0170 abgebrochen, nichts geaendert: public.are_friends(uuid, uuid) fehlt. Ausgabe an mich.';
  end if;
  if rumpf not in ('cd5615a9e7c6707a5a3d4000bc03d12e', 'f33862c4eae955ae8b18352928b7002c') then
    raise exception '0170 abgebrochen, nichts geaendert: Der Rumpf von are_friends ist weder der aus 0139 noch der aus 0170 (md5 %); 0170 ueberschriebe eine fremde Fassung. Ausgabe an mich.', rumpf;
  end if;

  select string_agg(oid::regprocedure::text, ', ') into andere
    from pg_proc
   where pronamespace = 'public'::regnamespace and proname = 'konto_gesperrt'
     and oid is distinct from to_regprocedure('public.konto_gesperrt(uuid)');
  if andere is not null then
    raise exception '0170 abgebrochen, nichts geaendert: Es gibt schon eine andere Funktion konto_gesperrt (%). Meldung an mich.', andere;
  end if;
  if to_regprocedure('public.konto_gesperrt(uuid)') is not null
     and (select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) from pg_proc where oid = to_regprocedure('public.konto_gesperrt(uuid)')) <> '899fb6ab16d40744e7cfa5416661923f' then
    raise exception '0170 abgebrochen, nichts geaendert: konto_gesperrt steht schon da, aber nicht mit dem Rumpf aus 0170. Meldung an mich.';
  end if;

  -- Merkmale und Rechteliste von are_friends vor dem Ersetzen (wie 0169).
  drop table if exists pg_temp.vor_0170;
  create temp table vor_0170 on commit drop as
  select concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                   p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                   p.procost::text, p.prorows::text, p.proconfig::text,
                   pg_get_function_arguments(p.oid), pg_get_function_result(p.oid)) as merkmale,
         (select array_agg(distinct e order by e) from (
            select (case when a.grantee = 0 then 'PUBLIC' else a.grantee::regrole::text end) || ':' || a.privilege_type as e
              from aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a) y) as rechte
    from pg_proc p where p.oid = to_regprocedure('public.are_friends(uuid, uuid)');

  raise notice '0170: Rumpf von are_friends vorher %', case rumpf
    when 'f33862c4eae955ae8b18352928b7002c' then 'schon 0170 (zweiter Lauf)' else '0139' end;
end
$pruef$;

-- ---------- 1. konto_gesperrt ----------
create or replace function public.konto_gesperrt(p_konto uuid)
returns boolean
language sql
stable
set search_path = public
as $$
  -- Dieselbe Antwort wie zugang_pruefen (0169) fuer p_konto: Profil,
  -- Mannschaft ueber profiles.team_id, Verein DER MANNSCHAFT ueber
  -- teams.club_id (nie profiles.club_id), left join; deaktiviert oder Frist
  -- (zugang_abgelaufen mit now()). Keine Zeile: frei. Nie null.
  select coalesce((
    select p.active is false
        or public.zugang_abgelaufen(p.role::text, p.access_until, t.access_until, c.access_until, now())
      from public.profiles p
      left join public.teams t on t.id = p.team_id
      left join public.clubs c on c.id = t.club_id
     where p.id = p_konto
  ), false)
$$;

comment on function public.konto_gesperrt(uuid) is
  'Ist dieses Konto gesperrt? (0170, ath-l31) Dieselbe Antwort wie zugang_pruefen (0169): deaktiviert (active = false) oder Frist abgelaufen (zugang_abgelaufen mit now(); Mannschaft ueber profiles.team_id, Verein ueber teams.club_id). Ohne Profil frei, nie null. Kein security definer; ausfuehren darf nur der Eigentuemer, gerufen nur von are_friends. Aendert jemand zugang_pruefen oder zugang_abgelaufen, aendert er diese Funktion in derselben Datei (scripts/test-migrations.mjs, Abschnitt 9).';

-- Nur der Eigentuemer, wie zugang_abgelaufen (0169): Das Standardrecht von
-- postgres in public gaebe sonst authenticated und service_role das
-- Ausfuehrrecht (0155), und jeder Angemeldete koennte fremde Sperren
-- erfragen. Das grant an current_user aendert fuer den Eigentuemer nichts; es
-- steht da, weil seit 0155 jede neue Funktion ihr grant in derselben Datei hat
-- (scripts/test-migrations.mjs, Abschnitt 5).
revoke all on function public.konto_gesperrt(uuid) from public, anon, authenticated, service_role;
grant execute on function public.konto_gesperrt(uuid) to current_user;

-- ---------- 2. are_friends mit Sperre ----------
create or replace function public.are_friends(p1 uuid, p2 uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  -- 0139: nur ueber sich selbst, nur bestaetigt. 0170 (ath-l31): und keines
  -- der beiden Konten gesperrt (konto_gesperrt, dieselbe Regel wie
  -- zugang_pruefen); das gilt auch fuer den Fragenden.
  select auth.uid() in (p1, p2) and exists (
    select 1 from public.friendships f
    where f.status = 'accepted'
      and ((f.requester_id = p1 and f.addressee_id = p2)
        or (f.requester_id = p2 and f.addressee_id = p1))
  )
  and not public.konto_gesperrt(p1)
  and not public.konto_gesperrt(p2);
$$;

comment on function public.are_friends(uuid, uuid) is
  'Sind p1 und p2 befreundet und darf einer die Kraft- und Testwerte des anderen lesen? Nur, wenn der Fragende einer der beiden ist (0139), die Freundschaft bestaetigt ist und keines der beiden Konten gesperrt ist (0170, konto_gesperrt). Gerufen von lesbare_spieler_kraft (Leseregeln estimated_1rm, diagnostics) und von der Vergleichsseite (rpc).';

-- Ausdruecklich (Planpruefung c2-1): Die Vergleichsseite ruft are_friends
-- per rpc; seit 0155 hat jede Funktion ihr Recht in der Datei.
revoke all on function public.are_friends(uuid, uuid) from public, anon;
grant execute on function public.are_friends(uuid, uuid) to authenticated, service_role;

-- ---------- Selbstpruefung ----------
do $selbst$
declare
  freunde regprocedure := to_regprocedure('public.are_friends(uuid, uuid)');
  konto regprocedure := to_regprocedure('public.konto_gesperrt(uuid)');
  p record;
  r record;
  c record;
  soll text[];
  ist_rechte text[];
  a_id uuid;
  a_team uuid;
  a_club uuid;
  a_vorher text;
  t_vorher date;
  k_vorher date;
  b_id uuid;
  s_id uuid;
  s_team uuid;
  s_vorher text;
  st_vorher date;
  ohne_id uuid := '00000000-0000-0000-0000-000000000000';
  heute date := (now() at time zone 'Europe/Berlin')::date;
  ist boolean;
  wurf boolean;
  n_profile bigint;
  n_faelle int := 0;
  n_freund int := 0;
  n_konten int := 0;
  n_paare int := 0;
  fehler text[] := '{}';
  -- Zurueck zur Rolle, mit der die Selbstpruefung begann (wie 0168, 0169):
  -- nie `reset role`, das ueberlebte das commit.
  ich text := current_user;
begin
  -- a) are_friends: Merkmale, Rumpf, Rechteliste
  select concat_ws(' | ', x.proowner::regrole::text, x.prokind::text, x.prolang::text, x.prosecdef::text,
                   x.provolatile::text, x.proisstrict::text, x.proparallel::text, x.proleakproof::text,
                   x.procost::text, x.prorows::text, x.proconfig::text,
                   pg_get_function_arguments(x.oid), pg_get_function_result(x.oid)) as merkmale,
         md5(regexp_replace(btrim(x.prosrc), '\s+', ' ', 'g')) as rumpf,
         (select array_agg(distinct e order by e) from (
            select (case when a.grantee = 0 then 'PUBLIC' else a.grantee::regrole::text end) || ':' || a.privilege_type as e
              from aclexplode(coalesce(x.proacl, acldefault('f', x.proowner))) a) y) as rechte
    into p from pg_proc x where x.oid = freunde;
  if p.merkmale is distinct from (select merkmale from pg_temp.vor_0170) then
    fehler := fehler || format(E'Merkmale von are_friends geaendert\n  vorher:  %s\n  nachher: %s', (select merkmale from pg_temp.vor_0170), p.merkmale);
  end if;
  if p.rumpf <> 'f33862c4eae955ae8b18352928b7002c' then
    fehler := fehler || format('Rumpf von are_friends weicht vom Repo ab (md5 %s)', p.rumpf);
  end if;
  select array_agg(distinct e order by e) into soll from (
    select unnest(v.rechte) as e from pg_temp.vor_0170 v
    union select 'authenticated:EXECUTE' union select 'service_role:EXECUTE'
  ) x where e not like 'PUBLIC:%' and e not like 'anon:%';
  if p.rechte is distinct from soll then
    fehler := fehler || format('Rechteliste von are_friends: %s statt %s', p.rechte, soll);
  end if;

  -- b) konto_gesperrt: Merkmale, Rumpf, nur der Eigentuemer
  if konto is null then
    fehler := fehler || 'konto_gesperrt fehlt'::text;
  else
    select x.prosecdef, x.provolatile, x.proconfig::text as config, x.prorettype::regtype::text as rueckgabe,
           md5(regexp_replace(btrim(x.prosrc), '\s+', ' ', 'g')) as rumpf
      into r from pg_proc x where x.oid = konto;
    if r.prosecdef then fehler := fehler || 'konto_gesperrt ist security definer'::text; end if;
    if r.provolatile <> 's' then fehler := fehler || format('konto_gesperrt nicht stable (%s)', r.provolatile); end if;
    if r.config is distinct from '{search_path=public}' then fehler := fehler || format('konto_gesperrt: search_path %s', r.config); end if;
    if r.rueckgabe <> 'boolean' then fehler := fehler || format('konto_gesperrt gibt %s zurueck', r.rueckgabe); end if;
    if r.rumpf <> '899fb6ab16d40744e7cfa5416661923f' then fehler := fehler || format('Rumpf von konto_gesperrt weicht vom Repo ab (md5 %s)', r.rumpf); end if;
    for r in select unnest(array['anon', 'authenticated', 'service_role', 'authenticator']) as rolle loop
      if to_regrole(r.rolle) is not null and has_function_privilege(r.rolle, konto, 'execute') then
        fehler := fehler || format('%s darf konto_gesperrt ausfuehren', r.rolle);
      end if;
    end loop;
    if exists (select 1 from pg_proc x cross join lateral aclexplode(coalesce(x.proacl, acldefault('f', x.proowner))) a
                where x.oid = konto and a.grantee = 0) then
      fehler := fehler || 'PUBLIC darf konto_gesperrt ausfuehren'::text;
    end if;
  end if;

  select count(*) into n_profile from public.profiles;

  -- c) Feste Faelle an EINEM Athleten mit Mannschaft und Verein
  select x.id, x.team_id, t.club_id into a_id, a_team, a_club
    from public.profiles x join public.teams t on t.id = x.team_id
   where x.role::text = 'player' and t.club_id is not null
   order by x.id limit 1;
  if konto is not null and a_id is not null then
    select concat_ws('|', active, access_until, team_id, club_id) into a_vorher from public.profiles where id = a_id;
    select access_until into t_vorher from public.teams where id = a_team;
    select access_until into k_vorher from public.clubs where id = a_club;
    for c in
      select * from (values
        ('frei',                                              true,  null::date,  null::date,  null::date,  false, false, false),
        ('deaktiviert',                                       false, null,        null,        null,        false, false, true),
        ('eigenes Datum gestern',                             true,  heute - 1,   null,        null,        false, false, true),
        ('eigenes Datum heute (letzter gueltiger Tag)',       true,  heute,       null,        null,        false, false, false),
        ('Mannschaft gestern',                                true,  null,        heute - 1,   null,        false, false, true),
        ('Verein gestern',                                    true,  null,        null,        heute - 1,   false, false, true),
        ('Mannschaft und Verein heute',                       true,  null,        heute,       heute,       false, false, false),
        ('deaktiviert und abgelaufen',                        false, heute - 1,   null,        null,        false, false, true),
        ('ohne Mannschaft, eigenes Datum gestern',            true,  heute - 1,   null,        null,        true,  false, true),
        ('ohne Mannschaft, nur profiles.club_id abgelaufen',  true,  null,        null,        heute - 1,   true,  true,  false),
        ('ohne Mannschaft, frei',                             true,  null,        null,        null,        true,  false, false)
      ) as v(name, aktiv, eigen, mannschaft, verein, ohne_mannschaft, profilverein, erwartet)
    loop
      n_faelle := n_faelle + 1;
      ist := null; wurf := null;
      begin
        update public.teams set access_until = c.mannschaft where id = a_team;
        update public.clubs set access_until = c.verein where id = a_club;
        if c.ohne_mannschaft then
          update public.profiles set active = c.aktiv, access_until = c.eigen, team_id = null,
                 club_id = case when c.profilverein then a_club end
           where id = a_id;
        else
          update public.profiles set active = c.aktiv, access_until = c.eigen where id = a_id;
        end if;
        ist := public.konto_gesperrt(a_id);
        perform set_config('request.jwt.claims', json_build_object('sub', a_id, 'role', 'authenticated')::text, true);
        execute 'set local role authenticated';
        begin
          perform public.zugang_pruefen();
          wurf := false;
        exception
          when sqlstate 'PT403' then wurf := true;
          when others then fehler := fehler || format('Fall „%s“: zugang_pruefen %s %s', c.name, sqlstate, sqlerrm);
        end;
        execute format('set local role %I', ich);
        raise sqlstate 'ZZ170' using message = 'Ruecknahme der Probe';
      exception when sqlstate 'ZZ170' then
        null;
      end;
      if ist is distinct from c.erwartet or wurf is distinct from c.erwartet then
        fehler := fehler || format('Fall „%s“: konto_gesperrt %s, zugang_pruefen %s, erwartet %s',
                                   c.name, coalesce(ist::text, 'null'), coalesce(wurf::text, 'null'), c.erwartet);
      end if;
    end loop;
    if (select concat_ws('|', active, access_until, team_id, club_id) from public.profiles where id = a_id) is distinct from a_vorher
       or (select access_until from public.teams where id = a_team) is distinct from t_vorher
       or (select access_until from public.clubs where id = a_club) is distinct from k_vorher then
      fehler := fehler || 'Probezeilen nicht zurueckgenommen'::text;
    end if;

    -- Betreuer: eine vergangene Frist sperrt ihn nie (wie die App).
    select x.id, x.team_id into s_id, s_team from public.profiles x
     where x.role::text <> 'player' order by (x.team_id is null), x.id limit 1;
    if s_id is not null then
      n_faelle := n_faelle + 1;
      select concat_ws('|', active, access_until) into s_vorher from public.profiles where id = s_id;
      select access_until into st_vorher from public.teams where id = s_team;
      ist := null; wurf := null;
      begin
        update public.profiles set active = true, access_until = heute - 1 where id = s_id;
        update public.teams set access_until = heute - 1 where id = s_team;
        ist := public.konto_gesperrt(s_id);
        perform set_config('request.jwt.claims', json_build_object('sub', s_id, 'role', 'authenticated')::text, true);
        execute 'set local role authenticated';
        begin
          perform public.zugang_pruefen();
          wurf := false;
        exception
          when sqlstate 'PT403' then wurf := true;
          when others then fehler := fehler || format('Fall Betreuer: zugang_pruefen %s %s', sqlstate, sqlerrm);
        end;
        execute format('set local role %I', ich);
        raise sqlstate 'ZZ170' using message = 'Ruecknahme der Probe';
      exception when sqlstate 'ZZ170' then
        null;
      end;
      if ist is distinct from false or wurf is distinct from false then
        fehler := fehler || format('Fall „Betreuer mit eigenem Datum und Mannschaft gestern“: konto_gesperrt %s, zugang_pruefen %s, erwartet false',
                                   coalesce(ist::text, 'null'), coalesce(wurf::text, 'null'));
      end if;
      if (select concat_ws('|', active, access_until) from public.profiles where id = s_id) is distinct from s_vorher
         or (s_team is not null and (select access_until from public.teams where id = s_team) is distinct from st_vorher) then
        fehler := fehler || 'Probezeile des Betreuers nicht zurueckgenommen'::text;
      end if;
    else
      raise notice '0170: kein Betreuerkonto, Fall „Betreuer“ nicht geprueft';
    end if;
  elsif konto is not null and n_profile > 0 then
    fehler := fehler || 'kein Athlet mit Mannschaft und Verein: die festen Faelle blieben ungeprueft'::text;
  end if;

  -- Ohne Profil und null: frei; zugang_pruefen laesst ein Konto ohne Profil durch.
  if konto is not null then
    while exists (select 1 from public.profiles where id = ohne_id) loop ohne_id := gen_random_uuid(); end loop;
    n_faelle := n_faelle + 2;
    ist := public.konto_gesperrt(ohne_id);
    if ist is distinct from false then fehler := fehler || format('Fall „ohne Profil“: konto_gesperrt %s', coalesce(ist::text, 'null')); end if;
    ist := public.konto_gesperrt(null);
    if ist is distinct from false then fehler := fehler || format('Fall „null“: konto_gesperrt %s', coalesce(ist::text, 'null')); end if;
    perform set_config('request.jwt.claims', json_build_object('sub', ohne_id, 'role', 'authenticated')::text, true);
    execute 'set local role authenticated';
    begin
      perform public.zugang_pruefen();
    exception when others then
      fehler := fehler || format('Fall „ohne Profil“: zugang_pruefen %s %s', sqlstate, sqlerrm);
    end;
    execute format('set local role %I', ich);
  end if;

  -- d) are_friends an A und einem zweiten Athleten B, Freundschaft nur im Unterblock
  select x.id into b_id from public.profiles x where x.role::text = 'player' and x.id <> a_id order by x.id limit 1;
  if a_id is not null and b_id is not null then
    for c in
      select * from (values
        ('frei: A fragt',                      'a', 'frei',        true),
        ('frei: B fragt',                      'b', 'frei',        true),
        ('frei: Dritter fragt',                'x', 'frei',        false),
        ('A deaktiviert: B fragt',             'b', 'a_aus',       false),
        ('A deaktiviert: A fragt',             'a', 'a_aus',       false),
        ('B abgelaufen: A fragt',              'a', 'b_abgelaufen', false),
        ('B abgelaufen: B fragt',              'b', 'b_abgelaufen', false)
      ) as v(name, wer, stand, erwartet)
    loop
      n_freund := n_freund + 1;
      ist := null; wurf := null;
      begin
        delete from public.friendships where (requester_id, addressee_id) in ((a_id, b_id), (b_id, a_id));
        insert into public.friendships (requester_id, addressee_id, status) values (a_id, b_id, 'accepted');
        update public.profiles set active = true, access_until = null where id in (a_id, b_id);
        update public.teams set access_until = null where id in (select team_id from public.profiles where id in (a_id, b_id));
        update public.clubs set access_until = null where id in (select t.club_id from public.teams t join public.profiles x on x.team_id = t.id where x.id in (a_id, b_id));
        if c.stand = 'a_aus' then update public.profiles set active = false where id = a_id; end if;
        if c.stand = 'b_abgelaufen' then update public.profiles set access_until = heute - 1 where id = b_id; end if;
        perform set_config('request.jwt.claims', json_build_object('sub', case c.wer when 'a' then a_id when 'b' then b_id else ohne_id end, 'role', 'authenticated')::text, true);
        execute 'set local role authenticated';
        ist := public.are_friends(a_id, b_id);
        -- Der Leseweg der Leseregeln: lesbare_spieler_kraft als B enthaelt A.
        if c.wer = 'b' then wurf := a_id in (select x from public.lesbare_spieler_kraft() x); end if;
        execute format('set local role %I', ich);
        raise sqlstate 'ZZ170' using message = 'Ruecknahme der Probe';
      exception when sqlstate 'ZZ170' then
        null;
      end;
      if ist is distinct from c.erwartet then
        fehler := fehler || format('Freunde „%s“: are_friends %s statt %s', c.name, coalesce(ist::text, 'null'), c.erwartet);
      end if;
      if c.wer = 'b' and wurf is distinct from c.erwartet then
        fehler := fehler || format('Freunde „%s“: A in lesbare_spieler_kraft %s statt %s', c.name, coalesce(wurf::text, 'null'), c.erwartet);
      end if;
    end loop;
    if (select concat_ws('|', active, access_until, team_id, club_id) from public.profiles where id = a_id) is distinct from a_vorher then
      fehler := fehler || 'Probezeile A nach den Freundesfaellen nicht zurueckgenommen'::text;
    end if;
  elsif n_profile > 0 then
    raise notice '0170: kein zweiter Athlet, Freundesfaelle nicht geprueft';
  end if;

  -- e) Jedes vorhandene Konto und jede bestaetigte Freundschaft
  if konto is not null then
    drop table if exists pg_temp.sperre_0170;
    create temp table sperre_0170 (id uuid primary key, gesperrt boolean) on commit drop;
    for r in select id from public.profiles order by id loop
      ist := public.konto_gesperrt(r.id);
      wurf := null;
      perform set_config('request.jwt.claims', json_build_object('sub', r.id, 'role', 'authenticated')::text, true);
      execute 'set local role authenticated';
      begin
        perform public.zugang_pruefen();
        wurf := false;
      exception
        when sqlstate 'PT403' then wurf := true;
        when others then fehler := fehler || format('Konto %s: zugang_pruefen %s %s', r.id, sqlstate, sqlerrm);
      end;
      execute format('set local role %I', ich);
      n_konten := n_konten + 1;
      if ist is distinct from wurf then
        fehler := fehler || format('Konto %s: konto_gesperrt %s, zugang_pruefen %s', r.id, coalesce(ist::text, 'null'), coalesce(wurf::text, 'null'));
      end if;
      insert into pg_temp.sperre_0170 values (r.id, wurf);
    end loop;
    for r in
      select f.requester_id as a, f.addressee_id as b,
             not (coalesce(sa.gesperrt, true) or coalesce(sb.gesperrt, true)) as soll
        from public.friendships f
        left join pg_temp.sperre_0170 sa on sa.id = f.requester_id
        left join pg_temp.sperre_0170 sb on sb.id = f.addressee_id
       where f.status = 'accepted'
    loop
      n_paare := n_paare + 1;
      for c in select unnest(array[r.a, r.b]) as wer loop
        perform set_config('request.jwt.claims', json_build_object('sub', c.wer, 'role', 'authenticated')::text, true);
        execute 'set local role authenticated';
        ist := public.are_friends(r.a, r.b);
        execute format('set local role %I', ich);
        if ist is distinct from r.soll then
          fehler := fehler || format('Freundschaft %s–%s, fragt %s: are_friends %s statt %s', r.a, r.b, c.wer, coalesce(ist::text, 'null'), r.soll);
        end if;
      end loop;
    end loop;
  end if;
  perform set_config('request.jwt.claims', '', true);

  if current_user::text <> ich then
    fehler := fehler || format('Rolle nach der Selbstpruefung %s statt %s', current_user, ich);
  end if;
  if n_profile = 0 then
    raise notice '0170: keine Profile (frische Datenbank): feste Faelle und Freundesfaelle nicht geprueft';
  end if;

  if cardinality(fehler) > 0 then
    raise exception '0170 abgebrochen, nichts geaendert: %', array_to_string(fehler, '; ');
  end if;
  raise notice '0170: are_friends mit Sperre (Rumpf aus dem Repo, Merkmale wie vorher, ausfuehren: authenticated, service_role), konto_gesperrt nur fuer den Eigentuemer. % feste Faelle, % Freundesfaelle, % Konten und % bestaetigte Freundschaften wie zugang_pruefen. Selbstpruefung ohne Abweichung.',
    n_faelle, n_freund, n_konten, n_paare;
end
$selbst$;

-- (commit der Datei entfernt)

select 'Ende: Selbstpruefung durchgelaufen' as ende;
rollback;
