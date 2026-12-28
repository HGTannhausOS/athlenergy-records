-- Mutante M4 (ath-a3f): absichtlich falsch, nur in der Transaktion einer Probe.
drop policy injury_notes_update on public.injury_notes;
create policy injury_notes_update on public.injury_notes for update using ( exists ( select 1 from public.injuries i where i.id = injury_notes.injury_id and public.can_treat_player(i.player_id) ) ) with check ( exists ( select 1 from public.injuries i where i.id = injury_notes.injury_id and public.can_treat_player(i.player_id) ) and read_by = (select auth.uid()) );
