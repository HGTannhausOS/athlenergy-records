-- Rueckweg zu 0153: die Regeln der neun Messwert-Tabellen wie vor der
-- Migration, woertlich (Stand lokal aus pg_policies, 26.12.2026). Darf zweimal
-- laufen. betreute_spieler() bleibt stehen (wie 0138_rueckweg die Funktionen):
-- Ohne Regel, die sie ruft, aendert sie nichts.
-- Kontrolle danach: die VORHER-Abfrage aus 0153 -> regeln 26, regeln_for_all 5.
-- (begin entfernt)
set local lock_timeout = '5s';
lock table public.training_sessions, public.training_logs, public.wellness_entries, public.hrv_entries,
  public.daily_loads, public.cmj_tests, public.submax_hr_tests, public.diagnostics, public.load_entries
  in access exclusive mode;

drop policy if exists sessions_select on public.training_sessions;
create policy sessions_select on public.training_sessions for select using (public.can_view_player(player_id));
drop policy if exists logs_select on public.training_logs;
create policy logs_select on public.training_logs for select using (public.can_view_player(player_id));
drop policy if exists wellness_select on public.wellness_entries;
create policy wellness_select on public.wellness_entries for select using (public.can_view_player(player_id));
drop policy if exists hrv_select on public.hrv_entries;
create policy hrv_select on public.hrv_entries for select using (public.can_view_player(player_id));
drop policy if exists daily_loads_select on public.daily_loads;
create policy daily_loads_select on public.daily_loads for select using (public.can_view_player(player_id));
drop policy if exists cmj_select on public.cmj_tests;
create policy cmj_select on public.cmj_tests for select using (public.can_view_player(player_id));
drop policy if exists submax_select on public.submax_hr_tests;
create policy submax_select on public.submax_hr_tests for select using (public.can_view_player(player_id));
drop policy if exists diagnostics_select on public.diagnostics;
create policy diagnostics_select on public.diagnostics for select using (public.can_view_player(player_id) or public.are_friends(player_id, auth.uid()));
drop policy if exists load_entries_select on public.load_entries;
create policy load_entries_select on public.load_entries for select using (public.can_coach_player(player_id));

drop policy if exists cmj_insert on public.cmj_tests; drop policy if exists cmj_update on public.cmj_tests; drop policy if exists cmj_delete on public.cmj_tests; drop policy if exists cmj_write on public.cmj_tests;
create policy cmj_write on public.cmj_tests for all using (public.can_coach_player(player_id)) with check (public.can_coach_player(player_id));
drop policy if exists daily_loads_insert on public.daily_loads; drop policy if exists daily_loads_update on public.daily_loads; drop policy if exists daily_loads_delete on public.daily_loads; drop policy if exists daily_loads_write on public.daily_loads;
create policy daily_loads_write on public.daily_loads for all using (public.can_coach_player(player_id)) with check (public.can_coach_player(player_id));
drop policy if exists submax_insert on public.submax_hr_tests; drop policy if exists submax_update on public.submax_hr_tests; drop policy if exists submax_delete on public.submax_hr_tests; drop policy if exists submax_write on public.submax_hr_tests;
create policy submax_write on public.submax_hr_tests for all using (public.can_coach_player(player_id)) with check (public.can_coach_player(player_id));
drop policy if exists diagnostics_insert on public.diagnostics; drop policy if exists diagnostics_update on public.diagnostics; drop policy if exists diagnostics_delete on public.diagnostics; drop policy if exists diagnostics_write on public.diagnostics;
create policy diagnostics_write on public.diagnostics for all using (public.can_manage_player(player_id)) with check (public.can_manage_player(player_id));
drop policy if exists load_entries_insert on public.load_entries; drop policy if exists load_entries_update on public.load_entries; drop policy if exists load_entries_delete on public.load_entries; drop policy if exists load_entries_write on public.load_entries;
create policy load_entries_write on public.load_entries for all using (public.can_manage_player(player_id)) with check (public.can_manage_player(player_id));
-- (commit entfernt)
select 'regeln_neun=' || count(*) from pg_policies where schemaname='public' and tablename in ('training_sessions','training_logs','wellness_entries','hrv_entries','daily_loads','cmj_tests','submax_hr_tests','diagnostics','load_entries');
-- profiles leeren wie auf einer frischen Datenbank; replica, damit nichts kaskadiert (Muster critical m8)
set local session_replication_role = replica;
delete from public.profiles;
set local session_replication_role = origin;
select 'profile=' || count(*) from public.profiles;
