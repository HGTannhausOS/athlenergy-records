// Abbruch-Probe fuer scripts/sicherheit/zuruecknehmen.mjs (storage ath-e3y 1):
// startet die Probe, schickt nach t ms ein Signal, wartet auf ihr Ende und
// zaehlt danach die Reste (Wegwerfkonten, -Mannschaften, -Vereine nach Praefix,
// Freigaben und Protokollzeilen dieser Konten koennen ohne Konto nicht stehen:
// player_id kaskadiert). Gibt nur Zahlen aus.
// Aufruf: scripts/stack-env.sh node <dieser Pfad> <worktree>
import { spawn } from "node:child_process";
import { join, resolve } from "node:path";

const root = resolve(process.argv[2] ?? ".");
const BASIS = process.env.SUPABASE_URL ?? process.env.NEXT_PUBLIC_SUPABASE_URL;
const SERVICE = process.env.SUPABASE_SERVICE_ROLE_KEY;
const PRAEFIX = "zuruecknehmen-probe-";
const h = { apikey: SERVICE, Authorization: `Bearer ${SERVICE}` };
async function reste() {
  const u = await (await fetch(`${BASIS}/auth/v1/admin/users?per_page=1000`, { headers: h })).json();
  const konten = (u.users ?? []).filter((x) => (x.email ?? "").startsWith(PRAEFIX)).length;
  const teams = (await (await fetch(`${BASIS}/rest/v1/teams?select=id&name=like.${PRAEFIX}*`, { headers: h })).json()).length;
  const clubs = (await (await fetch(`${BASIS}/rest/v1/clubs?select=id&name=like.${PRAEFIX}*`, { headers: h })).json()).length;
  return { konten, teams, clubs };
}
const LAEUFE = [["SIGINT", 1500], ["SIGINT", 5000], ["SIGTERM", 3000], ["SIGTERM", 7000]];
let schlecht = 0;
console.log(`vorher: ${JSON.stringify(await reste())}`);
for (const [sig, ms] of LAEUFE) {
  const p = spawn(process.execPath, [join(root, "scripts/sicherheit/zuruecknehmen.mjs"), "-q"], { cwd: root, env: process.env, stdio: ["ignore", "pipe", "pipe"] });
  let err = "", out = "";
  p.stdout.on("data", (d) => (out += d));
  p.stderr.on("data", (d) => (err += d));
  const ende = new Promise((r) => p.on("exit", (code) => r(code)));
  await new Promise((r) => setTimeout(r, ms));
  const lief = p.exitCode === null;
  // Mitten im Anlegen, sonst sagt der Lauf nichts.
  const mitten = await reste();
  p.kill(sig);
  const code = await ende;
  const r = await reste();
  const ok = lief && code === 2 && r.konten === 0 && r.teams === 0 && r.clubs === 0;
  if (!ok) schlecht++;
  console.log(`${ok ? "ok  " : "FEHL"} ${sig} nach ${ms} ms: lief noch ${lief}, Stand beim Signal ${JSON.stringify(mitten)}, exit ${code}, danach ${JSON.stringify(r)}; stderr: ${err.trim().split("\n").slice(-1)[0] ?? ""}`);
}
console.log(schlecht ? `${schlecht} Laeufe mit Resten oder falschem Ende` : "alle Abbrueche ohne Reste, Exit 2");
process.exit(schlecht ? 1 : 0);
