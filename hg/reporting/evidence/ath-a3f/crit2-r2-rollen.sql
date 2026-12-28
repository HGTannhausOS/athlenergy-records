-- critical ath-a3f Runde 2: Befund a, Probe aus Runde 1 mit jeder Rolle wiederholt.
-- Vorhersage (vor dem Lauf geschrieben):
--   T, AT, PH, ADM: jedes INSERT/Upsert (mit und ohne injury_id, an Verletzung von A) -> 42501;
--     UPDATE auf eine vorhandene eigene Zeile (als postgres angelegt) -> 0 Zeilen.
--   A (player, Eigentuemer der offenen Verletzung): Upsert Schmerz 1. am Tag -> 1, 2. am Tag -> 1 (pain neu),
--     Haken 1. -> 1, 2. -> 1; je genau 1 Zeile in der Tabelle.
--   B (player) legt fuer A an -> 42501; A aendert player_id auf B -> 0 Zeilen (USING ok, WITH CHECK verletzt -> 42501).
--   Rollenwechsel: A wird trainer -> Upsert 42501, UPDATE der eigenen Zeile 0;
--     T wird player -> T legt fuer sich an -> 1 (Regel fragt die Rolle von jetzt).
--   A mit staff_teams-Zeile: Upsert weiter 1; can_treat_player(A) bleibt false fuer A als Behandelnder.
-- Alles zurueckgerollt.
\set ON_ERROR_STOP on
begin;
create function pg_temp.als(sub uuid, q text) returns text language plpgsql as $f$
declare n bigint;
begin
  perform set_config('request.jwt.claims', json_build_object('sub', sub, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  begin
    execute q;
    get diagnostics n = row_count;
    execute 'reset role';
    return 'ok ' || n;
  exception when others then
    execute 'reset role';
    return 'ERR ' || sqlstate;
  end;
end $f$;

-- Kennungen
create temp table k as select
  'b408070f-2415-401b-8fd3-8b2a27607bc8'::uuid as a,   -- player, offene Verletzung
  '2d64dd51-3bff-4df4-a651-b0c44e11ad17'::uuid as inj,
  'cdeef0bd-f4a9-4599-a172-1769e53e8aea'::uuid as b,   -- player, gleiche Mannschaft
  '0a48e2d5-b432-4187-a39f-ba53eab53053'::uuid as t,
  '888b8997-972d-4bba-945c-11a354db1499'::uuid as at,
  'f7e79853-481f-4f54-99bc-86611766fd75'::uuid as ph,
  '0f39a036-493f-40a8-a101-098b6b5d9447'::uuid as adm;
grant select on k to authenticated;

-- Vorbedingung
select 'vorher', (select count(*) from pain_reports where injury_id=(select inj from k)) pr_inj,
       (select count(*) from rehab_plan_checks where injury_id=(select inj from k)) hk_inj,
       (select status from injuries where id=(select inj from k)) status;

-- 1) Vier Betreuerrollen
create temp table r(probe text, ergebnis text);
grant all on r to authenticated;
do $$
declare k record; rol record; d date := current_date - 30;
begin
  select * into k from k;
  for rol in select * from (values ('T', k.t), ('AT', k.at), ('PH', k.ph), ('ADM', k.adm)) v(n, id) loop
    insert into r values (rol.n || ' Schmerz an Verletzung A',
      pg_temp.als(rol.id, format('insert into public.pain_reports (player_id, injury_id, report_date, pain) values (%L, %L, %L, 9)', rol.id, k.inj, d)));
    insert into r values (rol.n || ' Schmerz ohne Verletzung',
      pg_temp.als(rol.id, format('insert into public.pain_reports (player_id, injury_id, report_date, pain) values (%L, null, %L, 9)', rol.id, d)));
    insert into r values (rol.n || ' Schmerz Upsert an Verletzung A',
      pg_temp.als(rol.id, format('insert into public.pain_reports (player_id, injury_id, report_date, pain, note) values (%L, %L, %L, 9, null) on conflict (player_id, injury_id, report_date) do update set player_id = excluded.player_id, injury_id = excluded.injury_id, report_date = excluded.report_date, pain = excluded.pain, note = excluded.note', rol.id, k.inj, d)));
    insert into r values (rol.n || ' Haken an Verletzung A',
      pg_temp.als(rol.id, format('insert into public.rehab_plan_checks (injury_id, player_id, check_date) values (%L, %L, %L)', k.inj, rol.id, d)));
    insert into r values (rol.n || ' Haken Upsert an Verletzung A',
      pg_temp.als(rol.id, format('insert into public.rehab_plan_checks (injury_id, player_id, check_date) values (%L, %L, %L) on conflict (injury_id, player_id, check_date) do update set injury_id = excluded.injury_id, player_id = excluded.player_id, check_date = excluded.check_date', k.inj, rol.id, d)));
    -- vorhandene eigene Zeile (als postgres, wie eine Zeile von vor 0166)
    insert into public.pain_reports (player_id, injury_id, report_date, pain) values (rol.id, k.inj, d - 1, 5);
    insert into public.rehab_plan_checks (injury_id, player_id, check_date) values (k.inj, rol.id, d - 1);
    insert into r values (rol.n || ' aendert eigene alte Schmerzzeile',
      pg_temp.als(rol.id, format('update public.pain_reports set pain = 0 where player_id = %L', rol.id)));
    insert into r values (rol.n || ' aendert eigenen alten Haken',
      pg_temp.als(rol.id, format('update public.rehab_plan_checks set check_date = check_date - 100 where player_id = %L', rol.id)));
    insert into r values (rol.n || ' Upsert auf eigene alte Schmerzzeile',
      pg_temp.als(rol.id, format('insert into public.pain_reports (player_id, injury_id, report_date, pain) values (%L, %L, %L, 1) on conflict (player_id, injury_id, report_date) do update set pain = excluded.pain', rol.id, k.inj, d - 1)));
  end loop;
end $$;
select 'Wirkung Betreuer', (select count(*) from pain_reports p join k on p.player_id in (k.t,k.at,k.ph,k.adm)) pr_zeilen,
  (select count(*) from pain_reports p join k on p.player_id in (k.t,k.at,k.ph,k.adm) where pain <> 5) pr_geaendert,
  (select count(*) from rehab_plan_checks c join k on c.player_id in (k.t,k.at,k.ph,k.adm)) hk_zeilen,
  (select count(*) from rehab_plan_checks c join k on c.player_id in (k.t,k.at,k.ph,k.adm) where check_date < current_date - 100) hk_geaendert;

-- 2) Athlet A: Upsert wie PostgREST, erster und zweiter am selben Tag
do $$
declare k record; d date := current_date;
begin
  select * into k from k;
  insert into r values ('A Schmerz Upsert 1',
    pg_temp.als(k.a, format('insert into public.pain_reports (player_id, injury_id, report_date, pain, note) values (%L, %L, %L, 3, null) on conflict (player_id, injury_id, report_date) do update set player_id = excluded.player_id, injury_id = excluded.injury_id, report_date = excluded.report_date, pain = excluded.pain, note = excluded.note', k.a, k.inj, d)));
  insert into r values ('A Schmerz Upsert 2',
    pg_temp.als(k.a, format('insert into public.pain_reports (player_id, injury_id, report_date, pain, note) values (%L, %L, %L, 7, %L) on conflict (player_id, injury_id, report_date) do update set player_id = excluded.player_id, injury_id = excluded.injury_id, report_date = excluded.report_date, pain = excluded.pain, note = excluded.note', k.a, k.inj, d, 'zweiter')));
  insert into r values ('A Haken Upsert 1',
    pg_temp.als(k.a, format('insert into public.rehab_plan_checks (injury_id, player_id, check_date) values (%L, %L, %L) on conflict (injury_id, player_id, check_date) do update set injury_id = excluded.injury_id, player_id = excluded.player_id, check_date = excluded.check_date', k.inj, k.a, d)));
  insert into r values ('A Haken Upsert 2',
    pg_temp.als(k.a, format('insert into public.rehab_plan_checks (injury_id, player_id, check_date) values (%L, %L, %L) on conflict (injury_id, player_id, check_date) do update set injury_id = excluded.injury_id, player_id = excluded.player_id, check_date = excluded.check_date', k.inj, k.a, d)));
  insert into r values ('B legt Schmerz fuer A an',
    pg_temp.als(k.b, format('insert into public.pain_reports (player_id, injury_id, report_date, pain) values (%L, %L, %L, 9)', k.a, k.inj, d - 2)));
  insert into r values ('B legt Haken fuer A an',
    pg_temp.als(k.b, format('insert into public.rehab_plan_checks (injury_id, player_id, check_date) values (%L, %L, %L)', k.inj, k.a, d - 2)));
  insert into r values ('A schreibt Schmerz B zu',
    pg_temp.als(k.a, format('update public.pain_reports set player_id = %L where player_id = %L and report_date = %L', k.b, k.a, d)));
  insert into r values ('A schreibt Haken B zu',
    pg_temp.als(k.a, format('update public.rehab_plan_checks set player_id = %L where player_id = %L and check_date = %L', k.b, k.a, d)));
