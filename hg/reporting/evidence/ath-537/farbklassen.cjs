// Farbklassen in src, fuer die Tailwind keine Regel erzeugt. Plan ath-537.
const { execSync } = require("child_process"); const fs = require("fs"); const path = require("path");
const root = process.cwd(); const req = require("module").createRequire(root + "/package.json");
const postcss = req("postcss"), tw = req("tailwindcss"), ts = req("typescript");
const files = execSync("git ls-files src").toString().trim().split("\n").filter((f) => /\.(tsx?|css)$/.test(f));
const re = /(?<![\w-])(?:[a-z-]+:)*((?:bg|text|border(?:-[trblxy])?|ring|from|via|to|fill|stroke|divide|outline|decoration|shadow|accent|caret|placeholder)-(lime|green|red|amber|sky|emerald|cyan|gray|yellow|orange|blue|violet|purple|pink|rose|teal|indigo|fuchsia|slate|zinc|accent|ink|bg)(?:-[\w]+)*(?:\/\d+)?)(?![\w-])/g;
const use = new Map();
for (const f of files) fs.readFileSync(f, "utf8").split("\n").forEach((l, i) => { for (const m of l.matchAll(re)) { if (!use.has(m[1])) use.set(m[1], []); use.get(m[1]).push(`${f}:${i + 1}`); } });
const cfgSrc = ts.transpileModule(fs.readFileSync("tailwind.config.ts", "utf8"), { compilerOptions: { module: "commonjs", esModuleInterop: true } }).outputText;
const m = { exports: {} }; new Function("module", "exports", "require", cfgSrc)(m, m.exports, req);
const cfg = { ...(m.exports.default || m.exports), content: [{ raw: [...use.keys()].join(" ") }] };
postcss([tw(cfg)]).process("@tailwind utilities;", { from: undefined }).then((r) => {
  const css = r.css.replace(/\\/g, "");
  for (const [k, v] of [...use].sort()) if (!css.includes("." + k)) console.log(k, v.length, v.slice(0, 5).join(" "));
  console.log("geprueft", use.size, "Klassen");
});
const L = (c) => { const [r, g, b] = c.map((x) => ((x /= 255) <= 0.04045 ? x / 12.92 : ((x + 0.055) / 1.055) ** 2.4)); return 0.2126 * r + 0.7152 * g + 0.0722 * b; };
const K = (a, b) => { const [x, y] = [L(a), L(b)].sort((p, q) => q - p); return ((x + 0.05) / (y + 0.05)).toFixed(2); };
console.log("dunkel 300/950", K([190,242,100],[26,46,5]), "| hell 77 124 15 auf lime-100", K([77,124,15],[236,252,203]), "| hell lime-800 63 98 18 auf lime-100", K([63,98,18],[236,252,203]), "| 77 124 15 auf Weiss/Seite", K([77,124,15],[255,255,255]), K([77,124,15],[244,246,249]));
