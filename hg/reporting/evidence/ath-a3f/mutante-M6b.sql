-- Mutante M6b (ath-a3f): absichtlich falsch, nur in der Transaktion einer Probe.
create policy physio_sessions_write on public.physio_sessions for all
  using ( exists ( select 1 from public.injuries i where i.id = injury_id and public.can_treat_player(i.player_id) ) )
  with check ( exists ( select 1 from public.injuries i where i.id = injury_id and public.can_treat_player(i.player_id) ) );
