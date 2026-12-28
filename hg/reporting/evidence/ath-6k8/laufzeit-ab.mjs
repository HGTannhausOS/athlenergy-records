// Laufzeit A/B wie bei 0161 (ath-pow): Sammelspeichern der Tageswerte eines
// Kaders als Trainer (upsert wie src/app/admin/monitoring/tageswerte-actions.ts:126,
// onConflict player_id,log_date,session_no), alte (0161) und neue (0165)
// can_enter_player abwechselnd, je Runde in einer zurueckgerollten
// Transaktion. Gemessen: "Execution Time" von explain analyze, einmal direkt
// nach dem Austausch der Funktion (kalt) und einmal danach in derselben
// Transaktion (warm).
//   node laufzeit-ab.mjs <repo> [runden=30]
import { readFileSync } from "node:fs";
import { execFileSync } from "node:child_process";
const [repo, rundenArg] = process.argv.slice(2);
const RUNDEN = Number(rundenArg ?? 30);
const psql = (sql) => execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-AtXq", "-v", "ON_ERROR_STOP=1"], { input: sql, encoding: "utf8" });
const anlage = (datei) => {
  const s = readFileSync(`${repo}/${datei}`, "utf8");
  const a = s.indexOf("create or replace function public.can_enter_player(");
  const e = s.indexOf("$$;", a);
  if (a < 0 || e < 0) throw new Error(`can_enter_player nicht in ${datei}`);
  return s.slice(a, e + 3);
};
const V = { alt: anlage("supabase/rueckweg/0165_rueckweg.sql"), neu: anlage("supabase/migrations/0165_eintragen_wie_app.sql") };
const trainer = psql("select id from profiles where role::text='trainer' and team_id is not null order by id limit 1;").trim();
const kader = psql(`select id from profiles where role::text='player' and active and team_id=(select team_id from profiles where id='${trainer}') order by id;`).trim().split("\n");
const werte = kader.map((id) => `('${id}','2001-03-01',1,60)`).join(",");
const upsert = `insert into public.daily_loads(player_id,log_date,session_no,duration_min) values ${werte} on conflict (player_id,log_date,session_no) do update set duration_min = excluded.duration_min`;
const zeit = (aus) => [...aus.matchAll(/Execution Time: ([\d.]+) ms/g)].map((m) => Number(m[1]));
const erg = { alt: { kalt: [], warm: [] }, neu: { kalt: [], warm: [] } };
for (let r = 0; r < RUNDEN; r++) {
  for (const v of r % 2 ? ["neu", "alt"] : ["alt", "neu"]) {
    const aus = psql(`begin;
${V[v]}
select set_config('request.jwt.claims', json_build_object('sub','${trainer}','role','authenticated')::text, true);
set local role authenticated;
savepoint s;
explain (analyze, costs off, summary on) ${upsert};
rollback to savepoint s;
explain (analyze, costs off, summary on) ${upsert};
rollback;`);
    const [k, w] = zeit(aus);
    if (!(k > 0 && w > 0)) throw new Error(`keine Zeit gelesen:\n${aus}`);
    erg[v].kalt.push(k); erg[v].warm.push(w);
  }
}
const median = (a) => { const s = [...a].sort((x, y) => x - y); const m = s.length >> 1; return s.length % 2 ? s[m] : (s[m - 1] + s[m]) / 2; };
console.log(`Kader ${kader.length} Athleten, ${RUNDEN} Runden je Variante, abwechselnd; Regel daily_loads_insert/update: can_enter_player(player_id)`);
for (const art of ["kalt", "warm"]) for (const v of ["alt", "neu"]) {
  const a = erg[v][art];
  console.log(`${art} ${v}: Median ${median(a).toFixed(3)} ms, min ${Math.min(...a).toFixed(3)}, max ${Math.max(...a).toFixed(3)}`);
}
// Probe der Probe: Haben beide Varianten 16 Zeilen geschrieben? (Rueckgabe des
// upsert als Trainer, zurueckgerollt.)
for (const v of ["alt", "neu"]) {
  const n = psql(`begin;
${V[v]}
select set_config('request.jwt.claims', json_build_object('sub','${trainer}','role','authenticated')::text, true);
set local role authenticated;
with x as (${upsert} returning 1) select count(*) from x;
rollback;`).trim().split("\n").pop();
  console.log(`Zeilen geschrieben (${v}): ${n}`);
}
