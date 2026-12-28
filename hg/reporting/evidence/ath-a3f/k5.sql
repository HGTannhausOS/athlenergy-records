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
\echo '=== 0165_eintragen_wie_app.sql'
-- ============================================================
-- 0165: Eintragen in der Datenbank nur, was die App anbietet
--       (ath-6k8; H1 bis H3 der Planpruefung ath-pow)
-- ============================================================
-- WAS FALSCH WAR (nach 0161). `can_enter_player` (0161) ist „Rolle trainer,
-- athletic_trainer oder admin UND can_coach_player“. can_coach_player kennt
-- ueber coaches_team jede staff_teams-Zeile, ohne nach der Rolle zu fragen.
-- Damit war die Datenbank an drei Stellen weiter als die Server-Aktionen der
-- App:
--   H1  Ein Trainer mit staff_teams-Zeile trug ueber die Schnittstelle
--       Tageswerte, CMJ- und Submax-Tests fuer diese Mannschaft ein. Die App
--       laesst ihn nur fuer seine profiles.team_id eintragen (darfTeam).
--   H2  set_player_position und set_player_meta fragten can_enter_player: Auch
--       Trainer und Admin setzten Position, Geburtsdatum und Groesse. Die App
--       bietet beides nur dem Athletiktrainer an (requireAthleticTrainer).
--       set_player_meta prueft dazu die Rolle des Ziels nicht: Ein
--       Athletiktrainer setzte Geburtsdatum und Groesse auch eines Trainers
--       oder Physios seiner Mannschaft; die App bietet nur Athleten an
--       (`.eq("role", "player")` vor dem Aufruf, src/app/hub/actions.ts:481).
--   H3  injury_events: drei Schreibregeln (0161), aber kein Schreiber in der
--       App; gelesen wird die Tabelle nur in
--       src/app/admin/monitoring/validierung/page.tsx.
-- HG 28.12.2026: „Trainer und Admins ueber die Schnittstelle nur, was die App
-- anbietet“; Gate A: der Admin behaelt die Messwerte (Massstab: was die
-- Server-Aktionen erlauben, wie can_plan_team in 0158).
--
-- DIE REGELN – woertlich aus der App:
--
-- src/lib/auth.ts:84-93 (requireManager, vor jedem Eintragen von Tageswerten,
-- CMJ und Submax; der CMJ-Import fragt das engere requireManagerWrite, Admin
-- oder Athletiktrainer, auth.ts:160-166):
--   const MANAGER_ROLES = ["admin", "trainer", "athletic_trainer"] as const;
--   ...
--   if (!(MANAGER_ROLES as readonly string[]).includes(profile.role)) {
--     redirect("/training");
--   }
--
-- src/lib/auth/teamZugangServer.ts:64-77 (darfAthlet) und 35-46 (darfTeam):
--   if (!playerId) return false;
--   if (profil.role === "admin") return true;
--   ...
--   return darfTeam(profil, teamId);
--
--   if (!teamId) return false;
--   if (profil.role === "admin") return true;
--   if (profil.role === "trainer" || profil.role === "player")
--     return profil.team_id === teamId;
--   return darfTeamSehen(profil, await betreuteTeamIds(profil.id), teamId);
--
-- src/lib/auth/teamZugang.ts:77-78 (darfTeamSehen, Athletiktrainer und Physio):
--   if (staffTeamIds.includes(teamId)) return true;
--   return profil.team_id != null && profil.team_id === teamId;
--
-- src/lib/auth.ts:131-141 (requireAthleticTrainer, vor set_player_meta in
-- src/app/hub/actions.ts:473 und set_player_position in
-- src/app/admin/analyse/einrichtung/actions.ts:155):
--   if (profile.role === "athletic_trainer") return profile;
--   redirect( ... );
--
-- UEBERSETZT:
--   can_enter_player(p)      (Messwerte: daily_loads, cmj_tests, submax_hr_tests)
--     Admin:            jeder Athlet, den es gibt (wie bisher ueber
--                       is_strict_admin; `darfAthlet` gibt beim Admin true);
--     Trainer:          nur, wenn seine profiles.team_id die Mannschaft des
--                       Athleten ist (`profil.team_id === teamId`, teamId nie
--                       leer); eine staff_teams-Zeile zaehlt nicht mehr;
--     Athletiktrainer:  ueber coaches_team (staff_teams), wie bisher;
--     sonst niemand. Eine Abfrage `exists (…)`: nie null, auch ohne Profil,
--     ohne Mannschaft, fuer einen Athleten ohne Mannschaft (dann nur der Admin).
--   can_edit_player_meta(p)  (Stammdaten: set_player_position, set_player_meta)
--     Ziel ist ein Athlet (role player) UND is_athletic_trainer() UND
--     can_manage_player(p). Die Frage „Athletiktrainer, der die Mannschaft des
--     Athleten betreut“ beantworten is_athletic_trainer (0015) und
--     can_manage_player (0015/0158) schon; kein eigener Blick in staff_teams
--     (Satz 1). can_plan_team schliesst den Admin ein, is_athletic_trainer()
--     nimmt ihn heraus. Drei exists-Ausdruecke: nie null.
--
-- BLEIBT BEWUSST ANDERS ALS DIE APP (H4, schon vorher so, eigener Befund): Ein
-- Athletiktrainer, der nur ueber profiles.team_id zugeordnet ist, traegt in der
-- App ein (darfTeamSehen), in der Datenbank nicht (coaches_team kennt nur
-- staff_teams). 0165 verengt, sie erweitert nicht.
--
-- WER WAS DARF, ab 0165 (je ueber die Schnittstelle):
--   Admin            Messwerte jedes Athleten; keine Stammdaten; injury_events nicht
--   Trainer          Messwerte der Athleten seiner profiles.team_id; keine
--                    Stammdaten; injury_events nicht
--   Athletiktrainer  Messwerte und Stammdaten der Athleten seiner
--                    staff_teams-Mannschaften; injury_events nicht
--   Physio, Athlet   nichts davon (wie nach 0161)
-- Lesen aendert sich fuer niemanden. Der Dienstzugang (Selbsterfassung der
-- Athleten, Anlegen von Athleten mit Geburtsdatum und Position, eigene Groesse,
-- Saat) ist von RLS und diesen Funktionen nicht betroffen.
--
-- WAS 0165 TUT, eine Transaktion:
--   - can_enter_player neu (gleiche Signatur und Eigenschaften); die neun
--     Regeln aus 0153 fragen sie weiter und bleiben Zeichen fuer Zeichen;
--   - can_edit_player_meta neu (stable, security definer, search_path=public,
--     EXECUTE nur authenticated und service_role);
--   - set_player_position (0115) und set_player_meta (0156): Rumpf Zeichen fuer
--     Zeichen, nur die Rechtepruefung -> can_edit_player_meta (die
--     Selbstpruefung tauscht zurueck und vergleicht den md5 mit 0115/0156). Die
--     Saetze IM Rumpf („dieselbe Berechtigung wie beim Erfassen von
--     Tageswerten“) stimmen damit nicht mehr; sie bleiben, damit der Vergleich
--     Zeichen fuer Zeichen moeglich ist. Was gilt, sagt der Kommentar am Objekt;
--   - injury_events: die Schreibregeln fallen weg (aus 0161 die drei geteilten,
--     nach einem erneuten Teil von 0064 die `for all`-Regel
--     injury_events_write); injury_events_select bleibt;
--   - Kommentare an can_enter_player, can_edit_player_meta,
--     set_player_position und set_player_meta.
--
-- LESEN BLEIBT GLEICH: Keine Leseregel aendert sich, keine der geaenderten
-- Regeln ist `for all` (die von injury_events fallen ganz weg), und keine
-- Leseregel oder Lesefunktion fragt can_enter_player (grep der Migrationen,
-- Planpruefung ath-6k8). Lokal belegt mit
-- scripts/sicherheit/messwerte-rechte.mjs vor und nach 0165 (Bericht storage
-- ath-6k8).
--
-- LAUFZEIT. can_enter_player liest profiles zweimal (Konto und Athlet) in einer
-- Abfrage statt Rolle plus can_coach_player. Lokal gemessen (storage ath-6k8,
-- 28.12.2026): Sammelspeichern der Tageswerte eines Kaders von 16 Athleten als
-- Trainer, alte (0161) und neue Funktion abwechselnd, je 30 Laeufe,
-- zurueckgerollt, Median der Ausfuehrungszeit 3,747 -> 2,248 ms (zweiter
-- Aufruf in der Transaktion), 5,047 -> 3,418 ms (erster). Ueber die echte
-- Datenbank sagt das nichts.
--
-- ============================================================
-- REIHENFOLGE: nach 0161 (also nach 0153, 0155, 0156 und 0160), Fahrplan
-- Schritt 4. Zu 0164 beliebig (andere Funktion, andere Tabellen), zum Code
-- beliebig: Kein Weg der App, den ein Trainer, Admin oder Physio erreicht,
-- schreibt injury_events, ruft die beiden Funktionen oder traegt fuer eine
-- Mannschaft ausserhalb seiner profiles.team_id ein (Planpruefung ath-6k8,
-- alle Schreiber in src). 0162 und 0163 (ath-pz7.20, anderer Zweig) beruehren
-- keine Funktion und keine Regel von 0165 (dort gelesen; sie fragen
-- can_manage_player, das 0165 nicht aendert).
-- 0165 prueft vorher den Stand und bricht sonst ohne Aenderung ab:
--   - can_enter_player mit dem Rumpf aus 0161 oder schon aus 0165 (fehlt sie:
--     erst 0161);
--   - set_player_position mit dem Rumpf aus 0115, aus 0161 oder schon aus 0165;
--   - set_player_meta mit dem Rumpf aus 0156, aus 0161 oder schon aus 0165;
--     mit dem aus 0122 (current_date): erst 0156;
--   - alle drei mit ausdruecklichem EXECUTE fuer authenticated und keinem fuer
--     PUBLIC oder anon (sonst fehlt 0155);
--   - die Regeln von daily_loads, cmj_tests, submax_hr_tests genau wie nach
--     0161 (sonst fehlt 0161 oder 0153);
--   - injury_events: wie nach 0161, wie nach 0064 (erneuter Teil davon) oder
--     schon wie nach 0165.
-- NACH JEDEM ERNEUTEN 0115 ODER 0122 (dann erst 0156) 0165 NOCH EINMAL, NICHT
-- 0161: 0115 und 0122 ersetzen die Funktion ohne Nachfrage durch die Fassung
-- mit can_coach_player (Trainer, Admin, Physio und jeder mit staff_teams-Zeile
-- setzten wieder Stammdaten). Ein erneutes 0161 bricht nach 0165 ab (Rumpf
-- und injury_events passen nicht), ebenso der Rueckweg 0161. Ebenso nach einem
-- erneuten Teil von 0064 (injury_events_write `for all` waere wieder da).
-- Ein erneutes 0146 laesst 0165 stehen; 0156 bricht danach ab: erst Rueckweg
-- 0165, Rueckweg 0161, dann 0156, 0161, 0165.
-- 0165 gibt anon und PUBLIC nichts; 0155 muss danach nicht noch einmal laufen.
-- Rueckweg: supabase/rueckweg/0165_rueckweg.sql – er OEFFNET H1 bis H3 wieder,
-- und zwar VOR einem Rueckweg 0161.
--
-- ============================================================
-- ABFRAGEN VOR DEM EINSPIELEN (aendern nichts, ohne Platzhalter; im SQL-Editor
-- laeuft alles als postgres und sieht alle Zeilen):
--
-- 1) Trainer mit staff_teams-Zeile: wer traegt dort ab 0165 nicht mehr ein?
--
--   select case when p.team_id is null then 'trainer ohne team_id (traegt in der App nirgends ein)'
--               when st.team_id = p.team_id then 'trainer, Zuordnung = eigene Mannschaft (bleibt)'
--               else 'trainer, Zuordnung fremde Mannschaft (traegt dort ab 0165 nicht mehr ein)' end as fall,
--          count(distinct p.id) as konten,
--          count(*) as zuordnungen
--   from public.staff_teams st
--   join public.profiles p on p.id = st.profile_id
--   where p.role::text = 'trainer'
--   group by 1
--   order by 1;
--
-- Erwartet: keine Zeile (Vermutung; ich kann die echte Datenbank nicht
-- pruefen, die Abfrage bestaetigt oder widerlegt es). Eine Zeile „fremde
-- Mannschaft“ oder „ohne team_id“: bitte melden, bevor 0165 laeuft.
--
-- 2) Zur Einordnung (aendert an 0165 nichts):
--
--   select count(*) filter (where p.role::text = 'athletic_trainer' and p.team_id is not null
--                             and not exists (select 1 from public.staff_teams s
--                                             where s.profile_id = p.id and s.team_id = p.team_id)) as at_team_id_ohne_zuordnung_dort,
--          count(*) filter (where p.role::text = 'trainer') as trainer_konten,
--          count(*) filter (where p.role::text = 'admin') as admin_konten,
--          (select count(*) from public.injury_events) as injury_events_zeilen
--   from public.profiles p;
--
-- at_team_id_ohne_zuordnung_dort > 0: Diese Athletiktrainer tragen in der App
-- fuer ihre profiles.team_id ein und scheitern schon heute an der Datenbank
-- (H4, vorbestehend, eigener Befund). trainer_konten und admin_konten: Sie
-- setzen ab 0165 ueber die Schnittstelle keine Position, kein Geburtsdatum und
-- keine Groesse mehr (die App bot es ihnen nie an). injury_events_zeilen: Die
-- Zeilen bleiben und bleiben lesbar; nur Anlegen, Aendern und Loeschen mit
-- einem angemeldeten Konto faellt weg.
--
-- Wer frueher geschrieben hat, zeigt keine Abfrage: daily_loads, cmj_tests,
-- submax_hr_tests und injury_events haben keine Autorenspalte, und die beiden
-- Funktionen hinterlassen keine Spur in profiles (Satz 3).
--
-- WAS DIE SELBSTPRUEFUNG NICHT SIEHT: TRUNCATE. authenticated hat lokal das
-- Tabellenrecht TRUNCATE auf den vier Tabellen, und TRUNCATE kennt keine
-- Zeilenregel (Befund ath-88g); ueber die Schnittstelle ist es nach heutigem
-- Lesen nicht erreichbar (ungeprueft). 0165 nimmt das Recht nicht weg.
-- Schreibwege in Funktionen sucht sie nur fuer injury_events, mit derselben
-- Grenze wie 0164 (kein dynamisches SQL, keine anderen Schemata, kein merge).
-- ============================================================

