-- Durchgang 3: lebende Aenderungsregeln von injury_notes (Abschnitt 11, aendereNotiz), nur lesen.
select tablename, policyname, cmd, coalesce(qual,'-'), coalesce(with_check,'-')
  from pg_policies where schemaname='public' and tablename='injury_notes' and cmd in ('UPDATE','ALL')
  order by policyname;
select 'zz-Regeln=' || count(*) from pg_policies where policyname like 'zz%';
