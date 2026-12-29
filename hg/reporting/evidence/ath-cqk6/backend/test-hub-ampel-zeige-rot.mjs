// ============================================================
// ZYKLUS-AMPELN IN HUB UND MANNSCHAFT: ALLE TAGE ODER „NICHT LESBAR“
// (ath-cqk6; src/lib/cycle/freigabeServer.ts, src/lib/hub.ts,
// src/lib/hubKachel.ts)
//
// ANLASS: `freigegebeneAmpeln` las die Blutungstage aller freigegebenen
// Spielerinnen in EINER Abfrage, aufsteigend nach Datum, ohne Blaettern. Ab
// 1 000 Zeilen fehlten still die juengsten Tage. Dazu verwarf sie vier
// Lesefehler: Bei gescheiterter Verhuetungs-Abfrage bekam eine hormonell
// verhuetende Spielerin eine Ampel. Im Hub hiess ein Fehler beim Kader
// „0 Athleten, unauffaellig“, bei den Plaenen „alle ohne Plan“, beim Zyklus
// „unauffaellig“.
//
// WIE: Der ECHTE Lader und der ECHTE Hub laufen gegen eine Attrappe des
// Supabase-Clients, die wie PostgREST antwortet:
//   - ohne `range` hoechstens 1 000 Zeilen, abgeschnitten in der ANGEFRAGTEN
//     Sortierung;
//   - nur die gewaehlten Spalten;
//   - Zaehlung (`count`, `head`) und 416 fuer eine Seite hinter dem Ende;
//   - Gleichstaende in der Sortierung liefert jede zweite Seite derselben
//     Tabelle umgekehrt: Eine nicht eindeutige Sortierung verliert oder
//     verdoppelt dann Zeilen an der Seitengrenze.
// Eine Methode, die sie nicht kennt, wirft (Satz 4).
//
//   A. 1 001 Blutungstage ueber sechs Spielerinnen; der juengste Tag macht X
//      rot (ohne ihn: ok). Geprueft wird die Farbe.
//   B. Gleichstaende: 1 200 Tage dreier Spielerinnen an denselben Daten;
//      jede Zeile kommt genau einmal an.
//   C. Jede Abfrage scheitert einzeln (Fehlerantwort und Wurf, dazu eine
//      spaetere Seite): `unreadable`, kein Wurf, keine Teil-Ampel; bei den
//      Freigaben keine Abfrage ueber den Dienstzugang.
//   D. Hormonell verhuetend mit Blutungstagen, die sonst rot waeren: nie eine
//      Ampel, auch wenn nur `cycle_settings` scheitert.
//   E. Protokoll: Tabelle und festes Wort, keine Meldung, keine Kennung.
//   F. Hub-Kachel (rein): ueber alle Kombinationen der drei Luecken und der
//      bekannten Flags; ohne Fehler wie vor ath-cqk6.
//   G. Hub (echt, mit Attrappe): Kader, Plaene, Zyklus scheitern je einzeln.
//   H. Kaputte Fassungen, je rot an einer benannten Pruefung (im Speicher
//      ersetzt, eigene Kopie im Temp-Ordner): ohne Blaettern, Sortierung nur
//      nach Datum, Fehler der Verhuetung verschluckt, Fehler der Freigaben
//      gibt alle frei, Protokoll mit der Meldung, Fehler im Hub zaehlt als
//      unauffaellig, Plaene-Fehler
//      als „ohne Plan“, Kader-Fehler ungeprueft. Greift eine Ersetzung nicht
//      (Quelltext umgebaut), ist der Test rot.
//
// WAS ER NICHT SIEHT: RLS und PostgREST selbst; ob die Seiten den Zustand
// zeigen (frontend, device); `getLoadMaps` und `staffTeams` sind durch
// Attrappen ersetzt (eigene Tests), `next/headers` ebenso.
//
// Ausfuehren: node scripts/test-hub-ampel.mjs
// ============================================================

import { readFileSync, writeFileSync, mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import Module, { createRequire } from "node:module";
import ts from "/Users/lukaslue/orca/workspaces/athlenergy/ath-cqk6-hub-ampel/node_modules/typescript/lib/typescript.js";

const root = "/Users/lukaslue/orca/workspaces/athlenergy/ath-cqk6-hub-ampel";
const require = createRequire(import.meta.url);

Module._extensions[".ts"] = (m, datei) =>
  m._compile(
    ts.transpileModule(readFileSync(datei, "utf8"), {
      fileName: datei,
      compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020, esModuleInterop: true },
    }).outputText,
    datei
  );
const origResolve = Module._resolveFilename;
Module._resolveFilename = function (r, ...rest) {
  if (r.startsWith("@/")) return origResolve.call(this, join(root, "src", r.slice(2) + ".ts"), ...rest);
  return origResolve.call(this, r, ...rest);
};

