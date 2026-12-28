// Gegenprobe 2 zu den cron-Proben in scripts/sicherheit/angriffe.mjs (ath-dh4,
// critical Runde 1, Befund 1). Dieselben vier Saetze je Rolle, dieselbe
// Anmeldung wie als(), aber in jeder Transaktion vorher `grant usage on schema
// cron to <rolle>` (und je nach Variante mehr). Jede Probe in eigener
// Transaktion, zurueckgerollt. Gibt je Probe N=<zahl> oder die erste
// Fehlerzeile aus. Nur lokal: docker exec in den lokalen Datenbank-Container.
// Aufruf: node gegenprobe-cron-2.mjs [variante]
//   usage        nur USAGE am Schema (Standard)
//   usage+alter  USAGE und EXECUTE auf cron.alter_job
import { spawnSync } from "node:child_process";
const variante = process.argv[2] || "usage";
const psql = (sql) => spawnSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-AtX", "-v", "ON_ERROR_STOP=1"], { input: sql, encoding: "utf8" });
const ein = (q) => psql(q).stdout.split("\n")[0];
const spieler = ein("select id from profiles where role='player' and team_id is not null order by id limit 1");
const at = ein("select id from profiles where role='athletic_trainer' order by id limit 1");
const job = ein("select count(*)||' '||coalesce(min(jobid)::text,'') from cron.job where jobname='vbg_nachweise_loeschen'").split(" ");
console.log(`variante ${variante}; auftraege vorher ${job[0]}, jobid ${job[1]}`);
const saetze = {
  plant: "select cron.schedule('probe_angriff', '* * * * *', 'select 1')",
  entfernt: "select cron.unschedule('vbg_nachweise_loeschen')",
  entfernt_id: `select cron.unschedule(${job[1] || 0}::bigint)`,
  haelt_an: `select cron.alter_job(${job[1] || 0}, active := false)`,
  liest: "select jobid from cron.job",
  liest_loesch: "select jobid from cron.job where jobname='vbg_nachweise_loeschen'",
};
for (const [wer, name, rolle] of [["anon", "anon", "anon"], [spieler, "spieler", "authenticated"], [at, "athletiktrainer", "authenticated"], ["service_role", "service_role", "service_role"]]) {
  const anmeldung = wer === "anon" || wer === "service_role" ? `set local role ${wer};` :
    `select set_config('request.jwt.claims', json_build_object('sub','${wer}','role','authenticated')::text, true); set local role authenticated;`;
  let vorher = `grant usage on schema cron to ${rolle};`;
  if (variante === "usage+alter") vorher += ` grant execute on function cron.alter_job(bigint,text,text,text,text,boolean) to ${rolle};`;
  for (const [k, tat] of Object.entries(saetze)) {
    const r = psql(`begin; ${vorher} ${anmeldung}\n\\echo ---\nselect 'N='||count(*) from (${tat}) x;\nrollback;`);
    const aus = r.status === 0 ? (r.stdout.split("---\n")[1] || "").trim() : `FEHLER ${String(r.stderr).split("\n").find((l) => /ERROR/.test(l)) || r.stderr}`;
    console.log(`${name.padEnd(16)} ${k.padEnd(13)} ${aus}`);
  }
}
console.log(`auftraege danach ${ein("select count(*)||' '||string_agg(jobname||'/'||schedule||'/'||active, ',') from cron.job")}`);
