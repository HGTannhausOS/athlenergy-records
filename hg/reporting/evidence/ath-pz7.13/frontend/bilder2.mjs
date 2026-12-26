// Eigener Blick, Zustand nur im DOM der Seite (kein Quelltext): echte Klassen der App,
// Marken und Meldungen in Rot, Bernstein, Blau nebeneinander, hell und dunkel, 1180x820.
import { createRequire } from "node:module";
const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-pz7.13-ladezeit-unterbau";
const require = createRequire(`${WT}/package.json`);
const { chromium } = require("playwright");
const { anmelden, konten } = await import(`${WT}/scripts/ui/sitzung.mjs`);
const OUT = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz7.13-ladezeit-unterbau/frontend";
const basis = "http://localhost:3104";

const html = `
<section class="mt-6 rounded-2xl bg-bg-card p-4 shadow-card" id="probe">
  <p class="mb-3 text-sm text-gray-200">Marken (Klassen aus lib/monitoringMarkers, wellness, acwr)</p>
  <div class="flex flex-wrap items-center gap-2">
    <span class="rounded-full bg-sky-950 px-2.5 py-1 text-xs text-sky-300">Normal</span>
    <span class="rounded-full bg-amber-950 px-2.5 py-1 text-xs text-amber-300">Beobachten</span>
    <span class="rounded-full bg-red-950 px-2.5 py-1 text-xs text-red-300">Auffällig</span>
    <span class="rounded-full bg-lime-950 px-2.5 py-1 text-xs text-lime-300">Erholt (nicht Teil dieses Durchgangs)</span>
  </div>
  <p class="mb-2 mt-5 text-sm text-gray-200">Meldungen mit Deckkraft (BlockMatrix, Live, VBG)</p>
  <div class="grid gap-2 md:grid-cols-3">
    <div class="rounded-lg border border-sky-500/45 bg-sky-950/25 px-3 py-2.5 text-xs text-sky-200">Blau: Athleten arbeiten an einem anderen Plan.</div>
    <div class="rounded-lg border border-amber-500/50 bg-amber-950/25 px-3 py-2.5 text-xs text-amber-200">Bernstein: Plan passt nicht zum Block.<p class="mt-1 text-amber-200/70">Namen, Namen</p></div>
    <div class="rounded-lg border border-red-800 bg-red-950/25 px-3 py-2.5 text-xs text-red-200">Rot: Speichern fehlgeschlagen.</div>
  </div>
  <div class="mt-2 grid gap-2 md:grid-cols-3">
    <div class="rounded-xl border border-amber-500/30 bg-amber-950/10 p-3 text-sm text-gray-300">Einwilligung (amber-950/10, gray-300)</div>
    <div class="rounded-lg border border-amber-700 bg-amber-950/40 px-3 py-2 text-sm text-amber-200">Live (amber-950/40, Rand amber-700)</div>
    <div class="rounded-lg border border-amber-800 bg-amber-950 p-2.5 text-xs text-amber-200">Vorlage (amber-950 solide, Rand amber-800)</div>
  </div>
</section>`;

const browser = await chromium.launch();
const { zustand } = await anmelden(browser, konten(), basis, "admin");
for (const thema of ["light", "dark"]) {
  const ctx = await browser.newContext({ viewport: { width: 1180, height: 820 }, storageState: zustand });
  await ctx.addInitScript((t) => localStorage.setItem("athlenergy-theme", t), thema);
  const page = await ctx.newPage();
  await page.goto(`${basis}/admin`, { waitUntil: "networkidle" });
  await page.evaluate((h) => document.querySelector("main").insertAdjacentHTML("beforeend", h), html);
  const farben = await page.evaluate(() => {
    const f = (sel) => getComputedStyle(document.querySelector(sel)).backgroundColor;
    return { sky: f("#probe .bg-sky-950"), amber: f("#probe .bg-amber-950"), red: f("#probe .bg-red-950") };
  });
  await page.screenshot({ path: `${OUT}/marken-probe_${thema}.png` });
  console.log(thema, JSON.stringify(farben));
  await ctx.close();
}
await browser.close();
