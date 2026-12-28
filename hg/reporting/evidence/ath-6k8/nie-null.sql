-- Nie null: can_enter_player und can_edit_player_meta fuer Konten ohne
-- Profil, ohne Mannschaft, Athleten ohne Mannschaft, unbekannte und leere
-- Ziele. Alles in einer Transaktion, zurueckgerollt.
begin;
create temp table faelle (fall text, sub uuid, ziel uuid);
-- Konten
with
  admin as (select id from profiles where role::text = 'admin' order by id limit 1),
  trainer as (select id, team_id from profiles where role::text = 'trainer' and team_id is not null order by id limit 1),
  at as (select id from profiles where role::text = 'athletic_trainer' order by id limit 1),
  physio as (select id from profiles where role::text = 'physio' order by id limit 1),
  ath as (select id from profiles where role::text = 'player' and team_id = (select team_id from trainer) order by id limit 1),
  ath_ohne as (select id from profiles where role::text = 'player' and team_id = (select team_id from trainer) order by id offset 1 limit 1)
insert into faelle
select 'kein Profil -> Athlet', '00000000-0000-0000-0000-00000000dead'::uuid, (select id from ath)
union all select 'Admin -> Athlet ohne Mannschaft', (select id from admin), (select id from ath_ohne)
union all select 'Trainer -> Athlet ohne Mannschaft', (select id from trainer), (select id from ath_ohne)
union all select 'AT -> Athlet ohne Mannschaft', (select id from at), (select id from ath_ohne)
union all select 'Trainer ohne Mannschaft -> Athlet', (select id from trainer), (select id from ath)
union all select 'Physio -> Athlet', (select id from physio), (select id from ath)
union all select 'Athlet -> sich selbst', (select id from ath), (select id from ath)
union all select 'Admin -> unbekannt', (select id from admin), '00000000-0000-0000-0000-00000000beef'::uuid
union all select 'Admin -> null', (select id from admin), null
union all select 'AT -> null', (select id from at), null
union all select 'ohne Anmeldung -> Athlet', null, (select id from ath);
-- Athlet ohne Mannschaft; Trainer ohne Mannschaft erst nach seinen Faellen mit Mannschaft
update profiles set team_id = null where id = (select ziel from faelle where fall = 'Admin -> Athlet ohne Mannschaft');
create temp table ergebnis (fall text, enter boolean, meta boolean, enter_null boolean, meta_null boolean);
grant all on ergebnis to authenticated;
grant select on faelle to authenticated;
do $$
declare r record; e boolean; m boolean;
begin
  for r in select * from faelle order by fall loop
    if r.fall = 'Trainer ohne Mannschaft -> Athlet' then
      update profiles set team_id = null where id = r.sub;
    end if;
    perform set_config('request.jwt.claims', coalesce(json_build_object('sub', r.sub, 'role', 'authenticated')::text, ''), true);
    execute 'set local role authenticated';
    e := public.can_enter_player(r.ziel);
    m := public.can_edit_player_meta(r.ziel);
    execute 'reset role';
    insert into ergebnis values (r.fall, e, m, e is null, m is null);
  end loop;
end $$;
select fall || ' | enter=' || coalesce(enter::text, 'NULL') || ' meta=' || coalesce(meta::text, 'NULL') from ergebnis order by fall;
select 'NULL-Ergebnisse: ' || count(*) filter (where enter_null or meta_null) || ' von ' || count(*) from ergebnis;
rollback;
