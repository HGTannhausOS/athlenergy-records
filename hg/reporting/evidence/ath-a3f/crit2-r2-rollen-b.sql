-- Nachtrag zu r2-rollen.sql: A hat demo-seitig heute schon einen Schmerzbericht, also war "Upsert 1" dort ein Aendern.
-- Hier ein Tag ohne Zeile: Vorhersage erster Upsert ok 1 (Anlegen), Zeilen 0 -> 1; zweiter ok 1, weiter 1 Zeile, pain 6.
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
select 'vorher Zeilen am Tag', count(*) from pain_reports where player_id = 'b408070f-2415-401b-8fd3-8b2a27607bc8' and injury_id = '2d64dd51-3bff-4df4-a651-b0c44e11ad17' and report_date = current_date - 200;
select 'Upsert 1', pg_temp.als('b408070f-2415-401b-8fd3-8b2a27607bc8', format('insert into public.pain_reports (player_id, injury_id, report_date, pain, note) values (%L, %L, %L, 2, null) on conflict (player_id, injury_id, report_date) do update set player_id = excluded.player_id, injury_id = excluded.injury_id, report_date = excluded.report_date, pain = excluded.pain, note = excluded.note', 'b408070f-2415-401b-8fd3-8b2a27607bc8', '2d64dd51-3bff-4df4-a651-b0c44e11ad17', current_date - 200));
select 'nach 1', count(*), max(pain) from pain_reports where player_id = 'b408070f-2415-401b-8fd3-8b2a27607bc8' and report_date = current_date - 200;
select 'Upsert 2', pg_temp.als('b408070f-2415-401b-8fd3-8b2a27607bc8', format('insert into public.pain_reports (player_id, injury_id, report_date, pain, note) values (%L, %L, %L, 6, null) on conflict (player_id, injury_id, report_date) do update set player_id = excluded.player_id, injury_id = excluded.injury_id, report_date = excluded.report_date, pain = excluded.pain, note = excluded.note', 'b408070f-2415-401b-8fd3-8b2a27607bc8', '2d64dd51-3bff-4df4-a651-b0c44e11ad17', current_date - 200));
select 'nach 2', count(*), max(pain) from pain_reports where player_id = 'b408070f-2415-401b-8fd3-8b2a27607bc8' and report_date = current_date - 200;
rollback;
