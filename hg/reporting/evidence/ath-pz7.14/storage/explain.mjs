// explain (analyze) je Tabelle und Rolle, ath-pz7.14 Durchgang 2.
//   node explain.mjs <ausgabe.json>
// Alles in EINER Transaktion, am Ende zurueckgerollt. training_logs ist in den
// Demo-Daten leer: Die Transaktion legt dort LOG_ZEILEN Zeilen an (82 Spieler x
// 100 Tage x 3 Saetze), ANALYZE darauf, ebenfalls zurueckgerollt.
// Je Abfrage WIEDERHOLUNGEN Laeufe; berichtet wird der Median der
// "Execution Time" und der Plan des ersten Laufs.
import { execFileSync } from "node:child_process";
import { readFileSync, writeFileSync } from "node:fs";

const aus = process.argv[2];
if (!aus) { console.error("Aufruf: node explain.mjs <ausgabe.json>"); process.exit(2); }
const vorher = JSON.parse(readFileSync(new URL("./vorher.json", import.meta.url), "utf8"));
const ROLLEN = { athletiktrainer: vorher.konten.at_mehr, trainer: vorher.konten.trainer_mit, athlet: vorher.konten.athlet };
const TABELLEN = ["training_sessions", "training_logs", "wellness_entries", "hrv_entries", "daily_loads", "cmj_tests", "submax_hr_tests", "diagnostics", "load_entries"];
const WIEDERHOLUNGEN = 5;

const psql = (text) => execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-A", "-t", "-q", "-v", "ON_ERROR_STOP=1"],
  { input: text, encoding: "utf8", stdio: ["pipe", "pipe", "pipe"], maxBuffer: 256 * 1024 * 1024 });

const teile = ["begin;",
  // 82 Spieler (nach id), je einer eigenen Uebung (i-te nach id), 100 Tage, 3 Saetze.
  `insert into public.training_logs (player_id, training_exercise_id, log_date, set_nr, weight, reps)
   select s.id, u.id, date '2020-01-01' + d, n, 50, 5
   from (select id, row_number() over (order by id) r from public.profiles where role::text = 'player') s
   join (select id, row_number() over (order by id) r from public.training_exercises) u on u.r = s.r
   cross join generate_series(0, 99) d cross join generate_series(1, 3) n;`,
  "analyze public.training_logs;",
  "\\echo @@LOGS",
  "select count(*) from public.training_logs;",
];
const abfragen = [];
for (const [rolle, id] of Object.entries(ROLLEN)) for (const t of TABELLEN) {
  abfragen.push({ rolle, t, art: "alle", sql: `select * from public.${t}` });
  if (rolle === "athlet") abfragen.push({ rolle, t, art: "eigene", sql: `select * from public.${t} where player_id = '${id}'` });
}
for (const a of abfragen) for (let i = 0; i < WIEDERHOLUNGEN; i++) {
  const id = ROLLEN[a.rolle];
  teile.push(`do $$ begin perform set_config('request.jwt.claims', json_build_object('sub', '${id}', 'role', 'authenticated')::text, true); perform set_config('request.jwt.claim.sub', '${id}', true); end $$;`);
  teile.push("set local role authenticated;");
  teile.push(`\\echo @@${a.rolle}|${a.t}|${a.art}|${i}`);
  teile.push(`explain (analyze, costs off, buffers off) ${a.sql};`);
  teile.push("reset role;");
}
teile.push("rollback;");
const roh = psql(teile.join("\n"));

const bloecke = {};
let key = null;
for (const z of roh.split("\n")) {
  if (z.startsWith("@@")) { key = z.slice(2); bloecke[key] = []; continue; }
  if (key) bloecke[key].push(z);
}
const logs = Number(bloecke.LOGS.join("").trim());
const median = (l) => { const s = [...l].sort((a, b) => a - b); return s[Math.floor(s.length / 2)]; };
const ergebnis = { logZeilen: logs, wiederholungen: WIEDERHOLUNGEN, abfragen: [] };
for (const a of abfragen) {
  const zeiten = [], plaene = [];
  for (let i = 0; i < WIEDERHOLUNGEN; i++) {
    const b = bloecke[`${a.rolle}|${a.t}|${a.art}|${i}`];
    const m = b.join("\n").match(/Execution Time: ([\d.]+) ms/);
    zeiten.push(Number(m[1]));
    plaene.push(b.filter(Boolean));
  }
  const plan = plaene[0];
  const zeilen = (plan.join("\n").match(/actual time=[\d.]+\.\.[\d.]+ rows=(\d+)/) || [])[1];
  ergebnis.abfragen.push({ ...a, sql: undefined, ms: median(zeiten), zeiten, zeilen: Number(zeilen), plan });
}
writeFileSync(aus, JSON.stringify(ergebnis, null, 1));
console.log(`training_logs in der Transaktion: ${logs} Zeilen; je Abfrage ${WIEDERHOLUNGEN} Laeufe, Median`);
for (const q of ergebnis.abfragen) {
  const filter = q.plan.filter((z) => /Filter|SubPlan|InitPlan/.test(z)).map((z) => z.trim()).join(" ; ");
  console.log(`${q.rolle.padEnd(16)}${q.t.padEnd(18)}${q.art.padEnd(7)}${String(q.ms).padStart(9)} ms  rows=${q.zeilen}  ${filter}`);
}
