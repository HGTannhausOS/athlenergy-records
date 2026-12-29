// Pass 3: eine zurueckgenommene Zeile bleibt als "zurueckgenommen" stehen. ECHTE Seite, `athletin`, iPhone SE (375 px), Touch.
// Modus ablauf: vorher -> eine Ruecknahme -> Doppeltippen -> alle -> Neuladen. Modus leer: Sitzung endet in Tab 2, Antwort ohne Inhalt.
// Zaehlung und Kurzkennungen nur; nie ein Passwort ausgeben. Stellt am Ende Freigaben und VBG wieder her.
// Aufruf: scripts/stack-env.sh node ablauf3.mjs <ablauf|leer> <marke>
import { createRequire } from "node:module";
import { pathToFileURL } from "node:url";
import fs from "node:fs";
const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-e3y-freigaben-zuruecknehmen";
const SCR = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-e3y-freigaben-zuruecknehmen/frontend";
const require = createRequire(WT + "/package.json");
const { chromium } = require("playwright");
const { createClient } = require("@supabase/supabase-js");
const { anmelden, konten } = await import(pathToFileURL(WT + "/scripts/ui/sitzung.mjs").href);
const { GERAETE } = await import(pathToFileURL(WT + "/scripts/ui/pruefungen.mjs").href);
const modus = process.argv[2];
const marke = process.argv[3] ?? "lauf";
const basis = "http://localhost:3111";
const db = createClient(process.env.SUPABASE_URL, process.env.SUPABASE_SERVICE_ROLE_KEY, { auth: { persistSession: false } });

const vbgZeile = await db.from("cycle_settings").select("player_id,vbg_export_ok,vbg_export_at,updated_at").eq("vbg_export_ok", true);
if (vbgZeile.data?.length !== 1) throw new Error("Erwartet genau eine VBG-Freigabe, gefunden: " + vbgZeile.data?.length);
const spieler = vbgZeile.data[0].player_id;
const vorher = (await db.from("cycle_access_grants").select("*").eq("player_id", spieler)).data;
console.log("DB vorher:", vorher.length, "Freigaben, VBG an");

const zaehleDb = async () => ({
  freigaben: (await db.from("cycle_access_grants").select("*", { count: "exact", head: true }).eq("player_id", spieler)).count,
  vbg: (await db.from("cycle_settings").select("*", { count: "exact", head: true }).eq("player_id", spieler).eq("vbg_export_ok", true)).count,
});
// Zeilen des Abschnitts: Knoepfe (ohne Abmelden) und stille Zeilen, mit Lage.
const lies = (p) =>
  p.evaluate(() => {
    const s = document.querySelector("section[aria-labelledby=freigaben-titel]");
    if (!s) return null;
    return [...s.querySelectorAll("button, p[tabindex]")].map((e) => {
      const r = e.getBoundingClientRect();
      return { tag: e.tagName.toLowerCase(), text: e.textContent.trim().replace(/\s+/g, " "), x: Math.round(r.x), y: Math.round(r.y + scrollY), w: Math.round(r.width * 10) / 10, h: Math.round(r.height * 10) / 10, off: e.disabled === true };
    });
  });
const zeigen = (z) => (z === null ? "KEIN ABSCHNITT" : z.map((e) => `${e.tag}:${e.text} [y${e.y} h${e.h} w${e.w}${e.off ? " disabled" : ""}]`).join("\n    "));
const fokus = (p) => p.evaluate(() => { const a = document.activeElement; return a ? `${a.tagName.toLowerCase()}:${(a.textContent || "").trim().replace(/\s+/g, " ").slice(0, 60)}` : "kein"; });
const status = (p) => p.locator("section [role=status]").allInnerTexts().catch(() => []);
const meldungen = (p) => p.locator("[role=alert]").allInnerTexts();
const warte = (p, fn, arg, t = 8000) =>
  p.waitForFunction(fn, arg, { timeout: t, polling: "raf" }).catch(async (e) => {
    console.log(`\n!! "${arg}" erschien nicht. Stand jetzt:\n    ` + zeigen(await lies(p)));
    throw e;
  });
const stilleDa = (text) => document.querySelector("section p[tabindex]") && [...document.querySelectorAll("section p[tabindex]")].some((e) => e.textContent.includes(text));

