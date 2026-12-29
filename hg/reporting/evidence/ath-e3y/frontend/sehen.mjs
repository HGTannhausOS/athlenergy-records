// Meldet eine Rolle ueber scripts/ui/sitzung.mjs an (liest das Passwort selbst, gibt nichts aus),
// oeffnet /expired auf einem Geraet, macht ein Bild und schreibt das Markup der Seite.
// Aufruf: node sehen.mjs <rolle> <geraet> <name> [--thema dunkel|hell]
// Schreibt <name>.png und <name>.html (nur <main>) in den Scratch. Aendert nichts auf der Seite.
import { createRequire } from "node:module";
import { pathToFileURL } from "node:url";
import { writeFileSync } from "node:fs";
const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-e3y-freigaben-zuruecknehmen";
const SCR = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-e3y-freigaben-zuruecknehmen/frontend";
const require = createRequire(WT + "/package.json");
const { chromium } = require("playwright");
const { anmelden, konten } = await import(pathToFileURL(WT + "/scripts/ui/sitzung.mjs").href);
const { GERAETE } = await import(pathToFileURL(WT + "/scripts/ui/pruefungen.mjs").href);

const [rolle, geraet, name] = process.argv.slice(2);
const basis = "http://localhost:3111";
const b = await chromium.launch();
try {
  const { start, zustand } = await anmelden(b, konten(), basis, rolle);
  console.log("Start nach Anmeldung:", start);
  const ctx = await b.newContext({ ...GERAETE[geraet], storageState: zustand, colorScheme: "dark" });
  const p = await ctx.newPage();
  await p.goto(basis + "/expired", { waitUntil: "networkidle" });
  console.log("URL:", new URL(p.url()).pathname);
  await p.screenshot({ path: `${SCR}/${name}.png`, fullPage: true });
  writeFileSync(`${SCR}/${name}.html`, await p.locator("main").evaluate((m) => m.outerHTML));
  console.log("Text:", (await p.locator("main").innerText()).replace(/\s+/g, " ").slice(0, 400));
  await ctx.close();
} finally {
  await b.close();
}
