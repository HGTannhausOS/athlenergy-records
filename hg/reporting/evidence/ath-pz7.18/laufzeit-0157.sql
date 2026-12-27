-- Laufzeit von public.block_week_cells (was gerade eingespielt ist), als
-- Athletiktrainer (security invoker, Zeilenrechte aktiv), am Testblock aus
-- probe-0157.sql: alle 83 Plaene, alle Tage mit Datum. Zurueckgerollt.
-- Je 1 Aufwaermlauf, dann 9 Messungen; ausgegeben: Median, min, max in ms.
\set ON_ERROR_STOP 1
begin;
insert into training_blocks(id, team_id, title, start_date, weeks_count)
select '00000000-0000-0000-0000-0000000001b1', id, 'Probe 0157', '2026-11-02', 8 from teams order by name limit 1;
update training_plans set block_id = '00000000-0000-0000-0000-0000000001b1';
update training_days set date = '2026-11-02'::date + (week - 1) * 7 + (weekday - 1);
analyze training_days; analyze training_plans;
select set_config('request.jwt.claims', json_build_object('sub', (select id from profiles where role = 'athletic_trainer' order by id limit 1), 'role', 'authenticated')::text, true);
set local role authenticated;
do $m$
declare
  t0 timestamptz; i int; ms numeric[]; z int; fenster record;
begin
  for fenster in select * from (values ('eine Woche (Woche 6)', date '2026-12-07', date '2026-12-13'),
                                       ('ganzer Block (8 Wochen)', date '2026-11-02', date '2026-12-31')) v(name, von, bis) loop
    ms := '{}';
    perform count(*) from public.block_week_cells('00000000-0000-0000-0000-0000000001b1', fenster.von, fenster.bis);
    for i in 1..9 loop
      t0 := clock_timestamp();
      select count(*) into z from public.block_week_cells('00000000-0000-0000-0000-0000000001b1', fenster.von, fenster.bis);
      ms := ms || round(extract(epoch from clock_timestamp() - t0) * 1000, 1);
    end loop;
    raise notice '% | Zeilen % | Median % ms | min % | max %', fenster.name, z,
      (select x from unnest(ms) x order by x offset 4 limit 1), (select min(x) from unnest(ms) x), (select max(x) from unnest(ms) x);
  end loop;
end
$m$;
rollback;
