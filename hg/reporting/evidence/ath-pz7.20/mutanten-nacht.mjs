// Schreibt die Mutanten M22-M26 fuer angriffe.mjs --mutante13 (Nachtlauf, 0162)
// und S1-S3 als Kopien von 0162 (Selbstpruefung) in den Scratch
// (ath-pz7.20, storage 2). M22 und M26 entstehen aus der Datei selbst.
import { readFileSync, writeFileSync } from "node:fs";
const S = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz720/storage";
const m162 = readFileSync("/Users/lukaslue/orca/workspaces/athlenergy/ath-pz720/supabase/migrations/0162_beginn_je_uebung.sql", "utf8");
const ein = (t, alt, neu) => { if (t.split(alt).length !== 2) throw new Error("Anker: " + alt); return t.replace(alt, neu); };
const a = m162.indexOf("create or replace function public.training_starts_loeschen()");
const fn = m162.slice(a, m162.indexOf("$$;", a) + 3);
const BED = "where gemeldet_am < (now() at time zone 'Europe/Berlin')::date;";
const M = {
  M22: ein(fn, BED, "where gemeldet_am < current_date;") + "\n",
  M23: "grant execute on function public.training_starts_loeschen() to authenticated;\n",
  M24: "grant execute on function public.training_starts_loeschen() to service_role;\n",
  M25: "select cron.unschedule(jobid) from cron.job where jobname = 'beginne_loeschen';\n",
  M26: ein(fn, BED, "where gemeldet_am <= (now() at time zone 'Europe/Berlin')::date;") + "\n",
};
for (const [k, v] of Object.entries(M)) writeFileSync(`${S}/mut13-${k}.sql`, v);
const SELBST = "-- ---------- Selbstpruefung, sonst Abbruch ----------";
const SM = {
  S1: ein(m162, SELBST, "alter table public.training_starts force row level security;\n" + SELBST),
  S2: ein(m162, SELBST, "grant execute on function public.training_starts_loeschen() to authenticated;\n" + SELBST),
  S3: ein(m162, "select cron.schedule('beginne_loeschen', '5 0 * * *',", "select cron.schedule('beginne_loeschen', '5 23 * * *',"),
};
for (const [k, v] of Object.entries(SM)) writeFileSync(`${S}/mut0162-${k}.sql`, v);
console.log(`${Object.keys(M).length} + ${Object.keys(SM).length} Mutanten geschrieben`);
