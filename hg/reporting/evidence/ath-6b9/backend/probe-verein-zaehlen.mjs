// F6 (ath-6b9, Durchgang 2): Zaehlt die Athleten je Verein mit der Abfrage aus
// deleteClub (Join, head-Anfrage) und vergleicht mit einer Zaehlung per SQL.
// NUR LOKAL, NUR LESEND: supabase-js ueber scripts/stack-env.sh (verweigert eine
// nicht lokale URL), SQL per `docker exec supabase_db_athlenergy psql` in einer
// Transaktion `read only`. Vorher/nachher werden profiles, teams, clubs gezaehlt.
// Gegenprobe: dieselbe Abfrage ohne `!inner` muss abweichen (zaehlt alle Athleten).
//
// Ausfuehren aus dem Worktree:
//   scripts/stack-env.sh node <scratch>/probe-verein-zaehlen.mjs
import { createRequire } from "node:module";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

const req = createRequire(join(process.cwd(), "package.json"));
const { createClient } = req("@supabase/supabase-js");

const url = process.env.SUPABASE_URL ?? "";
if (!/^http:\/\/(127\.0\.0\.1|localhost):\d+$/.test(url)) {
  console.error("keine lokale URL – abgebrochen");
  process.exit(2);
}
const admin = createClient(url, process.env.SUPABASE_SERVICE_ROLE_KEY, { auth: { persistSession: false } });

function sql(text) {
  const r = spawnSync(
    "docker",
    ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-A", "-t", "-q", "-F", "|", "-v", "ON_ERROR_STOP=1"],
    { input: `begin transaction read only;\n${text}\nrollback;\n`, encoding: "utf8" }
  );
  if (r.status !== 0) throw new Error(`psql: ${r.stderr}`);
  return r.stdout.trim();
}

const bestand = () =>
  sql("select (select count(*) from public.profiles)||'|'||(select count(*) from public.teams)||'|'||(select count(*) from public.clubs);");

const vorher = bestand();
const sollZeilen = sql(
  "select c.id, (select count(*) from public.profiles p join public.teams t on t.id = p.team_id where p.role = 'player' and t.club_id = c.id) from public.clubs c order by c.id;"
)
  .split("\n")
  .filter(Boolean)
  .map((l) => l.split("|"));
// Ein Verein, den es nicht gibt: muss 0 ergeben, nicht einen Fehler.
sollZeilen.push(["00000000-0000-0000-0000-000000000000", "0"]);

const alleSpieler = Number(sql("select count(*) from public.profiles where role = 'player';"));

let abweichungen = 0;
let gegenAbweichungen = 0;
for (const [id, soll] of sollZeilen) {
  // Wortgleich mit src/app/admin/teams/actions.ts (deleteClub, spielerZaehlen).
  const { count, error } = await admin
    .from("profiles")
    .select("id, teams!profiles_team_id_fkey!inner(club_id)", { count: "exact", head: true })
    .eq("role", "player")
    .eq("teams.club_id", id);
  const gegen = await admin
    .from("profiles")
    .select("id, teams!profiles_team_id_fkey(club_id)", { count: "exact", head: true })
    .eq("role", "player")
    .eq("teams.club_id", id);
  const ok = !error && count === Number(soll);
  if (!ok) abweichungen++;
  if (gegen.count !== Number(soll)) gegenAbweichungen++;
  console.log(
    `Verein ${id.slice(0, 8)}…  SQL ${soll}  Join ${error ? "FEHLER " + error.message : count}  ${ok ? "gleich" : "ABWEICHUNG"}  · ohne !inner: ${gegen.error ? "FEHLER" : gegen.count}`
  );
}
const nachher = bestand();
console.log(`Athleten gesamt (SQL): ${alleSpieler}`);
console.log(`Bestand profiles|teams|clubs vorher ${vorher}, nachher ${nachher}: ${vorher === nachher ? "unveraendert" : "VERAENDERT"}`);
console.log(`Vereine geprueft: ${sollZeilen.length} (davon 1 erfunden) · Abweichungen Join: ${abweichungen} · Gegenprobe ohne !inner weicht ab bei: ${gegenAbweichungen}`);
process.exit(abweichungen === 0 && vorher === nachher && gegenAbweichungen > 0 ? 0 : 1);
