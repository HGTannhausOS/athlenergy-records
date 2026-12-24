// Probe (scratch, storage 2): raeumen die drei Testskripte ihren Wegwerf-Ordner auch nach einer
// Ausnahme und nach SIGINT auf? Gegenprobe: Abwandlung ohne den exit-Haken muss den Ordner liegen lassen.
// Aufruf: node aufraeumen-probe.mjs <worktree>
import { spawnSync } from "node:child_process";
import { existsSync, mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { join } from "node:path";

const wt = process.argv[2];
const hier = join(import.meta.dirname, "aufraeumen");
mkdirSync(join(hier, "scripts"), { recursive: true });
const HAKEN = 'for (const sig of ["SIGINT", "SIGTERM", "SIGHUP"]) process.on(sig, () => process.exit(1));\n';
const AUSNAHME = 'console.error("TMP=" + tmp); throw new Error("absichtlich");\n';
const SIGNAL = 'console.error("TMP=" + tmp); process.kill(process.pid, "SIGINT"); await new Promise((r) => setTimeout(r, 5000));\n';
let fail = 0;
for (const name of ["test-stack-skripte.mjs", "test-device-sign-in.mjs", "test-env-vorrang.mjs"]) {
  const echt = readFileSync(join(wt, "scripts", name), "utf8");
  if (echt.split(HAKEN).length !== 2) { console.log(`${name}: Haken nicht genau einmal gefunden`); fail++; continue; }
  for (const [art, einschub] of [["Ausnahme", AUSNAHME], ["SIGINT", SIGNAL]]) {
    for (const mitHaken of [true, false]) {
      let text = echt.replace(HAKEN, HAKEN + einschub);
      if (!mitHaken) text = text.replace('process.on("exit", () => rmSync(tmp, { recursive: true, force: true }));\n', "");
      const datei = join(hier, "scripts", name);
      writeFileSync(datei, text);
      const r = spawnSync(process.execPath, [datei], { encoding: "utf8", timeout: 30000 });
      const m = /TMP=(\S+)/.exec(r.stderr);
      const bleibt = m ? existsSync(m[1]) : null;
      const soll = !mitHaken;
      const ok = m && bleibt === soll && r.status !== 0;
      if (!ok) fail++;
      console.log(`${name} ${art} ${mitHaken ? "mit Haken" : "OHNE Haken (Gegenprobe)"}: Ausgang ${r.status}, Ordner ${bleibt === null ? "?" : bleibt ? "liegt noch" : "weg"} -> ${ok ? "wie erwartet" : "FALSCH"}`);
      if (m && bleibt) rmSync(m[1], { recursive: true, force: true });
    }
  }
}
console.log(fail === 0 ? "PROBE OK" : `PROBE ROT (${fail})`);
process.exit(fail ? 1 : 0);
