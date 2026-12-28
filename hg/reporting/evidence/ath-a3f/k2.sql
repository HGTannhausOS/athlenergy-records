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
\echo '=== Schritt 1 N0'
set local search_path to default;
select 'S1-N0|' || q.migration || '|' || q.da from (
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
\echo '=== ABBRUCH-PROBE 0164_akte_nur_behandelnde.sql'
savepoint abbruch_1;
\set ON_ERROR_STOP 0
-- ============================================================
-- 0164: Die Akte schreibt in der Datenbank nur, wer es in der App darf
--       (ath-yjo.2, Befund ath-72i)
-- ============================================================
-- WAS FALSCH WAR. `can_treat_player` (0078) fragte nur
-- `coaches_team(pl.team_id)` der Mannschaft des Athleten: Admin, oder JEDER mit
-- einer staff_teams-Zeile dieser Mannschaft, ohne Rolle. Der Kommentar darueber
-- versprach „Physio/AT der Mannschaft (staff_teams), nicht Trainer“; die
-- Funktion tat es nicht. Ein Trainer mit staff_teams-Zeile (oder ein Athlet mit
-- uebriggebliebener Zuordnung) konnte damit ueber die Schnittstelle die Akte
-- der Mannschaft anlegen, aendern und loeschen. Die App bietet ihm nur das
-- Anlegen einer Akte-Notiz an (injury_notes_insert, can_coach_player, bleibt).
--
-- DIE REGEL – woertlich aus der App (`src/app/akte/actions.ts:15–18`):
--
--   // Rollen, die die Akte bearbeiten dürfen (Trainer: nur Notizen).
--   function canTreatRole(p: Profile): boolean {
--     return p.role === "physio" || p.role === "athletic_trainer" || p.role === "admin";
--   }
--
-- Dazu die Zuordnung, die can_treat_player schon verlangte (coaches_team der
-- Mannschaft des Athleten), Zeichen fuer Zeichen. Uebersetzt:
--
--   Rolle physio, athletic_trainer oder admin  UND  der alte Rumpf
--
-- Eine POSITIVLISTE wie can_plan_team (0158) und can_enter_player (0161): Eine
-- kuenftige Rolle bekommt das Recht nicht von selbst. `user_role` hat heute
-- genau fuenf Werte (admin, player, trainer, athletic_trainer, physio). Die Form
-- `exists (…) and exists (…)` kann nie null werden.
--
-- WER WEITER SCHREIBT (nichts aendert sich fuer sie): Physio und
-- Athletiktrainer mit staff_teams-Zeile der Mannschaft des Athleten; Admin
-- (coaches_team ueber is_strict_admin, ohne Zuordnung); der Athlet auf
-- pain_reports und rehab_plan_checks ueber den eigenen Zweig
-- `player_id = auth.uid()` der Regel (nicht ueber can_treat_player); der
-- Trainer beim Anlegen einer Akte-Notiz (injury_notes_insert, can_coach_player).
-- Ein Athletiktrainer nur mit profiles.team_id durfte schon vorher nicht
-- (coaches_team kennt nur staff_teams) und darf es danach ebenso wenig.
--
-- WER NICHT MEHR SCHREIBT: jedes Konto mit staff_teams-Zeile, dessen Rolle
-- nicht in der Liste steht (Trainer, Athlet).
--
-- WER DIE FUNKTION FRAGT (lokal in pg_policies, Stand 0161; die Vor- und die
-- Selbstpruefung halten es fest): vierzehn Regeln auf dreizehn Tabellen. Elf
-- `for all`: anamnesis_records_write, injuries_write, injury_history_write,
-- injury_phases_write, injury_todos_write, physio_recos_write,
-- physio_sessions_write, rehab_goals_write, rehab_plan_checks_write,
-- rehab_plan_items_write, rehab_test_results_write; dazu injury_notes_update,
-- pain_reports_insert, pain_reports_update. Keine Funktion ruft sie. 0164
-- aendert keine dieser Regeln, nur die Funktion.
--
-- LESEN. `for all`-Regeln gelten auch beim Lesen. Jeder Zweig von
-- can_treat_player steht in can_view_player (0015), also bleibt jede Lesemenge
-- gleich, AUSSER beim eigenen Datensatz eines Kontos mit staff_teams-Zeile auf
-- der eigenen Mannschaft und einer Rolle ausserhalb der Liste (Athlet, oder
-- Trainer als Subjekt einer Akte). Es liest von der eigenen Akte NEUN Tabellen
-- nicht mehr: injuries, physio_sessions, injury_phases, anamnesis_records,
-- injury_history, rehab_test_results, injury_todos, rehab_goals und
-- rehab_plan_items (deren Unterabfrage auf injuries laeuft unter RLS). Es
-- BEHAELT pain_reports, rehab_plan_checks und physio_recommendations (eigener
-- Zweig der Leseregel). Gewollt (0078: der Athlet sieht die Akte nicht
-- direkt); die App liest die Reha-Sicht des Athleten ueber den Dienstzugang.
-- Lokal belegt mit einem Lesevergleich vor und nach 0164 (Bericht storage
-- ath-yjo.2).
--
-- NICHT TEIL, offen fuer HG: Drei der vierzehn Regeln sind auch fuer Physio und
-- Athletiktrainer weiter als die App (pain_reports, rehab_plan_checks,
-- injury_notes_update; ath-a3f), und Befehle, die die App nie anbietet, etwa
-- eine Verletzung loeschen (ath-d1v). 0164 stellt nur die Rolle richtig.
--
-- WAS 0164 TUT, eine Transaktion:
--   - can_treat_player neu, gleiche Signatur und Eigenschaften (stable,
--     security definer, search_path=public); der alte Rumpf steht Zeichen fuer
--     Zeichen als zweiter Teil darin;
--   - Rechte ausdruecklich: EXECUTE fuer authenticated und service_role,
--     nichts fuer PUBLIC und anon (die Rechteliste bleibt dabei, wie 0155 sie
--     hinterliess; die Selbstpruefung vergleicht sie);
--   - Kommentar am Objekt.
--
-- LAUFZEIT. can_treat_player liest jetzt zusaetzlich profiles fuer die Rolle,
-- je gepruefter Zeile (security definer wird nicht eingebettet), beim Schreiben
-- und, ueber die `for all`-Regeln, beim Lesen der Akte. Lokal gemessen
-- (Bericht storage ath-yjo.2): Physio liest alle Behandlungen und Verletzungen
-- seiner Mannschaften (112 und 11 Zeilen der Demodaten) und die Akte eines
-- Athleten (1 Verletzung, 14 Behandlungen), vier Abfragen, alte und neue
-- Funktion abwechselnd, je 30 Laeufe: Median der Ausfuehrungszeit
-- 7,1 -> 8,2 ms. Ueber die echte Datenbank sagt das nichts.
--
-- ============================================================
-- REIHENFOLGE: nach 0078, 0080 und 0155 (Schritt 4 des Fahrplans), unabhaengig
-- von 0161 und vom Code (kein Weg der App, den ein Trainer erreicht, schreibt
-- die Akte ausser der Notiz; die Akte-Seiten verlangen requirePhysio bzw.
-- requireManager mit canTreatRole).
-- 0164 prueft vorher den Stand und bricht sonst ohne Aenderung ab:
--   - can_treat_player mit dem Rumpf aus 0078 oder schon aus 0164;
--   - EXECUTE ausdruecklich fuer authenticated, keines fuer PUBLIC oder anon
--     (sonst fehlt 0155);
--   - genau die vierzehn Regeln oben nennen die Funktion;
--   - auf den dreizehn Tabellen stehen genau fuenfzehn Regeln ausser SELECT:
--     die vierzehn und injury_notes_insert (can_coach_player, die Notiz des
--     Trainers). Eine weitere Schreibregel, die etwas anderes fragt (etwa eine
--     ausserhalb des Repos angelegte `for all using (can_coach_player(…))`),
--     machte den Satz „Akte schreiben nur Physio, Athletiktrainer und Admin“
--     falsch; 0164 bricht dann mit ihrem Namen ab (Abfrage 4 unten).
-- NACH JEDEM ERNEUTEN LAUF EINES TEILS VON 0078 NOCH EINMAL: 0078 ersetzt die
-- Funktion ohne Nachfrage durch die Fassung ohne Rolle. Die ganze Datei 0078
-- laesst sich nicht noch einmal einspielen (`create policy` ohne Schutz bricht
-- ab); gemeint ist also ein Teil davon.
-- 0164 gibt anon und PUBLIC nichts; 0155 muss danach nicht noch einmal laufen.
-- Laeuft der RUECKWEG 0155 nach 0164, haben PUBLIC und anon das Ausfuehrrecht
-- auf can_treat_player wieder (aus rechte_sicherung.vor_0155). Harmlos (die
-- Funktion gibt fuer anon falsch zurueck), widerspricht aber dem Satz oben.
-- Rueckweg: supabase/rueckweg/0164_rueckweg.sql – er OEFFNET die Luecke wieder.
-- Er prueft den Rechtestand nach 0155 und laeuft darum VOR dem Rueckweg 0155.
--
-- ============================================================
-- ABFRAGEN VOR DEM EINSPIELEN (aendern nichts, ohne Platzhalter; im SQL-Editor
-- laeuft alles als postgres und sieht alle Zeilen):
--
-- 1) Wer steht in staff_teams, und wer schreibt ab 0164 die Akte nicht mehr:
--
--   select p.role::text as rolle,
--          count(distinct st.profile_id) as konten,
--          count(*) as zuordnungen,
--          case when p.role::text in ('physio', 'athletic_trainer', 'admin') then 'schreibt die Akte weiter'
--               else 'schreibt die Akte nicht mehr' end as ab_0164
--   from public.staff_teams st
--   join public.profiles p on p.id = st.profile_id
--   group by p.role
--   order by 1;
--
-- Erwartet: athletic_trainer und physio „schreibt die Akte weiter“. Eine Zeile
-- trainer oder player „schreibt die Akte nicht mehr“: genau die Konten, die
-- 0164 betrifft; bitte melden, bevor 0164 laeuft. Eine Zeile player heisst
-- ausserdem: Dieses Konto LIEST ueber can_view_player -> coaches_team die Akte
-- und das Befinden der Mannschaft seiner Zuordnung, ohne Rolle, und legt weiter
-- Akte-Notizen zu Mitspielern an (injury_notes_insert ueber can_coach_player ->
-- coaches_team). 0164 schliesst beides nicht (ath-n0a).
--
-- 2) Eintraege der Akte, deren Autor heute weder Physio noch Athletiktrainer
--    noch Admin ist:
--
--   select x.tabelle, coalesce(a.role::text, '(kein Autor)') as autor_rolle, count(*) as eintraege
--   from (
--     select 'injuries' as tabelle, created_by as autor from public.injuries
--     union all select 'physio_sessions', created_by from public.physio_sessions
--     union all select 'injury_phases', created_by from public.injury_phases
--     union all select 'injury_history', created_by from public.injury_history
--     union all select 'rehab_test_results', created_by from public.rehab_test_results
--     union all select 'rehab_plan_items', created_by from public.rehab_plan_items
--     union all select 'physio_recommendations', created_by from public.physio_recommendations
--     union all select 'injury_todos', created_by from public.injury_todos
--     union all select 'rehab_goals', created_by from public.rehab_goals
--     union all select 'injury_notes', author_id from public.injury_notes
--     union all select 'anamnesis_records', filled_by from public.anamnesis_records
--   ) x
--   left join public.profiles a on a.id = x.autor
--   where a.role is null or a.role::text not in ('physio', 'athletic_trainer', 'admin')
--   group by 1, 2
--   order by 1, 2;
--
-- Erwartet: Zeilen injury_notes|trainer (die Notiz des Trainers, bleibt
-- erlaubt). Jede andere Zeile mit trainer oder player bitte melden. Das ist
-- eine UNTERGRENZE fuer Schreiben ueber die App, kein Beleg dafuer, dass sonst
-- niemand schrieb: created_by setzt der Aufrufer selbst (kein Vorgabewert, die
-- Regel prueft ihn nicht), ueber die Schnittstelle also beliebig oder leer;
-- filled_by nennt nur den letzten Schreiber; injury_notes_update kann
-- author_id umschreiben; Aendern und Loeschen hinterlassen keine Spur.
-- pain_reports und rehab_plan_checks haben keine Autorenspalte (player_id ist
-- das Subjekt).
--
-- 3) Akte-Eintraege, deren Subjekt kein Athlet ist oder eine staff_teams-Zeile
--    hat (nur sie lesen ab 0164 weniger, siehe LESEN):
--
--   select x.tabelle, s.role::text as rolle_subjekt,
--          exists (select 1 from public.staff_teams st where st.profile_id = s.id and st.team_id = s.team_id) as zuordnung_eigene_mannschaft,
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
--      or exists (select 1 from public.staff_teams st where st.profile_id = s.id)
--   group by 1, 2, 3
--   order by 1, 2, 3;
--
-- Erwartet: keine Zeile. Eine Zeile mit zuordnung_eigene_mannschaft = true
-- und rolle_subjekt player oder trainer: dieses Konto liest seine eigenen
-- Eintraege in den neun Tabellen (LESEN) ab 0164 nicht mehr; bitte melden.
--
-- 4) Alle Regeln ausser SELECT auf den dreizehn Tabellen:
--
--   select tablename, policyname, cmd from pg_policies
--   where schemaname = 'public' and cmd <> 'SELECT'
--     and tablename in ('anamnesis_records','injuries','injury_history','injury_notes','injury_phases','injury_todos','pain_reports','physio_recommendations','physio_sessions','rehab_goals','rehab_plan_checks','rehab_plan_items','rehab_test_results')
--   order by 1, 2;
--
-- Erwartet: 15 Zeilen, die vierzehn oben (elf …_write mit ALL,
-- injury_notes_update UPDATE, pain_reports_insert INSERT, pain_reports_update
-- UPDATE) und injury_notes_insert INSERT. Jede andere Zeile: 0164 bricht ab;
-- bitte melden, nichts aendern.
--
-- WAS DIE SELBSTPRUEFUNG NICHT SIEHT (Punkt 4, „kein Schreibweg an den Regeln
-- vorbei“). Sie sucht nicht interne Ausloeser auf den dreizehn Tabellen und
-- Funktionen in public, deren Text `insert into`, `update` oder `delete from`
-- vor einem der dreizehn Namen hat. Sie uebersieht: `truncate` und
-- `merge into`; dynamisches SQL (`execute format(…)`); Tabellennamen in
-- Anfuehrungszeichen; Funktionen ausserhalb von public. Und TRUNCATE selbst:
-- authenticated hat das Tabellenrecht lokal auf allen dreizehn Akte-Tabellen
-- (has_table_privilege, 28.12.2026), und TRUNCATE kennt keine Zeilenregel. Ueber die
-- Schnittstelle ist es nicht erreichbar, das ist eine Annahme, ungeprueft.
-- Das Recht nimmt 0164 nicht weg; es gehoert zum Befund ath-88g.
-- Der Vergleich der fuenfzehn Schreibregeln (Vorpruefung, Selbstpruefung 3)
-- sieht Name und Befehl, nicht die Bedingung: Eine Regel gleichen Namens, die
-- ausserhalb des Repos eine andere Bedingung bekam, kommt durch (ath-30u).
-- ============================================================

-- (begin entfernt)
set local lock_timeout = '5s';

-- ---------- Vorher: Stand pruefen, sonst Abbruch ohne Aenderung ----------
do $pruef$
declare
  -- md5 des Rumpfs mit zusammengefassten Leerzeichen (wie 0156/0158/0161):
  treat_0078 constant text := '858326d4e8d3c41c45551a8d5ee2b64f';   -- wie 0078
  treat_0164 constant text := 'd8f8e1fefd9702f64dd6d460f3e89270';   -- wie 0164
  coach_team_0015 constant text := '08f3e8b369b84bdd71ce7f2cfc9b7fb2'; -- coaches_team wie 0015
  soll_regeln constant text[] := array[
    'anamnesis_records.anamnesis_records_write', 'injuries.injuries_write', 'injury_history.injury_history_write',
    'injury_notes.injury_notes_update', 'injury_phases.injury_phases_write', 'injury_todos.injury_todos_write',
    'pain_reports.pain_reports_insert', 'pain_reports.pain_reports_update', 'physio_recommendations.physio_recos_write',
    'physio_sessions.physio_sessions_write', 'rehab_goals.rehab_goals_write', 'rehab_plan_checks.rehab_plan_checks_write',
    'rehab_plan_items.rehab_plan_items_write', 'rehab_test_results.rehab_test_results_write'
  ];
  -- Alle Regeln ausser SELECT auf den dreizehn Tabellen: die vierzehn und
  -- injury_notes_insert, je mit Befehl (Kopf, Abfrage 4).
  soll_schreib constant text[] := array[
    'anamnesis_records.anamnesis_records_write (ALL)', 'injuries.injuries_write (ALL)',
    'injury_history.injury_history_write (ALL)', 'injury_notes.injury_notes_insert (INSERT)',
    'injury_notes.injury_notes_update (UPDATE)', 'injury_phases.injury_phases_write (ALL)',
    'injury_todos.injury_todos_write (ALL)', 'pain_reports.pain_reports_insert (INSERT)',
    'pain_reports.pain_reports_update (UPDATE)', 'physio_recommendations.physio_recos_write (ALL)',
    'physio_sessions.physio_sessions_write (ALL)', 'rehab_goals.rehab_goals_write (ALL)',
    'rehab_plan_checks.rehab_plan_checks_write (ALL)', 'rehab_plan_items.rehab_plan_items_write (ALL)',
    'rehab_test_results.rehab_test_results_write (ALL)'
  ];
  akte constant text[] := array['anamnesis_records', 'injuries', 'injury_history', 'injury_notes', 'injury_phases',
    'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals', 'rehab_plan_checks',
    'rehab_plan_items', 'rehab_test_results'];
  ist text[];
  roh text;
  fehlt text;
