// Eigener Blick: Marken in Rot, Bernstein, Blau nebeneinander, hell und dunkel, 1180x820
import { createRequire } from "node:module";
const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-pz7.13-ladezeit-unterbau";
const require = createRequire(`${WT}/package.json`);
const { chromium } = require("playwright");
const { anmelden, konten } = await import(`${WT}/scripts/ui/sitzung.mjs`);
const OUT = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz7.13-ladezeit-unterbau/frontend";
const basis = "http://localhost:3104";
const seiten = process.argv.slice(2);

const browser = await chromium.launch();
const k = konten();
const { zustand } = await anmelden(browser, k, basis, "admin");
for (const seite of seiten) {
  for (const thema of ["light", "dark"]) {
    const ctx = await browser.newContext({ viewport: { width: 1180, height: 820 }, storageState: zustand });
    await ctx.addInitScript((t) => localStorage.setItem("athlenergy-theme", t), thema);
    const page = await ctx.newPage();
    await page.goto(`${basis}${seite}`, { waitUntil: "networkidle" });
    const zaehl = await page.evaluate(() => ({
      theme: document.documentElement.dataset.theme,
      rot: document.querySelectorAll(".bg-red-950").length,
      bernstein: document.querySelectorAll(".bg-amber-950").length,
      blau: document.querySelectorAll(".bg-sky-950").length,
    }));
    const name = `marken_${seite.replace(/\W+/g, "_")}_${thema}.png`;
    await page.screenshot({ path: `${OUT}/${name}` });
    console.log(name, JSON.stringify(zaehl));
    await ctx.close();
  }
}
await browser.close();
