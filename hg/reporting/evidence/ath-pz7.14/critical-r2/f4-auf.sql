-- critical r2 F4: Freundschaften mit Betreuern, ohne Mannschaft und ausserhalb der Stichprobe; alles in einer Transaktion, die zurueckgerollt wird.
begin;
set local search_path = public;
create temp table stich as select id from profiles where role::text = 'player' order by md5(id::text) limit 20;
create temp table rep as select distinct on (team_id) id from profiles order by team_id, id;
create temp table kand as
  select p.id, p.team_id, row_number() over (partition by p.team_id order by p.id) as nr
  from profiles p
  where p.role::text = 'player' and p.id not in (select id from stich) and p.id not in (select id from rep);
-- A (Anfrage) und B (angefragt): zwei Spieler ausserhalb von Stichprobe und Vertretern, verschiedene Mannschaften
create temp table w as
  select (select id from kand where nr = 1 order by team_id limit 1) as a,
         (select id from kand where nr = 1 order by team_id offset 1 limit 1) as b,
         (select id from kand where nr = 2 order by team_id offset 2 limit 1) as c,
         (select id from kand where nr = 3 order by team_id offset 3 limit 1) as d,
         (select id from kand where nr = 4 order by team_id offset 4 limit 1) as e,
         (select id from profiles where role::text = 'trainer' order by id limit 1) as trainer,
         (select id from profiles where role::text = 'admin' order by id limit 1) as admin,
         (select id from profiles where role::text = 'physio' order by id limit 1) as physio,
         (select id from profiles where role::text = 'athletic_trainer' order by id limit 1) as at;
-- D ohne Mannschaft (Trigger aus, nur fuer diese Zeile)
set local session_replication_role = replica;
update profiles set team_id = null where id = (select d from w);
set local session_replication_role = origin;
insert into friendships (requester_id, addressee_id, status)
select a, b, 'accepted' from w
union all select trainer, c, 'accepted' from w      -- Betreuer fragt Spieler einer anderen Mannschaft an
union all select e, physio, 'accepted' from w       -- Spieler fragt Physio an
union all select admin, at, 'accepted' from w       -- Betreuer unter sich
union all select d, e, 'accepted' from w            -- Spieler ohne Mannschaft
union all select c, a, 'pending' from w;            -- offen: darf nicht zaehlen
select (select count(*) from stich) stich, (select count(*) from rep) rep,
       (select count(*) from friendships where status = 'accepted') angenommen,
       (select count(*) from profiles where team_id is null) ohne_mannschaft,
       (select a in (select id from stich) or b in (select id from stich) from w) ab_in_stichprobe;
-- Pruefen, dass A und B wirklich nur ueber die Freundeszweige in die Schleife kommen
select count(*) filter (where x.id = w.a) as a_ohne_freundeszweig, count(*) filter (where x.id = w.b) as b_ohne_freundeszweig
from w, ((select id from profiles where role::text <> 'player')
          union (select v.id from (select distinct on (p.team_id) p.team_id, p.id from profiles p order by p.team_id, p.id) v)
          union (select id from profiles where role::text = 'player' order by md5(id::text) limit 20)) x;
