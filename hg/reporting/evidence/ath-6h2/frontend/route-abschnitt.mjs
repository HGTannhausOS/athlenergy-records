// ============================================================
// 4. DIE ROUTE
// ============================================================
// Die Route ruft die echte Regel `lib/auth/geraetAbmelden` (nicht ersetzt), `next/server`,
// `next/headers` und der Supabase-Client sind Ersatz. `signOut` schreibt auf Wunsch selbst
// in den Cookie-Speicher (wie auth-js, wenn es vor dem Scheitern erneuert).
const LOKAL = "http://127.0.0.1:55321";
const QUELLE_ROUTE = readFileSync(ROUTE, "utf8");
const FRIST_ROUTE = Number(/SIGNOUT_FRIST_MS\s*=\s*([\d_]+)/.exec(QUELLE_ROUTE)?.[1]?.replace(/_/g, "") ?? NaN);
const LOESCHEN = { path: "/", sameSite: "lax", httpOnly: false, maxAge: 0 };

function pruefeRoute(laden) {
  return async (chk) => {
    const gesetzt = []; // je Aufruf neu
    let store = null;
    const stand = { signOut: async () => ({ error: null }), aufrufe: 0, namen: [], url: LOKAL };
    const neuerSpeicher = (namen) => {
      const s = {
        liste: namen.map((name) => ({ name, value: "x" })),
        sets: [],
        getAll() { return this.liste.map((c) => ({ ...c })); },
        set(name, value, optionen) {
          this.sets.push({ name, value, optionen });
          const i = this.liste.findIndex((c) => c.name === name);
          if (i >= 0) this.liste[i] = { name, value }; else this.liste.push({ name, value });
        },
        /** Was die ROUTE zum Loeschen gesetzt hat (value ""), nicht, was signOut() schrieb. */
        geloescht() { return this.sets.filter((x) => x.value === "").map((x) => x.name); },
      };
      return s;
    };
    const origLoad = Module._load;
    Module._load = function (request, ...rest) {
      if (request === "next/server")
        return {
          NextResponse: {
            redirect: (url, init) => { const u = new URL(String(url)); return { art: "weiter", ziel: u.pathname + u.search, status: init?.status ?? 307 }; },
            json: (body, init) => ({ art: "json", body, status: init?.status ?? 200, kopf: init?.headers }),
          },
        };
      if (request === "next/headers") return { cookies: () => store };
      if (request === "@/lib/supabase/server")
        return { createClient: () => ({ auth: { signOut: async () => (stand.aufrufe++, stand.signOut(store)) } }) };
      return origLoad.call(this, request, ...rest);
    };
    // Die Frist der Route (5 s) laeuft im Test in 40 ms; jede andere Wartezeit bleibt, wie sie ist.
    const echterZeitgeber = globalThis.setTimeout;
    globalThis.setTimeout = (fn, ms, ...a) => echterZeitgeber(fn, ms === FRIST_ROUTE ? 40 : ms, ...a);
    const unbehandelt = [];
    const merke = (e) => unbehandelt.push(String(e?.message ?? e));
    process.on("unhandledRejection", merke);
    const envAlt = process.env.NEXT_PUBLIC_SUPABASE_URL;
    try {
      const R = laden();
      const anfrage = (accept, cookieKopf = "") => ({
        url: "https://app.test/auth/signout",
        headers: { get: (k) => (k.toLowerCase() === "accept" ? (accept ?? null) : k.toLowerCase() === "cookie" ? cookieKopf : null) },
      });
      /** Ein Aufruf: frischer Speicher, die Antwort (oder „haengt“ nach 2 s). */
      const rufe = async ({ accept = "application/json", namen = [], kopf = "", signOut, url = LOKAL }) => {
        store = neuerSpeicher(namen);
        stand.signOut = signOut ?? (async () => ({ error: null }));
        stand.aufrufe = 0;
        if (url === undefined) delete process.env.NEXT_PUBLIC_SUPABASE_URL; else process.env.NEXT_PUBLIC_SUPABASE_URL = url;
        const r = await Promise.race([R.POST(anfrage(accept, kopf)), warte(2000).then(() => ({ art: "haengt" }))]);
        return { r, store, aufrufe: stand.aufrufe };
      };
      const JSON_ = "application/json";
      const FORM = "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8";
      const ANMELDE = ["sb-127-auth-token", "theme"];
      const AB = require(ABLAUF);

      chk("nur POST (kein GET, kein PUT …)", Object.keys(R).sort(), ["POST"]);
      chk("die Frist der Route ist 5 s (Annahme, deutlich unter den 30 s der Seite; mit den 3 s der Middleware rund 8 s)", FRIST_ROUTE, 5000);
      chk("die Anmeldeseite, auf die die Route leitet, ist dieselbe, auf die die Seite navigiert", AB.ANMELDUNG_NUR_GERAET, "/login?abgemeldet=geraet");

      // ---- Erfolg: wie heute ----
      // „401 bleibt normaler Erfolg“: auth-js entfernt die Sitzung bei 401, 403 und 404 selbst und meldet
      // KEINEN Fehler (gemessen am echten auth-js: test-geraet-abmelden, Teil C). Fuer die Route ist das
      // derselbe Fall wie „kein Fehler“; ein eigener Fall mit einer Attrappe daneben waere nur ein Doppel.
      for (const [name, signOut] of [["kein Fehler von signOut()", async () => ({ error: null })]]) {
        let { r, store: s } = await rufe({ namen: ANMELDE, signOut });
        chk(`Erfolg (${name}), JSON: 200 { ok: true }, ohne nurGeraet`, [r.art, r.status, r.body], ["json", 200, { ok: true }]);
        chk(`Erfolg (${name}), JSON: nicht zwischenspeichern`, r.kopf, { "Cache-Control": "no-store" });
        chk(`Erfolg (${name}): die Route loescht nichts selbst`, s.sets, []);
        ({ r, store: s } = await rufe({ accept: FORM, namen: ANMELDE, signOut }));
        chk(`Erfolg (${name}), Formular: 303 auf /login ohne Hinweis`, [r.art, r.status, r.ziel], ["weiter", 303, "/login"]);
        chk(`Erfolg (${name}), Formular: die Route loescht nichts selbst`, s.sets, []);
      }

      // ---- Ausfall des Anmeldedienstes: Fehler, Wurf, Haengen sind derselbe Fall ----
      const ausfaelle = [
        ["Fehler von signOut()", async () => ({ error: new Error("fetch failed") })],
        ["signOut() wirft", async () => { throw new Error("Wurf"); }],
        ["signOut() wirft ohne Fehlerobjekt", async () => { throw undefined; }],
        ["signOut() antwortet nie (Frist)", () => new Promise(() => {})],
      ];
      for (const [name, signOut] of ausfaelle) {
        let { r, store: s, aufrufe } = await rufe({ namen: ANMELDE, signOut });
        chk(`${name}: signOut() lief genau einmal`, aufrufe, 1);
        chk(`${name}, JSON: 200 { ok: true, nurGeraet: true }`, [r.art, r.status, r.body], ["json", 200, { ok: true, nurGeraet: true }]);
        chk(`${name}, JSON: nicht zwischenspeichern`, r.kopf, { "Cache-Control": "no-store" });
        chk(`${name}: genau das Anmelde-Cookie wird geloescht, das Theme-Cookie bleibt`, s.geloescht(), ["sb-127-auth-token"]);
        chk(`${name}: mit den Angaben der Regel (Path=/, keine Domain, Max-Age=0) und leerem Wert`, s.sets.map((x) => [x.value, x.optionen]), [["", LOESCHEN]]);
        ({ r, store: s } = await rufe({ accept: FORM, namen: ANMELDE, signOut }));
        chk(`${name}, Formular: 303 auf /login?abgemeldet=geraet`, [r.art, r.status, r.ziel], ["weiter", 303, "/login?abgemeldet=geraet"]);
        chk(`${name}, Formular: das Anmelde-Cookie wird geloescht, das andere bleibt`, s.geloescht(), ["sb-127-auth-token"]);
        for (const accept of [undefined, "*/*"]) {
          ({ r } = await rufe({ accept, namen: ANMELDE, signOut }));
          chk(`${name}, Accept ${accept ?? "fehlt"}: wie das Formular`, [r.art, r.status, r.ziel], ["weiter", 303, "/login?abgemeldet=geraet"]);
        }
      }

      // ---- mehrere Teile, fremde Cookies bleiben ----
      {
        const namen = [
          "sb-127-auth-token.0", "sb-127-auth-token.1", "sb-127-auth-token.2", "sb-127-auth-token-code-verifier",
          "theme", "sb-andere-auth-token", "sb-127-auth-token.01", "sb-127-auth-tokenx", "sb-127-auth-token-code-verifier.x", "x-sb-127-auth-token",
        ];
        const { r, store: s } = await rufe({ namen, signOut: async () => ({ error: new Error("503") }) });
        chk("mehrere Teile: alle vier Anmelde-Cookies weg, in der Reihenfolge der Anfrage", s.geloescht(), ["sb-127-auth-token.0", "sb-127-auth-token.1", "sb-127-auth-token.2", "sb-127-auth-token-code-verifier"]);
        chk("…fremde und aehnliche Namen (anderes Projekt, .01, Anhang, Vorsatz, Theme) bleiben", s.liste.filter((c) => c.value !== "").map((c) => c.name).sort(), ["sb-127-auth-token-code-verifier.x", "sb-127-auth-token.01", "sb-127-auth-tokenx", "sb-andere-auth-token", "theme", "x-sb-127-auth-token"].sort());
        chk("…und die Antwort meldet nurGeraet", r.body, { ok: true, nurGeraet: true });
      }

      // ---- Namen, die erst Middleware oder signOut() gesetzt haben (Planpruefung c1-2) ----
      {
        // Die Anfrage brachte nur das alte, ungeteilte Cookie mit. Die Middleware hat erneuert und in Teile
        // aufgeteilt (`.0` steht im Speicher, nicht im Kopf der Anfrage); signOut() schrieb vor dem Scheitern
        // noch `.1`. Wer nur den Kopf der Anfrage liest, laesst beide stehen.
        const signOut = async (s) => { s.set("sb-127-auth-token.1", "neu", { path: "/" }); return { error: new Error("fetch failed") }; };
        const { r, store: s } = await rufe({ namen: ["sb-127-auth-token", "sb-127-auth-token.0", "theme"], kopf: "sb-127-auth-token=alt; theme=x", signOut });
        chk("Middleware- und signOut()-Namen: auch `.0` (Middleware) und `.1` (signOut) werden geloescht", s.geloescht().sort(), ["sb-127-auth-token", "sb-127-auth-token.0", "sb-127-auth-token.1"]);
        chk("…das Loeschen kommt NACH dem Schreiben von signOut() (gleicher Name, spaeter gesetzt, gewinnt)", s.sets.findIndex((x) => x.name === "sb-127-auth-token.1" && x.value === "neu") < s.sets.findIndex((x) => x.name === "sb-127-auth-token.1" && x.value === ""), true);
        chk("…und die Antwort meldet nurGeraet", r.body, { ok: true, nurGeraet: true });
      }

      // ---- Ausfall ohne Anmelde-Cookie: leere Liste ist kein Fehler ----
      {
        const { r, store: s } = await rufe({ namen: ["theme"], signOut: async () => ({ error: new Error("fetch failed") }) });
        chk("kein Anmelde-Cookie da: nichts zu loeschen, nurGeraet", [r.status, r.body, s.sets], [200, { ok: true, nurGeraet: true }, []]);
      }

      // ---- Adresse des Dienstes unbrauchbar: der Schluessel ist unbekannt, kein „abgemeldet“ ----
      for (const url of [undefined, "", "ftp://127.0.0.1", "kaputt"]) {
        let { r, store: s } = await rufe({ namen: ANMELDE, signOut: async () => ({ error: new Error("fetch failed") }), url });
        chk(`Adresse ${JSON.stringify(url)}, JSON: 502 { ok: false }, wie vor ath-6h2`, [r.art, r.status, r.body], ["json", 502, { ok: false }]);
        chk(`Adresse ${JSON.stringify(url)}: nichts geloescht`, s.sets, []);
        ({ r, store: s } = await rufe({ accept: FORM, namen: ANMELDE, signOut: async () => ({ error: new Error("fetch failed") }), url }));
        chk(`Adresse ${JSON.stringify(url)}, Formular: 303 auf /login ohne Hinweis`, [r.art, r.status, r.ziel], ["weiter", 303, "/login"]);
        chk(`Adresse ${JSON.stringify(url)}, Formular: nichts geloescht`, s.sets, []);
      }

      // ---- ein spaetes Ende von signOut() nach der Frist ----
      {
        const vorher = unbehandelt.length;
        const spaetWurf = async () => { await warte(150); throw new Error("zu spaet"); };
        const { r, store: s } = await rufe({ namen: ANMELDE, signOut: spaetWurf });
        chk("Wurf erst nach der Frist: die Antwort kam schon (nurGeraet)", [r.status, r.body], [200, { ok: true, nurGeraet: true }]);
        const gesehen = s.sets.length;
        const spaetOk = await rufe({ namen: ANMELDE, signOut: async () => { await warte(150); return { error: null }; } });
        chk("Erfolg erst nach der Frist: die Antwort bleibt nurGeraet (entschieden war es bei der Frist)", spaetOk.r.body, { ok: true, nurGeraet: true });
        await warte(300);
        chk("…das spaete Ende wirft nichts Ungefangenes", unbehandelt.slice(vorher), []);
        chk("…und die Route setzt danach nichts mehr", s.sets.length, gesehen);
      }
    } finally {
      Module._load = origLoad;
      globalThis.setTimeout = echterZeitgeber;
      process.off("unhandledRejection", merke);
      if (envAlt === undefined) delete process.env.NEXT_PUBLIC_SUPABASE_URL; else process.env.NEXT_PUBLIC_SUPABASE_URL = envAlt;
    }
  };
}
await echtAsync("Route", pruefeRoute(() => require(ROUTE)));
{
  const rt = (n, alt, neu) => gegenprobeAsync(`route: ${n}`, pruefeRoute(() => ladeMutiert(ROUTE, alt, neu)));
  // Bestand wie vor ath-6h2 (bleiben):
  await rt("immer JSON, auch fuer das Formular", `(request.headers.get("accept") ?? "").includes("application/json")`, "true");
  await rt("nie JSON", `(request.headers.get("accept") ?? "").includes("application/json")`, "false");
  await rt("das Formular bekommt 307 statt 303", "{ status: 303 }", "{ status: 307 }");
  await rt("auch GET meldet ab", "export async function POST(", "export async function GET(request: Request) { return POST(request); }\nexport async function POST(");
  // Neu (ath-6h2):
  await rt("ein Fehler von signOut() gilt als Erfolg", `return error === null ? "ok" : "ausfall";`, `return "ok";`);
  await rt("ein Wurf von signOut() gilt als Erfolg", `} catch {\n      return "ausfall";\n    }`, `} catch {\n      return "ok";\n    }`);
  await rt("ein Wurf von signOut() wird nicht gefangen (auch nicht nach der Frist)", `} catch {\n      return "ausfall";\n    }`, "} finally {\n      void 0;\n    }");
  await rt("keine Frist: die Route wartet auf signOut()", "return await Promise.race([lauf, frist]);", "return await lauf;");
  await rt("die Frist zaehlt als Erfolg", `fertig("ausfall")`, `fertig("ok")`);
  await rt("die Frist ist zu lang (60 s)", "SIGNOUT_FRIST_MS = 5_000", "SIGNOUT_FRIST_MS = 60_000");
  await rt("nurGeraet gemeldet, ohne zu loeschen", "for (const c of loeschen) speicher.set(c.name, c.value, c.options);", "void loeschen;");
  await rt("nur der erste Teil wird geloescht", "for (const c of loeschen) speicher.set(", "for (const c of loeschen.slice(0, 1)) speicher.set(");
  await rt("Loeschen ohne die Angaben der Regel (Pfad fehlt)", "speicher.set(c.name, c.value, c.options)", "speicher.set(c.name, c.value, {})");
  await rt("die Namen stehen nur im Kopf der Anfrage", "speicher.getAll().map((c) => c.name)", `(request.headers.get("cookie") ?? "").split(";").map((s) => s.split("=")[0].trim()).filter(Boolean)`);
  await rt("die Namen werden vor signOut() gelesen (Middleware ja, signOut() nicht)",
    ["if ((await abmelden()) === \"ok\") {", "speicher.getAll().map((c) => c.name)"],
    ["const vorab = cookies().getAll().map((c) => c.name);\n  if ((await abmelden()) === \"ok\") {", "vorab"]);
  await rt("JSON ohne nurGeraet", "antwort({ ok: true, nurGeraet: true }, 200)", "antwort({ ok: true }, 200)");
  await rt("Formular ohne Hinweis", `zurAnmeldung("/login?abgemeldet=geraet")`, `zurAnmeldung("/login")`);
  await rt("Formular nach normalem Abmelden mit Hinweis", `alsJson ? antwort({ ok: true }, 200) : zurAnmeldung("/login")`, `alsJson ? antwort({ ok: true }, 200) : zurAnmeldung("/login?abgemeldet=geraet")`);
  await rt("unbekannter Schluessel: die Route meldet trotzdem ab", "if (loeschen === null) {\n    return alsJson ? antwort({ ok: false }, 502) : zurAnmeldung(\"/login\");\n  }\n  for (const c of loeschen)", "for (const c of loeschen ?? [])");
  await rt("unbekannter Schluessel: ohne Fehlerstatus", "antwort({ ok: false }, 502)", "antwort({ ok: false }, 200)");
  await rt("kein Cache-Verbot", `{ "Cache-Control": "no-store" }`, "{}");
}
