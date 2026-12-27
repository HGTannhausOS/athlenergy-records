-- 0158-A (1)
select p.role::text as rolle,
       count(distinct st.profile_id) as konten,
       count(*) as zuordnungen,
       case when p.role::text in ('admin', 'athletic_trainer') then 'behaelt'
            else 'verliert' end as planen_ab_0158
from public.staff_teams st
join public.profiles p on p.id = st.profile_id
group by p.role
order by 1;
-- 0158-A (2)
select t.tabelle, count(*) filter (where p.role::text = 'physio') as von_physios
from (
  select 'training_blocks' as tabelle, created_by as autor from public.training_blocks
  union all select 'match_days', created_by from public.match_days
  union all select 'report_notes', updated_by from public.report_notes
  union all select 'report_snapshots', created_by from public.report_snapshots
  union all select 'tracker_uploads', uploaded_by from public.tracker_uploads
  union all select 'tracker_name_map', confirmed_by from public.tracker_name_map
  union all select 'tracker_profiles', confirmed_by from public.tracker_profiles
  union all select 'load_entries', created_by from public.load_entries
) t
left join public.profiles p on p.id = t.autor
group by t.tabelle
order by 1;
-- 0158-C
select
  (select count(*) from pg_policies where schemaname = 'public' and cmd <> 'SELECT'
     and position('can_plan_team(' in coalesce(qual, '') || coalesce(with_check, '')) > 0) as regeln_planen,
  (select string_agg(policyname, ', ' order by policyname) from pg_policies
    where schemaname = 'public' and cmd <> 'SELECT'
      and position('coaches_team(' in coalesce(qual, '') || coalesce(with_check, '')) > 0) as schreibregeln_coaches_team,
  (select position('can_plan_team' in prosrc) > 0 from pg_proc
    where oid = to_regprocedure('public.can_manage_player(uuid)')) as can_manage_player_neu,
  (select position('can_plan_team' in prosrc) > 0 from pg_proc
    where oid = to_regprocedure('public.setze_tageswerte_einrichtung(uuid, boolean, boolean)')) as tageswerte_neu,
  (select string_agg(p.proname || '=' || coalesce(p.proacl::text, 'standard'), '; ' order by p.proname) from pg_proc p
    where p.oid in (to_regprocedure('public.can_plan_team(uuid)'), to_regprocedure('public.can_manage_player(uuid)'),
                    to_regprocedure('public.setze_tageswerte_einrichtung(uuid, boolean, boolean)'))) as rechte;
-- Schritt 1, Zeile 0158
select exists (select 1 from pg_proc where oid = to_regprocedure('public.can_plan_team(uuid)')) as da_0158;
