-- 0064, Zeilen 31-34 woertlich (die Schreibregel)
-- SCHREIBEN: Staff, der den Athleten betreut.
create policy injury_events_write on public.injury_events
  for all using ( public.can_coach_player(player_id) )
  with check ( public.can_coach_player(player_id) );
