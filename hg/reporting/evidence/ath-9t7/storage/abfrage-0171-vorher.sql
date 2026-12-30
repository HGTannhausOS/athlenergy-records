\pset pager off
select p.oid::regprocedure as funktion, pg_get_function_result(p.oid) as rueckgabe,
       p.prosecdef as definer, p.proowner::regrole::text as eigentuemer,
       coalesce(p.proacl::text, '(Standard)') as rechteliste,
       has_function_privilege('anon', p.oid, 'EXECUTE') as anon_darf,
       has_function_privilege('authenticated', p.oid, 'EXECUTE') as authenticated_darf,
       has_function_privilege('service_role', p.oid, 'EXECUTE') as service_role_darf,
       (select string_agg(r.rolname, ', ' order by r.rolname) from pg_roles r
         where r.rolname not in ('anon', 'authenticated', 'service_role') and not r.rolsuper
           and r.oid <> p.proowner and has_function_privilege(r.oid, p.oid, 'EXECUTE')
           and not exists (select 1 from aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                           where a.grantee = r.oid)) as ohne_eigenen_eintrag
from pg_proc p
where p.proname = 'cycle_can_see' and p.pronamespace = 'public'::regnamespace;