begin
  if to_regprocedure('public.can_treat_player(uuid)') is null
     or to_regprocedure('public.coaches_team(uuid)') is null then
    raise exception '0164 abgebrochen: can_treat_player oder coaches_team fehlt (0078 bzw. 0015). Nichts wurde geaendert, Ausgabe an Claude.';
  end if;

  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into roh
  from pg_proc where oid = to_regprocedure('public.can_treat_player(uuid)');
  if roh = treat_0078 then
    raise notice '0164: can_treat_player vorher wie 0078';
  elsif roh = treat_0164 then
    raise notice '0164: can_treat_player vorher schon wie 0164 (zweiter Lauf)';
  else
    raise exception '0164 abgebrochen: Der Rumpf von can_treat_player (md5 %) ist weder der aus 0078 noch der aus 0164 (ausserhalb des Repos geaendert?). Nichts wurde geaendert, Ausgabe an Claude.', roh;
  end if;

  -- Ausfuehrrechte wie nach 0155: ausdruecklich fuer authenticated, keines fuer
  -- PUBLIC oder anon. Sonst gaebe das grant unten etwas Neues, und die
  -- Selbstpruefung (Rechteliste vorher gleich nachher) braeche ab.
  select string_agg(w, ', ') into fehlt from (
    select 'authenticated ohne ausdrueckliches EXECUTE' as w
    where not exists (select 1 from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                      where p.oid = to_regprocedure('public.can_treat_player(uuid)')
                        and a.grantee = 'authenticated'::regrole and a.privilege_type = 'EXECUTE')
    union all
    select 'PUBLIC oder anon hat EXECUTE'
    where exists (select 1 from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                  where p.oid = to_regprocedure('public.can_treat_player(uuid)')
                    and a.grantee in (0, 'anon'::regrole) and a.privilege_type = 'EXECUTE')
  ) x;
  if fehlt is not null then
    raise exception '0164 abgebrochen: Die Ausfuehrrechte auf can_treat_player sind nicht wie nach 0155 (%). Erst 0155, dann 0164. Nichts wurde geaendert, Ausgabe an Claude.', fehlt;
  end if;

  -- Genau die vierzehn Regeln fragen die Funktion.
  ist := array(select tablename || '.' || policyname from pg_policies
               where schemaname = 'public' and position('can_treat_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0);
  if not (ist @> soll_regeln and soll_regeln @> ist) then
    raise exception '0164 abgebrochen: Andere Regeln als die vierzehn erwarteten fragen can_treat_player. Unerwartet: %; fehlt: %. Nichts wurde geaendert, Ausgabe an Claude.',
      coalesce((select string_agg(x, ', ') from unnest(ist) x where x <> all(soll_regeln)), '-'),
      coalesce((select string_agg(x, ', ') from unnest(soll_regeln) x where x <> all(ist)), '-');
  end if;

  -- Genau die fuenfzehn Regeln ausser SELECT auf den dreizehn Tabellen. Eine
  -- fremde Schreibregel, die etwas anderes fragt, kaeme an der Pruefung oben
  -- vorbei, und der Satz „Akte schreiben nur Physio, Athletiktrainer und Admin“
  -- waere falsch (critical Runde 1, F3).
  ist := array(select tablename::text || '.' || policyname::text || ' (' || cmd || ')' from pg_policies
               where schemaname = 'public' and cmd <> 'SELECT' and tablename::text = any (akte));
  if not (ist @> soll_schreib and soll_schreib @> ist) then
    raise exception '0164 abgebrochen: Auf den Akte-Tabellen stehen andere Schreibregeln als die fuenfzehn erwarteten. Unerwartet: %; fehlt: %. Nichts wurde geaendert, Ausgabe an Claude.',
      coalesce((select string_agg(x, ', ' order by x) from unnest(ist) x where x <> all(soll_schreib)), '-'),
      coalesce((select string_agg(x, ', ' order by x) from unnest(soll_schreib) x where x <> all(ist)), '-');
  end if;

  -- coaches_team bleibt; ein fremder Rumpf aendert nichts an der Rollenliste,
  -- wird aber gemeldet.
  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into roh
  from pg_proc where oid = to_regprocedure('public.coaches_team(uuid)');
  raise notice '0164: coaches_team %', case when roh = coach_team_0015 then 'wie 0015'
    else 'mit unbekanntem Rumpf ' || roh || ' (ausserhalb des Repos geaendert? bleibt stehen; bitte melden)' end;

  -- Stand fuer die Selbstpruefung: Merkmale der Funktion ohne Rumpf, alle Regeln in public.
  drop table if exists pg_temp.vor_0164_funktion;
  create temp table vor_0164_funktion on commit drop as
  select p.oid, concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                   p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                   p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                   pg_get_function_arguments(p.oid), pg_get_function_result(p.oid)) as merkmale
  from pg_proc p where p.oid = to_regprocedure('public.can_treat_player(uuid)');

  drop table if exists pg_temp.vor_0164_regeln;
  create temp table vor_0164_regeln on commit drop as
  select tablename::text as tabelle, policyname::text as regel, permissive, roles::text as rollen, cmd,
         coalesce(qual, '') as qual, coalesce(with_check, '') as with_check
  from pg_policies where schemaname = 'public';
end
$pruef$;

-- ---------- Die Regel: wer die Akte eines Athleten schreibt ----------
-- canTreatRole (src/app/akte/actions.ts) UND der Rumpf aus 0078. Nie null (Kopf).
create or replace function public.can_treat_player(p uuid)
returns boolean language sql security definer set search_path = public stable as $$
  select exists (
    select 1 from public.profiles me
    where me.id = auth.uid()
      and me.role::text in ('physio', 'athletic_trainer', 'admin')
  ) and exists (
    select 1 from public.profiles pl
    where pl.id = p and public.coaches_team(pl.team_id)
  );
$$;

revoke all on function public.can_treat_player(uuid) from public, anon;
grant execute on function public.can_treat_player(uuid) to authenticated, service_role;

comment on function public.can_treat_player(uuid) is
  'Behandelt den Athleten: Akte schreiben (14 Regeln auf 13 Tabellen, 0078/0080). '
  'Rolle physio, athletic_trainer oder admin (canTreatRole, src/app/akte/actions.ts) '
  'UND coaches_team der Mannschaft des Athleten. Nie null. Nie fuer Leseregeln: '
  'dafuer can_view_player bzw. lesbare_spieler (0164, ath-yjo.2).';

-- ---------- Selbstpruefung, sonst Abbruch ----------
do $selbst$
declare
  soll_regeln constant text[] := array[
    'anamnesis_records.anamnesis_records_write', 'injuries.injuries_write', 'injury_history.injury_history_write',
    'injury_notes.injury_notes_update', 'injury_phases.injury_phases_write', 'injury_todos.injury_todos_write',
    'pain_reports.pain_reports_insert', 'pain_reports.pain_reports_update', 'physio_recommendations.physio_recos_write',
    'physio_sessions.physio_sessions_write', 'rehab_goals.rehab_goals_write', 'rehab_plan_checks.rehab_plan_checks_write',
    'rehab_plan_items.rehab_plan_items_write', 'rehab_test_results.rehab_test_results_write'
  ];
  akte constant text[] := array['anamnesis_records', 'injuries', 'injury_history', 'injury_notes', 'injury_phases',
    'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals', 'rehab_plan_checks',
    'rehab_plan_items', 'rehab_test_results'];
  soll_schreib constant text[] := array[
    'anamnesis_records.anamnesis_records_write (ALL)', 'injuries.injuries_write (ALL)',
    'injury_history.injury_history_write (ALL)', 'injury_notes.injury_notes_insert (INSERT)',
    'injury_notes.injury_notes_update (UPDATE)', 'injury_phases.injury_phases_write (ALL)',
    'injury_todos.injury_todos_write (ALL)', 'pain_reports.pain_reports_insert (INSERT)',
    'pain_reports.pain_reports_update (UPDATE)', 'physio_recommendations.physio_recos_write (ALL)',
    'physio_sessions.physio_sessions_write (ALL)', 'rehab_goals.rehab_goals_write (ALL)',
    'rehab_plan_checks.rehab_plan_checks_write (ALL)', 'rehab_plan_items.rehab_plan_items_write (ALL)',
    'rehab_test_results.rehab_test_results_write (ALL)'
  ];
  abw text;
  ist text[];
begin
  -- 1. Merkmale der Funktion (Rechteliste eingeschlossen) wie vorher.
  select string_agg(E'vorher:  ' || v.merkmale || E'\n    nachher: ' ||
           concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                     p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                     p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                     pg_get_function_arguments(p.oid), pg_get_function_result(p.oid)), E'\n  ')
    into abw
  from pg_temp.vor_0164_funktion v join pg_proc p on p.oid = v.oid
  where v.merkmale is distinct from concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                     p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                     p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                     pg_get_function_arguments(p.oid), pg_get_function_result(p.oid));
  if abw is not null then
    raise exception E'0164 abgebrochen: Merkmale von can_treat_player geaendert. Nichts wurde geaendert.\n  %', abw;
  end if;
  if (select count(*) from pg_temp.vor_0164_funktion) <> 1 then
    raise exception '0164 abgebrochen: can_treat_player nicht genau einmal geprueft. Nichts wurde geaendert.';
  end if;

  -- 2. Rumpf wie im Repo; definer, stable, search_path, EXECUTE nur
  -- authenticated und service_role.
  if (select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) from pg_proc
      where oid = to_regprocedure('public.can_treat_player(uuid)')) is distinct from 'd8f8e1fefd9702f64dd6d460f3e89270' then
    raise exception '0164 abgebrochen: Der Rumpf von can_treat_player weicht vom Repo ab. Nichts wurde geaendert.';
  end if;
  if not (select p.prosecdef and p.provolatile = 's' and p.proconfig::text = '{search_path=public}'
                 and has_function_privilege('authenticated', p.oid, 'EXECUTE')
                 and has_function_privilege('service_role', p.oid, 'EXECUTE')
                 and not has_function_privilege('anon', p.oid, 'EXECUTE')
                 and not exists (select 1 from aclexplode(p.proacl) a where a.grantee = 0)
          from pg_proc p where p.oid = to_regprocedure('public.can_treat_player(uuid)')) then
    raise exception '0164 abgebrochen: can_treat_player hat nicht definer, stable, search_path=public und EXECUTE nur fuer authenticated/service_role. Nichts wurde geaendert.';
  end if;

  -- 3. Regeln: genau die vierzehn fragen die Funktion; genau die fuenfzehn
  -- Regeln ausser SELECT stehen auf den dreizehn Tabellen; jede Regel in public
  -- Zeichen fuer Zeichen wie vorher (0164 aendert keine).
  ist := array(select tablename || '.' || policyname from pg_policies
               where schemaname = 'public' and position('can_treat_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0);
  if not (ist @> soll_regeln and soll_regeln @> ist) then
    raise exception '0164 abgebrochen: Nicht genau die vierzehn Regeln fragen can_treat_player. Nichts wurde geaendert.';
  end if;
  ist := array(select tablename::text || '.' || policyname::text || ' (' || cmd || ')' from pg_policies
               where schemaname = 'public' and cmd <> 'SELECT' and tablename::text = any (akte));
  if not (ist @> soll_schreib and soll_schreib @> ist) then
    raise exception '0164 abgebrochen: Nicht genau die fuenfzehn Schreibregeln auf den Akte-Tabellen. Unerwartet: %; fehlt: %. Nichts wurde geaendert.',
      coalesce((select string_agg(x, ', ' order by x) from unnest(ist) x where x <> all(soll_schreib)), '-'),
      coalesce((select string_agg(x, ', ' order by x) from unnest(soll_schreib) x where x <> all(ist)), '-');
  end if;
  select string_agg(format('%s.%s (%s)', x.tabelle, x.regel, x.seite), ', ') into abw
  from (
    (select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'erwartet, fehlt' as seite
       from pg_temp.vor_0164_regeln
     except
     select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'erwartet, fehlt'
       from pg_policies where schemaname = 'public')
    union all
    (select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'unerwartet da'
       from pg_policies where schemaname = 'public'
     except
     select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'unerwartet da'
       from pg_temp.vor_0164_regeln)
  ) x;
  if abw is not null then
    raise exception '0164 abgebrochen: Regeln geaendert: %. Nichts wurde geaendert.', abw;
  end if;

  -- 4. Kein Schreibweg an den Regeln vorbei: kein nicht interner Ausloeser auf
  -- den dreizehn Tabellen, keine Funktion in public, die in eine davon schreibt.
  -- Was diese Suche uebersieht (truncate, merge, dynamisches SQL, Namen in
  -- Anfuehrungszeichen, andere Schemata, das TRUNCATE-Recht): Kopf, WAS DIE
  -- SELBSTPRUEFUNG NICHT SIEHT.
  select string_agg(tgrelid::regclass::text || '.' || tgname, ', ') into abw from pg_trigger
  where not tgisinternal and tgrelid in (select c.oid from pg_class c
                                          where c.relnamespace = 'public'::regnamespace and c.relname = any (akte));
  if abw is not null then
    raise exception '0164 abgebrochen: Ausloeser auf den Akte-Tabellen, die keine Migration kennt: %. Nichts wurde geaendert, Ausgabe an Claude.', abw;
  end if;
  select string_agg(p.oid::regprocedure::text, ', ') into abw from pg_proc p
  where p.pronamespace = 'public'::regnamespace
    and p.prosrc ~* ('(insert\s+into|update|delete\s+from)\s+(public\.)?(' || array_to_string(akte, '|') || ')\M');
  if abw is not null then
    raise exception '0164 abgebrochen: Funktionen schreiben in Akte-Tabellen: %. Ob sie ein Weg an den Regeln vorbei sind, klaert HG vorher. Nichts wurde geaendert, Ausgabe an Claude.', abw;
  end if;

  raise notice '0164: Akte schreiben nur Physio, Athletiktrainer und Admin (can_treat_player), Notizen legt weiter an, wer can_coach_player besteht; 14 Regeln fragen can_treat_player, 15 Schreibregeln auf den Akte-Tabellen wie erwartet, alle Regeln unveraendert; Selbstpruefung ohne Abweichung.';
end
$selbst$;

-- (commit entfernt)

select 'ABBRUCH-PROBE NICHT abgebrochen: 0164_akte_nur_behandelnde.sql lief durch';
rollback to savepoint abbruch_1;
\set ON_ERROR_STOP 1
select 'ABBRUCH-PROBE zurueck am Sicherungspunkt 1';
\echo '=== teil-0078-funktion.sql'
-- Ein erneuter Teil von 0078: die Funktion can_treat_player woertlich
-- (0078 Zeilen 19-25). Nur fuer zurueckgerollte Ketten (ath-a3f).
create or replace function public.can_treat_player(p uuid)
returns boolean language sql security definer set search_path = public stable as $$
  select exists (
    select 1 from public.profiles pl
    where pl.id = p and public.coaches_team(pl.team_id)
  );
$$;

\echo '=== Schritt 1 F'
set local search_path to default;
select 'S1-F|' || q.migration || '|' || q.da from (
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
\echo '=== ABBRUCH-PROBE 0164_akte_nur_behandelnde.sql'
savepoint abbruch_3;
\set ON_ERROR_STOP 0
-- ============================================================
-- 0164: Die Akte schreibt in der Datenbank nur, wer es in der App darf
--       (ath-yjo.2, Befund ath-72i)
-- ============================================================
-- WAS FALSCH WAR. `can_treat_player` (0078) fragte nur
-- `coaches_team(pl.team_id)` der Mannschaft des Athleten: Admin, oder JEDER mit
-- einer staff_teams-Zeile dieser Mannschaft, ohne Rolle. Der Kommentar darueber
-- versprach „Physio/AT der Mannschaft (staff_teams), nicht Trainer“; die
-- Funktion tat es nicht. Ein Trainer mit staff_teams-Zeile (oder ein Athlet mit
-- uebriggebliebener Zuordnung) konnte damit ueber die Schnittstelle die Akte
-- der Mannschaft anlegen, aendern und loeschen. Die App bietet ihm nur das
-- Anlegen einer Akte-Notiz an (injury_notes_insert, can_coach_player, bleibt).
--
-- DIE REGEL – woertlich aus der App (`src/app/akte/actions.ts:15–18`):
--
--   // Rollen, die die Akte bearbeiten dürfen (Trainer: nur Notizen).
--   function canTreatRole(p: Profile): boolean {
--     return p.role === "physio" || p.role === "athletic_trainer" || p.role === "admin";
--   }
--
-- Dazu die Zuordnung, die can_treat_player schon verlangte (coaches_team der
-- Mannschaft des Athleten), Zeichen fuer Zeichen. Uebersetzt:
--
--   Rolle physio, athletic_trainer oder admin  UND  der alte Rumpf
--
-- Eine POSITIVLISTE wie can_plan_team (0158) und can_enter_player (0161): Eine
-- kuenftige Rolle bekommt das Recht nicht von selbst. `user_role` hat heute
-- genau fuenf Werte (admin, player, trainer, athletic_trainer, physio). Die Form
-- `exists (…) and exists (…)` kann nie null werden.
--
-- WER WEITER SCHREIBT (nichts aendert sich fuer sie): Physio und
-- Athletiktrainer mit staff_teams-Zeile der Mannschaft des Athleten; Admin
-- (coaches_team ueber is_strict_admin, ohne Zuordnung); der Athlet auf
-- pain_reports und rehab_plan_checks ueber den eigenen Zweig
-- `player_id = auth.uid()` der Regel (nicht ueber can_treat_player); der
-- Trainer beim Anlegen einer Akte-Notiz (injury_notes_insert, can_coach_player).
-- Ein Athletiktrainer nur mit profiles.team_id durfte schon vorher nicht
-- (coaches_team kennt nur staff_teams) und darf es danach ebenso wenig.
--
-- WER NICHT MEHR SCHREIBT: jedes Konto mit staff_teams-Zeile, dessen Rolle
-- nicht in der Liste steht (Trainer, Athlet).
--
-- WER DIE FUNKTION FRAGT (lokal in pg_policies, Stand 0161; die Vor- und die
-- Selbstpruefung halten es fest): vierzehn Regeln auf dreizehn Tabellen. Elf
-- `for all`: anamnesis_records_write, injuries_write, injury_history_write,
-- injury_phases_write, injury_todos_write, physio_recos_write,
-- physio_sessions_write, rehab_goals_write, rehab_plan_checks_write,
-- rehab_plan_items_write, rehab_test_results_write; dazu injury_notes_update,
-- pain_reports_insert, pain_reports_update. Keine Funktion ruft sie. 0164
-- aendert keine dieser Regeln, nur die Funktion.
--
-- LESEN. `for all`-Regeln gelten auch beim Lesen. Jeder Zweig von
-- can_treat_player steht in can_view_player (0015), also bleibt jede Lesemenge
-- gleich, AUSSER beim eigenen Datensatz eines Kontos mit staff_teams-Zeile auf
-- der eigenen Mannschaft und einer Rolle ausserhalb der Liste (Athlet, oder
-- Trainer als Subjekt einer Akte). Es liest von der eigenen Akte NEUN Tabellen
-- nicht mehr: injuries, physio_sessions, injury_phases, anamnesis_records,
-- injury_history, rehab_test_results, injury_todos, rehab_goals und
-- rehab_plan_items (deren Unterabfrage auf injuries laeuft unter RLS). Es
-- BEHAELT pain_reports, rehab_plan_checks und physio_recommendations (eigener
-- Zweig der Leseregel). Gewollt (0078: der Athlet sieht die Akte nicht
-- direkt); die App liest die Reha-Sicht des Athleten ueber den Dienstzugang.
-- Lokal belegt mit einem Lesevergleich vor und nach 0164 (Bericht storage
-- ath-yjo.2).
--
-- NICHT TEIL, offen fuer HG: Drei der vierzehn Regeln sind auch fuer Physio und
-- Athletiktrainer weiter als die App (pain_reports, rehab_plan_checks,
-- injury_notes_update; ath-a3f), und Befehle, die die App nie anbietet, etwa
-- eine Verletzung loeschen (ath-d1v). 0164 stellt nur die Rolle richtig.
--
-- WAS 0164 TUT, eine Transaktion:
--   - can_treat_player neu, gleiche Signatur und Eigenschaften (stable,
--     security definer, search_path=public); der alte Rumpf steht Zeichen fuer
--     Zeichen als zweiter Teil darin;
--   - Rechte ausdruecklich: EXECUTE fuer authenticated und service_role,
--     nichts fuer PUBLIC und anon (die Rechteliste bleibt dabei, wie 0155 sie
--     hinterliess; die Selbstpruefung vergleicht sie);
--   - Kommentar am Objekt.
--
-- LAUFZEIT. can_treat_player liest jetzt zusaetzlich profiles fuer die Rolle,
-- je gepruefter Zeile (security definer wird nicht eingebettet), beim Schreiben
-- und, ueber die `for all`-Regeln, beim Lesen der Akte. Lokal gemessen
-- (Bericht storage ath-yjo.2): Physio liest alle Behandlungen und Verletzungen
-- seiner Mannschaften (112 und 11 Zeilen der Demodaten) und die Akte eines
-- Athleten (1 Verletzung, 14 Behandlungen), vier Abfragen, alte und neue
-- Funktion abwechselnd, je 30 Laeufe: Median der Ausfuehrungszeit
-- 7,1 -> 8,2 ms. Ueber die echte Datenbank sagt das nichts.
--
-- ============================================================
-- REIHENFOLGE: nach 0078, 0080 und 0155 (Schritt 4 des Fahrplans), unabhaengig
-- von 0161 und vom Code (kein Weg der App, den ein Trainer erreicht, schreibt
-- die Akte ausser der Notiz; die Akte-Seiten verlangen requirePhysio bzw.
-- requireManager mit canTreatRole).
-- 0164 prueft vorher den Stand und bricht sonst ohne Aenderung ab:
--   - can_treat_player mit dem Rumpf aus 0078 oder schon aus 0164;
--   - EXECUTE ausdruecklich fuer authenticated, keines fuer PUBLIC oder anon
--     (sonst fehlt 0155);
--   - genau die vierzehn Regeln oben nennen die Funktion;
--   - auf den dreizehn Tabellen stehen genau fuenfzehn Regeln ausser SELECT:
--     die vierzehn und injury_notes_insert (can_coach_player, die Notiz des
--     Trainers). Eine weitere Schreibregel, die etwas anderes fragt (etwa eine
--     ausserhalb des Repos angelegte `for all using (can_coach_player(…))`),
--     machte den Satz „Akte schreiben nur Physio, Athletiktrainer und Admin“
--     falsch; 0164 bricht dann mit ihrem Namen ab (Abfrage 4 unten).
-- NACH JEDEM ERNEUTEN LAUF EINES TEILS VON 0078 NOCH EINMAL: 0078 ersetzt die
-- Funktion ohne Nachfrage durch die Fassung ohne Rolle. Die ganze Datei 0078
-- laesst sich nicht noch einmal einspielen (`create policy` ohne Schutz bricht
-- ab); gemeint ist also ein Teil davon.
-- 0164 gibt anon und PUBLIC nichts; 0155 muss danach nicht noch einmal laufen.
-- Laeuft der RUECKWEG 0155 nach 0164, haben PUBLIC und anon das Ausfuehrrecht
-- auf can_treat_player wieder (aus rechte_sicherung.vor_0155). Harmlos (die
-- Funktion gibt fuer anon falsch zurueck), widerspricht aber dem Satz oben.
-- Rueckweg: supabase/rueckweg/0164_rueckweg.sql – er OEFFNET die Luecke wieder.
-- Er prueft den Rechtestand nach 0155 und laeuft darum VOR dem Rueckweg 0155.
--
-- ============================================================
-- ABFRAGEN VOR DEM EINSPIELEN (aendern nichts, ohne Platzhalter; im SQL-Editor
-- laeuft alles als postgres und sieht alle Zeilen):
--
-- 1) Wer steht in staff_teams, und wer schreibt ab 0164 die Akte nicht mehr:
--
--   select p.role::text as rolle,
--          count(distinct st.profile_id) as konten,
--          count(*) as zuordnungen,
--          case when p.role::text in ('physio', 'athletic_trainer', 'admin') then 'schreibt die Akte weiter'
--               else 'schreibt die Akte nicht mehr' end as ab_0164
--   from public.staff_teams st
--   join public.profiles p on p.id = st.profile_id
--   group by p.role
--   order by 1;
--
-- Erwartet: athletic_trainer und physio „schreibt die Akte weiter“. Eine Zeile
-- trainer oder player „schreibt die Akte nicht mehr“: genau die Konten, die
-- 0164 betrifft; bitte melden, bevor 0164 laeuft. Eine Zeile player heisst
-- ausserdem: Dieses Konto LIEST ueber can_view_player -> coaches_team die Akte
-- und das Befinden der Mannschaft seiner Zuordnung, ohne Rolle, und legt weiter
-- Akte-Notizen zu Mitspielern an (injury_notes_insert ueber can_coach_player ->
-- coaches_team). 0164 schliesst beides nicht (ath-n0a).
--
-- 2) Eintraege der Akte, deren Autor heute weder Physio noch Athletiktrainer
--    noch Admin ist:
--
--   select x.tabelle, coalesce(a.role::text, '(kein Autor)') as autor_rolle, count(*) as eintraege
--   from (
--     select 'injuries' as tabelle, created_by as autor from public.injuries
--     union all select 'physio_sessions', created_by from public.physio_sessions
--     union all select 'injury_phases', created_by from public.injury_phases
--     union all select 'injury_history', created_by from public.injury_history
--     union all select 'rehab_test_results', created_by from public.rehab_test_results
--     union all select 'rehab_plan_items', created_by from public.rehab_plan_items
--     union all select 'physio_recommendations', created_by from public.physio_recommendations
--     union all select 'injury_todos', created_by from public.injury_todos
--     union all select 'rehab_goals', created_by from public.rehab_goals
--     union all select 'injury_notes', author_id from public.injury_notes
--     union all select 'anamnesis_records', filled_by from public.anamnesis_records
--   ) x
--   left join public.profiles a on a.id = x.autor
--   where a.role is null or a.role::text not in ('physio', 'athletic_trainer', 'admin')
--   group by 1, 2
--   order by 1, 2;
--
-- Erwartet: Zeilen injury_notes|trainer (die Notiz des Trainers, bleibt
-- erlaubt). Jede andere Zeile mit trainer oder player bitte melden. Das ist
-- eine UNTERGRENZE fuer Schreiben ueber die App, kein Beleg dafuer, dass sonst
-- niemand schrieb: created_by setzt der Aufrufer selbst (kein Vorgabewert, die
-- Regel prueft ihn nicht), ueber die Schnittstelle also beliebig oder leer;
-- filled_by nennt nur den letzten Schreiber; injury_notes_update kann
-- author_id umschreiben; Aendern und Loeschen hinterlassen keine Spur.
-- pain_reports und rehab_plan_checks haben keine Autorenspalte (player_id ist
-- das Subjekt).
--
-- 3) Akte-Eintraege, deren Subjekt kein Athlet ist oder eine staff_teams-Zeile
--    hat (nur sie lesen ab 0164 weniger, siehe LESEN):
--
--   select x.tabelle, s.role::text as rolle_subjekt,
--          exists (select 1 from public.staff_teams st where st.profile_id = s.id and st.team_id = s.team_id) as zuordnung_eigene_mannschaft,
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
--      or exists (select 1 from public.staff_teams st where st.profile_id = s.id)
--   group by 1, 2, 3
--   order by 1, 2, 3;
--
-- Erwartet: keine Zeile. Eine Zeile mit zuordnung_eigene_mannschaft = true
-- und rolle_subjekt player oder trainer: dieses Konto liest seine eigenen
-- Eintraege in den neun Tabellen (LESEN) ab 0164 nicht mehr; bitte melden.
--
-- 4) Alle Regeln ausser SELECT auf den dreizehn Tabellen:
--
--   select tablename, policyname, cmd from pg_policies
--   where schemaname = 'public' and cmd <> 'SELECT'
--     and tablename in ('anamnesis_records','injuries','injury_history','injury_notes','injury_phases','injury_todos','pain_reports','physio_recommendations','physio_sessions','rehab_goals','rehab_plan_checks','rehab_plan_items','rehab_test_results')
--   order by 1, 2;
--
-- Erwartet: 15 Zeilen, die vierzehn oben (elf …_write mit ALL,
-- injury_notes_update UPDATE, pain_reports_insert INSERT, pain_reports_update
-- UPDATE) und injury_notes_insert INSERT. Jede andere Zeile: 0164 bricht ab;
-- bitte melden, nichts aendern.
--
-- WAS DIE SELBSTPRUEFUNG NICHT SIEHT (Punkt 4, „kein Schreibweg an den Regeln
-- vorbei“). Sie sucht nicht interne Ausloeser auf den dreizehn Tabellen und
-- Funktionen in public, deren Text `insert into`, `update` oder `delete from`
-- vor einem der dreizehn Namen hat. Sie uebersieht: `truncate` und
-- `merge into`; dynamisches SQL (`execute format(…)`); Tabellennamen in
-- Anfuehrungszeichen; Funktionen ausserhalb von public. Und TRUNCATE selbst:
-- authenticated hat das Tabellenrecht lokal auf allen dreizehn Akte-Tabellen
-- (has_table_privilege, 28.12.2026), und TRUNCATE kennt keine Zeilenregel. Ueber die
-- Schnittstelle ist es nicht erreichbar, das ist eine Annahme, ungeprueft.
-- Das Recht nimmt 0164 nicht weg; es gehoert zum Befund ath-88g.
-- Der Vergleich der fuenfzehn Schreibregeln (Vorpruefung, Selbstpruefung 3)
-- sieht Name und Befehl, nicht die Bedingung: Eine Regel gleichen Namens, die
-- ausserhalb des Repos eine andere Bedingung bekam, kommt durch (ath-30u).
-- ============================================================

-- (begin entfernt)
set local lock_timeout = '5s';

-- ---------- Vorher: Stand pruefen, sonst Abbruch ohne Aenderung ----------
do $pruef$
declare
  -- md5 des Rumpfs mit zusammengefassten Leerzeichen (wie 0156/0158/0161):
  treat_0078 constant text := '858326d4e8d3c41c45551a8d5ee2b64f';   -- wie 0078
  treat_0164 constant text := 'd8f8e1fefd9702f64dd6d460f3e89270';   -- wie 0164
  coach_team_0015 constant text := '08f3e8b369b84bdd71ce7f2cfc9b7fb2'; -- coaches_team wie 0015
  soll_regeln constant text[] := array[
    'anamnesis_records.anamnesis_records_write', 'injuries.injuries_write', 'injury_history.injury_history_write',
    'injury_notes.injury_notes_update', 'injury_phases.injury_phases_write', 'injury_todos.injury_todos_write',
    'pain_reports.pain_reports_insert', 'pain_reports.pain_reports_update', 'physio_recommendations.physio_recos_write',
    'physio_sessions.physio_sessions_write', 'rehab_goals.rehab_goals_write', 'rehab_plan_checks.rehab_plan_checks_write',
    'rehab_plan_items.rehab_plan_items_write', 'rehab_test_results.rehab_test_results_write'
  ];
  -- Alle Regeln ausser SELECT auf den dreizehn Tabellen: die vierzehn und
  -- injury_notes_insert, je mit Befehl (Kopf, Abfrage 4).
  soll_schreib constant text[] := array[
    'anamnesis_records.anamnesis_records_write (ALL)', 'injuries.injuries_write (ALL)',
    'injury_history.injury_history_write (ALL)', 'injury_notes.injury_notes_insert (INSERT)',
    'injury_notes.injury_notes_update (UPDATE)', 'injury_phases.injury_phases_write (ALL)',
    'injury_todos.injury_todos_write (ALL)', 'pain_reports.pain_reports_insert (INSERT)',
    'pain_reports.pain_reports_update (UPDATE)', 'physio_recommendations.physio_recos_write (ALL)',
    'physio_sessions.physio_sessions_write (ALL)', 'rehab_goals.rehab_goals_write (ALL)',
    'rehab_plan_checks.rehab_plan_checks_write (ALL)', 'rehab_plan_items.rehab_plan_items_write (ALL)',
    'rehab_test_results.rehab_test_results_write (ALL)'
  ];
  akte constant text[] := array['anamnesis_records', 'injuries', 'injury_history', 'injury_notes', 'injury_phases',
    'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals', 'rehab_plan_checks',
    'rehab_plan_items', 'rehab_test_results'];
  ist text[];
  roh text;
  fehlt text;
