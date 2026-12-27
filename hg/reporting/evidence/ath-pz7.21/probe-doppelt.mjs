// Probe critical ath-pz7.21 r1: verteileUmhaengen bei derselben Messung unter
// anderer Einheitsnummer, Teilgleichheit, und Konvergenz einer Alternative.
// Aufruf: node probe-doppelt.mjs <repo-root>
import { readFileSync } from "node:fs";
import { join } from "node:path";
import Module, { createRequire } from "node:module";

const root = process.argv[2];
const require = createRequire(join(root, "package.json"));
const ts = require("typescript");
Module._extensions[".ts"] = (m, f) =>
  m._compile(ts.transpileModule(readFileSync(f, "utf8"), { fileName: f, compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020, esModuleInterop: true } }).outputText, f);
const orig = Module._resolveFilename;
Module._resolveFilename = function (r, ...rest) {
  if (r.startsWith("@/")) for (const e of [".ts", "/index.ts"]) { try { return orig.call(this, join(root, "src", r.slice(2) + e), ...rest); } catch {} }
  return orig.call(this, r, ...rest);
};
const L = require(join(root, "src/lib/tracker/umhaengen.ts"));

let id = 0;
const Z = (p, t, s, k, v) => ({ id: `z${++id}`, player_id: p, entry_date: t, session_no: s, parameter_key: k, value: v });
const T = "2026-12-01";
const kurz = (v) => (v.ok ? v.gruppen.map((g) => `${g.spieler}|${g.von}>${g.art}:${g.nach}`) : v);
const zeig = (name, v) => console.log(name, JSON.stringify(kurz(v)));

// P1: A hatte eigene Einheit 1 (anderer Name, nicht in der Quelle), der falsch
// zugeordnete Name landete bei A als Einheit 2. Nach der Korrektur wurde die
// Datei erneut eingespielt: B hat dieselbe Messung als Einheit 1.
zeig("P1 gleiche Messung, Quelle Einheit 2, Ziel Einheit 1:", L.verteileUmhaengen({
  quelle: [Z("A", T, 2, "dist", 3000), Z("A", T, 2, "hsr", 300)],
  ziel: [Z("B", T, 1, "dist", 3000), Z("B", T, 1, "hsr", 300)],
}));
// P2: B hat vormittags eigene Einheit 1 (anderer Name), die erneut
// eingespielte Nachmittagsdatei liegt bei B als 2; bei A liegt sie als 1.
zeig("P2 Ziel 1 = Vormittag, Ziel 2 = Nachmittag, Quelle 1 = Nachmittag:", L.verteileUmhaengen({
  quelle: [Z("A", T, 1, "dist", 3000), Z("A", T, 1, "hsr", 300)],
  ziel: [Z("B", T, 1, "dist", 6000), Z("B", T, 1, "hsr", 700), Z("B", T, 2, "dist", 3000), Z("B", T, 2, "hsr", 300)],
}));
// P3: Teilgleich – dieselbe Messung, bei der Quelle eine Kennzahl mehr.
zeig("P3 Quelle hat eine Kennzahl mehr:", L.verteileUmhaengen({
  quelle: [Z("A", T, 1, "dist", 3000), Z("A", T, 1, "hsr", 300), Z("A", T, 1, "vmax", 31)],
  ziel: [Z("B", T, 1, "dist", 3000), Z("B", T, 1, "hsr", 300)],
}));
// P4: Teilmenge – Quelle hat nur eine ganzzahlige Kennzahl, gleich wie beim Ziel.
zeig("P4 Quelle nur eine Kennzahl, gleich:", L.verteileUmhaengen({
  quelle: [Z("A", T, 1, "sprint", 0)],
  ziel: [Z("B", T, 1, "dist", 6000), Z("B", T, 1, "sprint", 0)],
}));
