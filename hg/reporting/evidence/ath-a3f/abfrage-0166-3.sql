select x.tabelle, s.role::text as rolle_subjekt,
       (s.role::text = 'admin' or (s.role::text in ('physio', 'athletic_trainer')
          and exists (select 1 from public.staff_teams st where st.profile_id = s.id and st.team_id = s.team_id))) as kann_sich_selbst_behandeln,
       count(*) as eintraege
from (
  select 'injuries' as tabelle, player_id as subjekt from public.injuries
  union all select 'pain_reports', player_id from public.pain_reports
  union all select 'anamnesis_records', player_id from public.anamnesis_records
  union all select 'injury_history', player_id from public.injury_history
  union all select 'rehab_plan_checks', player_id from public.rehab_plan_checks
  union all select 'physio_recommendations', player_id from public.physio_recommendations
  union all select 'physio_sessions', i.player_id from public.physio_sessions c join public.injuries i on i.id = c.injury_id
  union all select 'injury_notes', i.player_id from public.injury_notes c join public.injuries i on i.id = c.injury_id
  union all select 'injury_phases', i.player_id from public.injury_phases c join public.injuries i on i.id = c.injury_id
  union all select 'rehab_test_results', i.player_id from public.rehab_test_results c join public.injuries i on i.id = c.injury_id
  union all select 'rehab_plan_items', i.player_id from public.rehab_plan_items c join public.injuries i on i.id = c.injury_id
  union all select 'injury_todos', i.player_id from public.injury_todos c join public.injuries i on i.id = c.injury_id
  union all select 'rehab_goals', i.player_id from public.rehab_goals c join public.injuries i on i.id = c.injury_id
) x
join public.profiles s on s.id = x.subjekt
where s.role::text <> 'player'
group by 1, 2, 3
union all
select 'pain_reports (alle)', '-', null, count(*) from public.pain_reports
union all
select 'rehab_plan_checks (alle)', '-', null, count(*) from public.rehab_plan_checks
union all
select 'Standardvorlagen Anamnese / Boegen daran', '-', null,
       (select count(*) from public.anamnesis_templates where is_standard) * 100000
       + (select count(*) from public.anamnesis_records r join public.anamnesis_templates t on t.id = r.template_id where t.is_standard)
union all
select 'Standardtests / Ergebnisse daran', '-', null,
       (select count(*) from public.rehab_test_defs where is_standard) * 100000
       + (select count(*) from public.rehab_test_results r join public.rehab_test_defs d on d.id = r.test_def_id where d.is_standard)
order by 1, 2;
