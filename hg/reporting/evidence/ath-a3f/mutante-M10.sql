-- Mutante M10 (ath-a3f): absichtlich falsch, nur in der Transaktion einer Probe.
drop policy anamnesis_templates_delete on public.anamnesis_templates;
create policy anamnesis_templates_delete on public.anamnesis_templates for delete using ( owner_id = auth.uid() or public.is_strict_admin() );
