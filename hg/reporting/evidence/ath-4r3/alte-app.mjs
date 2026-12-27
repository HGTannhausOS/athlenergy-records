// Lead, ath-4r3: alte App (13555e0) gegen den Zwischenstand nach Schritt 2. Oeffnet Seiten je Rolle, aendert nichts.
import { createRequire } from "node:module"; import { pathToFileURL } from "node:url"; import { execSync } from "node:child_process";
const [wt, alt, basis, ziel] = process.argv.slice(2); process.chdir(wt);
const { konten, anmelden, nurLokal, NICHT_OEFFNEN, entdecken } = await import(pathToFileURL(`${wt}/scripts/ui/sitzung.mjs`));
const { chromium } = createRequire(`${wt}/package.json`)("playwright"); nurLokal(basis);
const routen = execSync(`find ${alt}/src/app -name page.tsx`).toString().trim().split("\n").map((p) => p.replace(`${alt}/src/app`, "").replace("/page.tsx", "")).filter((r) => r && !r.includes("[") && !NICHT_OEFFNEN.test(r) && !/^\/(login|consent|expired|nickname|change-password)/.test(r));
const bereich = { athlet: /^\/training/, athletin: /^\/training/, trainer: /^\/(trainer|hub|admin)/, physio: /^\/(physio|hub)/, athletic_trainer: /^\/(admin|hub)/, admin: /^\/(admin|hub)/ };
const b = await chromium.launch(); const k = konten();
const eine = async (rolle) => {
  const { zustand, start } = await anmelden(b, k, basis, rolle);
  let links = []; try { const e = await entdecken(b, basis, zustand, start, 25); links = (Array.isArray(e) ? e : e.seiten ?? []).map((x) => typeof x === "string" ? x : x.pfad ?? x.url ?? ""); } catch (x) { console.log(rolle, "entdecken:", x.message.slice(0, 80)); }
  const liste = [...new Set([...routen.filter((r) => bereich[rolle].test(r)), ...links])].filter(Boolean);
  const ctx = await b.newContext({ storageState: zustand, viewport: rolle.startsWith("athlet") && rolle !== "athletic_trainer" ? { width: 393, height: 852 } : { width: 1180, height: 820 } });
  let ok = 0; const fehler = []; let i = 0;
  const lauf = async () => { const p = await ctx.newPage(); let log = []; p.on("pageerror", (e) => log.push("pageerror " + e.message.slice(0, 120))); p.on("console", (m) => { if (m.type() === "error") log.push("console " + m.text().slice(0, 140)); });
    while (i < liste.length) { const r = liste[i++]; log = []; let st = 0; try { st = (await p.goto(basis + r, { waitUntil: "load", timeout: 25000 })).status(); await p.waitForTimeout(250); } catch (e) { log.push(e.message.slice(0, 80)); }
      const t = await p.locator("body").innerText().catch(() => ""); if (/application error|schiefgelaufen|server-side exception|konnte nicht geladen|does not exist|column .* /i.test(t)) log.push("Text: " + t.match(/.{0,60}(application error|schiefgelaufen|exception|konnte nicht geladen|does not exist|column ).{0,60}/i)?.[0]);
      if (st >= 400 || log.length) fehler.push([r, st, new URL(p.url()).pathname, ...new Set(log)]); else ok++; } };
  await Promise.all([lauf(), lauf()]); console.log(`${rolle}: ${liste.length} Seiten, ${ok} ohne Fehler`); for (const f of fehler) console.log("  ", JSON.stringify(f)); await ctx.close();
};
const rollen = ["athlet", "athletin", "trainer", "physio", "athletic_trainer", "admin"];
for (let j = 0; j < rollen.length; j += 3) await Promise.all(rollen.slice(j, j + 3).map((r) => eine(r).catch((e) => console.log(r, "FEHLER", e.message.slice(0, 200)))));
await b.close();