begin
  if to_regprocedure('public.can_treat_player(uuid)') is null
     or to_regprocedure('public.coaches_team(uuid)') is null then
    raise exception '0164 abgebrochen: can_treat_player oder coaches_team fehlt (0078 bzw. 0015). Nichts wurde geaendert, Ausgabe an Claude.';
  end if;

  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into roh
  from pg_proc where oid = to_regprocedure('public.can_treat_player(uuid)');
  if roh = treat_0078 then
    raise notice '0164: can_treat_player vorher wie 0078';
  elsif roh = treat_0164 then
    raise notice '0164: can_treat_player vorher schon wie 0164 (zweiter Lauf)';
  else
    raise exception '0164 abgebrochen: Der Rumpf von can_treat_player (md5 %) ist weder der aus 0078 noch der aus 0164 (ausserhalb des Repos geaendert?). Nichts wurde geaendert, Ausgabe an Claude.', roh;
  end if;

  -- Ausfuehrrechte wie nach 0155: ausdruecklich fuer authenticated, keines fuer
  -- PUBLIC oder anon. Sonst gaebe das grant unten etwas Neues, und die
  -- Selbstpruefung (Rechteliste vorher gleich nachher) braeche ab.
  select string_agg(w, ', ') into fehlt from (
    select 'authenticated ohne ausdrueckliches EXECUTE' as w
    where not exists (select 1 from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                      where p.oid = to_regprocedure('public.can_treat_player(uuid)')
                        and a.grantee = 'authenticated'::regrole and a.privilege_type = 'EXECUTE')
    union all
    select 'PUBLIC oder anon hat EXECUTE'
    where exists (select 1 from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                  where p.oid = to_regprocedure('public.can_treat_player(uuid)')
                    and a.grantee in (0, 'anon'::regrole) and a.privilege_type = 'EXECUTE')
  ) x;
  if fehlt is not null then
    raise exception '0164 abgebrochen: Die Ausfuehrrechte auf can_treat_player sind nicht wie nach 0155 (%). Erst 0155, dann 0164. Nichts wurde geaendert, Ausgabe an Claude.', fehlt;
  end if;

  -- Genau die vierzehn Regeln fragen die Funktion.
  ist := array(select tablename || '.' || policyname from pg_policies
               where schemaname = 'public' and position('can_treat_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0);
  if not (ist @> soll_regeln and soll_regeln @> ist) then
    raise exception '0164 abgebrochen: Andere Regeln als die vierzehn erwarteten fragen can_treat_player. Unerwartet: %; fehlt: %. Nichts wurde geaendert, Ausgabe an Claude.',
      coalesce((select string_agg(x, ', ') from unnest(ist) x where x <> all(soll_regeln)), '-'),
      coalesce((select string_agg(x, ', ') from unnest(soll_regeln) x where x <> all(ist)), '-');
  end if;

  -- Genau die fuenfzehn Regeln ausser SELECT auf den dreizehn Tabellen. Eine
  -- fremde Schreibregel, die etwas anderes fragt, kaeme an der Pruefung oben
  -- vorbei, und der Satz „Akte schreiben nur Physio, Athletiktrainer und Admin“
  -- waere falsch (critical Runde 1, F3).
  ist := array(select tablename::text || '.' || policyname::text || ' (' || cmd || ')' from pg_policies
               where schemaname = 'public' and cmd <> 'SELECT' and tablename::text = any (akte));
  if not (ist @> soll_schreib and soll_schreib @> ist) then
    raise exception '0164 abgebrochen: Auf den Akte-Tabellen stehen andere Schreibregeln als die fuenfzehn erwarteten. Unerwartet: %; fehlt: %. Nichts wurde geaendert, Ausgabe an Claude.',
      coalesce((select string_agg(x, ', ' order by x) from unnest(ist) x where x <> all(soll_schreib)), '-'),
      coalesce((select string_agg(x, ', ' order by x) from unnest(soll_schreib) x where x <> all(ist)), '-');
  end if;

  -- coaches_team bleibt; ein fremder Rumpf aendert nichts an der Rollenliste,
  -- wird aber gemeldet.
  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into roh
  from pg_proc where oid = to_regprocedure('public.coaches_team(uuid)');
  raise notice '0164: coaches_team %', case when roh = coach_team_0015 then 'wie 0015'
    else 'mit unbekanntem Rumpf ' || roh || ' (ausserhalb des Repos geaendert? bleibt stehen; bitte melden)' end;

  -- Stand fuer die Selbstpruefung: Merkmale der Funktion ohne Rumpf, alle Regeln in public.
  drop table if exists pg_temp.vor_0164_funktion;
  create temp table vor_0164_funktion on commit drop as
  select p.oid, concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                   p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                   p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                   pg_get_function_arguments(p.oid), pg_get_function_result(p.oid)) as merkmale
  from pg_proc p where p.oid = to_regprocedure('public.can_treat_player(uuid)');

  drop table if exists pg_temp.vor_0164_regeln;
  create temp table vor_0164_regeln on commit drop as
  select tablename::text as tabelle, policyname::text as regel, permissive, roles::text as rollen, cmd,
         coalesce(qual, '') as qual, coalesce(with_check, '') as with_check
  from pg_policies where schemaname = 'public';
end
$pruef$;

-- ---------- Die Regel: wer die Akte eines Athleten schreibt ----------
-- canTreatRole (src/app/akte/actions.ts) UND der Rumpf aus 0078. Nie null (Kopf).
create or replace function public.can_treat_player(p uuid)
returns boolean language sql security definer set search_path = public stable as $$
  select exists (
    select 1 from public.profiles me
    where me.id = auth.uid()
      and me.role::text in ('physio', 'athletic_trainer', 'admin')
  ) and exists (
    select 1 from public.profiles pl
    where pl.id = p and public.coaches_team(pl.team_id)
  );
$$;

revoke all on function public.can_treat_player(uuid) from public, anon;
grant execute on function public.can_treat_player(uuid) to authenticated, service_role;

comment on function public.can_treat_player(uuid) is
  'Behandelt den Athleten: Akte schreiben (14 Regeln auf 13 Tabellen, 0078/0080). '
  'Rolle physio, athletic_trainer oder admin (canTreatRole, src/app/akte/actions.ts) '
  'UND coaches_team der Mannschaft des Athleten. Nie null. Nie fuer Leseregeln: '
  'dafuer can_view_player bzw. lesbare_spieler (0164, ath-yjo.2).';

-- ---------- Selbstpruefung, sonst Abbruch ----------
do $selbst$
declare
  soll_regeln constant text[] := array[
    'anamnesis_records.anamnesis_records_write', 'injuries.injuries_write', 'injury_history.injury_history_write',
    'injury_notes.injury_notes_update', 'injury_phases.injury_phases_write', 'injury_todos.injury_todos_write',
    'pain_reports.pain_reports_insert', 'pain_reports.pain_reports_update', 'physio_recommendations.physio_recos_write',
    'physio_sessions.physio_sessions_write', 'rehab_goals.rehab_goals_write', 'rehab_plan_checks.rehab_plan_checks_write',
    'rehab_plan_items.rehab_plan_items_write', 'rehab_test_results.rehab_test_results_write'
  ];
  akte constant text[] := array['anamnesis_records', 'injuries', 'injury_history', 'injury_notes', 'injury_phases',
    'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals', 'rehab_plan_checks',
    'rehab_plan_items', 'rehab_test_results'];
  soll_schreib constant text[] := array[
    'anamnesis_records.anamnesis_records_write (ALL)', 'injuries.injuries_write (ALL)',
    'injury_history.injury_history_write (ALL)', 'injury_notes.injury_notes_insert (INSERT)',
    'injury_notes.injury_notes_update (UPDATE)', 'injury_phases.injury_phases_write (ALL)',
    'injury_todos.injury_todos_write (ALL)', 'pain_reports.pain_reports_insert (INSERT)',
    'pain_reports.pain_reports_update (UPDATE)', 'physio_recommendations.physio_recos_write (ALL)',
    'physio_sessions.physio_sessions_write (ALL)', 'rehab_goals.rehab_goals_write (ALL)',
    'rehab_plan_checks.rehab_plan_checks_write (ALL)', 'rehab_plan_items.rehab_plan_items_write (ALL)',
    'rehab_test_results.rehab_test_results_write (ALL)'
  ];
  abw text;
  ist text[];
begin
  -- 1. Merkmale der Funktion (Rechteliste eingeschlossen) wie vorher.
  select string_agg(E'vorher:  ' || v.merkmale || E'\n    nachher: ' ||
           concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                     p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                     p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                     pg_get_function_arguments(p.oid), pg_get_function_result(p.oid)), E'\n  ')
    into abw
  from pg_temp.vor_0164_funktion v join pg_proc p on p.oid = v.oid
  where v.merkmale is distinct from concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                     p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                     p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                     pg_get_function_arguments(p.oid), pg_get_function_result(p.oid));
  if abw is not null then
    raise exception E'0164 abgebrochen: Merkmale von can_treat_player geaendert. Nichts wurde geaendert.\n  %', abw;
  end if;
  if (select count(*) from pg_temp.vor_0164_funktion) <> 1 then
    raise exception '0164 abgebrochen: can_treat_player nicht genau einmal geprueft. Nichts wurde geaendert.';
  end if;

  -- 2. Rumpf wie im Repo; definer, stable, search_path, EXECUTE nur
  -- authenticated und service_role.
  if (select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) from pg_proc
      where oid = to_regprocedure('public.can_treat_player(uuid)')) is distinct from 'd8f8e1fefd9702f64dd6d460f3e89270' then
    raise exception '0164 abgebrochen: Der Rumpf von can_treat_player weicht vom Repo ab. Nichts wurde geaendert.';
  end if;
  if not (select p.prosecdef and p.provolatile = 's' and p.proconfig::text = '{search_path=public}'
                 and has_function_privilege('authenticated', p.oid, 'EXECUTE')
                 and has_function_privilege('service_role', p.oid, 'EXECUTE')
                 and not has_function_privilege('anon', p.oid, 'EXECUTE')
                 and not exists (select 1 from aclexplode(p.proacl) a where a.grantee = 0)
          from pg_proc p where p.oid = to_regprocedure('public.can_treat_player(uuid)')) then
    raise exception '0164 abgebrochen: can_treat_player hat nicht definer, stable, search_path=public und EXECUTE nur fuer authenticated/service_role. Nichts wurde geaendert.';
  end if;

  -- 3. Regeln: genau die vierzehn fragen die Funktion; genau die fuenfzehn
  -- Regeln ausser SELECT stehen auf den dreizehn Tabellen; jede Regel in public
  -- Zeichen fuer Zeichen wie vorher (0164 aendert keine).
  ist := array(select tablename || '.' || policyname from pg_policies
               where schemaname = 'public' and position('can_treat_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0);
  if not (ist @> soll_regeln and soll_regeln @> ist) then
    raise exception '0164 abgebrochen: Nicht genau die vierzehn Regeln fragen can_treat_player. Nichts wurde geaendert.';
  end if;
  ist := array(select tablename::text || '.' || policyname::text || ' (' || cmd || ')' from pg_policies
               where schemaname = 'public' and cmd <> 'SELECT' and tablename::text = any (akte));
  if not (ist @> soll_schreib and soll_schreib @> ist) then
    raise exception '0164 abgebrochen: Nicht genau die fuenfzehn Schreibregeln auf den Akte-Tabellen. Unerwartet: %; fehlt: %. Nichts wurde geaendert.',
      coalesce((select string_agg(x, ', ' order by x) from unnest(ist) x where x <> all(soll_schreib)), '-'),
      coalesce((select string_agg(x, ', ' order by x) from unnest(soll_schreib) x where x <> all(ist)), '-');
  end if;
  select string_agg(format('%s.%s (%s)', x.tabelle, x.regel, x.seite), ', ') into abw
  from (
    (select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'erwartet, fehlt' as seite
       from pg_temp.vor_0164_regeln
     except
     select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'erwartet, fehlt'
       from pg_policies where schemaname = 'public')
    union all
    (select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'unerwartet da'
       from pg_policies where schemaname = 'public'
     except
     select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'unerwartet da'
       from pg_temp.vor_0164_regeln)
  ) x;
  if abw is not null then
    raise exception '0164 abgebrochen: Regeln geaendert: %. Nichts wurde geaendert.', abw;
  end if;

  -- 4. Kein Schreibweg an den Regeln vorbei: kein nicht interner Ausloeser auf
  -- den dreizehn Tabellen, keine Funktion in public, die in eine davon schreibt.
  -- Was diese Suche uebersieht (truncate, merge, dynamisches SQL, Namen in
  -- Anfuehrungszeichen, andere Schemata, das TRUNCATE-Recht): Kopf, WAS DIE
  -- SELBSTPRUEFUNG NICHT SIEHT.
  select string_agg(tgrelid::regclass::text || '.' || tgname, ', ') into abw from pg_trigger
  where not tgisinternal and tgrelid in (select c.oid from pg_class c
                                          where c.relnamespace = 'public'::regnamespace and c.relname = any (akte));
  if abw is not null then
    raise exception '0164 abgebrochen: Ausloeser auf den Akte-Tabellen, die keine Migration kennt: %. Nichts wurde geaendert, Ausgabe an Claude.', abw;
  end if;
  select string_agg(p.oid::regprocedure::text, ', ') into abw from pg_proc p
  where p.pronamespace = 'public'::regnamespace
    and p.prosrc ~* ('(insert\s+into|update|delete\s+from)\s+(public\.)?(' || array_to_string(akte, '|') || ')\M');
  if abw is not null then
    raise exception '0164 abgebrochen: Funktionen schreiben in Akte-Tabellen: %. Ob sie ein Weg an den Regeln vorbei sind, klaert HG vorher. Nichts wurde geaendert, Ausgabe an Claude.', abw;
  end if;

  raise notice '0164: Akte schreiben nur Physio, Athletiktrainer und Admin (can_treat_player), Notizen legt weiter an, wer can_coach_player besteht; 14 Regeln fragen can_treat_player, 15 Schreibregeln auf den Akte-Tabellen wie erwartet, alle Regeln unveraendert; Selbstpruefung ohne Abweichung.';
end
$selbst$;

-- (commit entfernt)

select 'ABBRUCH-PROBE NICHT abgebrochen: 0164_akte_nur_behandelnde.sql lief durch';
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

\echo '=== 0164_akte_nur_behandelnde.sql'
-- ============================================================
-- 0164: Die Akte schreibt in der Datenbank nur, wer es in der App darf
--       (ath-yjo.2, Befund ath-72i)
-- ============================================================
-- WAS FALSCH WAR. `can_treat_player` (0078) fragte nur
-- `coaches_team(pl.team_id)` der Mannschaft des Athleten: Admin, oder JEDER mit
-- einer staff_teams-Zeile dieser Mannschaft, ohne Rolle. Der Kommentar darueber
-- versprach „Physio/AT der Mannschaft (staff_teams), nicht Trainer“; die
-- Funktion tat es nicht. Ein Trainer mit staff_teams-Zeile (oder ein Athlet mit
-- uebriggebliebener Zuordnung) konnte damit ueber die Schnittstelle die Akte
-- der Mannschaft anlegen, aendern und loeschen. Die App bietet ihm nur das
-- Anlegen einer Akte-Notiz an (injury_notes_insert, can_coach_player, bleibt).
--
-- DIE REGEL – woertlich aus der App (`src/app/akte/actions.ts:15–18`):
--
--   // Rollen, die die Akte bearbeiten dürfen (Trainer: nur Notizen).
--   function canTreatRole(p: Profile): boolean {
--     return p.role === "physio" || p.role === "athletic_trainer" || p.role === "admin";
--   }
--
-- Dazu die Zuordnung, die can_treat_player schon verlangte (coaches_team der
-- Mannschaft des Athleten), Zeichen fuer Zeichen. Uebersetzt:
--
--   Rolle physio, athletic_trainer oder admin  UND  der alte Rumpf
--
-- Eine POSITIVLISTE wie can_plan_team (0158) und can_enter_player (0161): Eine
-- kuenftige Rolle bekommt das Recht nicht von selbst. `user_role` hat heute
-- genau fuenf Werte (admin, player, trainer, athletic_trainer, physio). Die Form
-- `exists (…) and exists (…)` kann nie null werden.
--
-- WER WEITER SCHREIBT (nichts aendert sich fuer sie): Physio und
-- Athletiktrainer mit staff_teams-Zeile der Mannschaft des Athleten; Admin
-- (coaches_team ueber is_strict_admin, ohne Zuordnung); der Athlet auf
-- pain_reports und rehab_plan_checks ueber den eigenen Zweig
-- `player_id = auth.uid()` der Regel (nicht ueber can_treat_player); der
-- Trainer beim Anlegen einer Akte-Notiz (injury_notes_insert, can_coach_player).
-- Ein Athletiktrainer nur mit profiles.team_id durfte schon vorher nicht
-- (coaches_team kennt nur staff_teams) und darf es danach ebenso wenig.
--
-- WER NICHT MEHR SCHREIBT: jedes Konto mit staff_teams-Zeile, dessen Rolle
-- nicht in der Liste steht (Trainer, Athlet).
--
-- WER DIE FUNKTION FRAGT (lokal in pg_policies, Stand 0161; die Vor- und die
-- Selbstpruefung halten es fest): vierzehn Regeln auf dreizehn Tabellen. Elf
-- `for all`: anamnesis_records_write, injuries_write, injury_history_write,
-- injury_phases_write, injury_todos_write, physio_recos_write,
-- physio_sessions_write, rehab_goals_write, rehab_plan_checks_write,
-- rehab_plan_items_write, rehab_test_results_write; dazu injury_notes_update,
-- pain_reports_insert, pain_reports_update. Keine Funktion ruft sie. 0164
-- aendert keine dieser Regeln, nur die Funktion.
--
-- LESEN. `for all`-Regeln gelten auch beim Lesen. Jeder Zweig von
-- can_treat_player steht in can_view_player (0015), also bleibt jede Lesemenge
-- gleich, AUSSER beim eigenen Datensatz eines Kontos mit staff_teams-Zeile auf
-- der eigenen Mannschaft und einer Rolle ausserhalb der Liste (Athlet, oder
-- Trainer als Subjekt einer Akte). Es liest von der eigenen Akte NEUN Tabellen
-- nicht mehr: injuries, physio_sessions, injury_phases, anamnesis_records,
-- injury_history, rehab_test_results, injury_todos, rehab_goals und
-- rehab_plan_items (deren Unterabfrage auf injuries laeuft unter RLS). Es
-- BEHAELT pain_reports, rehab_plan_checks und physio_recommendations (eigener
-- Zweig der Leseregel). Gewollt (0078: der Athlet sieht die Akte nicht
-- direkt); die App liest die Reha-Sicht des Athleten ueber den Dienstzugang.
-- Lokal belegt mit einem Lesevergleich vor und nach 0164 (Bericht storage
-- ath-yjo.2).
--
-- NICHT TEIL, offen fuer HG: Drei der vierzehn Regeln sind auch fuer Physio und
-- Athletiktrainer weiter als die App (pain_reports, rehab_plan_checks,
-- injury_notes_update; ath-a3f), und Befehle, die die App nie anbietet, etwa
-- eine Verletzung loeschen (ath-d1v). 0164 stellt nur die Rolle richtig.
--
-- WAS 0164 TUT, eine Transaktion:
--   - can_treat_player neu, gleiche Signatur und Eigenschaften (stable,
--     security definer, search_path=public); der alte Rumpf steht Zeichen fuer
--     Zeichen als zweiter Teil darin;
--   - Rechte ausdruecklich: EXECUTE fuer authenticated und service_role,
--     nichts fuer PUBLIC und anon (die Rechteliste bleibt dabei, wie 0155 sie
--     hinterliess; die Selbstpruefung vergleicht sie);
--   - Kommentar am Objekt.
--
-- LAUFZEIT. can_treat_player liest jetzt zusaetzlich profiles fuer die Rolle,
-- je gepruefter Zeile (security definer wird nicht eingebettet), beim Schreiben
-- und, ueber die `for all`-Regeln, beim Lesen der Akte. Lokal gemessen
-- (Bericht storage ath-yjo.2): Physio liest alle Behandlungen und Verletzungen
-- seiner Mannschaften (112 und 11 Zeilen der Demodaten) und die Akte eines
-- Athleten (1 Verletzung, 14 Behandlungen), vier Abfragen, alte und neue
-- Funktion abwechselnd, je 30 Laeufe: Median der Ausfuehrungszeit
-- 7,1 -> 8,2 ms. Ueber die echte Datenbank sagt das nichts.
--
-- ============================================================
-- REIHENFOLGE: nach 0078, 0080 und 0155 (Schritt 4 des Fahrplans), unabhaengig
-- von 0161 und vom Code (kein Weg der App, den ein Trainer erreicht, schreibt
-- die Akte ausser der Notiz; die Akte-Seiten verlangen requirePhysio bzw.
-- requireManager mit canTreatRole).
-- 0164 prueft vorher den Stand und bricht sonst ohne Aenderung ab:
--   - can_treat_player mit dem Rumpf aus 0078 oder schon aus 0164;
--   - EXECUTE ausdruecklich fuer authenticated, keines fuer PUBLIC oder anon
--     (sonst fehlt 0155);
--   - genau die vierzehn Regeln oben nennen die Funktion;
--   - auf den dreizehn Tabellen stehen genau fuenfzehn Regeln ausser SELECT:
--     die vierzehn und injury_notes_insert (can_coach_player, die Notiz des
--     Trainers). Eine weitere Schreibregel, die etwas anderes fragt (etwa eine
--     ausserhalb des Repos angelegte `for all using (can_coach_player(…))`),
--     machte den Satz „Akte schreiben nur Physio, Athletiktrainer und Admin“
--     falsch; 0164 bricht dann mit ihrem Namen ab (Abfrage 4 unten).
-- NACH JEDEM ERNEUTEN LAUF EINES TEILS VON 0078 NOCH EINMAL: 0078 ersetzt die
-- Funktion ohne Nachfrage durch die Fassung ohne Rolle. Die ganze Datei 0078
-- laesst sich nicht noch einmal einspielen (`create policy` ohne Schutz bricht
-- ab); gemeint ist also ein Teil davon.
-- 0164 gibt anon und PUBLIC nichts; 0155 muss danach nicht noch einmal laufen.
-- Laeuft der RUECKWEG 0155 nach 0164, haben PUBLIC und anon das Ausfuehrrecht
-- auf can_treat_player wieder (aus rechte_sicherung.vor_0155). Harmlos (die
-- Funktion gibt fuer anon falsch zurueck), widerspricht aber dem Satz oben.
-- Rueckweg: supabase/rueckweg/0164_rueckweg.sql – er OEFFNET die Luecke wieder.
-- Er prueft den Rechtestand nach 0155 und laeuft darum VOR dem Rueckweg 0155.
--
-- ============================================================
-- ABFRAGEN VOR DEM EINSPIELEN (aendern nichts, ohne Platzhalter; im SQL-Editor
-- laeuft alles als postgres und sieht alle Zeilen):
--
-- 1) Wer steht in staff_teams, und wer schreibt ab 0164 die Akte nicht mehr:
--
--   select p.role::text as rolle,
--          count(distinct st.profile_id) as konten,
--          count(*) as zuordnungen,
--          case when p.role::text in ('physio', 'athletic_trainer', 'admin') then 'schreibt die Akte weiter'
--               else 'schreibt die Akte nicht mehr' end as ab_0164
--   from public.staff_teams st
--   join public.profiles p on p.id = st.profile_id
--   group by p.role
--   order by 1;
--
-- Erwartet: athletic_trainer und physio „schreibt die Akte weiter“. Eine Zeile
-- trainer oder player „schreibt die Akte nicht mehr“: genau die Konten, die
-- 0164 betrifft; bitte melden, bevor 0164 laeuft. Eine Zeile player heisst
-- ausserdem: Dieses Konto LIEST ueber can_view_player -> coaches_team die Akte
-- und das Befinden der Mannschaft seiner Zuordnung, ohne Rolle, und legt weiter
-- Akte-Notizen zu Mitspielern an (injury_notes_insert ueber can_coach_player ->
-- coaches_team). 0164 schliesst beides nicht (ath-n0a).
--
-- 2) Eintraege der Akte, deren Autor heute weder Physio noch Athletiktrainer
--    noch Admin ist:
--
--   select x.tabelle, coalesce(a.role::text, '(kein Autor)') as autor_rolle, count(*) as eintraege
--   from (
--     select 'injuries' as tabelle, created_by as autor from public.injuries
--     union all select 'physio_sessions', created_by from public.physio_sessions
--     union all select 'injury_phases', created_by from public.injury_phases
--     union all select 'injury_history', created_by from public.injury_history
--     union all select 'rehab_test_results', created_by from public.rehab_test_results
--     union all select 'rehab_plan_items', created_by from public.rehab_plan_items
--     union all select 'physio_recommendations', created_by from public.physio_recommendations
--     union all select 'injury_todos', created_by from public.injury_todos
--     union all select 'rehab_goals', created_by from public.rehab_goals
--     union all select 'injury_notes', author_id from public.injury_notes
--     union all select 'anamnesis_records', filled_by from public.anamnesis_records
--   ) x
--   left join public.profiles a on a.id = x.autor
--   where a.role is null or a.role::text not in ('physio', 'athletic_trainer', 'admin')
--   group by 1, 2
--   order by 1, 2;
--
-- Erwartet: Zeilen injury_notes|trainer (die Notiz des Trainers, bleibt
-- erlaubt). Jede andere Zeile mit trainer oder player bitte melden. Das ist
-- eine UNTERGRENZE fuer Schreiben ueber die App, kein Beleg dafuer, dass sonst
-- niemand schrieb: created_by setzt der Aufrufer selbst (kein Vorgabewert, die
-- Regel prueft ihn nicht), ueber die Schnittstelle also beliebig oder leer;
-- filled_by nennt nur den letzten Schreiber; injury_notes_update kann
-- author_id umschreiben; Aendern und Loeschen hinterlassen keine Spur.
-- pain_reports und rehab_plan_checks haben keine Autorenspalte (player_id ist
-- das Subjekt).
--
-- 3) Akte-Eintraege, deren Subjekt kein Athlet ist oder eine staff_teams-Zeile
--    hat (nur sie lesen ab 0164 weniger, siehe LESEN):
--
--   select x.tabelle, s.role::text as rolle_subjekt,
--          exists (select 1 from public.staff_teams st where st.profile_id = s.id and st.team_id = s.team_id) as zuordnung_eigene_mannschaft,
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
--      or exists (select 1 from public.staff_teams st where st.profile_id = s.id)
--   group by 1, 2, 3
--   order by 1, 2, 3;
--
-- Erwartet: keine Zeile. Eine Zeile mit zuordnung_eigene_mannschaft = true
-- und rolle_subjekt player oder trainer: dieses Konto liest seine eigenen
-- Eintraege in den neun Tabellen (LESEN) ab 0164 nicht mehr; bitte melden.
--
-- 4) Alle Regeln ausser SELECT auf den dreizehn Tabellen:
--
--   select tablename, policyname, cmd from pg_policies
--   where schemaname = 'public' and cmd <> 'SELECT'
--     and tablename in ('anamnesis_records','injuries','injury_history','injury_notes','injury_phases','injury_todos','pain_reports','physio_recommendations','physio_sessions','rehab_goals','rehab_plan_checks','rehab_plan_items','rehab_test_results')
--   order by 1, 2;
--
-- Erwartet: 15 Zeilen, die vierzehn oben (elf …_write mit ALL,
-- injury_notes_update UPDATE, pain_reports_insert INSERT, pain_reports_update
-- UPDATE) und injury_notes_insert INSERT. Jede andere Zeile: 0164 bricht ab;
-- bitte melden, nichts aendern.
--
-- WAS DIE SELBSTPRUEFUNG NICHT SIEHT (Punkt 4, „kein Schreibweg an den Regeln
-- vorbei“). Sie sucht nicht interne Ausloeser auf den dreizehn Tabellen und
-- Funktionen in public, deren Text `insert into`, `update` oder `delete from`
-- vor einem der dreizehn Namen hat. Sie uebersieht: `truncate` und
-- `merge into`; dynamisches SQL (`execute format(…)`); Tabellennamen in
-- Anfuehrungszeichen; Funktionen ausserhalb von public. Und TRUNCATE selbst:
-- authenticated hat das Tabellenrecht lokal auf allen dreizehn Akte-Tabellen
-- (has_table_privilege, 28.12.2026), und TRUNCATE kennt keine Zeilenregel. Ueber die
-- Schnittstelle ist es nicht erreichbar, das ist eine Annahme, ungeprueft.
-- Das Recht nimmt 0164 nicht weg; es gehoert zum Befund ath-88g.
-- Der Vergleich der fuenfzehn Schreibregeln (Vorpruefung, Selbstpruefung 3)
-- sieht Name und Befehl, nicht die Bedingung: Eine Regel gleichen Namens, die
-- ausserhalb des Repos eine andere Bedingung bekam, kommt durch (ath-30u).
-- ============================================================

