// F9-Suche (backend 3): Helfer, die schreiben, ohne das Schrittprotokoll `s`
// mitzunehmen, und innerhalb von schreibAktion/guard gerufen werden.
// Ausgabe: Datei:Zeile  Aktion  ruft Helfer (Herkunft)  – mit/ohne s
import ts from "/Users/lukaslue/orca/workspaces/athlenergy/ath-pz715-b2/node_modules/typescript/lib/typescript.js";
import { readFileSync, readdirSync } from "node:fs";
import { join } from "node:path";
const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-pz715-b2";

const SCHREIB = new Set(["insert", "update", "upsert", "delete"]);
const istSchreib = (n) => {
  if (!ts.isCallExpression(n) || !ts.isPropertyAccessExpression(n.expression)) return false;
  const name = n.expression.name.text;
  if (SCHREIB.has(name)) return /\.from\(/.test(n.expression.expression.getText());
  return /^(updateUserById|deleteUser|createUser)$/.test(name) && /auth\.admin$/.test(n.expression.expression.getText());
};
const enthaeltSchreib = (fn) => {
  let ja = false;
  const b = (n) => { if (istSchreib(n)) ja = true; ts.forEachChild(n, b); };
  b(fn);
  return ja;
};
const alle = [];
const gehe = (d) => {
  for (const e of readdirSync(join(WT, d), { withFileTypes: true })) {
    if (e.isDirectory()) gehe(join(d, e.name));
    else if (/\.ts$/.test(e.name)) alle.push(join(d, e.name));
  }
};
gehe("src");
const parse = (f) => ts.createSourceFile(f, readFileSync(join(WT, f), "utf8"), ts.ScriptTarget.Latest, true, ts.ScriptKind.TS);

// Schreibende Funktionen in src/lib (exportiert): Name → Datei
const libSchreiber = new Map();
for (const f of alle.filter((f) => f.startsWith("src/lib/"))) {
  const sf = parse(f);
  for (const st of sf.statements)
    if (ts.isFunctionDeclaration(st) && st.name && enthaeltSchreib(st)) libSchreiber.set(st.name.text, f);
}

const aktionsDateien = alle.filter((f) => /actions[^/]*\.ts$/.test(f));
for (const f of aktionsDateien) {
  const sf = parse(f);
  const lokal = new Map();
  for (const st of sf.statements)
    if (ts.isFunctionDeclaration(st) && st.name && enthaeltSchreib(st)) lokal.set(st.name.text, st);
  // Aufrufe in Rückrufen von schreibAktion/guard
  const besuche = (n, inAktion) => {
    if (ts.isCallExpression(n) && ts.isIdentifier(n.expression) && /^(schreibAktion|guard)$/.test(n.expression.text)) {
      for (const a of n.arguments) besuche(a, true);
      return;
    }
    // Ein Helfer mit Parameter `s` laeuft im Protokoll einer Aktion.
    if (ts.isFunctionDeclaration(n) && n.parameters.some((p) => ts.isIdentifier(p.name) && p.name.text === "s")) {
      ts.forEachChild(n, (k) => besuche(k, true));
      return;
    }
    if (inAktion && ts.isCallExpression(n) && ts.isIdentifier(n.expression)) {
      const name = n.expression.text;
      const herkunft = lokal.has(name) ? "lokal" : libSchreiber.has(name) ? libSchreiber.get(name) : null;
      if (herkunft) {
        const mitS = n.arguments.some((a) => ts.isIdentifier(a) && a.text === "s");
        const z = sf.getLineAndCharacterOfPosition(n.getStart(sf)).line + 1;
        console.log(`${f}:${z}  ${name} (${herkunft}) – ${mitS ? "mit s" : "OHNE s"}`);
      }
    }
    ts.forEachChild(n, (k) => besuche(k, inAktion));
  };
  besuche(sf, false);
}
