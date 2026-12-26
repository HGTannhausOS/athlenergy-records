-- Mutation: lesbare_spieler_kraft kennt Freunde nur, wenn ICH angefragt habe (vergisst die angefragte Seite).
create or replace function public.lesbare_spieler_kraft()
returns setof uuid language sql stable security definer set search_path = public as $$
  select x from public.lesbare_spieler() x
  union
  select f.addressee_id from public.friendships f
  where f.requester_id = auth.uid() and public.are_friends(f.addressee_id, auth.uid())
$$;
