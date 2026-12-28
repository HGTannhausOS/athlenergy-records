-- Je Konto (alle Profile) die sichtbaren Zeilen der vier Tabellen, als echter
-- Nutzer (authenticated, Zeilenrechte aktiv). Ergebnis in pg_temp.lesen_<stand>.
-- Vorher: \set stand <name>
create temp table if not exists lesen (stand text, konto uuid, rolle text, tabelle text, n bigint);
do $l$
declare
  r record; t text; n bigint;
  erg text[] := '{}';
begin
  for r in select id, role::text as rolle from profiles order by id loop
    foreach t in array array['injury_events', 'daily_loads', 'cmj_tests', 'submax_hr_tests'] loop
      perform set_config('request.jwt.claims', json_build_object('sub', r.id, 'role', 'authenticated')::text, true);
      execute 'set local role authenticated';
      execute format('select count(*) from public.%I', t) into n;
      execute 'reset role';
      insert into lesen values (current_setting('kritik.stand'), r.id, r.rolle, t, n);
    end loop;
  end loop;
end
$l$;
select 'LESEN ' || current_setting('kritik.stand') || ': ' || count(*) || ' Mengen, Summe ' || sum(n) from lesen where stand = current_setting('kritik.stand');
