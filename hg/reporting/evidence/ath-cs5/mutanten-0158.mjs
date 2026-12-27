// Mutanten der Migration 0158: Jede muss mit „0158 abgebrochen“ scheitern,
// und danach muss der Katalog unveraendert sein (alles in einer Transaktion).
//   node mutanten-0158.mjs <0158.sql>
import { readFileSync } from "node:fs";
import { execFileSync } from "node:child_process";
const s = readFileSync(process.argv[2], "utf8");
const ersetze = (alt, neu) => { if (!s.includes(alt)) throw new Error(`nicht gefunden: ${alt.slice(0, 60)}`); return s.replace(alt, neu); };
const vorCommit = (zusatz) => ersetze("\n-- Nachher: neue Rumpfe da", `\n${zusatz}\n-- Nachher: neue Rumpfe da`);
const M = {
  "M1 eine Regel vergessen (gm_write fragt weiter coaches_team)":
    ersetze("where g.id = group_members.group_id and public.can_plan_team(g.team_id)))\n  with check",
            "where g.id = group_members.group_id and public.coaches_team(g.team_id)))\n  with check"),
  "M2 eine Leseregel nebenbei geaendert":
    vorCommit("alter policy groups_select on public.training_groups using (true);"),
  "M3 Rechte einer Funktion geaendert":
    vorCommit("revoke execute on function public.can_manage_player(uuid) from service_role;"),
  "M4 can_plan_team fuer anon ausfuehrbar":
    vorCommit("grant execute on function public.can_plan_team(uuid) to anon;"),
  "M5 Rumpf von can_plan_team anders (Physio zugelassen)":
    ersetze("me.role::text = 'athletic_trainer'\n          and t is not null", "me.role::text in ('athletic_trainer', 'physio')\n          and t is not null"),
  // Stand vor 0155: PUBLIC hat EXECUTE, das grant in 0158 waere keine
  // Nullaenderung mehr. Die Vorpruefung muss abbrechen.
  "M6 Stand vor 0155 (PUBLIC fuehrt can_manage_player aus)":
    ersetze("begin;\nset local lock_timeout = '5s';", "begin;\nset local lock_timeout = '5s';\ngrant execute on function public.can_manage_player(uuid) to public;"),
};
const katalog = () => execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-A", "-t", "-q", "-f", "-"],
  { input: readFileSync(new URL("./katalog.sql", import.meta.url), "utf8"), encoding: "utf8", maxBuffer: 64 * 1024 * 1024 });
const vorher = katalog();
let rot = 0;
for (const [name, sql] of Object.entries(M)) {
  let meldung = "lief durch";
  try {
    execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-q", "-v", "ON_ERROR_STOP=1", "-f", "-"], { input: sql, encoding: "utf8", stdio: ["pipe", "pipe", "pipe"] });
  } catch (e) {
    meldung = (String(e.stderr).split("\n").find((z) => z.includes("ERROR")) ?? "ohne ERROR").replace(/^psql:<stdin>:\d+: /, "");
  }
  const gleich = katalog() === vorher;
  const ok = meldung.includes("0158 abgebrochen") && gleich;
  if (!ok) rot++;
  console.log(`${ok ? "rot wie erwartet" : "!!! NICHT ERKANNT"}  ${name}\n    ${meldung.slice(0, 200)}\n    Katalog danach ${gleich ? "unveraendert" : "VERAENDERT"}`);
}
process.exit(rot ? 1 : 0);
