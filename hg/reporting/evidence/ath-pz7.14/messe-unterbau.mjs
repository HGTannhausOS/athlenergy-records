// Messung ath-pz7.13: Profilabfragen je Seitenaufbau und Serverzeit, lokal.
// node messe-unterbau.mjs <worktree mit .lokal/konten.json> <basis-url>
// Zaehlt im Gateway-Protokoll nur Pfade; gibt keine Protokollzeile aus.
import { execFileSync } from "node:child_process";
import { createRequire } from "node:module";
import { pathToFileURL } from "node:url";
const [wt, basis] = process.argv.slice(2);
const { chromium } = createRequire(`${wt}/package.json`)("playwright");
const { anmelden, konten, nurLokal } = await import(pathToFileURL(`${wt}/scripts/ui/sitzung.mjs`));
nurLokal(basis);
const warte = (ms) => new Promise((r) => setTimeout(r, ms));

async function zaehle(fn) {
  await warte(1100);
  const seit = new Date().toISOString();
  await fn();
  await warte(700);
  const zeilen = execFileSync("sh", ["-c", `docker logs --since ${seit} supabase_kong_athlenergy 2>/dev/null`], { encoding: "utf8", maxBuffer: 5e7 })
    .split("\n").map((z) => z.match(/"[A-Z]+ (\/rest\/v1\/\S+)/)?.[1]).filter(Boolean).map((p) => decodeURIComponent(p));
  return {
    alle: zeilen.length,
    profil: zeilen.filter((p) => p.startsWith("/rest/v1/profiles") && p.includes("teams(name")).length,
    vereine: zeilen.filter((p) => p.startsWith("/rest/v1/staff_clubs")).length,
  };
}
const median = (a) => [...a].sort((x, y) => x - y)[Math.floor(a.length / 2)];

const browser = await chromium.launch();
try {
  const { start, zustand } = await anmelden(browser, konten(), basis, "athletic_trainer");
  const ctx = await browser.newContext({ storageState: zustand, viewport: { width: 1180, height: 820 } });
  const page = await ctx.newPage();
  // Vorabladen abschalten: sonst zaehlen fremde Seiten mit.
  await page.route("**/*", (r) => (r.request().headers()["next-router-prefetch"] ? r.abort() : r.continue()));
  await page.goto(`${basis}${start}`, { waitUntil: "networkidle" });
  const team = await page.$$eval("a[href*='/hub/mannschaft/']", (as) => as[0]?.getAttribute("href").split("/")[3]);
  if (!team) throw new Error(`keine Mannschaft auf ${start}`);
  const pfade = ["/hub", `/hub/mannschaft/${team}`, `/admin/monitoring/uebersicht?team=${team}`, `/admin/planung?team=${team}`, `/admin/progress?team=${team}`];
  for (const p of pfade) {
    const zeig = p.replace(team, "<team>");
    await ctx.request.get(`${basis}${p}`); // aufwaermen
    const z = await zaehle(() => ctx.request.get(`${basis}${p}`));
    const zeiten = [];
    for (let i = 0; i < 15; i++) {
      const t = performance.now();
      const antwort = await ctx.request.get(`${basis}${p}`);
      if (!antwort.ok()) throw new Error(`${zeig}: ${antwort.status()}`);
      zeiten.push(performance.now() - t);
    }
    console.log(`voll ${zeig} | Abfragen ${z.alle} | Profil ${z.profil} | Vereine ${z.vereine} | Median ${Math.round(median(zeiten))} ms`);
  }
  // Weiche Wechsel ueber echte Links
  const klick = async (von, ziel, name) => {
    await page.goto(`${basis}${von}`, { waitUntil: "networkidle" });
    const link = page.locator(`a[href^="${ziel}"]`).first();
    if (!(await link.count())) return console.log(`${name} | kein Link ${ziel}`);
    const z = await zaehle(async () => {
      await link.dispatchEvent("click");
      await page.waitForURL((u) => u.pathname.startsWith(ziel), { timeout: 20000 });
      await page.waitForLoadState("networkidle");
    });
    console.log(`${name} | Abfragen ${z.alle} | Profil ${z.profil} | Vereine ${z.vereine}`);
  };
  await klick(`/admin/planung?team=${team}`, "/admin/exercises", "Wechsel in /admin");
  await klick(`/hub/mannschaft/${team}`, "/admin/planung", "Wechsel /hub -> /admin");
} finally {
  await browser.close();
}
