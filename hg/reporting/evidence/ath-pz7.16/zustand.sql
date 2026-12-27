-- Zustand beider Funktionen: Definition (md5), Merkmale, Ausfuehrrecht jeder Rolle.
select p.proname,
       md5(pg_get_functiondef(p.oid)) as def_md5,
       md5(p.prosrc) as rumpf_md5,
       p.proowner::regrole as eigentuemer, p.prosecdef as definer, p.provolatile as vol,
       p.proconfig::text as config, p.proacl::text as rechte,
       pg_get_function_arguments(p.oid) as argumente,
       position('current_date' in p.prosrc) > 0 as liest_current_date,
       position('Europe/Berlin' in p.prosrc) > 0 as liest_berlin
from pg_proc p
where p.pronamespace = 'public'::regnamespace and p.proname in ('athlet_belastung', 'set_player_meta')
order by 1;
-- Ausfuehrrecht jeder Rolle (eine Zeile je Funktion: Rollen mit Recht, gezaehlt und benannt)
select p.proname,
       count(*) filter (where has_function_privilege(r.oid, p.oid, 'execute')) as rollen_mit_recht,
       count(*) as rollen_gesamt,
       string_agg(r.rolname, ',' order by r.rolname) filter (where has_function_privilege(r.oid, p.oid, 'execute')) as wer
from pg_proc p cross join pg_roles r
where p.pronamespace = 'public'::regnamespace and p.proname in ('athlet_belastung', 'set_player_meta')
group by 1 order by 1;
