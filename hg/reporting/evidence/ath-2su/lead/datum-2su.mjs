// Lead-Pruefung ath-2su: Warm-up-Haken und Speichern (Wochentags- und Einheiten-Plan), Regel 7 am Haken. Nur lokal, raeumt auf.
const Q = "/Users/lukaslue/orca/workspaces/athlenergy/ath-hskc-offene-saetze", W = "/Users/lukaslue/orca/workspaces/athlenergy/ath-2su-datum-reste";
const { chromium } = await import(`${W}/node_modules/playwright/index.mjs`);
const { konten, anmelden, nurLokal } = await import(`${Q}/scripts/ui/sitzung.mjs`); const { GERAETE } = await import(`${W}/scripts/ui/pruefungen.mjs`);
const basis = "http://localhost:3137"; nurLokal(basis); const API = process.env.NEXT_PUBLIC_SUPABASE_URL, KEY = process.env.SUPABASE_SERVICE_ROLE_KEY; nurLokal(API);
const handy = GERAETE[Object.keys(GERAETE).find((g) => /iphone|handy/i.test(g))]; const k = konten();
let rot = 0; const pruefe = (n, ok, z = "") => { if (!ok) rot++; console.log(`${ok ? "ok  " : "ROT "} ${n}${z ? " – " + z : ""}`); };
const D = async (m, p, b) => { const r = await fetch(API + "/rest/v1/" + p, { method: m, headers: { apikey: KEY, Authorization: `Bearer ${KEY}`, "Content-Type": "application/json", Prefer: "return=representation" }, body: b && JSON.stringify(b) }); if (!r.ok) throw new Error(`${m} ${p.split("?")[0]} ${r.status} ${(await r.text()).slice(0, 160)}`); const t = await r.text(); return t ? JSON.parse(t) : null; };
const TAG = "ad370a12-381b-4ebd-8f72-c55a34ed072c", PLAN = "d0af437f-adaf-42e6-9a91-bd7b14e1da98"; const berlin = (d) => new Intl.DateTimeFormat("sv-SE", { timeZone: "Europe/Berlin" }).format(d);
const heute = berlin(new Date()), gestern = berlin(new Date(Date.now() - 864e5));
const [tagAlt] = await D("GET", `training_days?id=eq.${TAG}&select=logged_date`), [planAlt] = await D("GET", `training_plans?id=eq.${PLAN}&select=mode,player_id`); const PL = planAlt.player_id;
const hakenAlt = await D("GET", `warmup_completions?day_id=eq.${TAG}&select=*`); const logsAlt = (await D("GET", `training_logs?player_id=eq.${PL}&select=id`)).length; const seit = new Date(Date.now() - 1000).toISOString();
if (logsAlt) throw new Error("Demo-Konto hat schon Saetze");
const haken = async () => (await D("GET", `warmup_completions?day_id=eq.${TAG}&select=log_date,done&order=log_date`)).map((h) => `${h.log_date}:${h.done}`).join(" "); const datum = async () => (await D("GET", `training_days?id=eq.${TAG}&select=logged_date`))[0].logged_date;
const leere = async () => { await D("DELETE", `warmup_completions?day_id=eq.${TAG}`); await D("DELETE", `training_logs?player_id=eq.${PL}&created_at=gte.${seit}`); await D("DELETE", `estimated_1rm?player_id=eq.${PL}&created_at=gte.${seit}`); await D("DELETE", `training_sessions?player_id=eq.${PL}&created_at=gte.${seit}`); await D("PATCH", `training_days?id=eq.${TAG}`, { logged_date: null }); };
const browser = await chromium.launch(); const kurz = (t) => t.replace(/\s+/g, " ").slice(0, 160);
try {
  const a = await anmelden(browser, k, basis, "athlet"), t = await anmelden(browser, k, basis, "athletic_trainer");
  const seite = async (z, g, pfad) => { const c = await browser.newContext({ ...g, storageState: z }); const p = await c.newPage(); p.on("dialog", (d) => d.accept()); await p.goto(basis + pfad, { waitUntil: "networkidle", timeout: 120000 }); return p; };
  const zu = (p) => p.getByRole("button", { name: /Warm-up (abschließen|erledigt)/ }).first();
  const sprint = async (p, wert) => { await p.getByRole("button", { name: "Sprint", exact: true }).first().click(); await p.waitForTimeout(1000); const sf = p.locator('xpath=//div[normalize-space(text())="Distanz (m)"]/ancestor::div[contains(@class,"space-y-2")][1]').first(); await sf.locator('xpath=.//div[normalize-space(text())="Distanz (m)"]/following-sibling::div//input').first().fill(wert); await sf.getByRole("button", { name: /^8/ }).last().click(); await p.waitForTimeout(500); await p.getByRole("button", { name: /Training speichern|Erneut speichern/ }).first().click(); await p.waitForTimeout(5000); return kurz(((await p.locator("body").innerText()).replace(/\s+/g, " ").match(/[^.·]{0,30}(gespeichert|unbekannt|fehlgeschlagen)[^.·]{0,40}/gi) ?? []).join(" | ")); };
  for (const mode of ["weekday", "unit"]) {
    await leere(); await D("PATCH", `training_plans?id=eq.${PLAN}`, { mode });
    const p = await seite(a.zustand, handy, `/training/${TAG}`); await zu(p).click(); await p.waitForTimeout(2500); const h1 = await haken();
    await p.evaluate(() => Object.keys(localStorage).filter((x) => x.startsWith("atapp:")).forEach((x) => localStorage.removeItem(x))); await p.goto(`${basis}/training/${TAG}`, { waitUntil: "networkidle" });
    pruefe(`${mode}: Athlet hakt ab, nach Neuladen erledigt`, /:true$/.test(h1) && /erledigt/.test(await zu(p).innerText({ timeout: 8000 })), h1);
    await zu(p).click(); await p.waitForTimeout(2500); pruefe(`${mode}: Haken zurueck`, /:false$/.test(await haken()), await haken());
    const q = await seite(t.zustand, GERAETE["ipad-quer"], `/admin/live/${TAG}`); await zu(q).click({ timeout: 10000 }); await q.waitForTimeout(2500); pruefe(`${mode}: Betreuer hakt ab`, /:true$/.test(await haken()), await haken());
    const m = await sprint(q, "450"); const n = (await D("GET", `training_logs?player_id=eq.${PL}&select=log_date,distance`)).map((l) => `${l.log_date}/${l.distance}`).join(" "); pruefe(`${mode}: Betreuer speichert, Datum gesetzt`, (await datum()) === heute && /450/.test(n), `logged_date ${await datum()}, Saetze ${n}; ${m}`);
    await p.context().close(); await q.context().close();
  }
  // Regel 7 am Haken: Seite unter heute offen, die Einheit wird inzwischen unter gestern gesichert.
  await leere(); const p = await seite(a.zustand, handy, `/training/${TAG}`), q = await seite(t.zustand, GERAETE["ipad-quer"], `/admin/live/${TAG}`); await D("PATCH", `training_days?id=eq.${TAG}`, { logged_date: gestern });
  await zu(p).click(); await p.waitForTimeout(2500); pruefe("Regel 7 Athlet: nichts geschrieben, Haken springt zurueck", (await haken()) === "" && /abschließen/.test(await zu(p).innerText()), kurz(await p.locator('[role="alert"]').allInnerTexts().then((x) => x.join(" "))));
  await zu(q).click({ timeout: 10000 }); await q.waitForTimeout(2500); pruefe("Regel 7 Betreuer: nichts geschrieben, Satz nennt das Datum", (await haken()) === "" && /inzwischen unter dem/.test(await q.locator("body").innerText()), kurz((await q.locator("body").innerText()).match(/Nicht gespeichert[^\n]*/)?.[0] ?? "kein Satz"));
} catch (e) { rot++; console.log("ABBRUCH " + String(e.message).split("\n").slice(0, 2).join(" ").slice(0, 300)); }
finally { await browser.close(); try { await leere(); await D("PATCH", `training_plans?id=eq.${PLAN}`, { mode: planAlt.mode }); await D("PATCH", `training_days?id=eq.${TAG}`, { logged_date: tagAlt.logged_date }); if (hakenAlt.length) await D("POST", "warmup_completions", hakenAlt); } catch (e) { rot++; console.log("AUFRAEUMEN " + e.message); } }
console.log(rot ? `ROT ${rot}` : "GRUEN"); process.exit(rot ? 1 : 0);
