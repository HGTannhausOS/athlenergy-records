-- P9 als Athlet: A (Mannschaftskamerad von B) kennt B's Verletzungskennung nur, wenn eine Leseregel sie zeigt.
-- 1) Was A an fremden Verletzungskennungen lesen kann; 2) Wirkung eines Hakens an B's Verletzung. Zurueckgerollt.
\set ON_ERROR_STOP off
begin;
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"018dbe49-f316-472a-b075-a5a4c8d70592","role":"authenticated"}', true);
select 'A sieht fremde Kennungen' as probe,
  (select count(*) from public.injuries where player_id <> '018dbe49-f316-472a-b075-a5a4c8d70592') as injuries,
  (select count(*) from public.pain_reports where player_id <> '018dbe49-f316-472a-b075-a5a4c8d70592') as pain,
  (select count(*) from public.rehab_plan_checks where player_id <> '018dbe49-f316-472a-b075-a5a4c8d70592') as checks,
  (select count(*) from public.physio_recommendations where player_id <> '018dbe49-f316-472a-b075-a5a4c8d70592') as recos,
  (select count(*) from public.rehab_plan_items) as items_alle,
  (select count(*) from public.anamnesis_records) as anamnese,
  (select count(*) from public.injury_notes) as notes;
insert into public.rehab_plan_checks (injury_id, player_id, check_date)
  values ('d932e0e0-2a43-4c69-a202-c1b9e665a136', '018dbe49-f316-472a-b075-a5a4c8d70592', current_date - 1)
  returning 'A Haken an B angelegt' as probe;
insert into public.pain_reports (player_id, injury_id, report_date, pain)
  values ('018dbe49-f316-472a-b075-a5a4c8d70592', null, current_date, 7), ('018dbe49-f316-472a-b075-a5a4c8d70592', null, current_date, 8)
  returning 'A Schmerz ohne Verletzung, zweimal am selben Tag' as probe;
select set_config('request.jwt.claims', '{"sub":"1dcdaafe-97dc-4675-9543-41c07315019d","role":"authenticated"}', true);
select 'AT Briefing-Abfrage Haken an Verletzung B' as probe, count(*) filter (where player_id = '018dbe49-f316-472a-b075-a5a4c8d70592') as von_A, count(*) as alle
  from public.rehab_plan_checks where injury_id = 'd932e0e0-2a43-4c69-a202-c1b9e665a136' and check_date >= current_date - 13;
select 'AT Akte A: Schmerz heute' as probe, count(*) from public.pain_reports where player_id = '018dbe49-f316-472a-b075-a5a4c8d70592' and report_date = current_date;
rollback;
