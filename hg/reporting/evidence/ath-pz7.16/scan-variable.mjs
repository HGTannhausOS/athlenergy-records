// Probe: Variablen = new Date() und danach .getX() oder dateKey(v) im selben Rumpf.
import { readdirSync, readFileSync, statSync } from "node:fs";
import { join, relative } from "node:path";
import { createRequire } from "node:module";
const root = process.argv[2];
const require = createRequire(join(root, "package.json"));
const ts = require("typescript");

const GET = /^get(FullYear|Month|Date|Day|Hours|Minutes)$/;
const istNeuesDatum = (n) => n && ts.isNewExpression(n) && ts.isIdentifier(n.expression) && n.expression.text === "Date" && (!n.arguments || n.arguments.length === 0);
function rumpf(n) {
  let p = n.parent;
  while (p && !ts.isFunctionLike(p) && !ts.isSourceFile(p)) p = p.parent;
  return p;
}
function scan(text, datei) {
  const sf = ts.createSourceFile(datei, text, ts.ScriptTarget.Latest, true, datei.endsWith(".tsx") ? ts.ScriptKind.TSX : ts.ScriptKind.TS);
  const treffer = [];
  const decls = [];
  const besuch = (n) => {
    if (ts.isVariableDeclaration(n) && ts.isIdentifier(n.name) && istNeuesDatum(n.initializer)) decls.push(n);
    if (ts.isBinaryExpression(n) && n.operatorToken.kind === ts.SyntaxKind.EqualsToken && ts.isIdentifier(n.left) && istNeuesDatum(n.right)) decls.push({ name: n.left, parent: n.parent, _n: n });
    ts.forEachChild(n, besuch);
  };
  besuch(sf);
  for (const d of decls) {
    const name = d.name.text;
    const r = rumpf(d._n ?? d);
    const arten = new Set();
    const suche = (n) => {
      if (ts.isCallExpression(n) && ts.isPropertyAccessExpression(n.expression) && ts.isIdentifier(n.expression.expression) && n.expression.expression.text === name && GET.test(n.expression.name.text) && n.arguments.length === 0) arten.add(n.expression.name.text);
      if (ts.isCallExpression(n) && ts.isIdentifier(n.expression) && n.arguments.some((a) => ts.isIdentifier(a) && a.text === name)) arten.add(`${n.expression.text}(${name})`);
      ts.forEachChild(n, suche);
    };
    suche(r);
    const z = sf.getLineAndCharacterOfPosition((d._n ?? d).getStart(sf)).line + 1;
    treffer.push(`${relative(root, datei)}:${z} ${name} → ${[...arten].join(", ") || "-"}`);
  }
  return treffer;
}
const dateien = [];
const lauf = (d) => { for (const n of readdirSync(d)) { const p = join(d, n); if (statSync(p).isDirectory()) lauf(p); else if (/\.(ts|tsx)$/.test(n)) dateien.push(p); } };
lauf(join(root, "src"));
for (const p of dateien) for (const t of scan(readFileSync(p, "utf8"), p)) console.log(t);
