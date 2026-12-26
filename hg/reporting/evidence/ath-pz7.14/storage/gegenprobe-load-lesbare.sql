-- Gegenprobe ath-pz7.14, Durchgang 1: load_entries ueber lesbare_spieler()
-- statt can_coach_player. Laeuft nur in der Transaktion der Probe und wird mit
-- ihr zurueckgerollt. Erwartet: ROT, weil der Athlet seine eigenen Rohdaten sieht.
drop policy load_entries_select on public.load_entries;
create policy load_entries_select on public.load_entries for select using (
  player_id in (select public.lesbare_spieler())
);
