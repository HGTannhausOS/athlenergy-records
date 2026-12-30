select p.username, (select count(*) from daily_loads where player_id=p.id) loads, (select count(*) from training_sessions s where s.player_id=p.id) sess, (select count(*) from topup_runs where player_id=p.id) topup,
 (select count(*) from training_absences where player_id=p.id) absagen, (select count(*) from friendships where p.id in (requester_id,addressee_id)) freunde, (select count(*) from physio_appointments where player_id=p.id) termine, md5(row_to_json(p)::text) profil,
 (select count(*) from cycle_checkins where player_id=p.id) zyklus, (select count(*) from exercise_settings where player_id=p.id) geraet
from profiles p where username in ('demo_aaron.mayer48','demo_alina.krause81') order by 1;