// ---- Ersatz fuer Module, die eigene Clients holen oder Next brauchen ----
const umgebung = { admin: null, adminAufrufe: 0, teams: [] };
const ERSATZ = {
  "@/lib/supabase/server": {
    createClient: () => { throw new Error("Server-Client im Test nicht erlaubt"); },
    createAdminClient: () => {
      umgebung.adminAufrufe += 1;
      if (!umgebung.admin) throw new Error("kein Dienstzugang im Test");
      return umgebung.admin;
    },
  },
  "next/headers": { cookies: () => ({ get: () => undefined }) },
  "@/lib/data/teams": { staffTeams: async () => umgebung.teams },
  "@/lib/loadData": {
    getLoadMaps: async (_sb, ids) => new Map(ids.map((id) => [id, new Map()])),
  },
};
const origLoad = Module._load;
Module._load = function (r, ...rest) {
  return ERSATZ[r] ?? origLoad.call(this, r, ...rest);
};

let fail = 0, total = 0;
const check = (label, got, exp) => {
  total++;
  if (JSON.stringify(got) !== JSON.stringify(exp)) {
    fail++;
    console.error(`FAIL ${label}\n  erwartet ${JSON.stringify(exp)}  erhalten ${JSON.stringify(got)}`);
    return false;
  }
  return true;
};

// ============================================================
// DIE ATTRAPPE
// ============================================================
const PAGE = 1000;
const GEHEIM = "geheim-Meldung";
function attrappe(tabellen, opts = {}) {
  const stand = { anfragen: 0, geliefert: {}, seitenJeTabelle: {} };
  const spalten = (cols, r) => {
    if (cols.trim() === "*") return { ...r };
    const o = {};
    for (const c of cols.split(",").map((s) => s.trim())) {
      if (!/^[a-z_]+$/.test(c)) throw new Error(`Attrappe kennt die Spalte „${c}“ nicht`);
      o[c] = r[c];
    }
    return o;
  };
  class Abfrage {
    constructor(t) { this.t = t; this.f = []; this.ord = []; this.rng = null; this.cols = "*"; this.kopf = false; }
    select(cols, o) { this.cols = cols ?? "*"; if (o?.head) this.kopf = true; return this; }
    eq(k, v) { this.f.push((r) => r[k] === v); return this; }
    in(k, vs) { this.f.push((r) => vs.includes(r[k])); return this; }
    order(k, o) { this.ord.push([k, o?.ascending !== false]); return this; }
    range(a, b) { this.rng = [a, b]; return this; }
    then(ok, nein) { return this.ausfuehren().then(ok, nein); }
    async ausfuehren() {
      stand.anfragen += 1;
      const geheim = `${GEHEIM} ${opts.kennung ?? ""}`;
      if (opts.wurf?.has(this.t)) throw new Error(geheim);
      if (opts.fehler?.has(this.t)) return { data: null, count: null, error: { message: geheim, code: "XX000" } };
      let rows = (tabellen[this.t] ?? []).filter((r) => this.f.every((f) => f(r)));
      if (this.kopf) return { data: null, count: rows.length, error: null };
      // Gleichstaende: jede zweite Seite derselben Tabelle in umgekehrter
      // Grundordnung. Sortiert wird danach stabil, also bleibt bei einer
      // eindeutigen Sortierung alles gleich, bei einer nicht eindeutigen
      // nicht.
      const k = (stand.seitenJeTabelle[this.t] = (stand.seitenJeTabelle[this.t] ?? 0) + 1);
      if (k % 2 === 0) rows = rows.slice().reverse();
      if (this.ord.length > 0)
        rows = rows.slice().sort((a, b) => {
          for (const [s, auf] of this.ord) {
            if (a[s] < b[s]) return auf ? -1 : 1;
            if (a[s] > b[s]) return auf ? 1 : -1;
          }
          return 0;
        });
      if (opts.fehlerAb && opts.fehlerAb.tabelle === this.t && this.rng && this.rng[0] >= opts.fehlerAb.offset)
        return { data: null, error: { message: geheim, code: "57014" } };
      if (this.rng) {
        // Wie PostgREST: ein Bereich hinter der letzten Zeile ist 416.
        if (this.rng[0] > 0 && this.rng[0] >= rows.length)
          return { data: null, error: { message: "Requested range not satisfiable", code: "PGRST103" } };
        rows = rows.slice(this.rng[0], this.rng[1] + 1);
      }
      rows = rows.slice(0, PAGE);
      const data = rows.map((r) => spalten(this.cols, r));
      (stand.geliefert[this.t] ??= []).push(...data);
      return { data, error: null };
    }
  }
  return { from: (t) => new Abfrage(t), _stand: stand };
}

// ============================================================
// DATEN
// ============================================================
const tagNach = (basis, n) => {
  const d = new Date(`${basis}T00:00:00Z`);
  d.setUTCDate(d.getUTCDate() + n);
  return d.toISOString().slice(0, 10);
};
const STAFF = "s0000000-0000-4000-8000-0000000000aa";
const ANDERER_STAFF = "s0000000-0000-4000-8000-0000000000bb";
const id = (n) => `p0000000-0000-4000-8000-${String(n).padStart(12, "0")}`;
const X = id(1); // der juengste Tag macht sie rot
const F = [id(2), id(3), id(4), id(5)]; // Fuellung, regelmaessig
const H = id(6); // hormonell verhuetend, Tage waeren rot
const N = id(7); // weiblich, keine Freigabe
const M = id(8); // maennlich, Freigabe
const O = id(9); // Freigabe, aber nicht in der gefragten Liste
const P1 = id(10); // maennlich, Plan, keine Flags
const P2 = id(11); // ohne Plan: bekannte Auffaelligkeit

