// Wertet eine Kettenausgabe aus: alle Zeilen ausser KAT-…, dazu je Paar
// "a=b" die Unterschiede der Katalog-Bloecke (nur in a / nur in b).
//   node p2-auswerten.mjs <ausgabe.txt> A=B [A=C ...]
import { readFileSync } from "node:fs";
const [datei, ...paare] = process.argv.slice(2);
const z = readFileSync(datei, "utf8").split("\n");
const kat = {};
let ignoriert = 0;
const flush = () => { if (ignoriert) { console.log(`(${ignoriert}x "current transaction is aborted, commands ignored")`); ignoriert = 0; } };
for (const l of z) {
  const m = l.match(/^KAT-([^|]+)\|(.*)$/);
  if (m) { flush(); (kat[m[1]] ??= []).push(m[2]); }
  else if (l.includes("current transaction is aborted")) ignoriert++;
  else if (l.trim()) { flush(); console.log(l.length > 300 ? l.slice(0, 300) + " …" : l); }
}
flush();
for (const [n, v] of Object.entries(kat)) console.log(`Katalog ${n}: ${v.length} Zeilen`);
for (const p of paare) {
  const [a, b] = p.split("=");
  if (!kat[a] || !kat[b]) { console.log(`VERGLEICH ${p}: Block fehlt`); process.exitCode = 1; continue; }
  const A = new Set(kat[a]), B = new Set(kat[b]);
  const nurA = kat[a].filter((x) => !B.has(x)), nurB = kat[b].filter((x) => !A.has(x));
  console.log(`VERGLEICH ${a} gegen ${b}: nur ${a} ${nurA.length}, nur ${b} ${nurB.length}${nurA.length + nurB.length === 0 ? " -> GLEICH" : ""}`);
  for (const x of nurA) console.log(`  - ${x.slice(0, 220)}`);
  for (const x of nurB) console.log(`  + ${x.slice(0, 220)}`);
}