-- (begin entfernt)
set local lock_timeout = '5s';

-- ---------- Vorher: Stand pruefen, sonst Abbruch ohne Aenderung ----------
do $pruef$
declare
  -- Je Regel: Tabelle|Name|Befehl|permissive|Rollen|using|with check, wie pg_policies sie zeigt.
  soll_drei constant text[] := array[
    'cmj_tests|cmj_delete|DELETE|PERMISSIVE|{public}|can_enter_player(player_id)|',
    'cmj_tests|cmj_insert|INSERT|PERMISSIVE|{public}||can_enter_player(player_id)',
    'cmj_tests|cmj_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'cmj_tests|cmj_update|UPDATE|PERMISSIVE|{public}|can_enter_player(player_id)|can_enter_player(player_id)',
    'daily_loads|daily_loads_delete|DELETE|PERMISSIVE|{public}|can_enter_player(player_id)|',
    'daily_loads|daily_loads_insert|INSERT|PERMISSIVE|{public}||can_enter_player(player_id)',
    'daily_loads|daily_loads_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'daily_loads|daily_loads_update|UPDATE|PERMISSIVE|{public}|can_enter_player(player_id)|can_enter_player(player_id)',
    'submax_hr_tests|submax_delete|DELETE|PERMISSIVE|{public}|can_enter_player(player_id)|',
    'submax_hr_tests|submax_insert|INSERT|PERMISSIVE|{public}||can_enter_player(player_id)',
    'submax_hr_tests|submax_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'submax_hr_tests|submax_update|UPDATE|PERMISSIVE|{public}|can_enter_player(player_id)|can_enter_player(player_id)'
  ];
  ie_0161 constant text[] := array[
    'injury_events|injury_events_delete|DELETE|PERMISSIVE|{public}|can_enter_player(player_id)|',
    'injury_events|injury_events_insert|INSERT|PERMISSIVE|{public}||can_enter_player(player_id)',
    'injury_events|injury_events_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'injury_events|injury_events_update|UPDATE|PERMISSIVE|{public}|can_enter_player(player_id)|can_enter_player(player_id)'
  ];
  ie_0064 constant text[] := array[
    'injury_events|injury_events_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'injury_events|injury_events_write|ALL|PERMISSIVE|{public}|can_coach_player(player_id)|can_coach_player(player_id)'
  ];
  ie_0165 constant text[] := array[
    'injury_events|injury_events_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|'
  ];
  -- md5 des Rumpfs mit zusammengefassten Leerzeichen (wie 0156/0158/0161/0164):
  enter_0161 constant text := 'f203c262eee470a8894de38343e0e12e';     -- can_enter_player wie 0161
  enter_0165 constant text := 'bf179c835f342473533df96047c13182';                       -- can_enter_player wie 0165
  meta_0156 constant text := 'a9f348fa986ec0780ba4078b1751f1bc';      -- set_player_meta wie 0156
  meta_0122 constant text := '9dd5cf12d453ac50dab77c3369d442a3';      -- set_player_meta wie 0122 (current_date)
  position_0115 constant text := 'b7c9f16048b468ac01b0c3257fdd5b41';  -- set_player_position wie 0115
  ist text[];
  fehlt text;
  roh text;
  r record;
begin
  if to_regprocedure('public.set_player_meta(uuid, date, boolean, integer, boolean)') is null
     or to_regprocedure('public.set_player_position(uuid, text)') is null
     or to_regprocedure('public.can_manage_player(uuid)') is null
     or to_regprocedure('public.is_athletic_trainer()') is null
     or to_regprocedure('public.coaches_team(uuid)') is null then
    raise exception '0165 abgebrochen: set_player_meta, set_player_position, can_manage_player, is_athletic_trainer oder coaches_team fehlt. Nichts wurde geaendert, Ausgabe an Claude.';
  end if;
  if to_regprocedure('public.can_enter_player(uuid)') is null then
    raise exception '0165 abgebrochen: can_enter_player fehlt, 0161 ist nicht eingespielt (oder ihr Rueckweg lief). Erst 0161, dann 0165. Nichts wurde geaendert, Ausgabe an Claude.';
  end if;

  -- can_enter_player: 0161 oder schon 0165.
  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into roh
  from pg_proc where oid = to_regprocedure('public.can_enter_player(uuid)');
  if roh = enter_0161 then
    raise notice '0165: can_enter_player vorher wie 0161';
  elsif roh = enter_0165 then
    raise notice '0165: can_enter_player vorher schon wie 0165 (zweiter Lauf)';
  else
    raise exception '0165 abgebrochen: Der Rumpf von can_enter_player (md5 %) ist weder der aus 0161 noch der aus 0165 (ausserhalb des Repos geaendert?). Nichts wurde geaendert, Ausgabe an Claude.', roh;
  end if;

  -- Ausfuehrrechte wie nach 0155: ausdruecklich fuer authenticated, keines fuer
  -- PUBLIC oder anon. Sonst gaebe das grant unten etwas Neues, und die
  -- Selbstpruefung (Rechteliste vorher gleich nachher) braeche ab.
  select string_agg(x.f::regprocedure::text || ' ' || x.was, ', ') into fehlt
  from (
    select fn.oid as f, 'authenticated ohne ausdrueckliches EXECUTE' as was
    from (values (to_regprocedure('public.set_player_meta(uuid, date, boolean, integer, boolean)')),
                 (to_regprocedure('public.set_player_position(uuid, text)')),
                 (to_regprocedure('public.can_enter_player(uuid)'))) fn(oid)
    where not exists (select 1 from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                      where p.oid = fn.oid and a.grantee = 'authenticated'::regrole and a.privilege_type = 'EXECUTE')
    union all
    select fn.oid, 'PUBLIC oder anon hat EXECUTE'
    from (values (to_regprocedure('public.set_player_meta(uuid, date, boolean, integer, boolean)')),
                 (to_regprocedure('public.set_player_position(uuid, text)')),
                 (to_regprocedure('public.can_enter_player(uuid)'))) fn(oid)
    where exists (select 1 from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                  where p.oid = fn.oid and a.grantee in (0, 'anon'::regrole) and a.privilege_type = 'EXECUTE')
  ) x;
  if fehlt is not null then
    raise exception '0165 abgebrochen: Die Ausfuehrrechte sind nicht wie nach 0155 (%). Erst 0155, dann 0165. Nichts wurde geaendert, Ausgabe an Claude.', fehlt;
  end if;

  -- set_player_meta und set_player_position: je drei Staende. „wie 0161“ und
  -- „wie 0165“ heisst: zurueckgetauscht genau der alte Rumpf.
  for r in
    select x.name, x.alt, x.nach, p.oid as fn,
           md5(regexp_replace(btrim(p.prosrc), '\s+', ' ', 'g')) as roh,
           md5(regexp_replace(btrim(replace(p.prosrc, 'can_enter_player', 'can_coach_player')), '\s+', ' ', 'g')) as von_0161,
           md5(regexp_replace(btrim(replace(p.prosrc, 'can_edit_player_meta', 'can_coach_player')), '\s+', ' ', 'g')) as von_0165,
           position('can_enter_player' in p.prosrc) > 0 as nennt_enter,
           position('can_edit_player_meta' in p.prosrc) > 0 as nennt_meta
    from (values ('set_player_meta', 'public.set_player_meta(uuid, date, boolean, integer, boolean)', 'a9f348fa986ec0780ba4078b1751f1bc', '0156'),
                 ('set_player_position', 'public.set_player_position(uuid, text)', 'b7c9f16048b468ac01b0c3257fdd5b41', '0115')) x(name, sig, alt, nach)
    join pg_proc p on p.oid = to_regprocedure(x.sig)
    order by x.name
  loop
    if r.roh = r.alt then
      raise notice '0165: % vorher wie % (mit can_coach_player)', r.name, r.nach;
    elsif r.nennt_enter and not r.nennt_meta and r.von_0161 = r.alt then
      raise notice '0165: % vorher wie 0161', r.name;
    elsif r.nennt_meta and not r.nennt_enter and r.von_0165 = r.alt then
      raise notice '0165: % vorher schon wie 0165 (zweiter Lauf)', r.name;
    elsif r.name = 'set_player_meta' and r.roh = meta_0122 then
      raise exception '0165 abgebrochen: set_player_meta rechnet noch mit current_date (Rumpf wie 0122): 0156 fehlt oder 0122 lief erneut. Erst 0156, dann 0165. Nichts wurde geaendert, Ausgabe an Claude.';
    else
      raise exception '0165 abgebrochen: Der Rumpf von % (md5 %) ist weder der aus % noch der aus 0161 noch der aus 0165 (ausserhalb des Repos geaendert?). Nichts wurde geaendert, Ausgabe an Claude.', r.name, r.roh, r.nach;
    end if;
  end loop;

  -- Regeln der drei Messwert-Tabellen: genau wie nach 0161.
  ist := array(
    select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
           || coalesce(qual, '') || '|' || coalesce(with_check, '')
    from pg_policies where schemaname = 'public' and tablename in ('daily_loads', 'cmj_tests', 'submax_hr_tests'));
  if not (ist @> soll_drei and soll_drei @> ist) then
    raise exception E'0165 abgebrochen: Die Regeln von daily_loads, cmj_tests oder submax_hr_tests sind nicht wie nach 0161. Fragen sie can_coach_player, fehlt 0161 (oder ihr Rueckweg lief): erst 0161, dann 0165; steht dort eine `for all`-Regel …_write, fehlt 0153. Nichts wurde geaendert, Ausgabe an Claude.\n  unerwartet: %\n  fehlt: %',
      coalesce((select string_agg(x, ' ; ') from unnest(ist) x where x <> all(soll_drei)), '-'),
      coalesce((select string_agg(x, ' ; ') from unnest(soll_drei) x where x <> all(ist)), '-');
  end if;

  -- injury_events: 0161, 0064 (erneuter Teil) oder schon 0165.
  ist := array(
    select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
           || coalesce(qual, '') || '|' || coalesce(with_check, '')
    from pg_policies where schemaname = 'public' and tablename = 'injury_events');
  drop table if exists pg_temp.vor_0165_stand;
  create temp table vor_0165_stand (tabelle text primary key, stand text not null) on commit drop;
  if ist @> ie_0161 and ie_0161 @> ist then
    insert into pg_temp.vor_0165_stand values ('injury_events', '0161');
  elsif ist @> ie_0064 and ie_0064 @> ist then
    insert into pg_temp.vor_0165_stand values ('injury_events', '0064');
  elsif ist @> ie_0165 and ie_0165 @> ist then
    insert into pg_temp.vor_0165_stand values ('injury_events', '0165');
  else
    raise exception '0165 abgebrochen: Die Regeln von injury_events sind weder wie nach 0161 noch wie nach 0064 noch wie nach 0165: %. Nichts wurde geaendert, Ausgabe an Claude.',
      coalesce(array_to_string(ist, ' ; '), '-');
  end if;
  raise notice '0165: injury_events vorher wie %', (select stand from pg_temp.vor_0165_stand);

  -- Stand fuer die Selbstpruefung: Merkmale der drei Funktionen, alle Regeln in public.
  drop table if exists pg_temp.vor_0165_funktionen;
  create temp table vor_0165_funktionen on commit drop as
  select p.oid, concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                   p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                   p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                   pg_get_function_arguments(p.oid), pg_get_function_result(p.oid)) as merkmale
  from pg_proc p
  where p.oid in (to_regprocedure('public.set_player_meta(uuid, date, boolean, integer, boolean)'),
                  to_regprocedure('public.set_player_position(uuid, text)'),
                  to_regprocedure('public.can_enter_player(uuid)'));

  drop table if exists pg_temp.vor_0165_regeln;
  create temp table vor_0165_regeln on commit drop as
  select tablename::text as tabelle, policyname::text as regel, permissive, roles::text as rollen, cmd,
         coalesce(qual, '') as qual, coalesce(with_check, '') as with_check
  from pg_policies where schemaname = 'public';
end
$pruef$;

-- ---------- Messwerte: wer fuer einen Athleten eintraegt ----------
-- darfAthlet/darfTeam (src/lib/auth/teamZugangServer.ts) mit MANAGER_ROLES;
-- Athletiktrainer nur ueber staff_teams (H4, Kopf). Ein Zugriff auf profiles
-- je Seite. Nie null (Kopf).
create or replace function public.can_enter_player(p uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles me
    join public.profiles pl on pl.id = p
    where me.id = auth.uid()
      and (
        me.role::text = 'admin'
        or (me.role::text = 'trainer' and me.team_id is not null and me.team_id = pl.team_id)
        or (me.role::text = 'athletic_trainer' and public.coaches_team(pl.team_id))
      )
  );
$$;

revoke all on function public.can_enter_player(uuid) from public, anon;
grant execute on function public.can_enter_player(uuid) to authenticated, service_role;

-- ---------- Stammdaten: wer Position, Geburtsdatum und Groesse setzt ----------
-- requireAthleticTrainer (src/lib/auth.ts) UND die Mannschaft des Athleten
-- (can_manage_player) UND das Ziel ist ein Athlet. Nie null (Kopf).
create or replace function public.can_edit_player_meta(p uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles pl
    where pl.id = p and pl.role::text = 'player'
  ) and public.is_athletic_trainer() and public.can_manage_player(p);
$$;

revoke all on function public.can_edit_player_meta(uuid) from public, anon;
grant execute on function public.can_edit_player_meta(uuid) to authenticated, service_role;

-- ---------- set_player_position (0115), nur die Rechtepruefung getauscht ----------
create or replace function public.set_player_position(
  p_player   uuid,
  p_position text
)
returns int
language plpgsql
security definer
set search_path = public
as $$
declare
  n int;
  clean text;
