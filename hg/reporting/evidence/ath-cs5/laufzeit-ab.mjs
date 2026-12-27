// A/B der Wochenkopie-Laufzeit im selben Lauf, abwechselnd, damit Last auf
// der Maschine beide Seiten gleich trifft. A = Stand nach 0158. B = in der
// Transaktion (als postgres, zurueckgerollt) can_manage_player und die
// Regel tex-Kette wie vor 0158: can_manage_player mit coaches_team (0015).
// Gemessen wird wie laufzeit-wochenkopie.mjs, als Athletiktrainer.
//   node laufzeit-ab.mjs [n]
import { execFileSync } from "node:child_process";
const n = Number(process.argv[2] ?? 9);
const psql = (sql) => execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-A", "-t", "-q", "-v", "ON_ERROR_STOP=1"], { input: sql, encoding: "utf8", maxBuffer: 64 * 1024 * 1024 }).trim();
const [block, team, start] = psql(`select b.id||' '||b.team_id||' '||b.start_date from training_blocks b join training_plans p on p.block_id=b.id join training_days d on d.plan_id=p.id and d.date between b.start_date and b.start_date+6 join training_exercises e on e.day_id=d.id group by b.id order by count(e.id) desc, b.id limit 1`).split(" ");
const at = psql(`select p.id from profiles p join staff_teams s on s.profile_id=p.id where p.role::text='athletic_trainer' and s.team_id='${team}' order by p.id limit 1`);
const mengen = {
  block: `select e.day_id, e.exercise_id, e.sets from training_exercises e join training_days d on d.id=e.day_id join training_plans p on p.id=d.plan_id where p.block_id='${block}' and d.date between '${start}'::date and '${start}'::date+6`,
  masse: `select e.day_id, e.exercise_id, e.sets from training_exercises e join training_days d on d.id=e.day_id join training_plans p on p.id=d.plan_id join profiles pl on pl.id=p.player_id where pl.team_id='${team}'`,
};
const alt = `create or replace function public.can_manage_player(p uuid)
returns boolean language sql security definer set search_path = public stable as $$
  select exists (
    select 1 from public.profiles pl
    where pl.id = p and public.coaches_team(pl.team_id)
  );
$$;`;
const als = `set local role authenticated; select set_config('request.jwt.claims', json_build_object('sub','${at}','role','authenticated')::text, true); select set_config('request.jwt.claim.sub','${at}', true);`;
const zeit = (z) => Number(z.match(/Execution Time: ([0-9.]+) ms/)[1]);
const median = (a) => { const s = [...a].sort((x, y) => x - y); return s[Math.floor(s.length / 2)]; };
const lauf = (quelle, vorher) => {
  const out = psql(`begin;
${vorher}
${als}
create temp table vorher as select id from training_exercises;
explain (analyze) insert into training_exercises (day_id, exercise_id, sets) ${quelle};
explain (analyze) delete from training_exercises where id not in (select id from vorher);
rollback;`).split("\n").filter((l) => l.includes("Execution Time"));
  return [zeit(out[0]), zeit(out[1])];
};
for (const [name, quelle] of Object.entries(mengen)) {
  const r = { A: { ins: [], del: [] }, B: { ins: [], del: [] } };
  for (let i = 0; i < n; i++) for (const v of i % 2 ? ["B", "A"] : ["A", "B"]) {
    const [a, b] = lauf(quelle, v === "B" ? alt : "");
    r[v].ins.push(a); r[v].del.push(b);
  }
  for (const v of ["B", "A"])
    console.log(`${name} ${v === "A" ? "nach 0158" : "vor 0158 "}: insert Median ${median(r[v].ins).toFixed(1)} ms [${r[v].ins.map((x) => x.toFixed(0)).join(" ")}], delete Median ${median(r[v].del).toFixed(1)} ms [${r[v].del.map((x) => x.toFixed(0)).join(" ")}]`);
}
