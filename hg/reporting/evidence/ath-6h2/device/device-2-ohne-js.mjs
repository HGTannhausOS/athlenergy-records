// Step E (device pass 2, ath-6h2): no JavaScript, same session as the athlete.
// Signs in through the measuring helper's sign-in (scripts/ui/sitzung.mjs), opens the
// page with the sign-out form without JavaScript, waits for the swap to OUTAGE
// (flag file), submits the real form natively, waits for the swap back to NORMAL
// (second flag), opens / in the same context. Prints URLs, whether the hint is there,
// seconds and cookie NAMES only, never values.
import { createRequire } from "node:module";
import { existsSync, writeFileSync } from "node:fs";
import { setTimeout as warte } from "node:timers/promises";

const worktree = "/Users/lukaslue/orca/workspaces/athlenergy/ath-6h2-r1";
const require = createRequire(worktree + "/package.json");
const { chromium } = require("playwright");
const { konten, anmelden } = await import(worktree + "/scripts/ui/sitzung.mjs");

const basis = "http://localhost:3112";
const scratch = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-6h2-r1/device";
const flagOutage = scratch + "/device-2-ohne-js-outage.flag";
const flagNormal = scratch + "/device-2-ohne-js-normal.flag";
const HINWEIS = "Auf diesem Gerät bist du abgemeldet";

const browser = await chromium.launch();
const k = konten();
const { zustand } = await anmelden(browser, k, basis, "athlet");

const ctx = await browser.newContext({
  storageState: zustand,
  javaScriptEnabled: false,
  viewport: { width: 393, height: 852 },
  isMobile: true,
});
const page = await ctx.newPage();
await page.goto(basis + "/training/profil", { waitUntil: "load", timeout: 120000 });
console.log("vor dem Tausch, URL:", new URL(page.url()).pathname);
console.log("Formular /auth/signout vorhanden:", await page.locator('form[action="/auth/signout"]').count());
writeFileSync(scratch + "/device-2-ohne-js-bereit.flag", "ja");

while (!existsSync(flagOutage)) await warte(500);
console.log("Ausfall aktiv: Formular wird nativ abgeschickt");
const abgeschickt = Date.now();
await page.evaluate(() => document.querySelector('form[action="/auth/signout"]').submit()).catch((e) => console.log("submit:", e.message.slice(0, 120)));
await warte(15000);
const nachAbmelden = await page.evaluate(() => ({ url: location.pathname + location.search, text: document.body.innerText.slice(0, 400) })).catch((e) => ({ url: "Fehler: " + e.message.slice(0, 120), text: "" }));
console.log("nach Abmelden, URL:", nachAbmelden.url, "| Hinweis da:", nachAbmelden.text.includes(HINWEIS), "| Sekunden (grob):", ((Date.now() - abgeschickt) / 1000).toFixed(1));
console.log("Cookie-Namen nach Abmelden:", (await ctx.cookies()).map((c) => c.name).join(", ") || "(keine)");

writeFileSync(scratch + "/device-2-ohne-js-ausgefuehrt.flag", "ja");
while (!existsSync(flagNormal)) await warte(500);
console.log("Dienst wieder da: / in demselben Kontext");
await page.goto(basis + "/", { waitUntil: "load", timeout: 120000 }).catch((e) => console.log("goto /:", e.message.slice(0, 120)));
const nachStart = await page.evaluate(() => ({ url: location.pathname + location.search, text: document.body.innerText.slice(0, 300) })).catch((e) => ({ url: "Fehler: " + e.message.slice(0, 120), text: "" }));
console.log("nach /, URL:", nachStart.url, "| Hinweis da:", nachStart.text.includes(HINWEIS), "| Anmeldeseite:", nachStart.url.startsWith("/login"));
console.log("Cookie-Namen nach /:", (await ctx.cookies()).map((c) => c.name).join(", ") || "(keine)");

await ctx.close();
await browser.close();