begin
  -- Die Berechtigung ist dieselbe wie beim Erfassen von Tageswerten: Wer für
  -- einen Athleten Belastung eintragen darf, darf auch seine Position pflegen.
  if not public.can_edit_player_meta(p_player) then
    return 0;
  end if;

  -- Leerer Text heisst „keine Angabe" und wird zu NULL – sonst unterscheidet
  -- die Auswertung zwischen '' und NULL, obwohl beides dasselbe bedeutet.
  clean := nullif(btrim(coalesce(p_position, '')), '');
  -- Eine Positionsangabe ist ein kurzes Wort, kein Aufsatz.
  if clean is not null and length(clean) > 40 then
    clean := left(clean, 40);
  end if;

  update public.profiles
     set position = clean
   where id = p_player
     and role::text = 'player';

  get diagnostics n = row_count;
  return n;
end;
$$;

grant execute on function public.set_player_position(uuid, text) to authenticated;

-- ---------- set_player_meta (0156), nur die Rechtepruefung getauscht ----------
create or replace function public.set_player_meta(
  p_player        uuid,
  p_birthdate     date,
  p_set_birthdate boolean,
  p_height_cm     int,
  p_set_height    boolean
)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  age_years int;
begin
  -- Dieselbe Berechtigung wie beim Erfassen von Tageswerten und beim Setzen
  -- der Position: Wer fuer einen Athleten Belastung eintragen darf, darf auch
  -- seine Stammdaten pflegen.
  if not public.can_edit_player_meta(p_player) then
    return 'denied';
  end if;

  if p_set_birthdate and p_birthdate is not null then
    if p_birthdate > (now() at time zone 'Europe/Berlin')::date then
      return 'birthdate';
    end if;
    age_years := extract(year from age((now() at time zone 'Europe/Berlin')::date, p_birthdate));
    -- Weit genug fuer einen U8-Nachwuchsspieler und einen Altherren-Trainer,
    -- eng genug fuer den Zahlendreher im Jahr.
    if age_years < 8 or age_years > 70 then
      return 'birthdate';
    end if;
  end if;

  if p_set_height and p_height_cm is not null then
    if p_height_cm < 120 or p_height_cm > 230 then
      return 'height';
    end if;
  end if;

  update public.profiles
  set
    -- NULL heisst „keine Angabe" und ist ein gueltiger Wert: Ein falsch
    -- eingetragenes Datum muss sich wieder entfernen lassen.
    birthdate = case when p_set_birthdate then p_birthdate else birthdate end,
    height_cm = case when p_set_height then p_height_cm::smallint else height_cm end
  where id = p_player;

  -- Kein Treffer heisst: den Athleten gibt es nicht (mehr). Nicht 'ok'.
  if not found then
    return 'denied';
  end if;

  return 'ok';
end;
$$;

grant execute on function public.set_player_meta(uuid, date, boolean, int, boolean) to authenticated;

-- ---------- injury_events: keine Schreibregel mehr ----------
-- Nur der Stand, der da ist; ein zweiter Lauf aendert nichts.
do $regeln$
begin
  if (select stand from pg_temp.vor_0165_stand where tabelle = 'injury_events') = '0161' then
    drop policy injury_events_insert on public.injury_events;
    drop policy injury_events_update on public.injury_events;
    drop policy injury_events_delete on public.injury_events;
  elsif (select stand from pg_temp.vor_0165_stand where tabelle = 'injury_events') = '0064' then
    drop policy injury_events_write on public.injury_events;
  end if;
end
$regeln$;

-- ---------- Kommentare: welche Frage welche Funktion beantwortet ----------
comment on function public.can_enter_player(uuid) is
  'Darf fuer den Athleten Messwerte eintragen (Schreibregeln von daily_loads, '
  'cmj_tests, submax_hr_tests): Admin jeden Athleten; Trainer nur mit '
  'profiles.team_id = Mannschaft des Athleten; Athletiktrainer ueber '
  'coaches_team (staff_teams). Wie darfAthlet/darfTeam der App, ohne den '
  'team_id-Zweig des Athletiktrainers (H4). Nie null. Jede neue Schreibregel '
  'auf Messwerten fragt diese Funktion, nie can_coach_player (0161, 0165).';
comment on function public.can_edit_player_meta(uuid) is
  'Darf Position, Geburtsdatum und Groesse des Athleten setzen '
  '(set_player_position, set_player_meta): Ziel ist ein Athlet UND '
  'is_athletic_trainer() UND can_manage_player (requireAthleticTrainer der '
  'App). Anders als can_plan_team nie der Admin. Nie null (0165, ath-6k8).';
comment on function public.set_player_position(uuid, text) is
  'Setzt profiles.position eines Athleten. Prueft can_edit_player_meta selbst '
  '(0165) und schreibt genau eine Spalte. Gibt die Zahl geaenderter Zeilen '
  'zurueck: 0 heisst fehlende Berechtigung, unbekannter Athlet oder Ziel ohne '
  'Athletenrolle.';
comment on function public.set_player_meta(uuid, date, boolean, integer, boolean) is
  'Setzt Geburtsdatum und Groesse eines Athleten. Prueft can_edit_player_meta '
  'selbst (0165). Antwortet ok, denied (fehlende Berechtigung, kein Athlet), '
  'birthdate oder height.';

-- ---------- Selbstpruefung, sonst Abbruch ----------
do $selbst$
declare
  abw text;
  tabellen constant text[] := array['cmj_tests', 'daily_loads', 'injury_events', 'submax_hr_tests'];
  soll_nachher constant text[] := array[
    'cmj_tests|cmj_delete|DELETE|PERMISSIVE|{public}|can_enter_player(player_id)|',
    'cmj_tests|cmj_insert|INSERT|PERMISSIVE|{public}||can_enter_player(player_id)',
    'cmj_tests|cmj_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'cmj_tests|cmj_update|UPDATE|PERMISSIVE|{public}|can_enter_player(player_id)|can_enter_player(player_id)',
    'daily_loads|daily_loads_delete|DELETE|PERMISSIVE|{public}|can_enter_player(player_id)|',
    'daily_loads|daily_loads_insert|INSERT|PERMISSIVE|{public}||can_enter_player(player_id)',
    'daily_loads|daily_loads_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'daily_loads|daily_loads_update|UPDATE|PERMISSIVE|{public}|can_enter_player(player_id)|can_enter_player(player_id)',
    'injury_events|injury_events_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'submax_hr_tests|submax_delete|DELETE|PERMISSIVE|{public}|can_enter_player(player_id)|',
    'submax_hr_tests|submax_insert|INSERT|PERMISSIVE|{public}||can_enter_player(player_id)',
    'submax_hr_tests|submax_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'submax_hr_tests|submax_update|UPDATE|PERMISSIVE|{public}|can_enter_player(player_id)|can_enter_player(player_id)'
  ];
  ist text[];
  n int;
