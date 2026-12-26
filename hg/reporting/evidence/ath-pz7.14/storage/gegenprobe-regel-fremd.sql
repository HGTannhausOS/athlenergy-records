-- Gegenprobe ath-pz7.14 Durchgang 2: eine der neun Regeln mit fremder Bedingung.
-- Laeuft nur vor der Migration in derselben Transaktion (lauf.mjs vorab), rollback.
-- Erwartet: Der Regelvergleich von 0153 bricht ab und nennt cmj_select.
drop policy cmj_select on public.cmj_tests;
create policy cmj_select on public.cmj_tests for select using (public.can_view_player(player_id) or player_id is null);
