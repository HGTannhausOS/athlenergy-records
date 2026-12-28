-- Wann sieht die Rolle des Auftrags die Zeilen? (Selbstpruefung 0162, Teil 5.)
-- Als postgres, zurueckgerollt: ein Beginn von gestern (Ausloeser aus), dann
-- training_starts_loeschen unter vier Lagen. „bedingung“ ist der Ausdruck der
-- Selbstpruefung fuer die gerade aktive Rolle; geloescht ist die Rueckgabe.
-- Lauf 1 dieser Datei (erste Fassung) zeigte: postgres loescht auch unter
-- force row level security, weil postgres bypassrls hat.
create temp table probe_ziel as
select e.id as eid, pl.player_id as pid
  from training_exercises e join training_days d on d.id = e.day_id join training_plans pl on pl.id = d.plan_id
 where not e.is_warmup order by e.id limit 1;
grant select on probe_ziel to public;
alter table training_starts disable trigger training_starts_tag;
insert into training_starts(training_exercise_id, player_id, gemeldet_am)
  select eid, pid, (now() at time zone 'Europe/Berlin')::date - 1 from probe_ziel;
alter table training_starts enable trigger training_starts_tag;
create function pg_temp.bedingung() returns boolean language sql as $f$
  select r.rolsuper or r.rolbypassrls or (c.relowner = r.oid and not c.relforcerowsecurity)
    from pg_class c, pg_roles r where c.oid = 'public.training_starts'::regclass and r.rolname = current_user $f$;
-- Eine Rolle ohne bypassrls, als Eigentuemerin der Tabelle.
create role zz_ohne_bypass nologin nobypassrls;
grant zz_ohne_bypass to postgres;
-- create: ALTER ... OWNER verlangt es von der neuen Eigentuemerin (Lauf 2:
-- „permission denied for schema public“ ohne).
grant usage, create on schema public to zz_ohne_bypass;
alter table public.training_starts owner to zz_ohne_bypass;
grant execute on function public.training_starts_loeschen() to zz_ohne_bypass;
grant execute on function pg_temp.bedingung() to zz_ohne_bypass;

savepoint a;
select 'L1 postgres (bypassrls), ohne force:           bedingung=' || pg_temp.bedingung() || ' geloescht=' || public.training_starts_loeschen();
rollback to savepoint a;
alter table public.training_starts force row level security;
select 'L2 postgres (bypassrls), mit force:            bedingung=' || pg_temp.bedingung() || ' geloescht=' || public.training_starts_loeschen();
rollback to savepoint a;
set local role zz_ohne_bypass;
select 'L3 Eigentuemer ohne bypassrls, ohne force:     bedingung=' || pg_temp.bedingung() || ' geloescht=' || public.training_starts_loeschen();
reset role;
rollback to savepoint a;
alter table public.training_starts force row level security;
set local role zz_ohne_bypass;
select 'L4 Eigentuemer ohne bypassrls, mit force:      bedingung=' || pg_temp.bedingung() || ' geloescht=' || public.training_starts_loeschen();
reset role;
