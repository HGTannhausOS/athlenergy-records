// Eigene Sicht von frontend 1 (kein Nachweis): synthetisches Sitzungs-Cookie, KEIN echter Anmeldedienst.
// Die App laeuft mit NEXT_PUBLIC_SUPABASE_URL = http://127.0.0.1:55399 (geschlossener Port, gleicher Host).
const { createRequire } = require("node:module");
const req = createRequire("/Users/lukaslue/orca/workspaces/athlenergy/ath-6h2-geraet-abmelden/package.json");
const { chromium } = req("playwright");
const BASIS = "http://localhost:3112";
const OUT = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-6h2-geraet-abmelden/frontend";

const b64 = (o) => Buffer.from(typeof o === "string" ? o : JSON.stringify(o)).toString("base64url");
const jetzt = Math.floor(Date.now() / 1000);
const jwt = [b64({ alg: "ES256", typ: "JWT", kid: "x" }), b64({ sub: "00000000-0000-0000-0000-000000000000", role: "authenticated", aud: "authenticated", exp: jetzt + 3600 }), "AAAA"].join(".");
const sitzung = {
  access_token: jwt, token_type: "bearer", expires_in: 3600, expires_at: jetzt + 3600, refresh_token: "synthetisch",
  user: { id: "00000000-0000-0000-0000-000000000000", aud: "authenticated", role: "authenticated", email: "demo@example.invalid" },
};
const NAME = "sb-127-auth-token";
const cookie = (name, value) => ({ name, value, domain: "localhost", path: "/", httpOnly: false, sameSite: "Lax" });
const wert = "base64-" + b64(sitzung);
const namen = async (ctx) => (await ctx.cookies()).map((c) => c.name).sort();

(async () => {
  const browser = await chromium.launch();
  const log = (...a) => console.log(...a);

  // A. Die Anmeldeseite, mit und ohne JavaScript.
  for (const js of [true, false]) {
    const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, javaScriptEnabled: js });
    const seite = await ctx.newPage();
    for (const q of ["?abgemeldet=geraet", "", "?abgemeldet=ja", "?abgemeldet=<b>x</b>"]) {
      await seite.goto(`${BASIS}/login${q}`, { timeout: 180000, waitUntil: "load" });
      const status = await seite.locator('[role="status"]').allTextContents();
      log(`A js=${js} /login${q}: Hinweise=${JSON.stringify(status)} Formularfelder=${await seite.locator("input").count()}`);
      if (q === "?abgemeldet=geraet") await seite.screenshot({ path: `${OUT}/login-hinweis-js${js}.png`, fullPage: true });
      if (q === "") await seite.screenshot({ path: `${OUT}/login-ohne-js${js}.png`, fullPage: true });
    }
    await ctx.close();
  }

  // B. Ausfall (App spricht mit einem geschlossenen Port), JSON-Weg wie das Abmelden-Bauteil.
  {
    const ctx = await browser.newContext({ viewport: { width: 393, height: 852 } });
    await ctx.addCookies([cookie(NAME, wert), cookie("fremd", "bleibt")]);
    const seite = await ctx.newPage();
    await seite.goto(`${BASIS}/login`, { timeout: 180000 });
    log("B vorher Cookies:", await namen(ctx));
    const t0 = Date.now();
    const r = await seite.evaluate(async () => {
      const res = await fetch("/auth/signout", { method: "POST", headers: { Accept: "application/json" }, credentials: "same-origin", redirect: "manual" });
      return { status: res.status, body: await res.json().catch(() => null) };
    });
    log("B JSON-Antwort:", JSON.stringify(r), `nach ${Date.now() - t0} ms`);
    log("B danach Cookies:", await namen(ctx));
    // Zweiter Aufruf ohne Sitzung: gewoehnlicher Erfolg wie sonst.
    const r2 = await seite.evaluate(async () => {
      const res = await fetch("/auth/signout", { method: "POST", headers: { Accept: "application/json" }, credentials: "same-origin" });
      return { status: res.status, body: await res.json().catch(() => null) };
    });
    log("B zweiter Aufruf (ohne Sitzung):", JSON.stringify(r2));
    await ctx.close();
  }

  // C. Ausfall, Formular-Weg (HTTP, ohne Weiterleitung folgen): 303, Ort, Set-Cookie.
  {
    const ctx = await browser.newContext();
    await ctx.addCookies([cookie(NAME, wert), cookie("fremd", "bleibt")]);
    const t0 = Date.now();
    const res = await ctx.request.post(`${BASIS}/auth/signout`, { headers: { Accept: "text/html,application/xhtml+xml" }, maxRedirects: 0 });
    log("C Formular:", res.status(), "Location:", res.headers()["location"], `nach ${Date.now() - t0} ms`);
    const sc = res.headersArray().filter((h) => h.name.toLowerCase() === "set-cookie").map((h) => h.value.replace(/=[^;]*/, "=…"));
    log("C Set-Cookie:", JSON.stringify(sc));
    log("C danach Cookies:", await namen(ctx));
    // Und danach ohne JavaScript auf die Anmeldeseite, wie der Browser dem 303 folgt.
    await ctx.close();
  }

  // D. Ohne Anmelde-Cookie, Formular: nichts zu loeschen (leere Liste).
  {
    const ctx = await browser.newContext();
    const res = await ctx.request.post(`${BASIS}/auth/signout`, { headers: { Accept: "text/html" }, maxRedirects: 0 });
    log("D ohne Cookie, Formular:", res.status(), res.headers()["location"]);
    await ctx.close();
  }
  await browser.close();
})().catch((e) => { console.error("FEHLER", e.message); process.exit(1); });
