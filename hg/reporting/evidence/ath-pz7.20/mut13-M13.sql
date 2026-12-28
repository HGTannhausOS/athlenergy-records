grant select on public.training_starts to anon; create policy zz_anon on public.training_starts for select to anon using (true);
