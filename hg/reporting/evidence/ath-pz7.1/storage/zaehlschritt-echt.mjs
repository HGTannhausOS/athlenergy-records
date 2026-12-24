// Fuehrt den run:-Block „Migrationen gezaehlt“ aus ci.yml woertlich gegen den laufenden lokalen
// Stack aus (nur lesend: eine count-Abfrage im Container). Aufruf: node zaehlschritt-echt.mjs <worktree>
import { spawnSync } from "node:child_process";
import { readFileSync, writeFileSync } from "node:fs";
import { createRequire } from "node:module";
import { join } from "node:path";
const wt = process.argv[2];
const yaml = createRequire(join(wt, "package.json"))("js-yaml");
const wf = yaml.load(readFileSync(join(wt, ".github/workflows/ci.yml"), "utf8"));
const run = wf.jobs.datenbank.steps.find((s) => s.name === "Migrationen gezaehlt").run;
const datei = join(import.meta.dirname, "zaehlschritt.sh");
writeFileSync(datei, run);
const r = spawnSync("bash", ["--noprofile", "--norc", "-eo", "pipefail", datei], { cwd: wt, encoding: "utf8" });
process.stdout.write(r.stdout + r.stderr);
console.log(`Ausgang ${r.status}`);
