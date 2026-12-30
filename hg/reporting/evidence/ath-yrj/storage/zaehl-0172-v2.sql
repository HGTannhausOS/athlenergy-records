with f as (
  select g.player_id, g.staff_id, a.active as athletin_aktiv, b.active as betreuer_aktiv
  from public.cycle_access_grants g
  join public.profiles a on a.id = g.player_id
  join public.profiles b on b.id = g.staff_id
)
select 'zyklus_freigaben' as was,
       count(*) filter (where not athletin_aktiv or not betreuer_aktiv) as werden_beendet,
       count(*) filter (where athletin_aktiv and betreuer_aktiv)         as bleiben
from f
union all
select 'davon_athletin_deaktiviert',
       count(*) filter (where not athletin_aktiv), null
from f
union all
select 'davon_athletin_aktiv_betreuer_deaktiviert',
       count(*) filter (where athletin_aktiv and not betreuer_aktiv), null
from f
union all
select 'aktive_athletinnen_die_freigaben_verlieren',
       count(distinct player_id) filter (where athletin_aktiv and not betreuer_aktiv), null
from f
union all
select 'deaktivierte_betreuer_mit_freigaben',
       count(distinct staff_id) filter (where not betreuer_aktiv), null
from f
union all
select 'deaktivierte_athletinnen_mit_freigabe', count(*), null
from public.profiles p
where p.active = false
  and (exists (select 1 from public.cycle_access_grants g where g.player_id = p.id)
       or exists (select 1 from public.cycle_settings s where s.player_id = p.id and s.vbg_export_ok))
union all
select 'vbg_freigaben',
       count(*) filter (where p.active = false),
       count(*) filter (where p.active)
from public.cycle_settings s
join public.profiles p on p.id = s.player_id
where s.vbg_export_ok
union all
select 'protokoll_auto_revoke_deactivated', count(*), null
from public.cycle_access_log
where action = 'auto_revoke_deactivated';
