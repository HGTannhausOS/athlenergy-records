// Pass 4: Befunde 1-4 aus critical Diff 3. ECHTE Seite, `athletin`, iPhone SE (375 px), Touch.
// Modi:
//   neu       Freigabe (und VBG) wird erneut erteilt, waehrend ihre Zeile markiert ist; danach eine andere Ruecknahme.
//   konto     Zweites Konto (`athlet`) meldet sich "in Tab 2" an (Cookies des Kontextes getauscht), dann Tippen in Tab 1.
//   nachrueck Eine neue Zeile erscheint VOR einer gesehenen (Befund 3): sind die Knoepfe nach der Antwort kurz gesperrt?
//   fokus     Antwort geht verloren, Loeschung hat geklappt, Neuladen entfernt die Zeile mit dem Fokus (Befund 4).
// Nur Zaehlungen und Kurzkennungen, nie ein Passwort. Stellt am Ende Freigaben und VBG wieder her.
// Aufruf: scripts/stack-env.sh node ablauf4.mjs <modus> <marke>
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

const vbgZeile = await db.from("cycle_settings").select("player_id,vbg_export_ok,vbg_export_at,updated_at").eq("vbg_export_ok", true);
if (vbgZeile.data?.length !== 1) throw new Error("Erwartet genau eine VBG-Freigabe, gefunden: " + vbgZeile.data?.length);
const spieler = vbgZeile.data[0].player_id;
const vorher = (await db.from("cycle_access_grants").select("*").eq("player_id", spieler).order("staff_id").order("category")).data;
console.log("DB vorher:", vorher.length, "Freigaben, VBG an:", vorher.map((g) => g.staff_id.slice(0, 4) + ":" + g.category).join(" "));
// Zweites Konto (athlet): nur Zaehlung seiner Freigaben, vorher und nachher.
const zweiter = (await db.from("cycle_access_grants").select("*", { count: "exact", head: true }).neq("player_id", spieler)).count;
const zaehleDb = async () => ({
  freigaben: (await db.from("cycle_access_grants").select("*", { count: "exact", head: true }).eq("player_id", spieler)).count,
  vbg: (await db.from("cycle_settings").select("*", { count: "exact", head: true }).eq("player_id", spieler).eq("vbg_export_ok", true)).count,
  andere: (await db.from("cycle_access_grants").select("*", { count: "exact", head: true }).neq("player_id", spieler)).count,
});

const lies = (p) =>
  p.evaluate(() => {
    const s = document.querySelector("section[aria-labelledby=freigaben-titel]");
    if (!s) return null;
    return [...s.querySelectorAll("button, p[tabindex]")].map((e) => {
      const r = e.getBoundingClientRect();
      return { tag: e.tagName.toLowerCase(), text: e.textContent.trim().replace(/\s+/g, " "), y: Math.round(r.y + scrollY), off: e.disabled === true };
    });
  });
const zeigen = (z) => (z === null ? "KEIN ABSCHNITT" : z.length === 0 ? "(Abschnitt ohne Zeilen)" : z.map((e) => `${e.tag}:${e.text} [y${e.y}${e.off ? " disabled" : ""}]`).join("\n    "));
const fokus = (p) => p.evaluate(() => { const a = document.activeElement; return a ? `${a.tagName.toLowerCase()}${a.id ? "#" + a.id : ""}:${(a.textContent || "").trim().replace(/\s+/g, " ").slice(0, 40)}` : "kein"; });
const meldungen = (p) => p.locator("[role=alert]").allInnerTexts();
const warte = (p, fn, arg, t = 8000) =>
  p.waitForFunction(fn, arg, { timeout: t, polling: "raf" }).catch(async (e) => {
    console.log(`\n!! "${JSON.stringify(arg)}" erschien nicht. Stand jetzt:\n    ` + zeigen(await lies(p)));
    throw e;
  });
const stilleDa = (text) => [...document.querySelectorAll("section p[tabindex]")].some((e) => e.textContent.includes(text));

