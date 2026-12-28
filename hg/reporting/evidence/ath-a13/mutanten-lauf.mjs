// Laesst scripts/test-entwuerfe.mjs gegen jede Mutante laufen, eine nach der
// anderen, und zeigt Exitcode und die roten Zeilen. Zuletzt gegen die heile Fassung.
// Aufruf: TZ=<zone> node mutanten-lauf.mjs <repo-wurzel>
import { spawnSync } from "node:child_process";
import { readdirSync } from "node:fs";
import { join } from "node:path";

const root = process.argv[2];
const hier = import.meta.dirname;
const laeufe = readdirSync(hier).filter((f) => /^m\d\d_.*\.ts$/.test(f)).sort().map((f) => [f, join(hier, f)]);
laeufe.push(["HEIL", join(root, "src/lib/training/entwuerfe.ts")]);
for (const [name, datei] of laeufe) {
  const r = spawnSync(process.execPath, [join(root, "scripts/test-entwuerfe.mjs")], {
    cwd: root,
    env: { ...process.env, ENTWUERFE_MODUL: datei },
    encoding: "utf8",
  });
  const zeilen = (r.stdout + r.stderr).trim().split("\n");
  const rot = zeilen.filter((z) => z.startsWith("FAIL"));
  console.log(`${name}: exit ${r.status}, ${zeilen[zeilen.length - 1]}`);
  for (const z of rot.slice(0, 4)) console.log(`   ${z.slice(0, 160)}`);
  if (rot.length > 4) console.log(`   … ${rot.length - 4} weitere`);
}
