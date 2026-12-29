// Die Seite ohne Freigaben (Konto `athlet`) sieht mit dem immer gesetzten py-8 aus wie ohne: Lage und Groesse der Karte
// und des <main> bei drei Fenstern, mit der Klasse und mit der Klasse per Skript entfernt (= Stand vor Pass 3).
// Aufruf: scripts/stack-env.sh node leer-gleich.mjs
import { createRequire } from "node:module";
import { pathToFileURL } from "node:url";
const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-e3y-freigaben-zuruecknehmen";
const require = createRequire(WT + "/package.json");
const { chromium } = require("playwright");
const { anmelden, konten } = await import(pathToFileURL(WT + "/scripts/ui/sitzung.mjs").href);
const { GERAETE } = await import(pathToFileURL(WT + "/scripts/ui/pruefungen.mjs").href);
const basis = "http://localhost:3111";
const b = await chromium.launch();
try {
  const { zustand } = await anmelden(b, konten(), basis, "athlet");
  const fenster = [["iphone-se 375x667", GERAETE["iphone-se"]], ["iphone-15", GERAETE["iphone-15"]], ["quer 667x375", { ...GERAETE["iphone-se"], viewport: { width: 667, height: 375 } }]];
  for (const [name, g] of fenster) {
    const ctx = await b.newContext({ ...g, storageState: zustand, colorScheme: "dark" });
    const p = await ctx.newPage();
    await p.goto(basis + "/expired", { waitUntil: "networkidle" });
    const misst = () => p.evaluate(() => {
      const r = (e) => { const x = e.getBoundingClientRect(); return [x.x, x.y + scrollY, x.width, x.height].map((n) => Math.round(n * 10) / 10).join(","); };
      return { main: r(document.querySelector("main")), karte: r(document.querySelector("main > div")), dokumentHoehe: document.documentElement.scrollHeight };
    });
    const mit = await misst();
    await p.evaluate(() => document.querySelector("main").classList.remove("py-8"));
    const ohne = await misst();
    console.log(name, "| mit py-8:", JSON.stringify(mit), "| ohne:", JSON.stringify(ohne), "|", JSON.stringify(mit) === JSON.stringify(ohne) ? "GLEICH" : "VERSCHIEDEN");
    await ctx.close();
  }
} finally { await b.close(); }
