-- Mutante M6a (ath-a3f): absichtlich falsch, nur in der Transaktion einer Probe.
create policy injuries_write on public.injuries for all using ( public.can_treat_player(player_id) ) with check ( public.can_treat_player(player_id) );
