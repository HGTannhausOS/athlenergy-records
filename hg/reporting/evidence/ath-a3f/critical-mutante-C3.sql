-- C3: Loeschregel fuer jeden auf den sieben Tabellen ohne Loeschweg (Tabellenrecht bleibt entzogen).
-- Vorhersage: keine Probe in Abschnitt 11 wird rot; die Loesch-Angriffe dort messen nur das Tabellenrecht.
create policy zz_c3_injuries_delete on public.injuries for delete using (true);
create policy zz_c3_phases_delete on public.injury_phases for delete using (true);
create policy zz_c3_anamnesis_delete on public.anamnesis_records for delete using (true);
create policy zz_c3_recos_delete on public.physio_recommendations for delete using (true);
create policy zz_c3_pain_delete on public.pain_reports for delete using (true);
create policy zz_c3_checks_delete on public.rehab_plan_checks for delete using (true);
create policy zz_c3_notes_delete on public.injury_notes for delete using (true);
