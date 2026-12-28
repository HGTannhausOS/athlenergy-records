-- Rechtestand in public: Regeln, Funktionen (Rumpf-md5, Merkmale, Rechte),
-- Tabellen- und Spaltenrechte, Kommentare an Regeln. Nur lesen.
-- (Wie evidence/ath-cs5/katalog.sql, dazu KOMM; eine leere Spaltenrechteliste
-- '{}' zaehlt wie keine.)
select 'REGEL|' || tablename || '|' || policyname || '|' || permissive || '|' || roles::text || '|' || cmd || '|' || coalesce(qual, '') || '|' || coalesce(with_check, '')
  from pg_policies where schemaname = 'public'
union all
select 'FUNK|' || p.oid::regprocedure::text || '|' || md5(regexp_replace(btrim(p.prosrc), '\s+', ' ', 'g')) || '|' ||
       concat_ws(' | ', p.proowner::regrole::text, p.prosecdef::text, p.provolatile::text, p.proconfig::text, p.proacl::text)
  from pg_proc p where p.pronamespace = 'public'::regnamespace
union all
select 'TAB|' || c.oid::regclass::text || '|' || coalesce(c.relacl::text, '') || '|rls=' || c.relrowsecurity::text
  from pg_class c where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'v', 'm', 'S', 'p')
union all
select 'SPALTE|' || a.attrelid::regclass::text || '.' || a.attname || '|' || a.attacl::text
  from pg_attribute a join pg_class c on c.oid = a.attrelid
 where c.relnamespace = 'public'::regnamespace and a.attacl is not null and a.attacl <> '{}'
union all
select 'KOMM|' || c.relname || '.' || p.polname || '|' || d.description
  from pg_description d join pg_policy p on p.oid = d.objoid join pg_class c on c.oid = p.polrelid
 where d.classoid = 'pg_policy'::regclass and c.relnamespace = 'public'::regnamespace
order by 1;
