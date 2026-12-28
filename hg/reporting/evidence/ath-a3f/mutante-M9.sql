-- Mutante M9 (ath-a3f): absichtlich falsch, nur in der Transaktion einer Probe.
drop policy pain_reports_insert on public.pain_reports;
create policy pain_reports_insert on public.pain_reports for insert with check ( player_id = (select auth.uid()) or public.can_treat_player(player_id) );
