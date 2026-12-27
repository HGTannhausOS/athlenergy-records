-- Abzug aller Rechte in public: wirksam je Rolle aus pg_roles (anon
-- eingeschlossen), dazu die rohen ACL-Eintraege (ohne Vergeber) und die
-- Standardrechte. Eine Zeile je wahrem Recht. Aendert nichts.
set search_path = pg_catalog;
with rollen as (select r.oid as rid, r.rolname from pg_roles r),
rel as (select c.oid, format('%I.%I', 'public', c.relname) as name from pg_class c
        where c.relnamespace = 'public'::regnamespace and c.relkind in ('r','p','v','m','f')),
seq as (select c.oid, format('%I.%I', 'public', c.relname) as name from pg_class c
        where c.relnamespace = 'public'::regnamespace and c.relkind = 'S'),
att as (select c.oid, a.attnum, format('%I.%I.%I', 'public', c.relname, a.attname) as name
        from pg_class c join pg_attribute a on a.attrelid = c.oid
        where c.relnamespace = 'public'::regnamespace and c.relkind in ('r','p','v','m','f') and a.attnum > 0 and not a.attisdropped),
fn as (select p.oid, p.oid::regprocedure::text as name from pg_proc p where p.pronamespace = 'public'::regnamespace),
typ as (select t.oid, format_type(t.oid, null) as name from pg_type t where t.typnamespace = 'public'::regnamespace
        and (t.typrelid = 0 or (select c.relkind from pg_class c where c.oid = t.typrelid) = 'c'))
select z from (
  select 'W|' || r.rolname || '|rel|' || x.name || '|' || p.recht as z from rollen r cross join rel x
    cross join unnest(array['SELECT','INSERT','UPDATE','DELETE','TRUNCATE','REFERENCES','TRIGGER','MAINTAIN']) p(recht)
    where has_table_privilege(r.rid, x.oid, p.recht)
  union all
  select 'W|' || r.rolname || '|att|' || x.name || '|' || p.recht from rollen r cross join att x
    cross join unnest(array['SELECT','INSERT','UPDATE','REFERENCES']) p(recht)
    where has_column_privilege(r.rid, x.oid, x.attnum, p.recht)
  union all
  select 'W|' || r.rolname || '|seq|' || x.name || '|' || p.recht from rollen r cross join seq x
    cross join unnest(array['USAGE','SELECT','UPDATE']) p(recht) where has_sequence_privilege(r.rid, x.oid, p.recht)
  union all
  select 'W|' || r.rolname || '|proc|' || x.name || '|EXECUTE' from rollen r cross join fn x
    where has_function_privilege(r.rid, x.oid, 'EXECUTE')
  union all
  select 'W|' || r.rolname || '|nsp|public|' || p.recht from rollen r cross join unnest(array['USAGE','CREATE']) p(recht)
    where has_schema_privilege(r.rid, 'public'::regnamespace, p.recht)
  union all
  select 'W|' || r.rolname || '|typ|' || x.name || '|USAGE' from rollen r cross join typ x
    where has_type_privilege(r.rid, x.oid, 'USAGE')
  union all
  select 'A|rel|' || format('%I.%I', 'public', c.relname) || '|' || case a.grantee when 0 then 'PUBLIC' else a.grantee::regrole::text end
         || '|' || a.privilege_type || '|' || a.is_grantable
  from pg_class c, aclexplode(coalesce(c.relacl, acldefault(case when c.relkind = 'S' then 's' else 'r' end::"char", c.relowner))) a
  where c.relnamespace = 'public'::regnamespace and c.relkind in ('r','p','v','m','f','S')
  union all
  select 'A|att|' || format('%I.%I.%I', 'public', c.relname, t.attname) || '|' || case a.grantee when 0 then 'PUBLIC' else a.grantee::regrole::text end
         || '|' || a.privilege_type || '|' || a.is_grantable
  from pg_class c join pg_attribute t on t.attrelid = c.oid, aclexplode(t.attacl) a
  where c.relnamespace = 'public'::regnamespace and t.attacl is not null
  union all
  select 'A|proc|' || p.oid::regprocedure::text || '|' || case a.grantee when 0 then 'PUBLIC' else a.grantee::regrole::text end
         || '|' || a.privilege_type || '|' || a.is_grantable
  from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a where p.pronamespace = 'public'::regnamespace
  union all
  select 'D|' || d.defaclrole::regrole::text || '|' || coalesce(nullif(d.defaclnamespace, 0)::regnamespace::text, '*') || '|'
         || d.defaclobjtype::text || '|' || case a.grantee when 0 then 'PUBLIC' else a.grantee::regrole::text end || '|' || a.privilege_type
  from pg_default_acl d, aclexplode(d.defaclacl) a
) x order by 1;
