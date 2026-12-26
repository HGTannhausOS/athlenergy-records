// Frontend 2, ath-pz7.13: Anmeldeseite nach falschem Benutzernamen, hell und dunkel.
// node login-fehler.mjs <worktree> <basis> <zielordner>
import { createRequire } from "node:module";
import { mkdirSync } from "node:fs";
const [wt, basis, ziel] = process.argv.slice(2);
if (!/^http:\/\/localhost:\d+$/.test(basis)) throw new Error("nur lokal");
const { chromium } = createRequire(`${wt}/package.json`)("playwright");
mkdirSync(ziel, { recursive: true });
const b = await chromium.launch();
for (const theme of ["dark", "light"]) {
  const ctx = await b.newContext({ viewport: { width: 393, height: 852 } });
  await ctx.addInitScript((t) => localStorage.setItem("athlenergy-theme", t), theme);
  const p = await ctx.newPage();
  await p.goto(`${basis}/login`, { waitUntil: "networkidle" });
  await p.locator('input[autocomplete="username"]').fill("kein-solcher-name");
  await p.locator('input[autocomplete="current-password"]').fill("falsches-passwort-1");
  await p.getByRole("button", { name: /anmelden/i }).first().click();
  await p.waitForTimeout(2500);
  const t = await p.locator("p.text-red-300").allInnerTexts();
  const farben = await p.locator("p.text-red-300").first().evaluate((e) => {
    const c = getComputedStyle(e);
    return { schrift: c.color, grund: c.backgroundColor, rand: c.borderTopColor };
  }).catch(() => null);
  console.log(theme, JSON.stringify(t), JSON.stringify(farben));
  await p.screenshot({ path: `${ziel}/login-${theme}.png` });
  await ctx.close();
}
await b.close();
