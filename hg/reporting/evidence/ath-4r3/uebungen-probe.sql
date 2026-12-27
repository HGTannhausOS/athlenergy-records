-- athlet_uebungen / athlet_uebung_saetze (0145) mit den synthetischen Saetzen.
-- Als der Athlet selbst, als fremder Athlet, als Athletiktrainer; dazu die
-- Sollwerte direkt aus training_logs (als postgres). Zurueckgerollt.
begin;
create temp table k as
  select (select min(player_id::text)::uuid from public.training_logs where weight_left is not null) as p;
insert into k select null;  -- Platzhalter, gleich ersetzt
delete from k where p is null;
alter table k add column q uuid, add column at uuid, add column ex uuid;
update k set q = (select min(l.player_id::text)::uuid from public.training_logs l
                  join public.profiles a on a.id = l.player_id
                  where a.team_id is distinct from (select team_id from public.profiles where id = k.p)),
             at = (select id from public.profiles where username = 'lokal.at'),
             ex = (select te.exercise_id from public.training_logs l join public.training_exercises te on te.id = l.training_exercise_id
                   where l.player_id = k.p and l.weight_left is not null limit 1);
grant select on k to authenticated;

select 'soll' as wer,
  (select count(distinct te.exercise_id) from public.training_logs l join public.training_exercises te on te.id = l.training_exercise_id where l.player_id = k.p) as uebungen,
  (select count(*) from public.training_logs l join public.training_exercises te on te.id = l.training_exercise_id where l.player_id = k.p and te.exercise_id = k.ex) as saetze_der_uebung,
  (select count(*) from public.training_logs l join public.training_exercises te on te.id = l.training_exercise_id where l.player_id = k.p and te.exercise_id = k.ex and l.weight_left is not null) as davon_mit_seitengewicht
from k;

select set_config('request.jwt.claims', (select json_build_object('sub', p::text, 'role', 'authenticated')::text from k), true);
select set_config('request.jwt.claim.sub', (select p::text from k), true);
set local role authenticated;
select 'athlet selbst' as wer,
  jsonb_array_length(public.athlet_uebungen((select p from k))) as uebungen,
  jsonb_array_length(public.athlet_uebung_saetze((select p from k), (select ex from k))) as saetze_der_uebung,
  (select count(*) from jsonb_array_elements(public.athlet_uebung_saetze((select p from k), (select ex from k))) x where x->>'weight_left' is not null) as davon_mit_seitengewicht;
reset role;

select set_config('request.jwt.claims', (select json_build_object('sub', q::text, 'role', 'authenticated')::text from k), true);
select set_config('request.jwt.claim.sub', (select q::text from k), true);
set local role authenticated;
select 'fremder athlet' as wer,
  jsonb_array_length(public.athlet_uebungen((select p from k))) as uebungen,
  jsonb_array_length(public.athlet_uebung_saetze((select p from k), (select ex from k))) as saetze_der_uebung;
reset role;

select set_config('request.jwt.claims', (select json_build_object('sub', at::text, 'role', 'authenticated')::text from k), true);
select set_config('request.jwt.claim.sub', (select at::text from k), true);
set local role authenticated;
select 'athletiktrainer' as wer,
  jsonb_array_length(public.athlet_uebungen((select p from k))) as uebungen,
  jsonb_array_length(public.athlet_uebung_saetze((select p from k), (select ex from k))) as saetze_der_uebung;
reset role;
rollback;
