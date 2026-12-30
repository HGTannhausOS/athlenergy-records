-- Laufzeit der Lesewege eines Freundes, lokal, zurueckgerollt (ath-l31, storage 1).
-- P = erster Athlet mit Mannschaft, Q = erster Athlet einer anderen Mannschaft
-- mit Diagnostik und e1RM; Freundschaft P–Q nur in dieser Transaktion.
begin;
create temp table zz_paar on commit drop as
select p.id as p, q.id as q
  from (select id, team_id from public.profiles where role::text = 'player' and team_id is not null order by id limit 1) p
  cross join lateral (
    select x.id from public.profiles x
     where x.role::text = 'player' and x.team_id is not null and x.team_id <> p.team_id
       and exists (select 1 from public.diagnostics d where d.player_id = x.id)
       and exists (select 1 from public.estimated_1rm e where e.player_id = x.id)
     order by x.id limit 1) q;
grant select on zz_paar to authenticated;
insert into public.friendships (requester_id, addressee_id, status) select p, q, 'accepted' from zz_paar;
select set_config('request.jwt.claims', json_build_object('sub', (select p from zz_paar), 'role', 'authenticated')::text, true);
set local role authenticated;
explain (analyze, costs off, timing off, summary off) select id from public.diagnostics where player_id = (select q from zz_paar);
explain (analyze, costs off, timing off, summary off) select id from public.estimated_1rm where player_id = (select q from zz_paar);
rollback;
