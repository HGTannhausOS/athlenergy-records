// Lead, ath-pz7.13: Dialog bei laufender Erstellung (Server-Aktion 2,5 s verzoegert) und Marken im hellen Modus.
import { createRequire } from "node:module"; import { pathToFileURL } from "node:url";
const [wt, basis, ziel] = process.argv.slice(2); process.chdir(wt);
const { konten, anmelden, nurLokal } = await import(pathToFileURL(`${wt}/scripts/ui/sitzung.mjs`));
const { chromium } = createRequire(`${wt}/package.json`)("playwright"); nurLokal(basis);
const b = await chromium.launch(); const { zustand } = await anmelden(b, konten(), basis, "athletic_trainer");
const ctx = await b.newContext({ storageState: zustand, viewport: { width: 1180, height: 820 }, acceptDownloads: true });
const p = await ctx.newPage();
await p.goto(`${basis}/admin/progress?player=b04038fd-4404-4ab9-a779-538e3a71a952`, { waitUntil: "networkidle" });
await p.route("**/*", async (r) => { if (r.request().method() === "POST") await new Promise((x) => setTimeout(x, 2500)); await r.continue(); });
await p.getByRole("button", { name: "PDF-Bericht" }).click();
const dl = p.waitForEvent("download", { timeout: 15000 });
await p.getByRole("button", { name: "PDF erstellen" }).click(); await p.waitForTimeout(400);
const ab = p.getByRole("button", { name: "Abbrechen" });
console.log("laeuft:", await p.getByRole("button", { name: "Erstelle PDF…" }).count(), "Abbrechen gesperrt:", await ab.isDisabled());
await p.mouse.click(20, 400); await p.waitForTimeout(200);
console.log("nach Klick auf Hintergrund offen:", (await p.getByRole("dialog").count()) === 1);
console.log("Datei:", (await dl).suggestedFilename()); await p.waitForTimeout(300);
console.log("danach zu:", (await p.getByRole("dialog").count()) === 0);
await p.getByRole("button", { name: "PDF-Bericht" }).click(); await ab.click();
console.log("Abbrechen schliesst wieder:", (await p.getByRole("dialog").count()) === 0);
for (const [n, u] of [["monitoring", "/admin/monitoring"], ["hub", "/hub"]]) {
  await p.goto(basis + u, { waitUntil: "networkidle" });
  const r = await p.evaluate(() => [...document.querySelectorAll('[class*="bg-red-950"]')].slice(0, 3).map((e) => [e.textContent.trim().slice(0, 30), getComputedStyle(e).color, getComputedStyle(e).backgroundColor]));
  console.log(n, new URL(p.url()).pathname, "rote Marken:", JSON.stringify(r)); await p.screenshot({ path: `${ziel}/${n}-hell.png` });
}
await b.close();
