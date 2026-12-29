// Befund 1 (critical, Runde 1): leere Antwort der Aktion zaehlt als Bestaetigung.
// Ablauf: `athletin` melden an (Kontext A, iPhone SE), /expired in Tab 1 offen; in Tab 2 desselben
// Kontexts "Abmelden" (Sitzung endet); in Tab 1 "zurücknehmen" tippen. Misst: Knoepfe vorher/nachher,
// Meldung, Netz der Aktion (Status, Typ), URL, und die Zeilen in cycle_access_grants / vbg_export_ok
// (Dienstzugang, nur Zaehlung, keine Werte). Nie ein Passwort ausgeben.
// Aufruf: scripts/stack-env.sh node repro-leer.mjs <marke> [vbg]
import { createRequire } from "node:module";
import { pathToFileURL } from "node:url";
const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-e3y-freigaben-zuruecknehmen";
const SCR = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-e3y-freigaben-zuruecknehmen/frontend";
const require = createRequire(WT + "/package.json");
const { chromium } = require("playwright");
const { createClient } = require("@supabase/supabase-js");
const { anmelden, konten } = await import(pathToFileURL(WT + "/scripts/ui/sitzung.mjs").href);
const { GERAETE } = await import(pathToFileURL(WT + "/scripts/ui/pruefungen.mjs").href);
const marke = process.argv[2] ?? "vorher";
const aufVbg = process.argv[3] === "vbg";
const basis = "http://localhost:3111";
const db = createClient(process.env.SUPABASE_URL, process.env.SUPABASE_SERVICE_ROLE_KEY, { auth: { persistSession: false } });
const zaehle = async () => {
  const g = await db.from("cycle_access_grants").select("*", { count: "exact", head: true });
  const v = await db.from("cycle_settings").select("*", { count: "exact", head: true }).eq("vbg_export_ok", true);
  return { grants: g.count, vbgFreigaben: v.count, fehler: g.error?.message ?? v.error?.message ?? null };
};
const b = await chromium.launch();
const knoepfe = (p) => p.locator("main button.btn-secondary").filter({ hasNotText: "Abmelden" }).allInnerTexts();
try {
  const { zustand } = await anmelden(b, konten(), basis, "athletin");
  const ctx = await b.newContext({ ...GERAETE["iphone-se"], storageState: zustand, colorScheme: "dark" });
  const tab1 = await ctx.newPage();
  const netz = [];
  tab1.on("response", (r) => {
    if (r.request().method() === "POST") netz.push({ status: r.status(), typ: r.headers()["content-type"] ?? "", url: new URL(r.url()).pathname, aktion: !!r.request().headers()["next-action"] });
  });
  const konsole = [];
  tab1.on("console", (m) => { if (m.type() === "error") konsole.push(m.text().slice(0, 140)); });
  await tab1.goto(basis + "/expired", { waitUntil: "networkidle" });
  console.log("DB vorher:", JSON.stringify(await zaehle()));
  console.log("Tab 1 Knoepfe vorher:", JSON.stringify(await knoepfe(tab1)));

  // Tab 2: Sitzung beenden (Abmelden auf /expired)
  const tab2 = await ctx.newPage();
  await tab2.goto(basis + "/expired", { waitUntil: "networkidle" });
  if (process.argv.includes("button")) {
    // Der Weg ueber den Knopf setzt den Merker im localStorage: Der Waechter (Waechter.tsx) laedt Tab 1 neu.
    await tab2.getByRole("button", { name: "Abmelden" }).click();
    await tab2.waitForURL((u) => u.pathname.startsWith("/login"), { timeout: 20000 });
  } else {
    // Sitzung endet OHNE Merker (anderes Geraet, abgelaufenes Token, Konto deaktiviert): dieselbe Route
    // wie der Knopf, aber per fetch; sie meldet serverseitig ab und loescht die Cookies.
    const s = await tab2.evaluate(async () => (await fetch("/auth/signout", { method: "POST", headers: { Accept: "application/json" } })).status);
    console.log("Tab 2 POST /auth/signout:", s);
  }
  console.log("Tab 2 nach Abmelden:", new URL(tab2.url()).pathname);
  const cookiesNachher = (await ctx.cookies()).filter((c) => c.name.startsWith("sb-")).length;
  console.log("Cookies sb-* im Kontext nach Abmelden:", cookiesNachher);

  // Tab 1: tippen
  await tab1.bringToFront();
  console.log("Tab 1 URL vor dem Tippen:", new URL(tab1.url()).pathname, "Knoepfe:", JSON.stringify(await knoepfe(tab1)));
  const vor = (await knoepfe(tab1)).length;
  const ziel = aufVbg
    ? tab1.locator("main button.btn-secondary").filter({ hasText: /^Zurücknehmen$/ }).first()
    : tab1.locator("main button.btn-secondary").filter({ hasText: "Detaildaten" }).first();
  const r = await ziel.boundingBox();
  // Alle 40 ms den Text der Meldung und die Knoepfe festhalten, damit auch ein kurzer Zustand sichtbar wird.
  const verlauf = [];
  const t0 = Date.now();
  const beobachter = setInterval(async () => {
    try {
      const s = await tab1.evaluate(() => ({
        knoepfe: [...document.querySelectorAll("main button.btn-secondary")].filter((x) => x.textContent.trim() !== "Abmelden").length,
        meldung: [...document.querySelectorAll("[role=alert]")].map((x) => x.textContent.trim()).join("|"),
        ueberschrift: document.querySelector("h1,h2")?.textContent ?? "",
      }));
      const z = JSON.stringify(s);
      if (!verlauf.length || verlauf[verlauf.length - 1].z !== z) verlauf.push({ ms: Date.now() - t0, z });
    } catch { /* Seite wechselt */ }
  }, 40);
  await tab1.touchscreen.tap(r.x + r.width / 2, r.y + r.height / 2);
  await tab1.waitForTimeout(3500);
  clearInterval(beobachter);
  console.log("Verlauf Tab 1 (ms nach dem Tippen: Zustand):");
  for (const v of verlauf) console.log("  ", v.ms, v.z);
  console.log("location.href Tab 1:", await tab1.evaluate(() => location.pathname));
  const nach = await knoepfe(tab1);
  console.log("Tab 1 Knoepfe nachher:", vor, "->", nach.length, JSON.stringify(nach));
  console.log("Tab 1 URL:", new URL(tab1.url()).pathname);
  const text = (await tab1.locator("body").innerText()).replace(/\s+/g, " ").slice(0, 400);
  console.log("Tab 1 Text:", text);
  console.log("Meldung (alert/status):", JSON.stringify(await tab1.locator("[role=alert], [role=status]").allInnerTexts()));
  console.log("POSTs von Tab 1:", JSON.stringify(netz));
  console.log("Konsole Tab 1:", JSON.stringify(konsole));
  await tab1.screenshot({ path: `${SCR}/leer-${marke}.png`, fullPage: true });
  console.log("DB nachher:", JSON.stringify(await zaehle()));
  await ctx.close();
} finally { await b.close(); }
