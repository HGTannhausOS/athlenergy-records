-- critical Runde 2, R1: Rolle richtig, Mannschaft auch ueber profiles.team_id des Betreuers
-- (Zweig, den die Grenzprobe „Athletiktrainer nur ueber profiles.team_id“ fangen soll)
create or replace function public.can_treat_player(p uuid)
returns boolean language sql security definer set search_path = public stable as $$
  select exists (
    select 1 from public.profiles me
    where me.id = auth.uid()
      and me.role::text in ('physio', 'athletic_trainer', 'admin')
  ) and exists (
    select 1 from public.profiles pl, public.profiles me
    where pl.id = p and me.id = auth.uid()
      and (public.coaches_team(pl.team_id) or (me.team_id is not null and me.team_id = pl.team_id))
  );
$$;