const zyklen = (player, basis, starts, tage = 5) => {
  const out = [];
  for (const s of starts) for (let d = 0; d < tage; d++) out.push({ player_id: player, entry_date: tagNach(basis, s + d), menstruation: true });
  return out;
};

function bestandA() {
  const checkins = [];
  // X: drei Zyklen zu 28 Tagen (ok), dann EIN Tag, 50 Tage nach dem letzten
  // Beginn: der global juengste Tag. Mit ihm ist X rot (Laenge 50 und
  // Abweichung 16,5 von 33,5), ohne ihn ok.
  checkins.push(...zyklen(X, "2010-01-01", [0, 28, 56, 84]));
  checkins.push({ player_id: X, entry_date: tagNach("2010-01-01", 134), menstruation: true });
  // H: hormonell; drei Zyklen zu 28, dann einer zu 15 Tagen (< 21: rot).
  checkins.push(...zyklen(H, "2009-01-01", [0, 28, 56, 84, 99]));
  // Fuellung: 955 Tage, 28er-Zyklen zu 5 Tagen, alle an denselben Daten
  // (Gleichstaende nach Datum), alle vor X und H.
  const rest = 1001 - checkins.length;
  F.forEach((f, i) => {
    const n = Math.floor(rest / 4) + (i < rest % 4 ? 1 : 0);
    for (let j = 0; j < n; j++)
      checkins.push({ player_id: f, entry_date: tagNach("2000-01-01", Math.floor(j / 5) * 28 + (j % 5)), menstruation: true });
  });
  // Nicht gefragt: Tage ohne Blutung, Tage von N (keine Freigabe) und O.
  checkins.push({ player_id: X, entry_date: tagNach("2010-01-01", 140), menstruation: false });
  checkins.push(...zyklen(N, "2010-01-01", [0, 15, 30]));
  checkins.push(...zyklen(O, "2010-01-01", [0, 15, 30]));
  const frau = (pid, team) => ({ id: pid, gender: "female", role: "player", active: true, team_id: team, injury_status: null });
  return {
    profiles: [
      frau(X, "tA"), ...F.map((f) => frau(f, "tA")), frau(H, "tA"), frau(N, "tA"),
      { ...frau(M, "tB"), gender: "male" }, frau(O, "tZ"),
      { ...frau(P1, "tB"), gender: "male" }, { ...frau(P2, "tD"), gender: "male" },
    ],
    cycle_settings: [
      { player_id: H, contraceptive_use: true, contraceptive_type: "pill" },
      { player_id: X, contraceptive_use: false, contraceptive_type: null },
    ],
    cycle_checkins: checkins,
    cycle_access_grants: [
      ...[X, ...F, H, M, O].map((p, i) => ({ id: `g${String(i).padStart(3, "0")}`, player_id: p, staff_id: STAFF, category: "detail" })),
      { id: "g900", player_id: N, staff_id: ANDERER_STAFF, category: "detail" },
      { id: "g901", player_id: N, staff_id: STAFF, category: "unbekannt" },
    ],
    training_plans: [X, ...F, H, N, M, P1].map((p) => ({ player_id: p })),
    monitoring_config: [],
  };
}
const GEFRAGT_A = [X, ...F, H, N, M];

// Vorbedingungen: Sonst prueft ein Fall nichts.
const { computeCycleStatus } = require(join(root, "src/lib/cycleFlags.ts"));
const { isHormonalContraception } = require(join(root, "src/lib/cycle.ts"));
{
  const b = bestandA();
  const tage = (p) => b.cycle_checkins.filter((c) => c.player_id === p && c.menstruation).map((c) => c.entry_date);
  const passend = b.cycle_checkins.filter((c) => c.menstruation && [X, ...F, H, M].includes(c.player_id));
  check("Vorbedingung A: genau 1 001 gefragte Blutungstage", passend.length, 1001);
  const juengster = passend.map((c) => c.entry_date).sort().at(-1);
  check("Vorbedingung A: der juengste Tag gehoert X", passend.filter((c) => c.entry_date === juengster).map((c) => c.player_id), [X]);
  check("Vorbedingung A: X mit allen Tagen rot", computeCycleStatus({ menstruationDates: tage(X), hormonal: false }).overall, "red");
  check("Vorbedingung A: X ohne den juengsten Tag ok", computeCycleStatus({ menstruationDates: tage(X).filter((d) => d !== juengster), hormonal: false }).overall, "ok");
  check("Vorbedingung D: H ohne die Regel rot", computeCycleStatus({ menstruationDates: tage(H), hormonal: false }).overall, "red");
  check("Vorbedingung D: H ist hormonell", isHormonalContraception(true, "pill"), true);
}

