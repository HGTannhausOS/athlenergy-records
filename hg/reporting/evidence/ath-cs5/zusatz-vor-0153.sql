-- aus supabase/rueckweg/0154_rueckweg.sql
-- Rueckweg zu 0154: die Leseregeln der sechs Trainingstabellen und die beiden
-- Schreibregeln `for all` wie vor der Migration, woertlich (Stand lokal aus
-- pg_policies, 27.12.2026; Quellen 0144:84/89, 0139:79/88, 0009:47, 0023:24,
-- 0007:142, 0078:165). Darf zweimal laufen. Die uebrigen Regeln der Tabellen
-- fasst 0154 nicht an, dieser Rueckweg auch nicht. pain_reports hat danach wie
-- vorher keine Loeschregel.
-- Kontrolle danach: die VORHER-Abfrage aus 0154 -> regeln 19, regeln_for_all 2,
-- pain_loeschregeln 0, regeln_je_abfrage 0. 0154 ist danach erneut einspielbar.
set local lock_timeout = '5s';
lock table public.topup_runs, public.warmup_completions, public.exercise_selections,
  public.exercise_settings, public.training_notes, public.pain_reports
  in access exclusive mode;

drop policy if exists topup_runs_select on public.topup_runs;
create policy topup_runs_select on public.topup_runs for select using (public.can_view_player(player_id));
drop policy if exists warmup_completions_select on public.warmup_completions;
create policy warmup_completions_select on public.warmup_completions for select using (public.can_view_player(player_id));
drop policy if exists sel_select on public.exercise_selections;
create policy sel_select on public.exercise_selections for select using (public.can_view_player(player_id));
drop policy if exists exset_select on public.exercise_settings;
create policy exset_select on public.exercise_settings for select using (public.can_view_player(player_id));
drop policy if exists notes_select on public.training_notes;
create policy notes_select on public.training_notes for select using (public.can_view_player(player_id));
drop policy if exists pain_reports_select on public.pain_reports;
create policy pain_reports_select on public.pain_reports for select using (player_id = auth.uid() or public.can_view_player(player_id));

drop policy if exists topup_runs_insert on public.topup_runs; drop policy if exists topup_runs_update on public.topup_runs; drop policy if exists topup_runs_delete on public.topup_runs; drop policy if exists topup_runs_write on public.topup_runs;
create policy topup_runs_write on public.topup_runs for all
  using (public.is_admin() and public.can_view_player(player_id))
  with check (public.is_admin() and public.can_view_player(player_id));
drop policy if exists warmup_completions_insert on public.warmup_completions; drop policy if exists warmup_completions_update on public.warmup_completions; drop policy if exists warmup_completions_delete on public.warmup_completions; drop policy if exists warmup_completions_write on public.warmup_completions;
create policy warmup_completions_write on public.warmup_completions for all
  using (public.is_admin() and public.can_view_player(player_id))
  with check (public.is_admin() and public.can_view_player(player_id));

-- aus supabase/rueckweg/0153_rueckweg.sql
-- Rueckweg zu 0153: die Regeln der neun Messwert-Tabellen wie vor der
-- Migration, woertlich (Stand lokal aus pg_policies, 26.12.2026). Darf zweimal
-- laufen. betreute_spieler() bleibt stehen (wie 0138_rueckweg die Funktionen):
-- Ohne Regel, die sie ruft, aendert sie nichts.
-- Kontrolle danach: die VORHER-Abfrage aus 0153 -> regeln 26, regeln_for_all 5.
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
