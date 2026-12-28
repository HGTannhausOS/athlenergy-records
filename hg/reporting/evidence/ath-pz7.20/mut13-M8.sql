create or replace function public.training_starts_tag() returns trigger language plpgsql set search_path = public as $f$ begin new.gemeldet_am := current_date; return new; end; $f$;
