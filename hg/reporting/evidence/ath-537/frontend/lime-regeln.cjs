// Alle Klassen mit `lime` ohne Zahl (mit Varianten und Deckkraft) aus git ls-files src,
// durch Tailwind der Arbeitskopie (cwd) gejagt; gibt die CSS-Regeln sortiert aus.
// Zweck: Beweis, dass jedes heute sichtbare Gruen vor und nach der Aenderung dieselbe Regel hat.
const { execSync } = require("child_process"); const fs = require("fs");
const root = process.cwd(); const req = require("module").createRequire(root + "/package.json");
const postcss = req("postcss"), tw = req("tailwindcss"), ts = req("typescript");
const files = execSync("git ls-files src").toString().trim().split("\n").filter((f) => /\.(tsx?|css)$/.test(f));
const re = /(?<![\w-])((?:[a-z-]+:)*(?:bg|text|border(?:-[trblxy])?|ring|from|via|to|fill|stroke|divide|outline|decoration|shadow|accent|caret|placeholder)-lime(?:\/(?:\d+|\[[\d.]+\]))?)(?![\w-])/g;
const use = new Set();
for (const f of files) for (const m of fs.readFileSync(f, "utf8").matchAll(re)) use.add(m[1]);
const cfgSrc = ts.transpileModule(fs.readFileSync("tailwind.config.ts", "utf8"), { compilerOptions: { module: "commonjs", esModuleInterop: true } }).outputText;
const m = { exports: {} }; new Function("module", "exports", "require", cfgSrc)(m, m.exports, req);
const cfg = { ...(m.exports.default || m.exports), content: [{ raw: [...use].join(" ") }] };
postcss([tw(cfg)]).process("@tailwind utilities;", { from: undefined }).then((r) => {
  console.log("/* Klassen: " + use.size + " */");
  console.log([...use].sort().join("\n"));
  console.log("/* CSS */");
  console.log(r.css);
});