// ============================================================
// LAUF-HELFER
// ============================================================
const ALLE_KENNUNGEN = () => {
  const b = bestandA();
  return [STAFF, ANDERER_STAFF, ...b.profiles.map((p) => p.id), ...b.cycle_access_grants.map((g) => g.id)];
};
async function mitProtokoll(fn) {
  const zeilen = [];
  const orig = console.error;
  console.error = (...a) => zeilen.push(a.map(String));
  try {
    const r = await fn();
    return { r, zeilen, wurf: null };
  } catch (e) {
    return { r: null, zeilen, wurf: e };
  } finally {
    console.error = orig;
  }
}
const sauberesProtokoll = (zeilen) =>
  zeilen.every((z) => z.every((teil) => !teil.includes("geheim") && !ALLE_KENNUNGEN().some((k) => teil.includes(k))));

/** Ampeln als sortierte Liste, damit der Vergleich nicht an der Map-Reihenfolge haengt. */
const alsListe = (erg) =>
  erg && erg.status === "readable" ? [...erg.ampeln.entries()].sort(([a], [b]) => a.localeCompare(b)) : erg;

async function ampelnLauf(mod, { bestand = bestandA(), gefragt = GEFRAGT_A, session = {}, admin = {}, ohneAdmin = false } = {}) {
  const s = attrappe(bestand, { kennung: X, ...session });
  const a = attrappe(bestand, { kennung: X, ...admin });
  umgebung.admin = ohneAdmin ? null : a;
  umgebung.adminAufrufe = 0;
  const lauf = await mitProtokoll(() => mod.freigegebeneAmpeln(s, STAFF, gefragt));
  return { ...lauf, s, a, adminAufrufe: umgebung.adminAufrufe };
}

const QUELLE_F = join(root, "src/lib/cycle/freigabeServer.ts");
const QUELLE_H = join(root, "src/lib/hub.ts");
const QUELLE_K = join(root, "src/lib/hubKachel.ts");

// ============================================================
// PRUEFUNGEN DES LADERS (fuer echte Fassung und Gegenproben)
// ============================================================
const ERWARTET_A = [[X, "red"], ...F.map((f) => [f, "ok"])].sort(([a], [b]) => a.localeCompare(b));

