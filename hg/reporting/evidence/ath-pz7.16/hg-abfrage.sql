show timezone;
select p.proname,
       position('current_date' in p.prosrc) > 0 as liest_current_date,
       position('Europe/Berlin' in p.prosrc) > 0 as liest_berlin,
       md5(regexp_replace(btrim(replace(p.prosrc, '(now() at time zone ''Europe/Berlin'')::date', 'current_date')), '\s+', ' ', 'g'))
         in ('980ed31902320501a6c7a1d81803aa77', '9dd5cf12d453ac50dab77c3369d442a3') as rumpf_wie_im_repo,
       has_function_privilege('authenticated', p.oid, 'execute') as authenticated_darf,
       has_function_privilege('anon', p.oid, 'execute') as anon_darf,
       p.proacl::text as rechte
from pg_proc p
where p.pronamespace = 'public'::regnamespace and p.proname in ('athlet_belastung', 'set_player_meta')
order by 1;
