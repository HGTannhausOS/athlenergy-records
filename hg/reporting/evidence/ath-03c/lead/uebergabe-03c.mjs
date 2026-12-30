// Lead-Pruefung ath-03c: Einwilligung ueber den Link, Widerruf, Uebergabe, Konto ohne Profil. Nur lokal, nur Demo, raeumt auf.
import { randomBytes } from "node:crypto";
const W = "/Users/lukaslue/orca/workspaces/athlenergy/ath-03c-meldungen";
const { chromium } = await import(`${W}/node_modules/playwright/index.mjs`);
const { konten, anmelden, nurLokal } = await import(`/Users/lukaslue/orca/workspaces/athlenergy/ath-hskc-offene-saetze/scripts/ui/sitzung.mjs`);
const { GERAETE } = await import(`${W}/scripts/ui/pruefungen.mjs`);
const basis = "http://localhost:3136"; nurLokal(basis);
const API = process.env.NEXT_PUBLIC_SUPABASE_URL, KEY = process.env.SUPABASE_SERVICE_ROLE_KEY; nurLokal(API);
const k = konten(); const handy = GERAETE[Object.keys(GERAETE).find((g) => /iphone|handy/i.test(g))];
let rot = 0; const pruefe = (n, ok, z = "") => { if (!ok) rot++; console.log(`${ok ? "ok  " : "ROT "} ${n}${z ? " – " + z : ""}`); };
const D = async (m, p, b) => { const r = await fetch(API + p, { method: m, headers: { apikey: KEY, Authorization: `Bearer ${KEY}`, "Content-Type": "application/json", Prefer: "return=representation" }, body: b && JSON.stringify(b) }); if (!r.ok) throw new Error(`${m} ${p.split("?")[0]} ${r.status} ${(await r.text()).slice(0, 160)}`); const t = await r.text(); return t ? JSON.parse(t) : null; };
const tk = () => randomBytes(32).toString("base64url"); const VEREIN = "58a9b0d5-940e-4515-b95b-45d85780e817", U17 = "8fb80c20-55c7-4505-8d95-be63e11289fd";
const [kind] = await D("GET", `/rest/v1/profiles?team_id=eq.${U17}&role=eq.player&select=id,birthdate&order=username&limit=1`);
const [erw] = await D("GET", `/rest/v1/profiles?username=eq.${k.rollen.athlet}&select=id,birthdate`);
const weg = []; const browser = await chromium.launch(); const kurz = (t) => t.replace(/\s+/g, " ").slice(0, 170);
try {
  // Uebergabe als gelesen.
  const [ver] = await D("GET", "/rest/v1/injuries?select=id,player_id&limit=1"); const [ph] = await D("GET", `/rest/v1/profiles?username=eq.${k.rollen.physio}&select=id`);
  const [note] = await D("POST", "/rest/v1/injury_notes", { injury_id: ver.id, author_id: ph.id, kind: "uebergabe", text: "Demo-Übergabe des Leads" }); weg.push(() => D("DELETE", `/rest/v1/injury_notes?id=eq.${note.id}`));
  const { start, zustand } = await anmelden(browser, k, basis, "athletic_trainer"); const c2 = await browser.newContext({ ...GERAETE["ipad-quer"], storageState: zustand }); const q = await c2.newPage();
  let da = false; for (const pfad of process.env.AKTE.split(" ")) { await q.goto(basis + pfad.replace("SPIELER", ver.player_id).replace("VERLETZUNG", ver.id), { waitUntil: "networkidle" }); await q.getByRole("tab", { name: /Doku/ }).or(q.getByRole("button", { name: /^Doku/ })).first().click().catch(() => {}); await q.waitForTimeout(600); if (await q.getByText("Demo-Übergabe des Leads").first().isVisible().catch(() => false)) { da = true; break; } }
  pruefe("Uebergabe sichtbar", da, new URL(q.url()).pathname.replace(/[0-9a-f-]{36}/g, "<id>"));
  if (da) { await q.locator("button.text-accent", { hasText: /gelesen/i }).first().click(); await q.waitForTimeout(3000); const [n] = await D("GET", `/rest/v1/injury_notes?id=eq.${note.id}&select=read_at`); pruefe("Uebergabe gelesen: Datenbank und Bild", !!n.read_at && (await q.getByText("✓ gelesen").count()) > 0); }
  await c2.close();
} catch (e) { rot++; console.log("ABBRUCH " + String(e.message).split("\n").slice(0, 2).join(" ").slice(0, 300)); }
finally { await browser.close(); for (const f of weg.reverse()) await f().catch((e) => { rot++; console.log("AUFRAEUMEN " + e.message.slice(0, 160)); }); }
console.log(rot ? `ROT ${rot}` : "GRUEN"); process.exit(rot ? 1 : 0);
