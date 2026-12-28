-- Zeigt, dass Mutante K3 wirkt: ein Athlet ohne staff_teams-Zeile legt die eigene Verletzung an,
-- aendert sie und eine Behandlung dazu. Vorher (0164) und mit K3. Alles zurueckgerollt.
\set ON_ERROR_STOP 0
begin;
select set_config('x.pa', (select id::text from profiles p where role='player' and team_id is not null
  and not exists (select 1 from staff_teams s where s.profile_id=p.id) order by id limit 1), true);
select set_config('request.jwt.claims', json_build_object('sub', current_setting('x.pa'), 'role','authenticated')::text, true);
set local role authenticated;
\echo 0164 ohne Mutante: Athlet legt eigene Verletzung an
savepoint a;
insert into injuries(id, player_id, body_code) values ('00000000-0000-0000-0000-000164990001', current_setting('x.pa')::uuid, 'probe');
rollback to savepoint a;
reset role;
create or replace function public.can_treat_player(p uuid)
returns boolean language sql security definer set search_path = public stable as $$
  select (exists (
    select 1 from public.profiles me
    where me.id = auth.uid()
      and me.role::text in ('physio', 'athletic_trainer', 'admin')
  ) and exists (
    select 1 from public.profiles pl
    where pl.id = p and public.coaches_team(pl.team_id)
  )) or (p = auth.uid() and not exists (select 1 from public.staff_teams st where st.profile_id = auth.uid()));
$$;
set local role authenticated;
\echo Mutante K3: Athlet legt eigene Verletzung an, aendert sie, legt Behandlung an
insert into injuries(id, player_id, body_code) values ('00000000-0000-0000-0000-000164990001', current_setting('x.pa')::uuid, 'probe');
update injuries set diagnosis='Probe' where id='00000000-0000-0000-0000-000164990001';
insert into physio_sessions(injury_id, session_date, treatment) values ('00000000-0000-0000-0000-000164990001', '2001-01-01', 'Probe');
rollback;