begin
  -- 1. Merkmale der drei vorhandenen Funktionen (Rechteliste eingeschlossen) wie vorher.
  select string_agg(p.oid::regprocedure::text || E'\n    vorher:  ' || v.merkmale || E'\n    nachher: ' ||
           concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                     p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                     p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                     pg_get_function_arguments(p.oid), pg_get_function_result(p.oid)), E'\n  ')
    into abw
  from pg_temp.vor_0165_funktionen v join pg_proc p on p.oid = v.oid
  where v.merkmale is distinct from concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                     p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                     p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                     pg_get_function_arguments(p.oid), pg_get_function_result(p.oid));
  if abw is not null then
    raise exception E'0165 abgebrochen: Merkmale einer Funktion geaendert. Nichts wurde geaendert.\n  %', abw;
  end if;
  if (select count(*) from pg_temp.vor_0165_funktionen) <> 3 then
    raise exception '0165 abgebrochen: % statt 3 Funktionen geprueft. Nichts wurde geaendert.', (select count(*) from pg_temp.vor_0165_funktionen);
  end if;

  -- 2. Neue Rumpfe der beiden Stammdaten-Funktionen: can_edit_player_meta
  -- genau einmal, weder can_coach_player noch can_enter_player, und
  -- zurueckgetauscht genau der alte Rumpf (0156 bzw. 0115).
  select string_agg(x.name, ', ') into abw
  from (values ('set_player_meta', 'public.set_player_meta(uuid, date, boolean, integer, boolean)', 'a9f348fa986ec0780ba4078b1751f1bc'),
               ('set_player_position', 'public.set_player_position(uuid, text)', 'b7c9f16048b468ac01b0c3257fdd5b41')) x(name, sig, alt)
  join pg_proc p on p.oid = to_regprocedure(x.sig)
  where (length(p.prosrc) - length(replace(p.prosrc, 'can_edit_player_meta', ''))) / length('can_edit_player_meta') <> 1
     or position('can_coach_player' in p.prosrc) > 0
     or position('can_enter_player' in p.prosrc) > 0
     or md5(regexp_replace(btrim(replace(p.prosrc, 'can_edit_player_meta', 'can_coach_player')), '\s+', ' ', 'g')) <> x.alt;
  if abw is not null then
    raise exception '0165 abgebrochen: Der neue Rumpf von % weicht ausser der Rechtepruefung vom Repo ab. Nichts wurde geaendert.', abw;
  end if;
  if (select count(*) from pg_proc p
      where p.oid in (to_regprocedure('public.set_player_meta(uuid, date, boolean, integer, boolean)'),
                      to_regprocedure('public.set_player_position(uuid, text)'))) <> 2 then
    raise exception '0165 abgebrochen: set_player_meta oder set_player_position fehlt. Nichts wurde geaendert.';
  end if;

  -- 3. Beide Pruefungen: Rumpf wie im Repo, definer, stable, search_path,
  -- EXECUTE nur authenticated und service_role.
  select string_agg(x.name, ', ') into abw
  from (values ('can_enter_player', 'public.can_enter_player(uuid)', 'bf179c835f342473533df96047c13182'),
               ('can_edit_player_meta', 'public.can_edit_player_meta(uuid)', '530224a955c7bf392cb06b07ae299644')) x(name, sig, soll)
  left join pg_proc p on p.oid = to_regprocedure(x.sig)
  where p.oid is null
     or md5(regexp_replace(btrim(p.prosrc), '\s+', ' ', 'g')) <> x.soll
     or not (p.prosecdef and p.provolatile = 's' and p.proconfig::text = '{search_path=public}'
             and has_function_privilege('authenticated', p.oid, 'EXECUTE')
             and has_function_privilege('service_role', p.oid, 'EXECUTE')
             and not has_function_privilege('anon', p.oid, 'EXECUTE')
             and not exists (select 1 from aclexplode(p.proacl) a where a.grantee = 0));
  if abw is not null then
    raise exception '0165 abgebrochen: % weicht vom Repo ab oder hat nicht definer, stable, search_path=public und EXECUTE nur fuer authenticated/service_role. Nichts wurde geaendert.', abw;
  end if;

  -- 4. Regeln: die vier Tabellen genau wie nachher, jede andere Regel in
  -- public Zeichen fuer Zeichen wie vorher.
  ist := array(
    select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
           || coalesce(qual, '') || '|' || coalesce(with_check, '')
    from pg_policies where schemaname = 'public' and tablename = any (tabellen));
  if not (ist @> soll_nachher and soll_nachher @> ist) then
    raise exception E'0165 abgebrochen: Regeln der vier Tabellen nicht wie erwartet. Nichts wurde geaendert.\n  unerwartet: %\n  fehlt: %',
      coalesce((select string_agg(x, ' ; ') from unnest(ist) x where x <> all(soll_nachher)), '-'),
      coalesce((select string_agg(x, ' ; ') from unnest(soll_nachher) x where x <> all(ist)), '-');
  end if;
  select string_agg(format('%s.%s (%s)', x.tabelle, x.regel, x.seite), ', ') into abw
  from (
    (select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'erwartet, fehlt' as seite
       from pg_temp.vor_0165_regeln where tabelle <> all (tabellen)
     except
     select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'erwartet, fehlt'
       from pg_policies where schemaname = 'public' and tablename <> all (tabellen))
    union all
    (select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'unerwartet da'
       from pg_policies where schemaname = 'public' and tablename <> all (tabellen)
     except
     select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'unerwartet da'
       from pg_temp.vor_0165_regeln where tabelle <> all (tabellen))
  ) x;
  if abw is not null then
    raise exception '0165 abgebrochen: Regeln ausserhalb der vier Tabellen geaendert: %. Nichts wurde geaendert.', abw;
  end if;

  -- 5. Ueber ALLE Regeln in public: keine Schreibregel ausser der Akte-Notiz
  -- fragt can_coach_player; genau die neun Regeln fragen can_enter_player;
  -- keine Regel fragt can_edit_player_meta (sie ist nur fuer die Funktionen).
  select string_agg(tablename || '.' || policyname, ', ' order by 1) into abw from pg_policies
  where schemaname = 'public' and cmd <> 'SELECT'
    and position('can_coach_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0
    and not (tablename = 'injury_notes' and policyname = 'injury_notes_insert');
  if abw is not null then
    raise exception '0165 abgebrochen: Schreibregeln fragen can_coach_player: %. Nichts wurde geaendert.', abw;
  end if;
  select count(*) into n from pg_policies
  where schemaname = 'public' and position('can_enter_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0;
  if n <> 9 then
    raise exception '0165 abgebrochen: % statt 9 Regeln fragen can_enter_player. Nichts wurde geaendert.', n;
  end if;
  if exists (select 1 from pg_policies where schemaname = 'public'
             and position('can_edit_player_meta(' in coalesce(qual, '') || coalesce(with_check, '')) > 0) then
    raise exception '0165 abgebrochen: Eine Regel fragt can_edit_player_meta. Nichts wurde geaendert.';
  end if;

  -- 6. Wer fragt can_edit_player_meta: genau die beiden Funktionen.
  select string_agg(p.oid::regprocedure::text, ', ') into abw from pg_proc p
  where p.pronamespace not in ('pg_catalog'::regnamespace, 'information_schema'::regnamespace)
    and position('can_edit_player_meta' in p.prosrc) > 0
    and p.oid not in (to_regprocedure('public.set_player_meta(uuid, date, boolean, integer, boolean)'),
                      to_regprocedure('public.set_player_position(uuid, text)'));
  if abw is not null
     or (select count(*) from pg_proc p
         where p.oid in (to_regprocedure('public.set_player_meta(uuid, date, boolean, integer, boolean)'),
                         to_regprocedure('public.set_player_position(uuid, text)'))
           and position('can_edit_player_meta' in p.prosrc) > 0) <> 2 then
    raise exception '0165 abgebrochen: can_edit_player_meta fragen nicht genau set_player_meta und set_player_position (weitere: %). Nichts wurde geaendert.', coalesce(abw, '-');
  end if;

  -- 7. Kein Schreibweg an den Regeln vorbei: keine VOLATILE Funktion nennt
  -- can_coach_player (wie 0161), kein Ausloeser auf den vier Tabellen, keine
  -- Funktion in public schreibt in injury_events (Grenzen: Kopf).
  select string_agg(p.oid::regprocedure::text, ', ') into abw from pg_proc p
  where p.pronamespace not in ('pg_catalog'::regnamespace, 'information_schema'::regnamespace)
    and p.provolatile = 'v' and position('can_coach_player' in p.prosrc) > 0;
  if abw is not null then
    raise exception '0165 abgebrochen: Funktionen, die schreiben koennen, fragen can_coach_player: %. Ob sie ein Weg an den Regeln vorbei sind, klaert HG vorher. Nichts wurde geaendert, Ausgabe an Claude.', abw;
  end if;
  select string_agg(tgrelid::regclass::text || '.' || tgname, ', ') into abw from pg_trigger
  where not tgisinternal and tgrelid in ('public.daily_loads'::regclass, 'public.cmj_tests'::regclass,
                                         'public.submax_hr_tests'::regclass, 'public.injury_events'::regclass);
  if abw is not null then
    raise exception '0165 abgebrochen: Ausloeser auf den vier Tabellen, die keine Migration kennt: %. Nichts wurde geaendert, Ausgabe an Claude.', abw;
  end if;
  select string_agg(p.oid::regprocedure::text, ', ') into abw from pg_proc p
  where p.pronamespace = 'public'::regnamespace
    and p.prosrc ~* '(insert\s+into|update|delete\s+from)\s+(public\.)?injury_events\M';
  if abw is not null then
    raise exception '0165 abgebrochen: Funktionen schreiben in injury_events: %. Ob sie ein Weg an den Regeln vorbei sind, klaert HG vorher. Nichts wurde geaendert, Ausgabe an Claude.', abw;
  end if;

  raise notice '0165: Messwerte tragen Admin, Trainer der eigenen Mannschaft und zugeordneter Athletiktrainer ein (can_enter_player, 9 Regeln); Stammdaten nur der zugeordnete Athletiktrainer fuer Athleten (can_edit_player_meta); injury_events ohne Schreibregel; alle anderen Regeln unveraendert; Selbstpruefung ohne Abweichung.';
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
\echo '=== 0165_rueckweg.sql'
-- Rueckweg zu 0165: Eintragen wieder wie nach 0161.
--   - can_enter_player wieder wie in 0161 (Rolle trainer, athletic_trainer
--     oder admin UND can_coach_player), Rumpf woertlich;
--   - set_player_position und set_player_meta wieder wie in 0161 (fragen
--     can_enter_player), Rumpf woertlich;
--   - injury_events_insert/_update/_delete wieder wie in 0161;
--   - Kommentare an can_enter_player und set_player_position wie in 0161, an
--     set_player_meta keiner (wie vor 0165);
--   - can_edit_player_meta entfernt, ohne cascade.
--
-- ER OEFFNET H1 BIS H3 WIEDER: Ein Trainer mit staff_teams-Zeile traegt
-- danach ueber die Schnittstelle wieder Tageswerte, CMJ- und Submax-Tests fuer
-- diese Mannschaft ein; Trainer, Admin und der Athletiktrainer (auch fuer einen
-- Betreuer seiner Mannschaft als Ziel) setzen wieder Position, Geburtsdatum und
-- Groesse; Trainer, Athletiktrainer und Admin schreiben wieder injury_events
-- (die App bietet nichts davon an). Keine Daten gehen verloren.
--
-- SETZT VORAUS: den Stand nach 0165 (oder schon den nach 0161: zweiter Lauf)
-- und die Ausfuehrrechte wie nach 0155. Sonst bricht die Datei ohne Aenderung
-- ab. Darum VOR dem Rueckweg 0161: Der bricht nach 0165 ab (Rumpf von
-- set_player_meta weder wie 0161 noch wie 0156), also erst dieser, dann
-- Rueckweg 0161. Lief nach 0165 ein erneutes 0115 oder 0122: erst 0165 noch
-- einmal (bzw. 0156 und 0165), dann dieser.
-- Code: keiner noetig. Die Rechte der drei Funktionen bleiben, wie sie sind
-- (CREATE OR REPLACE behaelt die Rechteliste; die Selbstpruefung prueft es).
-- Darf zweimal laufen. 0165 ist danach erneut einspielbar; 0155 muss danach
-- nicht noch einmal laufen (gibt anon und PUBLIC nichts).
-- (begin entfernt)
set local lock_timeout = '5s';

do $pruef$
declare
  soll_drei constant text[] := array[
    'cmj_tests|cmj_delete|DELETE|PERMISSIVE|{public}|can_enter_player(player_id)|',
    'cmj_tests|cmj_insert|INSERT|PERMISSIVE|{public}||can_enter_player(player_id)',
    'cmj_tests|cmj_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'cmj_tests|cmj_update|UPDATE|PERMISSIVE|{public}|can_enter_player(player_id)|can_enter_player(player_id)',
    'daily_loads|daily_loads_delete|DELETE|PERMISSIVE|{public}|can_enter_player(player_id)|',
    'daily_loads|daily_loads_insert|INSERT|PERMISSIVE|{public}||can_enter_player(player_id)',
    'daily_loads|daily_loads_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'daily_loads|daily_loads_update|UPDATE|PERMISSIVE|{public}|can_enter_player(player_id)|can_enter_player(player_id)',
    'submax_hr_tests|submax_delete|DELETE|PERMISSIVE|{public}|can_enter_player(player_id)|',
    'submax_hr_tests|submax_insert|INSERT|PERMISSIVE|{public}||can_enter_player(player_id)',
    'submax_hr_tests|submax_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'submax_hr_tests|submax_update|UPDATE|PERMISSIVE|{public}|can_enter_player(player_id)|can_enter_player(player_id)'
  ];
  ie_0161 constant text[] := array[
    'injury_events|injury_events_delete|DELETE|PERMISSIVE|{public}|can_enter_player(player_id)|',
    'injury_events|injury_events_insert|INSERT|PERMISSIVE|{public}||can_enter_player(player_id)',
    'injury_events|injury_events_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'injury_events|injury_events_update|UPDATE|PERMISSIVE|{public}|can_enter_player(player_id)|can_enter_player(player_id)'
  ];
  ie_0165 constant text[] := array[
    'injury_events|injury_events_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|'
  ];
  enter_0161 constant text := 'f203c262eee470a8894de38343e0e12e';
  enter_0165 constant text := 'bf179c835f342473533df96047c13182';
  ist text[];
  roh text;
  fehlt text;
  r record;
begin
  if to_regprocedure('public.can_enter_player(uuid)') is null then
    raise exception '0165-Rueckweg abgebrochen: can_enter_player fehlt (Rueckweg 0161 schon gelaufen?). Nichts wurde geaendert, Ausgabe an Claude.';
  end if;
  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into roh
  from pg_proc where oid = to_regprocedure('public.can_enter_player(uuid)');
  if roh = enter_0165 then
    raise notice '0165-Rueckweg: can_enter_player vorher wie 0165';
  elsif roh = enter_0161 then
    raise notice '0165-Rueckweg: can_enter_player vorher schon wie 0161 (zweiter Lauf)';
  else
    raise exception '0165-Rueckweg abgebrochen: Der Rumpf von can_enter_player (md5 %) ist weder der aus 0165 noch der aus 0161. Nichts wurde geaendert, Ausgabe an Claude.', roh;
  end if;

  -- Beide Stammdaten-Funktionen: Rumpf aus 0165 oder schon aus 0161 (je
  -- zurueckgetauscht genau der alte Rumpf 0156 bzw. 0115).
  for r in
    select x.name, x.alt, p.oid as fn,
           md5(regexp_replace(btrim(replace(p.prosrc, 'can_edit_player_meta', 'can_coach_player')), '\s+', ' ', 'g')) as von_0165,
           md5(regexp_replace(btrim(replace(p.prosrc, 'can_enter_player', 'can_coach_player')), '\s+', ' ', 'g')) as von_0161,
           position('can_edit_player_meta' in p.prosrc) > 0 as nennt_meta,
           position('can_enter_player' in p.prosrc) > 0 as nennt_enter,
           md5(regexp_replace(btrim(p.prosrc), '\s+', ' ', 'g')) as roh
    from (values ('set_player_meta', 'public.set_player_meta(uuid, date, boolean, integer, boolean)', 'a9f348fa986ec0780ba4078b1751f1bc'),
                 ('set_player_position', 'public.set_player_position(uuid, text)', 'b7c9f16048b468ac01b0c3257fdd5b41')) x(name, sig, alt)
    left join pg_proc p on p.oid = to_regprocedure(x.sig)
    order by x.name
  loop
    if r.fn is null then
      raise exception '0165-Rueckweg abgebrochen: % fehlt. Nichts wurde geaendert, Ausgabe an Claude.', r.name;
    end if;
    if r.nennt_meta and not r.nennt_enter and r.von_0165 = r.alt then
      raise notice '0165-Rueckweg: % vorher wie 0165', r.name;
    elsif r.nennt_enter and not r.nennt_meta and r.von_0161 = r.alt then
      raise notice '0165-Rueckweg: % vorher schon wie 0161 (zweiter Lauf)', r.name;
    else
      raise exception '0165-Rueckweg abgebrochen: Der Rumpf von % (md5 %) ist weder der aus 0165 noch der aus 0161 (lief 0115 oder 0122 erneut? Dann erst 0165 noch einmal, nach 0122 vorher 0156). Nichts wurde geaendert, Ausgabe an Claude.', r.name, r.roh;
    end if;
  end loop;

  -- Ausfuehrrechte wie nach 0155 (sonst stimmte der Vergleich der Merkmale
  -- nicht mit dem Stand nach 0161).
  select string_agg(x.f::regprocedure::text || ' ' || x.was, ', ') into fehlt
  from (
    select fn.oid as f, 'authenticated ohne ausdrueckliches EXECUTE' as was
    from (values (to_regprocedure('public.set_player_meta(uuid, date, boolean, integer, boolean)')),
                 (to_regprocedure('public.set_player_position(uuid, text)')),
                 (to_regprocedure('public.can_enter_player(uuid)'))) fn(oid)
    where not exists (select 1 from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                      where p.oid = fn.oid and a.grantee = 'authenticated'::regrole and a.privilege_type = 'EXECUTE')
    union all
    select fn.oid, 'PUBLIC oder anon hat EXECUTE'
    from (values (to_regprocedure('public.set_player_meta(uuid, date, boolean, integer, boolean)')),
                 (to_regprocedure('public.set_player_position(uuid, text)')),
                 (to_regprocedure('public.can_enter_player(uuid)'))) fn(oid)
    where exists (select 1 from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                  where p.oid = fn.oid and a.grantee in (0, 'anon'::regrole) and a.privilege_type = 'EXECUTE')
  ) x;
  if fehlt is not null then
    raise exception '0165-Rueckweg abgebrochen: Die Ausfuehrrechte sind nicht wie nach 0155 (%). Lief der Rueckweg 0155 schon? Erst diesen Rueckweg, dann Rueckweg 0155. Nichts wurde geaendert, Ausgabe an Claude.', fehlt;
  end if;

  ist := array(
    select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
           || coalesce(qual, '') || '|' || coalesce(with_check, '')
    from pg_policies where schemaname = 'public' and tablename in ('daily_loads', 'cmj_tests', 'submax_hr_tests'));
  if not (ist @> soll_drei and soll_drei @> ist) then
    raise exception '0165-Rueckweg abgebrochen: Die Regeln von daily_loads, cmj_tests oder submax_hr_tests sind nicht wie nach 0161/0165. Nichts wurde geaendert, Ausgabe an Claude.';
  end if;

  ist := array(
    select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
           || coalesce(qual, '') || '|' || coalesce(with_check, '')
    from pg_policies where schemaname = 'public' and tablename = 'injury_events');
  drop table if exists pg_temp.vor_0165_rueckweg_stand;
  create temp table vor_0165_rueckweg_stand (tabelle text primary key, stand text not null) on commit drop;
  if ist @> ie_0165 and ie_0165 @> ist then
    insert into pg_temp.vor_0165_rueckweg_stand values ('injury_events', '0165');
  elsif ist @> ie_0161 and ie_0161 @> ist then
    insert into pg_temp.vor_0165_rueckweg_stand values ('injury_events', '0161');
  else
    raise exception '0165-Rueckweg abgebrochen: Die Regeln von injury_events sind weder wie nach 0165 noch wie nach 0161 (lief ein Teil von 0064 erneut? Dann erst 0165 noch einmal): %. Nichts wurde geaendert, Ausgabe an Claude.',
      coalesce(array_to_string(ist, ' ; '), '-');
  end if;
  raise notice '0165-Rueckweg: injury_events vorher wie %', (select stand from pg_temp.vor_0165_rueckweg_stand);

  drop table if exists pg_temp.vor_0165_rueckweg_funktionen;
  create temp table vor_0165_rueckweg_funktionen on commit drop as
  select p.oid, concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                   p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                   p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                   pg_get_function_arguments(p.oid), pg_get_function_result(p.oid)) as merkmale
  from pg_proc p
  where p.oid in (to_regprocedure('public.set_player_meta(uuid, date, boolean, integer, boolean)'),
                  to_regprocedure('public.set_player_position(uuid, text)'),
                  to_regprocedure('public.can_enter_player(uuid)'));

  drop table if exists pg_temp.vor_0165_rueckweg_regeln;
  create temp table vor_0165_rueckweg_regeln on commit drop as
  select tablename::text as tabelle, policyname::text as regel, permissive, roles::text as rollen, cmd,
         coalesce(qual, '') as qual, coalesce(with_check, '') as with_check
  from pg_policies where schemaname = 'public';
end
$pruef$;

-- can_enter_player wie in 0161 (Rumpf woertlich)
create or replace function public.can_enter_player(p uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles me
    where me.id = auth.uid()
      and me.role::text in ('trainer', 'athletic_trainer', 'admin')
  ) and public.can_coach_player(p);
$$;

-- set_player_position wie in 0161 (Rumpf woertlich)
create or replace function public.set_player_position(
  p_player   uuid,
  p_position text
)
returns int
language plpgsql
security definer
set search_path = public
as $$
declare
  n int;
  clean text;
begin
  -- Die Berechtigung ist dieselbe wie beim Erfassen von Tageswerten: Wer für
  -- einen Athleten Belastung eintragen darf, darf auch seine Position pflegen.
  if not public.can_enter_player(p_player) then
    return 0;
  end if;

  -- Leerer Text heisst „keine Angabe" und wird zu NULL – sonst unterscheidet
  -- die Auswertung zwischen '' und NULL, obwohl beides dasselbe bedeutet.
  clean := nullif(btrim(coalesce(p_position, '')), '');
  -- Eine Positionsangabe ist ein kurzes Wort, kein Aufsatz.
  if clean is not null and length(clean) > 40 then
    clean := left(clean, 40);
  end if;

  update public.profiles
     set position = clean
   where id = p_player
     and role::text = 'player';

  get diagnostics n = row_count;
  return n;
end;
$$;

grant execute on function public.set_player_position(uuid, text) to authenticated;

-- set_player_meta wie in 0161 (Rumpf woertlich)
create or replace function public.set_player_meta(
  p_player        uuid,
  p_birthdate     date,
  p_set_birthdate boolean,
  p_height_cm     int,
  p_set_height    boolean
)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  age_years int;
begin
  -- Dieselbe Berechtigung wie beim Erfassen von Tageswerten und beim Setzen
  -- der Position: Wer fuer einen Athleten Belastung eintragen darf, darf auch
  -- seine Stammdaten pflegen.
  if not public.can_enter_player(p_player) then
    return 'denied';
  end if;

  if p_set_birthdate and p_birthdate is not null then
    if p_birthdate > (now() at time zone 'Europe/Berlin')::date then
      return 'birthdate';
    end if;
    age_years := extract(year from age((now() at time zone 'Europe/Berlin')::date, p_birthdate));
    -- Weit genug fuer einen U8-Nachwuchsspieler und einen Altherren-Trainer,
    -- eng genug fuer den Zahlendreher im Jahr.
    if age_years < 8 or age_years > 70 then
      return 'birthdate';
    end if;
  end if;

  if p_set_height and p_height_cm is not null then
    if p_height_cm < 120 or p_height_cm > 230 then
      return 'height';
    end if;
  end if;

  update public.profiles
  set
    -- NULL heisst „keine Angabe" und ist ein gueltiger Wert: Ein falsch
    -- eingetragenes Datum muss sich wieder entfernen lassen.
    birthdate = case when p_set_birthdate then p_birthdate else birthdate end,
    height_cm = case when p_set_height then p_height_cm::smallint else height_cm end
  where id = p_player;

  -- Kein Treffer heisst: den Athleten gibt es nicht (mehr). Nicht 'ok'.
  if not found then
    return 'denied';
  end if;

  return 'ok';
end;
$$;

grant execute on function public.set_player_meta(uuid, date, boolean, int, boolean) to authenticated;

-- injury_events wie in 0161 (nur im Stand 0165)
do $regeln$
begin
  if (select stand from pg_temp.vor_0165_rueckweg_stand where tabelle = 'injury_events') = '0165' then
    create policy injury_events_insert on public.injury_events for insert with check (public.can_enter_player(player_id));
    create policy injury_events_update on public.injury_events for update using (public.can_enter_player(player_id)) with check (public.can_enter_player(player_id));
    create policy injury_events_delete on public.injury_events for delete using (public.can_enter_player(player_id));
  end if;
end
$regeln$;

-- Kommentare wie in 0161; set_player_meta hatte vor 0165 keinen.
comment on function public.can_enter_player(uuid) is
  'Darf fuer den Athleten Messwerte eintragen (daily_loads, cmj_tests, '
  'submax_hr_tests, injury_events, set_player_position, set_player_meta): '
  'Rolle trainer, athletic_trainer oder admin (MANAGER_ROLES, src/lib/auth.ts) '
  'UND can_coach_player. Nie null. Jede neue Schreibregel auf Messwerten fragt '
  'diese Funktion, nie can_coach_player (0161, ath-pow).';
comment on function public.set_player_position(uuid, text) is
  'Setzt profiles.position eines Athleten. Prueft can_enter_player selbst '
  '(0161) und schreibt genau eine Spalte. Gibt die Zahl geaenderter Zeilen '
  'zurueck: 0 heisst fehlende Berechtigung, unbekannter Athlet oder Ziel ohne '
  'Athletenrolle.';
comment on function public.set_player_meta(uuid, date, boolean, integer, boolean) is null;

-- Danach fragt keine Funktion can_edit_player_meta mehr (beide oben ersetzt).
drop function if exists public.can_edit_player_meta(uuid);

do $selbst$
declare
  abw text;
  tabellen constant text[] := array['cmj_tests', 'daily_loads', 'injury_events', 'submax_hr_tests'];
  soll_0161 constant text[] := array[
    'cmj_tests|cmj_delete|DELETE|PERMISSIVE|{public}|can_enter_player(player_id)|',
    'cmj_tests|cmj_insert|INSERT|PERMISSIVE|{public}||can_enter_player(player_id)',
    'cmj_tests|cmj_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'cmj_tests|cmj_update|UPDATE|PERMISSIVE|{public}|can_enter_player(player_id)|can_enter_player(player_id)',
    'daily_loads|daily_loads_delete|DELETE|PERMISSIVE|{public}|can_enter_player(player_id)|',
    'daily_loads|daily_loads_insert|INSERT|PERMISSIVE|{public}||can_enter_player(player_id)',
    'daily_loads|daily_loads_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'daily_loads|daily_loads_update|UPDATE|PERMISSIVE|{public}|can_enter_player(player_id)|can_enter_player(player_id)',
    'injury_events|injury_events_delete|DELETE|PERMISSIVE|{public}|can_enter_player(player_id)|',
    'injury_events|injury_events_insert|INSERT|PERMISSIVE|{public}||can_enter_player(player_id)',
    'injury_events|injury_events_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'injury_events|injury_events_update|UPDATE|PERMISSIVE|{public}|can_enter_player(player_id)|can_enter_player(player_id)',
    'submax_hr_tests|submax_delete|DELETE|PERMISSIVE|{public}|can_enter_player(player_id)|',
    'submax_hr_tests|submax_insert|INSERT|PERMISSIVE|{public}||can_enter_player(player_id)',
    'submax_hr_tests|submax_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'submax_hr_tests|submax_update|UPDATE|PERMISSIVE|{public}|can_enter_player(player_id)|can_enter_player(player_id)'
  ];
  ist text[];
begin
  select string_agg(p.oid::regprocedure::text, ', ') into abw
  from pg_temp.vor_0165_rueckweg_funktionen v join pg_proc p on p.oid = v.oid
  where v.merkmale is distinct from concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                     p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                     p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                     pg_get_function_arguments(p.oid), pg_get_function_result(p.oid));
  if abw is not null or (select count(*) from pg_temp.vor_0165_rueckweg_funktionen) <> 3 then
    raise exception '0165-Rueckweg abgebrochen: Merkmale geaendert: %. Nichts wurde geaendert.', coalesce(abw, 'Zahl der Funktionen');
  end if;
  if (select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) from pg_proc
      where oid = to_regprocedure('public.can_enter_player(uuid)')) is distinct from 'f203c262eee470a8894de38343e0e12e' then
    raise exception '0165-Rueckweg abgebrochen: can_enter_player weicht von 0161 ab. Nichts wurde geaendert.';
  end if;
  select string_agg(x.name, ', ') into abw
  from (values ('set_player_meta', 'public.set_player_meta(uuid, date, boolean, integer, boolean)', 'a9f348fa986ec0780ba4078b1751f1bc'),
               ('set_player_position', 'public.set_player_position(uuid, text)', 'b7c9f16048b468ac01b0c3257fdd5b41')) x(name, sig, alt)
  join pg_proc p on p.oid = to_regprocedure(x.sig)
  where (length(p.prosrc) - length(replace(p.prosrc, 'can_enter_player', ''))) / length('can_enter_player') <> 1
     or position('can_coach_player' in p.prosrc) > 0
     or position('can_edit_player_meta' in p.prosrc) > 0
     or md5(regexp_replace(btrim(replace(p.prosrc, 'can_enter_player', 'can_coach_player')), '\s+', ' ', 'g')) <> x.alt;
  if abw is not null then
    raise exception '0165-Rueckweg abgebrochen: Der Rumpf von % ist nicht der aus 0161. Nichts wurde geaendert.', abw;
  end if;
  if to_regprocedure('public.can_edit_player_meta(uuid)') is not null then
    raise exception '0165-Rueckweg abgebrochen: can_edit_player_meta ist noch da. Nichts wurde geaendert.';
  end if;
  ist := array(
    select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
           || coalesce(qual, '') || '|' || coalesce(with_check, '')
    from pg_policies where schemaname = 'public' and tablename = any (tabellen));
  if not (ist @> soll_0161 and soll_0161 @> ist) then
    raise exception '0165-Rueckweg abgebrochen: Regeln der vier Tabellen nicht wie nach 0161. Nichts wurde geaendert.';
  end if;
  select string_agg(format('%s.%s (%s)', x.tabelle, x.regel, x.seite), ', ') into abw
  from (
    (select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'erwartet, fehlt' as seite
       from pg_temp.vor_0165_rueckweg_regeln where tabelle <> all (tabellen)
     except
     select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'erwartet, fehlt'
       from pg_policies where schemaname = 'public' and tablename <> all (tabellen))
    union all
    (select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'unerwartet da'
       from pg_policies where schemaname = 'public' and tablename <> all (tabellen)
     except
     select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'unerwartet da'
       from pg_temp.vor_0165_rueckweg_regeln where tabelle <> all (tabellen))
  ) x;
  if abw is not null then
    raise exception '0165-Rueckweg abgebrochen: Regeln ausserhalb der vier Tabellen geaendert: %. Nichts wurde geaendert.', abw;
  end if;
  raise notice '0165-Rueckweg: Eintragen wieder wie nach 0161 (Trainer mit staff_teams-Zeile, Admin und Trainer bei Stammdaten, injury_events wieder offen); Selbstpruefung ohne Abweichung.';
