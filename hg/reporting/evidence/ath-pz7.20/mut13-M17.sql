drop policy training_starts_delete on public.training_starts; create policy training_starts_delete on public.training_starts for delete to authenticated using (false);
