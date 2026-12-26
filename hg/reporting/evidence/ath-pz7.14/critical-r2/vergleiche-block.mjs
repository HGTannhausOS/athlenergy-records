// Prueft, dass block-selbstpruefung.sql (ohne Kommentarzeilen) woertlich Z. 162-226 der Migration ist.
import { readFileSync } from "node:fs";
const [mig, block] = process.argv.slice(2);
const ohne = (zeilen) => zeilen.filter((z) => !/^\s*--/.test(z));
const a = ohne(readFileSync(mig, "utf8").split("\n").slice(161, 226));
const b = ohne(readFileSync(block, "utf8").split("\n")).filter((z) => z !== "");
const a2 = a.filter((z) => z !== "");
let abw = 0;
for (let i = 0; i < Math.max(a2.length, b.length); i++) if (a2[i] !== b[i]) { abw++; console.log(`#${i}\n M: ${a2[i]}\n B: ${b[i]}`); }
console.log(`Zeilen Migration ${a2.length}, Block ${b.length}, Abweichungen ${abw}`);
process.exit(abw ? 1 : 0);
