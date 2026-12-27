// Vergleicht Lader (stack-lader.txt) und SQL (stack-sql-*.txt), Zeile für Zeile, sortiert.
import { readFileSync } from "node:fs";
import { join } from "node:path";
const d = process.argv[2];
const zeilen = (t) => t.split("\n").map((z) => z.trim()).filter(Boolean).sort();
const [spielerL, uebungL] = readFileSync(join(d, "stack-lader.txt"), "utf8").split("--\n");
const paare = [["Spieler|Slots|Sätze", zeilen(spielerL), zeilen(readFileSync(join(d, "stack-sql-spieler.txt"), "utf8"))], ["Spieler|Übung|Sätze", zeilen(uebungL), zeilen(readFileSync(join(d, "stack-sql-uebung.txt"), "utf8"))]];
let rot = 0;
for (const [name, a, b] of paare) {
  const nurA = a.filter((x) => !b.includes(x)), nurB = b.filter((x) => !a.includes(x));
  const slots = name.startsWith("Spieler|Slots") ? a.reduce((s, z) => s + Number(z.split("|")[1]), 0) : null;
  const saetze = a.reduce((s, z) => s + Number(z.split("|")[2]), 0);
  console.log(`${name}: Lader ${a.length} Zeilen, SQL ${b.length} Zeilen, nur Lader ${nurA.length}, nur SQL ${nurB.length}; Summe Sätze ${saetze}${slots != null ? `, Summe Slots ${slots}` : ""}`);
  for (const x of [...nurA.map((z) => `  nur Lader: ${z}`), ...nurB.map((z) => `  nur SQL:   ${z}`)].slice(0, 10)) console.log(x);
  if (nurA.length || nurB.length) rot++;
}
process.exit(rot ? 1 : 0);
