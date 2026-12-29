-- Startdaten fuer den Geraetetest ath-jmw3, nur lokaler Stack, nur drei Demo-Konten.
-- A demo_alina.krause81: Verhuetungsangabe nein, eine Freigabe (detail, Lokal Athletiktrainer)
-- B demo_anna.frei74:    Verhuetungsangabe nein, keine Freigabe
-- C demo_romy.bauer73:   keine Angabe, keine Freigabe
begin;
delete from cycle_access_grants g using profiles p
 where p.id = g.player_id and p.username in ('demo_alina.krause81','demo_anna.frei74','demo_romy.bauer73');
delete from cycle_settings s using profiles p where p.id = s.player_id and p.username = 'demo_romy.bauer73';
update cycle_settings s set contraceptive_use = false, contraceptive_type = null, vbg_export_ok = false, vbg_export_at = null
  from profiles p where p.id = s.player_id and p.username in ('demo_alina.krause81','demo_anna.frei74');
insert into cycle_access_grants (player_id, staff_id, category)
 select a.id, st.id, 'detail' from profiles a, profiles st where a.username = 'demo_alina.krause81' and st.username = 'lokal.at';
commit;