const b = await chromium.launch();
try {
  const { zustand } = await anmelden(b, konten(), basis, "athletin");
  const ctx = await b.newContext({ ...GERAETE["iphone-se"], storageState: zustand, colorScheme: "dark" });
  const p = await ctx.newPage();
  let aktionen = 0;
  p.on("request", (r) => { if (r.method() === "POST" && r.headers()["next-action"]) aktionen++; });
  await p.goto(basis + "/expired", { waitUntil: "networkidle" });
  console.log("VORHER\n    " + zeigen(await lies(p)));
  const tap = async (text) => {
    const el = text === "VBG" ? p.locator("section button[aria-label^=Ampelstatus]") : p.locator("section button", { hasText: text }).first();
    await el.scrollIntoViewIfNeeded();
    const box = await el.boundingBox();
    await p.touchscreen.tap(box.x + box.width / 2, box.y + box.height / 2);
    return [box.x + box.width / 2, box.y + box.height / 2];
  };
  const detail = vorher.find((g) => g.category === "detail");

  if (modus === "neu") {
    await tap("Detaildaten zurücknehmen");
    await warte(p, stilleDa, "Detaildaten zurückgenommen");
    await p.waitForTimeout(1200);
    await tap("VBG");
    await warte(p, () => [...document.querySelectorAll("section p[tabindex]")].some((e) => e.textContent.trim().startsWith("Zurückgenommen")));
    await p.waitForTimeout(1200);
    console.log("\nMARKIERT (Detaildaten, VBG)\n    " + zeigen(await lies(p)) + "\n  DB: " + JSON.stringify(await zaehleDb()));
    // Die Athletin gibt auf einem anderen Geraet erneut frei (per Dienstzugang, wie es die Seite der Zyklus-Aktion taete)
    const ins = await db.from("cycle_access_grants").insert(vorher.filter((g) => g.id === detail.id));
    const up = await db.from("cycle_settings").update({ vbg_export_ok: true }).eq("player_id", spieler);
    console.log("Erneut erteilt: Detaildaten", ins.error ? "FEHLER " + ins.error.message : "ok", "| VBG", up.error ? "FEHLER" : "ok", "| DB: " + JSON.stringify(await zaehleDb()));
    // eine andere Ruecknahme bringt die neuen Daten
    await tap("Insights zurücknehmen");
    await warte(p, stilleDa, "Insights zurückgenommen");
    await p.waitForTimeout(1500);
    const z = await lies(p);
    console.log("\nNACH EINER ANDEREN RUECKNAHME (1,5 s)\n    " + zeigen(z));
    const dButton = z.some((e) => e.tag === "button" && e.text.startsWith("Detaildaten zurücknehmen"));
    const vButton = z.some((e) => e.tag === "button" && e.text === "Zurücknehmen"); // nur der VBG-Knopf heisst so
    console.log("  Detaildaten wieder Knopf:", dButton, "| VBG wieder Knopf:", vButton);
    await p.screenshot({ path: `${SCR}/f4-neu-${marke}-1.png`, fullPage: true });
    // ... und wieder zurueckgenommen
    if (dButton) {
      await tap("Detaildaten zurücknehmen");
      await warte(p, stilleDa, "Detaildaten zurückgenommen");
      console.log("  Erneut zurueckgenommen -> stille Zeile; DB: " + JSON.stringify(await zaehleDb()));
    }
  } else if (modus === "konto") {
    // 1. In Tab 1 eine Zeile des ersten Kontos zurueckgenommen (Marke des ersten Kontos).
    await tap("Detaildaten zurücknehmen");
    await warte(p, stilleDa, "Detaildaten zurückgenommen");
    await p.waitForTimeout(1200);
    const dbVor = await zaehleDb();
    console.log("\nMarke des ersten Kontos gesetzt\n    " + zeigen(await lies(p)) + "\n  DB: " + JSON.stringify(dbVor));
    // 2. "Tab 2": ein anderes Konto meldet sich im selben Browser an (die Sitzungs-Cookies sind geteilt).
    const { zustand: z2 } = await anmelden(b, konten(), basis, "athlet");
    await ctx.clearCookies();
    await ctx.addCookies(z2.cookies);
    const aktVor = aktionen;
    // 3. Tippen in Tab 1 (der noch die Seite des ersten Kontos zeigt)
    await tap("Insights zurücknehmen");
    await p.waitForTimeout(2500);
    const z = await lies(p);
    console.log("\nNACH DEM TIPPEN IN TAB 1 (2,5 s)\n    " + zeigen(z));
    console.log("  Meldungen:", JSON.stringify(await meldungen(p)), "| Fokus:", await fokus(p), "| Aktions-Anfragen:", aktionen - aktVor);
    console.log("  Ueberschrift da:", await p.locator("h2#freigaben-titel").count(), "| DB:", JSON.stringify(await zaehleDb()), "(unveraendert gegenueber oben: freigaben/vbg/andere)");
    await p.screenshot({ path: `${SCR}/f4-konto-${marke}-1.png`, fullPage: true });
  } else if (modus === "nachrueck") {
    // Neue Zeile VOR einer gesehenen: ein Eintrag fuer die erste Person mit der Kategorie "insights" (falls sie ihn nicht hat),
    // sortiert vor dem Eintrag der zweiten Person. Die Antwort der Ruecknahme bringt ihn mit (revalidatePath).
    const ersterStaff = vorher[0].staff_id;
    const hat = vorher.some((g) => g.staff_id === ersterStaff && g.category === "insights");
    let neu = null;
    if (!hat) {
      const kopie = { ...vorher[0], category: "insights" };
      delete kopie.id;
      const ins = await db.from("cycle_access_grants").insert(kopie).select("id").single();
      if (ins.error) throw new Error("Einfuegen: " + ins.error.message);
      neu = ins.data.id;
      console.log("Neue Zeile eingefuegt (erste Person, insights), Kurzkennung", neu.slice(0, 4));
    }
    await tap("Detaildaten zurücknehmen");
    // erster Moment, in dem die stille Zeile steht: sind alle anderen Knoepfe gesperrt?
    await warte(p, stilleDa, "Detaildaten zurückgenommen");
    const t0 = Date.now();
    const verlauf = [];
    while (Date.now() - t0 < 1400) {
      const z = await lies(p);
      const s = JSON.stringify({ n: z.length, knoepfe: z.filter((e) => e.tag === "button").length, gesperrt: z.filter((e) => e.tag === "button" && e.off).length });
      if (!verlauf.length || verlauf[verlauf.length - 1].s !== s) verlauf.push({ ms: Date.now() - t0, s });
      await p.waitForTimeout(25);
    }
    console.log("\nVERLAUF nach der stillen Zeile (ms, Zeilen n / Knoepfe / davon gesperrt):");
    for (const v of verlauf) console.log("   ", v.ms, v.s);
    console.log("  Endstand\n    " + zeigen(await lies(p)));
    await p.screenshot({ path: `${SCR}/f4-nachrueck-${marke}-1.png`, fullPage: true });
  } else if (modus === "fokus") {
    // Antwort geht verloren, die Zeile ist aber (per Dienstzugang) weg. Tippen -> "Ergebnis unbekannt" -> Neuladen entfernt den Knopf mit dem Fokus.
    await p.route("**/expired", (route) => {
      if (route.request().headers()["next-action"]) { aktionen++; return route.abort(); }
      return route.continue();
    });
    const del = await db.from("cycle_access_grants").delete().eq("id", detail.id);
    if (del.error) throw new Error("Loeschen: " + del.error.message);
    await tap("Detaildaten zurücknehmen");
    await p.waitForFunction(() => ![...document.querySelectorAll("section button")].some((e) => e.textContent.includes("Detaildaten zurücknehmen")), null, { timeout: 15000, polling: "raf" });
    await p.waitForTimeout(1200);
    console.log("\nNACH VERLORENER ANTWORT UND NEULADEN\n    " + zeigen(await lies(p)));
    console.log("  Fokus:", await fokus(p), "| Meldungen:", JSON.stringify(await meldungen(p)));
    await p.screenshot({ path: `${SCR}/f4-fokus-${marke}-1.png`, fullPage: true });
  } else throw new Error("Modus?");
  await ctx.close();
} finally {
  await b.close();
  const alle = (await db.from("cycle_access_grants").select("id").eq("player_id", spieler)).data.map((g) => g.id);
  const fehlt = vorher.filter((g) => !alle.includes(g.id));
  const zuviel = alle.filter((id) => !vorher.some((g) => g.id === id));
  if (fehlt.length) {
    const ins = await db.from("cycle_access_grants").insert(fehlt);
    console.log("Wiederhergestellt:", fehlt.length, "Zeile(n)", ins.error ? "FEHLER " + ins.error.message : "ok");
  }
  if (zuviel.length) {
    const del = await db.from("cycle_access_grants").delete().in("id", zuviel);
    console.log("Zusaetzliche entfernt:", zuviel.length, del.error ? "FEHLER " + del.error.message : "ok");
  }
  const o = vbgZeile.data[0];
  const up = await db.from("cycle_settings").update({ vbg_export_ok: true, vbg_export_at: o.vbg_export_at, updated_at: o.updated_at }).eq("player_id", spieler);
  if (up.error) console.log("VBG wiederherstellen FEHLER", up.error.message);
  console.log("DB am Ende:", JSON.stringify(await zaehleDb()), "(erwartet freigaben", vorher.length + ", vbg 1, andere", zweiter + ")");
}
