begin;
-- Physio B fuellt einen Bogen und ein Testergebnis nach Vorlagen von A aus; dann wird das Konto von A geloescht (wie deleteAccount: auth.users).
insert into auth.users (id, email) values ('00000000-0000-4000-8000-0000000000a1','kaskade-a@example.invalid');
insert into public.profiles (id, name, username, role) values ('00000000-0000-4000-8000-0000000000a1','Kaskade A','kaskade_a','physio') on conflict (id) do update set role='physio';
insert into public.anamnesis_templates (id, owner_id, name, is_standard, schema) values ('00000000-0000-4000-8000-0000000000b1','00000000-0000-4000-8000-0000000000a1','T',false,'[]');
insert into public.rehab_test_defs (id, owner_id, name, is_standard, unit, criterion_type) select '00000000-0000-4000-8000-0000000000c1','00000000-0000-4000-8000-0000000000a1','D',false,unit,criterion_type from public.rehab_test_defs where is_standard limit 1;
insert into public.anamnesis_records (player_id, injury_id, template_id, filled_by) select i.player_id,i.id,'00000000-0000-4000-8000-0000000000b1',(select id from public.profiles where role='physio' and username<>'kaskade_a' limit 1) from public.injuries i limit 1;
insert into public.rehab_test_results (injury_id, test_def_id, created_by) select i.id,'00000000-0000-4000-8000-0000000000c1',(select id from public.profiles where role='physio' and username<>'kaskade_a' limit 1) from public.injuries i limit 1;
select 'vorher', (select count(*) from public.anamnesis_records where template_id='00000000-0000-4000-8000-0000000000b1'), (select count(*) from public.rehab_test_results where test_def_id='00000000-0000-4000-8000-0000000000c1');
delete from auth.users where id='00000000-0000-4000-8000-0000000000a1';
select 'nachher', (select count(*) from public.anamnesis_records where template_id='00000000-0000-4000-8000-0000000000b1'), (select count(*) from public.rehab_test_results where test_def_id='00000000-0000-4000-8000-0000000000c1');
rollback;
