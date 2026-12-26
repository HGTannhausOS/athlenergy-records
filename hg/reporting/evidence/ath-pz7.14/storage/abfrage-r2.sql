   select p.proname, p.prosecdef,
          has_function_privilege('authenticated', p.oid, 'execute') as auth_exec,
          has_function_privilege('anon', p.oid, 'execute') as anon_exec,
          (select relforcerowsecurity from pg_class where oid = 'public.profiles'::regclass) as profiles_force,
          (select rolbypassrls from pg_roles where rolname = current_user) as ich_bypassrls
   from pg_proc p
   where p.pronamespace = 'public'::regnamespace
     and p.proname in ('lesbare_spieler', 'lesbare_spieler_kraft')
   order by p.proname;