-- (begin entfernt)
set local lock_timeout = '5s';

-- ---------- Vorher: Stand pruefen, sonst Abbruch ohne Aenderung ----------
do $pruef$
declare
  -- md5 des Rumpfs mit zusammengefassten Leerzeichen (wie 0156/0158/0161):
  treat_0078 constant text := '858326d4e8d3c41c45551a8d5ee2b64f';   -- wie 0078
  treat_0164 constant text := 'd8f8e1fefd9702f64dd6d460f3e89270';   -- wie 0164
  coach_team_0015 constant text := '08f3e8b369b84bdd71ce7f2cfc9b7fb2'; -- coaches_team wie 0015
  soll_regeln constant text[] := array[
    'anamnesis_records.anamnesis_records_write', 'injuries.injuries_write', 'injury_history.injury_history_write',
    'injury_notes.injury_notes_update', 'injury_phases.injury_phases_write', 'injury_todos.injury_todos_write',
    'pain_reports.pain_reports_insert', 'pain_reports.pain_reports_update', 'physio_recommendations.physio_recos_write',
    'physio_sessions.physio_sessions_write', 'rehab_goals.rehab_goals_write', 'rehab_plan_checks.rehab_plan_checks_write',
    'rehab_plan_items.rehab_plan_items_write', 'rehab_test_results.rehab_test_results_write'
  ];
  -- Alle Regeln ausser SELECT auf den dreizehn Tabellen: die vierzehn und
  -- injury_notes_insert, je mit Befehl (Kopf, Abfrage 4).
  soll_schreib constant text[] := array[
    'anamnesis_records.anamnesis_records_write (ALL)', 'injuries.injuries_write (ALL)',
    'injury_history.injury_history_write (ALL)', 'injury_notes.injury_notes_insert (INSERT)',
    'injury_notes.injury_notes_update (UPDATE)', 'injury_phases.injury_phases_write (ALL)',
    'injury_todos.injury_todos_write (ALL)', 'pain_reports.pain_reports_insert (INSERT)',
    'pain_reports.pain_reports_update (UPDATE)', 'physio_recommendations.physio_recos_write (ALL)',
    'physio_sessions.physio_sessions_write (ALL)', 'rehab_goals.rehab_goals_write (ALL)',
    'rehab_plan_checks.rehab_plan_checks_write (ALL)', 'rehab_plan_items.rehab_plan_items_write (ALL)',
    'rehab_test_results.rehab_test_results_write (ALL)'
  ];
  akte constant text[] := array['anamnesis_records', 'injuries', 'injury_history', 'injury_notes', 'injury_phases',
    'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals', 'rehab_plan_checks',
    'rehab_plan_items', 'rehab_test_results'];
  ist text[];
  roh text;
  fehlt text;
begin
  if to_regprocedure('public.can_treat_player(uuid)') is null
     or to_regprocedure('public.coaches_team(uuid)') is null then
    raise exception '0164 abgebrochen: can_treat_player oder coaches_team fehlt (0078 bzw. 0015). Nichts wurde geaendert, Ausgabe an Claude.';
  end if;

  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into roh
  from pg_proc where oid = to_regprocedure('public.can_treat_player(uuid)');
  if roh = treat_0078 then
    raise notice '0164: can_treat_player vorher wie 0078';
  elsif roh = treat_0164 then
    raise notice '0164: can_treat_player vorher schon wie 0164 (zweiter Lauf)';
  else
    raise exception '0164 abgebrochen: Der Rumpf von can_treat_player (md5 %) ist weder der aus 0078 noch der aus 0164 (ausserhalb des Repos geaendert?). Nichts wurde geaendert, Ausgabe an Claude.', roh;
  end if;

  -- Ausfuehrrechte wie nach 0155: ausdruecklich fuer authenticated, keines fuer
  -- PUBLIC oder anon. Sonst gaebe das grant unten etwas Neues, und die
  -- Selbstpruefung (Rechteliste vorher gleich nachher) braeche ab.
  select string_agg(w, ', ') into fehlt from (
    select 'authenticated ohne ausdrueckliches EXECUTE' as w
    where not exists (select 1 from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                      where p.oid = to_regprocedure('public.can_treat_player(uuid)')
                        and a.grantee = 'authenticated'::regrole and a.privilege_type = 'EXECUTE')
    union all
    select 'PUBLIC oder anon hat EXECUTE'
    where exists (select 1 from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                  where p.oid = to_regprocedure('public.can_treat_player(uuid)')
                    and a.grantee in (0, 'anon'::regrole) and a.privilege_type = 'EXECUTE')
  ) x;
  if fehlt is not null then
    raise exception '0164 abgebrochen: Die Ausfuehrrechte auf can_treat_player sind nicht wie nach 0155 (%). Erst 0155, dann 0164. Nichts wurde geaendert, Ausgabe an Claude.', fehlt;
  end if;

  -- Genau die vierzehn Regeln fragen die Funktion.
  ist := array(select tablename || '.' || policyname from pg_policies
               where schemaname = 'public' and position('can_treat_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0);
  if not (ist @> soll_regeln and soll_regeln @> ist) then
    raise exception '0164 abgebrochen: Andere Regeln als die vierzehn erwarteten fragen can_treat_player. Unerwartet: %; fehlt: %. Nichts wurde geaendert, Ausgabe an Claude.',
      coalesce((select string_agg(x, ', ') from unnest(ist) x where x <> all(soll_regeln)), '-'),
      coalesce((select string_agg(x, ', ') from unnest(soll_regeln) x where x <> all(ist)), '-');
  end if;

  -- Genau die fuenfzehn Regeln ausser SELECT auf den dreizehn Tabellen. Eine
  -- fremde Schreibregel, die etwas anderes fragt, kaeme an der Pruefung oben
  -- vorbei, und der Satz „Akte schreiben nur Physio, Athletiktrainer und Admin“
  -- waere falsch (critical Runde 1, F3).
  ist := array(select tablename::text || '.' || policyname::text || ' (' || cmd || ')' from pg_policies
               where schemaname = 'public' and cmd <> 'SELECT' and tablename::text = any (akte));
  if not (ist @> soll_schreib and soll_schreib @> ist) then
    raise exception '0164 abgebrochen: Auf den Akte-Tabellen stehen andere Schreibregeln als die fuenfzehn erwarteten. Unerwartet: %; fehlt: %. Nichts wurde geaendert, Ausgabe an Claude.',
      coalesce((select string_agg(x, ', ' order by x) from unnest(ist) x where x <> all(soll_schreib)), '-'),
      coalesce((select string_agg(x, ', ' order by x) from unnest(soll_schreib) x where x <> all(ist)), '-');
  end if;

  -- coaches_team bleibt; ein fremder Rumpf aendert nichts an der Rollenliste,
  -- wird aber gemeldet.
  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into roh
  from pg_proc where oid = to_regprocedure('public.coaches_team(uuid)');
  raise notice '0164: coaches_team %', case when roh = coach_team_0015 then 'wie 0015'
    else 'mit unbekanntem Rumpf ' || roh || ' (ausserhalb des Repos geaendert? bleibt stehen; bitte melden)' end;

  -- Stand fuer die Selbstpruefung: Merkmale der Funktion ohne Rumpf, alle Regeln in public.
  drop table if exists pg_temp.vor_0164_funktion;
  create temp table vor_0164_funktion on commit drop as
  select p.oid, concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                   p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                   p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                   pg_get_function_arguments(p.oid), pg_get_function_result(p.oid)) as merkmale
  from pg_proc p where p.oid = to_regprocedure('public.can_treat_player(uuid)');

  drop table if exists pg_temp.vor_0164_regeln;
  create temp table vor_0164_regeln on commit drop as
  select tablename::text as tabelle, policyname::text as regel, permissive, roles::text as rollen, cmd,
         coalesce(qual, '') as qual, coalesce(with_check, '') as with_check
  from pg_policies where schemaname = 'public';
end
$pruef$;

-- ---------- Die Regel: wer die Akte eines Athleten schreibt ----------
-- canTreatRole (src/app/akte/actions.ts) UND der Rumpf aus 0078. Nie null (Kopf).
create or replace function public.can_treat_player(p uuid)
returns boolean language sql security definer set search_path = public stable as $$
  select exists (
    select 1 from public.profiles me
    where me.id = auth.uid()
      and me.role::text in ('physio', 'athletic_trainer', 'admin')
  ) and exists (
    select 1 from public.profiles pl
    where pl.id = p and public.coaches_team(pl.team_id)
  );
$$;

revoke all on function public.can_treat_player(uuid) from public, anon;
grant execute on function public.can_treat_player(uuid) to authenticated, service_role;

comment on function public.can_treat_player(uuid) is
  'Behandelt den Athleten: Akte schreiben (14 Regeln auf 13 Tabellen, 0078/0080). '
  'Rolle physio, athletic_trainer oder admin (canTreatRole, src/app/akte/actions.ts) '
  'UND coaches_team der Mannschaft des Athleten. Nie null. Nie fuer Leseregeln: '
  'dafuer can_view_player bzw. lesbare_spieler (0164, ath-yjo.2).';

-- ---------- Selbstpruefung, sonst Abbruch ----------
do $selbst$
declare
  soll_regeln constant text[] := array[
    'anamnesis_records.anamnesis_records_write', 'injuries.injuries_write', 'injury_history.injury_history_write',
    'injury_notes.injury_notes_update', 'injury_phases.injury_phases_write', 'injury_todos.injury_todos_write',
    'pain_reports.pain_reports_insert', 'pain_reports.pain_reports_update', 'physio_recommendations.physio_recos_write',
    'physio_sessions.physio_sessions_write', 'rehab_goals.rehab_goals_write', 'rehab_plan_checks.rehab_plan_checks_write',
    'rehab_plan_items.rehab_plan_items_write', 'rehab_test_results.rehab_test_results_write'
  ];
  akte constant text[] := array['anamnesis_records', 'injuries', 'injury_history', 'injury_notes', 'injury_phases',
    'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals', 'rehab_plan_checks',
    'rehab_plan_items', 'rehab_test_results'];
  soll_schreib constant text[] := array[
    'anamnesis_records.anamnesis_records_write (ALL)', 'injuries.injuries_write (ALL)',
    'injury_history.injury_history_write (ALL)', 'injury_notes.injury_notes_insert (INSERT)',
    'injury_notes.injury_notes_update (UPDATE)', 'injury_phases.injury_phases_write (ALL)',
    'injury_todos.injury_todos_write (ALL)', 'pain_reports.pain_reports_insert (INSERT)',
    'pain_reports.pain_reports_update (UPDATE)', 'physio_recommendations.physio_recos_write (ALL)',
    'physio_sessions.physio_sessions_write (ALL)', 'rehab_goals.rehab_goals_write (ALL)',
    'rehab_plan_checks.rehab_plan_checks_write (ALL)', 'rehab_plan_items.rehab_plan_items_write (ALL)',
    'rehab_test_results.rehab_test_results_write (ALL)'
  ];
  abw text;
  ist text[];
begin
  -- 1. Merkmale der Funktion (Rechteliste eingeschlossen) wie vorher.
  select string_agg(E'vorher:  ' || v.merkmale || E'\n    nachher: ' ||
           concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                     p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                     p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                     pg_get_function_arguments(p.oid), pg_get_function_result(p.oid)), E'\n  ')
    into abw
  from pg_temp.vor_0164_funktion v join pg_proc p on p.oid = v.oid
  where v.merkmale is distinct from concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                     p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                     p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                     pg_get_function_arguments(p.oid), pg_get_function_result(p.oid));
  if abw is not null then
    raise exception E'0164 abgebrochen: Merkmale von can_treat_player geaendert. Nichts wurde geaendert.\n  %', abw;
  end if;
  if (select count(*) from pg_temp.vor_0164_funktion) <> 1 then
    raise exception '0164 abgebrochen: can_treat_player nicht genau einmal geprueft. Nichts wurde geaendert.';
  end if;

  -- 2. Rumpf wie im Repo; definer, stable, search_path, EXECUTE nur
  -- authenticated und service_role.
  if (select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) from pg_proc
      where oid = to_regprocedure('public.can_treat_player(uuid)')) is distinct from 'd8f8e1fefd9702f64dd6d460f3e89270' then
    raise exception '0164 abgebrochen: Der Rumpf von can_treat_player weicht vom Repo ab. Nichts wurde geaendert.';
  end if;
  if not (select p.prosecdef and p.provolatile = 's' and p.proconfig::text = '{search_path=public}'
                 and has_function_privilege('authenticated', p.oid, 'EXECUTE')
                 and has_function_privilege('service_role', p.oid, 'EXECUTE')
                 and not has_function_privilege('anon', p.oid, 'EXECUTE')
                 and not exists (select 1 from aclexplode(p.proacl) a where a.grantee = 0)
          from pg_proc p where p.oid = to_regprocedure('public.can_treat_player(uuid)')) then
    raise exception '0164 abgebrochen: can_treat_player hat nicht definer, stable, search_path=public und EXECUTE nur fuer authenticated/service_role. Nichts wurde geaendert.';
  end if;

  -- 3. Regeln: genau die vierzehn fragen die Funktion; genau die fuenfzehn
  -- Regeln ausser SELECT stehen auf den dreizehn Tabellen; jede Regel in public
  -- Zeichen fuer Zeichen wie vorher (0164 aendert keine).
  ist := array(select tablename || '.' || policyname from pg_policies
               where schemaname = 'public' and position('can_treat_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0);
  if not (ist @> soll_regeln and soll_regeln @> ist) then
    raise exception '0164 abgebrochen: Nicht genau die vierzehn Regeln fragen can_treat_player. Nichts wurde geaendert.';
  end if;
  ist := array(select tablename::text || '.' || policyname::text || ' (' || cmd || ')' from pg_policies
               where schemaname = 'public' and cmd <> 'SELECT' and tablename::text = any (akte));
  if not (ist @> soll_schreib and soll_schreib @> ist) then
    raise exception '0164 abgebrochen: Nicht genau die fuenfzehn Schreibregeln auf den Akte-Tabellen. Unerwartet: %; fehlt: %. Nichts wurde geaendert.',
      coalesce((select string_agg(x, ', ' order by x) from unnest(ist) x where x <> all(soll_schreib)), '-'),
      coalesce((select string_agg(x, ', ' order by x) from unnest(soll_schreib) x where x <> all(ist)), '-');
  end if;
  select string_agg(format('%s.%s (%s)', x.tabelle, x.regel, x.seite), ', ') into abw
  from (
    (select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'erwartet, fehlt' as seite
       from pg_temp.vor_0164_regeln
     except
     select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'erwartet, fehlt'
       from pg_policies where schemaname = 'public')
    union all
    (select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'unerwartet da'
       from pg_policies where schemaname = 'public'
     except
     select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'unerwartet da'
       from pg_temp.vor_0164_regeln)
  ) x;
  if abw is not null then
    raise exception '0164 abgebrochen: Regeln geaendert: %. Nichts wurde geaendert.', abw;
  end if;

  -- 4. Kein Schreibweg an den Regeln vorbei: kein nicht interner Ausloeser auf
  -- den dreizehn Tabellen, keine Funktion in public, die in eine davon schreibt.
  -- Was diese Suche uebersieht (truncate, merge, dynamisches SQL, Namen in
  -- Anfuehrungszeichen, andere Schemata, das TRUNCATE-Recht): Kopf, WAS DIE
  -- SELBSTPRUEFUNG NICHT SIEHT.
  select string_agg(tgrelid::regclass::text || '.' || tgname, ', ') into abw from pg_trigger
  where not tgisinternal and tgrelid in (select c.oid from pg_class c
                                          where c.relnamespace = 'public'::regnamespace and c.relname = any (akte));
  if abw is not null then
    raise exception '0164 abgebrochen: Ausloeser auf den Akte-Tabellen, die keine Migration kennt: %. Nichts wurde geaendert, Ausgabe an Claude.', abw;
  end if;
  select string_agg(p.oid::regprocedure::text, ', ') into abw from pg_proc p
  where p.pronamespace = 'public'::regnamespace
    and p.prosrc ~* ('(insert\s+into|update|delete\s+from)\s+(public\.)?(' || array_to_string(akte, '|') || ')\M');
  if abw is not null then
    raise exception '0164 abgebrochen: Funktionen schreiben in Akte-Tabellen: %. Ob sie ein Weg an den Regeln vorbei sind, klaert HG vorher. Nichts wurde geaendert, Ausgabe an Claude.', abw;
  end if;

  raise notice '0164: Akte schreiben nur Physio, Athletiktrainer und Admin (can_treat_player), Notizen legt weiter an, wer can_coach_player besteht; 14 Regeln fragen can_treat_player, 15 Schreibregeln auf den Akte-Tabellen wie erwartet, alle Regeln unveraendert; Selbstpruefung ohne Abweichung.';
end
$selbst$;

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
\echo '=== Schritt 1 N1'
set local search_path to default;
select 'S1-N1|' || q.migration || '|' || q.da from (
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
\echo '=== 0164_rueckweg.sql'
-- Rueckweg zu 0164: can_treat_player wieder wie in 0078 (nur coaches_team der
-- Mannschaft des Athleten, ohne Rolle). Rumpf woertlich aus 0078; der
-- Kommentar am Objekt wieder leer wie vor 0164.
--
-- ER OEFFNET DIE LUECKE WIEDER (ath-72i): Jedes Konto mit staff_teams-Zeile
-- einer Mannschaft kann danach ueber die Schnittstelle die Akte ihrer Athleten
-- wieder anlegen, aendern und loeschen, auch ein Trainer oder ein Athlet mit
-- uebriggebliebener Zuordnung (die App bietet es ihnen nicht an). Ein solches
-- Konto liest seine eigenen Akte-Eintraege in neun Tabellen wieder (Kopf 0164,
-- LESEN). Keine Daten gehen verloren.
--
-- SETZT VORAUS: den Stand nach 0164 (oder schon den davor: zweiter Lauf) und
-- die Ausfuehrrechte wie nach 0155. Sonst bricht die Datei ohne Aenderung ab.
-- Darum VOR dem Rueckweg 0155: Nach ihm haben PUBLIC und anon das
-- Ausfuehrrecht wieder, und dieser Rueckweg bricht ab („Erst diesen Rueckweg,
-- dann Rueckweg 0155“).
-- Code: keiner noetig. Die Rechte der Funktion bleiben, wie sie sind
-- (CREATE OR REPLACE behaelt die Rechteliste; die Selbstpruefung prueft es).
-- Darf zweimal laufen. 0164 ist danach erneut einspielbar; 0155 muss danach
-- nicht noch einmal laufen (gibt anon und PUBLIC nichts).
-- (begin entfernt)
set local lock_timeout = '5s';

do $pruef$
declare
  treat_0078 constant text := '858326d4e8d3c41c45551a8d5ee2b64f';
  treat_0164 constant text := 'd8f8e1fefd9702f64dd6d460f3e89270';
  roh text;
  fehlt text;
begin
  if to_regprocedure('public.can_treat_player(uuid)') is null then
    raise exception '0164-Rueckweg abgebrochen: can_treat_player fehlt. Nichts wurde geaendert, Ausgabe an Claude.';
  end if;
  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into roh
  from pg_proc where oid = to_regprocedure('public.can_treat_player(uuid)');
  if roh = treat_0164 then
    raise notice '0164-Rueckweg: can_treat_player vorher wie 0164';
  elsif roh = treat_0078 then
    raise notice '0164-Rueckweg: can_treat_player vorher schon wie 0078 (zweiter Lauf)';
  else
    raise exception '0164-Rueckweg abgebrochen: Der Rumpf von can_treat_player (md5 %) ist weder der aus 0164 noch der aus 0078. Nichts wurde geaendert, Ausgabe an Claude.', roh;
  end if;

  select string_agg(w, ', ') into fehlt from (
    select 'authenticated ohne ausdrueckliches EXECUTE' as w
    where not exists (select 1 from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                      where p.oid = to_regprocedure('public.can_treat_player(uuid)')
                        and a.grantee = 'authenticated'::regrole and a.privilege_type = 'EXECUTE')
    union all
    select 'PUBLIC oder anon hat EXECUTE'
    where exists (select 1 from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                  where p.oid = to_regprocedure('public.can_treat_player(uuid)')
                    and a.grantee in (0, 'anon'::regrole) and a.privilege_type = 'EXECUTE')
  ) x;
  if fehlt is not null then
    raise exception '0164-Rueckweg abgebrochen: Die Ausfuehrrechte auf can_treat_player sind nicht wie nach 0155 (%). Lief der Rueckweg 0155 schon? Erst diesen Rueckweg, dann Rueckweg 0155. Nichts wurde geaendert, Ausgabe an Claude.', fehlt;
  end if;

  drop table if exists pg_temp.vor_0164_rueckweg_funktion;
  create temp table vor_0164_rueckweg_funktion on commit drop as
  select p.oid, concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                   p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                   p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                   pg_get_function_arguments(p.oid), pg_get_function_result(p.oid)) as merkmale
  from pg_proc p where p.oid = to_regprocedure('public.can_treat_player(uuid)');

  drop table if exists pg_temp.vor_0164_rueckweg_regeln;
  create temp table vor_0164_rueckweg_regeln on commit drop as
  select tablename::text as tabelle, policyname::text as regel, permissive, roles::text as rollen, cmd,
         coalesce(qual, '') as qual, coalesce(with_check, '') as with_check
  from pg_policies where schemaname = 'public';
end
$pruef$;

-- can_treat_player wie in 0078 (Rumpf woertlich)
create or replace function public.can_treat_player(p uuid)
returns boolean language sql security definer set search_path = public stable as $$
  select exists (
    select 1 from public.profiles pl
    where pl.id = p and public.coaches_team(pl.team_id)
  );
$$;

comment on function public.can_treat_player(uuid) is null;

do $selbst$
declare
  abw text;
begin
  select string_agg(p.oid::regprocedure::text, ', ') into abw
  from pg_temp.vor_0164_rueckweg_funktion v join pg_proc p on p.oid = v.oid
  where v.merkmale is distinct from concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                     p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                     p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                     pg_get_function_arguments(p.oid), pg_get_function_result(p.oid));
  if abw is not null then
    raise exception '0164-Rueckweg abgebrochen: Merkmale geaendert: %. Nichts wurde geaendert.', abw;
  end if;
  if (select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) from pg_proc
      where oid = to_regprocedure('public.can_treat_player(uuid)')) is distinct from '858326d4e8d3c41c45551a8d5ee2b64f' then
    raise exception '0164-Rueckweg abgebrochen: Der Rumpf weicht von 0078 ab. Nichts wurde geaendert.';
  end if;
  select string_agg(format('%s.%s (%s)', x.tabelle, x.regel, x.seite), ', ') into abw
  from (
    (select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'erwartet, fehlt' as seite
       from pg_temp.vor_0164_rueckweg_regeln
     except
     select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'erwartet, fehlt'
       from pg_policies where schemaname = 'public')
    union all
    (select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'unerwartet da'
       from pg_policies where schemaname = 'public'
     except
     select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'unerwartet da'
       from pg_temp.vor_0164_rueckweg_regeln)
  ) x;
  if abw is not null then
    raise exception '0164-Rueckweg abgebrochen: Regeln geaendert: %. Nichts wurde geaendert.', abw;
  end if;
  raise notice '0164-Rueckweg: can_treat_player wieder wie 0078 (jedes Konto mit staff_teams-Zeile schreibt die Akte wieder); Selbstpruefung ohne Abweichung.';
