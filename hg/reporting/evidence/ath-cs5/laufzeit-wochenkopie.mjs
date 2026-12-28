// Laufzeit des Schreibwegs der Wochenkopie (copyBlockWeek: Zieltag leeren,
// Uebungen einfuegen), als Athletiktrainer mit Zeilenrechten, lokal.
// Alles in einer Transaktion, zurueckgerollt. Zwei Mengen:
//   block: die Uebungen der ersten Woche des Blocks mit den meisten Uebungen
//          in Woche 1 (so gross ist eine echte Kopie lokal);
//   masse: alle Uebungen aller Plantage der Spieler dieser Mannschaft
//          (Belastungsprobe: jede Zeile prueft tex_insert / tex_delete).
// Je Menge: insert ... select (WITH CHECK je Zeile), dann delete derselben
// neuen Zeilen (USING je Zeile). explain (analyze) liefert die Zeit; n Laeufe,
// Median. node laufzeit-wochenkopie.mjs [n]
import { execFileSync } from "node:child_process";
const n = Number(process.argv[2] ?? 7);
const psql = (sql) => execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-A", "-t", "-q", "-v", "ON_ERROR_STOP=1"], { input: sql, encoding: "utf8", maxBuffer: 64 * 1024 * 1024 }).trim();
const [block, team, start] = psql(`select b.id||' '||b.team_id||' '||b.start_date from training_blocks b join training_plans p on p.block_id=b.id join training_days d on d.plan_id=p.id and d.date between b.start_date and b.start_date+6 join training_exercises e on e.day_id=d.id group by b.id order by count(e.id) desc, b.id limit 1`).split(" ");
const at = psql(`select p.id from profiles p join staff_teams s on s.profile_id=p.id where p.role::text='athletic_trainer' and s.team_id='${team}' order by p.id limit 1`);
if (!block || !at) { console.error("kein Block oder kein Athletiktrainer"); process.exit(2); }
const mengen = {
  block: `select e.day_id, e.exercise_id, e.sets from training_exercises e join training_days d on d.id=e.day_id join training_plans p on p.id=d.plan_id where p.block_id='${block}' and d.date between '${start}'::date and '${start}'::date+6`,
  masse: `select e.day_id, e.exercise_id, e.sets from training_exercises e join training_days d on d.id=e.day_id join training_plans p on p.id=d.plan_id join profiles pl on pl.id=p.player_id where pl.team_id='${team}'`,
};
const als = `set local role authenticated; select set_config('request.jwt.claims', json_build_object('sub','${at}','role','authenticated')::text, true); select set_config('request.jwt.claim.sub','${at}', true);`;
const zeit = (z) => Number(z.match(/Execution Time: ([0-9.]+) ms/)[1]);
const median = (a) => { const s = [...a].sort((x, y) => x - y); return s[Math.floor(s.length / 2)]; };
for (const [name, quelle] of Object.entries(mengen)) {
  const ins = [], del = [];
  let zeilen = null;
  for (let i = 0; i < n; i++) {
    const out = psql(`begin;
${als}
create temp table vorher as select id from training_exercises;
explain (analyze) insert into training_exercises (day_id, exercise_id, sets) ${quelle};
select 'N=' || (select count(*) from training_exercises) - (select count(*) from vorher);
explain (analyze) delete from training_exercises where id not in (select id from vorher);
rollback;`).split("\n").filter((l) => l.trim());
    const plaene = out.filter((l) => l.includes("Execution Time"));
    zeilen = out.find((l) => l.startsWith("N="));
    ins.push(zeit(plaene[0])); del.push(zeit(plaene[1]));
  }
  console.log(`${name}: ${zeilen.slice(2)} Zeilen, als Athletiktrainer; insert Median ${median(ins).toFixed(1)} ms [${ins.map((x) => x.toFixed(1)).join(", ")}], delete Median ${median(del).toFixed(1)} ms [${del.map((x) => x.toFixed(1)).join(", ")}]`);
}