async function pruefeLader(mod, pref) {
  const rot = new Set();
  const c = (name, got, exp) => { if (!check(`${pref}${name}`, got, exp)) rot.add(name); };

  // A. 1 001 Tage.
  {
    const l = await ampelnLauf(mod);
    c("A1 Ampeln aus allen Tagen (X rot)", alsListe(l.r), ERWARTET_A);
    c("A2 kein Wurf", l.wurf?.message ?? null, null);
    const geliefert = (l.a._stand.geliefert.cycle_checkins ?? []).map((r) => `${r.player_id}|${r.entry_date}`);
    c("A3 Tage: jede Zeile genau einmal geliefert", [geliefert.length, new Set(geliefert).size], [1001, 1001]);
    c("A4 nur gewaehlte Spalten der Tage", Object.keys((l.a._stand.geliefert.cycle_checkins ?? [{}])[0] ?? {}).sort(), ["entry_date", "player_id"]);
  }
  // B. Gleichstaende: drei Spielerinnen, 400 Tage je an denselben Daten.
  {
    const b = bestandA();
    const T = [id(21), id(22), id(23)];
    b.cycle_checkins = T.flatMap((t) => Array.from({ length: 400 }, (_, j) => ({ player_id: t, entry_date: tagNach("2012-01-01", j), menstruation: true })));
    b.profiles.push(...T.map((t) => ({ id: t, gender: "female", role: "player", active: true, team_id: "tA" })));
    b.cycle_access_grants.push(...T.map((t, i) => ({ id: `g5${i}`, player_id: t, staff_id: STAFF, category: "insights" })));
    const l = await ampelnLauf(mod, { bestand: b, gefragt: T });
    const geliefert = (l.a._stand.geliefert.cycle_checkins ?? []).map((r) => `${r.player_id}|${r.entry_date}`);
    c("B1 Gleichstaende: jede Zeile genau einmal geliefert", [geliefert.length, new Set(geliefert).size], [1200, 1200]);
    c("B2 Gleichstaende: drei Ampeln", l.r?.status === "readable" ? l.r.ampeln.size : l.r, 3);
  }
  // C/D/E. Jede Abfrage scheitert einzeln, als Fehlerantwort und als Wurf.
  for (const tabelle of ["cycle_access_grants", "profiles", "cycle_settings", "cycle_checkins"]) {
    for (const art of ["fehler", "wurf"]) {
      const opt = { [art]: new Set([tabelle]) };
      const l = await ampelnLauf(mod, tabelle === "cycle_access_grants" ? { session: opt } : { admin: opt });
      const n = `${tabelle}/${art}`;
      c(`C1 ${n}: Ergebnis unreadable ohne Teil-Ampeln`, l.r, { status: "unreadable" });
      c(`C2 ${n}: kein Wurf`, l.wurf?.message ?? null, null);
      if (tabelle === "cycle_access_grants")
        c(`C3 ${n}: keine Abfrage ueber den Dienstzugang`, [l.adminAufrufe, l.a._stand.anfragen], [0, 0]);
      c(`E1 ${n}: Protokoll nennt die Tabelle mit festem Wort`, l.zeilen, [["Zyklus-Ampeln nicht lesbar:", tabelle, "Fehler"]]);
      c(`E2 ${n}: Protokoll ohne Meldung und ohne Kennung`, sauberesProtokoll(l.zeilen), true);
    }
  }
  // Eine spaetere Seite der Tage scheitert: keine halbe Liste.
  {
    const l = await ampelnLauf(mod, { admin: { fehlerAb: { tabelle: "cycle_checkins", offset: PAGE } } });
    c("C4 Seite 2 der Tage scheitert: unreadable", l.r, { status: "unreadable" });
    c("C5 Seite 2 der Tage scheitert: die erste Seite kam an", (l.a._stand.geliefert.cycle_checkins ?? []).length, PAGE);
  }
  // Ohne Dienstzugang (fehlender Schluessel): unreadable, kein Wurf.
  {
    const l = await ampelnLauf(mod, { ohneAdmin: true });
    c("C6 ohne Dienstzugang: unreadable, kein Wurf", [l.r, l.wurf?.message ?? null], [{ status: "unreadable" }, null]);
  }
  // D. Hormonell: nie eine Ampel – ohne Fehler und wenn nur cycle_settings scheitert.
  {
    const ohne = await ampelnLauf(mod);
    c("D1 hormonell: ohne Fehler keine Ampel", ohne.r?.status === "readable" ? ohne.r.ampeln.has(H) : ohne.r, false);
    const nurS = await ampelnLauf(mod, { admin: { fehler: new Set(["cycle_settings"]) } });
    c("D2 nur cycle_settings scheitert: keine Ampel fuer H", nurS.r?.status === "readable" ? nurS.r.ampeln.has(H) : nurS.r?.status, "unreadable");
  }
  // Freigaben: niemand ohne Freigabe, niemand ausserhalb der Liste, und ohne
  // jede Freigabe kein Dienstzugang.
  {
    const l = await ampelnLauf(mod, { gefragt: [...GEFRAGT_A, id(99)] });
    const ids = l.r?.status === "readable" ? [...l.r.ampeln.keys()] : [];
    c("F1 keine Ampel ohne Freigabe (N) oder ausserhalb (O)", [ids.includes(N), ids.includes(O)], [false, false]);
    const b = bestandA();
    b.cycle_access_grants = b.cycle_access_grants.filter((g) => g.staff_id !== STAFF || g.category === "unbekannt");
    const leer = await ampelnLauf(mod, { bestand: b });
    c("F2 ohne Freigabe: readable und leer, kein Dienstzugang", [alsListe(leer.r), leer.adminAufrufe], [[], 0]);
    const nichts = await ampelnLauf(mod, { gefragt: [] });
    c("F3 leere Liste: readable und leer, keine Abfrage", [alsListe(nichts.r), nichts.s._stand.anfragen], [[], 0]);
  }
  return rot;
}

// ============================================================
// HUB (fuer echte Fassung und Gegenproben)
// ============================================================
const TEAMS = [
  { id: "tA", name: "Alpha", sports: ["Fussball"], club_id: "c1" }, // Flag nur vom Zyklus (X rot)
  { id: "tB", name: "Beta", sports: null, club_id: "c1" }, // unauffaellig
  { id: "tC", name: "Gamma", sports: [], club_id: "c1" }, // ohne Spieler
  { id: "tD", name: "Delta", sports: [], club_id: "c1" }, // P2 ohne Plan
];
const AKTIV = { id: "c1", name: "Verein", crest_url: null, team_token_limit: 5 };
const kurz = (ctx) => ctx?.teams.map((t) => [t.id, t.athletenZahl, t.markierung, t.nichtGeladen.join("+")]) ?? null;

async function hubLauf(mod, { session = {}, admin = {} } = {}) {
  const bestand = bestandA();
  const s = attrappe(bestand, { kennung: X, ...session });
  const a = attrappe(bestand, { kennung: X, ...admin });
  umgebung.admin = a;
  umgebung.adminAufrufe = 0;
  umgebung.teams = TEAMS;
  const lauf = await mitProtokoll(() => mod.getHubContext(s, { id: STAFF, role: "athletic_trainer" }, AKTIV));
  return { ...lauf, s, a, adminAufrufe: umgebung.adminAufrufe };
}