end
$selbst$;

-- (commit entfernt)

\echo '=== Schritt 1 R164'
set local search_path to default;
select 'S1-R164|' || q.migration || '|' || q.da from (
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
\echo '=== ABBRUCH-PROBE 0166_akte_nur_was_die_app_anbietet.sql'
savepoint abbruch_4;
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
rollback to savepoint abbruch_4;
\set ON_ERROR_STOP 1
select 'ABBRUCH-PROBE zurueck am Sicherungspunkt 4';
\echo '=== ABBRUCH-PROBE 0164_akte_nur_behandelnde.sql'
savepoint abbruch_5;
\set ON_ERROR_STOP 0
-- ============================================================
-- 0164: Die Akte schreibt in der Datenbank nur, wer es in der App darf
--       (ath-yjo.2, Befund ath-72i)
-- ============================================================
-- WAS FALSCH WAR. `can_treat_player` (0078) fragte nur
-- `coaches_team(pl.team_id)` der Mannschaft des Athleten: Admin, oder JEDER mit
-- einer staff_teams-Zeile dieser Mannschaft, ohne Rolle. Der Kommentar darueber
-- versprach „Physio/AT der Mannschaft (staff_teams), nicht Trainer“; die
-- Funktion tat es nicht. Ein Trainer mit staff_teams-Zeile (oder ein Athlet mit
-- uebriggebliebener Zuordnung) konnte damit ueber die Schnittstelle die Akte
-- der Mannschaft anlegen, aendern und loeschen. Die App bietet ihm nur das
-- Anlegen einer Akte-Notiz an (injury_notes_insert, can_coach_player, bleibt).
--
-- DIE REGEL – woertlich aus der App (`src/app/akte/actions.ts:15–18`):
--
--   // Rollen, die die Akte bearbeiten dürfen (Trainer: nur Notizen).
--   function canTreatRole(p: Profile): boolean {
--     return p.role === "physio" || p.role === "athletic_trainer" || p.role === "admin";
--   }
--
-- Dazu die Zuordnung, die can_treat_player schon verlangte (coaches_team der
-- Mannschaft des Athleten), Zeichen fuer Zeichen. Uebersetzt:
--
--   Rolle physio, athletic_trainer oder admin  UND  der alte Rumpf
--
-- Eine POSITIVLISTE wie can_plan_team (0158) und can_enter_player (0161): Eine
-- kuenftige Rolle bekommt das Recht nicht von selbst. `user_role` hat heute
-- genau fuenf Werte (admin, player, trainer, athletic_trainer, physio). Die Form
-- `exists (…) and exists (…)` kann nie null werden.
--
-- WER WEITER SCHREIBT (nichts aendert sich fuer sie): Physio und
-- Athletiktrainer mit staff_teams-Zeile der Mannschaft des Athleten; Admin
-- (coaches_team ueber is_strict_admin, ohne Zuordnung); der Athlet auf
-- pain_reports und rehab_plan_checks ueber den eigenen Zweig
-- `player_id = auth.uid()` der Regel (nicht ueber can_treat_player); der
-- Trainer beim Anlegen einer Akte-Notiz (injury_notes_insert, can_coach_player).
-- Ein Athletiktrainer nur mit profiles.team_id durfte schon vorher nicht
-- (coaches_team kennt nur staff_teams) und darf es danach ebenso wenig.
--
-- WER NICHT MEHR SCHREIBT: jedes Konto mit staff_teams-Zeile, dessen Rolle
-- nicht in der Liste steht (Trainer, Athlet).
--
-- WER DIE FUNKTION FRAGT (lokal in pg_policies, Stand 0161; die Vor- und die
-- Selbstpruefung halten es fest): vierzehn Regeln auf dreizehn Tabellen. Elf
-- `for all`: anamnesis_records_write, injuries_write, injury_history_write,
-- injury_phases_write, injury_todos_write, physio_recos_write,
-- physio_sessions_write, rehab_goals_write, rehab_plan_checks_write,
-- rehab_plan_items_write, rehab_test_results_write; dazu injury_notes_update,
-- pain_reports_insert, pain_reports_update. Keine Funktion ruft sie. 0164
-- aendert keine dieser Regeln, nur die Funktion.
--
-- LESEN. `for all`-Regeln gelten auch beim Lesen. Jeder Zweig von
-- can_treat_player steht in can_view_player (0015), also bleibt jede Lesemenge
-- gleich, AUSSER beim eigenen Datensatz eines Kontos mit staff_teams-Zeile auf
-- der eigenen Mannschaft und einer Rolle ausserhalb der Liste (Athlet, oder
-- Trainer als Subjekt einer Akte). Es liest von der eigenen Akte NEUN Tabellen
-- nicht mehr: injuries, physio_sessions, injury_phases, anamnesis_records,
-- injury_history, rehab_test_results, injury_todos, rehab_goals und
-- rehab_plan_items (deren Unterabfrage auf injuries laeuft unter RLS). Es
-- BEHAELT pain_reports, rehab_plan_checks und physio_recommendations (eigener
-- Zweig der Leseregel). Gewollt (0078: der Athlet sieht die Akte nicht
-- direkt); die App liest die Reha-Sicht des Athleten ueber den Dienstzugang.
-- Lokal belegt mit einem Lesevergleich vor und nach 0164 (Bericht storage
-- ath-yjo.2).
--
-- NICHT TEIL, offen fuer HG: Drei der vierzehn Regeln sind auch fuer Physio und
-- Athletiktrainer weiter als die App (pain_reports, rehab_plan_checks,
-- injury_notes_update; ath-a3f), und Befehle, die die App nie anbietet, etwa
-- eine Verletzung loeschen (ath-d1v). 0164 stellt nur die Rolle richtig.
--
-- WAS 0164 TUT, eine Transaktion:
--   - can_treat_player neu, gleiche Signatur und Eigenschaften (stable,
--     security definer, search_path=public); der alte Rumpf steht Zeichen fuer
--     Zeichen als zweiter Teil darin;
--   - Rechte ausdruecklich: EXECUTE fuer authenticated und service_role,
--     nichts fuer PUBLIC und anon (die Rechteliste bleibt dabei, wie 0155 sie
--     hinterliess; die Selbstpruefung vergleicht sie);
--   - Kommentar am Objekt.
--
-- LAUFZEIT. can_treat_player liest jetzt zusaetzlich profiles fuer die Rolle,
-- je gepruefter Zeile (security definer wird nicht eingebettet), beim Schreiben
-- und, ueber die `for all`-Regeln, beim Lesen der Akte. Lokal gemessen
-- (Bericht storage ath-yjo.2): Physio liest alle Behandlungen und Verletzungen
-- seiner Mannschaften (112 und 11 Zeilen der Demodaten) und die Akte eines
-- Athleten (1 Verletzung, 14 Behandlungen), vier Abfragen, alte und neue
-- Funktion abwechselnd, je 30 Laeufe: Median der Ausfuehrungszeit
-- 7,1 -> 8,2 ms. Ueber die echte Datenbank sagt das nichts.
--
-- ============================================================
-- REIHENFOLGE: nach 0078, 0080 und 0155 (Schritt 4 des Fahrplans), unabhaengig
-- von 0161 und vom Code (kein Weg der App, den ein Trainer erreicht, schreibt
-- die Akte ausser der Notiz; die Akte-Seiten verlangen requirePhysio bzw.
-- requireManager mit canTreatRole).
-- 0164 prueft vorher den Stand und bricht sonst ohne Aenderung ab:
--   - can_treat_player mit dem Rumpf aus 0078 oder schon aus 0164;
--   - EXECUTE ausdruecklich fuer authenticated, keines fuer PUBLIC oder anon
--     (sonst fehlt 0155);
--   - genau die vierzehn Regeln oben nennen die Funktion;
--   - auf den dreizehn Tabellen stehen genau fuenfzehn Regeln ausser SELECT:
--     die vierzehn und injury_notes_insert (can_coach_player, die Notiz des
--     Trainers). Eine weitere Schreibregel, die etwas anderes fragt (etwa eine
--     ausserhalb des Repos angelegte `for all using (can_coach_player(…))`),
--     machte den Satz „Akte schreiben nur Physio, Athletiktrainer und Admin“
--     falsch; 0164 bricht dann mit ihrem Namen ab (Abfrage 4 unten).
-- NACH JEDEM ERNEUTEN LAUF EINES TEILS VON 0078 NOCH EINMAL: 0078 ersetzt die
-- Funktion ohne Nachfrage durch die Fassung ohne Rolle. Die ganze Datei 0078
-- laesst sich nicht noch einmal einspielen (`create policy` ohne Schutz bricht
-- ab); gemeint ist also ein Teil davon.
-- 0164 gibt anon und PUBLIC nichts; 0155 muss danach nicht noch einmal laufen.
-- Laeuft der RUECKWEG 0155 nach 0164, haben PUBLIC und anon das Ausfuehrrecht
-- auf can_treat_player wieder (aus rechte_sicherung.vor_0155). Harmlos (die
-- Funktion gibt fuer anon falsch zurueck), widerspricht aber dem Satz oben.
-- Rueckweg: supabase/rueckweg/0164_rueckweg.sql – er OEFFNET die Luecke wieder.
-- Er prueft den Rechtestand nach 0155 und laeuft darum VOR dem Rueckweg 0155.
--
-- ============================================================
-- ABFRAGEN VOR DEM EINSPIELEN (aendern nichts, ohne Platzhalter; im SQL-Editor
-- laeuft alles als postgres und sieht alle Zeilen):
--
-- 1) Wer steht in staff_teams, und wer schreibt ab 0164 die Akte nicht mehr:
--
--   select p.role::text as rolle,
--          count(distinct st.profile_id) as konten,
--          count(*) as zuordnungen,
--          case when p.role::text in ('physio', 'athletic_trainer', 'admin') then 'schreibt die Akte weiter'
--               else 'schreibt die Akte nicht mehr' end as ab_0164
--   from public.staff_teams st
--   join public.profiles p on p.id = st.profile_id
--   group by p.role
--   order by 1;
--
-- Erwartet: athletic_trainer und physio „schreibt die Akte weiter“. Eine Zeile
-- trainer oder player „schreibt die Akte nicht mehr“: genau die Konten, die
-- 0164 betrifft; bitte melden, bevor 0164 laeuft. Eine Zeile player heisst
-- ausserdem: Dieses Konto LIEST ueber can_view_player -> coaches_team die Akte
-- und das Befinden der Mannschaft seiner Zuordnung, ohne Rolle, und legt weiter
-- Akte-Notizen zu Mitspielern an (injury_notes_insert ueber can_coach_player ->
-- coaches_team). 0164 schliesst beides nicht (ath-n0a).
--
-- 2) Eintraege der Akte, deren Autor heute weder Physio noch Athletiktrainer
--    noch Admin ist:
--
--   select x.tabelle, coalesce(a.role::text, '(kein Autor)') as autor_rolle, count(*) as eintraege
--   from (
--     select 'injuries' as tabelle, created_by as autor from public.injuries
--     union all select 'physio_sessions', created_by from public.physio_sessions
--     union all select 'injury_phases', created_by from public.injury_phases
--     union all select 'injury_history', created_by from public.injury_history
--     union all select 'rehab_test_results', created_by from public.rehab_test_results
--     union all select 'rehab_plan_items', created_by from public.rehab_plan_items
--     union all select 'physio_recommendations', created_by from public.physio_recommendations
--     union all select 'injury_todos', created_by from public.injury_todos
--     union all select 'rehab_goals', created_by from public.rehab_goals
--     union all select 'injury_notes', author_id from public.injury_notes
--     union all select 'anamnesis_records', filled_by from public.anamnesis_records
--   ) x
--   left join public.profiles a on a.id = x.autor
--   where a.role is null or a.role::text not in ('physio', 'athletic_trainer', 'admin')
--   group by 1, 2
--   order by 1, 2;
--
-- Erwartet: Zeilen injury_notes|trainer (die Notiz des Trainers, bleibt
-- erlaubt). Jede andere Zeile mit trainer oder player bitte melden. Das ist
-- eine UNTERGRENZE fuer Schreiben ueber die App, kein Beleg dafuer, dass sonst
-- niemand schrieb: created_by setzt der Aufrufer selbst (kein Vorgabewert, die
-- Regel prueft ihn nicht), ueber die Schnittstelle also beliebig oder leer;
-- filled_by nennt nur den letzten Schreiber; injury_notes_update kann
-- author_id umschreiben; Aendern und Loeschen hinterlassen keine Spur.
-- pain_reports und rehab_plan_checks haben keine Autorenspalte (player_id ist
-- das Subjekt).
--
-- 3) Akte-Eintraege, deren Subjekt kein Athlet ist oder eine staff_teams-Zeile
--    hat (nur sie lesen ab 0164 weniger, siehe LESEN):
--
--   select x.tabelle, s.role::text as rolle_subjekt,
--          exists (select 1 from public.staff_teams st where st.profile_id = s.id and st.team_id = s.team_id) as zuordnung_eigene_mannschaft,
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
--      or exists (select 1 from public.staff_teams st where st.profile_id = s.id)
--   group by 1, 2, 3
--   order by 1, 2, 3;
--
-- Erwartet: keine Zeile. Eine Zeile mit zuordnung_eigene_mannschaft = true
-- und rolle_subjekt player oder trainer: dieses Konto liest seine eigenen
-- Eintraege in den neun Tabellen (LESEN) ab 0164 nicht mehr; bitte melden.
--
-- 4) Alle Regeln ausser SELECT auf den dreizehn Tabellen:
--
--   select tablename, policyname, cmd from pg_policies
--   where schemaname = 'public' and cmd <> 'SELECT'
--     and tablename in ('anamnesis_records','injuries','injury_history','injury_notes','injury_phases','injury_todos','pain_reports','physio_recommendations','physio_sessions','rehab_goals','rehab_plan_checks','rehab_plan_items','rehab_test_results')
--   order by 1, 2;
--
-- Erwartet: 15 Zeilen, die vierzehn oben (elf …_write mit ALL,
-- injury_notes_update UPDATE, pain_reports_insert INSERT, pain_reports_update
-- UPDATE) und injury_notes_insert INSERT. Jede andere Zeile: 0164 bricht ab;
-- bitte melden, nichts aendern.
--
-- WAS DIE SELBSTPRUEFUNG NICHT SIEHT (Punkt 4, „kein Schreibweg an den Regeln
-- vorbei“). Sie sucht nicht interne Ausloeser auf den dreizehn Tabellen und
-- Funktionen in public, deren Text `insert into`, `update` oder `delete from`
-- vor einem der dreizehn Namen hat. Sie uebersieht: `truncate` und
-- `merge into`; dynamisches SQL (`execute format(…)`); Tabellennamen in
-- Anfuehrungszeichen; Funktionen ausserhalb von public. Und TRUNCATE selbst:
-- authenticated hat das Tabellenrecht lokal auf allen dreizehn Akte-Tabellen
-- (has_table_privilege, 28.12.2026), und TRUNCATE kennt keine Zeilenregel. Ueber die
-- Schnittstelle ist es nicht erreichbar, das ist eine Annahme, ungeprueft.
-- Das Recht nimmt 0164 nicht weg; es gehoert zum Befund ath-88g.
-- Der Vergleich der fuenfzehn Schreibregeln (Vorpruefung, Selbstpruefung 3)
-- sieht Name und Befehl, nicht die Bedingung: Eine Regel gleichen Namens, die
-- ausserhalb des Repos eine andere Bedingung bekam, kommt durch (ath-30u).
-- ============================================================

-- (begin entfernt)
set local lock_timeout = '5s';

-- ---------- Vorher: Stand pruefen, sonst Abbruch ohne Aenderung ----------
do $pruef$
declare
  -- md5 des Rumpfs mit zusammengefassten Leerzeichen (wie 0156/0158/0161):
  treat_0078 constant text := '858326d4e8d3c41c45551a8d5ee2b64f';   -- wie 0078
  treat_0164 constant text := 'd8f8e1fefd9702f64dd6d460f3e89270';   -- wie 0164
  coach_team_0015 constant text := '08f3e8b369b84bdd71ce7f2cfc9b7fb2'; -- coaches_team wie 0015
  soll_regeln constant text[] := array[
    'anamnesis_records.anamnesis_records_write', 'injuries.injuries_write', 'injury_history.injury_history_write',
    'injury_notes.injury_notes_update', 'injury_phases.injury_phases_write', 'injury_todos.injury_todos_write',
    'pain_reports.pain_reports_insert', 'pain_reports.pain_reports_update', 'physio_recommendations.physio_recos_write',
    'physio_sessions.physio_sessions_write', 'rehab_goals.rehab_goals_write', 'rehab_plan_checks.rehab_plan_checks_write',
    'rehab_plan_items.rehab_plan_items_write', 'rehab_test_results.rehab_test_results_write'
  ];
  -- Alle Regeln ausser SELECT auf den dreizehn Tabellen: die vierzehn und
  -- injury_notes_insert, je mit Befehl (Kopf, Abfrage 4).
  soll_schreib constant text[] := array[
    'anamnesis_records.anamnesis_records_write (ALL)', 'injuries.injuries_write (ALL)',
    'injury_history.injury_history_write (ALL)', 'injury_notes.injury_notes_insert (INSERT)',
    'injury_notes.injury_notes_update (UPDATE)', 'injury_phases.injury_phases_write (ALL)',
    'injury_todos.injury_todos_write (ALL)', 'pain_reports.pain_reports_insert (INSERT)',
    'pain_reports.pain_reports_update (UPDATE)', 'physio_recommendations.physio_recos_write (ALL)',
    'physio_sessions.physio_sessions_write (ALL)', 'rehab_goals.rehab_goals_write (ALL)',
    'rehab_plan_checks.rehab_plan_checks_write (ALL)', 'rehab_plan_items.rehab_plan_items_write (ALL)',
    'rehab_test_results.rehab_test_results_write (ALL)'
  ];
  akte constant text[] := array['anamnesis_records', 'injuries', 'injury_history', 'injury_notes', 'injury_phases',
    'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals', 'rehab_plan_checks',
    'rehab_plan_items', 'rehab_test_results'];
  ist text[];
  roh text;
  fehlt text;
