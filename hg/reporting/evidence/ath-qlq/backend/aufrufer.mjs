// Mechanische Suche (ath-qlq, backend 1): Wo ruft ein Bauteil eine Server-Aktion,
// und geht der Aufruf durch den Hook (`run`/`melde`/`ausfuehren` ...)?
// Aufruf: node aufrufer.mjs <repo-root>
// Gibt je Datei jede Stelle aus, an der ein aus einer *actions-Datei importierter
// Name vorkommt, mit der Kette der umgebenden Aufrufe (innen → aussen) und
// den Rahmen-Merkmalen (useFormState, form action=, startTransition, await).
import { readFileSync, readdirSync, statSync } from "node:fs";
import { join, relative, resolve, dirname } from "node:path";
import { createRequire } from "node:module";

const root = resolve(process.argv[2] ?? ".");
const require = createRequire(join(root, "package.json"));
const ts = require("typescript");

function* dateien(dir) {
  for (const f of readdirSync(dir)) {
    const p = join(dir, f);
    if (statSync(p).isDirectory()) yield* dateien(p);
    else if (/\.(tsx?|mts)$/.test(f)) yield p;
  }
}

// Alle Aktionsdateien ("use server" am Anfang).
const aktionsDateien = new Set();
for (const p of dateien(join(root, "src"))) {
  const t = readFileSync(p, "utf8");
  if (/^\s*(\/\/[^\n]*\n|\/\*[\s\S]*?\*\/\s*)*["']use server["']/.test(t)) aktionsDateien.add(p);
}

function aufloesen(von, spec) {
  let basis;
  if (spec.startsWith("@/")) basis = join(root, "src", spec.slice(2));
  else if (spec.startsWith(".")) basis = resolve(dirname(von), spec);
  else return null;
  for (const e of [".ts", ".tsx", "/index.ts"]) {
    try {
      if (statSync(basis + e).isFile()) return basis + e;
    } catch {}
  }
  return null;
}

const ergebnis = [];
for (const p of dateien(join(root, "src"))) {
  if (aktionsDateien.has(p)) continue;
  const text = readFileSync(p, "utf8");
  const sf = ts.createSourceFile(p, text, ts.ScriptTarget.ES2022, true, p.endsWith("x") ? ts.ScriptKind.TSX : ts.ScriptKind.TS);
  const client = /^\s*["']use client["']/.test(text);
  const namen = new Map(); // lokaler Name -> Aktionsdatei
  for (const s of sf.statements) {
    if (!ts.isImportDeclaration(s)) continue;
    const ziel = aufloesen(p, s.moduleSpecifier.text);
    if (!ziel || !aktionsDateien.has(ziel)) continue;
    const nb = s.importClause?.namedBindings;
    if (s.importClause?.isTypeOnly) continue;
    if (nb && ts.isNamedImports(nb)) {
      for (const el of nb.elements) if (!el.isTypeOnly) namen.set(el.name.text, relative(root, ziel));
    } else if (nb && ts.isNamespaceImport(nb)) namen.set(nb.name.text + ".*", relative(root, ziel));
  }
  if (namen.size === 0) continue;
  const stellen = [];
  const besuch = (n) => {
    if (ts.isIdentifier(n) && (namen.has(n.text) || namen.has(n.text + ".*"))) {
      const par = n.parent;
      const istImport = ts.isImportSpecifier(par) || ts.isNamespaceImport(par);
      const istTyp = ts.isTypeQueryNode(par) || ts.isTypeReferenceNode(par);
      if (!istImport && !istTyp) {
        const kette = [];
        let x = n.parent;
        while (x && x !== sf) {
          if (ts.isCallExpression(x)) kette.push(x.expression.getText(sf).slice(0, 40));
          if (ts.isAwaitExpression(x)) kette.push("await");
          if (ts.isJsxAttribute(x)) kette.push(`jsx:${x.name.getText(sf)}`);
          if (ts.isFunctionDeclaration(x) || ts.isMethodDeclaration(x)) { kette.push(`fn:${x.name?.getText(sf) ?? "?"}`); break; }
          if (ts.isVariableDeclaration(x) && ts.isIdentifier(x.name)) kette.push(`var:${x.name.text}`);
          x = x.parent;
        }
        const zeile = sf.getLineAndCharacterOfPosition(n.getStart(sf)).line + 1;
        stellen.push({ zeile, name: n.text, kette: kette.join(" < "), code: text.split("\n")[zeile - 1].trim().slice(0, 140) });
      }
    }
    ts.forEachChild(n, besuch);
  };
  besuch(sf);
  ergebnis.push({ datei: relative(root, p), client, hook: /useActionResult|useZyklusAktion|MeldeFn|\bmelde\b/.test(text), stellen });
}

ergebnis.sort((a, b) => a.datei.localeCompare(b.datei));
let n = 0;
// Server-Dateien: nur Stellen, an denen die Aktion als Prop oder Formular-Ziel
// in den Browser geht (`jsx:`); ein Aufruf auf dem Server ist kein HTTP-Aufruf.
for (const e of ergebnis) {
  const stellen = e.client ? e.stellen : e.stellen.filter((s) => s.kette.includes("jsx:"));
  if (stellen.length === 0) continue;
  console.log(`\n== ${e.datei}${e.client ? " [client]" : " [server]"}${e.hook ? " [hook]" : ""}`);
  for (const s of stellen) {
    n++;
    console.log(`  ${s.zeile}: ${s.name}  <<${s.kette}>>  | ${s.code}`);
  }
}
console.log(`\n${aktionsDateien.size} Aktionsdateien, ${ergebnis.length} Dateien mit Importen, ${n} Stellen`);
