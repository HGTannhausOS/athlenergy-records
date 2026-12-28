-- P9 und Rolle: Wer ausser dem Athleten legt Schmerzbericht/Reha-Haken an, und was sieht der Behandelnde?
-- T = Trainer, B = Athlet mit offener Verletzung d932... in T's Mannschaft. Alles zurueckgerollt.
\set ON_ERROR_STOP off
begin;
set local role authenticated;
-- 1) Trainer liest die Verletzung von B (Kennung bekannt?)
select set_config('request.jwt.claims', '{"sub":"6b4fa780-2190-4e49-b045-cbee3ece701e","role":"authenticated"}', true);
select 'T liest Verletzung B' as probe, count(*) from public.injuries where id = 'd932e0e0-2a43-4c69-a202-c1b9e665a136';
-- 2) Trainer haengt Reha-Haken und Schmerzbericht als er selbst an B's Verletzung
insert into public.rehab_plan_checks (injury_id, player_id, check_date)
  values ('d932e0e0-2a43-4c69-a202-c1b9e665a136', '6b4fa780-2190-4e49-b045-cbee3ece701e', current_date - 1),
         ('d932e0e0-2a43-4c69-a202-c1b9e665a136', '6b4fa780-2190-4e49-b045-cbee3ece701e', current_date - 2),
         ('d932e0e0-2a43-4c69-a202-c1b9e665a136', '6b4fa780-2190-4e49-b045-cbee3ece701e', current_date - 3)
  returning 'T Haken angelegt' as probe, check_date;
insert into public.pain_reports (player_id, injury_id, report_date, pain)
  values ('6b4fa780-2190-4e49-b045-cbee3ece701e', 'd932e0e0-2a43-4c69-a202-c1b9e665a136', current_date, 9)
  returning 'T Schmerz angelegt' as probe, report_date;
-- 3) Was der Athletiktrainer im Briefing sieht (briefing/load.ts:479: nur injury_id)
select set_config('request.jwt.claims', '{"sub":"1dcdaafe-97dc-4675-9543-41c07315019d","role":"authenticated"}', true);
select 'AT Briefing-Abfrage Haken an Verletzung B' as probe, count(*) filter (where player_id = '6b4fa780-2190-4e49-b045-cbee3ece701e') as vom_trainer, count(*) as alle
  from public.rehab_plan_checks where injury_id = 'd932e0e0-2a43-4c69-a202-c1b9e665a136' and check_date >= current_date - 13;
-- akteData.ts:233 Schmerz nach player_id = B
select 'AT Akte-Abfrage Schmerz von B' as probe, count(*) filter (where report_date = current_date and pain = 9) as fremd_heute
  from public.pain_reports where player_id = 'ea79727f-4356-4e6f-a072-30ec9d17075c';
-- Physio dasselbe
select set_config('request.jwt.claims', '{"sub":"6627ac52-58f5-4679-b984-3381dcd59f78","role":"authenticated"}', true);
select 'PH Briefing-Abfrage Haken an Verletzung B' as probe, count(*) filter (where player_id = '6b4fa780-2190-4e49-b045-cbee3ece701e') as vom_trainer, count(*) as alle
  from public.rehab_plan_checks where injury_id = 'd932e0e0-2a43-4c69-a202-c1b9e665a136' and check_date >= current_date - 13;
rollback;