end $$;
select 'Wirkung A', (select count(*) || ' Zeilen, pain ' || string_agg(pain::text || '/' || coalesce(note,'-'), ',') from pain_reports p join k on p.player_id = k.a and p.report_date = current_date and p.injury_id = k.inj) pr,
  (select count(*) from rehab_plan_checks c join k on c.player_id = k.a and c.check_date = current_date) hk,
  (select count(*) from pain_reports p join k on p.player_id = k.b) pr_bei_b,
  (select count(*) from rehab_plan_checks c join k on c.player_id = k.b) hk_bei_b;

-- 3) A mit staff_teams-Zeile seiner Mannschaft
insert into staff_teams (profile_id, team_id) select k.a, p.team_id from k join profiles p on p.id = k.a;
do $$
declare k record; d date := current_date - 3;
begin
  select * into k from k;
  insert into r values ('A+staff Schmerz Upsert',
    pg_temp.als(k.a, format('insert into public.pain_reports (player_id, injury_id, report_date, pain) values (%L, %L, %L, 4) on conflict (player_id, injury_id, report_date) do update set pain = excluded.pain', k.a, k.inj, d)));
  insert into r values ('A+staff Haken Upsert',
    pg_temp.als(k.a, format('insert into public.rehab_plan_checks (injury_id, player_id, check_date) values (%L, %L, %L) on conflict (injury_id, player_id, check_date) do update set check_date = excluded.check_date', k.inj, k.a, d)));
  insert into r values ('A+staff Schmerz fuer B',
    pg_temp.als(k.a, format('insert into public.pain_reports (player_id, injury_id, report_date, pain) values (%L, null, %L, 4)', k.b, d)));
  insert into r values ('A+staff Haken fuer B an Verletzung A',
    pg_temp.als(k.a, format('insert into public.rehab_plan_checks (injury_id, player_id, check_date) values (%L, %L, %L)', k.inj, k.b, d)));
