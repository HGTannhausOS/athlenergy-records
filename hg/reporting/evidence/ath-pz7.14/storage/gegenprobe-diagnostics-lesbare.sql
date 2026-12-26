-- Gegenprobe ath-pz7.14 Durchgang 2: diagnostics ueber lesbare_spieler() statt
-- lesbare_spieler_kraft(). Laeuft nur in der Transaktion der Probe (--zusatz),
-- zurueckgerollt. Erwartet: ROT, weil freund_an die Zeilen von ziel1 verliert.
drop policy diagnostics_select on public.diagnostics;
create policy diagnostics_select on public.diagnostics for select using (
  player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
);