begin
  if to_regprocedure('public.can_treat_player(uuid)') is null
     or to_regprocedure('public.coaches_team(uuid)') is null then
    raise exception '0164 abgebrochen: can_treat_player oder coaches_team fehlt (0078 bzw. 0015). Nichts wurde geaendert, Ausgabe an Claude.';
  end if;

  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into roh
  from pg_proc where oid = to_regprocedure('public.can_treat_player(uuid)');
  if roh = treat_0078 then
    raise notice '0164: can_treat_player vorher wie 0078';
  elsif roh = treat_0164 then
    raise notice '0164: can_treat_player vorher schon wie 0164 (zweiter Lauf)';
  else
    raise exception '0164 abgebrochen: Der Rumpf von can_treat_player (md5 %) ist weder der aus 0078 noch der aus 0164 (ausserhalb des Repos geaendert?). Nichts wurde geaendert, Ausgabe an Claude.', roh;
  end if;

  -- Ausfuehrrechte wie nach 0155: ausdruecklich fuer authenticated, keines fuer
  -- PUBLIC oder anon. Sonst gaebe das grant unten etwas Neues, und die
  -- Selbstpruefung (Rechteliste vorher gleich nachher) braeche ab.
  select string_agg(w, ', ') into fehlt from (
    select 'authenticated ohne ausdrueckliches EXECUTE' as w
    where not exists (select 1 from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                      where p.oid = to_regprocedure('public.can_treat_player(uuid)')
                        and a.grantee = 'authenticated'::regrole and a.privilege_type = 'EXECUTE')
    union all
    select 'PUBLIC oder anon hat EXECUTE'
    where exists (select 1 from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                  where p.oid = to_regprocedure('public.can_treat_player(uuid)')
                    and a.grantee in (0, 'anon'::regrole) and a.privilege_type = 'EXECUTE')
  ) x;
  if fehlt is not null then
    raise exception '0164 abgebrochen: Die Ausfuehrrechte auf can_treat_player sind nicht wie nach 0155 (%). Erst 0155, dann 0164. Nichts wurde geaendert, Ausgabe an Claude.', fehlt;
  end if;

  -- Genau die vierzehn Regeln fragen die Funktion.
  ist := array(select tablename || '.' || policyname from pg_policies
               where schemaname = 'public' and position('can_treat_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0);
  if not (ist @> soll_regeln and soll_regeln @> ist) then
    raise exception '0164 abgebrochen: Andere Regeln als die vierzehn erwarteten fragen can_treat_player. Unerwartet: %; fehlt: %. Nichts wurde geaendert, Ausgabe an Claude.',
      coalesce((select string_agg(x, ', ') from unnest(ist) x where x <> all(soll_regeln)), '-'),
      coalesce((select string_agg(x, ', ') from unnest(soll_regeln) x where x <> all(ist)), '-');
  end if;

  -- Genau die fuenfzehn Regeln ausser SELECT auf den dreizehn Tabellen. Eine
  -- fremde Schreibregel, die etwas anderes fragt, kaeme an der Pruefung oben
  -- vorbei, und der Satz „Akte schreiben nur Physio, Athletiktrainer und Admin“
  -- waere falsch (critical Runde 1, F3).
  ist := array(select tablename::text || '.' || policyname::text || ' (' || cmd || ')' from pg_policies
               where schemaname = 'public' and cmd <> 'SELECT' and tablename::text = any (akte));
  if not (ist @> soll_schreib and soll_schreib @> ist) then
    raise exception '0164 abgebrochen: Auf den Akte-Tabellen stehen andere Schreibregeln als die fuenfzehn erwarteten. Unerwartet: %; fehlt: %. Nichts wurde geaendert, Ausgabe an Claude.',
      coalesce((select string_agg(x, ', ' order by x) from unnest(ist) x where x <> all(soll_schreib)), '-'),
      coalesce((select string_agg(x, ', ' order by x) from unnest(soll_schreib) x where x <> all(ist)), '-');
  end if;

  -- coaches_team bleibt; ein fremder Rumpf aendert nichts an der Rollenliste,
  -- wird aber gemeldet.
  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into roh
  from pg_proc where oid = to_regprocedure('public.coaches_team(uuid)');
  raise notice '0164: coaches_team %', case when roh = coach_team_0015 then 'wie 0015'
    else 'mit unbekanntem Rumpf ' || roh || ' (ausserhalb des Repos geaendert? bleibt stehen; bitte melden)' end;

  -- Stand fuer die Selbstpruefung: Merkmale der Funktion ohne Rumpf, alle Regeln in public.
  drop table if exists pg_temp.vor_0164_funktion;
  create temp table vor_0164_funktion on commit drop as
  select p.oid, concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                   p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                   p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                   pg_get_function_arguments(p.oid), pg_get_function_result(p.oid)) as merkmale
  from pg_proc p where p.oid = to_regprocedure('public.can_treat_player(uuid)');

  drop table if exists pg_temp.vor_0164_regeln;
  create temp table vor_0164_regeln on commit drop as
  select tablename::text as tabelle, policyname::text as regel, permissive, roles::text as rollen, cmd,
         coalesce(qual, '') as qual, coalesce(with_check, '') as with_check
  from pg_policies where schemaname = 'public';
end
$pruef$;

-- ---------- Die Regel: wer die Akte eines Athleten schreibt ----------
-- canTreatRole (src/app/akte/actions.ts) UND der Rumpf aus 0078. Nie null (Kopf).
create or replace function public.can_treat_player(p uuid)
returns boolean language sql security definer set search_path = public stable as $$
  select exists (
    select 1 from public.profiles me
    where me.id = auth.uid()
      and me.role::text in ('physio', 'athletic_trainer', 'admin')
  ) and exists (
    select 1 from public.profiles pl
    where pl.id = p and public.coaches_team(pl.team_id)
  );
$$;

revoke all on function public.can_treat_player(uuid) from public, anon;
grant execute on function public.can_treat_player(uuid) to authenticated, service_role;

comment on function public.can_treat_player(uuid) is
  'Behandelt den Athleten: Akte schreiben (14 Regeln auf 13 Tabellen, 0078/0080). '
  'Rolle physio, athletic_trainer oder admin (canTreatRole, src/app/akte/actions.ts) '
  'UND coaches_team der Mannschaft des Athleten. Nie null. Nie fuer Leseregeln: '
  'dafuer can_view_player bzw. lesbare_spieler (0164, ath-yjo.2).';

-- ---------- Selbstpruefung, sonst Abbruch ----------
do $selbst$
declare
  soll_regeln constant text[] := array[
    'anamnesis_records.anamnesis_records_write', 'injuries.injuries_write', 'injury_history.injury_history_write',
    'injury_notes.injury_notes_update', 'injury_phases.injury_phases_write', 'injury_todos.injury_todos_write',
    'pain_reports.pain_reports_insert', 'pain_reports.pain_reports_update', 'physio_recommendations.physio_recos_write',
    'physio_sessions.physio_sessions_write', 'rehab_goals.rehab_goals_write', 'rehab_plan_checks.rehab_plan_checks_write',
    'rehab_plan_items.rehab_plan_items_write', 'rehab_test_results.rehab_test_results_write'
  ];
  akte constant text[] := array['anamnesis_records', 'injuries', 'injury_history', 'injury_notes', 'injury_phases',
    'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals', 'rehab_plan_checks',
    'rehab_plan_items', 'rehab_test_results'];
  soll_schreib constant text[] := array[
    'anamnesis_records.anamnesis_records_write (ALL)', 'injuries.injuries_write (ALL)',
    'injury_history.injury_history_write (ALL)', 'injury_notes.injury_notes_insert (INSERT)',
    'injury_notes.injury_notes_update (UPDATE)', 'injury_phases.injury_phases_write (ALL)',
    'injury_todos.injury_todos_write (ALL)', 'pain_reports.pain_reports_insert (INSERT)',
    'pain_reports.pain_reports_update (UPDATE)', 'physio_recommendations.physio_recos_write (ALL)',
    'physio_sessions.physio_sessions_write (ALL)', 'rehab_goals.rehab_goals_write (ALL)',
    'rehab_plan_checks.rehab_plan_checks_write (ALL)', 'rehab_plan_items.rehab_plan_items_write (ALL)',
    'rehab_test_results.rehab_test_results_write (ALL)'
  ];
  abw text;
  ist text[];
begin
  -- 1. Merkmale der Funktion (Rechteliste eingeschlossen) wie vorher.
  select string_agg(E'vorher:  ' || v.merkmale || E'\n    nachher: ' ||
           concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                     p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                     p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                     pg_get_function_arguments(p.oid), pg_get_function_result(p.oid)), E'\n  ')
    into abw
  from pg_temp.vor_0164_funktion v join pg_proc p on p.oid = v.oid
  where v.merkmale is distinct from concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                     p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                     p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                     pg_get_function_arguments(p.oid), pg_get_function_result(p.oid));
  if abw is not null then
    raise exception E'0164 abgebrochen: Merkmale von can_treat_player geaendert. Nichts wurde geaendert.\n  %', abw;
  end if;
  if (select count(*) from pg_temp.vor_0164_funktion) <> 1 then
    raise exception '0164 abgebrochen: can_treat_player nicht genau einmal geprueft. Nichts wurde geaendert.';
  end if;

  -- 2. Rumpf wie im Repo; definer, stable, search_path, EXECUTE nur
  -- authenticated und service_role.
  if (select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) from pg_proc
      where oid = to_regprocedure('public.can_treat_player(uuid)')) is distinct from 'd8f8e1fefd9702f64dd6d460f3e89270' then
    raise exception '0164 abgebrochen: Der Rumpf von can_treat_player weicht vom Repo ab. Nichts wurde geaendert.';
  end if;
  if not (select p.prosecdef and p.provolatile = 's' and p.proconfig::text = '{search_path=public}'
                 and has_function_privilege('authenticated', p.oid, 'EXECUTE')
                 and has_function_privilege('service_role', p.oid, 'EXECUTE')
                 and not has_function_privilege('anon', p.oid, 'EXECUTE')
                 and not exists (select 1 from aclexplode(p.proacl) a where a.grantee = 0)
          from pg_proc p where p.oid = to_regprocedure('public.can_treat_player(uuid)')) then
    raise exception '0164 abgebrochen: can_treat_player hat nicht definer, stable, search_path=public und EXECUTE nur fuer authenticated/service_role. Nichts wurde geaendert.';
  end if;

  -- 3. Regeln: genau die vierzehn fragen die Funktion; genau die fuenfzehn
  -- Regeln ausser SELECT stehen auf den dreizehn Tabellen; jede Regel in public
  -- Zeichen fuer Zeichen wie vorher (0164 aendert keine).
  ist := array(select tablename || '.' || policyname from pg_policies
               where schemaname = 'public' and position('can_treat_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0);
  if not (ist @> soll_regeln and soll_regeln @> ist) then
    raise exception '0164 abgebrochen: Nicht genau die vierzehn Regeln fragen can_treat_player. Nichts wurde geaendert.';
  end if;
  ist := array(select tablename::text || '.' || policyname::text || ' (' || cmd || ')' from pg_policies
               where schemaname = 'public' and cmd <> 'SELECT' and tablename::text = any (akte));
  if not (ist @> soll_schreib and soll_schreib @> ist) then
    raise exception '0164 abgebrochen: Nicht genau die fuenfzehn Schreibregeln auf den Akte-Tabellen. Unerwartet: %; fehlt: %. Nichts wurde geaendert.',
      coalesce((select string_agg(x, ', ' order by x) from unnest(ist) x where x <> all(soll_schreib)), '-'),
      coalesce((select string_agg(x, ', ' order by x) from unnest(soll_schreib) x where x <> all(ist)), '-');
  end if;
  select string_agg(format('%s.%s (%s)', x.tabelle, x.regel, x.seite), ', ') into abw
  from (
    (select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'erwartet, fehlt' as seite
       from pg_temp.vor_0164_regeln
     except
     select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'erwartet, fehlt'
       from pg_policies where schemaname = 'public')
    union all
    (select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'unerwartet da'
       from pg_policies where schemaname = 'public'
     except
     select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'unerwartet da'
       from pg_temp.vor_0164_regeln)
  ) x;
  if abw is not null then
    raise exception '0164 abgebrochen: Regeln geaendert: %. Nichts wurde geaendert.', abw;
  end if;

  -- 4. Kein Schreibweg an den Regeln vorbei: kein nicht interner Ausloeser auf
  -- den dreizehn Tabellen, keine Funktion in public, die in eine davon schreibt.
  -- Was diese Suche uebersieht (truncate, merge, dynamisches SQL, Namen in
  -- Anfuehrungszeichen, andere Schemata, das TRUNCATE-Recht): Kopf, WAS DIE
  -- SELBSTPRUEFUNG NICHT SIEHT.
  select string_agg(tgrelid::regclass::text || '.' || tgname, ', ') into abw from pg_trigger
  where not tgisinternal and tgrelid in (select c.oid from pg_class c
                                          where c.relnamespace = 'public'::regnamespace and c.relname = any (akte));
  if abw is not null then
    raise exception '0164 abgebrochen: Ausloeser auf den Akte-Tabellen, die keine Migration kennt: %. Nichts wurde geaendert, Ausgabe an Claude.', abw;
  end if;
  select string_agg(p.oid::regprocedure::text, ', ') into abw from pg_proc p
  where p.pronamespace = 'public'::regnamespace
    and p.prosrc ~* ('(insert\s+into|update|delete\s+from)\s+(public\.)?(' || array_to_string(akte, '|') || ')\M');
  if abw is not null then
    raise exception '0164 abgebrochen: Funktionen schreiben in Akte-Tabellen: %. Ob sie ein Weg an den Regeln vorbei sind, klaert HG vorher. Nichts wurde geaendert, Ausgabe an Claude.', abw;
  end if;

  raise notice '0164: Akte schreiben nur Physio, Athletiktrainer und Admin (can_treat_player), Notizen legt weiter an, wer can_coach_player besteht; 14 Regeln fragen can_treat_player, 15 Schreibregeln auf den Akte-Tabellen wie erwartet, alle Regeln unveraendert; Selbstpruefung ohne Abweichung.';
end
$selbst$;

-- (commit entfernt)

select 'ABBRUCH-PROBE NICHT abgebrochen: 0164_akte_nur_behandelnde.sql lief durch';
rollback to savepoint abbruch_5;
\set ON_ERROR_STOP 1
select 'ABBRUCH-PROBE zurueck am Sicherungspunkt 5';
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

\echo '=== 0164_akte_nur_behandelnde.sql'
-- ============================================================
-- 0164: Die Akte schreibt in der Datenbank nur, wer es in der App darf
--       (ath-yjo.2, Befund ath-72i)
-- ============================================================
-- WAS FALSCH WAR. `can_treat_player` (0078) fragte nur
-- `coaches_team(pl.team_id)` der Mannschaft des Athleten: Admin, oder JEDER mit
-- einer staff_teams-Zeile dieser Mannschaft, ohne Rolle. Der Kommentar darueber
-- versprach „Physio/AT der Mannschaft (staff_teams), nicht Trainer“; die
-- Funktion tat es nicht. Ein Trainer mit staff_teams-Zeile (oder ein Athlet mit
-- uebriggebliebener Zuordnung) konnte damit ueber die Schnittstelle die Akte
-- der Mannschaft anlegen, aendern und loeschen. Die App bietet ihm nur das
-- Anlegen einer Akte-Notiz an (injury_notes_insert, can_coach_player, bleibt).
--
-- DIE REGEL – woertlich aus der App (`src/app/akte/actions.ts:15–18`):
--
--   // Rollen, die die Akte bearbeiten dürfen (Trainer: nur Notizen).
--   function canTreatRole(p: Profile): boolean {
--     return p.role === "physio" || p.role === "athletic_trainer" || p.role === "admin";
--   }
--
-- Dazu die Zuordnung, die can_treat_player schon verlangte (coaches_team der
-- Mannschaft des Athleten), Zeichen fuer Zeichen. Uebersetzt:
--
--   Rolle physio, athletic_trainer oder admin  UND  der alte Rumpf
--
-- Eine POSITIVLISTE wie can_plan_team (0158) und can_enter_player (0161): Eine
-- kuenftige Rolle bekommt das Recht nicht von selbst. `user_role` hat heute
-- genau fuenf Werte (admin, player, trainer, athletic_trainer, physio). Die Form
-- `exists (…) and exists (…)` kann nie null werden.
--
-- WER WEITER SCHREIBT (nichts aendert sich fuer sie): Physio und
-- Athletiktrainer mit staff_teams-Zeile der Mannschaft des Athleten; Admin
-- (coaches_team ueber is_strict_admin, ohne Zuordnung); der Athlet auf
-- pain_reports und rehab_plan_checks ueber den eigenen Zweig
-- `player_id = auth.uid()` der Regel (nicht ueber can_treat_player); der
-- Trainer beim Anlegen einer Akte-Notiz (injury_notes_insert, can_coach_player).
-- Ein Athletiktrainer nur mit profiles.team_id durfte schon vorher nicht
-- (coaches_team kennt nur staff_teams) und darf es danach ebenso wenig.
--
-- WER NICHT MEHR SCHREIBT: jedes Konto mit staff_teams-Zeile, dessen Rolle
-- nicht in der Liste steht (Trainer, Athlet).
--
-- WER DIE FUNKTION FRAGT (lokal in pg_policies, Stand 0161; die Vor- und die
-- Selbstpruefung halten es fest): vierzehn Regeln auf dreizehn Tabellen. Elf
-- `for all`: anamnesis_records_write, injuries_write, injury_history_write,
-- injury_phases_write, injury_todos_write, physio_recos_write,
-- physio_sessions_write, rehab_goals_write, rehab_plan_checks_write,
-- rehab_plan_items_write, rehab_test_results_write; dazu injury_notes_update,
-- pain_reports_insert, pain_reports_update. Keine Funktion ruft sie. 0164
-- aendert keine dieser Regeln, nur die Funktion.
--
-- LESEN. `for all`-Regeln gelten auch beim Lesen. Jeder Zweig von
-- can_treat_player steht in can_view_player (0015), also bleibt jede Lesemenge
-- gleich, AUSSER beim eigenen Datensatz eines Kontos mit staff_teams-Zeile auf
-- der eigenen Mannschaft und einer Rolle ausserhalb der Liste (Athlet, oder
-- Trainer als Subjekt einer Akte). Es liest von der eigenen Akte NEUN Tabellen
-- nicht mehr: injuries, physio_sessions, injury_phases, anamnesis_records,
-- injury_history, rehab_test_results, injury_todos, rehab_goals und
-- rehab_plan_items (deren Unterabfrage auf injuries laeuft unter RLS). Es
-- BEHAELT pain_reports, rehab_plan_checks und physio_recommendations (eigener
-- Zweig der Leseregel). Gewollt (0078: der Athlet sieht die Akte nicht
-- direkt); die App liest die Reha-Sicht des Athleten ueber den Dienstzugang.
-- Lokal belegt mit einem Lesevergleich vor und nach 0164 (Bericht storage
-- ath-yjo.2).
--
-- NICHT TEIL, offen fuer HG: Drei der vierzehn Regeln sind auch fuer Physio und
-- Athletiktrainer weiter als die App (pain_reports, rehab_plan_checks,
-- injury_notes_update; ath-a3f), und Befehle, die die App nie anbietet, etwa
-- eine Verletzung loeschen (ath-d1v). 0164 stellt nur die Rolle richtig.
--
-- WAS 0164 TUT, eine Transaktion:
--   - can_treat_player neu, gleiche Signatur und Eigenschaften (stable,
--     security definer, search_path=public); der alte Rumpf steht Zeichen fuer
--     Zeichen als zweiter Teil darin;
--   - Rechte ausdruecklich: EXECUTE fuer authenticated und service_role,
--     nichts fuer PUBLIC und anon (die Rechteliste bleibt dabei, wie 0155 sie
--     hinterliess; die Selbstpruefung vergleicht sie);
--   - Kommentar am Objekt.
--
-- LAUFZEIT. can_treat_player liest jetzt zusaetzlich profiles fuer die Rolle,
-- je gepruefter Zeile (security definer wird nicht eingebettet), beim Schreiben
-- und, ueber die `for all`-Regeln, beim Lesen der Akte. Lokal gemessen
-- (Bericht storage ath-yjo.2): Physio liest alle Behandlungen und Verletzungen
-- seiner Mannschaften (112 und 11 Zeilen der Demodaten) und die Akte eines
-- Athleten (1 Verletzung, 14 Behandlungen), vier Abfragen, alte und neue
-- Funktion abwechselnd, je 30 Laeufe: Median der Ausfuehrungszeit
-- 7,1 -> 8,2 ms. Ueber die echte Datenbank sagt das nichts.
--
-- ============================================================
-- REIHENFOLGE: nach 0078, 0080 und 0155 (Schritt 4 des Fahrplans), unabhaengig
-- von 0161 und vom Code (kein Weg der App, den ein Trainer erreicht, schreibt
-- die Akte ausser der Notiz; die Akte-Seiten verlangen requirePhysio bzw.
-- requireManager mit canTreatRole).
-- 0164 prueft vorher den Stand und bricht sonst ohne Aenderung ab:
--   - can_treat_player mit dem Rumpf aus 0078 oder schon aus 0164;
--   - EXECUTE ausdruecklich fuer authenticated, keines fuer PUBLIC oder anon
--     (sonst fehlt 0155);
--   - genau die vierzehn Regeln oben nennen die Funktion;
--   - auf den dreizehn Tabellen stehen genau fuenfzehn Regeln ausser SELECT:
--     die vierzehn und injury_notes_insert (can_coach_player, die Notiz des
--     Trainers). Eine weitere Schreibregel, die etwas anderes fragt (etwa eine
--     ausserhalb des Repos angelegte `for all using (can_coach_player(…))`),
--     machte den Satz „Akte schreiben nur Physio, Athletiktrainer und Admin“
--     falsch; 0164 bricht dann mit ihrem Namen ab (Abfrage 4 unten).
-- NACH JEDEM ERNEUTEN LAUF EINES TEILS VON 0078 NOCH EINMAL: 0078 ersetzt die
-- Funktion ohne Nachfrage durch die Fassung ohne Rolle. Die ganze Datei 0078
-- laesst sich nicht noch einmal einspielen (`create policy` ohne Schutz bricht
-- ab); gemeint ist also ein Teil davon.
-- 0164 gibt anon und PUBLIC nichts; 0155 muss danach nicht noch einmal laufen.
-- Laeuft der RUECKWEG 0155 nach 0164, haben PUBLIC und anon das Ausfuehrrecht
-- auf can_treat_player wieder (aus rechte_sicherung.vor_0155). Harmlos (die
-- Funktion gibt fuer anon falsch zurueck), widerspricht aber dem Satz oben.
-- Rueckweg: supabase/rueckweg/0164_rueckweg.sql – er OEFFNET die Luecke wieder.
-- Er prueft den Rechtestand nach 0155 und laeuft darum VOR dem Rueckweg 0155.
--
-- ============================================================
-- ABFRAGEN VOR DEM EINSPIELEN (aendern nichts, ohne Platzhalter; im SQL-Editor
-- laeuft alles als postgres und sieht alle Zeilen):
--
-- 1) Wer steht in staff_teams, und wer schreibt ab 0164 die Akte nicht mehr:
--
--   select p.role::text as rolle,
--          count(distinct st.profile_id) as konten,
--          count(*) as zuordnungen,
--          case when p.role::text in ('physio', 'athletic_trainer', 'admin') then 'schreibt die Akte weiter'
--               else 'schreibt die Akte nicht mehr' end as ab_0164
--   from public.staff_teams st
--   join public.profiles p on p.id = st.profile_id
--   group by p.role
--   order by 1;
--
-- Erwartet: athletic_trainer und physio „schreibt die Akte weiter“. Eine Zeile
-- trainer oder player „schreibt die Akte nicht mehr“: genau die Konten, die
-- 0164 betrifft; bitte melden, bevor 0164 laeuft. Eine Zeile player heisst
-- ausserdem: Dieses Konto LIEST ueber can_view_player -> coaches_team die Akte
-- und das Befinden der Mannschaft seiner Zuordnung, ohne Rolle, und legt weiter
-- Akte-Notizen zu Mitspielern an (injury_notes_insert ueber can_coach_player ->
-- coaches_team). 0164 schliesst beides nicht (ath-n0a).
--
-- 2) Eintraege der Akte, deren Autor heute weder Physio noch Athletiktrainer
--    noch Admin ist:
--
--   select x.tabelle, coalesce(a.role::text, '(kein Autor)') as autor_rolle, count(*) as eintraege
--   from (
--     select 'injuries' as tabelle, created_by as autor from public.injuries
--     union all select 'physio_sessions', created_by from public.physio_sessions
--     union all select 'injury_phases', created_by from public.injury_phases
--     union all select 'injury_history', created_by from public.injury_history
--     union all select 'rehab_test_results', created_by from public.rehab_test_results
--     union all select 'rehab_plan_items', created_by from public.rehab_plan_items
--     union all select 'physio_recommendations', created_by from public.physio_recommendations
--     union all select 'injury_todos', created_by from public.injury_todos
--     union all select 'rehab_goals', created_by from public.rehab_goals
--     union all select 'injury_notes', author_id from public.injury_notes
--     union all select 'anamnesis_records', filled_by from public.anamnesis_records
--   ) x
--   left join public.profiles a on a.id = x.autor
--   where a.role is null or a.role::text not in ('physio', 'athletic_trainer', 'admin')
--   group by 1, 2
--   order by 1, 2;
--
-- Erwartet: Zeilen injury_notes|trainer (die Notiz des Trainers, bleibt
-- erlaubt). Jede andere Zeile mit trainer oder player bitte melden. Das ist
-- eine UNTERGRENZE fuer Schreiben ueber die App, kein Beleg dafuer, dass sonst
-- niemand schrieb: created_by setzt der Aufrufer selbst (kein Vorgabewert, die
-- Regel prueft ihn nicht), ueber die Schnittstelle also beliebig oder leer;
-- filled_by nennt nur den letzten Schreiber; injury_notes_update kann
-- author_id umschreiben; Aendern und Loeschen hinterlassen keine Spur.
-- pain_reports und rehab_plan_checks haben keine Autorenspalte (player_id ist
-- das Subjekt).
--
-- 3) Akte-Eintraege, deren Subjekt kein Athlet ist oder eine staff_teams-Zeile
--    hat (nur sie lesen ab 0164 weniger, siehe LESEN):
--
--   select x.tabelle, s.role::text as rolle_subjekt,
--          exists (select 1 from public.staff_teams st where st.profile_id = s.id and st.team_id = s.team_id) as zuordnung_eigene_mannschaft,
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
--      or exists (select 1 from public.staff_teams st where st.profile_id = s.id)
--   group by 1, 2, 3
--   order by 1, 2, 3;
--
-- Erwartet: keine Zeile. Eine Zeile mit zuordnung_eigene_mannschaft = true
-- und rolle_subjekt player oder trainer: dieses Konto liest seine eigenen
-- Eintraege in den neun Tabellen (LESEN) ab 0164 nicht mehr; bitte melden.
--
-- 4) Alle Regeln ausser SELECT auf den dreizehn Tabellen:
--
--   select tablename, policyname, cmd from pg_policies
--   where schemaname = 'public' and cmd <> 'SELECT'
--     and tablename in ('anamnesis_records','injuries','injury_history','injury_notes','injury_phases','injury_todos','pain_reports','physio_recommendations','physio_sessions','rehab_goals','rehab_plan_checks','rehab_plan_items','rehab_test_results')
--   order by 1, 2;
--
-- Erwartet: 15 Zeilen, die vierzehn oben (elf …_write mit ALL,
-- injury_notes_update UPDATE, pain_reports_insert INSERT, pain_reports_update
-- UPDATE) und injury_notes_insert INSERT. Jede andere Zeile: 0164 bricht ab;
-- bitte melden, nichts aendern.
--
-- WAS DIE SELBSTPRUEFUNG NICHT SIEHT (Punkt 4, „kein Schreibweg an den Regeln
-- vorbei“). Sie sucht nicht interne Ausloeser auf den dreizehn Tabellen und
-- Funktionen in public, deren Text `insert into`, `update` oder `delete from`
-- vor einem der dreizehn Namen hat. Sie uebersieht: `truncate` und
-- `merge into`; dynamisches SQL (`execute format(…)`); Tabellennamen in
-- Anfuehrungszeichen; Funktionen ausserhalb von public. Und TRUNCATE selbst:
-- authenticated hat das Tabellenrecht lokal auf allen dreizehn Akte-Tabellen
-- (has_table_privilege, 28.12.2026), und TRUNCATE kennt keine Zeilenregel. Ueber die
-- Schnittstelle ist es nicht erreichbar, das ist eine Annahme, ungeprueft.
-- Das Recht nimmt 0164 nicht weg; es gehoert zum Befund ath-88g.
-- Der Vergleich der fuenfzehn Schreibregeln (Vorpruefung, Selbstpruefung 3)
-- sieht Name und Befehl, nicht die Bedingung: Eine Regel gleichen Namens, die
-- ausserhalb des Repos eine andere Bedingung bekam, kommt durch (ath-30u).
-- ============================================================

-- (begin entfernt)
set local lock_timeout = '5s';

-- ---------- Vorher: Stand pruefen, sonst Abbruch ohne Aenderung ----------
do $pruef$
declare
  -- md5 des Rumpfs mit zusammengefassten Leerzeichen (wie 0156/0158/0161):
  treat_0078 constant text := '858326d4e8d3c41c45551a8d5ee2b64f';   -- wie 0078
  treat_0164 constant text := 'd8f8e1fefd9702f64dd6d460f3e89270';   -- wie 0164
  coach_team_0015 constant text := '08f3e8b369b84bdd71ce7f2cfc9b7fb2'; -- coaches_team wie 0015
  soll_regeln constant text[] := array[
    'anamnesis_records.anamnesis_records_write', 'injuries.injuries_write', 'injury_history.injury_history_write',
    'injury_notes.injury_notes_update', 'injury_phases.injury_phases_write', 'injury_todos.injury_todos_write',
    'pain_reports.pain_reports_insert', 'pain_reports.pain_reports_update', 'physio_recommendations.physio_recos_write',
    'physio_sessions.physio_sessions_write', 'rehab_goals.rehab_goals_write', 'rehab_plan_checks.rehab_plan_checks_write',
    'rehab_plan_items.rehab_plan_items_write', 'rehab_test_results.rehab_test_results_write'
  ];
  -- Alle Regeln ausser SELECT auf den dreizehn Tabellen: die vierzehn und
  -- injury_notes_insert, je mit Befehl (Kopf, Abfrage 4).
  soll_schreib constant text[] := array[
    'anamnesis_records.anamnesis_records_write (ALL)', 'injuries.injuries_write (ALL)',
    'injury_history.injury_history_write (ALL)', 'injury_notes.injury_notes_insert (INSERT)',
    'injury_notes.injury_notes_update (UPDATE)', 'injury_phases.injury_phases_write (ALL)',
    'injury_todos.injury_todos_write (ALL)', 'pain_reports.pain_reports_insert (INSERT)',
    'pain_reports.pain_reports_update (UPDATE)', 'physio_recommendations.physio_recos_write (ALL)',
    'physio_sessions.physio_sessions_write (ALL)', 'rehab_goals.rehab_goals_write (ALL)',
    'rehab_plan_checks.rehab_plan_checks_write (ALL)', 'rehab_plan_items.rehab_plan_items_write (ALL)',
    'rehab_test_results.rehab_test_results_write (ALL)'
  ];
  akte constant text[] := array['anamnesis_records', 'injuries', 'injury_history', 'injury_notes', 'injury_phases',
    'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals', 'rehab_plan_checks',
    'rehab_plan_items', 'rehab_test_results'];
  ist text[];
  roh text;
  fehlt text;
