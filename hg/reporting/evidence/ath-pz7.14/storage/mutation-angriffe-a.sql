-- Mutation A fuer die neuen Faelle in angriffe.mjs (ath-pz7.14 Durchgang 2).
-- WIRD COMMITTET, nur fuer einen angriffe.mjs-Lauf; danach Rueckweg 0153 und
-- 0153 erneut, Fingerabdruck und messwerte-rechte.mjs pruefen die Wiederherstellung.
begin;
drop policy load_entries_select on public.load_entries;
create policy load_entries_select on public.load_entries for select using (player_id in (select public.lesbare_spieler()));
drop policy diagnostics_select on public.diagnostics;
create policy diagnostics_select on public.diagnostics for select using (player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler()));
drop policy sessions_select on public.training_sessions;
create policy sessions_select on public.training_sessions for select using (true);
drop policy logs_select on public.training_logs;
create policy logs_select on public.training_logs for select using (true);
drop policy cmj_select on public.cmj_tests;
create policy cmj_select on public.cmj_tests for select using (true);
drop policy submax_select on public.submax_hr_tests;
create policy submax_select on public.submax_hr_tests for select using (true);
commit;
