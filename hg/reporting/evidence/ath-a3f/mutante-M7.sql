-- Mutante M7 (ath-a3f): absichtlich falsch, nur in der Transaktion einer Probe.
drop policy injuries_insert on public.injuries;
create policy injuries_insert on public.injuries for insert with check ( public.can_treat_player(player_id) );
