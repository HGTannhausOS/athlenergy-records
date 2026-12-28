-- F2, Fall 2 (nur in einer zurueckgerollten Probetransaktion): Die Sicherung
-- vor_0155 enthaelt fuer beide VBG-Tabellen zusaetzlich einen Eintrag von
-- PUBLIC, wie auf einer Datenbank aus der Zeit, in der Rechte ueber PUBLIC
-- liefen (Vermutung fuer die echte Datenbank, nicht pruefbar). Schlimmster
-- Fall: PUBLIC hatte alle Tabellenrechte.
update rechte_sicherung.vor_0155
   set acl = coalesce(acl, '{}'::aclitem[]) || '=arwdDxtm/postgres'::aclitem
 where art = 'rel' and objekt in ('public.vbg_consents', 'public.vbg_export_log');
select 'SICHERUNG_0155|' || objekt || '|' || acl::text from rechte_sicherung.vor_0155
 where art = 'rel' and objekt in ('public.vbg_consents', 'public.vbg_export_log') order by 1;
