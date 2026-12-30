// Lead-Pruefung ath-03c: Einwilligung ueber den Link, Widerruf, Uebergabe, Konto ohne Profil. Nur lokal, nur Demo, raeumt auf.
import { randomBytes } from "node:crypto";
const W = "/Users/lukaslue/orca/workspaces/athlenergy/ath-03c-meldungen";
const { chromium } = await import(`${W}/node_modules/playwright/index.mjs`);
const { konten, anmelden, nurLokal } = await import(`/Users/lukaslue/orca/workspaces/athlenergy/ath-hskc-offene-saetze/scripts/ui/sitzung.mjs`);
const { GERAETE } = await import(`${W}/scripts/ui/pruefungen.mjs`);
const basis = "http://localhost:3135"; nurLokal(basis);
const API = process.env.NEXT_PUBLIC_SUPABASE_URL, KEY = process.env.SUPABASE_SERVICE_ROLE_KEY; nurLokal(API);
const k = konten(); const handy = GERAETE[Object.keys(GERAETE).find((g) => /iphone|handy/i.test(g))];
let rot = 0; const pruefe = (n, ok, z = "") => { if (!ok) rot++; console.log(`${ok ? "ok  " : "ROT "} ${n}${z ? " – " + z : ""}`); };
const D = async (m, p, b) => { const r = await fetch(API + p, { method: m, headers: { apikey: KEY, Authorization: `Bearer ${KEY}`, "Content-Type": "application/json", Prefer: "return=representation" }, body: b && JSON.stringify(b) }); if (!r.ok) throw new Error(`${m} ${p.split("?")[0]} ${r.status} ${(await r.text()).slice(0, 160)}`); const t = await r.text(); return t ? JSON.parse(t) : null; };
const tk = () => randomBytes(32).toString("base64url"); const VEREIN = "58a9b0d5-940e-4515-b95b-45d85780e817", U17 = "8fb80c20-55c7-4505-8d95-be63e11289fd";
const [kind] = await D("GET", `/rest/v1/profiles?team_id=eq.${U17}&role=eq.player&select=id,birthdate&order=username&limit=1`);
const [erw] = await D("GET", `/rest/v1/profiles?username=eq.${k.rollen.athlet}&select=id,birthdate`);
const weg = []; const browser = await chromium.launch(); const kurz = (t) => t.replace(/\s+/g, " ").slice(0, 170);
try {
  await D("POST", "/rest/v1/vbg_controller_settings", { club_id: VEREIN, controller_name: "Demo-Verein", controller_address: "Demoweg 1, 12345 Demo", controller_contact: "demo@example.org", dpo_contact: "dsb@example.org", processors: "Demo-Hoster", third_country: "keine", retention: "3 Jahre", transmission_route: "verschluesselt", supervisory_authority: "Demo-Aufsicht", minor_cosign_age: 12 }); weg.push(() => D("DELETE", `/rest/v1/vbg_controller_settings?club_id=eq.${VEREIN}`));
  weg.push(() => D("PATCH", `/rest/v1/profiles?id=eq.${kind.id}`, { birthdate: kind.birthdate }), () => D("PATCH", `/rest/v1/profiles?id=eq.${erw.id}`, { birthdate: erw.birthdate }));
  await D("PATCH", `/rest/v1/profiles?id=eq.${kind.id}`, { birthdate: "2013-06-01" }); await D("PATCH", `/rest/v1/profiles?id=eq.${erw.id}`, { birthdate: "1999-06-01" });
  const ablauf = new Date(Date.now() + 864e5).toISOString();
  const lege = async (player_id, scope) => { const z = { player_id, scope, token: tk(), revoke_token: tk(), token_expires_at: ablauf }; const [r] = await D("POST", "/rest/v1/vbg_consents", z); return r; };
  weg.push(() => D("DELETE", `/rest/v1/vbg_consents?player_id=in.(${kind.id},${erw.id})`));
  const k1 = await lege(kind.id, "guardian"), e1 = await lege(erw.id, "self");
  const stand = async (id) => (await D("GET", `/rest/v1/vbg_consents?id=eq.${id}&select=status,text_id,signer_name,guardian2_name,minor_cosign_name`))[0];
  const c = await browser.newContext(handy); const p = await c.newPage();
  const unterschreibe = async (z, name, verh) => { await p.goto(`${basis}/einwilligung/${z.token}`, { waitUntil: "networkidle" }); if (!(await p.locator('input[autocomplete="name"]').count())) throw new Error(`Kein Formular auf ${new URL(p.url()).pathname.slice(0, 14)}: ${kurz(await p.locator("body").innerText())}`); await p.locator('input[autocomplete="name"]').fill(name); if (verh) await p.locator("select").selectOption({ index: 1 }); await p.locator('input[type="checkbox"]').last().check(); await p.locator("button.btn-primary").last().click(); await p.waitForTimeout(2500); return kurz(await p.locator("main, body").first().innerText()); };
  let t = await unterschreibe(k1, "Demo Eltern Eins", true); let s = await stand(k1.id);
  pruefe("13 Jahre, Verein 12: erste Unterschrift erfasst, nicht erteilt", /Unterschrift erfasst/.test(t) && s.status === "pending", t);
  await p.screenshot({ path: `${process.env.AUS}/einwilligung-1.png`, fullPage: true });
  t = await unterschreibe(k1, "Demo Eltern Zwei", true); s = await stand(k1.id);
  pruefe("zweite Unterschrift: Mitzeichnung fehlt noch, nicht erteilt", s.status === "pending" && !!s.guardian2_name, t);
  t = await unterschreibe(k1, "Demo Kind", false); s = await stand(k1.id);
  pruefe("Mitzeichnung: vollstaendig, erteilt mit Fassung", /vollständig/.test(t) && s.status === "granted" && !!s.text_id && !!s.minor_cosign_name, t);
  t = await unterschreibe(e1, "Demo Erwachsen", false); s = await stand(e1.id);
  pruefe("Erwachsen: mit einer Unterschrift erteilt", /vollständig/.test(t) && s.status === "granted" && !!s.text_id, t);
  await p.goto(`${basis}/widerruf/${k1.revoke_token}`, { waitUntil: "networkidle" }); await p.locator("button.btn-primary").click(); await p.waitForTimeout(2500);
  t = kurz(await p.locator("main, body").first().innerText()); s = await stand(k1.id); pruefe("Widerruf ueber den Link", /Widerruf erfasst/.test(t) && s.status === "revoked", t);
  // Antwort geht verloren: neuer Link, Netz beim Absenden weg.
  await D("DELETE", `/rest/v1/vbg_consents?player_id=eq.${erw.id}`); const e2 = await lege(erw.id, e1.scope);
  await p.route("**/einwilligung/**", (r) => (r.request().method() === "POST" ? r.abort() : r.continue()));
  t = await unterschreibe(e2, "Demo Erwachsen", false); t = kurz(await p.locator("p.text-red-400").first().innerText().catch(() => "")); const frei = await p.locator("button.btn-primary").last().isEnabled();
  pruefe("Antwort verloren: Ergebnis unbekannt, Knopf frei", /Ergebnis unbekannt/.test(t) && frei, t);
  await c.close();
  // Uebergabe als gelesen.
  const [ver] = await D("GET", "/rest/v1/injuries?select=id,player_id&limit=1"); const [ph] = await D("GET", `/rest/v1/profiles?username=eq.${k.rollen.physio}&select=id`);
  const [note] = await D("POST", "/rest/v1/injury_notes", { injury_id: ver.id, author_id: ph.id, kind: "uebergabe", text: "Demo-Übergabe des Leads" }); weg.push(() => D("DELETE", `/rest/v1/injury_notes?id=eq.${note.id}`));
  const { start, zustand } = await anmelden(browser, k, basis, "athletic_trainer"); const c2 = await browser.newContext({ ...GERAETE["ipad-quer"], storageState: zustand }); const q = await c2.newPage();
  let da = false; for (const pfad of process.env.AKTE.split(" ")) { await q.goto(basis + pfad.replace("SPIELER", ver.player_id).replace("VERLETZUNG", ver.id), { waitUntil: "networkidle" }); if (await q.getByText("Demo-Übergabe des Leads").first().isVisible().catch(() => false)) { da = true; break; } }
  pruefe("Uebergabe sichtbar", da, new URL(q.url()).pathname.replace(/[0-9a-f-]{36}/g, "<id>"));
  if (da) { await q.locator("button.text-accent", { hasText: /gelesen/i }).first().click(); await q.waitForTimeout(3000); const [n] = await D("GET", `/rest/v1/injury_notes?id=eq.${note.id}&select=read_at`); pruefe("Uebergabe gelesen: Datenbank und Bild", !!n.read_at && (await q.getByText("✓ gelesen").count()) > 0); }
  await c2.close();
  // Konto ohne Profilzeile.
  const adr = `lead-ohne-profil@athletik.local`, pw = randomBytes(18).toString("base64url"); const u = await D("POST", "/auth/v1/admin/users", { email: adr, password: pw, email_confirm: true }); weg.push(() => D("DELETE", `/auth/v1/admin/users/${u.id}`));
  await D("DELETE", `/rest/v1/profiles?id=eq.${u.id}`); const c3 = await browser.newContext(handy); const r = await c3.newPage(); let spruenge = 0; r.on("framenavigated", () => spruenge++);
  await r.goto(`${basis}/login`); await r.locator('input[autocomplete="username"]').fill("lead-ohne-profil"); await r.locator('input[autocomplete="current-password"]').fill(pw); await r.locator('button[type="submit"]').click(); await r.waitForTimeout(6000);
  await r.goto(`${basis}/`, { waitUntil: "networkidle" }).catch(() => {}); t = kurz(await r.locator("body").innerText()); pruefe("Konto ohne Profil: Kein Zugang mit Abmelden, keine Schleife", new URL(r.url()).pathname === "/expired" && /Abmelden/.test(t), `${new URL(r.url()).pathname}, ${spruenge} Seitenwechsel: ${t}`);
  await c3.close();
  for (const rolle of ["admin", "trainer", "physio", "athletin"]) console.log(`ok   Start ${rolle}: ${(await anmelden(browser, k, basis, rolle)).start}`); console.log(`ok   Start athletic_trainer: ${start}`);
} catch (e) { rot++; console.log("ABBRUCH " + String(e.message).split("\n").slice(0, 2).join(" ").slice(0, 300)); }
finally { await browser.close(); for (const f of weg.reverse()) await f().catch((e) => { rot++; console.log("AUFRAEUMEN " + e.message.slice(0, 160)); }); }
console.log(rot ? `ROT ${rot}` : "GRUEN"); process.exit(rot ? 1 : 0);
