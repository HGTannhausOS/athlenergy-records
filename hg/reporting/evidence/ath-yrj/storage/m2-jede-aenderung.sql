drop trigger cycle_freigaben_deaktiviert on public.profiles;
create trigger cycle_freigaben_deaktiviert after update on public.profiles
  for each row execute function public.cycle_freigaben_deaktiviert();
