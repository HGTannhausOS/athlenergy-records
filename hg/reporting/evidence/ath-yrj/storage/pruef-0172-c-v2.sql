select
  exists (select 1 from pg_trigger where tgname = 'cycle_freigaben_deaktiviert' and tgrelid = 'public.profiles'::regclass and tgenabled = 'O') as ausloeser_da,
  coalesce((select prosecdef from pg_proc where oid = to_regprocedure('public.cycle_freigaben_deaktiviert()')), false) as definer,
  coalesce(has_function_privilege('authenticated', to_regprocedure('public.cycle_freigaben_deaktiviert()'), 'execute'), true) as authenticated_darf_aufrufen,
  exists (select 1 from pg_constraint where conname = 'cycle_access_log_action_check' and position('auto_revoke_deactivated' in pg_get_constraintdef(oid)) > 0) as pruefregel_neu,
  (select count(*) from public.cycle_access_grants g join public.profiles p on p.id = g.player_id where p.active = false) as freigaben_deaktivierter_athletinnen,
  (select count(*) from public.cycle_access_grants g join public.profiles p on p.id = g.staff_id where p.active = false) as freigaben_an_deaktivierte_betreuer,
  (select count(*) from public.cycle_settings s join public.profiles p on p.id = s.player_id where p.active = false and s.vbg_export_ok) as vbg_deaktivierter,
  (select count(*) from public.cycle_access_log where action = 'auto_revoke_deactivated') as protokoll,
  coalesce((select position('g.staff_id = new.id' in prosrc) > 0 from pg_proc where oid = to_regprocedure('public.cycle_freigaben_deaktiviert()')), false) as betreuerseite;
