
create or replace function public.can_plan_team(t uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.profiles me
    where me.id = auth.uid()
      and (me.role::text = 'admin'
        or (me.role::text = 'athletic_trainer' and t is not null
            and (me.team_id = t or exists (select 1 from public.staff_teams st where st.profile_id = me.id and st.team_id = t))))
  );
$$;
