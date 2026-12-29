// Die Tippsperre an der ECHTEN Komponente gegen den lokalen Stack. `athletin`, iPhone SE, Touch.
// Modus nachrueck: ein NEULADEN laesst Eintraege nachruecken (Befund 2). Die Antwort auf die Rücknahme geht
//   verloren (Netz bricht die Aktion ab), die Zeile ist aber (per Dienstzugang, wie es die Aktion taete) weg.
//   Tippen -> "Ergebnis unbekannt" -> Neuladen -> der naechste rueckt an dieselbe Stelle -> sofort noch ein Tippen.
//   Erwartet mit Sperre: genau 1 Aktions-Anfrage. Ohne: 2.
// Modus doppel: echtes Doppeltippen wie taps.mjs: 2. Tippen nach 60 ms, 3. Tippen 16 ms nach dem Verschwinden.
//   Erwartet mit NACHLAUF_MS=700: nur "Detaildaten" weg (3 Knoepfe bleiben). Mit 0: zwei weg.
// Am Ende stellt das Skript die Zeilen wieder her, die es (oder die Komponente) geloescht hat. Nie ein Passwort ausgeben.
// Aufruf: scripts/stack-env.sh node sperre.mjs <nachrueck|doppel> <marke>
import { createRequire } from "node:module";
import { pathToFileURL } from "node:url";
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

const vbg = await db.from("cycle_settings").select("player_id,vbg_export_ok,vbg_export_at").eq("vbg_export_ok", true);
if (vbg.data?.length !== 1) throw new Error("Erwartet genau eine VBG-Freigabe, gefunden: " + vbg.data?.length);
const spieler = vbg.data[0].player_id;
const vorher = (await db.from("cycle_access_grants").select("*").eq("player_id", spieler)).data;
console.log("Stand vorher:", vorher.length, "Freigaben, VBG", vbg.data.length);

const b = await chromium.launch();
const knoepfe = (p) => p.locator("main button.btn-secondary").filter({ hasNotText: "Abmelden" }).allInnerTexts();
try {
  const { zustand } = await anmelden(b, konten(), basis, "athletin");
  const ctx = await b.newContext({ ...GERAETE["iphone-se"], storageState: zustand, colorScheme: "dark" });
  const p = await ctx.newPage();
  await p.goto(basis + "/expired", { waitUntil: "networkidle" });
  console.log("Start:", JSON.stringify(await knoepfe(p)));
  const erster = p.locator("main button.btn-secondary").filter({ hasText: "Detaildaten" }).first();
  const r = await erster.boundingBox();
  const mitte = [r.x + r.width / 2, r.y + r.height / 2];
  const anzahl0 = (await knoepfe(p)).length;
  const weniger = (n) => [...document.querySelectorAll("main button.btn-secondary")].filter((x) => x.textContent.trim() !== "Abmelden").length < n;

  if (modus === "nachrueck") {
    let aktionen = 0;
    await p.route("**/expired", (route) => {
      if (route.request().headers()["next-action"]) { aktionen++; return route.abort(); }
      return route.continue();
    });
    // Die Zeile ist weg, die Antwort geht verloren:
    const erste = vorher.find((g) => g.category === "detail" && g.staff_id.startsWith("50de24eb"));
    const del = await db.from("cycle_access_grants").delete().eq("id", erste.id);
    if (del.error) throw new Error("Loeschen: " + del.error.message);
    await p.touchscreen.tap(...mitte);
    await p.waitForFunction(weniger, anzahl0, { timeout: 15000, polling: "raf" });
    // sofort: der Eintrag an dieser Stelle ist jetzt der naechste
    const stelle = await p.evaluate(([x, y]) => { const e = document.elementFromPoint(x, y); return { text: e?.textContent?.trim(), disabled: e?.closest("button")?.disabled ?? null }; }, mitte);
    await p.touchscreen.tap(...mitte);
    await p.waitForTimeout(2000);
    console.log("An der Stelle des ersten Tippens, sofort nach dem Neuladen:", JSON.stringify(stelle));
    console.log("Aktions-Anfragen insgesamt (1 = nur das erste Tippen kam durch):", aktionen);
    console.log("Knoepfe danach:", JSON.stringify(await knoepfe(p)));
    console.log("Meldungen:", JSON.stringify(await p.locator("[role=alert]").allInnerTexts()));
    await p.screenshot({ path: `${SCR}/sperre-${modus}-${marke}.png`, fullPage: true });
  } else if (modus === "doppel") {
    const t0 = Date.now();
    await p.touchscreen.tap(...mitte);
    await p.waitForTimeout(60);
    await p.touchscreen.tap(...mitte);
    await p.waitForFunction(weniger, anzahl0, { timeout: 15000, polling: "raf" });
    const bisWeg = Date.now() - t0;
    await p.touchscreen.tap(...mitte);
    console.log("Eintrag weg nach", bisWeg, "ms; drittes Tippen", Date.now() - t0, "ms nach dem ersten");
    await p.waitForTimeout(1500);
    console.log("Knoepfe danach:", JSON.stringify(await knoepfe(p)));
    await p.screenshot({ path: `${SCR}/sperre-${modus}-${marke}.png`, fullPage: true });
  } else throw new Error("Modus?");
  await ctx.close();
} finally {
  await b.close();
  // Wiederherstellen: fehlende Zeilen mit denselben Werten (id, created_at) neu eintragen.
  const jetzt = (await db.from("cycle_access_grants").select("id").eq("player_id", spieler)).data.map((g) => g.id);
  const fehlt = vorher.filter((g) => !jetzt.includes(g.id));
  if (fehlt.length) {
    const ins = await db.from("cycle_access_grants").insert(fehlt);
    console.log("Wiederhergestellt:", fehlt.length, "Zeile(n)", ins.error ? "FEHLER " + ins.error.message : "ok");
  }
  const nach = (await db.from("cycle_access_grants").select("*", { count: "exact", head: true }).eq("player_id", spieler)).count;
  const v2 = (await db.from("cycle_settings").select("*", { count: "exact", head: true }).eq("player_id", spieler).eq("vbg_export_ok", true)).count;
  console.log("Stand nachher:", nach, "Freigaben, VBG", v2);
}
