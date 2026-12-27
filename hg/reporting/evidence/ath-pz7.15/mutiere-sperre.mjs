// Gegenproben backend 4 (N1): je eine Mutation an einer der sechs Sperren in
// src/app/admin/blocks/actions.ts, auf einer Kopie im Scratch. Dazu eine Kopie
// von scripts/test-belegung.mjs, die diese Aktionsdatei liest (Abschnitt 8 und 9)
// und sonst den Worktree benutzt. Das Repo bleibt unberuehrt.
// Aufruf:  node mutiere-sperre.mjs <name>
//   → mutant-actions-<name>.ts, mutant-sperre-<name>.mjs
// Danach (im Worktree): node <scratch>/mutant-sperre-<name>.mjs
import { readFileSync, writeFileSync } from "node:fs";
const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-pz715-b2";
const hier = import.meta.dirname;

const MUT = {
  // Kontrolle: Kopie ohne Mutation muss gruen sein
  heil: [],
  // deleteBlock: der Filter ueber lockedPlans faellt weg
  deleteBlock: [["const removable = planIds.filter((id) => !lockedPlans.has(id));", "const removable = planIds;"]],
  // clearCells: die Mutation des Reviews
  clearCells: [["const free = targetDays.filter((d) => !locked.has(d));", "const free = targetDays;"]],
  // clearCells, zweite Form: belegt statt erfasst
  clearCellsBelegt: [["      const { erfasst: locked } = await s.liesAlle(", "      const { belegt: locked } = await s.liesAlle("]],
  // setBlockWeeks: die Sperre greift nie
  setBlockWeeks: [
    [
      'if (belegt.size > 0)\n            return {\n              ok: false,\n              message: "In den wegfallenden Wochen',
      'if (false)\n            return {\n              ok: false,\n              message: "In den wegfallenden Wochen',
    ],
  ],
  // setBlockWeekdays: die Sperre greift nie
  setBlockWeekdays: [
    [
      'if (belegt.size > 0)\n            return {\n              ok: false,\n              message: "An den zu streichenden Tagen',
      'if (false)\n            return {\n              ok: false,\n              message: "An den zu streichenden Tagen',
    ],
  ],
  // zieleSchreibenSchritte: erfasste Tage zaehlen als beschreibbar
  zieleSchreibenSchritte: [["if (id == null || lockedDays.has(id)) return false;", "if (id == null) return false;"]],
  // zielTageOhneErfasste: frei = alle Zieltage
  zielTageOhneErfasste: [["const frei = [...new Set(targetDays)].filter((d) => !locked.has(d));", "const frei = [...new Set(targetDays)];"]],
};

const name = process.argv[2];
if (!MUT[name]) throw new Error(`unbekannte Mutation ${name}; bekannt: ${Object.keys(MUT).join(", ")}`);
let a = readFileSync(`${WT}/src/app/admin/blocks/actions.ts`, "utf8");
for (const [von, nach] of MUT[name]) {
  const k = a.split(von).length - 1;
  if (k !== 1) throw new Error(`Mutation ${name}: ${k} Treffer fuer ${von.slice(0, 50)}`);
  a = a.replace(von, nach);
}
const aktionen = `${hier}/mutant-actions-${name}.ts`;
writeFileSync(aktionen, a);

let t = readFileSync(`${WT}/scripts/test-belegung.mjs`, "utf8");
const ersetze = (von, nach, anzahl) => {
  const k = t.split(von).length - 1;
  if (k !== anzahl) throw new Error(`Testkopie: ${k} statt ${anzahl} Treffer fuer ${von}`);
  t = t.split(von).join(nach);
};
ersetze('import ts from "typescript";', `import ts from "${WT}/node_modules/typescript/lib/typescript.js";`, 1);
ersetze('const root = resolve(import.meta.dirname, "..");', `const root = ${JSON.stringify(WT)};`, 1);
ersetze('join(root, "src/app/admin/blocks/actions.ts")', JSON.stringify(aktionen), 3);
writeFileSync(`${hier}/mutant-sperre-${name}.mjs`, t);
console.log(`mutant-actions-${name}.ts und mutant-sperre-${name}.mjs geschrieben`);