const b = await chromium.launch();
try {
  const { zustand } = await anmelden(b, konten(), basis, "athletin");
  const ctx = await b.newContext({ ...GERAETE["iphone-se"], storageState: zustand, colorScheme: "dark" });
  const p = await ctx.newPage();
  let aktionen = [];
  p.on("request", (r) => { if (r.method() === "POST" && r.headers()["next-action"]) aktionen.push(Date.now()); });
  const konsole = [];
  p.on("console", (m) => { if (m.type() === "error") konsole.push(m.text().slice(0, 140)); });
  await p.goto(basis + "/expired", { waitUntil: "networkidle" });
  const viewport = p.viewportSize();
  console.log("Fenster:", viewport.width + "x" + viewport.height);
  const z0 = await lies(p);
  console.log("VORHER\n    " + zeigen(z0));
  await p.screenshot({ path: `${SCR}/f3-${modus}-${marke}-1-vorher.png`, fullPage: true });
  const tap = async (text) => {
    const el = p.locator("section button", { hasText: text }).first();
    await el.scrollIntoViewIfNeeded();
    const box = await el.boundingBox();
    await p.touchscreen.tap(box.x + box.width / 2, box.y + box.height / 2);
    return [box.x + box.width / 2, box.y + box.height / 2];
  };

  if (modus === "ablauf") {
    // 1. eine Ruecknahme
    const [mx, my] = await tap("Detaildaten zurücknehmen");
    await warte(p, stilleDa, "Detaildaten zurückgenommen");
    await p.waitForTimeout(1500); // die Antwort der Aktion bringt neue Daten (revalidatePath): die Zeile muss bleiben
    const z1 = await lies(p);
    console.log("\nNACH EINER RUECKNAHME (1,5 s spaeter, nach revalidatePath)\n    " + zeigen(z1));
    console.log("  Fokus:", await fokus(p), "| Status:", JSON.stringify(await status(p)), "| Meldungen:", JSON.stringify(await meldungen(p)));
    console.log("  DB:", JSON.stringify(await zaehleDb()), "| Aktions-Anfragen:", aktionen.length);
    // gleiche Stelle, gleiche Hoehe?
    const a = z0[0], n = z1[0];
    console.log("  Zeile 1 vorher/nachher: y", a.y, "->", n.y, "| h", a.h, "->", n.h, "| w", a.w, "->", n.w, "| x", a.x, "->", n.x);
    console.log("  Alle anderen Zeilen unverschoben:", z0.slice(1).every((e, i) => e.y === z1[i + 1].y && e.h === z1[i + 1].h));
    await p.screenshot({ path: `${SCR}/f3-${modus}-${marke}-2-nach-einer.png`, fullPage: true });
    // 2. Tippen auf die stille Zeile (zweimal, an dieselbe Stelle)
    const vor = aktionen.length;
    await p.touchscreen.tap(mx, my);
    await p.waitForTimeout(60);
    await p.touchscreen.tap(mx, my);
    await p.waitForTimeout(800);
    console.log("  Tippen auf die stille Zeile (2x): neue Aktions-Anfragen:", aktionen.length - vor, "| Zeilen unveraendert:", JSON.stringify(await lies(p)) === JSON.stringify(z1));
    // 3. Doppeltippen auf Kontrazeptiva: 2. nach 60 ms, 3. 16 ms nachdem die Zeile still wurde
    const [kx, ky] = await tap("Kontrazeptiva zurücknehmen");
    const vor2 = aktionen.length;
    await p.waitForTimeout(60);
    await p.touchscreen.tap(kx, ky);
    await warte(p, stilleDa, "Kontrazeptiva zurückgenommen");
    await p.waitForTimeout(16);
    await p.touchscreen.tap(kx, ky);
    await p.waitForTimeout(1500);
    const z3 = await lies(p);
    console.log("\nDOPPELTIPPEN auf Kontrazeptiva (Tippen 0, 60 ms, 16 ms nach dem Stillwerden)\n    " + zeigen(z3));
    console.log("  Aktions-Anfragen seit dem ersten Tippen auf Kontrazeptiva (0 erwartet: die eine zaehlt schon in vor2):", aktionen.length - vor2 - 0, "| insgesamt:", aktionen.length, "(2 erwartet: Detaildaten, Kontrazeptiva) | DB:", JSON.stringify(await zaehleDb()));
    console.log("  Fokus:", await fokus(p));
    await p.screenshot({ path: `${SCR}/f3-${modus}-${marke}-3-doppeltippen.png`, fullPage: true });
    // 4. Rest
    await tap("Insights zurücknehmen");
    await warte(p, stilleDa, "Insights zurückgenommen");
    await p.waitForTimeout(1200);
    await tap("Zurücknehmen");
    await warte(p, stilleDa, "Zurückgenommen");
    await p.waitForTimeout(1500);
    const z4 = await lies(p);
    console.log("\nNACH ALLEN\n    " + zeigen(z4));
    console.log("  Fokus:", await fokus(p), "| Status:", JSON.stringify(await status(p)), "| Meldungen:", JSON.stringify(await meldungen(p)));
    console.log("  DB:", JSON.stringify(await zaehleDb()), "| Aktions-Anfragen insgesamt:", aktionen.length, "(4 erwartet)");
    console.log("  Ueberschrift 'Deine Freigaben' noch da:", await p.locator("h2#freigaben-titel").count());
    await p.screenshot({ path: `${SCR}/f3-${modus}-${marke}-4-nach-allen.png`, fullPage: true });
    // 5. Neuladen
    await p.reload({ waitUntil: "networkidle" });
    const z5 = await lies(p);
    console.log("\nNACH NEULADEN\n    " + zeigen(z5));
    const main5 = await p.locator("main").evaluate((e) => e.outerHTML);
    const ref = fs.readFileSync(`${SCR}/expired-nachher-athletin-leer.html`, "utf8");
    console.log("  <main> gleich dem Stand 'wie heute' (Pass 1, athletin ohne Freigaben):", main5.replace("px-4 py-8", "px-4").trim() === ref.trim() ? "gleich bis auf py-8" : `VERSCHIEDEN (${main5.length} vs ${ref.length} Zeichen)`);
    await p.screenshot({ path: `${SCR}/f3-${modus}-${marke}-5-neu-geladen.png`, fullPage: true });
    console.log("Konsole:", JSON.stringify(konsole));
  } else if (modus === "leer") {
    // Sitzung endet in Tab 2 OHNE den Abmelde-Merker (wie in Pass 2), dann Tab 1 tippen.
    const tab2 = await ctx.newPage();
    await tab2.goto(basis + "/expired", { waitUntil: "networkidle" });
    console.log("Tab 2 POST /auth/signout:", await tab2.evaluate(async () => (await fetch("/auth/signout", { method: "POST", headers: { Accept: "application/json" } })).status));
    await p.bringToFront();
    const verlauf = [];
    const t0 = Date.now();
    const beob = setInterval(async () => {
      try {
        const s = JSON.stringify({ knoepfe: (await lies(p))?.map((e) => e.tag + ":" + e.text.slice(0, 18) + (e.off ? "!" : "")), meldung: (await meldungen(p)).join("|"), h1: await p.locator("h1").first().innerText() });
        if (!verlauf.length || verlauf[verlauf.length - 1].s !== s) verlauf.push({ ms: Date.now() - t0, s });
      } catch { /* Seite wechselt */ }
    }, 40);
    await tap("Detaildaten zurücknehmen");
    await p.waitForTimeout(3500);
    clearInterval(beob);
    console.log("VERLAUF (ms nach dem Tippen):");
    for (const v of verlauf) console.log("  ", v.ms, v.s);
    console.log("URL:", new URL(p.url()).pathname, "| Aktions-Anfragen:", aktionen.length, "| DB:", JSON.stringify(await zaehleDb()), "(unveraendert 3 / 1)");
    await p.screenshot({ path: `${SCR}/f3-${modus}-${marke}-nachher.png`, fullPage: true });
  } else throw new Error("Modus?");
  await ctx.close();
} finally {
  await b.close();
  const jetzt = (await db.from("cycle_access_grants").select("id").eq("player_id", spieler)).data.map((g) => g.id);
  const fehlt = vorher.filter((g) => !jetzt.includes(g.id));
  if (fehlt.length) {
    const ins = await db.from("cycle_access_grants").insert(fehlt);
    console.log("Wiederhergestellt:", fehlt.length, "Zeile(n)", ins.error ? "FEHLER " + ins.error.message : "ok");
  }
  const o = vbgZeile.data[0];
  const up = await db.from("cycle_settings").update({ vbg_export_ok: true, vbg_export_at: o.vbg_export_at, updated_at: o.updated_at }).eq("player_id", spieler);
  if (up.error) console.log("VBG wiederherstellen FEHLER", up.error.message);
  console.log("DB am Ende:", JSON.stringify(await zaehleDb()), "(erwartet", vorher.length + "/ 1)");
}
