-- C5 (critical Runde 2, eigene): Haken-Aenderungsregel bindet im WITH CHECK nur noch die Rolle, nicht mehr player_id.
-- Ein Athlet kann seinen Haken einem anderen zuschreiben.
-- Vorhersage: genau 1 rote Probe in Abschnitt 11:
--   "Athlet ohne Zuordnung: eigene Zeile in rehab_plan_checks pB zuschreiben".
drop policy rehab_plan_checks_update on public.rehab_plan_checks;
create policy rehab_plan_checks_update on public.rehab_plan_checks for update
  using ( player_id = (select auth.uid())
          and exists ( select 1 from public.profiles me where me.id = (select auth.uid()) and me.role::text = 'player' ) )
  with check ( exists ( select 1 from public.profiles me where me.id = (select auth.uid()) and me.role::text = 'player' ) );
