-- K3: Stammdaten wie Messwerte (Athlet als Ziel UND can_enter_player), also H2
-- halb zurueck. Vorhersage: 4 rot, „OFFEN“: Trainer (profiles.team_id) und
-- Admin je set_player_position und set_player_meta. Gruen bleiben: Trainer
-- ueber staff_teams (can_enter_player falsch), fremder Athletiktrainer,
-- Betreuer als Ziel (kein Athlet).
create or replace function public.can_edit_player_meta(p uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.profiles pl
    where pl.id = p and pl.role::text = 'player'
  ) and public.can_enter_player(p);
$$;
