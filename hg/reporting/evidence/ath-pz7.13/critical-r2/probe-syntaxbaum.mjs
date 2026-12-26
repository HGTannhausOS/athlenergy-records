// Probe critical Runde 2 (ath-pz7.13): schwerImporte aus scripts/test-ladezeit.mjs@5e7425c
// woertlich kopiert, plus Varianten mit je einem entfernten Zweig (Mutation nur hier),
// gegen die Selbsttestfaelle des Skripts und einige zusaetzliche.
// Aufruf: node probe-syntaxbaum.mjs <worktree>
import { createRequire } from "node:module";
import { extname, join } from "node:path";
const require = createRequire(join(process.argv[2], "package.json"));
const ts = require("typescript");

const SCHWER = "jspdf";
const istSchwer = (spec) => typeof spec === "string" && spec.startsWith(SCHWER);
function skriptArt(name) {
  const e = extname(name);
  if (e === ".tsx") return ts.ScriptKind.TSX;
  if (e === ".ts") return ts.ScriptKind.TS;
  if (e === ".jsx") return ts.ScriptKind.JSX;
  return ts.ScriptKind.JS;
}
function mache(mut) {
  return function schwerImporte(quelltext, name = "probe.tsx") {
    const sf = ts.createSourceFile(name, quelltext, ts.ScriptTarget.Latest, false, skriptArt(name));
    const statisch = [];
    let dynamisch = 0;
    const text = (n) => (n && ts.isStringLiteralLike(n) ? n.text : null);
    const visit = (n) => {
      if (ts.isImportDeclaration(n)) {
        const spec = text(n.moduleSpecifier);
        if (mut !== "importDecl" && istSchwer(spec) && (mut === "ohneTypPruefung" || !n.importClause?.isTypeOnly)) statisch.push(spec);
      } else if (ts.isExportDeclaration(n)) {
        const spec = text(n.moduleSpecifier);
        if (mut !== "exportDecl" && istSchwer(spec) && !n.isTypeOnly) statisch.push(spec);
      } else if (ts.isImportEqualsDeclaration(n)) {
        const r = n.moduleReference;
        const spec = ts.isExternalModuleReference(r) ? text(r.expression) : null;
        if (mut !== "importEquals" && istSchwer(spec) && !n.isTypeOnly) statisch.push(spec);
      } else if (ts.isCallExpression(n)) {
        const spec = text(n.arguments[0]);
        if (n.expression.kind === ts.SyntaxKind.ImportKeyword) {
          if (istSchwer(spec)) dynamisch++;
        } else if (mut !== "require" && ts.isIdentifier(n.expression) && n.expression.text === "require" && istSchwer(spec)) {
          statisch.push(spec);
        }
      }
      if (mut !== "keineKinder") ts.forEachChild(n, visit);
      else if (n.kind === ts.SyntaxKind.SourceFile) ts.forEachChild(n, (k) => { if (!ts.isCallExpression(k)) visit(k); });
    };
    visit(sf);
    return { statisch, dynamisch };
  };
}
const kaputt = {
  "Standard-Import": `import jsPDF from "jspdf";`,
  "Autotable, einfache Anfuehrung": `import autoTable from 'jspdf-autotable'`,
  "mehrzeilig, benannt": `import {\n  a,\n  b,\n} from "jspdf";`,
  "ohne Namen": `import "jspdf";`,
  "durchgereicht": `export { default } from "jspdf";`,
  "type nur an einem Namen": `import { type X, jsPDF } from "jspdf";`,
  "hinter einem Import ohne Semikolon": `import type { T } from "a"\nimport jsPDF from "jspdf"`,
  "require": `const p = require("jspdf");`,
  "Unterpfad": `import x from "jspdf/dist/jspdf.es.min.js";`,
  "Zuweisung mit require": `import J = require("jspdf");`,
  "alle Namen mit type": `import { type X } from "jspdf";`,
  "image/* + Blockkommentar": `const A = "image/*";\nimport jsPDF from "jspdf";\n/** doc */`,
  "require in JSX": `export function X() { return <input accept="image/*" />; }\nconst p = require("jspdf");\n/** doc */`,
  "a//b": `const u = "a//b"; import jsPDF from "jspdf";`,
  "Standardimport namens type": `import type from "jspdf";`,
};
const heil = {
  "nur Typ": `import type jsPDF from "jspdf";`,
  "mehrzeiliger Typ": `import type {\n  a,\n  b,\n} from "jspdf-autotable";`,
  "nachgeladen": `const { default: J } = await import("jspdf");`,
  "nachgeladen im Promise.all": `const [x, y] = await Promise.all([\n import("jspdf"),\n import("jspdf-autotable"),\n]);`,
  "auskommentiert": `// import jsPDF from "jspdf";\n/* import a from "jspdf-autotable"; */`,
  "Typ nach Import ohne Semikolon": `import a from "x"\nimport type { T } from "jspdf"`,
  "fremdes Modul": `import { h } from "./jspdf-helfer";`,
  "Adresse im Text": `const u = "https://example.org/jspdf"; // import x from "jspdf"`,
  "nur Typ durchgereicht": `export type { X } from "jspdf";`,
  "Typ-Import neben /*": `import type { A } from "jspdf-autotable";\nconst s = "image/*"; /* x */`,
  "Text mit import-Zeile": "const t = `import a from \"jspdf\"`;",
  "Typ per import-Typ": `type T = typeof import("jspdf");`,
};
const zusatz = {
  // erwartet statisch:
  "export * from": [`export * from "jspdf";`, 1, "x.ts"],
  "export * as": [`export * as J from "jspdf";`, 1, "x.ts"],
  "Standard plus type-Name": [`import jsPDF, { type X } from "jspdf";`, 1, "x.ts"],
  "require mit Template": ["const p = require(`jspdf`);", 1, "x.js"],
  "export import = require": [`export import J = require("jspdf");`, 1, "x.ts"],
  "require tief im Ausdruck": [`function f() { if (a) { return g(require("jspdf")); } }`, 1, "x.js"],
  "Import in .mjs": [`import jsPDF from "jspdf";`, 1, "x.mjs"],
  "Import in .ts mit Cast": [`const n = <number>x;\nimport jsPDF from "jspdf";`, 1, "x.ts"],
  // erwartet heil:
  "import type = require": [`import type J = require("jspdf");`, 0, "x.ts"],
  "import() mit Template": ["const m = await import(`jspdf`);", 0, "x.ts"],
};
const varianten = ["original", "ohneTypPruefung", "importDecl", "exportDecl", "importEquals", "require", "keineKinder"];
for (const v of varianten) {
  const f = mache(v);
  const rot = [];
  for (const [n, t] of Object.entries(kaputt)) if (f(t).statisch.length !== 1) rot.push(`kaputt:${n}`);
  for (const [n, t] of Object.entries(heil)) if (f(t).statisch.length !== 0) rot.push(`heil:${n}`);
  const zus = [];
  if (v === "original") for (const [n, [t, soll, name]] of Object.entries(zusatz)) {
    const ist = f(t, name).statisch.length;
    zus.push(`${ist === soll ? "ok " : "ABW"} ${n}: ${ist} (soll ${soll})`);
  }
  console.log(`${v}: Selbsttest ${rot.length ? "ROT bei " + rot.join(", ") : "gruen"}`);
  for (const z of zus) console.log("   " + z);
}
