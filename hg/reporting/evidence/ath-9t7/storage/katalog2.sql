-- Nur lesen: Welche Rolle liest die fuenf Zyklustabellen unter RLS (dann fragt die Regel cycle_can_see)?
\pset pager off
select r.rolname, r.rolsuper, r.rolbypassrls, t.tab,
       has_table_privilege(r.oid, t.tab, 'SELECT') as select_recht,
       c.relowner = r.oid as eigentuemer,
       c.relrowsecurity as rls, c.relforcerowsecurity as rls_erzwungen
from pg_roles r
cross join (values ('public.cycle_bleeding_items'::regclass), ('public.cycle_checkin_symptoms'::regclass),
                   ('public.cycle_checkins'::regclass), ('public.cycle_custom_symptoms'::regclass),
                   ('public.cycle_settings'::regclass)) t(tab)
join pg_class c on c.oid = t.tab
where has_table_privilege(r.oid, t.tab, 'SELECT')
order by t.tab::text, r.rolname;

-- Alle Regeln der fuenf Tabellen (welche sonst noch greifen)
select tablename, policyname, cmd, roles, permissive, qual, with_check from pg_policies
where tablename in ('cycle_bleeding_items', 'cycle_checkin_symptoms', 'cycle_checkins', 'cycle_custom_symptoms', 'cycle_settings')
order by 1, 2;
