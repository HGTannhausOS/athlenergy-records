select tablename, policyname, cmd from pg_policies
where schemaname = 'public' and cmd <> 'SELECT'
  and tablename in ('anamnesis_records','anamnesis_templates','injuries','injury_history','injury_notes','injury_phases','injury_todos','pain_reports','physio_recommendations','physio_sessions','rehab_goals','rehab_plan_checks','rehab_plan_items','rehab_test_defs','rehab_test_results')
order by 1, 2;
