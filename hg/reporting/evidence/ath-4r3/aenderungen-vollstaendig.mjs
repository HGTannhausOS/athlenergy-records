import { readFileSync } from "node:fs";
const doc = readFileSync("docs/aenderungen.md", "utf8");
const lines = readFileSync("/private/tmp/claude-501/s/567064107387/scratchpad/fehlend.txt", "utf8").split("\n").filter(Boolean);
let fehlt = 0;
for (const b of lines) if (!doc.includes("`" + b + "`")) { console.log("FEHLT Branch:", b); fehlt++; }
console.log(`Branches: ${lines.length} gelesen, ${fehlt} fehlen`);
const nr = ["0133","0134","0135","0136","0142","0145","0146","0147","0148","0149","0150","0151","0152","0153"];
let nf = 0;
for (const n of nr) if (!doc.includes(n)) { console.log("FEHLT Nummer:", n); nf++; }
console.log(`Migrationen: ${nr.length} geprueft, ${nf} fehlen`);
process.exit(fehlt + nf ? 1 : 0);
