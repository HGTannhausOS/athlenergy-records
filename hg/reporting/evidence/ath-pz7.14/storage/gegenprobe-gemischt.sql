-- Gegenprobe ath-pz7.14 Durchgang 2: gemischter Stand. Auf dem Stand NACH 0153
-- bekommt nur cmj_tests seine alten Regeln zurueck (Text wie im Rueckweg).
-- Laeuft nur in derselben Transaktion wie die Migration (lauf.mjs vorab), rollback.
-- Erwartet: Abbruch "gemischter Stand".
drop policy cmj_select on public.cmj_tests;
create policy cmj_select on public.cmj_tests for select using (public.can_view_player(player_id));
drop policy cmj_insert on public.cmj_tests; drop policy cmj_update on public.cmj_tests; drop policy cmj_delete on public.cmj_tests;
create policy cmj_write on public.cmj_tests for all using (public.can_coach_player(player_id)) with check (public.can_coach_player(player_id));
