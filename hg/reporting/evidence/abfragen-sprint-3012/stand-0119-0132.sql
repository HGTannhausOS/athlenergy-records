with f as (
  select p.proname, p.prosecdef as definer, p.prosrc,
         pg_get_function_result(p.oid) as ergebnis
  from pg_proc p join pg_namespace n on n.oid = p.pronamespace
  where n.nspname = 'public'
), c as (
  select table_name || '.' || column_name as spalte
  from information_schema.columns where table_schema = 'public'
)
select nr, da from (values
  ('0119', exists (select 1 from f where proname = 'analytics_attendance' and definer)),
  ('0121', exists (select 1 from f where proname = 'analytics_exercise_best' and definer)),
  ('0122', exists (select 1 from c where spalte = 'profiles.height_cm')
           and exists (select 1 from f where proname = 'set_player_meta')),
  ('0123', exists (select 1 from c where spalte = 'load_entries.duration_min')),
  ('0124', to_regclass('public.data_fixes') is not null),
  ('0125', exists (select 1 from c where spalte = 'profiles.vbg_code')),
  ('0126', exists (select 1 from c where spalte = 'team_load_config.corridor_offset')),
  ('0127', exists (select 1 from f where proname = 'block_week_cells' and ergebnis like '%warmup_count%')),
  ('0128', exists (select 1 from c where spalte = 'daily_loads.not_trained')),
  ('0129', to_regclass('public.cycle_bleeding_items') is not null
           and exists (select 1 from c where spalte = 'cycle_checkin_symptoms.duration')),
  ('0130', exists (select 1 from pg_policies where schemaname = 'public'
                   and policyname = 'cycle_bleeding_items_staff_read')),
  ('0131', exists (select 1 from f where proname = 'analytics_focus_e1rm')),
  ('0132', exists (select 1 from f where proname = 'block_fill_counts' and definer)
           and exists (select 1 from f where proname = 'block_day_fill' and definer))
) as t(nr, da)
order by nr;