end $$;
delete from staff_teams where profile_id = (select a from k);

-- 4) Rollenwechsel (als postgres; authenticated hat kein UPDATE auf profiles.role)
update profiles set role = 'trainer' where id = (select a from k);
update profiles set role = 'player' where id = (select t from k);
do $$
declare k record; d date := current_date - 4;
begin
  select * into k from k;
  insert into r values ('A jetzt trainer: Schmerz Upsert',
    pg_temp.als(k.a, format('insert into public.pain_reports (player_id, injury_id, report_date, pain) values (%L, %L, %L, 4) on conflict (player_id, injury_id, report_date) do update set pain = excluded.pain', k.a, k.inj, d)));
  insert into r values ('A jetzt trainer: aendert eigene Zeile von heute',
    pg_temp.als(k.a, format('update public.pain_reports set pain = 0 where player_id = %L and report_date = current_date', k.a)));
  insert into r values ('A jetzt trainer: Haken',
    pg_temp.als(k.a, format('insert into public.rehab_plan_checks (injury_id, player_id, check_date) values (%L, %L, %L)', k.inj, k.a, d)));
  insert into r values ('T jetzt player: Schmerz fuer sich ohne Verletzung',
    pg_temp.als(k.t, format('insert into public.pain_reports (player_id, injury_id, report_date, pain) values (%L, null, %L, 4)', k.t, d)));
  insert into r values ('T jetzt player: Haken an Verletzung A',
    pg_temp.als(k.t, format('insert into public.rehab_plan_checks (injury_id, player_id, check_date) values (%L, %L, %L)', k.inj, k.t, d)));
end $$;

-- 5) Rolle kann der Athlet nicht selbst setzen
do $$
declare k record;
begin
  select * into k from k;
  insert into r values ('B setzt eigene Rolle trainer',
    pg_temp.als(k.b, format('update public.profiles set role = %L where id = %L', 'trainer', k.b)));
end $$;

select probe, ergebnis from r order by ctid;
rollback;
