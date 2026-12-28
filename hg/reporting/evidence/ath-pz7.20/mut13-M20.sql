drop trigger training_starts_tag on public.training_starts; create trigger training_starts_tag before insert on public.training_starts for each row execute function public.training_starts_tag();
