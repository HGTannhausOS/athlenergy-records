// Scratch: rendert CycleDetailCard serverseitig (react-dom/server) in allen Zustaenden.
// Erfundene Werte, keine Datenbank, keine Seite in src/app.
const Module = require("module");
const fs = require("fs");
const path = require("path");
const ROOT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-9t7-akte-nicht-freigegeben";
const ts = require(path.join(ROOT, "node_modules/typescript"));

const orig = Module._resolveFilename;
Module._resolveFilename = function (req, ...rest) {
  if (req.startsWith("@/")) {
    const base = path.join(ROOT, "src", req.slice(2));
    for (const e of ["", ".ts", ".tsx", "/index.ts", "/index.tsx"]) {
      if (fs.existsSync(base + e) && fs.statSync(base + e).isFile()) return base + e;
    }
  }
  return orig.call(this, req, ...rest);
};
for (const ext of [".ts", ".tsx"]) {
  require.extensions[ext] = (m, file) => {
    const out = ts.transpileModule(fs.readFileSync(file, "utf8"), {
      compilerOptions: { module: "commonjs", jsx: "react-jsx", target: "es2020", esModuleInterop: true },
    });
    m._compile(out.outputText, file);
  };
}

const React = require(path.join(ROOT, "node_modules/react"));
const { renderToStaticMarkup } = require(path.join(ROOT, "node_modules/react-dom/server"));
const Card = require(path.join(ROOT, "src/components/cycle/CycleDetailCard.tsx")).default;

const tag = (h) => h.replace(/<[^>]+>/g, "|").replace(/\|+/g, "|").replace(/^\||\|$/g, "");
const tag2 = (h) => tag(h).replace(/&quot;/g, '"');

const tag_ein = { date: "2026-12-01", menstruation: false, bleeding: null, ml: null, symptoms: [], note: null };
const tage = {
  nicht: { status: "not_granted" },
  leer: { status: "granted", days: [] },
  mit: { status: "granted", days: [tag_ein] },
  fehler: { status: "unreadable" },
};
const verh = {
  ja: { status: "visible", use: true, type: "pill" },
  janotype: { status: "visible", use: true, type: null },
  nein: { status: "visible", use: false, type: null },
  leer: { status: "visible", use: null, type: null },
  keine: { status: "not_visible" },
  fehler: { status: "unreadable" },
};

for (const [tn, t] of Object.entries(tage)) {
  for (const [vn, v] of Object.entries(verh)) {
    const h = renderToStaticMarkup(React.createElement(Card, { detail: { days: t, contraceptive: v } }));
    console.log(`${tn.padEnd(6)} x ${vn.padEnd(9)} -> ${tag2(h)}`);
  }
}
