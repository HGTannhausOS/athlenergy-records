-- ath-pz7.14 Durchgang 3: Welche Spieler haben Zeilen in den Tabellen der neuen Angriffsproben?
-- Nur lesend. Spalten: Mannschaft, Spieler, davon ohne Zeilen je Tabelle.
begin read only;
select t.name as mannschaft, count(*) as spieler,
  count(*) filter (where not exists (select 1 from diagnostics x where x.player_id = p.id)) as ohne_diag,
  count(*) filter (where not exists (select 1 from training_sessions x where x.player_id = p.id)) as ohne_sessions,
  count(*) filter (where not exists (select 1 from cmj_tests x where x.player_id = p.id)) as ohne_cmj,
  count(*) filter (where not exists (select 1 from submax_hr_tests x where x.player_id = p.id)) as ohne_submax,
  count(*) filter (where not exists (select 1 from load_entries x where x.player_id = p.id)) as ohne_load,
  count(*) filter (where not exists (select 1 from wellness_entries x where x.player_id = p.id)) as ohne_wellness,
  count(*) filter (where not exists (select 1 from hrv_entries x where x.player_id = p.id)) as ohne_hrv,
  count(*) filter (where not exists (select 1 from daily_loads x where x.player_id = p.id)) as ohne_daily,
  bool_or(exists (select 1 from staff_teams st join profiles a on a.id = st.profile_id where a.role::text = 'athletic_trainer' and st.team_id = p.team_id)) as at_betreut,
  bool_or(exists (select 1 from profiles tr where tr.role::text = 'trainer' and tr.team_id = p.team_id)) as trainer_team
from profiles p left join teams t on t.id = p.team_id
where p.role::text = 'player'
group by t.name order by t.name;
select status, count(*) from friendships group by status;
select count(*) as profile, count(*) filter (where role::text <> 'player') as betreuer, count(distinct team_id) as mannschaften from public.profiles;
rollback;