begin
  if to_regprocedure('public.can_treat_player(uuid)') is null
     or to_regprocedure('public.coaches_team(uuid)') is null then
    raise exception '0164 abgebrochen: can_treat_player oder coaches_team fehlt (0078 bzw. 0015). Nichts wurde geaendert, Ausgabe an Claude.';
  end if;

  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into roh
  from pg_proc where oid = to_regprocedure('public.can_treat_player(uuid)');
  if roh = treat_0078 then
    raise notice '0164: can_treat_player vorher wie 0078';
  elsif roh = treat_0164 then
    raise notice '0164: can_treat_player vorher schon wie 0164 (zweiter Lauf)';
  else
    raise exception '0164 abgebrochen: Der Rumpf von can_treat_player (md5 %) ist weder der aus 0078 noch der aus 0164 (ausserhalb des Repos geaendert?). Nichts wurde geaendert, Ausgabe an Claude.', roh;
  end if;

  -- Ausfuehrrechte wie nach 0155: ausdruecklich fuer authenticated, keines fuer
  -- PUBLIC oder anon. Sonst gaebe das grant unten etwas Neues, und die
  -- Selbstpruefung (Rechteliste vorher gleich nachher) braeche ab.
  select string_agg(w, ', ') into fehlt from (
    select 'authenticated ohne ausdrueckliches EXECUTE' as w
    where not exists (select 1 from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                      where p.oid = to_regprocedure('public.can_treat_player(uuid)')
                        and a.grantee = 'authenticated'::regrole and a.privilege_type = 'EXECUTE')
    union all
    select 'PUBLIC oder anon hat EXECUTE'
    where exists (select 1 from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                  where p.oid = to_regprocedure('public.can_treat_player(uuid)')
                    and a.grantee in (0, 'anon'::regrole) and a.privilege_type = 'EXECUTE')
  ) x;
  if fehlt is not null then
    raise exception '0164 abgebrochen: Die Ausfuehrrechte auf can_treat_player sind nicht wie nach 0155 (%). Erst 0155, dann 0164. Nichts wurde geaendert, Ausgabe an Claude.', fehlt;
  end if;

  -- Genau die vierzehn Regeln fragen die Funktion.
  ist := array(select tablename || '.' || policyname from pg_policies
               where schemaname = 'public' and position('can_treat_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0);
  if not (ist @> soll_regeln and soll_regeln @> ist) then
    raise exception '0164 abgebrochen: Andere Regeln als die vierzehn erwarteten fragen can_treat_player. Unerwartet: %; fehlt: %. Nichts wurde geaendert, Ausgabe an Claude.',
      coalesce((select string_agg(x, ', ') from unnest(ist) x where x <> all(soll_regeln)), '-'),
      coalesce((select string_agg(x, ', ') from unnest(soll_regeln) x where x <> all(ist)), '-');
  end if;

  -- Genau die fuenfzehn Regeln ausser SELECT auf den dreizehn Tabellen. Eine
  -- fremde Schreibregel, die etwas anderes fragt, kaeme an der Pruefung oben
  -- vorbei, und der Satz „Akte schreiben nur Physio, Athletiktrainer und Admin“
  -- waere falsch (critical Runde 1, F3).
  ist := array(select tablename::text || '.' || policyname::text || ' (' || cmd || ')' from pg_policies
               where schemaname = 'public' and cmd <> 'SELECT' and tablename::text = any (akte));
  if not (ist @> soll_schreib and soll_schreib @> ist) then
    raise exception '0164 abgebrochen: Auf den Akte-Tabellen stehen andere Schreibregeln als die fuenfzehn erwarteten. Unerwartet: %; fehlt: %. Nichts wurde geaendert, Ausgabe an Claude.',
      coalesce((select string_agg(x, ', ' order by x) from unnest(ist) x where x <> all(soll_schreib)), '-'),
      coalesce((select string_agg(x, ', ' order by x) from unnest(soll_schreib) x where x <> all(ist)), '-');
  end if;

  -- coaches_team bleibt; ein fremder Rumpf aendert nichts an der Rollenliste,
  -- wird aber gemeldet.
  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into roh
  from pg_proc where oid = to_regprocedure('public.coaches_team(uuid)');
  raise notice '0164: coaches_team %', case when roh = coach_team_0015 then 'wie 0015'
    else 'mit unbekanntem Rumpf ' || roh || ' (ausserhalb des Repos geaendert? bleibt stehen; bitte melden)' end;

  -- Stand fuer die Selbstpruefung: Merkmale der Funktion ohne Rumpf, alle Regeln in public.
  drop table if exists pg_temp.vor_0164_funktion;
  create temp table vor_0164_funktion on commit drop as
  select p.oid, concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                   p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                   p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                   pg_get_function_arguments(p.oid), pg_get_function_result(p.oid)) as merkmale
  from pg_proc p where p.oid = to_regprocedure('public.can_treat_player(uuid)');

  drop table if exists pg_temp.vor_0164_regeln;
  create temp table vor_0164_regeln on commit drop as
  select tablename::text as tabelle, policyname::text as regel, permissive, roles::text as rollen, cmd,
         coalesce(qual, '') as qual, coalesce(with_check, '') as with_check
  from pg_policies where schemaname = 'public';
end
$pruef$;

-- ---------- Die Regel: wer die Akte eines Athleten schreibt ----------
-- canTreatRole (src/app/akte/actions.ts) UND der Rumpf aus 0078. Nie null (Kopf).
create or replace function public.can_treat_player(p uuid)
returns boolean language sql security definer set search_path = public stable as $$
  select exists (
    select 1 from public.profiles me
    where me.id = auth.uid()
      and me.role::text in ('physio', 'athletic_trainer', 'admin')
  ) and exists (
    select 1 from public.profiles pl
    where pl.id = p and public.coaches_team(pl.team_id)
  );
$$;

revoke all on function public.can_treat_player(uuid) from public, anon;
grant execute on function public.can_treat_player(uuid) to authenticated, service_role;

comment on function public.can_treat_player(uuid) is
  'Behandelt den Athleten: Akte schreiben (14 Regeln auf 13 Tabellen, 0078/0080). '
  'Rolle physio, athletic_trainer oder admin (canTreatRole, src/app/akte/actions.ts) '
  'UND coaches_team der Mannschaft des Athleten. Nie null. Nie fuer Leseregeln: '
  'dafuer can_view_player bzw. lesbare_spieler (0164, ath-yjo.2).';

-- ---------- Selbstpruefung, sonst Abbruch ----------
do $selbst$
declare
  soll_regeln constant text[] := array[
    'anamnesis_records.anamnesis_records_write', 'injuries.injuries_write', 'injury_history.injury_history_write',
    'injury_notes.injury_notes_update', 'injury_phases.injury_phases_write', 'injury_todos.injury_todos_write',
    'pain_reports.pain_reports_insert', 'pain_reports.pain_reports_update', 'physio_recommendations.physio_recos_write',
    'physio_sessions.physio_sessions_write', 'rehab_goals.rehab_goals_write', 'rehab_plan_checks.rehab_plan_checks_write',
    'rehab_plan_items.rehab_plan_items_write', 'rehab_test_results.rehab_test_results_write'
  ];
  akte constant text[] := array['anamnesis_records', 'injuries', 'injury_history', 'injury_notes', 'injury_phases',
    'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals', 'rehab_plan_checks',
    'rehab_plan_items', 'rehab_test_results'];
  soll_schreib constant text[] := array[
    'anamnesis_records.anamnesis_records_write (ALL)', 'injuries.injuries_write (ALL)',
    'injury_history.injury_history_write (ALL)', 'injury_notes.injury_notes_insert (INSERT)',
    'injury_notes.injury_notes_update (UPDATE)', 'injury_phases.injury_phases_write (ALL)',
    'injury_todos.injury_todos_write (ALL)', 'pain_reports.pain_reports_insert (INSERT)',
    'pain_reports.pain_reports_update (UPDATE)', 'physio_recommendations.physio_recos_write (ALL)',
    'physio_sessions.physio_sessions_write (ALL)', 'rehab_goals.rehab_goals_write (ALL)',
    'rehab_plan_checks.rehab_plan_checks_write (ALL)', 'rehab_plan_items.rehab_plan_items_write (ALL)',
    'rehab_test_results.rehab_test_results_write (ALL)'
  ];
  abw text;
  ist text[];
begin
  -- 1. Merkmale der Funktion (Rechteliste eingeschlossen) wie vorher.
  select string_agg(E'vorher:  ' || v.merkmale || E'\n    nachher: ' ||
           concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                     p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                     p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                     pg_get_function_arguments(p.oid), pg_get_function_result(p.oid)), E'\n  ')
    into abw
  from pg_temp.vor_0164_funktion v join pg_proc p on p.oid = v.oid
  where v.merkmale is distinct from concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                     p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                     p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                     pg_get_function_arguments(p.oid), pg_get_function_result(p.oid));
  if abw is not null then
    raise exception E'0164 abgebrochen: Merkmale von can_treat_player geaendert. Nichts wurde geaendert.\n  %', abw;
  end if;
  if (select count(*) from pg_temp.vor_0164_funktion) <> 1 then
    raise exception '0164 abgebrochen: can_treat_player nicht genau einmal geprueft. Nichts wurde geaendert.';
  end if;

  -- 2. Rumpf wie im Repo; definer, stable, search_path, EXECUTE nur
  -- authenticated und service_role.
  if (select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) from pg_proc
      where oid = to_regprocedure('public.can_treat_player(uuid)')) is distinct from 'd8f8e1fefd9702f64dd6d460f3e89270' then
    raise exception '0164 abgebrochen: Der Rumpf von can_treat_player weicht vom Repo ab. Nichts wurde geaendert.';
  end if;
  if not (select p.prosecdef and p.provolatile = 's' and p.proconfig::text = '{search_path=public}'
                 and has_function_privilege('authenticated', p.oid, 'EXECUTE')
                 and has_function_privilege('service_role', p.oid, 'EXECUTE')
                 and not has_function_privilege('anon', p.oid, 'EXECUTE')
                 and not exists (select 1 from aclexplode(p.proacl) a where a.grantee = 0)
          from pg_proc p where p.oid = to_regprocedure('public.can_treat_player(uuid)')) then
    raise exception '0164 abgebrochen: can_treat_player hat nicht definer, stable, search_path=public und EXECUTE nur fuer authenticated/service_role. Nichts wurde geaendert.';
  end if;

  -- 3. Regeln: genau die vierzehn fragen die Funktion; genau die fuenfzehn
  -- Regeln ausser SELECT stehen auf den dreizehn Tabellen; jede Regel in public
  -- Zeichen fuer Zeichen wie vorher (0164 aendert keine).
  ist := array(select tablename || '.' || policyname from pg_policies
               where schemaname = 'public' and position('can_treat_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0);
  if not (ist @> soll_regeln and soll_regeln @> ist) then
    raise exception '0164 abgebrochen: Nicht genau die vierzehn Regeln fragen can_treat_player. Nichts wurde geaendert.';
  end if;
  ist := array(select tablename::text || '.' || policyname::text || ' (' || cmd || ')' from pg_policies
               where schemaname = 'public' and cmd <> 'SELECT' and tablename::text = any (akte));
  if not (ist @> soll_schreib and soll_schreib @> ist) then
    raise exception '0164 abgebrochen: Nicht genau die fuenfzehn Schreibregeln auf den Akte-Tabellen. Unerwartet: %; fehlt: %. Nichts wurde geaendert.',
      coalesce((select string_agg(x, ', ' order by x) from unnest(ist) x where x <> all(soll_schreib)), '-'),
      coalesce((select string_agg(x, ', ' order by x) from unnest(soll_schreib) x where x <> all(ist)), '-');
  end if;
  select string_agg(format('%s.%s (%s)', x.tabelle, x.regel, x.seite), ', ') into abw
  from (
    (select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'erwartet, fehlt' as seite
       from pg_temp.vor_0164_regeln
     except
     select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'erwartet, fehlt'
       from pg_policies where schemaname = 'public')
    union all
    (select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'unerwartet da'
       from pg_policies where schemaname = 'public'
     except
     select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'unerwartet da'
       from pg_temp.vor_0164_regeln)
  ) x;
  if abw is not null then
    raise exception '0164 abgebrochen: Regeln geaendert: %. Nichts wurde geaendert.', abw;
  end if;

  -- 4. Kein Schreibweg an den Regeln vorbei: kein nicht interner Ausloeser auf
  -- den dreizehn Tabellen, keine Funktion in public, die in eine davon schreibt.
  -- Was diese Suche uebersieht (truncate, merge, dynamisches SQL, Namen in
  -- Anfuehrungszeichen, andere Schemata, das TRUNCATE-Recht): Kopf, WAS DIE
  -- SELBSTPRUEFUNG NICHT SIEHT.
  select string_agg(tgrelid::regclass::text || '.' || tgname, ', ') into abw from pg_trigger
  where not tgisinternal and tgrelid in (select c.oid from pg_class c
                                          where c.relnamespace = 'public'::regnamespace and c.relname = any (akte));
  if abw is not null then
    raise exception '0164 abgebrochen: Ausloeser auf den Akte-Tabellen, die keine Migration kennt: %. Nichts wurde geaendert, Ausgabe an Claude.', abw;
  end if;
  select string_agg(p.oid::regprocedure::text, ', ') into abw from pg_proc p
  where p.pronamespace = 'public'::regnamespace
    and p.prosrc ~* ('(insert\s+into|update|delete\s+from)\s+(public\.)?(' || array_to_string(akte, '|') || ')\M');
  if abw is not null then
    raise exception '0164 abgebrochen: Funktionen schreiben in Akte-Tabellen: %. Ob sie ein Weg an den Regeln vorbei sind, klaert HG vorher. Nichts wurde geaendert, Ausgabe an Claude.', abw;
  end if;

  raise notice '0164: Akte schreiben nur Physio, Athletiktrainer und Admin (can_treat_player), Notizen legt weiter an, wer can_coach_player besteht; 14 Regeln fragen can_treat_player, 15 Schreibregeln auf den Akte-Tabellen wie erwartet, alle Regeln unveraendert; Selbstpruefung ohne Abweichung.';
end
$selbst$;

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

\echo '=== 0164_rueckweg.sql'
-- Rueckweg zu 0164: can_treat_player wieder wie in 0078 (nur coaches_team der
-- Mannschaft des Athleten, ohne Rolle). Rumpf woertlich aus 0078; der
-- Kommentar am Objekt wieder leer wie vor 0164.
--
-- ER OEFFNET DIE LUECKE WIEDER (ath-72i): Jedes Konto mit staff_teams-Zeile
-- einer Mannschaft kann danach ueber die Schnittstelle die Akte ihrer Athleten
-- wieder anlegen, aendern und loeschen, auch ein Trainer oder ein Athlet mit
-- uebriggebliebener Zuordnung (die App bietet es ihnen nicht an). Ein solches
-- Konto liest seine eigenen Akte-Eintraege in neun Tabellen wieder (Kopf 0164,
-- LESEN). Keine Daten gehen verloren.
--
-- SETZT VORAUS: den Stand nach 0164 (oder schon den davor: zweiter Lauf) und
-- die Ausfuehrrechte wie nach 0155. Sonst bricht die Datei ohne Aenderung ab.
-- Darum VOR dem Rueckweg 0155: Nach ihm haben PUBLIC und anon das
-- Ausfuehrrecht wieder, und dieser Rueckweg bricht ab („Erst diesen Rueckweg,
-- dann Rueckweg 0155“).
-- Code: keiner noetig. Die Rechte der Funktion bleiben, wie sie sind
-- (CREATE OR REPLACE behaelt die Rechteliste; die Selbstpruefung prueft es).
-- Darf zweimal laufen. 0164 ist danach erneut einspielbar; 0155 muss danach
-- nicht noch einmal laufen (gibt anon und PUBLIC nichts).
-- (begin entfernt)
set local lock_timeout = '5s';

do $pruef$
declare
  treat_0078 constant text := '858326d4e8d3c41c45551a8d5ee2b64f';
  treat_0164 constant text := 'd8f8e1fefd9702f64dd6d460f3e89270';
  roh text;
  fehlt text;
begin
  if to_regprocedure('public.can_treat_player(uuid)') is null then
    raise exception '0164-Rueckweg abgebrochen: can_treat_player fehlt. Nichts wurde geaendert, Ausgabe an Claude.';
  end if;
  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into roh
  from pg_proc where oid = to_regprocedure('public.can_treat_player(uuid)');
  if roh = treat_0164 then
    raise notice '0164-Rueckweg: can_treat_player vorher wie 0164';
  elsif roh = treat_0078 then
    raise notice '0164-Rueckweg: can_treat_player vorher schon wie 0078 (zweiter Lauf)';
  else
    raise exception '0164-Rueckweg abgebrochen: Der Rumpf von can_treat_player (md5 %) ist weder der aus 0164 noch der aus 0078. Nichts wurde geaendert, Ausgabe an Claude.', roh;
  end if;

  select string_agg(w, ', ') into fehlt from (
    select 'authenticated ohne ausdrueckliches EXECUTE' as w
    where not exists (select 1 from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                      where p.oid = to_regprocedure('public.can_treat_player(uuid)')
                        and a.grantee = 'authenticated'::regrole and a.privilege_type = 'EXECUTE')
    union all
    select 'PUBLIC oder anon hat EXECUTE'
    where exists (select 1 from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                  where p.oid = to_regprocedure('public.can_treat_player(uuid)')
                    and a.grantee in (0, 'anon'::regrole) and a.privilege_type = 'EXECUTE')
  ) x;
  if fehlt is not null then
    raise exception '0164-Rueckweg abgebrochen: Die Ausfuehrrechte auf can_treat_player sind nicht wie nach 0155 (%). Lief der Rueckweg 0155 schon? Erst diesen Rueckweg, dann Rueckweg 0155. Nichts wurde geaendert, Ausgabe an Claude.', fehlt;
  end if;

  drop table if exists pg_temp.vor_0164_rueckweg_funktion;
  create temp table vor_0164_rueckweg_funktion on commit drop as
  select p.oid, concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                   p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                   p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                   pg_get_function_arguments(p.oid), pg_get_function_result(p.oid)) as merkmale
  from pg_proc p where p.oid = to_regprocedure('public.can_treat_player(uuid)');

  drop table if exists pg_temp.vor_0164_rueckweg_regeln;
  create temp table vor_0164_rueckweg_regeln on commit drop as
  select tablename::text as tabelle, policyname::text as regel, permissive, roles::text as rollen, cmd,
         coalesce(qual, '') as qual, coalesce(with_check, '') as with_check
  from pg_policies where schemaname = 'public';
end
$pruef$;

-- can_treat_player wie in 0078 (Rumpf woertlich)
create or replace function public.can_treat_player(p uuid)
returns boolean language sql security definer set search_path = public stable as $$
  select exists (
    select 1 from public.profiles pl
    where pl.id = p and public.coaches_team(pl.team_id)
  );
$$;

comment on function public.can_treat_player(uuid) is null;

do $selbst$
declare
  abw text;
begin
  select string_agg(p.oid::regprocedure::text, ', ') into abw
  from pg_temp.vor_0164_rueckweg_funktion v join pg_proc p on p.oid = v.oid
  where v.merkmale is distinct from concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                     p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                     p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                     pg_get_function_arguments(p.oid), pg_get_function_result(p.oid));
  if abw is not null then
    raise exception '0164-Rueckweg abgebrochen: Merkmale geaendert: %. Nichts wurde geaendert.', abw;
  end if;
  if (select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) from pg_proc
      where oid = to_regprocedure('public.can_treat_player(uuid)')) is distinct from '858326d4e8d3c41c45551a8d5ee2b64f' then
    raise exception '0164-Rueckweg abgebrochen: Der Rumpf weicht von 0078 ab. Nichts wurde geaendert.';
  end if;
  select string_agg(format('%s.%s (%s)', x.tabelle, x.regel, x.seite), ', ') into abw
  from (
    (select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'erwartet, fehlt' as seite
       from pg_temp.vor_0164_rueckweg_regeln
     except
     select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'erwartet, fehlt'
       from pg_policies where schemaname = 'public')
    union all
    (select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'unerwartet da'
       from pg_policies where schemaname = 'public'
     except
     select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'unerwartet da'
       from pg_temp.vor_0164_rueckweg_regeln)
  ) x;
  if abw is not null then
    raise exception '0164-Rueckweg abgebrochen: Regeln geaendert: %. Nichts wurde geaendert.', abw;
  end if;
  raise notice '0164-Rueckweg: can_treat_player wieder wie 0078 (jedes Konto mit staff_teams-Zeile schreibt die Akte wieder); Selbstpruefung ohne Abweichung.';
end
$selbst$;

-- (commit entfernt)

