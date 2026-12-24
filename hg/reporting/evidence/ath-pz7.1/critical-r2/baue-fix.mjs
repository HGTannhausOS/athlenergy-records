// Legt den vorgeschlagenen Fix (`]` am Klassenanfang abweisen) als eigene Datei im Scratch an.
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";
const [quelle, ziel] = process.argv.slice(2);
const s = readFileSync(join(quelle, "scripts/zaehle-geheimnisse.mjs"), "utf8");
const neu = s.replace('      if (muster[i + 1] === "]") i++;\n', '      if (muster[i + 1] === "]") return true;\n');
if (neu === s) throw new Error("Fix greift nicht");
mkdirSync(join(ziel, "scripts"), { recursive: true });
writeFileSync(join(ziel, "scripts/zaehle-geheimnisse.mjs"), neu);
console.log("Fix angelegt");
