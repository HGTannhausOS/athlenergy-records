// ath-wam im Browser: deaktiviertes Konto. Nur ueber scripts/stack-env.sh, nur lokal.  [NUR=1,2] node w1.mjs <worktree mit konten> <scratch> <port>
// Benutzt die Demokonten und stellt sie am Ende wieder her (aktiv, nicht gesperrt), ebenso das Ausfuehrrecht aus Fall 6.
import { createRequire } from "node:module"; import { pathToFileURL } from "node:url"; import { execFileSync } from "node:child_process";
const [, , W, S, PORT] = process.argv, basis = `http://localhost:${PORT}`, rq = createRequire(W + "/package.json");
const { chromium } = rq("playwright"), { createClient } = rq("@supabase/supabase-js");
const { anmelden, konten, entdecken } = await import(pathToFileURL(W + "/scripts/ui/sitzung.mjs"));
const U = process.env.SUPABASE_URL || process.env.NEXT_PUBLIC_SUPABASE_URL || "";
if (!/^http:\/\/(127\.0\.0\.1|localhost)(:\d+)?\/?$/.test(U)) { console.log("nur lokal"); process.exit(2); }
const dienst = createClient(U, process.env.SUPABASE_SERVICE_ROLE_KEY, { auth: { persistSession: false, autoRefreshToken: false } });
const sql = q => execFileSync("docker", ["exec", "supabase_db_athlenergy", "psql", "-U", "postgres", "-qAt", "-F", "/", "-v", "ON_ERROR_STOP=1", "-c", q]).toString().trim();
let rot = 0; const soll = (n, ist, s) => { const ok = String(ist) === String(s); if (!ok) rot++; console.log(`   ${ok ? "ok " : "ROT"} ${n}: ${ist}${ok ? "" : ` (soll ${s})`}`); };
const k = konten(), b = await chromium.launch(), rollen = Object.keys(k.rollen), st = {}, start = {};
const id = r => sql(`select id from profiles where username='${k.rollen[r]}'`);
const schalte = async (r, aktiv) => { const { error } = await dienst.auth.admin.updateUserById(id(r), { ban_duration: aktiv ? "none" : "876000h" }); if (error) throw new Error("Sperre " + r); sql(`update profiles set active=${aktiv} where id='${id(r)}'`); };
const seite = async (r, u) => { const c = await b.newContext({ viewport: /athlet/.test(r) && r !== "athletic_trainer" ? { width: 393, height: 852 } : { width: 1180, height: 820 }, storageState: st[r] }); c.setDefaultTimeout(9000); const p = await c.newPage(); p.wege = []; p.on("framenavigated", f => { if (f === p.mainFrame()) p.wege.push(new URL(f.url()).pathname); }); p.on("dialog", d => d.accept().catch(() => {})); if (u) p.antwort = await p.goto(basis + u, { waitUntil: "networkidle", timeout: 30000 }).catch(e => ({ fehler: e.message.slice(0, 90) })); return p; };
const pfad = p => new URL(p.url()).pathname, text = async p => (await p.locator("body").innerText()).replace(/\s+/g, " ").trim();
const zugeht = async p => { await p.waitForURL(u => u.pathname === "/expired", { timeout: 9000 }).catch(() => {}); return `${pfad(p)} ${(await text(p)).includes("Kein Zugang")}`; };
let nr = 0; const nur = process.env.NUR?.split(",").map(Number);
const fall = async (t, f) => { nr++; const n = nr; if (nur && !nur.includes(n)) return; const t0 = Date.now(); console.log(`${n} ${t}`); try { await f(n); } catch (e) { rot++; console.log("   ABBRUCH " + e.message.slice(0, 350)); for (const c of b.contexts()) for (const p of c.pages()) await p.screenshot({ path: `${S}/w1-${n}.png` }).catch(() => {}); } for (const c of b.contexts()) await c.close(); console.log(`     ${Math.round((Date.now() - t0) / 1000)} s`); };
const anmeldung = async r => { try { const a = await anmelden(b, k, basis, r); st[r] = a.zustand; start[r] = a.start; return a.start; } catch (e) { return "Anmeldung abgelehnt"; } };
try {
  await Promise.all(rollen.map(anmeldung));
  console.log("Rollen: " + rollen.map(r => `${r} → ${start[r]}`).join(" · "));
  await fall("Aktive Konten aller Rollen: Startseite und drei weitere Seiten wie immer", async () => {
    await Promise.all(rollen.map(async r => { const s = await entdecken(b, basis, st[r], start[r], 4); const aus = [];
      for (const u of s) { const p = await seite(r, u); const t = await text(p); aus.push(`${u} ${p.antwort?.status?.() ?? p.antwort?.fehler}${pfad(p) === "/expired" ? " GESPERRT" : ""}${/nicht gelesen werden|schiefgegangen|Etwas ist/.test(t) ? " FEHLERSEITE" : ""}`); await p.context().close(); }
      soll(`${r}: ${aus.join(", ")}`, aus.length >= 2 && aus.every(x => / 200$/.test(x)), true); }));
  });
  await fall("Physio mit offener Akte: Admin deaktiviert, naechster Klick und eine Speicher-Aktion", async () => {
    const r = "physio", akte = sql("select '/physio/akte/'||player_id from injuries order by id limit 1");
    const a = await seite(r, akte), t = await seite(r, "/physio/tests"); soll("Akte vorher offen", pfad(a) === akte && !(await text(a)).includes("Kein Zugang"), true);
    await t.getByRole("button", { name: /Test/ }).first().click(); const n = "Probe wam " + Date.now(); await t.getByPlaceholder("z.B. Copenhagen Hold (Sek.)").fill(n);
    const ad = await seite("admin", "/admin/players"); const name = sql(`select name from profiles where id='${id(r)}'`);
    await ad.locator("div.flex.items-center.justify-between", { hasText: name }).last().getByRole("button", { name: "Deaktivieren" }).click();
    const bis = Date.now() + 9000; while (sql(`select active from profiles where id='${id(r)}'`) !== "f" && Date.now() < bis) await ad.waitForTimeout(200);
    soll("deaktiviert (App)", sql(`select active from profiles where id='${id(r)}'`), "f");
    await t.locator("button.btn-primary.w-full").last().click(); await t.waitForTimeout(3500);
    soll("Speichern schreibt nichts", sql(`select count(*) from rehab_test_defs where name='${n}'`), 0);
    console.log(`     nach dem Speichern: ${pfad(t)} · ${(await text(t)).match(/Kein Zugang|Nicht [^.]*\.|abgelaufen[^.]*\./)?.[0] ?? "keine Meldung"}`); await t.screenshot({ path: `${S}/w1-speichern.png` });
    const anfragen = []; a.on("request", q => { const u = new URL(q.url()); if (u.origin === basis && !u.pathname.startsWith("/_next/static")) anfragen.push(u.pathname); });
    await a.locator('a[href="/physio"]:visible').first().click(); await a.waitForTimeout(1500); console.log(`     erster Klick (vorgeladen): ${pfad(a)}, Anfragen an den Server: ${anfragen.length}`);
    if (pfad(a) !== "/expired") { soll("vorgeladene Seite ohne Serveranfrage", anfragen.length, 0); await a.getByText("Öffnen").first().click(); }
    soll("erster Klick mit Serveranfrage", await zugeht(a), "/expired true"); soll("keine Schleife (Wege)", a.wege.length <= 6, true); console.log("     Wege: " + a.wege.join(" → "));
    await a.getByRole("button", { name: "Abmelden" }).click(); await a.waitForURL(u => u.pathname.startsWith("/login")); soll("Abmelden", pfad(a), "/login");
    soll("neue Anmeldung", await anmeldung(r), "Anmeldung abgelehnt"); await schalte(r, true); soll("wieder aktiviert, Anmeldung", await anmeldung(r), start[r]);
  });
  await fall("Athletin: Startseite, Training, /consent, /nickname und /change-password mit deaktiviertem Konto", async () => {
    const r = "athletin", T = await seite(r, "/training"); const link = T.locator('a[href^="/training/"]:visible').first(); await schalte(r, false);
    await link.click(); soll("offenes Training, Klick", await zugeht(T), "/expired true");
    for (const u of ["/", "/training", "/login"]) { const p = await seite(r, u); soll(`${u} direkt`, await zugeht(p), "/expired true"); console.log("     Wege: " + p.wege.join(" → ")); await p.context().close(); }
    const N = await seite(r, "/nickname"); const vorher = sql(`select coalesce(nickname,'-') from profiles where id='${id(r)}'`); await N.locator("input").first().fill("probewam1"); await N.locator('button[type="submit"]').click(); await N.waitForTimeout(2500); soll("Nickname unveraendert", sql(`select coalesce(nickname,'-') from profiles where id='${id(r)}'`), vorher); console.log("     /nickname: " + ((await text(N)).match(/Dein Zugang[^]*?gespeichert\./)?.[0] ?? pfad(N)));
    const C = await seite(r, "/consent"); const ein = sql(`select consent_accepted_at from profiles where id='${id(r)}'`); if (await C.locator('input[type="checkbox"]').count()) { for (const x of await C.locator('input[type="checkbox"]').all()) await x.check(); await C.locator("button.btn-primary").last().click(); await C.waitForTimeout(3000); } soll("Einwilligung unveraendert", sql(`select consent_accepted_at from profiles where id='${id(r)}'`), ein); console.log(`     /consent: ${pfad(C)} · ${(await text(C)).match(/Dein Zugang[^]*?\.|Kein Zugang|Bitte erneut[^.]*\./)?.[0] ?? "keine Meldung"}`); await C.screenshot({ path: `${S}/w1-consent.png` });
    const P = await seite(r, "/change-password"); await P.waitForTimeout(1200); console.log(`     /change-password: ${pfad(P)} · ${(await text(P)).slice(0, 220)}`); await P.screenshot({ path: `${S}/w1-passwort.png` });
    await schalte(r, true); const D = await seite(r, "/training"); soll("wieder aktiviert, selbes Token", pfad(D), "/training");
  });
  await fall("Lesefehler (Funktion ohne Ausfuehrrecht): Fehlerseite statt Schleife", async () => {
    try { sql("revoke execute on function public.zugang_pruefen() from authenticated");
      for (const [r, u] of [["athletin", "/"], ["athletin", "/training"], ["physio", "/physio"], ["admin", "/admin"]]) { const p = await seite(r, u); const t = await text(p).catch(() => ""); soll(`${r} ${u}: bleibt stehen`, p.wege.length <= 3 && !p.antwort?.fehler, true); console.log(`     ${pfad(p)} · ${t.slice(0, 160)}`); if (u === "/training") await p.screenshot({ path: `${S}/w1-fehler.png` }); await p.context().close(); }
    } finally { sql("grant execute on function public.zugang_pruefen() to authenticated"); }
    const p = await seite("athletin", "/training"); soll("danach wieder normal", pfad(p) === "/training" && p.antwort.status() === 200, true);
  });
} finally {
  for (const r of rollen) await schalte(r, true).catch(() => { rot++; console.log("   ROT nicht wiederhergestellt: " + r); });
  sql("grant execute on function public.zugang_pruefen() to authenticated; delete from rehab_test_defs where name like 'Probe wam %'");
  soll("Demokonten aktiv", sql("select count(*) from profiles where not active"), 0);
  await b.close();
}
console.log(rot ? `${rot} ROT` : "alles wie erwartet"); process.exit(rot ? 1 : 0);
