-- Mutante M1 (ath-a3f): absichtlich falsch, nur in der Transaktion einer Probe.
drop policy injury_history_select on public.injury_history;
create policy injury_history_select on public.injury_history for select using ( public.can_view_player(player_id) and auth.uid() <> player_id and false );
