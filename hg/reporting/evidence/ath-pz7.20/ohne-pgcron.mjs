// Was 0162 ohne pg_cron tut (ath-pz7.20, storage 2). Zwei Kopien der echten
// Datei, je eine Stelle verfaelscht:
//   a) Vorpruefung sucht eine Erweiterung, die es nicht gibt (Projekt bietet
//      pg_cron nicht an);
//   b) `create extension` auf einen unbekannten Namen (Vorpruefung gruen,
//      Anlegen scheitert, wie an einem fehlenden Recht).
// Je zwei Arten zu schicken: psql ohne Abbruch beim ersten Fehler (Zeile fuer
// Zeile, wie ein Editor, der weitermacht) und die ganze Datei als EIN
// Abfragetext (psql -c). Danach: Tabelle, Funktionen, Auftrag da? Laeuft nur
// auf einem Stand OHNE 0162 (sonst ist „nichts da“ keine Aussage).
import { readFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
const datei = readFileSync("/Users/lukaslue/orca/workspaces/athlenergy/ath-pz720/supabase/migrations/0162_beginn_je_uebung.sql", "utf8");
const ersetze = (alt, neu) => {
  if (datei.split(alt).length !== 2) throw new Error(`nicht genau einmal: ${alt}`);
  return datei.replace(alt, neu);
};
const kopien = {
  "a Vorpruefung": ersetze("pg_available_extensions where name = 'pg_cron') then", "pg_available_extensions where name = 'pg_cron_gibt_es_nicht') then"),
  "b create extension": ersetze("create extension if not exists pg_cron;", "create extension if not exists pg_cron_gibt_es_nicht;"),
};
const psql = (args, input) => spawnSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-d", "postgres", "-X", ...args], { input, encoding: "utf8" });
const stand = () => psql(["-At", "-c", "select concat_ws(' | ', 'tabelle=' || (to_regclass('public.training_starts') is not null), 'tag=' || (to_regprocedure('public.training_starts_tag()') is not null), 'loeschen=' || (to_regprocedure('public.training_starts_loeschen()') is not null), 'auftraege=' || (select count(*) from cron.job where jobname = 'beginne_loeschen'), 'cron_jobs_gesamt=' || (select count(*) from cron.job))"]).stdout.trim();
console.log(`vorher: ${stand()}`);
if (!stand().startsWith("tabelle=false")) { console.log("ABBRUCH: training_starts ist schon da, die Probe sagte nichts"); process.exit(2); }
for (const [name, text] of Object.entries(kopien)) {
  for (const [art, r] of [
    ["Zeile fuer Zeile, ohne ON_ERROR_STOP", () => psql(["-q"], text)],
    ["ein Abfragetext (psql -c)", () => psql(["-q", "-c", text], "")],
  ]) {
    const aus = r();
    const fehler = (aus.stderr.match(/^(?:psql:[^\n]*?)?(ERROR|FEHLER):[^\n]*/gm) ?? []).map((z) => z.replace(/^psql:<stdin>:\d+: /, ""));
    console.log(`\n== ${name} · ${art}: exit ${aus.status}`);
    console.log(`   erster Fehler: ${fehler[0] ?? "keiner"}`);
    console.log(`   Fehler insgesamt: ${fehler.length}`);
    console.log(`   danach: ${stand()}`);
  }
}
