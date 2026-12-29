// Layout mit dem laengsten Namen: setzt den Namen im DOM (nur Anzeige, nichts wird gespeichert).
import { createRequire } from "node:module";
import { pathToFileURL } from "node:url";
const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-e3y-freigaben-zuruecknehmen";
const SCR = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-e3y-freigaben-zuruecknehmen/frontend";
const require = createRequire(WT + "/package.json");
const { chromium } = require("playwright");
const { anmelden, konten } = await import(pathToFileURL(WT + "/scripts/ui/sitzung.mjs").href);
const { GERAETE } = await import(pathToFileURL(WT + "/scripts/ui/pruefungen.mjs").href);
const basis = "http://localhost:3111";
const b = await chromium.launch();
try {
  const { zustand } = await anmelden(b, konten(), basis, "athletin");
  for (const [bez, ger] of [["se375", GERAETE["iphone-se"]], ["klein320", { ...GERAETE["iphone-se"], viewport: { width: 320, height: 568 } }]]) {
    const ctx = await b.newContext({ ...ger, storageState: zustand, colorScheme: "dark" });
    const p = await ctx.newPage();
    await p.goto(basis + "/expired", { waitUntil: "networkidle" });
    for (const name of ["Maximilian Oberhuber-Stein", "Maximilian-Alexander-Oberhuber-Stein-Wiedemann"]) {
      await p.locator("#freigaben-titel ~ div p.font-medium").first().evaluate((el, n) => { el.textContent = n; }, name);
      const m = await p.evaluate(() => {
        const main = document.querySelector("main");
        const karte = main.querySelector(".card");
        const kn = [...karte.querySelectorAll("button")].map((e) => { const r = e.getBoundingClientRect(); return { h: Math.round(r.height), b: Math.round(r.width), r: Math.round(r.right) }; });
        const nm = document.querySelector("#freigaben-titel ~ div p.font-medium").getBoundingClientRect();
        return { docBreite: document.documentElement.scrollWidth, fenster: window.innerWidth, karteRechts: Math.round(karte.getBoundingClientRect().right), nameRechts: Math.round(nm.right), nameHoehe: Math.round(nm.height), kleinsteTippHoehe: Math.min(...kn.filter((x) => x.b > 0).map((x) => x.h)) };
      });
      console.log(bez, name.length + " Zeichen", JSON.stringify(m));
      if (name.length > 30) await p.screenshot({ path: `${SCR}/langname-${bez}.png`, fullPage: true });
    }
    await ctx.close();
  }
} finally { await b.close(); }
