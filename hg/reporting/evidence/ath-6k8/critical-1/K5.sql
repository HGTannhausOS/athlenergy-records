-- K5: Aendern- und Loeschregel auf daily_loads fuer JEDEN (using true). Zeigt,
-- welche aendern/loeschen-Proben die Schreibregel messen und welche nur die
-- Leseregel. Vorhersage: 4 rot, „OFFEN“: daily_loads aendern und loeschen als
-- Physio und als Trainer (staff_teams, andere Mannschaft) – beide lesen die
-- Zeile. GRUEN trotz offener Regel: „Athletiktrainer einer anderen Mannschaft:
-- daily_loads aendern/loeschen“, weil lesbare_spieler() ihm die Zeile nicht
-- zeigt.
create policy zz_k5_update on public.daily_loads for update using (true) with check (true);
create policy zz_k5_delete on public.daily_loads for delete using (true);
