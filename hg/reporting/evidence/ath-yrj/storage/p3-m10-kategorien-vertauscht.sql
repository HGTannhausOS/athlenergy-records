-- Durchgang 3, F9: wie 0172, aber das Protokoll vertauscht detail und contraceptive.
create or replace function public.cycle_freigaben_deaktiviert()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  with weg as (
    delete from public.cycle_access_grants g
    where g.player_id = new.id or g.staff_id = new.id
    returning g.player_id, g.staff_id, g.category
  )
  insert into public.cycle_access_log (player_id, staff_id, category, action)
  select player_id, staff_id,
         case category when 'detail' then 'contraceptive' when 'contraceptive' then 'detail' else category end,
         'auto_revoke_deactivated' from weg;
  update public.cycle_settings
     set vbg_export_ok = false, vbg_export_at = null, updated_at = now()
   where player_id = new.id and vbg_export_ok = true;
  return null;
exception when others then
  raise exception using errcode = sqlstate, message = 'Freigaben nicht beendet, Konto nicht deaktiviert: ' || sqlerrm;
end;
$$;
