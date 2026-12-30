\pset pager off
select v.pruefung, v.ist, v.soll, v.ist is not distinct from v.soll as ok
from (values
  ('0134 Spalten Gewicht je Seite',
     (select count(*) from information_schema.columns where table_schema = 'public' and table_name = 'training_logs' and column_name in ('weight_left', 'weight_right'))::text, '2'),
  ('0135 Spalte Uhrzeit Trainingstag',
     (select count(*) from information_schema.columns where table_schema = 'public' and table_name = 'training_days' and column_name = 'start_time')::text, '1'),
  ('0135 Regeln der Absagen',
     (select count(*) from pg_policies where schemaname = 'public' and tablename = 'training_absences')::text, '3'),
  ('0135 Absagen: angemeldete Nutzer duerfen lesen',
     (select has_table_privilege('authenticated', c.oid, 'select')::text
        from pg_class c where c.oid = to_regclass('public.training_absences')), 'true'),
  ('0135 Spieltage: Athleten der Mannschaft lesen',
     (select count(*) from pg_policies where schemaname = 'public' and tablename = 'match_days' and policyname = 'match_days_select' and position('''player''' in qual) > 0)::text, '1'),
  ('0136 Standardwerte AUS',
     (select string_agg(column_name || '=' || column_default, ', ' order by column_name) from information_schema.columns
        where table_schema = 'public' and ((table_name = 'profiles' and column_name in ('collect_acwr', 'show_acwr'))
                                        or (table_name = 'monitoring_config' and column_name = 'acwr_player_entry'))),
     'acwr_player_entry=false, collect_acwr=false, show_acwr=false'),
  ('0142 handle_new_user nicht aufrufbar',
     (select has_function_privilege('authenticated', p.oid, 'execute')::text from pg_proc p
        where p.pronamespace = 'public'::regnamespace and p.proname = 'handle_new_user'), 'false'),
  ('0145/0146/0147/0151 Funktionen: definer, authenticated ja, anon nein',
     (select count(*) from pg_proc p where p.pronamespace = 'public'::regnamespace
        and p.proname in ('athlet_uebungen', 'athlet_uebung_saetze', 'athlet_belastung', 'athlet_gps_tag', 'setze_tageswerte_einrichtung')
        and p.prosecdef and has_function_privilege('authenticated', p.oid, 'execute') and not has_function_privilege('anon', p.oid, 'execute'))::text, '5'),
  ('0147 Spalte Schalter GPS',
     (select count(*) from information_schema.columns where table_schema = 'public' and table_name = 'monitoring_config' and column_name = 'athlete_gps_visible')::text, '1'),
  ('0148 Regel Profile da, ohne Freunde',
     (select count(*)::text || '/' || count(*) filter (where position('are_friends' in qual) > 0)::text from pg_policies
        where schemaname = 'public' and tablename = 'profiles' and cmd = 'SELECT'), '1/0'),
  ('0149 Spalten Hersteller',
     (select count(*) from information_schema.columns where table_schema = 'public' and table_name = 'diagnostics' and column_name in ('equipment_1_vendor', 'equipment_2_vendor'))::text, '2'),
  ('0150 Spalten Richtungswechsel',
     (select count(*) from information_schema.columns where table_schema = 'public' and table_name = 'diagnostics'
        and column_name in ('cod_505_left', 'cod_505_right', 'pro_agility_left', 'pro_agility_right', 't_test', 'illinois'))::text, '6'),
  ('0151 Spalte RPE verdeckt',
     (select count(*) from information_schema.columns where table_schema = 'public' and table_name = 'monitoring_config' and column_name = 'rpe_verdeckt')::text, '1'),
  ('0152 neue Spalten',
     (select count(*) from information_schema.columns where table_schema = 'public'
        and ((table_name = 'load_entries' and column_name = 'session_no')
          or (table_name = 'monitoring_config' and column_name in ('gps_referenz_ab', 'gps_min_minuten', 'gps_aufwaermen_zaehlen', 'gps_ersatz_referenz', 'gps_einstellung_geaendert_am', 'gps_einstellung_geaendert_von'))
          or (table_name = 'tracker_uploads' and column_name = 'system')))::text, '8'),
  ('0152 GPS-Schluessel',
     (select string_agg(conname, ', ' order by conname) from pg_constraint where conrelid = 'public.load_entries'::regclass and contype = 'u'),
     'load_entries_tag_einheit_kennzahl'),
  ('0152 athlet_gps_tag liefert die Einheit',
     (select count(*) from pg_proc p where p.pronamespace = 'public'::regnamespace and p.proname = 'athlet_gps_tag' and position('session_no' in p.prosrc) > 0)::text, '1'),
  ('0156 heute in Berliner Zeit, kein current_date',
     (select count(*) from pg_proc p where p.pronamespace = 'public'::regnamespace and p.proname in ('athlet_belastung', 'set_player_meta')
        and position('Europe/Berlin' in p.prosrc) > 0 and position('current_date' in p.prosrc) = 0)::text, '2'),
  ('0167 sieben Schluessel am Ende geprueft / Zyklus-Protokoll: authenticated aendert, loescht, leert / anon fuehrt ist_betreuerkonto aus',
     concat_ws('/', (select count(*) from pg_constraint where contype = 'f' and confdeltype = 'a' and condeferrable and condeferred and conname in ('injury_notes_author_id_fkey', 'akte_access_log_actor_id_fkey', 'cycle_access_log_staff_id_fkey', 'vbg_export_log_actor_id_fkey', 'physio_appointments_physio_id_fkey', 'anamnesis_records_template_id_fkey', 'rehab_test_results_test_def_id_fkey'))::text,
               has_table_privilege('authenticated', 'public.cycle_access_log', 'update,delete,truncate')::text,
               coalesce(has_function_privilege('anon', to_regprocedure('public.ist_betreuerkonto(uuid)'), 'execute'), true)::text),
     '7/false/false'),
  ('0171 cycle_can_see: authenticated ja / service_role ja / anon nein / PUBLIC in der Rechteliste',
     (select concat_ws('/', has_function_privilege('authenticated', p.oid, 'execute')::text,
               has_function_privilege('service_role', p.oid, 'execute')::text,
               has_function_privilege('anon', p.oid, 'execute')::text,
               exists (select 1 from aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a where a.grantee = 0)::text)
        from pg_proc p where p.oid = to_regprocedure('public.cycle_can_see(uuid, text)')),
     'true/true/false/false'),
  ('0162 training_starts: Zeilenschutz, 4 Regeln, Ausloeser; authenticated vier Rechte, anon keins; Loeschfunktion nur fuer postgres',
     (select concat_ws('/', c.relrowsecurity::text,
               (select count(*) from pg_policies pp where pp.schemaname = 'public' and pp.tablename = 'training_starts')::text,
               (select count(*) from pg_trigger t where t.tgrelid = c.oid and t.tgname = 'training_starts_tag')::text,
               (has_table_privilege('authenticated', c.oid, 'select') and has_table_privilege('authenticated', c.oid, 'insert')
                and has_table_privilege('authenticated', c.oid, 'update') and has_table_privilege('authenticated', c.oid, 'delete'))::text,
               has_table_privilege('authenticated', c.oid, 'truncate')::text,
               has_table_privilege('anon', c.oid, 'select,insert,update,delete,truncate')::text,
               (to_regprocedure('public.training_starts_loeschen()') is not null)::text,
               coalesce((select has_function_privilege('anon', f.oid, 'execute') or has_function_privilege('authenticated', f.oid, 'execute')
                                or has_function_privilege('service_role', f.oid, 'execute')
                           from pg_proc f where f.oid = to_regprocedure('public.training_starts_loeschen()')), false)::text)
        from pg_class c where c.oid = to_regclass('public.training_starts')),
     'true/4/1/true/false/false/true/false')
) as v(pruefung, ist, soll);
