// ECHTE Rucknahmen gegen den lokalen Stack (aendert dessen Zustand): Konto `athletin`, iPhone SE, Touch.
// Reihenfolge: Doppeltippen, Neuladen, Rest. Gibt je Schritt den Text der Freigaben aus, nie ein Passwort.
import { createRequire } from "node:module";
import { pathToFileURL } from "node:url";
import { readFileSync } from "node:fs";
const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-e3y-freigaben-zuruecknehmen";
const SCR = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-e3y-freigaben-zuruecknehmen/frontend";
const require = createRequire(WT + "/package.json");
const { chromium } = require("playwright");
const { anmelden, konten } = await import(pathToFileURL(WT + "/scripts/ui/sitzung.mjs").href);
const { GERAETE } = await import(pathToFileURL(WT + "/scripts/ui/pruefungen.mjs").href);
const basis = "http://localhost:3111";
const b = await chromium.launch();
const knoepfe = (p) => p.locator("main button.btn-secondary").filter({ hasNotText: "Abmelden" }).allInnerTexts();
const zeige = async (p, was) => console.log(`[${was}]`, JSON.stringify(await knoepfe(p)));
const tippe = async (p, loc) => { const r = await loc.boundingBox(); await p.touchscreen.tap(r.x + r.width / 2, r.y + r.height / 2); return r; };
try {
  const { zustand } = await anmelden(b, konten(), basis, "athletin");
  const ctx = await b.newContext({ ...GERAETE["iphone-se"], storageState: zustand, colorScheme: "dark" });
  const p = await ctx.newPage();
  const fehler = [];
  p.on("pageerror", (e) => fehler.push(String(e.message).slice(0, 160)));
  p.on("console", (m) => { if (m.type() === "error") fehler.push(m.text().slice(0, 160)); });
  await p.goto(basis + "/expired", { waitUntil: "networkidle" });
  await zeige(p, "1 Start");
  await p.screenshot({ path: `${SCR}/tap-1-start.png`, fullPage: true });

  // 2 Doppeltippen: erst ein echtes Doppeltippen (zweites Tippen 60 ms spaeter), dann ein Tippen
  // an dieselbe Stelle, sobald der erste Eintrag verschwunden ist (Zeit < Nachlauf von 700 ms).
  const erster = p.locator("main button.btn-secondary").filter({ hasText: "Detaildaten" }).first();
  const anzahl0 = (await knoepfe(p)).length;
  const t0 = Date.now();
  const r = await tippe(p, erster);
  await p.waitForTimeout(60);
  await p.touchscreen.tap(r.x + r.width / 2, r.y + r.height / 2);
  await p.waitForFunction((n) => [...document.querySelectorAll("main button")].filter((x) => x.textContent.trim() !== "Abmelden").length < n, anzahl0, { timeout: 15000 });
  const bisWeg = Date.now() - t0;
  await p.touchscreen.tap(r.x + r.width / 2, r.y + r.height / 2); // landet auf dem nachgerueckten Eintrag
  console.log("2 Eintrag weg nach", bisWeg, "ms; zweites Tippen kam", Date.now() - t0, "ms nach dem ersten");
  await p.waitForTimeout(1500);
  await zeige(p, "2 nach Doppeltippen");
  await p.screenshot({ path: `${SCR}/tap-2-nach-doppeltippen.png`, fullPage: true });

  // 3 Neuladen: derselbe Stand
  await p.reload({ waitUntil: "networkidle" });
  await zeige(p, "3 nach Neuladen");

  // 4 Rest, mit Pause nach jedem Schritt (Nachlauf), je ein Tippen
  for (const was of ["Kontrazeptiva", "Insights", "Zurücknehmen"]) {
    await p.waitForTimeout(900);
    const k = p.locator("main button.btn-secondary").filter({ hasText: was }).first();
    const vor = (await knoepfe(p)).length;
    await tippe(p, k);
    await p.waitForFunction((n) => [...document.querySelectorAll("main button")].filter((x) => x.textContent.trim() !== "Abmelden").length < n, vor, { timeout: 15000 });
    await p.waitForTimeout(300);
    await zeige(p, "4 nach " + was);
    await p.screenshot({ path: `${SCR}/tap-4-nach-${was.replace(/[^A-Za-z]/g, "")}.png`, fullPage: true });
  }
  await p.waitForTimeout(1200);
  const main = await p.locator("main").evaluate((m) => m.outerHTML);
  const vorher = readFileSync(`${SCR}/expired-vorher-athlet.html`, "utf8");
  console.log("5 Seite wie heute (Markup gleich dem Stand vor dem Umbau, Konto ohne Freigaben):", main === vorher, main.length, vorher.length);
  await p.reload({ waitUntil: "networkidle" });
  console.log("5b nach Neuladen:", (await p.locator("main").innerText()).replace(/\s+/g, " "));
  console.log("Fehler in der Konsole:", JSON.stringify(fehler));
  await ctx.close();
} finally { await b.close(); }
