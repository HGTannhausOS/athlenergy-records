-- Sammelabfrage 28.12.2026: liest nur, zeigt nur Anzahlen, keine Namen und keine Werte.
select * from (
  select 1 as nr, 'Zuordnungen je Rolle: ' || p.role::text as frage, count(distinct st.profile_id) || ' Konten, ' || count(*) || ' Zuordnungen' as ergebnis
  from public.staff_teams st join public.profiles p on p.id = st.profile_id group by p.role
  union all
  select 2, 'Trainer mit Zuordnung: ' || case when p.team_id is null then 'ohne eigene Mannschaft' when st.team_id = p.team_id then 'eigene Mannschaft' else 'andere Mannschaft' end,
         count(distinct p.id) || ' Konten'
  from public.staff_teams st join public.profiles p on p.id = st.profile_id where p.role::text = 'trainer' group by 2
  union all
  select 3, 'Athletiktrainer mit eigener Mannschaft, aber ohne Zuordnung dorthin', count(*) || ' Konten'
  from public.profiles p where p.role::text = 'athletic_trainer' and p.team_id is not null
    and not exists (select 1 from public.staff_teams s where s.profile_id = p.id and s.team_id = p.team_id)
  union all
  select 4, 'Verletzungsereignisse', count(*)::text from public.injury_events
  union all
  select 5, 'Einheiten mit Anstrengung, aber ohne Dauer', count(*)::text from public.training_sessions where session_rpe is not null and (duration_min is null or duration_min <= 0)
  union all
  select 6, 'Einheiten doppelt (gleicher Tag, gleiches Datum)', count(*)::text from (select 1 from public.training_sessions group by day_id, log_date having count(*) > 1) d
  union all
  select 7, 'Akte-Notizen von Rolle ' || coalesce(a.role::text, '(kein Autor)'), count(*)::text
  from public.injury_notes n left join public.profiles a on a.id = n.author_id where a.role is null or a.role::text not in ('physio', 'athletic_trainer', 'admin') group by a.role
  union all
  select 8, 'Verletzungen angelegt von Rolle ' || coalesce(a.role::text, '(kein Autor)'), count(*)::text
  from public.injuries i left join public.profiles a on a.id = i.created_by where a.role is null or a.role::text not in ('physio', 'athletic_trainer', 'admin') group by a.role
  union all
  select 9, 'Rechte auf can_manage_player', coalesce((select proacl::text from pg_proc where oid = to_regprocedure('public.can_manage_player(uuid)')), 'standard')
  union all
  select 10, 'Standardrechte (' || d.defaclobjtype::text || ', ' || pg_get_userbyid(d.defaclrole) || ')', d.defaclacl::text
  from pg_default_acl d join pg_namespace n on n.oid = d.defaclnamespace where n.nspname = 'public'
  union all
  select 11, 'pg_cron angeboten (installiert: ' || coalesce((select installed_version from pg_available_extensions where name = 'pg_cron'), 'nein') || ')',
         (select count(*) from pg_available_extensions where name = 'pg_cron')::text
) x order by nr, frage;
