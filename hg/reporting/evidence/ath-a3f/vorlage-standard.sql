-- Admin legt ueber die Schnittstelle eine Standardvorlage an; kann er sie danach aendern oder loeschen? Zurueckgerollt.
\set ON_ERROR_STOP off
begin;
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"4cf76d73-4678-4daf-ade9-c1d1896da83b","role":"authenticated"}', true);
insert into public.anamnesis_templates (id, owner_id, name, schema, is_standard)
  values ('00000000-0000-0000-0000-0000c1a3f001', null, 'Probe-Standard', '[]', true);
update public.anamnesis_templates set name = 'Probe-geaendert' where id = '00000000-0000-0000-0000-0000c1a3f001';
delete from public.anamnesis_templates where id = '00000000-0000-0000-0000-0000c1a3f001';
-- Physio sieht sie als Standard
select set_config('request.jwt.claims', '{"sub":"6627ac52-58f5-4679-b984-3381dcd59f78","role":"authenticated"}', true);
select 'Physio sieht Probe-Standard' as probe, count(*) from public.anamnesis_templates where id = '00000000-0000-0000-0000-0000c1a3f001';
rollback;
