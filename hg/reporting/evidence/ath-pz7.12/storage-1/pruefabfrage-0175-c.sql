select
  to_regprocedure('public.gruppen_tage_setzen(uuid, integer[], jsonb, jsonb, integer)') is not null as funktion_da,
  coalesce((select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) = '6368c0e5b6418dcd2acbb9e04707ec0c'
            from pg_proc where oid = to_regprocedure('public.gruppen_tage_setzen(uuid, integer[], jsonb, jsonb, integer)')), false) as rumpf_wie_repo,
  coalesce(has_function_privilege('authenticated', to_regprocedure('public.gruppen_tage_setzen(uuid, integer[], jsonb, jsonb, integer)'), 'execute'), false) as authenticated_darf,
  coalesce(has_function_privilege('anon', to_regprocedure('public.gruppen_tage_setzen(uuid, integer[], jsonb, jsonb, integer)'), 'execute'), true) as anon_darf,
  coalesce(has_function_privilege('service_role', to_regprocedure('public.gruppen_tage_setzen(uuid, integer[], jsonb, jsonb, integer)'), 'execute'), true) as dienstschluessel_darf,
  exists (select 1 from pg_policies where schemaname = 'public' and tablename = 'group_members' and policyname = 'gm_write'
          and position('pl.active' in with_check) > 0 and position('can_plan_team(' in qual) > 0 and position('active' in qual) = 0) as gm_write_prueft_spieler;
