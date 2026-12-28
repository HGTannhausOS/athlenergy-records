-- Durchgang 2 (ath-a3f): Was kostet die Rollenfrage je Zeile? Zurueckgerollt.
-- Ein Athlet aendert 5 000 eigene Schmerzberichte und legt 5 000 an, mit der
-- neuen Regel (eingespielt), mit der Regel aus 22efd93 (ohne Rolle) und noch
-- einmal mit der neuen. Gelesen: Planknoten InitPlan (loops) und die Zeiten.
begin;
create temp table k_athlet on commit drop as select id from public.profiles where role::text = 'player' order by id limit 1;
insert into public.pain_reports(player_id, report_date, pain)
  select (select id from k_athlet), date '1900-01-01' + g, 1 from generate_series(1, 5000) g;
select set_config('request.jwt.claims', json_build_object('sub', (select id from k_athlet), 'role', 'authenticated')::text, true);

\echo '=== NEU 1'
set local role authenticated;
explain (analyze, costs off, summary on) update public.pain_reports set pain = 2 where report_date < date '1920-01-01';
explain (analyze, costs off, summary on) insert into public.pain_reports(player_id, report_date, pain)
  select (select auth.uid()), date '1930-01-01' + g, 1 from generate_series(1, 5000) g;
reset role;

\echo '=== ALT (22efd93, ohne Rolle)'
drop policy pain_reports_insert on public.pain_reports;
drop policy pain_reports_update on public.pain_reports;
create policy pain_reports_insert on public.pain_reports for insert with check ( player_id = (select auth.uid()) );
create policy pain_reports_update on public.pain_reports for update
  using ( player_id = (select auth.uid()) ) with check ( player_id = (select auth.uid()) );
set local role authenticated;
explain (analyze, costs off, summary on) update public.pain_reports set pain = 3 where report_date < date '1920-01-01';
explain (analyze, costs off, summary on) insert into public.pain_reports(player_id, report_date, pain)
  select (select auth.uid()), date '1950-01-01' + g, 1 from generate_series(1, 5000) g;
reset role;

\echo '=== NEU 2'
drop policy pain_reports_insert on public.pain_reports;
drop policy pain_reports_update on public.pain_reports;
create policy pain_reports_insert on public.pain_reports for insert
  with check ( player_id = (select auth.uid())
               and exists ( select 1 from public.profiles me where me.id = (select auth.uid()) and me.role::text = 'player' ) );
create policy pain_reports_update on public.pain_reports for update
  using ( player_id = (select auth.uid())
          and exists ( select 1 from public.profiles me where me.id = (select auth.uid()) and me.role::text = 'player' ) )
  with check ( player_id = (select auth.uid())
               and exists ( select 1 from public.profiles me where me.id = (select auth.uid()) and me.role::text = 'player' ) );
set local role authenticated;
explain (analyze, costs off, summary on) update public.pain_reports set pain = 4 where report_date < date '1920-01-01';
explain (analyze, costs off, summary on) insert into public.pain_reports(player_id, report_date, pain)
  select (select auth.uid()), date '1970-01-01' + g, 1 from generate_series(1, 5000) g;
reset role;
rollback;
