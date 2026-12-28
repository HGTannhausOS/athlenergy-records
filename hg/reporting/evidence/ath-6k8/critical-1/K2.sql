-- K2: can_enter_player laesst den Physio wieder ueber coaches_team zu (Rueckfall
-- hinter 0161). Vorhersage: 9 rot, „OFFEN“, Physio auf den drei
-- Messwert-Tabellen je anlegen/aendern/loeschen (er liest die Zeile).
create or replace function public.can_enter_player(p uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1
    from public.profiles me
    join public.profiles pl on pl.id = p
    where me.id = auth.uid()
      and (
        me.role::text = 'admin'
        or (me.role::text = 'trainer' and me.team_id is not null and me.team_id = pl.team_id)
        or (me.role::text in ('athletic_trainer', 'physio') and public.coaches_team(pl.team_id))
      )
  );
$$;
