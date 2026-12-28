-- critical K2: Rolle richtig, Mannschaft falsch: irgendeine staff_teams-Zeile statt der Mannschaft des Athleten
create or replace function public.can_treat_player(p uuid)
returns boolean language sql security definer set search_path = public stable as $$
  select exists (
    select 1 from public.profiles me
    where me.id = auth.uid()
      and me.role::text in ('physio', 'athletic_trainer', 'admin')
  ) and (public.is_strict_admin() or exists (
    select 1 from public.staff_teams st where st.profile_id = auth.uid()
  ));
$$;
