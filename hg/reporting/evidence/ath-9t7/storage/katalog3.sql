-- Nur lesen: Kandidaten fuer die Rollenprobe (Demodaten)
\pset pager off
select c.player_id, pp.team_id, count(*) as checkins,
       (select count(*) from public.cycle_settings s where s.player_id = c.player_id) as settings,
       (select count(*) from public.cycle_access_grants g where g.player_id = c.player_id) as grants,
       (select string_agg(pr.role::text, ',' order by pr.role::text) from public.staff_teams st join public.profiles pr on pr.id = st.profile_id where st.team_id = pp.team_id) as staff_rollen
from public.cycle_checkins c join public.profiles pp on pp.id = c.player_id
group by c.player_id, pp.team_id order by checkins desc limit 6;
select g.player_id, g.staff_id, pr.role::text, g.category from public.cycle_access_grants g join public.profiles pr on pr.id = g.staff_id;
select role::text, count(*) from public.profiles group by 1 order by 1;