async function pruefeHub(mod, pref) {
  const rot = new Set();
  const c = (name, got, exp) => { if (!check(`${pref}${name}`, got, exp)) rot.add(name); };
  {
    const l = await hubLauf(mod);
    // Alpha: X, F1-F4, H, N = 7; Beta: M, P1 = 2; Delta: P2 = 1.
    c("G1 ohne Fehler: Zahl, Markierung, nichts fehlt", kurz(l.r), [
      ["tA", 7, "auffaellig", ""], ["tD", 1, "auffaellig", ""], ["tB", 2, "unauffaellig", ""], ["tC", 0, "unauffaellig", ""],
    ]);
    c("G2 ohne Fehler: kein Protokoll", l.zeilen, []);
  }
  {
    const l = await hubLauf(mod, { session: { fehler: new Set(["cycle_access_grants"]) } });
    c("G3 Zyklus nicht lesbar: nie unauffaellig, bekanntes Flag bleibt", kurz(l.r), [
      ["tD", 1, "auffaellig", "zyklus"], ["tA", 7, "unbekannt", "zyklus"], ["tB", 2, "unbekannt", "zyklus"], ["tC", 0, "unauffaellig", ""],
    ]);
    c("G4 Zyklus nicht lesbar: kein Wurf", l.wurf?.message ?? null, null);
  }
  {
    const l = await hubLauf(mod, { admin: { wurf: new Set(["cycle_checkins"]) } });
    c("G5 Tage werfen: Zyklus fehlt, kein Wurf", [kurz(l.r)?.map((t) => t[3]), l.wurf?.message ?? null], [["zyklus", "zyklus", "zyklus", ""], null]);
  }
  {
    const l = await hubLauf(mod, { session: { fehler: new Set(["profiles"]) } });
    c("G6 Kader nicht lesbar: keine Zahl, nie 0, nie unauffaellig", kurz(l.r), [
      ["tA", null, "unbekannt", "kader"], ["tB", null, "unbekannt", "kader"], ["tD", null, "unbekannt", "kader"], ["tC", null, "unbekannt", "kader"],
    ]);
    c("G7 Kader nicht lesbar: keine weitere Abfrage, kein Dienstzugang", [l.s._stand.geliefert.training_plans ?? null, l.adminAufrufe], [null, 0]);
    c("G8 Kader nicht lesbar: kein Wurf, Protokoll fest", [l.wurf?.message ?? null, l.zeilen], [null, [["Hub nicht vollstaendig:", "profiles", "Fehler"]]]);
  }
  {
    const l = await hubLauf(mod, { session: { fehler: new Set(["training_plans"]) } });
    c("G9 Plaene nicht lesbar: nie „ohne Plan“, Zyklus-Flag bleibt", kurz(l.r), [
      ["tA", 7, "auffaellig", "plaene"], ["tB", 2, "unbekannt", "plaene"], ["tD", 1, "unbekannt", "plaene"], ["tC", 0, "unauffaellig", ""],
    ]);
    c("G10 Plaene nicht lesbar: Protokoll fest, ohne Meldung", [l.zeilen, sauberesProtokoll(l.zeilen)], [[["Hub nicht vollstaendig:", "training_plans", "Fehler"]], true]);
  }
  return rot;
}

