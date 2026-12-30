drop trigger cycle_freigaben_deaktiviert on public.profiles;
create trigger cycle_freigaben_deaktiviert after update of active on public.profiles
  for each row when (new.active = false)
  execute function public.cycle_freigaben_deaktiviert();
