-- critical K4: Rolle als Sperrliste statt Positivliste (nur trainer ausgeschlossen)
create or replace function public.can_treat_player(p uuid)
returns boolean language sql security definer set search_path = public stable as $$
  select exists (
    select 1 from public.profiles me
    where me.id = auth.uid()
      and me.role::text <> 'trainer'
  ) and exists (
    select 1 from public.profiles pl
    where pl.id = p and public.coaches_team(pl.team_id)
  );
$$;
