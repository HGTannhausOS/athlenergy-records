-- C6 (critical Runde 2, eigene): Schmerzbericht-Anlegeregel fragt "kein Betreuer mit staff_teams-Zeile"
-- statt "Rolle player" (eine naheliegende falsche Uebersetzung von "nur Athleten").
-- Vorhersage: genau 2 rote Proben in Abschnitt 11 (Trainer und Admin haben keine staff_teams-Zeile):
--   "Trainer: Schmerzbericht fuer sich an der Verletzung von pA anlegen"
--   "Admin: Schmerzbericht fuer sich an der Verletzung von pA anlegen"
drop policy pain_reports_insert on public.pain_reports;
create policy pain_reports_insert on public.pain_reports for insert
  with check ( player_id = (select auth.uid())
               and not exists ( select 1 from public.staff_teams s where s.profile_id = (select auth.uid()) ) );
