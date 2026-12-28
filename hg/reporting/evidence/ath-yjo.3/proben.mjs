// critical ath-yjo.3 Runde 1: Schreibweisen gueltigen Postgres-SQL gegen
// pruefeFunktionen der neuen Fassung (aus kopie/scripts/fn.mjs). Jede Probe
// sagt, was richtig waere: "rot" (Fehler muss gemeldet werden) oder "still".
import { pruefeFunktionen, argTypen } from "./kopie/scripts/fn.mjs";

const ruft = (n) => n === "f_app";
const A = { f: "0001_app.sql", s: [
  "create or replace function public.f_app(p_team uuid, p_bis date default null, out anzahl int)",
  "returns int language sql stable security definer set search_path = public as $$",
  "  select 1 where public.can_view_player(p_team)",
  "$$;",
  "grant execute on function public.f_app(uuid, date) to authenticated;",
].join("\n") };
const T = { f: "0002_trigger.sql", s: [
  "create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path = public as $$",
  "begin insert into public.profiles(id) values (new.id); return new; end $$;",
  "revoke execute on function public.handle_new_user() from public, anon, authenticated;",
].join("\n") };
const neu = (s, f = "0003_neu.sql") => ({ f, s });
const mit = (x, s) => ({ f: x.f, s });
const heil = [A, T];
const CHK = "public.can_view_player(p)";

