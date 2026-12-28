-- Liest nur; aendert nichts. Kennungen fuer die Proben (Demodaten).
\pset pager off
select p.role, p.id,
  (select count(*) from public.staff_teams s where s.profile_id = p.id) as staff_teams,
  (select count(*) from public.consent_records c where c.profile_id = p.id) as einwilligungen,
  (p.consent_accepted_at is not null) as hat_zustimmung
from public.profiles p where p.role <> 'player' order by p.role;

select pg_typeof(role) as typ_role from public.profiles limit 1;

-- eine Verletzung, deren Spieler beide sehen duerfen (Physio und Athletiktrainer)
select i.id as injury_id, i.player_id,
  (select count(*) from public.akte_access_log) as log_zeilen
from public.injuries i
order by i.created_at limit 1;
