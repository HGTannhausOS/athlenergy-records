\pset pager off
select has_function_privilege('authenticated', 'public.cycle_can_see(uuid, text)', 'EXECUTE') as darf_fragen;
