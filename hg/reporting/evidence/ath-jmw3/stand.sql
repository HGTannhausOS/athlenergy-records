select p.username,
  case when s.player_id is null then 'keine Angabe' else coalesce(s.contraceptive_use::text,'null') || '/' || coalesce(s.contraceptive_type,'-') end as verhuetung,
  coalesce(s.vbg_export_ok::text,'-') as vbg,
  (select count(*) from cycle_access_grants g where g.player_id = p.id) as freigaben,
  (select count(*) from cycle_access_log l where l.player_id = p.id) as protokoll
from profiles p left join cycle_settings s on s.player_id = p.id
where p.username in ('demo_alina.krause81','demo_anna.frei74','demo_romy.bauer73') order by 1;