end
$selbst$;

-- (commit entfernt)

\echo '=== Schritt 1 R165'
set local search_path to default;
select 'S1-R165|' || q.migration || '|' || q.da from (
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
\echo '=== 0165_eintragen_wie_app.sql'
-- ============================================================
-- 0165: Eintragen in der Datenbank nur, was die App anbietet
--       (ath-6k8; H1 bis H3 der Planpruefung ath-pow)
-- ============================================================
-- WAS FALSCH WAR (nach 0161). `can_enter_player` (0161) ist „Rolle trainer,
-- athletic_trainer oder admin UND can_coach_player“. can_coach_player kennt
-- ueber coaches_team jede staff_teams-Zeile, ohne nach der Rolle zu fragen.
-- Damit war die Datenbank an drei Stellen weiter als die Server-Aktionen der
-- App:
--   H1  Ein Trainer mit staff_teams-Zeile trug ueber die Schnittstelle
--       Tageswerte, CMJ- und Submax-Tests fuer diese Mannschaft ein. Die App
--       laesst ihn nur fuer seine profiles.team_id eintragen (darfTeam).
--   H2  set_player_position und set_player_meta fragten can_enter_player: Auch
--       Trainer und Admin setzten Position, Geburtsdatum und Groesse. Die App
--       bietet beides nur dem Athletiktrainer an (requireAthleticTrainer).
--       set_player_meta prueft dazu die Rolle des Ziels nicht: Ein
--       Athletiktrainer setzte Geburtsdatum und Groesse auch eines Trainers
--       oder Physios seiner Mannschaft; die App bietet nur Athleten an
--       (`.eq("role", "player")` vor dem Aufruf, src/app/hub/actions.ts:481).
--   H3  injury_events: drei Schreibregeln (0161), aber kein Schreiber in der
--       App; gelesen wird die Tabelle nur in
--       src/app/admin/monitoring/validierung/page.tsx.
-- HG 28.12.2026: „Trainer und Admins ueber die Schnittstelle nur, was die App
-- anbietet“; Gate A: der Admin behaelt die Messwerte (Massstab: was die
-- Server-Aktionen erlauben, wie can_plan_team in 0158).
--
-- DIE REGELN – woertlich aus der App:
--
-- src/lib/auth.ts:84-93 (requireManager, vor jedem Eintragen von Tageswerten,
-- CMJ und Submax; der CMJ-Import fragt das engere requireManagerWrite, Admin
-- oder Athletiktrainer, auth.ts:160-166):
--   const MANAGER_ROLES = ["admin", "trainer", "athletic_trainer"] as const;
--   ...
--   if (!(MANAGER_ROLES as readonly string[]).includes(profile.role)) {
--     redirect("/training");
--   }
--
-- src/lib/auth/teamZugangServer.ts:64-77 (darfAthlet) und 35-46 (darfTeam):
--   if (!playerId) return false;
--   if (profil.role === "admin") return true;
--   ...
--   return darfTeam(profil, teamId);
--
--   if (!teamId) return false;
--   if (profil.role === "admin") return true;
--   if (profil.role === "trainer" || profil.role === "player")
--     return profil.team_id === teamId;
--   return darfTeamSehen(profil, await betreuteTeamIds(profil.id), teamId);
--
-- src/lib/auth/teamZugang.ts:77-78 (darfTeamSehen, Athletiktrainer und Physio):
--   if (staffTeamIds.includes(teamId)) return true;
--   return profil.team_id != null && profil.team_id === teamId;
--
-- src/lib/auth.ts:131-141 (requireAthleticTrainer, vor set_player_meta in
-- src/app/hub/actions.ts:473 und set_player_position in
-- src/app/admin/analyse/einrichtung/actions.ts:155):
--   if (profile.role === "athletic_trainer") return profile;
--   redirect( ... );
--
-- UEBERSETZT:
--   can_enter_player(p)      (Messwerte: daily_loads, cmj_tests, submax_hr_tests)
--     Admin:            jeder Athlet, den es gibt (wie bisher ueber
--                       is_strict_admin; `darfAthlet` gibt beim Admin true);
--     Trainer:          nur, wenn seine profiles.team_id die Mannschaft des
--                       Athleten ist (`profil.team_id === teamId`, teamId nie
--                       leer); eine staff_teams-Zeile zaehlt nicht mehr;
--     Athletiktrainer:  ueber coaches_team (staff_teams), wie bisher;
--     sonst niemand. Eine Abfrage `exists (…)`: nie null, auch ohne Profil,
--     ohne Mannschaft, fuer einen Athleten ohne Mannschaft (dann nur der Admin).
--   can_edit_player_meta(p)  (Stammdaten: set_player_position, set_player_meta)
--     Ziel ist ein Athlet (role player) UND is_athletic_trainer() UND
--     can_manage_player(p). Die Frage „Athletiktrainer, der die Mannschaft des
--     Athleten betreut“ beantworten is_athletic_trainer (0015) und
--     can_manage_player (0015/0158) schon; kein eigener Blick in staff_teams
--     (Satz 1). can_plan_team schliesst den Admin ein, is_athletic_trainer()
--     nimmt ihn heraus. Drei exists-Ausdruecke: nie null.
--
-- BLEIBT BEWUSST ANDERS ALS DIE APP (H4, schon vorher so, eigener Befund): Ein
-- Athletiktrainer, der nur ueber profiles.team_id zugeordnet ist, traegt in der
-- App ein (darfTeamSehen), in der Datenbank nicht (coaches_team kennt nur
-- staff_teams). 0165 verengt, sie erweitert nicht.
--
-- WER WAS DARF, ab 0165 (je ueber die Schnittstelle):
--   Admin            Messwerte jedes Athleten; keine Stammdaten; injury_events nicht
--   Trainer          Messwerte der Athleten seiner profiles.team_id; keine
--                    Stammdaten; injury_events nicht
--   Athletiktrainer  Messwerte und Stammdaten der Athleten seiner
--                    staff_teams-Mannschaften; injury_events nicht
--   Physio, Athlet   nichts davon (wie nach 0161)
-- Lesen aendert sich fuer niemanden. Der Dienstzugang (Selbsterfassung der
-- Athleten, Anlegen von Athleten mit Geburtsdatum und Position, eigene Groesse,
-- Saat) ist von RLS und diesen Funktionen nicht betroffen.
--
-- WAS 0165 TUT, eine Transaktion:
--   - can_enter_player neu (gleiche Signatur und Eigenschaften); die neun
--     Regeln aus 0153 fragen sie weiter und bleiben Zeichen fuer Zeichen;
--   - can_edit_player_meta neu (stable, security definer, search_path=public,
--     EXECUTE nur authenticated und service_role);
--   - set_player_position (0115) und set_player_meta (0156): Rumpf Zeichen fuer
--     Zeichen, nur die Rechtepruefung -> can_edit_player_meta (die
--     Selbstpruefung tauscht zurueck und vergleicht den md5 mit 0115/0156). Die
--     Saetze IM Rumpf („dieselbe Berechtigung wie beim Erfassen von
--     Tageswerten“) stimmen damit nicht mehr; sie bleiben, damit der Vergleich
--     Zeichen fuer Zeichen moeglich ist. Was gilt, sagt der Kommentar am Objekt;
--   - injury_events: die Schreibregeln fallen weg (aus 0161 die drei geteilten,
--     nach einem erneuten Teil von 0064 die `for all`-Regel
--     injury_events_write); injury_events_select bleibt;
--   - Kommentare an can_enter_player, can_edit_player_meta,
--     set_player_position und set_player_meta.
--
-- LESEN BLEIBT GLEICH: Keine Leseregel aendert sich, keine der geaenderten
-- Regeln ist `for all` (die von injury_events fallen ganz weg), und keine
-- Leseregel oder Lesefunktion fragt can_enter_player (grep der Migrationen,
-- Planpruefung ath-6k8). Lokal belegt mit
-- scripts/sicherheit/messwerte-rechte.mjs vor und nach 0165 (Bericht storage
-- ath-6k8).
--
-- LAUFZEIT. can_enter_player liest profiles zweimal (Konto und Athlet) in einer
-- Abfrage statt Rolle plus can_coach_player. Lokal gemessen (storage ath-6k8,
-- 28.12.2026): Sammelspeichern der Tageswerte eines Kaders von 16 Athleten als
-- Trainer, alte (0161) und neue Funktion abwechselnd, je 30 Laeufe,
-- zurueckgerollt, Median der Ausfuehrungszeit 3,747 -> 2,248 ms (zweiter
-- Aufruf in der Transaktion), 5,047 -> 3,418 ms (erster). Ueber die echte
-- Datenbank sagt das nichts.
--
-- ============================================================
-- REIHENFOLGE: nach 0161 (also nach 0153, 0155, 0156 und 0160), Fahrplan
-- Schritt 4. Zu 0164 beliebig (andere Funktion, andere Tabellen), zum Code
-- beliebig: Kein Weg der App, den ein Trainer, Admin oder Physio erreicht,
-- schreibt injury_events, ruft die beiden Funktionen oder traegt fuer eine
-- Mannschaft ausserhalb seiner profiles.team_id ein (Planpruefung ath-6k8,
-- alle Schreiber in src). 0162 und 0163 (ath-pz7.20, anderer Zweig) beruehren
-- keine Funktion und keine Regel von 0165 (dort gelesen; sie fragen
-- can_manage_player, das 0165 nicht aendert).
-- 0165 prueft vorher den Stand und bricht sonst ohne Aenderung ab:
--   - can_enter_player mit dem Rumpf aus 0161 oder schon aus 0165 (fehlt sie:
--     erst 0161);
--   - set_player_position mit dem Rumpf aus 0115, aus 0161 oder schon aus 0165;
--   - set_player_meta mit dem Rumpf aus 0156, aus 0161 oder schon aus 0165;
--     mit dem aus 0122 (current_date): erst 0156;
--   - alle drei mit ausdruecklichem EXECUTE fuer authenticated und keinem fuer
--     PUBLIC oder anon (sonst fehlt 0155);
--   - die Regeln von daily_loads, cmj_tests, submax_hr_tests genau wie nach
--     0161 (sonst fehlt 0161 oder 0153);
--   - injury_events: wie nach 0161, wie nach 0064 (erneuter Teil davon) oder
--     schon wie nach 0165.
-- NACH JEDEM ERNEUTEN 0115 ODER 0122 (dann erst 0156) 0165 NOCH EINMAL, NICHT
-- 0161: 0115 und 0122 ersetzen die Funktion ohne Nachfrage durch die Fassung
-- mit can_coach_player (Trainer, Admin, Physio und jeder mit staff_teams-Zeile
-- setzten wieder Stammdaten). Ein erneutes 0161 bricht nach 0165 ab (Rumpf
-- und injury_events passen nicht), ebenso der Rueckweg 0161. Ebenso nach einem
-- erneuten Teil von 0064 (injury_events_write `for all` waere wieder da).
-- Ein erneutes 0146 laesst 0165 stehen; 0156 bricht danach ab: erst Rueckweg
-- 0165, Rueckweg 0161, dann 0156, 0161, 0165.
-- 0165 gibt anon und PUBLIC nichts; 0155 muss danach nicht noch einmal laufen.
-- Rueckweg: supabase/rueckweg/0165_rueckweg.sql – er OEFFNET H1 bis H3 wieder,
-- und zwar VOR einem Rueckweg 0161.
--
-- ============================================================
-- ABFRAGEN VOR DEM EINSPIELEN (aendern nichts, ohne Platzhalter; im SQL-Editor
-- laeuft alles als postgres und sieht alle Zeilen):
--
-- 1) Trainer mit staff_teams-Zeile: wer traegt dort ab 0165 nicht mehr ein?
--
--   select case when p.team_id is null then 'trainer ohne team_id (traegt in der App nirgends ein)'
--               when st.team_id = p.team_id then 'trainer, Zuordnung = eigene Mannschaft (bleibt)'
--               else 'trainer, Zuordnung fremde Mannschaft (traegt dort ab 0165 nicht mehr ein)' end as fall,
--          count(distinct p.id) as konten,
--          count(*) as zuordnungen
--   from public.staff_teams st
--   join public.profiles p on p.id = st.profile_id
--   where p.role::text = 'trainer'
--   group by 1
--   order by 1;
--
-- Erwartet: keine Zeile (Vermutung; ich kann die echte Datenbank nicht
-- pruefen, die Abfrage bestaetigt oder widerlegt es). Eine Zeile „fremde
-- Mannschaft“ oder „ohne team_id“: bitte melden, bevor 0165 laeuft.
--
-- 2) Zur Einordnung (aendert an 0165 nichts):
--
--   select count(*) filter (where p.role::text = 'athletic_trainer' and p.team_id is not null
--                             and not exists (select 1 from public.staff_teams s
--                                             where s.profile_id = p.id and s.team_id = p.team_id)) as at_team_id_ohne_zuordnung_dort,
--          count(*) filter (where p.role::text = 'trainer') as trainer_konten,
--          count(*) filter (where p.role::text = 'admin') as admin_konten,
--          (select count(*) from public.injury_events) as injury_events_zeilen
--   from public.profiles p;
--
-- at_team_id_ohne_zuordnung_dort > 0: Diese Athletiktrainer tragen in der App
-- fuer ihre profiles.team_id ein und scheitern schon heute an der Datenbank
-- (H4, vorbestehend, eigener Befund). trainer_konten und admin_konten: Sie
-- setzen ab 0165 ueber die Schnittstelle keine Position, kein Geburtsdatum und
-- keine Groesse mehr (die App bot es ihnen nie an). injury_events_zeilen: Die
-- Zeilen bleiben und bleiben lesbar; nur Anlegen, Aendern und Loeschen mit
-- einem angemeldeten Konto faellt weg.
--
-- Wer frueher geschrieben hat, zeigt keine Abfrage: daily_loads, cmj_tests,
-- submax_hr_tests und injury_events haben keine Autorenspalte, und die beiden
-- Funktionen hinterlassen keine Spur in profiles (Satz 3).
--
-- WAS DIE SELBSTPRUEFUNG NICHT SIEHT: TRUNCATE. authenticated hat lokal das
-- Tabellenrecht TRUNCATE auf den vier Tabellen, und TRUNCATE kennt keine
-- Zeilenregel (Befund ath-88g); ueber die Schnittstelle ist es nach heutigem
-- Lesen nicht erreichbar (ungeprueft). 0165 nimmt das Recht nicht weg.
-- Schreibwege in Funktionen sucht sie nur fuer injury_events, mit derselben
-- Grenze wie 0164 (kein dynamisches SQL, keine anderen Schemata, kein merge).
-- ============================================================

