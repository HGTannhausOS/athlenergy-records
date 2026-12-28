// Gegenprobe 3 (ath-dh4, critical Runde 1, Befund 1): die vier cron-Saetze der
// neuen Fassung von scripts/sicherheit/angriffe.mjs je Rolle, mit derselben
// Anmeldung und derselben Einordnung wie als()/angriff() dort. Jede Probe in
// eigener Transaktion, zurueckgerollt. Je Variante wird VOR der Anmeldung ein
// Riegel geoeffnet:
//   A  als postgres: USAGE am Schema cron fuer die Rolle (das, was eine Migration
//      faelschlich geben koennte; 0159 nimmt es)
//   B  als postgres: A + EXECUTE auf cron.alter_job (0159 prueft, dass es fehlt)
//   C  als supabase_admin: A + DELETE auf cron.job (Eigentuemerregel von pg_cron
//      fuer unschedule(jobid); postgres kann es nicht vergeben)
//   D  als supabase_admin: B + der Auftrag gehoert der Rolle (Eigentuemerregel
//      von pg_cron fuer alter_job)
//   E  als supabase_admin: A + Zeilenregel auf cron.job aus
//   0  nichts geoeffnet (Stand nach 0159)
// Nur lokal: docker exec in den lokalen Datenbank-Container.
import { spawnSync } from "node:child_process";
const psql = (sql, user = "postgres") => spawnSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", user, "-d", "postgres", "-AtX", "-v", "ON_ERROR_STOP=1"], { input: sql, encoding: "utf8" });
const ein = (q) => psql(q).stdout.split("\n")[0];
const spieler = ein("select id from profiles where role='player' and team_id is not null order by id limit 1");
const at = ein("select id from profiles where role='athletic_trainer' order by id limit 1");
const job = ein("select count(*)||' '||coalesce(min(jobid)::text,'') from cron.job where jobname='vbg_nachweise_loeschen'").split(" ");
const jobid = job[1] || 0;
console.log(`auftraege vorher ${job[0]}, jobid ${jobid}`);
// Wie in angriffe.mjs (neue Fassung).
const saetze = {
  plant: "select cron.schedule('probe_angriff', '* * * * *', 'select 1')",
  entfernt: `select cron.unschedule(${jobid}::bigint)`,
  haelt_an: `select cron.alter_job(${jobid}, active := false)`,
  liest: "select jobid from cron.job",
};
const gesperrt = /permission denied|row-level security|koennen nicht|Keine Berechtigung|does not exist or you don't own it/;
const varianten = {
  "0": { user: "postgres", vorher: () => "" },
  A: { user: "postgres", vorher: (r) => `grant usage on schema cron to ${r};` },
  B: { user: "postgres", vorher: (r) => `grant usage on schema cron to ${r}; grant execute on function cron.alter_job(bigint,text,text,text,text,boolean) to ${r};` },
  C: { user: "supabase_admin", vorher: (r) => `grant usage on schema cron to ${r}; grant delete on cron.job to ${r};` },
  D: { user: "supabase_admin", vorher: (r) => `grant usage on schema cron to ${r}; grant execute on function cron.alter_job(bigint,text,text,text,text,boolean) to ${r}; update cron.job set username='${r}' where jobid=${jobid};` },
  E: { user: "supabase_admin", vorher: (r) => `grant usage on schema cron to ${r}; alter table cron.job disable row level security;` },
};
const nur = process.argv.slice(2);
for (const [v, { user, vorher }] of Object.entries(varianten)) {
  if (nur.length && !nur.includes(v)) continue;
  for (const [wer, name, rolle] of [["anon", "anon", "anon"], [spieler, "spieler", "authenticated"], [at, "athletiktrainer", "authenticated"], ["service_role", "service_role", "service_role"]]) {
    const anmeldung = wer === "anon" || wer === "service_role" ? `set local role ${wer};` :
      `select set_config('request.jwt.claims', json_build_object('sub','${wer}','role','authenticated')::text, true); set local role authenticated;`;
    const zeile = [];
    for (const [k, tat] of Object.entries(saetze)) {
      const r = psql(`begin; ${vorher(rolle)} ${anmeldung}\n\\echo ---\nselect 'N='||count(*) from (${tat}) x;\nrollback;`, user);
      let aus;
      if (r.status === 0) { const n = Number(((r.stdout.split("---\n")[1] || "").match(/N=(\d+)/) || [])[1]); aus = n === 0 ? "abgewehrt(0)" : `OFFEN(${n})`; }
      else { const f = String(r.stderr).split("\n").find((l) => /ERROR/.test(l)) || String(r.stderr); aus = gesperrt.test(f) ? `gesperrt[${f.replace(/^.*ERROR:\s*/, "").slice(0, 40)}]` : `FEHLERHAFT[${f.replace(/^.*ERROR:\s*/, "")}]`; }
      zeile.push(`${k}=${aus}`);
    }
    console.log(`${v} ${name.padEnd(16)} ${zeile.join("  ")}`);
  }
}
console.log(`auftraege danach ${ein("select count(*)||' '||string_agg(jobid||'/'||jobname||'/'||schedule||'/'||active||'/'||username, ',') from cron.job")}`);
console.log(`rls auf cron.job danach ${ein("select relrowsecurity from pg_class where oid='cron.job'::regclass")}`);