const proben = [
  ["Basis heil", heil, "still"],
  // --- Klasse 1/2: Anlagen und Klauseln
  ["procedure, security definer, ohne Pruefung, ohne search_path", [...heil, neu("create or replace procedure public.h(p uuid) language plpgsql security definer as $$ begin delete from public.profiles where id = p; end $$;")], "rot"],
  ["security definer vor language", [...heil, neu("create function public.h(p uuid) returns int security definer language sql as $$ select 1 $$;")], "rot"],
  ["security definer nach dem Rumpf, set search_path davor", [...heil, neu(`create function public.h(p uuid) returns int set search_path = public as $$ select 1 $$ language sql security definer;`)], "rot"],
  ["EXTERNAL SECURITY DEFINER ohne Pruefung", [...heil, neu("create function public.h(p uuid) returns int language sql external security definer set search_path = public as $$ select 1 $$;")], "rot"],
  ["set search_path to public (mit Pruefung)", [...heil, neu(`create function public.h(p uuid) returns int language sql security definer set search_path to public as $$ select 1 where ${CHK} $$;`)], "still (gueltig)"],
  ["set search_path = '' (mit Pruefung)", [...heil, neu(`create function public.h(p uuid) returns int language sql security definer set search_path = '' as $$ select 1 where ${CHK} $$;`)], "still (gueltig, sicherer)"],
  ["set search_path = public, pg_temp", [...heil, neu(`create function public.h(p uuid) returns int language sql security definer set search_path = public, pg_temp as $$ select 1 where ${CHK} $$;`)], "still"],
  ["set search_path = pg_temp, public", [...heil, neu(`create function public.h(p uuid) returns int language sql security definer set search_path = pg_temp, public as $$ select 1 where ${CHK} $$;`)], "still (gueltig)"],
  ["SET search_path TO 'public' (pg_dump-Stil)", [...heil, neu(`CREATE FUNCTION public.h(p uuid) RETURNS int LANGUAGE sql SECURITY DEFINER SET search_path TO 'public' AS $$ select 1 where ${CHK} $$;`)], "still (gueltig)"],
  ["search_path nur im Rumpf (plpgsql set)", [...heil, neu(`create function public.h(p uuid) returns int language plpgsql security definer as $$ begin set search_path = public; perform ${CHK}; return 1; end $$;`)], "rot"],
  ["Name in Anfuehrungszeichen", [...heil, neu(`create function public."h"(p uuid) returns int language sql security definer set search_path = public as $$ select 1 $$;`)], "rot"],
  ["Schema und Name in Anfuehrungszeichen", [...heil, neu(`create function "public"."h"(p uuid) returns int language sql security definer set search_path = public as $$ select 1 $$;`)], "rot"],
  ["Leerraum um den Punkt: public . h", [...heil, neu(`create function public . h(p uuid) returns int language sql security definer as $$ select 1 $$;`)], "rot"],
  ["Leerraum nach dem Punkt: public. h", [...heil, neu(`create function public. h(p uuid) returns int language sql security definer as $$ select 1 $$;`)], "rot"],
  ["GROSS geschrieben, ohne Pruefung", [...heil, neu("CREATE OR REPLACE FUNCTION PUBLIC.H(P UUID) RETURNS INT LANGUAGE SQL SECURITY DEFINER SET SEARCH_PATH = PUBLIC AS $BODY$ SELECT 1 $BODY$;")], "rot"],
  ["Kommentar zwischen create und function", [...heil, neu("create /* x */ or replace -- y\n function public.h(p uuid) returns int language sql security definer set search_path = public as $$ select 1 $$;")], "rot"],
  ["returns table (...) ohne Pruefung", [...heil, neu("create function public.h(p uuid) returns table (a int, b text) language sql security definer set search_path = public as $$ select 1, 'x' $$;")], "rot"],
  ["returns table (...) mit Pruefung", [...heil, neu(`create function public.h(p uuid) returns table (a int, b text) language sql security definer set search_path = public as $$ select 1, 'x' where ${CHK} $$;`)], "still"],
  ["begin atomic", [...heil, neu("create function public.h(p uuid) returns int language sql security definer set search_path = public begin atomic select 1; end;")], "rot"],
  ["create function im do-Block, ohne Pruefung", [...heil, neu("do $$ begin create function public.h(p uuid) returns int language sql security definer set search_path = public as $f$ select 1 $f$; end $$;")], "rot"],
  ["create function im do-Block, ohne search_path", [...heil, neu(`do $do$ begin create function public.h(p uuid) returns int language sql security definer as $$ select 1 where ${CHK} $$; end $do$;`)], "rot"],
  ["create function im do-Block per execute (dynamisch, benannte Grenze)", [...heil, neu("do $$ begin execute 'create function public.h() returns int language sql security definer as ''select 1'''; end $$;")], "rot (benannt: still)"],
  ["Pruefname nur per perform, Ergebnis verworfen", [...heil, neu(`create function public.h(p uuid) returns int language plpgsql security definer set search_path = public as $$ begin perform ${CHK}; return (select count(*) from public.profiles); end $$;`)], "rot"],
  ["Pruefname nur als Spaltenalias", [...heil, neu("create function public.h(p uuid) returns table(is_admin boolean) language sql security definer set search_path = public as $$ select true as is_admin $$;")], "rot"],
  ["Pruefname in totem Zweig", [...heil, neu(`create function public.h(p uuid) returns int language plpgsql security definer set search_path = public as $$ begin if false and not ${CHK} then raise exception 'x'; end if; return 1; end $$;`)], "rot"],
  // --- Klasse 3: Ausfuehrrecht
  ["mehrere Funktionen in einem grant", [mit(A, A.s.replace("public.f_app(uuid, date)", "public.g(int), public.f_app(uuid, date)"))], "still"],
  ["Vorgabe mit Kommas und Klammern", [mit(A, A.s.replace("p_bis date default null", "p_bis date default make_date(2026, coalesce(null, 1), 1)"))], "still"],
  ["Vorgabe mit = und Ausdruck", [mit(A, A.s.replace("p_bis date default null", "p_bis date = (now() at time zone 'utc')::date"))], "still"],
  ["Vorgabe array[1,2] (Komma in eckigen Klammern)", [mit(A, A.s.replace("p_bis date default null", "p_bis date default null, p_n int[] default array[1,2]").replace("(uuid, date) to", "(uuid, date, int[]) to"))], "still"],
  ["timestamp with time zone mit Namen, grant als timestamptz", [mit(A, A.s.replace("p_bis date default null", "p_bis timestamp with time zone").replace("(uuid, date) to", "(uuid, timestamptz) to"))], "still"],
  ["character(3) vs char(3)", [mit(A, A.s.replace("p_bis date default null", "p_bis character(3)").replace("(uuid, date) to", "(uuid, char(3)) to"))], "still (gleicher Typ)"],
  ["drop … cascade, neu ohne grant", [...heil, neu(`drop function if exists public.f_app(uuid, date) cascade;\ncreate function public.f_app(p_team uuid, p_bis date) returns int language sql security definer set search_path = public as $$ select 1 where public.can_view_player(p_team) $$;`)], "rot"],
  ["drop ohne Argumentliste, neu ohne grant", [...heil, neu(`drop function f_app;\ncreate function public.f_app(p_team uuid, p_bis date) returns int language sql security definer set search_path = public as $$ select 1 where public.can_view_player(p_team) $$;`)], "rot"],
  ["drop zweier Funktionen in einer Anweisung", [...heil, neu("drop function public.g(int), public.f_app(uuid, date);")], "rot"],
  ["revoke all privileges from authenticated", [...heil, neu("revoke all privileges on function public.f_app(uuid,date) from authenticated;")], "rot"],
  ["revoke on all functions from public, authenticated", [...heil, neu("revoke execute on all functions in schema public from public, authenticated;")], "rot"],
  ["revoke von \"authenticated\" in Anfuehrungszeichen", [...heil, neu('revoke execute on function public."f_app"(uuid, date) from "authenticated";')], "rot"],
  ["revoke in do-Block", [...heil, neu("do $$ begin revoke execute on function public.f_app(uuid, date) from authenticated; end $$;")], "rot"],
  ["revoke usage on schema public from authenticated", [...heil, neu("revoke usage on schema public from authenticated;")], "rot"],
  ["drop … , neu, grant nur im Rumpf einer nie gerufenen Funktion", [...heil, neu(`drop function public.f_app(uuid, date);\ncreate function public.f_app(p_team uuid, p_bis date) returns int language sql security definer set search_path = public as $$ select 1 where public.can_view_player(p_team) $$;\ncreate function public.wartung() returns void language plpgsql as $$ begin grant execute on function public.f_app(uuid, date) to authenticated; end $$;`)], "rot"],
  ["grant nur an public (nicht authenticated)", [mit(A, A.s.replace("to authenticated", "to public"))], "still (PUBLIC schliesst authenticated ein)"],
  ["grant an anderes Schema x.f_app", [mit(A, A.s.replace("public.f_app(uuid, date)", "x.f_app(uuid, date)"))], "rot"],
  ["grant on all functions in schema x", [mit(A, A.s.replace("function public.f_app(uuid, date)", "all functions in schema x"))], "rot"],
  ["grant to group authenticated", [mit(A, A.s.replace("to authenticated", "to group authenticated"))], "still (gueltig)"],
  ["grant mit grant option", [mit(A, A.s.replace("to authenticated", "to authenticated with grant option"))], "still"],
  ["alter function … owner to postgres", [...heil, neu("alter function public.f_app(uuid, date) owner to postgres;")], "still (harmlos, Entscheidung: rot)"],
  ["alter function … set search_path = public (Linter-Fix)", [...heil, neu("alter function public.f_app(uuid, date) set search_path = public;")], "still (harmlos, Entscheidung: rot)"],
  ["alter procedure … security definer", [...heil, neu("create procedure public.pr() language sql as $$ select 1 $$;\nalter procedure public.pr() security definer;")], "rot"],
  // --- Trigger in EXEMPT
  ["Trigger: revoke nur authenticated, anon nur ueber globalen Entzug (Form 0155)", [mit(T, T.s.replace("from public, anon, authenticated", "from authenticated")), neu("revoke all on all routines in schema public from anon, public;", "0009_entzug.sql")], "rot (alt: rot)"],
  ["Trigger: globaler Entzug VOR der Anlage", [neu("revoke all on all routines in schema public from anon, public;", "0000_entzug.sql"), A, mit(T, T.s.replace("from public, anon, authenticated", "from authenticated"))], "rot"],
  ["Trigger: drop und neu angelegt nach dem revoke", [...heil, neu("drop function public.handle_new_user();\ncreate function public.handle_new_user() returns trigger language plpgsql security definer set search_path = public as $$ begin return new; end $$;")], "rot"],
];

let n = 0;
for (const [name, dateien, soll] of proben) {
  const f = pruefeFunktionen(dateien, ruft);
  const ist = f.length ? "rot" : "still";
  const passt = soll.startsWith(ist);
  if (!passt) n++;
  console.log(`${passt ? "  " : "!!"} ${name}: soll ${soll}, ist ${ist}${f.length ? ` — ${f.join(" | ").slice(0, 260)}` : ""}`);
}
console.log(`\n${n} Proben weichen ab`);
console.log("argTypen('p int[] default array[1,2]') =", JSON.stringify(argTypen("p int[] default array[1,2]")));
console.log("argTypen('p character(3)') =", JSON.stringify(argTypen("p character(3)")), "argTypen('char(3)') =", JSON.stringify(argTypen("char(3)")));
