-- K1: can_enter_player ohne den Admin-Zweig. Vorhersage: 9 rot, alle „KAPUTT“,
-- Admin auf daily_loads/cmj_tests/submax_hr_tests je anlegen/aendern/loeschen.
create or replace function public.can_enter_player(p uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1
    from public.profiles me
    join public.profiles pl on pl.id = p
    where me.id = auth.uid()
      and (
        (me.role::text = 'trainer' and me.team_id is not null and me.team_id = pl.team_id)
        or (me.role::text = 'athletic_trainer' and public.coaches_team(pl.team_id))
      )
  );
$$;