-- (begin entfernt)
set local lock_timeout = '5s';

-- ---------- Vorher: Stand pruefen, sonst Abbruch ohne Aenderung ----------
do $pruef$
declare
  -- Je Regel: Tabelle|Name|Befehl|permissive|Rollen|using|with check, wie pg_policies sie zeigt.
  soll_drei constant text[] := array[
    'cmj_tests|cmj_delete|DELETE|PERMISSIVE|{public}|can_enter_player(player_id)|',
    'cmj_tests|cmj_insert|INSERT|PERMISSIVE|{public}||can_enter_player(player_id)',
    'cmj_tests|cmj_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'cmj_tests|cmj_update|UPDATE|PERMISSIVE|{public}|can_enter_player(player_id)|can_enter_player(player_id)',
    'daily_loads|daily_loads_delete|DELETE|PERMISSIVE|{public}|can_enter_player(player_id)|',
    'daily_loads|daily_loads_insert|INSERT|PERMISSIVE|{public}||can_enter_player(player_id)',
    'daily_loads|daily_loads_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'daily_loads|daily_loads_update|UPDATE|PERMISSIVE|{public}|can_enter_player(player_id)|can_enter_player(player_id)',
    'submax_hr_tests|submax_delete|DELETE|PERMISSIVE|{public}|can_enter_player(player_id)|',
    'submax_hr_tests|submax_insert|INSERT|PERMISSIVE|{public}||can_enter_player(player_id)',
    'submax_hr_tests|submax_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'submax_hr_tests|submax_update|UPDATE|PERMISSIVE|{public}|can_enter_player(player_id)|can_enter_player(player_id)'
  ];
  ie_0161 constant text[] := array[
    'injury_events|injury_events_delete|DELETE|PERMISSIVE|{public}|can_enter_player(player_id)|',
    'injury_events|injury_events_insert|INSERT|PERMISSIVE|{public}||can_enter_player(player_id)',
    'injury_events|injury_events_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'injury_events|injury_events_update|UPDATE|PERMISSIVE|{public}|can_enter_player(player_id)|can_enter_player(player_id)'
  ];
  ie_0064 constant text[] := array[
    'injury_events|injury_events_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'injury_events|injury_events_write|ALL|PERMISSIVE|{public}|can_coach_player(player_id)|can_coach_player(player_id)'
  ];
  ie_0165 constant text[] := array[
    'injury_events|injury_events_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|'
  ];
  -- md5 des Rumpfs mit zusammengefassten Leerzeichen (wie 0156/0158/0161/0164):
  enter_0161 constant text := 'f203c262eee470a8894de38343e0e12e';     -- can_enter_player wie 0161
  enter_0165 constant text := 'bf179c835f342473533df96047c13182';                       -- can_enter_player wie 0165
  meta_0156 constant text := 'a9f348fa986ec0780ba4078b1751f1bc';      -- set_player_meta wie 0156
  meta_0122 constant text := '9dd5cf12d453ac50dab77c3369d442a3';      -- set_player_meta wie 0122 (current_date)
  position_0115 constant text := 'b7c9f16048b468ac01b0c3257fdd5b41';  -- set_player_position wie 0115
  ist text[];
  fehlt text;
  roh text;
  r record;
