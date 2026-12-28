-- Mutante M12 (ath-a3f): absichtlich falsch, nur in der Transaktion einer Probe.
drop policy rehab_plan_checks_insert on public.rehab_plan_checks;
create policy rehab_plan_checks_insert on public.rehab_plan_checks for insert with check ( true );
