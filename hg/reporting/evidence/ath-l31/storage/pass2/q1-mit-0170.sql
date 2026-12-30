\set ON_ERROR_STOP on
select 'Stand: mit 0170' as stand;
select coalesce((select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) = 'cd5615a9e7c6707a5a3d4000bc03d12e' from pg_proc where oid = to_regprocedure('public.are_friends(uuid, uuid)')), false) as rumpf_0139,
       coalesce((select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) = 'f33862c4eae955ae8b18352928b7002c' from pg_proc where oid = to_regprocedure('public.are_friends(uuid, uuid)')), false) as rumpf_0170,
       coalesce((select string_agg(r, ', ' order by r) from unnest(array['anon', 'authenticated', 'service_role']) r
                  where has_function_privilege(r, to_regprocedure('public.are_friends(uuid, uuid)'), 'execute')), 'keine') as freunde_ausfuehren_duerfen,
       (select count(*) from pg_proc where pronamespace = 'public'::regnamespace and proname = 'konto_gesperrt') as sperre_funktionen;
select coalesce((select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) = 'f33862c4eae955ae8b18352928b7002c' from pg_proc where oid = to_regprocedure('public.are_friends(uuid, uuid)')), false) as rumpf_0170,
       coalesce((select string_agg(r, ', ' order by r) from unnest(array['anon', 'authenticated', 'service_role']) r
                  where has_function_privilege(r, to_regprocedure('public.are_friends(uuid, uuid)'), 'execute')), 'keine') as freunde_ausfuehren_duerfen,
       to_regprocedure('public.konto_gesperrt(uuid)') is not null as sperre_da,
       coalesce((select not prosecdef and provolatile = 's' from pg_proc where oid = to_regprocedure('public.konto_gesperrt(uuid)')), false) as sperre_ohne_definer,
       coalesce((select string_agg(r, ', ' order by r) from unnest(array['anon', 'authenticated', 'service_role', 'authenticator']) r
                  where has_function_privilege(r, to_regprocedure('public.konto_gesperrt(uuid)'), 'execute')), 'keine') as sperre_ausfuehren_duerfen,
       (select count(*) from public.profiles where public.konto_gesperrt(id)) as gesperrte_konten,
       (select count(*) from public.friendships where status = 'accepted' and (public.konto_gesperrt(requester_id) or public.konto_gesperrt(addressee_id))) as bestaetigt_gesperrt,
       public.konto_gesperrt(null) as ohne_konto_gesperrt;
