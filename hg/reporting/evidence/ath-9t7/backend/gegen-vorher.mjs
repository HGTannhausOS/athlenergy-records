// Laeuft test-zyklus-akte.mjs gegen den Lader von HEAD (vor ath-9t7).
// Erwartung: ROT. Schreibt eine Kopie des Tests mit festem Wurzelpfad und
// ausgetauschter QUELLE neben sich und fuehrt sie aus.
import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { execFileSync } from "node:child_process";

const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-9t7-akte-nicht-freigegeben";
const hier = import.meta.dirname;
writeFileSync(
  join(hier, "cycleFlagsServer-vorher.ts"),
  execFileSync("git", ["show", "HEAD:src/lib/cycleFlagsServer.ts"], { cwd: WT, encoding: "utf8" })
);
let t = readFileSync(join(WT, "scripts/test-zyklus-akte.mjs"), "utf8");
const a = 'const root = resolve(import.meta.dirname, "..");';
const b = 'const QUELLE = join(root, "src/lib/cycleFlagsServer.ts");';
if (t.split(a).length !== 2 || t.split(b).length !== 2) throw new Error("Ersetzung greift nicht");
t = t.replace(a, `const root = ${JSON.stringify(WT)};`);
t = t.replace(b, `const QUELLE = ${JSON.stringify(join(hier, "cycleFlagsServer-vorher.ts"))};`);
// typescript aus dem Worktree aufloesen
t = t.replace('import ts from "typescript";', `import ts from ${JSON.stringify(join(WT, "node_modules/typescript/lib/typescript.js"))};`);
writeFileSync(join(hier, "test-gegen-vorher.mjs"), t);
try {
  execFileSync("node", [join(hier, "test-gegen-vorher.mjs")], { stdio: "inherit" });
  console.log("EXIT 0");
} catch (e) {
  console.log(`EXIT ${e.status}`);
}