begin
  if to_regprocedure('public.set_player_meta(uuid, date, boolean, integer, boolean)') is null
     or to_regprocedure('public.set_player_position(uuid, text)') is null
     or to_regprocedure('public.can_manage_player(uuid)') is null
     or to_regprocedure('public.is_athletic_trainer()') is null
     or to_regprocedure('public.coaches_team(uuid)') is null then
    raise exception '0165 abgebrochen: set_player_meta, set_player_position, can_manage_player, is_athletic_trainer oder coaches_team fehlt. Nichts wurde geaendert, Ausgabe an Claude.';
  end if;
  if to_regprocedure('public.can_enter_player(uuid)') is null then
    raise exception '0165 abgebrochen: can_enter_player fehlt, 0161 ist nicht eingespielt (oder ihr Rueckweg lief). Erst 0161, dann 0165. Nichts wurde geaendert, Ausgabe an Claude.';
  end if;

  -- can_enter_player: 0161 oder schon 0165.
  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into roh
  from pg_proc where oid = to_regprocedure('public.can_enter_player(uuid)');
  if roh = enter_0161 then
    raise notice '0165: can_enter_player vorher wie 0161';
  elsif roh = enter_0165 then
    raise notice '0165: can_enter_player vorher schon wie 0165 (zweiter Lauf)';
  else
    raise exception '0165 abgebrochen: Der Rumpf von can_enter_player (md5 %) ist weder der aus 0161 noch der aus 0165 (ausserhalb des Repos geaendert?). Nichts wurde geaendert, Ausgabe an Claude.', roh;
  end if;

  -- Ausfuehrrechte wie nach 0155: ausdruecklich fuer authenticated, keines fuer
  -- PUBLIC oder anon. Sonst gaebe das grant unten etwas Neues, und die
  -- Selbstpruefung (Rechteliste vorher gleich nachher) braeche ab.
  select string_agg(x.f::regprocedure::text || ' ' || x.was, ', ') into fehlt
  from (
    select fn.oid as f, 'authenticated ohne ausdrueckliches EXECUTE' as was
    from (values (to_regprocedure('public.set_player_meta(uuid, date, boolean, integer, boolean)')),
                 (to_regprocedure('public.set_player_position(uuid, text)')),
                 (to_regprocedure('public.can_enter_player(uuid)'))) fn(oid)
    where not exists (select 1 from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                      where p.oid = fn.oid and a.grantee = 'authenticated'::regrole and a.privilege_type = 'EXECUTE')
    union all
    select fn.oid, 'PUBLIC oder anon hat EXECUTE'
    from (values (to_regprocedure('public.set_player_meta(uuid, date, boolean, integer, boolean)')),
                 (to_regprocedure('public.set_player_position(uuid, text)')),
                 (to_regprocedure('public.can_enter_player(uuid)'))) fn(oid)
    where exists (select 1 from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                  where p.oid = fn.oid and a.grantee in (0, 'anon'::regrole) and a.privilege_type = 'EXECUTE')
  ) x;
  if fehlt is not null then
    raise exception '0165 abgebrochen: Die Ausfuehrrechte sind nicht wie nach 0155 (%). Erst 0155, dann 0165. Nichts wurde geaendert, Ausgabe an Claude.', fehlt;
  end if;

  -- set_player_meta und set_player_position: je drei Staende. „wie 0161“ und
  -- „wie 0165“ heisst: zurueckgetauscht genau der alte Rumpf.
  for r in
    select x.name, x.alt, x.nach, p.oid as fn,
           md5(regexp_replace(btrim(p.prosrc), '\s+', ' ', 'g')) as roh,
           md5(regexp_replace(btrim(replace(p.prosrc, 'can_enter_player', 'can_coach_player')), '\s+', ' ', 'g')) as von_0161,
           md5(regexp_replace(btrim(replace(p.prosrc, 'can_edit_player_meta', 'can_coach_player')), '\s+', ' ', 'g')) as von_0165,
           position('can_enter_player' in p.prosrc) > 0 as nennt_enter,
           position('can_edit_player_meta' in p.prosrc) > 0 as nennt_meta
    from (values ('set_player_meta', 'public.set_player_meta(uuid, date, boolean, integer, boolean)', 'a9f348fa986ec0780ba4078b1751f1bc', '0156'),
                 ('set_player_position', 'public.set_player_position(uuid, text)', 'b7c9f16048b468ac01b0c3257fdd5b41', '0115')) x(name, sig, alt, nach)
    join pg_proc p on p.oid = to_regprocedure(x.sig)
    order by x.name
  loop
    if r.roh = r.alt then
      raise notice '0165: % vorher wie % (mit can_coach_player)', r.name, r.nach;
    elsif r.nennt_enter and not r.nennt_meta and r.von_0161 = r.alt then
      raise notice '0165: % vorher wie 0161', r.name;
    elsif r.nennt_meta and not r.nennt_enter and r.von_0165 = r.alt then
      raise notice '0165: % vorher schon wie 0165 (zweiter Lauf)', r.name;
    elsif r.name = 'set_player_meta' and r.roh = meta_0122 then
      raise exception '0165 abgebrochen: set_player_meta rechnet noch mit current_date (Rumpf wie 0122): 0156 fehlt oder 0122 lief erneut. Erst 0156, dann 0165. Nichts wurde geaendert, Ausgabe an Claude.';
    else
      raise exception '0165 abgebrochen: Der Rumpf von % (md5 %) ist weder der aus % noch der aus 0161 noch der aus 0165 (ausserhalb des Repos geaendert?). Nichts wurde geaendert, Ausgabe an Claude.', r.name, r.roh, r.nach;
    end if;
  end loop;

  -- Regeln der drei Messwert-Tabellen: genau wie nach 0161.
  ist := array(
    select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
           || coalesce(qual, '') || '|' || coalesce(with_check, '')
    from pg_policies where schemaname = 'public' and tablename in ('daily_loads', 'cmj_tests', 'submax_hr_tests'));
  if not (ist @> soll_drei and soll_drei @> ist) then
    raise exception E'0165 abgebrochen: Die Regeln von daily_loads, cmj_tests oder submax_hr_tests sind nicht wie nach 0161. Fragen sie can_coach_player, fehlt 0161 (oder ihr Rueckweg lief): erst 0161, dann 0165; steht dort eine `for all`-Regel …_write, fehlt 0153. Nichts wurde geaendert, Ausgabe an Claude.\n  unerwartet: %\n  fehlt: %',
      coalesce((select string_agg(x, ' ; ') from unnest(ist) x where x <> all(soll_drei)), '-'),
      coalesce((select string_agg(x, ' ; ') from unnest(soll_drei) x where x <> all(ist)), '-');
  end if;

  -- injury_events: 0161, 0064 (erneuter Teil) oder schon 0165.
  ist := array(
    select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
           || coalesce(qual, '') || '|' || coalesce(with_check, '')
    from pg_policies where schemaname = 'public' and tablename = 'injury_events');
  drop table if exists pg_temp.vor_0165_stand;
  create temp table vor_0165_stand (tabelle text primary key, stand text not null) on commit drop;
  if ist @> ie_0161 and ie_0161 @> ist then
    insert into pg_temp.vor_0165_stand values ('injury_events', '0161');
  elsif ist @> ie_0064 and ie_0064 @> ist then
    insert into pg_temp.vor_0165_stand values ('injury_events', '0064');
  elsif ist @> ie_0165 and ie_0165 @> ist then
    insert into pg_temp.vor_0165_stand values ('injury_events', '0165');
  else
    raise exception '0165 abgebrochen: Die Regeln von injury_events sind weder wie nach 0161 noch wie nach 0064 noch wie nach 0165: %. Nichts wurde geaendert, Ausgabe an Claude.',
      coalesce(array_to_string(ist, ' ; '), '-');
  end if;
  raise notice '0165: injury_events vorher wie %', (select stand from pg_temp.vor_0165_stand);

  -- Stand fuer die Selbstpruefung: Merkmale der drei Funktionen, alle Regeln in public.
  drop table if exists pg_temp.vor_0165_funktionen;
  create temp table vor_0165_funktionen on commit drop as
  select p.oid, concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                   p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                   p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                   pg_get_function_arguments(p.oid), pg_get_function_result(p.oid)) as merkmale
  from pg_proc p
  where p.oid in (to_regprocedure('public.set_player_meta(uuid, date, boolean, integer, boolean)'),
                  to_regprocedure('public.set_player_position(uuid, text)'),
                  to_regprocedure('public.can_enter_player(uuid)'));

  drop table if exists pg_temp.vor_0165_regeln;
  create temp table vor_0165_regeln on commit drop as
  select tablename::text as tabelle, policyname::text as regel, permissive, roles::text as rollen, cmd,
         coalesce(qual, '') as qual, coalesce(with_check, '') as with_check
  from pg_policies where schemaname = 'public';
end
$pruef$;

-- ---------- Messwerte: wer fuer einen Athleten eintraegt ----------
-- darfAthlet/darfTeam (src/lib/auth/teamZugangServer.ts) mit MANAGER_ROLES;
-- Athletiktrainer nur ueber staff_teams (H4, Kopf). Ein Zugriff auf profiles
-- je Seite. Nie null (Kopf).
create or replace function public.can_enter_player(p uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles me
    join public.profiles pl on pl.id = p
    where me.id = auth.uid()
      and (
        me.role::text = 'admin'
        or (me.role::text = 'trainer' and me.team_id is not null and me.team_id = pl.team_id)
        or (me.role::text = 'athletic_trainer' and public.coaches_team(pl.team_id))
      )
  );
$$;

revoke all on function public.can_enter_player(uuid) from public, anon;
grant execute on function public.can_enter_player(uuid) to authenticated, service_role;

-- ---------- Stammdaten: wer Position, Geburtsdatum und Groesse setzt ----------
-- requireAthleticTrainer (src/lib/auth.ts) UND die Mannschaft des Athleten
-- (can_manage_player) UND das Ziel ist ein Athlet. Nie null (Kopf).
create or replace function public.can_edit_player_meta(p uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles pl
    where pl.id = p and pl.role::text = 'player'
  ) and public.is_athletic_trainer() and public.can_manage_player(p);
$$;

revoke all on function public.can_edit_player_meta(uuid) from public, anon;
grant execute on function public.can_edit_player_meta(uuid) to authenticated, service_role;

-- ---------- set_player_position (0115), nur die Rechtepruefung getauscht ----------
create or replace function public.set_player_position(
  p_player   uuid,
  p_position text
)
returns int
language plpgsql
security definer
set search_path = public
as $$
declare
  n int;
  clean text;
begin
  -- Die Berechtigung ist dieselbe wie beim Erfassen von Tageswerten: Wer für
  -- einen Athleten Belastung eintragen darf, darf auch seine Position pflegen.
  if not public.can_edit_player_meta(p_player) then
    return 0;
  end if;

  -- Leerer Text heisst „keine Angabe" und wird zu NULL – sonst unterscheidet
  -- die Auswertung zwischen '' und NULL, obwohl beides dasselbe bedeutet.
  clean := nullif(btrim(coalesce(p_position, '')), '');
  -- Eine Positionsangabe ist ein kurzes Wort, kein Aufsatz.
  if clean is not null and length(clean) > 40 then
    clean := left(clean, 40);
  end if;

  update public.profiles
     set position = clean
   where id = p_player
     and role::text = 'player';

  get diagnostics n = row_count;
  return n;
end;
$$;

grant execute on function public.set_player_position(uuid, text) to authenticated;

-- ---------- set_player_meta (0156), nur die Rechtepruefung getauscht ----------
create or replace function public.set_player_meta(
  p_player        uuid,
  p_birthdate     date,
  p_set_birthdate boolean,
  p_height_cm     int,
  p_set_height    boolean
)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  age_years int;
begin
  -- Dieselbe Berechtigung wie beim Erfassen von Tageswerten und beim Setzen
  -- der Position: Wer fuer einen Athleten Belastung eintragen darf, darf auch
  -- seine Stammdaten pflegen.
  if not public.can_edit_player_meta(p_player) then
    return 'denied';
  end if;

  if p_set_birthdate and p_birthdate is not null then
    if p_birthdate > (now() at time zone 'Europe/Berlin')::date then
      return 'birthdate';
    end if;
    age_years := extract(year from age((now() at time zone 'Europe/Berlin')::date, p_birthdate));
    -- Weit genug fuer einen U8-Nachwuchsspieler und einen Altherren-Trainer,
    -- eng genug fuer den Zahlendreher im Jahr.
    if age_years < 8 or age_years > 70 then
      return 'birthdate';
    end if;
  end if;

  if p_set_height and p_height_cm is not null then
    if p_height_cm < 120 or p_height_cm > 230 then
      return 'height';
    end if;
  end if;

  update public.profiles
  set
    -- NULL heisst „keine Angabe" und ist ein gueltiger Wert: Ein falsch
    -- eingetragenes Datum muss sich wieder entfernen lassen.
    birthdate = case when p_set_birthdate then p_birthdate else birthdate end,
    height_cm = case when p_set_height then p_height_cm::smallint else height_cm end
  where id = p_player;

  -- Kein Treffer heisst: den Athleten gibt es nicht (mehr). Nicht 'ok'.
  if not found then
    return 'denied';
  end if;

  return 'ok';
end;
$$;

grant execute on function public.set_player_meta(uuid, date, boolean, int, boolean) to authenticated;

