drop policy training_starts_insert on public.training_starts; create policy training_starts_insert on public.training_starts for insert to authenticated with check (player_id = (select auth.uid()));