// ============================================================
// F. DIE KACHEL, REIN: UEBER DEN GANZEN WERTEBEREICH
// ============================================================
const K = require(QUELLE_K);
{
  // Alle Kombinationen: Kader/Plaene/Zyklus je lesbar oder nicht, und je
  // Spieler ohne Plan, mit ACWR-Flag, mit Zyklus-Flag oder unauffaellig.
  const art = ["ohnePlan", "acwr", "zyklus", "ruhig"];
  let faelle = 0;
  for (const kaderLesbar of [true, false])
    for (const planLesbar of [true, false])
      for (const zyklusLesbar of [true, false])
        for (const spieler of [[], ...art.map((a) => [a]), ["ruhig", "ruhig"], ["ohnePlan", "zyklus"]]) {
          faelle++;
          const ids = spieler.map((_, i) => `q${i}`);
          const e = {
            spielerJeTeam: kaderLesbar ? new Map([["t", ids]]) : null,
            mitPlan: planLesbar ? new Set(ids.filter((_, i) => spieler[i] !== "ohnePlan")) : null,
            acwrFlag: new Set(ids.filter((_, i) => spieler[i] === "acwr")),
            zyklusFlag: zyklusLesbar ? new Set(ids.filter((_, i) => spieler[i] === "zyklus")) : null,
          };
          const k = K.hubKachel({ id: "t", name: "T", sports: null }, e);
          const n = `F ${kaderLesbar ? "K" : "-"}${planLesbar ? "P" : "-"}${zyklusLesbar ? "Z" : "-"} [${spieler.join(",")}]`;
          // Was gelesen wurde und auffaellt:
          const bekannt =
            kaderLesbar &&
            spieler.some((s, i) => (s === "ohnePlan" && planLesbar) || s === "acwr" || (s === "zyklus" && zyklusLesbar));
          const fehlt = [
            ...(!kaderLesbar ? ["kader"] : []),
            ...(kaderLesbar && ids.length > 0 && !planLesbar ? ["plaene"] : []),
            ...(kaderLesbar && ids.length > 0 && !zyklusLesbar ? ["zyklus"] : []),
          ];
          check(`${n}: Zahl`, k.athletenZahl, kaderLesbar ? ids.length : null);
          check(`${n}: was fehlt`, k.nichtGeladen, fehlt);
          check(`${n}: Markierung`, k.markierung, bekannt ? "auffaellig" : fehlt.length > 0 ? "unbekannt" : "unauffaellig");
          // Die Zusagen aus dem Plan, als Invarianten:
          check(`${n}: unauffaellig nur, wenn nichts fehlt`, k.markierung !== "unauffaellig" || k.nichtGeladen.length === 0, true);
          check(`${n}: nie 0 ohne Kader`, kaderLesbar || k.athletenZahl === null, true);
          check(`${n}: Plaene-Fehler allein macht nie auffaellig`, planLesbar || !(k.markierung === "auffaellig" && spieler.every((s) => s === "ohnePlan" || s === "ruhig")), true);
        }
  check("F Faelle durchlaufen", faelle, 56);

  // Ohne Fehler wie vor ath-cqk6: die alte Regel (3d33d0f, src/lib/hub.ts
  // Z. 161-176) als Vergleich, ueber zufaellige Kader.
  const alt = (teams, spielerJeTeam, mitPlan, acwr, zyklus) =>
    teams
      .map((t) => {
        const ids = spielerJeTeam.get(t.id) ?? [];
        return { id: t.id, name: t.name, playerCount: ids.length, flagged: ids.some((i) => !mitPlan.has(i) || acwr.has(i) || zyklus.has(i)) };
      })
      .sort((a, b) => (a.flagged === b.flagged ? a.name.localeCompare(b.name) : a.flagged ? -1 : 1));
  let zufall = 12345;
  const rnd = () => ((zufall = (zufall * 1103515245 + 12345) % 2147483648) / 2147483648);
  let gleich = 0;
  for (let r = 0; r < 300; r++) {
    const teams = Array.from({ length: 1 + Math.floor(rnd() * 6) }, (_, i) => ({ id: `t${i}`, name: ["Ost", "Nord", "Äste", "U19", "erste", "Zweite"][Math.floor(rnd() * 6)] + i, sports: null }));
    const spielerJeTeam = new Map(teams.map((t) => [t.id, Array.from({ length: Math.floor(rnd() * 4) }, (_, j) => `${t.id}-${j}`)]));
    const alle = [...spielerJeTeam.values()].flat();
    const mitPlan = new Set(alle.filter(() => rnd() < 0.8));
    const acwr = new Set(alle.filter(() => rnd() < 0.1));
    const zyklus = new Set(alle.filter(() => rnd() < 0.1));
    const neu = K.hubKacheln({ teams, spielerJeTeam, mitPlan, acwrFlag: acwr, zyklusFlag: zyklus });
    const vorher = alt(teams, spielerJeTeam, mitPlan, acwr, zyklus);
    const a = neu.map((t) => [t.id, t.athletenZahl, t.markierung === "auffaellig", t.nichtGeladen.length]);
    const b = vorher.map((t) => [t.id, t.playerCount, t.flagged, 0]);
    if (JSON.stringify(a) === JSON.stringify(b)) gleich++;
    else check(`F ohne Fehler wie vorher (Lauf ${r})`, a, b);
  }
  check("F ohne Fehler wie vorher: 300 von 300 Laeufen", gleich, 300);
}

// ============================================================
// DIE ECHTEN FASSUNGEN
// ============================================================
const echtF = require(QUELLE_F);
const echtH = require(QUELLE_H);
const rotEchtF = await pruefeLader(echtF, "");
const rotEchtH = await pruefeHub(echtH, "");

// ============================================================
// H. GEGENPROBEN: KAPUTTE FASSUNGEN, JE ROT AN EINER BENANNTEN PRUEFUNG
// ============================================================
const out = mkdtempSync(join(tmpdir(), "hub-ampel-"));
let nr = 0;
const quelleF = readFileSync(QUELLE_F, "utf8");
const quelleH = readFileSync(QUELLE_H, "utf8");

/** Ersetzt jedes `[alt, neu]` genau einmal; `null`, wenn eines nicht greift. */
function ersetze(text, paare) {
  let t = text;
  for (const [alt, neu] of paare) {
    const i = t.indexOf(alt);
    if (i < 0 || t.indexOf(alt, i + 1) >= 0) return null;
    t = t.slice(0, i) + neu + t.slice(i + alt.length);
  }
  return t;
}
/** Ersetzt den Abschnitt von `anfang` bis vor `ende` (beide eindeutig). */
function abschnitt(text, anfang, ende, neu) {
  const i = text.indexOf(anfang);
  if (i < 0 || text.indexOf(anfang, i + 1) >= 0) return null;
  const j = text.indexOf(ende, i);
  if (j < 0) return null;
  return text.slice(0, i) + neu + text.slice(j);
}
function lade(text, name) {
  const datei = join(out, `${name}-${nr++}.ts`);
  writeFileSync(datei, text);
  return require(datei);
}