-- ---------- injury_events: keine Schreibregel mehr ----------
-- Nur der Stand, der da ist; ein zweiter Lauf aendert nichts.
do $regeln$
begin
  if (select stand from pg_temp.vor_0165_stand where tabelle = 'injury_events') = '0161' then
    drop policy injury_events_insert on public.injury_events;
    drop policy injury_events_update on public.injury_events;
    drop policy injury_events_delete on public.injury_events;
  elsif (select stand from pg_temp.vor_0165_stand where tabelle = 'injury_events') = '0064' then
    drop policy injury_events_write on public.injury_events;
  end if;
end
$regeln$;

-- ---------- Kommentare: welche Frage welche Funktion beantwortet ----------
comment on function public.can_enter_player(uuid) is
  'Darf fuer den Athleten Messwerte eintragen (Schreibregeln von daily_loads, '
  'cmj_tests, submax_hr_tests): Admin jeden Athleten; Trainer nur mit '
  'profiles.team_id = Mannschaft des Athleten; Athletiktrainer ueber '
  'coaches_team (staff_teams). Wie darfAthlet/darfTeam der App, ohne den '
  'team_id-Zweig des Athletiktrainers (H4). Nie null. Jede neue Schreibregel '
  'auf Messwerten fragt diese Funktion, nie can_coach_player (0161, 0165).';
comment on function public.can_edit_player_meta(uuid) is
  'Darf Position, Geburtsdatum und Groesse des Athleten setzen '
  '(set_player_position, set_player_meta): Ziel ist ein Athlet UND '
  'is_athletic_trainer() UND can_manage_player (requireAthleticTrainer der '
  'App). Anders als can_plan_team nie der Admin. Nie null (0165, ath-6k8).';
comment on function public.set_player_position(uuid, text) is
  'Setzt profiles.position eines Athleten. Prueft can_edit_player_meta selbst '
  '(0165) und schreibt genau eine Spalte. Gibt die Zahl geaenderter Zeilen '
  'zurueck: 0 heisst fehlende Berechtigung, unbekannter Athlet oder Ziel ohne '
  'Athletenrolle.';
comment on function public.set_player_meta(uuid, date, boolean, integer, boolean) is
  'Setzt Geburtsdatum und Groesse eines Athleten. Prueft can_edit_player_meta '
  'selbst (0165). Antwortet ok, denied (fehlende Berechtigung, kein Athlet), '
  'birthdate oder height.';

-- ---------- Selbstpruefung, sonst Abbruch ----------
do $selbst$
declare
  abw text;
  tabellen constant text[] := array['cmj_tests', 'daily_loads', 'injury_events', 'submax_hr_tests'];
  soll_nachher constant text[] := array[
    'cmj_tests|cmj_delete|DELETE|PERMISSIVE|{public}|can_enter_player(player_id)|',
    'cmj_tests|cmj_insert|INSERT|PERMISSIVE|{public}||can_enter_player(player_id)',
    'cmj_tests|cmj_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'cmj_tests|cmj_update|UPDATE|PERMISSIVE|{public}|can_enter_player(player_id)|can_enter_player(player_id)',
    'daily_loads|daily_loads_delete|DELETE|PERMISSIVE|{public}|can_enter_player(player_id)|',
    'daily_loads|daily_loads_insert|INSERT|PERMISSIVE|{public}||can_enter_player(player_id)',
    'daily_loads|daily_loads_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'daily_loads|daily_loads_update|UPDATE|PERMISSIVE|{public}|can_enter_player(player_id)|can_enter_player(player_id)',
    'injury_events|injury_events_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'submax_hr_tests|submax_delete|DELETE|PERMISSIVE|{public}|can_enter_player(player_id)|',
    'submax_hr_tests|submax_insert|INSERT|PERMISSIVE|{public}||can_enter_player(player_id)',
    'submax_hr_tests|submax_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'submax_hr_tests|submax_update|UPDATE|PERMISSIVE|{public}|can_enter_player(player_id)|can_enter_player(player_id)'
  ];
  ist text[];
  n int;
begin
  -- 1. Merkmale der drei vorhandenen Funktionen (Rechteliste eingeschlossen) wie vorher.
  select string_agg(p.oid::regprocedure::text || E'\n    vorher:  ' || v.merkmale || E'\n    nachher: ' ||
           concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                     p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                     p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                     pg_get_function_arguments(p.oid), pg_get_function_result(p.oid)), E'\n  ')
    into abw
  from pg_temp.vor_0165_funktionen v join pg_proc p on p.oid = v.oid
  where v.merkmale is distinct from concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                     p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                     p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                     pg_get_function_arguments(p.oid), pg_get_function_result(p.oid));
  if abw is not null then
    raise exception E'0165 abgebrochen: Merkmale einer Funktion geaendert. Nichts wurde geaendert.\n  %', abw;
  end if;
  if (select count(*) from pg_temp.vor_0165_funktionen) <> 3 then
    raise exception '0165 abgebrochen: % statt 3 Funktionen geprueft. Nichts wurde geaendert.', (select count(*) from pg_temp.vor_0165_funktionen);
  end if;

  -- 2. Neue Rumpfe der beiden Stammdaten-Funktionen: can_edit_player_meta
  -- genau einmal, weder can_coach_player noch can_enter_player, und
  -- zurueckgetauscht genau der alte Rumpf (0156 bzw. 0115).
  select string_agg(x.name, ', ') into abw
  from (values ('set_player_meta', 'public.set_player_meta(uuid, date, boolean, integer, boolean)', 'a9f348fa986ec0780ba4078b1751f1bc'),
               ('set_player_position', 'public.set_player_position(uuid, text)', 'b7c9f16048b468ac01b0c3257fdd5b41')) x(name, sig, alt)
  join pg_proc p on p.oid = to_regprocedure(x.sig)
  where (length(p.prosrc) - length(replace(p.prosrc, 'can_edit_player_meta', ''))) / length('can_edit_player_meta') <> 1
     or position('can_coach_player' in p.prosrc) > 0
     or position('can_enter_player' in p.prosrc) > 0
     or md5(regexp_replace(btrim(replace(p.prosrc, 'can_edit_player_meta', 'can_coach_player')), '\s+', ' ', 'g')) <> x.alt;
  if abw is not null then
    raise exception '0165 abgebrochen: Der neue Rumpf von % weicht ausser der Rechtepruefung vom Repo ab. Nichts wurde geaendert.', abw;
  end if;
  if (select count(*) from pg_proc p
      where p.oid in (to_regprocedure('public.set_player_meta(uuid, date, boolean, integer, boolean)'),
                      to_regprocedure('public.set_player_position(uuid, text)'))) <> 2 then
    raise exception '0165 abgebrochen: set_player_meta oder set_player_position fehlt. Nichts wurde geaendert.';
  end if;

  -- 3. Beide Pruefungen: Rumpf wie im Repo, definer, stable, search_path,
  -- EXECUTE nur authenticated und service_role.
  select string_agg(x.name, ', ') into abw
  from (values ('can_enter_player', 'public.can_enter_player(uuid)', 'bf179c835f342473533df96047c13182'),
               ('can_edit_player_meta', 'public.can_edit_player_meta(uuid)', '530224a955c7bf392cb06b07ae299644')) x(name, sig, soll)
  left join pg_proc p on p.oid = to_regprocedure(x.sig)
  where p.oid is null
     or md5(regexp_replace(btrim(p.prosrc), '\s+', ' ', 'g')) <> x.soll
     or not (p.prosecdef and p.provolatile = 's' and p.proconfig::text = '{search_path=public}'
             and has_function_privilege('authenticated', p.oid, 'EXECUTE')
             and has_function_privilege('service_role', p.oid, 'EXECUTE')
             and not has_function_privilege('anon', p.oid, 'EXECUTE')
             and not exists (select 1 from aclexplode(p.proacl) a where a.grantee = 0));
  if abw is not null then
    raise exception '0165 abgebrochen: % weicht vom Repo ab oder hat nicht definer, stable, search_path=public und EXECUTE nur fuer authenticated/service_role. Nichts wurde geaendert.', abw;
  end if;

  -- 4. Regeln: die vier Tabellen genau wie nachher, jede andere Regel in
  -- public Zeichen fuer Zeichen wie vorher.
  ist := array(
    select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
           || coalesce(qual, '') || '|' || coalesce(with_check, '')
    from pg_policies where schemaname = 'public' and tablename = any (tabellen));
  if not (ist @> soll_nachher and soll_nachher @> ist) then
    raise exception E'0165 abgebrochen: Regeln der vier Tabellen nicht wie erwartet. Nichts wurde geaendert.\n  unerwartet: %\n  fehlt: %',
      coalesce((select string_agg(x, ' ; ') from unnest(ist) x where x <> all(soll_nachher)), '-'),
      coalesce((select string_agg(x, ' ; ') from unnest(soll_nachher) x where x <> all(ist)), '-');
  end if;
  select string_agg(format('%s.%s (%s)', x.tabelle, x.regel, x.seite), ', ') into abw
  from (
    (select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'erwartet, fehlt' as seite
       from pg_temp.vor_0165_regeln where tabelle <> all (tabellen)
     except
     select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'erwartet, fehlt'
       from pg_policies where schemaname = 'public' and tablename <> all (tabellen))
    union all
    (select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'unerwartet da'
       from pg_policies where schemaname = 'public' and tablename <> all (tabellen)
     except
     select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'unerwartet da'
       from pg_temp.vor_0165_regeln where tabelle <> all (tabellen))
  ) x;
  if abw is not null then
    raise exception '0165 abgebrochen: Regeln ausserhalb der vier Tabellen geaendert: %. Nichts wurde geaendert.', abw;
  end if;

  -- 5. Ueber ALLE Regeln in public: keine Schreibregel ausser der Akte-Notiz
  -- fragt can_coach_player; genau die neun Regeln fragen can_enter_player;
  -- keine Regel fragt can_edit_player_meta (sie ist nur fuer die Funktionen).
  select string_agg(tablename || '.' || policyname, ', ' order by 1) into abw from pg_policies
  where schemaname = 'public' and cmd <> 'SELECT'
    and position('can_coach_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0
    and not (tablename = 'injury_notes' and policyname = 'injury_notes_insert');
  if abw is not null then
    raise exception '0165 abgebrochen: Schreibregeln fragen can_coach_player: %. Nichts wurde geaendert.', abw;
  end if;
  select count(*) into n from pg_policies
  where schemaname = 'public' and position('can_enter_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0;
  if n <> 9 then
    raise exception '0165 abgebrochen: % statt 9 Regeln fragen can_enter_player. Nichts wurde geaendert.', n;
  end if;
  if exists (select 1 from pg_policies where schemaname = 'public'
             and position('can_edit_player_meta(' in coalesce(qual, '') || coalesce(with_check, '')) > 0) then
    raise exception '0165 abgebrochen: Eine Regel fragt can_edit_player_meta. Nichts wurde geaendert.';
  end if;

  -- 6. Wer fragt can_edit_player_meta: genau die beiden Funktionen.
  select string_agg(p.oid::regprocedure::text, ', ') into abw from pg_proc p
  where p.pronamespace not in ('pg_catalog'::regnamespace, 'information_schema'::regnamespace)
    and position('can_edit_player_meta' in p.prosrc) > 0
    and p.oid not in (to_regprocedure('public.set_player_meta(uuid, date, boolean, integer, boolean)'),
                      to_regprocedure('public.set_player_position(uuid, text)'));
  if abw is not null
     or (select count(*) from pg_proc p
         where p.oid in (to_regprocedure('public.set_player_meta(uuid, date, boolean, integer, boolean)'),
                         to_regprocedure('public.set_player_position(uuid, text)'))
           and position('can_edit_player_meta' in p.prosrc) > 0) <> 2 then
    raise exception '0165 abgebrochen: can_edit_player_meta fragen nicht genau set_player_meta und set_player_position (weitere: %). Nichts wurde geaendert.', coalesce(abw, '-');
  end if;

  -- 7. Kein Schreibweg an den Regeln vorbei: keine VOLATILE Funktion nennt
  -- can_coach_player (wie 0161), kein Ausloeser auf den vier Tabellen, keine
  -- Funktion in public schreibt in injury_events (Grenzen: Kopf).
  select string_agg(p.oid::regprocedure::text, ', ') into abw from pg_proc p
  where p.pronamespace not in ('pg_catalog'::regnamespace, 'information_schema'::regnamespace)
    and p.provolatile = 'v' and position('can_coach_player' in p.prosrc) > 0;
  if abw is not null then
    raise exception '0165 abgebrochen: Funktionen, die schreiben koennen, fragen can_coach_player: %. Ob sie ein Weg an den Regeln vorbei sind, klaert HG vorher. Nichts wurde geaendert, Ausgabe an Claude.', abw;
  end if;
  select string_agg(tgrelid::regclass::text || '.' || tgname, ', ') into abw from pg_trigger
  where not tgisinternal and tgrelid in ('public.daily_loads'::regclass, 'public.cmj_tests'::regclass,
                                         'public.submax_hr_tests'::regclass, 'public.injury_events'::regclass);
  if abw is not null then
    raise exception '0165 abgebrochen: Ausloeser auf den vier Tabellen, die keine Migration kennt: %. Nichts wurde geaendert, Ausgabe an Claude.', abw;
  end if;
  select string_agg(p.oid::regprocedure::text, ', ') into abw from pg_proc p
  where p.pronamespace = 'public'::regnamespace
    and p.prosrc ~* '(insert\s+into|update|delete\s+from)\s+(public\.)?injury_events\M';
  if abw is not null then
    raise exception '0165 abgebrochen: Funktionen schreiben in injury_events: %. Ob sie ein Weg an den Regeln vorbei sind, klaert HG vorher. Nichts wurde geaendert, Ausgabe an Claude.', abw;
  end if;

  raise notice '0165: Messwerte tragen Admin, Trainer der eigenen Mannschaft und zugeordneter Athletiktrainer ein (can_enter_player, 9 Regeln); Stammdaten nur der zugeordnete Athletiktrainer fuer Athleten (can_edit_player_meta); injury_events ohne Schreibregel; alle anderen Regeln unveraendert; Selbstpruefung ohne Abweichung.';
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
\echo '=== Schritt 1 N2'
set local search_path to default;
select 'S1-N2|' || q.migration || '|' || q.da from (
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
rollback;
\echo '=== zurueckgerollt'