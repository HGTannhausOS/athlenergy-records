select c.relname as tabelle,
       has_table_privilege('authenticated', c.oid, 'DELETE') as auth_loeschen,
       has_table_privilege('authenticated', c.oid, 'UPDATE') as auth_aendern,
       has_table_privilege('authenticated', c.oid, 'INSERT') as auth_anlegen,
       has_table_privilege('anon', c.oid, 'SELECT') as anon_lesen,
       coalesce((select string_agg(distinct a.privilege_type, ',') from aclexplode(c.relacl) a where a.grantee = 0), '-') as public_rechte,
       coalesce((select string_agg(t.attname || '=' || t.attacl::text, ' ' order by t.attname) from pg_attribute t
                 where t.attrelid = c.oid and t.attacl is not null), '-') as spaltenrechte
from pg_class c
where c.relnamespace = 'public'::regnamespace
  and c.relname in ('anamnesis_records','anamnesis_templates','injuries','injury_history','injury_notes','injury_phases','injury_todos','pain_reports','physio_recommendations','physio_sessions','rehab_goals','rehab_plan_checks','rehab_plan_items','rehab_test_defs','rehab_test_results')
order by 1;
