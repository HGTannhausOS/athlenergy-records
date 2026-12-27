-- Probe 3: ein Eintrag beim Oeffnen je Ort, mit den Rechten des Nutzers,
-- genau die Zeile, die src/lib/akteProtokoll.ts schreibt
-- (actor_id, player_id, action 'view', subject, bei Verletzung subject_id;
-- insert ohne select -> PostgREST return=minimal, kein RETURNING).
-- Physio: physio/akte, physio/verletzung. Athletiktrainer: admin/akte, admin/verletzung.
-- Eine Transaktion, am Ende rollback.
\pset pager off
\set physio 'c08e1d21-bbd3-4b31-bb00-7757bdc38f17'
\set at '9d3743b5-4d81-41ff-b7e2-41fffe4ab0f5'
\set spieler '3b5e98a3-fb0c-44dd-a8b5-653fe865df3d'
\set injury '3fa6dbf4-34c8-4476-af26-f18fe4334af2'

\echo '=== Stand vor der Transaktion ==='
select count(*) as log_zeilen from public.akte_access_log;
select i.player_id = :'spieler' as verletzung_gehoert_spieler from public.injuries i where i.id = :'injury';

\set ON_ERROR_STOP 1
begin;

\echo '=== Physio (physio/akte, physio/verletzung) ==='
select set_config('request.jwt.claims', json_build_object('sub', :'physio', 'role', 'authenticated')::text, true);
set local role authenticated;
select auth.uid() = :'physio' as uid_ist_physio, current_user, public.can_view_player(:'spieler') as darf_sehen;
insert into public.akte_access_log (actor_id, player_id, action, subject)
values (:'physio', :'spieler', 'view', 'akte');
insert into public.akte_access_log (actor_id, player_id, action, subject, subject_id)
values (:'physio', :'spieler', 'view', 'injury', :'injury');
reset role;

\echo '=== Athletiktrainer (admin/akte, admin/verletzung) ==='
select set_config('request.jwt.claims', json_build_object('sub', :'at', 'role', 'authenticated')::text, true);
set local role authenticated;
select auth.uid() = :'at' as uid_ist_at, current_user, public.can_view_player(:'spieler') as darf_sehen;
insert into public.akte_access_log (actor_id, player_id, action, subject)
values (:'at', :'spieler', 'view', 'akte');
insert into public.akte_access_log (actor_id, player_id, action, subject, subject_id)
values (:'at', :'spieler', 'view', 'injury', :'injury');

\echo '=== Gegenprobe: Eintrag im Namen eines anderen (muss an der Insert-Regel scheitern) ==='
\set ON_ERROR_STOP 0
savepoint fremd;
insert into public.akte_access_log (actor_id, player_id, action, subject)
values (:'physio', :'spieler', 'view', 'akte');
rollback to savepoint fremd;
\echo '=== Gegenprobe: mit RETURNING (select-Regel nur strikter Admin) – zeigt, warum die Hilfe kein select anhaengen darf ==='
savepoint mit_select;
insert into public.akte_access_log (actor_id, player_id, action, subject)
values (:'at', :'spieler', 'view', 'akte') returning id is not null as zurueck;
rollback to savepoint mit_select;
\set ON_ERROR_STOP 1
reset role;

\echo '=== In der Transaktion: vier neue Zeilen ==='
select count(*) as log_zeilen from public.akte_access_log;
select (actor_id = :'physio') as vom_physio, subject, (subject_id = :'injury') as mit_verletzung, count(*)
from public.akte_access_log
where actor_id in (:'physio', :'at') and created_at = now()
group by 1, 2, 3 order by 1, 2;

rollback;

\echo '=== Stand nach dem rollback (muss gleich dem ersten sein) ==='
select count(*) as log_zeilen from public.akte_access_log;
