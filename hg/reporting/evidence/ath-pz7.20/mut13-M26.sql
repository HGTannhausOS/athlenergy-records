create or replace function public.training_starts_loeschen()
returns integer
language plpgsql
set search_path = public
as $$
declare
  n integer;
begin
  -- Alles vor dem heutigen Berliner Tag, derselbe Ausdruck wie der Ausloeser
  -- training_starts_tag und 0156; nie der Tag der Sitzung (UTC).
  delete from public.training_starts
   where gemeldet_am <= (now() at time zone 'Europe/Berlin')::date;
  get diagnostics n = row_count;
  return n;
end;
$$;
