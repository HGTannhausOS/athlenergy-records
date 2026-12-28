-- C1: Der Athlet darf seinen Schmerzbericht einem anderen zuschreiben (WITH CHECK offen).
-- Vorhersage: keine Probe in Abschnitt 11 wird rot (Luecke).
drop policy pain_reports_update on public.pain_reports;
create policy pain_reports_update on public.pain_reports for update
  using ( player_id = (select auth.uid()) ) with check ( true );
