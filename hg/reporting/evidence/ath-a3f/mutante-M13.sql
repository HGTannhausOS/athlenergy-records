-- Mutante M13 (ath-a3f): absichtlich falsch, nur in der Transaktion einer Probe.
drop policy anamnesis_records_insert on public.anamnesis_records;
create policy anamnesis_records_insert on public.anamnesis_records for insert with check ( public.can_treat_player(player_id) );
