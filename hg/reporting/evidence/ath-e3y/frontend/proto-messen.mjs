// Misst die drei Anordnungen (Prototyp) je Zustand: kritik.mjs-Zahlen plus Tippflaechen, Hoehe, Woerter.
import { createRequire } from "node:module";
import { pathToFileURL } from "node:url";
const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-e3y-freigaben-zuruecknehmen";
const require = createRequire(WT + "/package.json");
const { chromium } = require("playwright");
const { kritikImBrowser, befunde } = await import(pathToFileURL(WT + "/scripts/ui/kritik.mjs").href);
const SCR = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-e3y-freigaben-zuruecknehmen/frontend";
const datei = "file://" + WT + "/docs/prototypen/expired-freigaben-varianten.html";

const b = await chromium.launch();
const p = await b.newPage({ viewport: { width: 1300, height: 1500 } });
await p.goto(datei);
await p.waitForTimeout(400);
const zustaende = ["voll", "grenz", "vbg", "eins", "fehler", "leer"];
for (const z of zustaende) {
  await p.click(`[data-z=${z}]`);
  await p.waitForTimeout(150);
  for (const v of ["a", "b", "c"]) {
    const wurzel = `#${v} .k`;
    const m = await p.evaluate(kritikImBrowser, { wurzel, akzent: null });
    const extra = await p.evaluate((w) => {
      const root = document.querySelector(w);
      const sect = root.querySelector(".freigaben");
      const knoepfe = [...root.querySelectorAll("button.knopf")].map((e) => { const r = e.getBoundingClientRect(); return [Math.round(r.width), Math.round(r.height)]; });
      const woerter = sect ? sect.innerText.trim().split(/\s+/).filter(Boolean).length : 0;
      const ueberlaufX = root.scrollWidth > root.clientWidth + 1;
      return {
        knoepfe: knoepfe.length,
        kleinsteHoehe: knoepfe.length ? Math.min(...knoepfe.map((k) => k[1])) : null,
        kleinsteBreite: knoepfe.length ? Math.min(...knoepfe.map((k) => k[0])) : null,
        woerter,
        sectHoehe: sect ? Math.round(sect.getBoundingClientRect().height) : 0,
        kartenHoehe: Math.round(root.getBoundingClientRect().height),
        ueberlaufX,
      };
    }, wurzel);
    console.log(JSON.stringify({ z, v, ...extra, groessen: m.groessen, kontrast: m.kontrast, abgeschnitten: m.abgeschnitten, abgT: m.abgeschnittenTexte, verdeckt: m.verdeckt, leere: m.leere, befunde: befunde(m) }));
    if (z === "voll" || z === "grenz" || z === "fehler") await p.locator(`#${v}`).screenshot({ path: `${SCR}/proto-${v}-${z}.png` });
  }
}
await b.close();
