// Eigener Blick (frontend 1): Vorschau-Seite mit erfundenen Werten, iPad quer.
import { createRequire } from "node:module";
const require = createRequire("/Users/lukaslue/orca/workspaces/athlenergy/ath-9t7-akte-nicht-freigegeben/package.json");
const { chromium } = require("playwright");
const out = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-9t7-akte-nicht-freigegeben/frontend";
const b = await chromium.launch();
const p = await b.newPage({ viewport: { width: 1180, height: 820 } });
await p.goto("http://localhost:3113/einwilligung/zz-vorschau", { waitUntil: "networkidle", timeout: 120000 });
const texte = await p.$$eval("[data-fall]", (els) =>
  els.map((e) => e.innerText.replace(/\n+/g, " | ")),
);
console.log(texte.join("\n"));
await p.screenshot({ path: `${out}/vorschau.png`, fullPage: true });
await b.close();
