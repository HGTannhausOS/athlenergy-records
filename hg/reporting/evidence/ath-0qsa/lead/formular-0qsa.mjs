// Lead-Pruefung ath-0qsa: Passwort-Formular im Browser. Nur lokal, nur Demo-Konten. Gibt nie ein Passwort aus.
import { randomBytes } from "node:crypto";
const Q = "/Users/lukaslue/orca/workspaces/athlenergy/ath-0qsa-anmeldung-konto";
const { chromium } = await import(`${Q}/node_modules/playwright/index.mjs`);
const { konten, anmelden, nurLokal } = await import(`${Q}/scripts/ui/sitzung.mjs`);
const { GERAETE } = await import(`${Q}/scripts/ui/pruefungen.mjs`);
const basis = "http://localhost:3133"; nurLokal(basis);
const API = process.env.NEXT_PUBLIC_SUPABASE_URL, KEY = process.env.SUPABASE_SERVICE_ROLE_KEY; nurLokal(API);
const k = konten(); const handy = GERAETE[Object.keys(GERAETE).find((g) => /iphone|handy/i.test(g))];
let rot = 0; const pruefe = (n, ok, zusatz = "") => { if (!ok) rot++; console.log(`${ok ? "ok  " : "ROT "} ${n}${zusatz ? " – " + zusatz : ""}`); };
const dienst = async (m, p, b) => { const r = await fetch(API + p, { method: m, headers: { apikey: KEY, Authorization: `Bearer ${KEY}`, "Content-Type": "application/json", Prefer: "return=representation" }, body: b && JSON.stringify(b) }); if (!r.ok) throw new Error(`${m} ${p.split("?")[0]} ${r.status}`); return r.json(); };
const F = "id,username,must_change_password,can_set_username,consent_accepted_at";
const lies = async (id) => (await dienst("GET", `/rest/v1/profiles?id=eq.${id}&select=${F}`))[0];
const [A] = await dienst("GET", `/rest/v1/profiles?username=eq.${k.rollen.athletin}&select=${F}`);
const [B] = await dienst("GET", `/rest/v1/profiles?username=eq.${k.rollen.athlet}&select=${F}`);
if (!A || !B) throw new Error("Demo-Konten fehlen");
const setze = (id, w) => dienst("PATCH", `/rest/v1/profiles?id=eq.${id}&select=id`, w);
const vorbereiten = () => setze(A.id, { username: A.username, must_change_password: true, can_set_username: true });
const browser = await chromium.launch();
const satz = async (p) => (await p.locator("form, main, body").first().innerText()).replace(/\s+/g, " ");
const fuelle = async (p, name, pw) => { if (name !== null) await p.locator('input[autocomplete="username"]').fill(name); await p.fill("#pw-neu", pw); await p.fill("#pw-wdh", pw); };
const neu = randomBytes(15).toString("base64url") + "-Kx7";
try {
  await vorbereiten();
  const zA = (await anmelden(browser, k, basis, "athletin")).zustand;
  const zB = (await anmelden(browser, k, basis, "athlet")).zustand;
  const auf = async () => { const c = await browser.newContext({ ...handy, storageState: zA }); const p = await c.newPage(); await p.goto(`${basis}/change-password`, { waitUntil: "networkidle" }); return [c, p]; };
  const sende = async (p) => { await p.locator('button[type="submit"]').click(); await p.waitForTimeout(3500); };

  let [c, p] = await auf();
  pruefe("Feld Benutzername da, vorbelegt", (await p.locator('input[autocomplete="username"]').inputValue()) === A.username);
  await fuelle(p, "kiesel", "kieselstein7"); const regeln = (await p.locator("#pw-regeln").innerText()).replace(/\s+/g, " ");
  await p.screenshot({ path: `${process.env.AUS}/formular-name-im-passwort.png`, fullPage: true });
  await sende(p); pruefe("1 Passwort aus neuem Namen: Absage im Browser", /nicht aus deinem Namen/.test(await satz(p)), regeln);
  let a = await lies(A.id); pruefe("1 nichts gespeichert", a.username === A.username && a.can_set_username && a.must_change_password);

  await c.clearCookies(); await c.addCookies(zB.cookies);
  await fuelle(p, "kiesel", neu); await sende(p);
  pruefe("2 anderes Konto angemeldet: Absage", /anderes Konto/.test(await satz(p)));
  a = await lies(A.id); let b = await lies(B.id);
  pruefe("2 A und B unveraendert", a.username === A.username && a.must_change_password && JSON.stringify(b) === JSON.stringify(B));
  pruefe("2 B meldet sich mit altem Passwort an", !!(await anmelden(browser, k, basis, "athlet")).start);
  await c.close();

  [c, p] = await auf();
  const name3 = "kiesel" + randomBytes(3).toString("hex");
  await fuelle(p, name3, k.spielerPasswort); await sende(p);
  const s1 = await satz(p); a = await lies(A.id);
  const teil = a.username === name3 && a.must_change_password;
  console.log(`     Teilerfolg erreicht: ${teil}; bisheriges Passwort abgelehnt: ${/bisherig/i.test(s1)}`);
  if (teil) { pruefe("3 Namensfeld gesperrt, zeigt den gespeicherten Namen", (await p.locator('input[autocomplete="username"]').inputValue()) === name3 && await p.locator('input[autocomplete="username"]').evaluate((e) => e.readOnly));
    await sende(p); pruefe("3 zweites Absenden: nicht mehr 'nicht erlaubt'", !/nicht erlaubt/.test(await satz(p))); }
  await fuelle(p, null, neu); await p.locator('button[type="submit"]').click();
  await p.waitForURL((u) => u.pathname.startsWith("/training"), { timeout: 45000 }).catch(() => {});
  pruefe("4 gueltiges Passwort: weiter bis zur Startseite", new URL(p.url()).pathname.startsWith("/training"), new URL(p.url()).pathname);
  a = await lies(A.id); pruefe("4 Merker aus", a.must_change_password === false);
  await c.close();
} catch (e) { rot++; console.log("ABBRUCH " + String(e.message).split("\n")[0].slice(0, 200)); }
finally {
  await browser.close();
  // Auch die Anmeldeadresse: setOwnUsername aendert sie mit (am 30.12. zuerst vergessen, A kam nicht mehr hinein).
  await dienst("PUT", `/auth/v1/admin/users/${A.id}`, { password: k.spielerPasswort, email: `${A.username}@athletik.local`, email_confirm: true });
  const { id, ...alt } = A; await setze(A.id, alt);
  console.log("wiederhergestellt:", JSON.stringify(await lies(A.id)) === JSON.stringify(A), JSON.stringify(await lies(B.id)) === JSON.stringify(B));
}
console.log(rot ? `ROT ${rot}` : "GRUEN"); process.exit(rot ? 1 : 0);
