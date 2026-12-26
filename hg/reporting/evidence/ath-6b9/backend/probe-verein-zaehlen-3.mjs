// P3-2 (ath-6b9, Durchgang 3): Zaehlt die Athleten je Verein mit der Abfrage aus
// deleteClub, jetzt mit dem Hinweis ueber die Spalte (`teams!team_id!inner`), und
// vergleicht mit einer Zaehlung per SQL. Dazu:
//   - Gegenprobe 1: ohne `!inner` muss die Zahl beim erfundenen Verein abweichen;
//   - Gegenprobe 2: ein falscher Hinweis muss scheitern, mit leerem `message`
//     und einem Status – genau der Fall, fuer den die Aktion technischerText ruft.
// NUR LOKAL, NUR LESEND: supabase-js ueber scripts/stack-env.sh (verweigert eine
// nicht lokale URL), SQL per `docker exec supabase_db_athlenergy psql` in einer
// Transaktion `read only`. Vorher/nachher werden profiles, teams, clubs gezaehlt.
//
// Ausfuehren aus dem Worktree:
//   scripts/stack-env.sh node <scratch>/probe-verein-zaehlen-3.mjs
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

const zaehle = (hinweis, id) =>
  admin.from("profiles").select(`id, ${hinweis}(club_id)`, { count: "exact", head: true }).eq("role", "player").eq("teams.club_id", id);

const vorher = bestand();
const fks = sql(
  "select conname from pg_constraint where conrelid = 'public.profiles'::regclass and confrelid = 'public.teams'::regclass and contype = 'f';"
);
console.log(`Fremdschluessel profiles → teams (lokal): ${fks.split("\n").filter(Boolean).join(", ") || "keiner"}`);

const sollZeilen = sql(
  "select c.id, (select count(*) from public.profiles p join public.teams t on t.id = p.team_id where p.role = 'player' and t.club_id = c.id) from public.clubs c order by c.id;"
)
  .split("\n")
  .filter(Boolean)
  .map((l) => l.split("|"));
sollZeilen.push(["00000000-0000-0000-0000-000000000000", "0"]);

let abweichungen = 0;
let gegenAbweichungen = 0;
for (const [id, soll] of sollZeilen) {
  // Wortgleich mit src/app/admin/teams/actions.ts (deleteClub, spielerZaehlen).
  const { count, error, status } = await admin
    .from("profiles")
    .select("id, teams!team_id!inner(club_id)", { count: "exact", head: true })
    .eq("role", "player")
    .eq("teams.club_id", id);
  const gegen = await zaehle("teams!team_id", id);
  const ok = !error && count === Number(soll);
  if (!ok) abweichungen++;
  if (gegen.count !== Number(soll)) gegenAbweichungen++;
  console.log(
    `Verein ${id.slice(0, 8)}…  SQL ${soll}  Join ${error ? "FEHLER " + JSON.stringify(error.message) : count} (HTTP ${status})  ${ok ? "gleich" : "ABWEICHUNG"}  · ohne !inner: ${gegen.error ? "FEHLER" : gegen.count}`
  );
}
// Gegenprobe 2: falscher Hinweis → Fehler mit leerem Text und Status.
const falsch = await zaehle("teams!gibt_es_nicht!inner", sollZeilen[0][0]);
const leerMitStatus = !!falsch.error && (falsch.error.message ?? "").trim() === "" && typeof falsch.status === "number";
console.log(`Falscher Hinweis: ${JSON.stringify({ status: falsch.status, count: falsch.count, message: falsch.error?.message ?? null })} → ${leerMitStatus ? "leerer Text mit Status (technischerText setzt HTTP " + falsch.status + ")" : "ANDERS als erwartet"}`);

const nachher = bestand();
console.log(`Bestand profiles|teams|clubs vorher ${vorher}, nachher ${nachher}: ${vorher === nachher ? "unveraendert" : "VERAENDERT"}`);
console.log(`Vereine geprueft: ${sollZeilen.length} (davon 1 erfunden) · Abweichungen Join: ${abweichungen} · Gegenprobe ohne !inner weicht ab bei: ${gegenAbweichungen}`);
process.exit(abweichungen === 0 && vorher === nachher && gegenAbweichungen > 0 && leerMitStatus ? 0 : 1);
