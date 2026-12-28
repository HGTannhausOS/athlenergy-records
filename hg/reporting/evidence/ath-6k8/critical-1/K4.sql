-- K4: injury_events bekommt nur die Anlege-Regel aus 0161 zurueck (halb
-- zurueckgenommen). Vorhersage: 3 rot, „OFFEN“: injury_events anlegen als
-- Trainer (profiles.team_id), Athletiktrainer, Admin.
create policy injury_events_insert on public.injury_events for insert with check (public.can_enter_player(player_id));
