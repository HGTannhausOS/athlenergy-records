-- K6 (critical Runde 2): Aenderungsregel auf daily_loads mit USING (true) und
-- einer engeren WITH CHECK (can_view_player). Die Probezeile eines Athleten,
-- den das Konto sieht, ist damit aenderbar (mit WHERE: 1 Zeile). Ohne WHERE
-- trifft der Satz auch Zeilen, die die Pruefung nicht bestehen, und bricht als
-- ganzer mit „new row violates row-level security policy“ ab.
-- Vorhersage: „daily_loads aendern (ohne WHERE)“ bleibt bei Physio und
-- Trainer (staff_teams) GRUEN (Fehler -> "gesperrt"), obwohl die Zeile offen
-- ist. Beim fremden Athletiktrainer gruen zu Recht (er sieht die Zeile nicht).
create policy zz_k6_update on public.daily_loads for update using (true) with check (public.can_view_player(player_id));