const OHNE_BLAETTERN = `oderNull("cycle_checkins", async () => {
      const { data, error } = await admin
        .from("cycle_checkins")
        .select("player_id, entry_date")
        .in("player_id", erlaubt)
        .eq("menstruation", true)
        .order("entry_date");
      if (error) throw new Error("cycle_checkins");
      return data as { player_id: string; entry_date: string }[];
    }),`;

const GEGENPROBEN = [
  { name: "harmlos (muss als gruen gemeldet werden)", datei: "F", text: () => ersetze(quelleF, [["Wirft nie.", "Wirft nie!"]]), muss: "A1 Ampeln aus allen Tagen (X rot)" },
  {
    name: "ohne Blaettern (die Fassung vor ath-cqk6)",
    datei: "F",
    text: () => abschnitt(quelleF, `oderNull("cycle_checkins", () =>`, "\n  ]);", OHNE_BLAETTERN),
    muss: "A1 Ampeln aus allen Tagen (X rot)",
  },
  {
    name: "Sortierung nur nach Datum",
    datei: "F",
    text: () => ersetze(quelleF, [[`["player_id", "entry_date"],`, `["entry_date"],`]]),
    muss: "B1 Gleichstaende: jede Zeile genau einmal geliefert",
  },
  {
    name: "Fehler der Verhuetung verschluckt",
    datei: "F",
    text: () =>
      ersetze(quelleF, [
        ["if (profs === null || setts === null || checkins === null)", "if (profs === null || checkins === null)"],
        ["    setts\n      .filter(", "    (setts ?? [])\n      .filter("],
      ]),
    muss: "D2 nur cycle_settings scheitert: keine Ampel fuer H",
  },
  {
    name: "Fehler der Freigaben gibt alle frei",
    datei: "F",
    text: () => ersetze(quelleF, [["if (zeilen === null) return null;", "if (zeilen === null) return [...playerIds].sort();"]]),
    muss: "C3 cycle_access_grants/fehler: keine Abfrage ueber den Dienstzugang",
  },
  {
    name: "Protokoll mit der Meldung",
    datei: "F",
    text: () =>
      ersetze(quelleF, [
        ["  } catch {\n    nichtLesbar(tabelle);", `  } catch (e) {\n    console.error("Zyklus-Ampeln nicht lesbar:", tabelle, String(e));`],
      ]),
    muss: "E2 profiles/fehler: Protokoll ohne Meldung und ohne Kennung",
  },
  {
    name: "Fehler im Hub zaehlt als unauffaellig",
    datei: "H",
    text: () => ersetze(quelleH, [[`if (ergebnis.status === "unreadable") zyklusFlag = null;`, `if (ergebnis.status === "unreadable") zyklusFlag = new Set();`]]),
    muss: "G3 Zyklus nicht lesbar: nie unauffaellig, bekanntes Flag bleibt",
  },
  {
    name: "Plaene-Fehler als „ohne Plan“",
    datei: "H",
    text: () => ersetze(quelleH, [["      withPlan = null;", "      withPlan = new Set();"]]),
    muss: "G9 Plaene nicht lesbar: nie „ohne Plan“, Zyklus-Flag bleibt",
  },
  {
    name: "Kader-Fehler ungeprueft",
    datei: "H",
    text: () => ersetze(quelleH, [["if (playersError || !Array.isArray(playersData)) {", "if (false) {"]]),
    muss: "G6 Kader nicht lesbar: keine Zahl, nie 0, nie unauffaellig",
  },
];

// Waehrend der Gegenproben zaehlen rote Pruefungen nicht als Fehler des
// Tests: Sie SOLLEN rot werden. Gezaehlt wird nur, ob die benannte rot wird.
let gegenFail = 0;
for (const g of GEGENPROBEN) {
  const text = g.text();
  if (text == null || text === (g.datei === "F" ? quelleF : quelleH)) {
    gegenFail++;
    console.error(`FAIL H. ${g.name}: Ersetzung greift nicht – Quelltext umgebaut, Gegenprobe anpassen`);
    continue;
  }
  const vorher = { fail, total };
  const orig = console.error;
  console.error = () => {};
  let rot;
  try {
    const mod = lade(text, g.datei === "F" ? "freigabeServer" : "hub");
    rot = g.datei === "F" ? await pruefeLader(mod, "") : await pruefeHub(mod, "");
  } finally {
    console.error = orig;
  }
  fail = vorher.fail;
  total = vorher.total;
  orig(`ROTSATZ ${g.name}: ${[...rot].join(" | ")}`);
  if (!rot.has(g.muss)) {
    gegenFail++;
    console.error(`FAIL H. ${g.name}: „${g.muss}“ bleibt gruen (rot: ${[...rot].join("; ") || "nichts"})`);
  }
}
total += GEGENPROBEN.length;
fail += gegenFail;

if (rotEchtF.size + rotEchtH.size > 0) console.error(`echte Fassung rot: ${[...rotEchtF, ...rotEchtH].join("; ")}`);
if (fail > 0) {
  console.error(`ROT – ${fail} von ${total} Pruefungen`);
  process.exit(1);
}
console.log(`OK – ${total} Pruefungen gruen (davon ${GEGENPROBEN.length} Gegenproben)`);
