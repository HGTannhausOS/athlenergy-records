// critical 1b: ungenutzte benannte Importe in den geaenderten Dateien (TS-AST).
import { createRequire } from "node:module";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { join } from "node:path";
const ROOT = process.cwd();
const ts = createRequire(join(ROOT, "package.json"))("typescript");
const files = execFileSync("git", ["diff", "--name-only", "632f1bd...be7f0a7", "--", "src"], { encoding: "utf8" })
  .split("\n").filter((f) => /\.(ts|tsx)$/.test(f));
let n = 0;
for (const f of files) {
  const src = readFileSync(join(ROOT, f), "utf8");
  const sf = ts.createSourceFile(f, src, ts.ScriptTarget.Latest, true, f.endsWith("x") ? ts.ScriptKind.TSX : ts.ScriptKind.TS);
  const names = [];
  for (const st of sf.statements) {
    if (!ts.isImportDeclaration(st) || !st.importClause) continue;
    const c = st.importClause;
    if (c.name) names.push(c.name.text);
    if (c.namedBindings && ts.isNamedImports(c.namedBindings)) for (const e of c.namedBindings.elements) names.push(e.name.text);
    if (c.namedBindings && ts.isNamespaceImport(c.namedBindings)) names.push(c.namedBindings.name.text);
  }
  const used = new Map(names.map((x) => [x, 0]));
  const visit = (node) => {
    if (ts.isIdentifier(node) && used.has(node.text)) {
      let p = node.parent;
      const inImport = (() => { while (p) { if (ts.isImportDeclaration(p)) return true; p = p.parent; } return false; })();
      if (!inImport) used.set(node.text, used.get(node.text) + 1);
    }
    ts.forEachChild(node, visit);
  };
  visit(sf);
  for (const [k, v] of used) if (v === 0) { console.log(`${f}: ${k} ungenutzt`); n++; }
}
console.log(`${files.length} Dateien, ${n} ungenutzte Importe`);
