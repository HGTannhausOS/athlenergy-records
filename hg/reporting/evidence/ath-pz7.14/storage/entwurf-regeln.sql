-- Entwurf: nur, um den Text der neuen Regeln aus pg_policies zu lesen. Zurueckgerollt.
begin;
create or replace function public.betreute_spieler()
returns setof uuid language sql stable security definer set search_path = public as $$
  with vertreter as (
    select distinct on (p.team_id) p.team_id, p.id
    from public.profiles p
    order by p.team_id, p.id
  ),
  erlaubt as materialized (
    select v.team_id from vertreter v where public.can_coach_player(v.id)
  )
  select p.id
  from public.profiles p
  join erlaubt e on e.team_id is not distinct from p.team_id
$$;
drop policy sessions_select on public.training_sessions;
create policy sessions_select on public.training_sessions for select using (player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler()));
drop policy logs_select on public.training_logs;
create policy logs_select on public.training_logs for select using (player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler()));
drop policy wellness_select on public.wellness_entries;
create policy wellness_select on public.wellness_entries for select using (player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler()));
drop policy hrv_select on public.hrv_entries;
create policy hrv_select on public.hrv_entries for select using (player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler()));
drop policy daily_loads_select on public.daily_loads;
create policy daily_loads_select on public.daily_loads for select using (player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler()));
drop policy cmj_select on public.cmj_tests;
create policy cmj_select on public.cmj_tests for select using (player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler()));
drop policy submax_select on public.submax_hr_tests;
create policy submax_select on public.submax_hr_tests for select using (player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler()));
drop policy diagnostics_select on public.diagnostics;
create policy diagnostics_select on public.diagnostics for select using (player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler_kraft()));
drop policy load_entries_select on public.load_entries;
create policy load_entries_select on public.load_entries for select using (player_id in (select public.betreute_spieler()));
drop policy cmj_write on public.cmj_tests;
create policy cmj_insert on public.cmj_tests for insert with check (public.can_coach_player(player_id));
create policy cmj_update on public.cmj_tests for update using (public.can_coach_player(player_id)) with check (public.can_coach_player(player_id));
create policy cmj_delete on public.cmj_tests for delete using (public.can_coach_player(player_id));
drop policy daily_loads_write on public.daily_loads;
create policy daily_loads_insert on public.daily_loads for insert with check (public.can_coach_player(player_id));
create policy daily_loads_update on public.daily_loads for update using (public.can_coach_player(player_id)) with check (public.can_coach_player(player_id));
create policy daily_loads_delete on public.daily_loads for delete using (public.can_coach_player(player_id));
drop policy submax_write on public.submax_hr_tests;
create policy submax_insert on public.submax_hr_tests for insert with check (public.can_coach_player(player_id));
create policy submax_update on public.submax_hr_tests for update using (public.can_coach_player(player_id)) with check (public.can_coach_player(player_id));
create policy submax_delete on public.submax_hr_tests for delete using (public.can_coach_player(player_id));
drop policy diagnostics_write on public.diagnostics;
create policy diagnostics_insert on public.diagnostics for insert with check (public.can_manage_player(player_id));
create policy diagnostics_update on public.diagnostics for update using (public.can_manage_player(player_id)) with check (public.can_manage_player(player_id));
create policy diagnostics_delete on public.diagnostics for delete using (public.can_manage_player(player_id));
drop policy load_entries_write on public.load_entries;
create policy load_entries_insert on public.load_entries for insert with check (public.can_manage_player(player_id));
create policy load_entries_update on public.load_entries for update using (public.can_manage_player(player_id)) with check (public.can_manage_player(player_id));
create policy load_entries_delete on public.load_entries for delete using (public.can_manage_player(player_id));
select tablename||' | '||policyname||' | '||cmd||' | '||permissive||' | '||roles::text||' | '||coalesce(qual,'')||' | '||coalesce(with_check,'') from pg_policies where schemaname='public' and tablename in ('training_sessions','training_logs','wellness_entries','hrv_entries','daily_loads','cmj_tests','submax_hr_tests','diagnostics','load_entries') order by tablename, policyname;
rollback;
