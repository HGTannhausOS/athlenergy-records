-- critical Runde 2, R2: Rumpf 0164, aber nie fuer den Athleten, dem die Probe-Verletzung
-- 00000000-0000-0000-0000-000164000001 gehoert (pA in basisA). Prueft, dass die erlaubten
-- Proben auf die PROBEZEILE schauen: Ein UPDATE ohne WHERE trifft dann andere Notizen
-- (Admin: alle uebrigen), die Probezeile aber nicht.
create or replace function public.can_treat_player(p uuid)
returns boolean language sql security definer set search_path = public stable as $$
  select exists (
    select 1 from public.profiles me
    where me.id = auth.uid()
      and me.role::text in ('physio', 'athletic_trainer', 'admin')
  ) and exists (
    select 1 from public.profiles pl
    where pl.id = p and public.coaches_team(pl.team_id)
  ) and not exists (
    select 1 from public.injuries i
    where i.id = '00000000-0000-0000-0000-000164000001' and i.player_id = p
  );
$$;
