-- Gegenprobe ath-pz7.14 Durchgang 2: cmj_insert mit can_view_player statt
-- can_coach_player. Laeuft nur in der Transaktion der Probe (--zusatz),
-- zurueckgerollt. Erwartet: ROT, weil ein Athlet eigene CMJ-Zeilen anlegen darf.
drop policy cmj_insert on public.cmj_tests;
create policy cmj_insert on public.cmj_tests for insert with check (public.can_view_player(player_id));
