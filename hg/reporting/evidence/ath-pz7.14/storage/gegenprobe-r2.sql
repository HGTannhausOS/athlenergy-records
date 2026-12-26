-- Gegenprobe zur VORHER-Abfrage (critical r2): Kann jede Spalte die Abweichung
-- zeigen? Drei Stoerungen in EINER Transaktion, am Ende rollback.
\set ON_ERROR_STOP 1
begin;
revoke execute on function public.lesbare_spieler() from anon, authenticated, public;
alter function public.lesbare_spieler_kraft() security invoker;
alter table public.profiles force row level security;
create role probe_ohne_bypass nologin;
grant usage on schema public to probe_ohne_bypass;
grant select on pg_catalog.pg_proc to probe_ohne_bypass;
set local role probe_ohne_bypass;
\i /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz7.14-leseregeln-messwerte/storage/abfrage-r2.sql
reset role;
rollback;
-- Stand danach, nur lesend:
\i /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz7.14-leseregeln-messwerte/storage/abfrage-r2.sql
select count(*) as probe_rolle from pg_roles where rolname = 'probe_ohne_bypass';
