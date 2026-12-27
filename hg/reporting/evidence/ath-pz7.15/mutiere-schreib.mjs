// Gegenproben backend 3 (F1): schreibt eine mutierte Fassung von
// scripts/test-schreibpruefung.mjs in den Scratch. Aufruf:
//   node mutiere-schreib.mjs <name>  → schreibt mutant-<name>.mjs
// Danach: node mutant-<name>.mjs --wurzel <worktree>
import { readFileSync, writeFileSync } from "node:fs";
const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-pz715-b2";
const hier = import.meta.dirname;
let s = readFileSync(`${WT}/scripts/test-schreibpruefung.mjs`, "utf8");
s = s.replace('import ts from "typescript";', `import ts from "${WT}/node_modules/typescript/lib/typescript.js";`);

const MUT = {
  // M1: Leser wieder ueber den Namen (die alte Regel)
  name: [["n.text === decl.text && symbolVon(n) === sym", "n.text === decl.text"]],
  // M2: then wieder ueber den Text der Argumente
  thenText: [
    [
      'if (name === "then") return rueckrufPrueft(p.parent.arguments[0]) ? null : "then ohne error";',
      'if (name === "then") return /\\berror\\b/.test(p.parent.arguments.map((a) => a.getText()).join(" ")) ? null : "then ohne error";',
    ],
  ],
  // M3: Bauer-Regel auch fuer abgewartete Ergebnisse
  bauer: [["        bauer &&\n", ""]],
  // M4: for-of wieder ueber den Text des Rumpfs
  forOfText: [
    [
      "bindungGeprueft(p.initializer.declarations[0].name, umgebendeFunktion(p))",
      "/\\berror\\b/.test(p.statement.getText())",
    ],
  ],
};
const name = process.argv[2];
for (const [a, b] of MUT[name]) {
  const k = s.split(a).length - 1;
  if (k !== 1) throw new Error(`Mutation ${name}: ${k} Treffer fuer ${a.slice(0, 40)}`);
  s = s.replace(a, b);
}
writeFileSync(`${hier}/mutant-${name}.mjs`, s);
console.log(`mutant-${name}.mjs geschrieben`);
