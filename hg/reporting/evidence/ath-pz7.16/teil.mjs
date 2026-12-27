// Ein Drittel der Testskripte, gleiche Regeln wie scripts/check.mjs (Ausgang 0 UND Ausgabe).
import { spawnSync } from "node:child_process"; import { readdirSync } from "node:fs"; import { join } from "node:path";
const [root, i, n] = [process.argv[2], +process.argv[3], +process.argv[4]];
const alle = readdirSync(join(root,"scripts")).filter(f=>f.startsWith("test-")&&f.endsWith(".mjs")).sort();
const mein = alle.filter((_,k)=>k%n===i); let rot=0; const t=Date.now();
for (const f of mein){ const r=spawnSync(process.execPath,[join(root,"scripts",f)],{cwd:root,encoding:"utf8"}); const o=`${r.stdout??""}${r.stderr??""}`.trim();
 if(r.status!==0||!o){rot++;console.log("ROT",f,o.split("\n").slice(-8).join("\n"))} }
console.log(`Teil ${i+1}/${n}: ${mein.length} von ${alle.length} Skripten, ${rot} rot, ${Math.round((Date.now()-t)/1000)} s`); process.exit(rot?1:0);