\echo '=== Schritt 1 RR'
set local search_path to default;
select 'S1-RR|' || q.migration || '|' || q.da from (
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
\echo '=== 0164_akte_nur_behandelnde.sql'
-- ============================================================
-- 0164: Die Akte schreibt in der Datenbank nur, wer es in der App darf
--       (ath-yjo.2, Befund ath-72i)
-- ============================================================
-- WAS FALSCH WAR. `can_treat_player` (0078) fragte nur
-- `coaches_team(pl.team_id)` der Mannschaft des Athleten: Admin, oder JEDER mit
-- einer staff_teams-Zeile dieser Mannschaft, ohne Rolle. Der Kommentar darueber
-- versprach „Physio/AT der Mannschaft (staff_teams), nicht Trainer“; die
-- Funktion tat es nicht. Ein Trainer mit staff_teams-Zeile (oder ein Athlet mit
-- uebriggebliebener Zuordnung) konnte damit ueber die Schnittstelle die Akte
-- der Mannschaft anlegen, aendern und loeschen. Die App bietet ihm nur das
-- Anlegen einer Akte-Notiz an (injury_notes_insert, can_coach_player, bleibt).
--
-- DIE REGEL – woertlich aus der App (`src/app/akte/actions.ts:15–18`):
--
--   // Rollen, die die Akte bearbeiten dürfen (Trainer: nur Notizen).
--   function canTreatRole(p: Profile): boolean {
--     return p.role === "physio" || p.role === "athletic_trainer" || p.role === "admin";
--   }
--
-- Dazu die Zuordnung, die can_treat_player schon verlangte (coaches_team der
-- Mannschaft des Athleten), Zeichen fuer Zeichen. Uebersetzt:
--
--   Rolle physio, athletic_trainer oder admin  UND  der alte Rumpf
--
-- Eine POSITIVLISTE wie can_plan_team (0158) und can_enter_player (0161): Eine
-- kuenftige Rolle bekommt das Recht nicht von selbst. `user_role` hat heute
-- genau fuenf Werte (admin, player, trainer, athletic_trainer, physio). Die Form
-- `exists (…) and exists (…)` kann nie null werden.
--
-- WER WEITER SCHREIBT (nichts aendert sich fuer sie): Physio und
-- Athletiktrainer mit staff_teams-Zeile der Mannschaft des Athleten; Admin
-- (coaches_team ueber is_strict_admin, ohne Zuordnung); der Athlet auf
-- pain_reports und rehab_plan_checks ueber den eigenen Zweig
-- `player_id = auth.uid()` der Regel (nicht ueber can_treat_player); der
-- Trainer beim Anlegen einer Akte-Notiz (injury_notes_insert, can_coach_player).
-- Ein Athletiktrainer nur mit profiles.team_id durfte schon vorher nicht
-- (coaches_team kennt nur staff_teams) und darf es danach ebenso wenig.
--
-- WER NICHT MEHR SCHREIBT: jedes Konto mit staff_teams-Zeile, dessen Rolle
-- nicht in der Liste steht (Trainer, Athlet).
--
-- WER DIE FUNKTION FRAGT (lokal in pg_policies, Stand 0161; die Vor- und die
-- Selbstpruefung halten es fest): vierzehn Regeln auf dreizehn Tabellen. Elf
-- `for all`: anamnesis_records_write, injuries_write, injury_history_write,
-- injury_phases_write, injury_todos_write, physio_recos_write,
-- physio_sessions_write, rehab_goals_write, rehab_plan_checks_write,
-- rehab_plan_items_write, rehab_test_results_write; dazu injury_notes_update,
-- pain_reports_insert, pain_reports_update. Keine Funktion ruft sie. 0164
-- aendert keine dieser Regeln, nur die Funktion.
--
-- LESEN. `for all`-Regeln gelten auch beim Lesen. Jeder Zweig von
-- can_treat_player steht in can_view_player (0015), also bleibt jede Lesemenge
-- gleich, AUSSER beim eigenen Datensatz eines Kontos mit staff_teams-Zeile auf
-- der eigenen Mannschaft und einer Rolle ausserhalb der Liste (Athlet, oder
-- Trainer als Subjekt einer Akte). Es liest von der eigenen Akte NEUN Tabellen
-- nicht mehr: injuries, physio_sessions, injury_phases, anamnesis_records,
-- injury_history, rehab_test_results, injury_todos, rehab_goals und
-- rehab_plan_items (deren Unterabfrage auf injuries laeuft unter RLS). Es
-- BEHAELT pain_reports, rehab_plan_checks und physio_recommendations (eigener
-- Zweig der Leseregel). Gewollt (0078: der Athlet sieht die Akte nicht
-- direkt); die App liest die Reha-Sicht des Athleten ueber den Dienstzugang.
-- Lokal belegt mit einem Lesevergleich vor und nach 0164 (Bericht storage
-- ath-yjo.2).
--
-- NICHT TEIL, offen fuer HG: Drei der vierzehn Regeln sind auch fuer Physio und
-- Athletiktrainer weiter als die App (pain_reports, rehab_plan_checks,
-- injury_notes_update; ath-a3f), und Befehle, die die App nie anbietet, etwa
-- eine Verletzung loeschen (ath-d1v). 0164 stellt nur die Rolle richtig.
--
-- WAS 0164 TUT, eine Transaktion:
--   - can_treat_player neu, gleiche Signatur und Eigenschaften (stable,
--     security definer, search_path=public); der alte Rumpf steht Zeichen fuer
--     Zeichen als zweiter Teil darin;
--   - Rechte ausdruecklich: EXECUTE fuer authenticated und service_role,
--     nichts fuer PUBLIC und anon (die Rechteliste bleibt dabei, wie 0155 sie
--     hinterliess; die Selbstpruefung vergleicht sie);
--   - Kommentar am Objekt.
--
-- LAUFZEIT. can_treat_player liest jetzt zusaetzlich profiles fuer die Rolle,
-- je gepruefter Zeile (security definer wird nicht eingebettet), beim Schreiben
-- und, ueber die `for all`-Regeln, beim Lesen der Akte. Lokal gemessen
-- (Bericht storage ath-yjo.2): Physio liest alle Behandlungen und Verletzungen
-- seiner Mannschaften (112 und 11 Zeilen der Demodaten) und die Akte eines
-- Athleten (1 Verletzung, 14 Behandlungen), vier Abfragen, alte und neue
-- Funktion abwechselnd, je 30 Laeufe: Median der Ausfuehrungszeit
-- 7,1 -> 8,2 ms. Ueber die echte Datenbank sagt das nichts.
--
-- ============================================================
-- REIHENFOLGE: nach 0078, 0080 und 0155 (Schritt 4 des Fahrplans), unabhaengig
-- von 0161 und vom Code (kein Weg der App, den ein Trainer erreicht, schreibt
-- die Akte ausser der Notiz; die Akte-Seiten verlangen requirePhysio bzw.
-- requireManager mit canTreatRole).
-- 0164 prueft vorher den Stand und bricht sonst ohne Aenderung ab:
--   - can_treat_player mit dem Rumpf aus 0078 oder schon aus 0164;
--   - EXECUTE ausdruecklich fuer authenticated, keines fuer PUBLIC oder anon
--     (sonst fehlt 0155);
--   - genau die vierzehn Regeln oben nennen die Funktion;
--   - auf den dreizehn Tabellen stehen genau fuenfzehn Regeln ausser SELECT:
--     die vierzehn und injury_notes_insert (can_coach_player, die Notiz des
--     Trainers). Eine weitere Schreibregel, die etwas anderes fragt (etwa eine
--     ausserhalb des Repos angelegte `for all using (can_coach_player(…))`),
--     machte den Satz „Akte schreiben nur Physio, Athletiktrainer und Admin“
--     falsch; 0164 bricht dann mit ihrem Namen ab (Abfrage 4 unten).
-- NACH JEDEM ERNEUTEN LAUF EINES TEILS VON 0078 NOCH EINMAL: 0078 ersetzt die
-- Funktion ohne Nachfrage durch die Fassung ohne Rolle. Die ganze Datei 0078
-- laesst sich nicht noch einmal einspielen (`create policy` ohne Schutz bricht
-- ab); gemeint ist also ein Teil davon.
-- 0164 gibt anon und PUBLIC nichts; 0155 muss danach nicht noch einmal laufen.
-- Laeuft der RUECKWEG 0155 nach 0164, haben PUBLIC und anon das Ausfuehrrecht
-- auf can_treat_player wieder (aus rechte_sicherung.vor_0155). Harmlos (die
-- Funktion gibt fuer anon falsch zurueck), widerspricht aber dem Satz oben.
-- Rueckweg: supabase/rueckweg/0164_rueckweg.sql – er OEFFNET die Luecke wieder.
-- Er prueft den Rechtestand nach 0155 und laeuft darum VOR dem Rueckweg 0155.
--
-- ============================================================
-- ABFRAGEN VOR DEM EINSPIELEN (aendern nichts, ohne Platzhalter; im SQL-Editor
-- laeuft alles als postgres und sieht alle Zeilen):
--
-- 1) Wer steht in staff_teams, und wer schreibt ab 0164 die Akte nicht mehr:
--
--   select p.role::text as rolle,
--          count(distinct st.profile_id) as konten,
--          count(*) as zuordnungen,
--          case when p.role::text in ('physio', 'athletic_trainer', 'admin') then 'schreibt die Akte weiter'
--               else 'schreibt die Akte nicht mehr' end as ab_0164
--   from public.staff_teams st
--   join public.profiles p on p.id = st.profile_id
--   group by p.role
--   order by 1;
--
-- Erwartet: athletic_trainer und physio „schreibt die Akte weiter“. Eine Zeile
-- trainer oder player „schreibt die Akte nicht mehr“: genau die Konten, die
-- 0164 betrifft; bitte melden, bevor 0164 laeuft. Eine Zeile player heisst
-- ausserdem: Dieses Konto LIEST ueber can_view_player -> coaches_team die Akte
-- und das Befinden der Mannschaft seiner Zuordnung, ohne Rolle, und legt weiter
-- Akte-Notizen zu Mitspielern an (injury_notes_insert ueber can_coach_player ->
-- coaches_team). 0164 schliesst beides nicht (ath-n0a).
--
-- 2) Eintraege der Akte, deren Autor heute weder Physio noch Athletiktrainer
--    noch Admin ist:
--
--   select x.tabelle, coalesce(a.role::text, '(kein Autor)') as autor_rolle, count(*) as eintraege
--   from (
--     select 'injuries' as tabelle, created_by as autor from public.injuries
--     union all select 'physio_sessions', created_by from public.physio_sessions
--     union all select 'injury_phases', created_by from public.injury_phases
--     union all select 'injury_history', created_by from public.injury_history
--     union all select 'rehab_test_results', created_by from public.rehab_test_results
--     union all select 'rehab_plan_items', created_by from public.rehab_plan_items
--     union all select 'physio_recommendations', created_by from public.physio_recommendations
--     union all select 'injury_todos', created_by from public.injury_todos
--     union all select 'rehab_goals', created_by from public.rehab_goals
--     union all select 'injury_notes', author_id from public.injury_notes
--     union all select 'anamnesis_records', filled_by from public.anamnesis_records
--   ) x
--   left join public.profiles a on a.id = x.autor
--   where a.role is null or a.role::text not in ('physio', 'athletic_trainer', 'admin')
--   group by 1, 2
--   order by 1, 2;
--
-- Erwartet: Zeilen injury_notes|trainer (die Notiz des Trainers, bleibt
-- erlaubt). Jede andere Zeile mit trainer oder player bitte melden. Das ist
-- eine UNTERGRENZE fuer Schreiben ueber die App, kein Beleg dafuer, dass sonst
-- niemand schrieb: created_by setzt der Aufrufer selbst (kein Vorgabewert, die
-- Regel prueft ihn nicht), ueber die Schnittstelle also beliebig oder leer;
-- filled_by nennt nur den letzten Schreiber; injury_notes_update kann
-- author_id umschreiben; Aendern und Loeschen hinterlassen keine Spur.
-- pain_reports und rehab_plan_checks haben keine Autorenspalte (player_id ist
-- das Subjekt).
--
-- 3) Akte-Eintraege, deren Subjekt kein Athlet ist oder eine staff_teams-Zeile
--    hat (nur sie lesen ab 0164 weniger, siehe LESEN):
--
--   select x.tabelle, s.role::text as rolle_subjekt,
--          exists (select 1 from public.staff_teams st where st.profile_id = s.id and st.team_id = s.team_id) as zuordnung_eigene_mannschaft,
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
--      or exists (select 1 from public.staff_teams st where st.profile_id = s.id)
--   group by 1, 2, 3
--   order by 1, 2, 3;
--
-- Erwartet: keine Zeile. Eine Zeile mit zuordnung_eigene_mannschaft = true
-- und rolle_subjekt player oder trainer: dieses Konto liest seine eigenen
-- Eintraege in den neun Tabellen (LESEN) ab 0164 nicht mehr; bitte melden.
--
-- 4) Alle Regeln ausser SELECT auf den dreizehn Tabellen:
--
--   select tablename, policyname, cmd from pg_policies
--   where schemaname = 'public' and cmd <> 'SELECT'
--     and tablename in ('anamnesis_records','injuries','injury_history','injury_notes','injury_phases','injury_todos','pain_reports','physio_recommendations','physio_sessions','rehab_goals','rehab_plan_checks','rehab_plan_items','rehab_test_results')
--   order by 1, 2;
--
-- Erwartet: 15 Zeilen, die vierzehn oben (elf …_write mit ALL,
-- injury_notes_update UPDATE, pain_reports_insert INSERT, pain_reports_update
-- UPDATE) und injury_notes_insert INSERT. Jede andere Zeile: 0164 bricht ab;
-- bitte melden, nichts aendern.
--
-- WAS DIE SELBSTPRUEFUNG NICHT SIEHT (Punkt 4, „kein Schreibweg an den Regeln
-- vorbei“). Sie sucht nicht interne Ausloeser auf den dreizehn Tabellen und
-- Funktionen in public, deren Text `insert into`, `update` oder `delete from`
-- vor einem der dreizehn Namen hat. Sie uebersieht: `truncate` und
-- `merge into`; dynamisches SQL (`execute format(…)`); Tabellennamen in
-- Anfuehrungszeichen; Funktionen ausserhalb von public. Und TRUNCATE selbst:
-- authenticated hat das Tabellenrecht lokal auf allen dreizehn Akte-Tabellen
-- (has_table_privilege, 28.12.2026), und TRUNCATE kennt keine Zeilenregel. Ueber die
-- Schnittstelle ist es nicht erreichbar, das ist eine Annahme, ungeprueft.
-- Das Recht nimmt 0164 nicht weg; es gehoert zum Befund ath-88g.
-- Der Vergleich der fuenfzehn Schreibregeln (Vorpruefung, Selbstpruefung 3)
-- sieht Name und Befehl, nicht die Bedingung: Eine Regel gleichen Namens, die
-- ausserhalb des Repos eine andere Bedingung bekam, kommt durch (ath-30u).
-- ============================================================

-- (begin entfernt)
set local lock_timeout = '5s';

-- ---------- Vorher: Stand pruefen, sonst Abbruch ohne Aenderung ----------
do $pruef$
declare
  -- md5 des Rumpfs mit zusammengefassten Leerzeichen (wie 0156/0158/0161):
  treat_0078 constant text := '858326d4e8d3c41c45551a8d5ee2b64f';   -- wie 0078
  treat_0164 constant text := 'd8f8e1fefd9702f64dd6d460f3e89270';   -- wie 0164
  coach_team_0015 constant text := '08f3e8b369b84bdd71ce7f2cfc9b7fb2'; -- coaches_team wie 0015
  soll_regeln constant text[] := array[
    'anamnesis_records.anamnesis_records_write', 'injuries.injuries_write', 'injury_history.injury_history_write',
    'injury_notes.injury_notes_update', 'injury_phases.injury_phases_write', 'injury_todos.injury_todos_write',
    'pain_reports.pain_reports_insert', 'pain_reports.pain_reports_update', 'physio_recommendations.physio_recos_write',
    'physio_sessions.physio_sessions_write', 'rehab_goals.rehab_goals_write', 'rehab_plan_checks.rehab_plan_checks_write',
    'rehab_plan_items.rehab_plan_items_write', 'rehab_test_results.rehab_test_results_write'
  ];
  -- Alle Regeln ausser SELECT auf den dreizehn Tabellen: die vierzehn und
  -- injury_notes_insert, je mit Befehl (Kopf, Abfrage 4).
  soll_schreib constant text[] := array[
    'anamnesis_records.anamnesis_records_write (ALL)', 'injuries.injuries_write (ALL)',
    'injury_history.injury_history_write (ALL)', 'injury_notes.injury_notes_insert (INSERT)',
    'injury_notes.injury_notes_update (UPDATE)', 'injury_phases.injury_phases_write (ALL)',
    'injury_todos.injury_todos_write (ALL)', 'pain_reports.pain_reports_insert (INSERT)',
    'pain_reports.pain_reports_update (UPDATE)', 'physio_recommendations.physio_recos_write (ALL)',
    'physio_sessions.physio_sessions_write (ALL)', 'rehab_goals.rehab_goals_write (ALL)',
    'rehab_plan_checks.rehab_plan_checks_write (ALL)', 'rehab_plan_items.rehab_plan_items_write (ALL)',
    'rehab_test_results.rehab_test_results_write (ALL)'
  ];
  akte constant text[] := array['anamnesis_records', 'injuries', 'injury_history', 'injury_notes', 'injury_phases',
    'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals', 'rehab_plan_checks',
    'rehab_plan_items', 'rehab_test_results'];
  ist text[];
  roh text;
  fehlt text;
begin
  if to_regprocedure('public.can_treat_player(uuid)') is null
     or to_regprocedure('public.coaches_team(uuid)') is null then
    raise exception '0164 abgebrochen: can_treat_player oder coaches_team fehlt (0078 bzw. 0015). Nichts wurde geaendert, Ausgabe an Claude.';
  end if;

  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into roh
  from pg_proc where oid = to_regprocedure('public.can_treat_player(uuid)');
  if roh = treat_0078 then
    raise notice '0164: can_treat_player vorher wie 0078';
  elsif roh = treat_0164 then
    raise notice '0164: can_treat_player vorher schon wie 0164 (zweiter Lauf)';
  else
    raise exception '0164 abgebrochen: Der Rumpf von can_treat_player (md5 %) ist weder der aus 0078 noch der aus 0164 (ausserhalb des Repos geaendert?). Nichts wurde geaendert, Ausgabe an Claude.', roh;
  end if;

  -- Ausfuehrrechte wie nach 0155: ausdruecklich fuer authenticated, keines fuer
  -- PUBLIC oder anon. Sonst gaebe das grant unten etwas Neues, und die
  -- Selbstpruefung (Rechteliste vorher gleich nachher) braeche ab.
  select string_agg(w, ', ') into fehlt from (
    select 'authenticated ohne ausdrueckliches EXECUTE' as w
    where not exists (select 1 from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                      where p.oid = to_regprocedure('public.can_treat_player(uuid)')
                        and a.grantee = 'authenticated'::regrole and a.privilege_type = 'EXECUTE')
    union all
    select 'PUBLIC oder anon hat EXECUTE'
    where exists (select 1 from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                  where p.oid = to_regprocedure('public.can_treat_player(uuid)')
                    and a.grantee in (0, 'anon'::regrole) and a.privilege_type = 'EXECUTE')
  ) x;
  if fehlt is not null then
    raise exception '0164 abgebrochen: Die Ausfuehrrechte auf can_treat_player sind nicht wie nach 0155 (%). Erst 0155, dann 0164. Nichts wurde geaendert, Ausgabe an Claude.', fehlt;
  end if;

  -- Genau die vierzehn Regeln fragen die Funktion.
  ist := array(select tablename || '.' || policyname from pg_policies
               where schemaname = 'public' and position('can_treat_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0);
  if not (ist @> soll_regeln and soll_regeln @> ist) then
    raise exception '0164 abgebrochen: Andere Regeln als die vierzehn erwarteten fragen can_treat_player. Unerwartet: %; fehlt: %. Nichts wurde geaendert, Ausgabe an Claude.',
      coalesce((select string_agg(x, ', ') from unnest(ist) x where x <> all(soll_regeln)), '-'),
      coalesce((select string_agg(x, ', ') from unnest(soll_regeln) x where x <> all(ist)), '-');
  end if;

  -- Genau die fuenfzehn Regeln ausser SELECT auf den dreizehn Tabellen. Eine
  -- fremde Schreibregel, die etwas anderes fragt, kaeme an der Pruefung oben
  -- vorbei, und der Satz „Akte schreiben nur Physio, Athletiktrainer und Admin“
  -- waere falsch (critical Runde 1, F3).
  ist := array(select tablename::text || '.' || policyname::text || ' (' || cmd || ')' from pg_policies
               where schemaname = 'public' and cmd <> 'SELECT' and tablename::text = any (akte));
  if not (ist @> soll_schreib and soll_schreib @> ist) then
    raise exception '0164 abgebrochen: Auf den Akte-Tabellen stehen andere Schreibregeln als die fuenfzehn erwarteten. Unerwartet: %; fehlt: %. Nichts wurde geaendert, Ausgabe an Claude.',
      coalesce((select string_agg(x, ', ' order by x) from unnest(ist) x where x <> all(soll_schreib)), '-'),
      coalesce((select string_agg(x, ', ' order by x) from unnest(soll_schreib) x where x <> all(ist)), '-');
  end if;

  -- coaches_team bleibt; ein fremder Rumpf aendert nichts an der Rollenliste,
  -- wird aber gemeldet.
  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into roh
  from pg_proc where oid = to_regprocedure('public.coaches_team(uuid)');
  raise notice '0164: coaches_team %', case when roh = coach_team_0015 then 'wie 0015'
    else 'mit unbekanntem Rumpf ' || roh || ' (ausserhalb des Repos geaendert? bleibt stehen; bitte melden)' end;

  -- Stand fuer die Selbstpruefung: Merkmale der Funktion ohne Rumpf, alle Regeln in public.
  drop table if exists pg_temp.vor_0164_funktion;
  create temp table vor_0164_funktion on commit drop as
  select p.oid, concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                   p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                   p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                   pg_get_function_arguments(p.oid), pg_get_function_result(p.oid)) as merkmale
  from pg_proc p where p.oid = to_regprocedure('public.can_treat_player(uuid)');

  drop table if exists pg_temp.vor_0164_regeln;
  create temp table vor_0164_regeln on commit drop as
  select tablename::text as tabelle, policyname::text as regel, permissive, roles::text as rollen, cmd,
         coalesce(qual, '') as qual, coalesce(with_check, '') as with_check
  from pg_policies where schemaname = 'public';
end
$pruef$;

-- ---------- Die Regel: wer die Akte eines Athleten schreibt ----------
-- canTreatRole (src/app/akte/actions.ts) UND der Rumpf aus 0078. Nie null (Kopf).
create or replace function public.can_treat_player(p uuid)
returns boolean language sql security definer set search_path = public stable as $$
  select exists (
    select 1 from public.profiles me
    where me.id = auth.uid()
      and me.role::text in ('physio', 'athletic_trainer', 'admin')
  ) and exists (
    select 1 from public.profiles pl
    where pl.id = p and public.coaches_team(pl.team_id)
  );
$$;

revoke all on function public.can_treat_player(uuid) from public, anon;
grant execute on function public.can_treat_player(uuid) to authenticated, service_role;

comment on function public.can_treat_player(uuid) is
  'Behandelt den Athleten: Akte schreiben (14 Regeln auf 13 Tabellen, 0078/0080). '
  'Rolle physio, athletic_trainer oder admin (canTreatRole, src/app/akte/actions.ts) '
  'UND coaches_team der Mannschaft des Athleten. Nie null. Nie fuer Leseregeln: '
  'dafuer can_view_player bzw. lesbare_spieler (0164, ath-yjo.2).';

-- ---------- Selbstpruefung, sonst Abbruch ----------
do $selbst$
declare
  soll_regeln constant text[] := array[
    'anamnesis_records.anamnesis_records_write', 'injuries.injuries_write', 'injury_history.injury_history_write',
    'injury_notes.injury_notes_update', 'injury_phases.injury_phases_write', 'injury_todos.injury_todos_write',
    'pain_reports.pain_reports_insert', 'pain_reports.pain_reports_update', 'physio_recommendations.physio_recos_write',
    'physio_sessions.physio_sessions_write', 'rehab_goals.rehab_goals_write', 'rehab_plan_checks.rehab_plan_checks_write',
    'rehab_plan_items.rehab_plan_items_write', 'rehab_test_results.rehab_test_results_write'
  ];
  akte constant text[] := array['anamnesis_records', 'injuries', 'injury_history', 'injury_notes', 'injury_phases',
    'injury_todos', 'pain_reports', 'physio_recommendations', 'physio_sessions', 'rehab_goals', 'rehab_plan_checks',
    'rehab_plan_items', 'rehab_test_results'];
  soll_schreib constant text[] := array[
    'anamnesis_records.anamnesis_records_write (ALL)', 'injuries.injuries_write (ALL)',
    'injury_history.injury_history_write (ALL)', 'injury_notes.injury_notes_insert (INSERT)',
    'injury_notes.injury_notes_update (UPDATE)', 'injury_phases.injury_phases_write (ALL)',
    'injury_todos.injury_todos_write (ALL)', 'pain_reports.pain_reports_insert (INSERT)',
    'pain_reports.pain_reports_update (UPDATE)', 'physio_recommendations.physio_recos_write (ALL)',
    'physio_sessions.physio_sessions_write (ALL)', 'rehab_goals.rehab_goals_write (ALL)',
    'rehab_plan_checks.rehab_plan_checks_write (ALL)', 'rehab_plan_items.rehab_plan_items_write (ALL)',
    'rehab_test_results.rehab_test_results_write (ALL)'
  ];
  abw text;
  ist text[];
begin
  -- 1. Merkmale der Funktion (Rechteliste eingeschlossen) wie vorher.
  select string_agg(E'vorher:  ' || v.merkmale || E'\n    nachher: ' ||
           concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                     p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                     p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                     pg_get_function_arguments(p.oid), pg_get_function_result(p.oid)), E'\n  ')
    into abw
  from pg_temp.vor_0164_funktion v join pg_proc p on p.oid = v.oid
  where v.merkmale is distinct from concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                     p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                     p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                     pg_get_function_arguments(p.oid), pg_get_function_result(p.oid));
  if abw is not null then
    raise exception E'0164 abgebrochen: Merkmale von can_treat_player geaendert. Nichts wurde geaendert.\n  %', abw;
  end if;
  if (select count(*) from pg_temp.vor_0164_funktion) <> 1 then
    raise exception '0164 abgebrochen: can_treat_player nicht genau einmal geprueft. Nichts wurde geaendert.';
  end if;

  -- 2. Rumpf wie im Repo; definer, stable, search_path, EXECUTE nur
  -- authenticated und service_role.
  if (select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) from pg_proc
      where oid = to_regprocedure('public.can_treat_player(uuid)')) is distinct from 'd8f8e1fefd9702f64dd6d460f3e89270' then
    raise exception '0164 abgebrochen: Der Rumpf von can_treat_player weicht vom Repo ab. Nichts wurde geaendert.';
  end if;
  if not (select p.prosecdef and p.provolatile = 's' and p.proconfig::text = '{search_path=public}'
                 and has_function_privilege('authenticated', p.oid, 'EXECUTE')
                 and has_function_privilege('service_role', p.oid, 'EXECUTE')
                 and not has_function_privilege('anon', p.oid, 'EXECUTE')
                 and not exists (select 1 from aclexplode(p.proacl) a where a.grantee = 0)
          from pg_proc p where p.oid = to_regprocedure('public.can_treat_player(uuid)')) then
    raise exception '0164 abgebrochen: can_treat_player hat nicht definer, stable, search_path=public und EXECUTE nur fuer authenticated/service_role. Nichts wurde geaendert.';
  end if;

  -- 3. Regeln: genau die vierzehn fragen die Funktion; genau die fuenfzehn
  -- Regeln ausser SELECT stehen auf den dreizehn Tabellen; jede Regel in public
  -- Zeichen fuer Zeichen wie vorher (0164 aendert keine).
  ist := array(select tablename || '.' || policyname from pg_policies
               where schemaname = 'public' and position('can_treat_player(' in coalesce(qual, '') || coalesce(with_check, '')) > 0);
  if not (ist @> soll_regeln and soll_regeln @> ist) then
    raise exception '0164 abgebrochen: Nicht genau die vierzehn Regeln fragen can_treat_player. Nichts wurde geaendert.';
  end if;
  ist := array(select tablename::text || '.' || policyname::text || ' (' || cmd || ')' from pg_policies
               where schemaname = 'public' and cmd <> 'SELECT' and tablename::text = any (akte));
  if not (ist @> soll_schreib and soll_schreib @> ist) then
    raise exception '0164 abgebrochen: Nicht genau die fuenfzehn Schreibregeln auf den Akte-Tabellen. Unerwartet: %; fehlt: %. Nichts wurde geaendert.',
      coalesce((select string_agg(x, ', ' order by x) from unnest(ist) x where x <> all(soll_schreib)), '-'),
      coalesce((select string_agg(x, ', ' order by x) from unnest(soll_schreib) x where x <> all(ist)), '-');
  end if;
  select string_agg(format('%s.%s (%s)', x.tabelle, x.regel, x.seite), ', ') into abw
  from (
    (select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'erwartet, fehlt' as seite
       from pg_temp.vor_0164_regeln
     except
     select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'erwartet, fehlt'
       from pg_policies where schemaname = 'public')
    union all
    (select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'unerwartet da'
       from pg_policies where schemaname = 'public'
     except
     select tabelle, regel, permissive, rollen, cmd, qual, with_check, 'unerwartet da'
       from pg_temp.vor_0164_regeln)
  ) x;
  if abw is not null then
    raise exception '0164 abgebrochen: Regeln geaendert: %. Nichts wurde geaendert.', abw;
  end if;

  -- 4. Kein Schreibweg an den Regeln vorbei: kein nicht interner Ausloeser auf
  -- den dreizehn Tabellen, keine Funktion in public, die in eine davon schreibt.
  -- Was diese Suche uebersieht (truncate, merge, dynamisches SQL, Namen in
  -- Anfuehrungszeichen, andere Schemata, das TRUNCATE-Recht): Kopf, WAS DIE
  -- SELBSTPRUEFUNG NICHT SIEHT.
  select string_agg(tgrelid::regclass::text || '.' || tgname, ', ') into abw from pg_trigger
  where not tgisinternal and tgrelid in (select c.oid from pg_class c
                                          where c.relnamespace = 'public'::regnamespace and c.relname = any (akte));
  if abw is not null then
    raise exception '0164 abgebrochen: Ausloeser auf den Akte-Tabellen, die keine Migration kennt: %. Nichts wurde geaendert, Ausgabe an Claude.', abw;
  end if;
  select string_agg(p.oid::regprocedure::text, ', ') into abw from pg_proc p
  where p.pronamespace = 'public'::regnamespace
    and p.prosrc ~* ('(insert\s+into|update|delete\s+from)\s+(public\.)?(' || array_to_string(akte, '|') || ')\M');
  if abw is not null then
    raise exception '0164 abgebrochen: Funktionen schreiben in Akte-Tabellen: %. Ob sie ein Weg an den Regeln vorbei sind, klaert HG vorher. Nichts wurde geaendert, Ausgabe an Claude.', abw;
  end if;

  raise notice '0164: Akte schreiben nur Physio, Athletiktrainer und Admin (can_treat_player), Notizen legt weiter an, wer can_coach_player besteht; 14 Regeln fragen can_treat_player, 15 Schreibregeln auf den Akte-Tabellen wie erwartet, alle Regeln unveraendert; Selbstpruefung ohne Abweichung.';
end
$selbst$;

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