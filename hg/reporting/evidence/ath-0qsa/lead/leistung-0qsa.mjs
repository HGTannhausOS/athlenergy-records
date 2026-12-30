// Lead-Pruefung ath-0qsa/ath-i01o: Leistungsseite von A offen, dann meldet sich B an. Nur lokal, nur Demo.
const R = "/Users/lukaslue/orca/workspaces/athlenergy/ath-0qsa-r1";
const { chromium } = await import(`${R}/node_modules/playwright/index.mjs`);
const { konten, anmelden, nurLokal } = await import(`${R}/scripts/ui/sitzung.mjs`);
const { GERAETE } = await import(`${R}/scripts/ui/pruefungen.mjs`);
const basis = "http://localhost:3133"; nurLokal(basis);
const k = konten(); const handy = GERAETE[Object.keys(GERAETE).find((g) => /iphone|handy/i.test(g))];
let rot = 0; const pruefe = (n, ok, z = "") => { if (!ok) rot++; console.log(`${ok ? "ok  " : "ROT "} ${n}${z ? " – " + z : ""}`); };
const browser = await chromium.launch(); const kurz = (t) => t.replace(/\s+/g, " ").slice(0, 260);
try {
  const zA = (await anmelden(browser, k, basis, "athletin")).zustand, zB = (await anmelden(browser, k, basis, "athlet")).zustand;
  const c = await browser.newContext({ ...handy, storageState: zA }); const p = await c.newPage();
  const text = () => p.locator("body").innerText(); const warte = () => p.waitForTimeout(3000);
  const alarm = async () => (await p.locator('[role="alert"], [role="alertdialog"], [role="dialog"]').allInnerTexts()).join(" | ");
  await p.goto(`${basis}/training/fortschritt`, { waitUntil: "networkidle" });
  const uebungen = p.locator("button", { hasText: "Lead-Probe" }); let n = await uebungen.count();
  const namen = process.env.UEBUNGEN.split("|"); const ue = (i) => p.locator("button, a", { hasText: namen[i] }).first();
  await ue(0).click(); await warte(); pruefe("A allein: Uebung zeigt den Satz", /41/.test(await text()), kurz(await alarm()));
  await p.goBack(); await p.waitForTimeout(800);
  await c.clearCookies(); await c.addCookies(zB.cookies);
  await ue(1).click(); await warte();
  await p.screenshot({ path: `${process.env.AUS}/leistung-uebung.png` });
  pruefe("Uebung nach Wechsel: Hinweis", /anderes Konto/.test(await text()), kurz(await alarm()));
  await p.goBack().catch(() => {}); await p.waitForTimeout(800);
  if (await p.getByRole("button", { name: "Belastung" }).or(p.getByRole("tab", { name: "Belastung" })).first().isVisible().catch(() => false)) await p.getByRole("button", { name: "Belastung" }).or(p.getByRole("tab", { name: "Belastung" })).first().click();
  await p.waitForTimeout(800);
  await p.locator("button, a", { hasText: "25. Dez" }).first().click(); await warte();
  await p.screenshot({ path: `${process.env.AUS}/leistung-tag.png` });
  pruefe("Tag nach Wechsel: Hinweis", /anderes Konto/.test(await text()), kurz(await alarm()));
} catch (e) { rot++; console.log("ABBRUCH " + String(e.message).split("\n").slice(0, 3).join(" ").slice(0, 300)); }
await browser.close(); console.log(rot ? `ROT ${rot}` : "GRUEN"); process.exit(rot ? 1 : 0);
