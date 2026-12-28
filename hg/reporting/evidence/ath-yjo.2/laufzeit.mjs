// A/B-Laufzeit einer Akte-Abfrage (ath-yjo.2, Plan Storage 3, Laufzeit), lokal,
// als Physio ueber den Nutzerzugang, je Messung eine zurueckgerollte
// Transaktion. „alt“ setzt IN der Transaktion can_treat_player auf den Rumpf
// aus 0078 zurueck, „neu“ laesst 0164 stehen; beide wechseln sich ab.
// Gemessen werden die zwei Abfragen der Akte-Seite, auf die die `for all`-
// Regeln wirken (src/lib/akteData.ts): injuries des Athleten und
// physio_sessions dieser Verletzungen, fuer den Athleten mit den meisten
// Behandlungen; dazu beide Tabellen ganz (alles, was der Physio sieht). Summe der „Execution Time“ beider (explain analyze).
//   node laufzeit.mjs <wiederholungen>
import { execFileSync } from "node:child_process";
const N = Number(process.argv[2] ?? 30);
const psql = (sql) => execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-A", "-t", "-q", "-v", "ON_ERROR_STOP=1"], { input: sql, encoding: "utf8" }).trim();
const physio = psql("select id from profiles where role='physio' order by id limit 1");
const athlet = psql("select i.player_id from injuries i join physio_sessions s on s.injury_id=i.id group by 1 order by count(*) desc, 1 limit 1");
const zahlen = psql(`select count(distinct i.id)||' '||count(s.id) from injuries i left join physio_sessions s on s.injury_id=i.id where i.player_id='${athlet}'`);
const alt = `create or replace function public.can_treat_player(p uuid)
returns boolean language sql security definer set search_path = public stable as $$
  select exists (
    select 1 from public.profiles pl
    where pl.id = p and public.coaches_team(pl.team_id)
  );
$$;`;
const anmeldung = `select set_config('request.jwt.claims', json_build_object('sub','${physio}','role','authenticated')::text, true); set local role authenticated;`;
const abfragen = [
  // wie das Briefing und die Startseite: alles, was der Physio sieht
  "explain (analyze, format json) select * from physio_sessions;",
  "explain (analyze, format json) select * from injuries;",
  `explain (analyze, format json) select * from injuries where player_id='${athlet}' order by date_onset desc;`,
  `explain (analyze, format json) select * from physio_sessions where injury_id in (select id from injuries where player_id='${athlet}') order by session_date;`,
];
const zeit = (variante) => {
  const aus = psql(`begin; ${variante === "alt" ? alt : ""} ${anmeldung}\n${abfragen.join("\n")}\nrollback;`);
  const z = [...aus.matchAll(/"Execution Time": ([\d.]+)/g)].map((m) => Number(m[1]));
  if (z.length !== abfragen.length) throw new Error(`${z.length} statt ${abfragen.length} Zeiten`);
  return z.reduce((a, b) => a + b, 0);
};
const median = (a) => { const s = [...a].sort((x, y) => x - y); return s.length % 2 ? s[(s.length - 1) / 2] : (s[s.length / 2 - 1] + s[s.length / 2]) / 2; };
// Selbstprobe: „alt“ muss wirklich den Rumpf aus 0078 haben, „neu“ den aus 0164.
const md5 = (v) => psql(`begin; ${v === "alt" ? alt : ""} select md5(regexp_replace(btrim(prosrc), '\\s+', ' ', 'g')) from pg_proc where oid=to_regprocedure('public.can_treat_player(uuid)'); rollback;`);
const [mAlt, mNeu] = [md5("alt"), md5("neu")];
if (mAlt !== "858326d4e8d3c41c45551a8d5ee2b64f" || mNeu !== "d8f8e1fefd9702f64dd6d460f3e89270") throw new Error(`Varianten falsch: alt ${mAlt}, neu ${mNeu}`);
console.log(`Athlet mit ${zahlen.split(" ")[0]} Verletzungen und ${zahlen.split(" ")[1]} Behandlungen; ${N} Wiederholungen je Variante; alt=0078, neu=0164 (md5 geprueft)`);
const t = { alt: [], neu: [] };
zeit("alt"); zeit("neu"); // Aufwaermen, nicht gezaehlt
for (let i = 0; i < N; i++) for (const v of i % 2 ? ["neu", "alt"] : ["alt", "neu"]) t[v].push(zeit(v));
for (const v of ["alt", "neu"]) console.log(`${v}: Median ${median(t[v]).toFixed(3)} ms, min ${Math.min(...t[v]).toFixed(3)}, max ${Math.max(...t[v]).toFixed(3)}`);
