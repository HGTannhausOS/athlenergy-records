-- Nach 0164: Ein Athlet mit (uebriggebliebener) staff_teams-Zeile seiner Mannschaft liest die
-- Akte und das Befinden der Mitspieler ueber can_view_player/coaches_team (ohne Rolle).
-- Zaehlt nur Zeilen, zeigt keine Werte. Alles zurueckgerollt.
begin;
select set_config('x.pb', (select p.id::text from profiles p where p.role='player' and p.team_id is not null
  and exists (select 1 from injuries i join profiles q on q.id = i.player_id where q.team_id = p.team_id and q.id <> p.id) order by p.id limit 1), true);
select 'ohne zuordnung: injuries fremder=' || count(*) from injuries where player_id <> current_setting('x.pb')::uuid
  and player_id in (select id from profiles where team_id = (select team_id from profiles where id = current_setting('x.pb')::uuid));
insert into staff_teams(profile_id, team_id) select id, team_id from profiles where id = current_setting('x.pb')::uuid;
select set_config('request.jwt.claims', json_build_object('sub', current_setting('x.pb'), 'role','authenticated')::text, true);
set local role authenticated;
select 'als athlet mit zuordnung: injuries der mitspieler=' || count(*) from injuries where player_id <> current_setting('x.pb')::uuid;
select 'als athlet mit zuordnung: physio_sessions=' || count(*) from physio_sessions;
select 'als athlet mit zuordnung: wellness_entries fremder=' || count(*) from wellness_entries where player_id <> current_setting('x.pb')::uuid;
rollback;
