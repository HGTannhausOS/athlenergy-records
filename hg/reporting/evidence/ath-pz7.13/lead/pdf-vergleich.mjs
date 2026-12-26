// Lead, ath-pz7.13: loest beide PDF-Exporte aus, speichert die Dateien und
// zaehlt JavaScript beim Oeffnen und beim Klick. Mit "fehler" sperrt es alle
// Skripte, die erst nach dem Oeffnen kommen.
// node pdf-vergleich.mjs <worktree> <basis> <zielordner> [fehler]
import { createRequire } from "node:module"; import { mkdirSync } from "node:fs"; import { pathToFileURL } from "node:url";
const [wt, basis, ziel, modus] = process.argv.slice(2);
process.chdir(wt);
const { konten, anmelden, nurLokal } = await import(pathToFileURL(`${wt}/scripts/ui/sitzung.mjs`));
const { chromium } = createRequire(`${wt}/package.json`)("playwright");
nurLokal(basis); mkdirSync(ziel, { recursive: true });
const b = await chromium.launch(); const k = konten();
const { zustand } = await anmelden(b, k, basis, "athletic_trainer");
const ctx = await b.newContext({ storageState: zustand, viewport: { width: 1180, height: 820 }, acceptDownloads: true });
const p = await ctx.newPage(); let phase = "oeffnen", sperre = modus === "fehler"; const js = {}; const fehler = [];
p.on("pageerror", (e) => fehler.push(e.message.slice(0, 160)));
p.on("response", async (r) => { if (/\.js(\?|$)/.test(r.url())) { const ph = phase; const n = (await r.body().catch(() => Buffer.alloc(0))).length; (js[ph] ??= [0, 0])[0]++; js[ph][1] += n; } });
await p.route(/\.js(\?|$)/, (r) => (sperre && phase !== "oeffnen" ? r.abort() : r.continue()));
await p.goto(`${basis}/admin/progress?player=b04038fd-4404-4ab9-a779-538e3a71a952`, { waitUntil: "networkidle" });
const export1 = p.getByRole("button", { name: "PDF-Export" }), bericht = p.getByRole("button", { name: "PDF-Bericht" });
await export1.waitFor();
async function holen(name, klick) {
  const dl = p.waitForEvent("download", { timeout: 15000 }).catch(() => null);
  await klick();
  if (sperre) { await p.waitForTimeout(3000); return `${name}: gesperrt`; }
  const d = await dl; if (!d) return `${name}: KEINE Datei`;
  await d.saveAs(`${ziel}/${name}.pdf`); return `${name}: ${d.suggestedFilename()}`;
}
const text = async () => (await p.locator('[role="alert"], .text-red-400, .text-red-300, .text-amber-300').allInnerTexts()).map((t) => t.trim()).filter(Boolean);
async function runde() {
  phase = "klick1"; console.log(await holen("fortschritt", () => export1.click()));
  if (modus) { console.log(" Meldungen:", await text(), "Knopf frei:", await p.getByRole("button", { name: "PDF-Export" }).isEnabled()); await p.screenshot({ path: `${ziel}/${sperre ? "gesperrt" : "frei"}-1.png` }); }
  phase = "klick2"; if (!(await p.getByRole("button", { name: /PDF erstellen/ }).count())) await bericht.click();
  console.log(await holen("diagnostik", () => p.getByRole("button", { name: /PDF erstellen/ }).click()));
  if (modus) { console.log(" Meldungen:", await text(), "Dialog offen:", (await p.getByRole("button", { name: /PDF erstellen/ }).count()) > 0); await p.screenshot({ path: `${ziel}/${sperre ? "gesperrt" : "frei"}-2.png` }); }
}
await runde();
if (sperre) { sperre = false; console.log("-- Sperre auf, zweiter Versuch"); await p.getByRole("button", { name: "Abbrechen" }).click(); await runde(); }
await p.waitForTimeout(300); console.log("JS [Dateien, Bytes unkomprimiert]", JSON.stringify(js)); console.log("Seitenfehler", fehler);
await b.close();
