// Eigene Sicht von frontend 2 (kein Nachweis): Hinweis der Anmeldeseite nur ohne Anmelde-Cookie.
// Synthetisches Cookie, KEIN echter Anmeldedienst; die App spricht mit einem geschlossenen Port (127.0.0.1:55399).
const { createRequire } = require("node:module");
const req = createRequire("/Users/lukaslue/orca/workspaces/athlenergy/ath-6h2-geraet-abmelden/package.json");
const { chromium } = req("playwright");
const BASIS = "http://localhost:3112";
const HINWEIS = "Auf diesem Gerät bist du abgemeldet";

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
const hinweis = async (seite) => (await seite.content()).includes(HINWEIS);

(async () => {
  const browser = await chromium.launch();
  const log = (...a) => console.log(...a);
  for (const js of [true, false]) {
    // 1. Anmelde-Cookie da, jemand oeffnet /login?abgemeldet=geraet von Hand: kein Hinweis.
    {
      const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, javaScriptEnabled: js });
      await ctx.addCookies([cookie(NAME, wert)]);
      const seite = await ctx.newPage();
      const t0 = Date.now();
      await seite.goto(`${BASIS}/login?abgemeldet=geraet`, { timeout: 180000, waitUntil: "load" });
      log(`1 js=${js} mit Cookie, /login?abgemeldet=geraet: URL=${seite.url()} Hinweis=${await hinweis(seite)} (${Date.now() - t0} ms)`);
      await ctx.close();
    }
    // 2. Ohne Cookie: Hinweis da.
    {
      const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, javaScriptEnabled: js });
      const seite = await ctx.newPage();
      await seite.goto(`${BASIS}/login?abgemeldet=geraet`, { timeout: 180000, waitUntil: "load" });
      log(`2 js=${js} ohne Cookie, /login?abgemeldet=geraet: Hinweis=${await hinweis(seite)}`);
      await seite.goto(`${BASIS}/login`, { timeout: 180000, waitUntil: "load" });
      log(`2 js=${js} ohne Cookie, /login: Hinweis=${await hinweis(seite)}`);
      await ctx.close();
    }
    // 3. Abmelden bei Ausfall, danach die Seite, auf die geleitet wird.
    {
      const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, javaScriptEnabled: js });
      await ctx.addCookies([cookie(NAME, wert), cookie("fremd", "bleibt")]);
      const seite = await ctx.newPage();
      if (js) {
        await seite.goto(`${BASIS}/login`, { timeout: 180000, waitUntil: "load" }).catch(() => {});
        // Weg des Abmelden-Bauteils: fetch (JSON), dann window.location.assign.
        const r = await seite.evaluate(async () => {
          const res = await fetch("/auth/signout", { method: "POST", headers: { Accept: "application/json" }, credentials: "same-origin" });
          return { status: res.status, body: await res.json().catch(() => null) };
        });
        log(`3 js=true JSON: ${JSON.stringify(r)}; Cookies danach: ${JSON.stringify(await namen(ctx))}`);
        await seite.evaluate(() => window.location.assign("/login?abgemeldet=geraet"));
        await seite.waitForURL(/\/login\?abgemeldet=geraet/, { timeout: 60000 });
        await seite.waitForLoadState("load");
        log(`3 js=true danach: URL=${seite.url()} Hinweis=${await hinweis(seite)}`);
      } else {
        // Ohne JavaScript: das Formular schickt nativ; hier als Anfrage mit Accept: text/html, dem 303 wird von Hand gefolgt (gleicher Cookie-Speicher).
        const res = await ctx.request.post(`${BASIS}/auth/signout`, { headers: { Accept: "text/html,application/xhtml+xml" }, maxRedirects: 0, timeout: 60000 });
        log(`3 js=false Formular: ${res.status()} Location=${res.headers()["location"]}; Cookies danach: ${JSON.stringify(await namen(ctx))}`);
        await seite.goto(res.headers()["location"], { timeout: 180000, waitUntil: "load" });
        log(`3 js=false danach: URL=${seite.url()} Hinweis=${await hinweis(seite)}`);
      }
      await ctx.close();
    }
  }
  // 4. Natives Formular im Browser (mit JavaScript, aber ohne Fetch): der Browser folgt dem 303 selbst.
  {
    const ctx = await browser.newContext({ viewport: { width: 393, height: 852 } });
    await ctx.addCookies([cookie(NAME, wert)]);
    const seite = await ctx.newPage();
    await seite.goto(`${BASIS}/login`, { timeout: 180000, waitUntil: "load" }).catch(() => {});
    await seite.evaluate(() => {
      const f = document.createElement("form");
      f.method = "post"; f.action = "/auth/signout";
      document.body.appendChild(f);
      f.submit();
    });
    await seite.waitForURL(/\/login\?abgemeldet=geraet/, { timeout: 60000 });
    await seite.waitForLoadState("load");
    log(`4 natives Formular: URL=${seite.url()} Hinweis=${await hinweis(seite)}; Cookies: ${JSON.stringify(await namen(ctx))}`);
    // Neu laden und „Zurueck“-artig erneut oeffnen: ohne Cookie bleibt der Satz (Grenze: er sagt dann nur, dass das Geraet abgemeldet ist).
    await ctx.close();
  }
  await browser.close();
})().catch((e) => { console.error("FEHLER", e.message); process.exit(1); });
