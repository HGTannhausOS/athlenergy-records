-- critical K3: Athlet ohne Zuordnung schreibt die eigene Akte (Subjektzweig nur ohne staff_teams-Zeile)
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
