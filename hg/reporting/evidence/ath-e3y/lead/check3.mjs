// Wie scripts/check.mjs -q, nur drei Prüfungen nebeneinander. Gleiche Regel: Ausgang != 0 oder keine Ausgabe = rot.
import { spawn } from "node:child_process";
import { readdirSync } from "node:fs";
import { join } from "node:path";
const root = process.argv[2], t0 = Date.now();
const liste = readdirSync(join(root, "scripts")).filter((f) => f.startsWith("test-") && f.endsWith(".mjs")).sort();
const auftraege = [["tsc", "npx", ["tsc", "--noEmit"]], ...liste.map((f) => [f, process.execPath, [join(root, "scripts", f)]])];
const rot = [];
let i = 0, fertig = 0;
const lauf = ([name, cmd, args]) => new Promise((ok) => {
  let out = "";
  const p = spawn(cmd, args, { cwd: root });
  p.stdout.on("data", (d) => (out += d)); p.stderr.on("data", (d) => (out += d));
  p.on("error", (e) => { out += e.message; });
  p.on("close", (code) => {
    fertig++;
    if (code !== 0 || (name !== "tsc" && out.trim() === "")) rot.push([name, code, out.trim().split("\n").slice(-10)]);
    ok();
  });
});
await Promise.all([0, 1, 2].map(async () => { while (i < auftraege.length) await lauf(auftraege[i++]); }));
for (const [n, c, l] of rot) console.log(`── ${n} (Ausgang ${c})\n   ${l.join("\n   ")}`);
console.log(`${rot.length ? "ROT" : "GRUEN"} – ${fertig} von ${auftraege.length} gelaufen (tsc und ${liste.length} Testskripte), ${rot.length} rot, ${((Date.now() - t0) / 1000).toFixed(1)} s`);
process.exit(rot.length ? 1 : 0);
