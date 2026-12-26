-- critical r2 F4: genau eine angenommene Freundschaft A -> B, beide ausserhalb von Stichprobe und Vertretern; zurueckgerollt.
begin;
set local search_path = public;
create temp table stich as select id from profiles where role::text = 'player' order by md5(id::text) limit 20;
create temp table rep as select distinct on (team_id) id from profiles order by team_id, id;
create temp table kand as
  select p.id, p.team_id, row_number() over (partition by p.team_id order by p.id) as nr
  from profiles p
  where p.role::text = 'player' and p.id not in (select id from stich) and p.id not in (select id from rep);
create temp table w as
  select (select id from kand where nr = 1 order by team_id limit 1) as a,
         (select id from kand where nr = 1 order by team_id offset 1 limit 1) as b;
insert into friendships (requester_id, addressee_id, status) select a, b, 'accepted' from w;
select 'A=' || a as a, 'B=' || b as b from w;
