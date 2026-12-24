// Zeigt nur die prints-Muster der Regeldatei (value-Muster nur als Laenge).
import { readFileSync } from "node:fs";
const p = JSON.parse(readFileSync(process.argv[2], "utf8"));
(p.secret || []).forEach((e, k) => {
  if (typeof e !== "object") { console.log(`#${k + 1}: keine Objektform`); return; }
  if (e.kind === "prints") console.log(`#${k + 1} [${e.label}]: ${e.pattern}`);
  else console.log(`#${k + 1} [${e.label}] Art ${e.kind}, Laenge ${String(e.pattern).length}`);
});
