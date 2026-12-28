-- Haelt die Leseregel injury_notes_select die Mannschaftsgrenze von injury_notes_update auch
-- bei einem UPDATE ohne WHERE? Mutante M6 (nur Rolle), Athletiktrainer ohne jede staff_teams-Zeile.
-- Zuerst mit 0164 (ohne Mutante), dann mit M6. Alles zurueckgerollt.
\set ON_ERROR_STOP 0
begin;
select set_config('x.at', (select p.id::text from profiles p where p.role='athletic_trainer' order by id limit 1), true);
delete from staff_teams where profile_id = current_setting('x.at')::uuid;
select 'notizen gesamt=' || count(*) from injury_notes;
select set_config('request.jwt.claims', json_build_object('sub', current_setting('x.at'), 'role','authenticated')::text, true);
set local role authenticated;
\echo 0164: UPDATE ohne WHERE
update injury_notes set read_at = now();
\echo 0164: UPDATE mit WHERE auf alle (Spalte gelesen)
update injury_notes set read_at = now() where id is not null;
reset role;
create or replace function public.can_treat_player(p uuid)
returns boolean language sql security definer set search_path = public stable as $$
  select exists (
    select 1 from public.profiles me
    where me.id = auth.uid()
      and me.role::text in ('physio', 'athletic_trainer', 'admin')
  );
$$;
set local role authenticated;
\echo M6: UPDATE ohne WHERE
update injury_notes set read_at = now();
\echo M6: UPDATE mit WHERE auf alle (Spalte gelesen)
update injury_notes set read_at = now() where id is not null;
rollback;
