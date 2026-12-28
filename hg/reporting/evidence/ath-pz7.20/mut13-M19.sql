drop policy training_starts_select on public.training_starts; create policy training_starts_select on public.training_starts for select to authenticated using (player_id = (select auth.uid()));
