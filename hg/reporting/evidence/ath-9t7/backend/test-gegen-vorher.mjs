// ============================================================
// DIE AKTE SAGT „KEINE EINTRÄGE“ NUR, WENN DIE TAGE FREIGEGEBEN SIND
// (src/lib/cycleFlagsServer.ts, getStaffCycleDetail)
//
// ANLASS (ath-9t7): Hatte eine Athletin einem Betreuer nur die
// Verhütungsangabe freigegeben, schrieb die Akte „Keine Einträge in den
// letzten 60 Tagen“. Null Zeilen hießen dreierlei: nicht freigegeben, nichts
// eingetragen, nicht geladen (Fehler wurden verworfen). Jetzt fragt der Lader
// `cycle_can_see(player, 'detail')` und unterscheidet die drei Fälle.
//
// WIE: Der ECHTE Lader läuft gegen eine Attrappe des Supabase-Clients. Sie
// wendet die Filter an wie PostgREST (eq, gte, in, order, range, maybeSingle,
// head-Zählung), liefert ohne `range` höchstens 1 000 Zeilen, spielt die
// Zeilenregeln nach (Tage, Symptome, eigene Symptome, Mengen nur mit
// Detail-Freigabe, Verhütung nur mit Verhütungs-Freigabe) und beantwortet
// `cycle_can_see`. Eine Methode, Tabelle oder Funktion, die sie nicht kennt,
// wirft bzw. antwortet mit Fehler – nie freundlicher als die Datenbank.
//
//   A. Alle Kombinationen aus Freigabe (keine, Detail, Verhütung, beide) und
//      Einträgen (0, einige), ohne Fehler.
//   B. Ein Fehler je Abfrage (Regel, Tage, Verhütung, Symptome, eigene
//      Symptome, Mengen), als Fehlerantwort und als Wurf; die Regel auch ohne
//      Wert. Nie „leer“, immer „nicht lesbar“ für den betroffenen Teil.
//   C. Regel sagt nein, Zeilen kommen trotzdem (Freigabe gerade geändert):
//      verworfen.
//   D. Regel gefragt mit dieser Athletin und `detail`; Regel, Tage und
//      Verhütung in EINER Runde; 1 037 Symptome kommen alle an.
//   E. Protokoll: bei Fehler eine Zeile mit Code, nie eine Kennung oder die
//      Fehlermeldung.
//   F. Gegenproben: kaputte Fassungen des Laders (Quelltext ersetzt) müssen
//      jeweils die genannte Prüfung rot machen. Greift eine Ersetzung nicht
//      mehr (Quelltext umgebaut), ist der Test rot.
//
// WAS ER NICHT SIEHT: ob die echte Datenbank `cycle_can_see` an
// `authenticated` herausgibt und ob die Zeilenregeln so greifen (device,
// Schritte 1 bis 3; Abfrage in docs/grosses-update.md); was die Karte daraus
// macht (CycleDetailCard, device); `getStaffCycleFlag` (unberührt).
//
// Ausführen: node scripts/test-zyklus-akte.mjs
// ============================================================

import { readFileSync, writeFileSync, mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import Module, { createRequire } from "node:module";
import ts from "/Users/lukaslue/orca/workspaces/athlenergy/ath-9t7-akte-nicht-freigegeben/node_modules/typescript/lib/typescript.js";

const root = "/Users/lukaslue/orca/workspaces/athlenergy/ath-9t7-akte-nicht-freigegeben";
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
const ERSATZ = {
  "@/lib/supabase/server": {
    createClient: () => { throw new Error("Server-Client im Test nicht erlaubt"); },
    // Der Lader liest über die Sitzung des Betreuers, nie über den Dienstzugang.
    createAdminClient: () => { throw new Error("Dienstzugang im Test nicht erlaubt"); },
  },
};
const origLoad = Module._load;
Module._load = function (r, ...rest) {
  return ERSATZ[r] ?? origLoad.call(this, r, ...rest);
};

const { heuteBerlin } = require(join(root, "src/lib/format.ts"));
const { addDays } = require(join(root, "src/lib/kalender.ts"));
const heute = heuteBerlin();
const tag = (n) => addDays(heute, -n);

const P = "c0000000-0000-4000-8000-0000000000p1";
const S = "c0000000-0000-4000-8000-0000000000s1";
const C1 = "c0000000-0000-4000-8000-0000000000c1";
const C2 = "c0000000-0000-4000-8000-0000000000c2";
const C3 = "c0000000-0000-4000-8000-0000000000c3";
const C_ALT = "c0000000-0000-4000-8000-0000000000c9";
const U1 = "c0000000-0000-4000-8000-0000000000u1";
const FEHLERTEXT = `kaputt bei ${P}`;

// ---- Bestand ----
function bestand({ eintraege, verhuetung = true, vieleSymptome = false }) {
  const t = {
    cycle_checkins: [],
    cycle_checkin_symptoms: [],
    cycle_custom_symptoms: [{ id: U1, player_id: P, label: "Demo-Symptom" }],
    cycle_bleeding_items: [],
    cycle_settings: verhuetung ? [{ player_id: P, contraceptive_use: true, contraceptive_type: "pill" }] : [],
  };
  if (eintraege) {
    t.cycle_checkins = [
      { id: C3, player_id: P, entry_date: tag(30), menstruation: true, bleeding_intensity: 2, note: null },
      { id: C1, player_id: P, entry_date: tag(1), menstruation: true, bleeding_intensity: null, note: "Demo-Notiz" },
      { id: C2, player_id: P, entry_date: tag(10), menstruation: false, bleeding_intensity: null, note: null },
      // Außerhalb des Fensters von 60 Tagen.
      { id: C_ALT, player_id: P, entry_date: tag(70), menstruation: true, bleeding_intensity: 3, note: null },
    ];
    t.cycle_checkin_symptoms = [
      { id: "s-1", checkin_id: C1, symptom_key: "cramps", custom_symptom_id: null, intensity: 3, duration: null },
      { id: "s-2", checkin_id: C1, symptom_key: null, custom_symptom_id: U1, intensity: 2, duration: null },
      { id: "s-3", checkin_id: C3, symptom_key: "headache", custom_symptom_id: null, intensity: 1, duration: null },
      { id: "s-9", checkin_id: C_ALT, symptom_key: "cramps", custom_symptom_id: null, intensity: 4, duration: null },
    ];
    if (vieleSymptome) {
      // 1 037 Symptome an C2 (die Zahl aus der Planprüfung: 17 an 61 Tagen).
      for (let i = 0; i < 1037; i++)
        t.cycle_checkin_symptoms.push({
          id: `v-${String(i).padStart(4, "0")}`, checkin_id: C2, symptom_key: "bloating",
          custom_symptom_id: null, intensity: 1, duration: null,
        });
    }
    t.cycle_bleeding_items = [
      { id: "b-1", checkin_id: C1, product: "pad", size: "regular", saturation: 2, count: 2 },
      { id: "b-2", checkin_id: C1, product: "tampon", size: "regular", saturation: 3, count: 1 },
    ];
  }
  return t;
}

// ---- Attrappe ----
// rls: welche Kategorien die Zeilenregeln durchlassen. regel: Antwort von
// cycle_can_see('detail') (true/false/null). fehler: { <tabelle|cycle_can_see>: "fehler"|"wurf" }.
const DETAIL_TABELLEN = new Set(["cycle_checkins", "cycle_checkin_symptoms", "cycle_custom_symptoms", "cycle_bleeding_items"]);
function attrappe(tabellen, { rls, regel, fehler = {} }, log) {
  let offen = 0;
  const antworte = (name, wert) => {
    log.push(`start ${name}`);
    offen++;
    // Eine echte Antwort kommt nicht im selben Takt: erst nach einem
    // Makrotask, damit eine zweite Abfrage „in derselben Runde“ messbar ist.
    return new Promise((ok, nein) =>
      setImmediate(() => {
        offen--;
        log.push(`ende ${name}`);
        const f = fehler[name];
        if (f === "wurf") nein(new TypeError("fetch failed"));
        else if (f === "fehler") ok({ data: null, error: { code: "XX000", message: FEHLERTEXT } });
        else ok(wert());
      })
    );
  };
  class Abfrage {
    constructor(t) {
      if (!(t in tabellen)) throw new Error(`Attrappe: unbekannte Tabelle ${t}`);
      this.t = t; this.f = []; this.ord = []; this.rng = null; this.eins = false; this.kopf = false;
    }
    select(_spalten, opts) { if (opts?.head) this.kopf = true; return this; }
    eq(k, v) { this.f.push((r) => r[k] === v); return this; }
    neq(k, v) { this.f.push((r) => r[k] !== v); return this; }
    gte(k, v) { this.f.push((r) => r[k] != null && r[k] >= v); return this; }
    in(k, vs) { this.f.push((r) => vs.includes(r[k])); return this; }
    order(k, o) { this.ord.push([k, o?.ascending !== false]); return this; }
    range(a, b) { this.rng = [a, b]; return this; }
    maybeSingle() { this.eins = true; return this; }
    then(ok, nein) {
      const sichtbar = DETAIL_TABELLEN.has(this.t) ? rls.detail : rls.contraceptive;
      return antworte(this.t, () => {
        let rows = sichtbar ? tabellen[this.t].filter((r) => this.f.every((f) => f(r))) : [];
        if (this.kopf) return { data: null, count: rows.length, error: null };
        rows = [...rows].sort((a, b) => {
          for (const [k, auf] of this.ord) {
            if (a[k] < b[k]) return auf ? -1 : 1;
            if (a[k] > b[k]) return auf ? 1 : -1;
          }
          return 0;
        });
        if (this.eins) {
          if (rows.length > 1) return { data: null, error: { code: "PGRST116", message: "mehrere Zeilen" } };
          return { data: rows[0] ?? null, error: null };
        }
        // PostgREST: ohne range höchstens 1 000 Zeilen, ohne Hinweis.
        rows = this.rng ? rows.slice(this.rng[0], this.rng[1] + 1) : rows.slice(0, 1000);
        return { data: rows, error: null };
      }).then(ok, nein);
    }
  }
  const rpcAufrufe = [];
  return {
    rpcAufrufe,
    offen: () => offen,
    from: (t) => new Abfrage(t),
    rpc: (name, args) => {
      rpcAufrufe.push({ name, args });
      if (name !== "cycle_can_see")
        return antworte(name, () => ({ data: null, error: { code: "PGRST202", message: "keine Funktion" } }));
      return antworte("cycle_can_see", () => ({ data: regel, error: null }));
    },
  };
}

// ---- Lauf ----
async function lauf(mod, szenario) {
  const log = [];
  const fehlerZeilen = [];
  const sb = attrappe(bestand(szenario), szenario, log);
  const orig = console.error;
  console.error = (...a) => fehlerZeilen.push(a.map(String).join(" "));
  let r, wurf = null;
  try {
    r = await mod.getStaffCycleDetail(sb, P);
  } catch (e) {
    wurf = e instanceof Error ? e.message : String(e);
  } finally {
    console.error = orig;
  }
  return { r, wurf, log, fehlerZeilen, rpcAufrufe: sb.rpcAufrufe };
}

// Kurzform des Ergebnisses: Zustand der Tage, Daten der Tage, Verhütung.
function kurz(x) {
  if (x.wurf) return { wurf: x.wurf };
  if (x.r === null) return null;
  const d = x.r.days;
  return {
    tage: d.status,
    ...(d.status === "granted" ? { daten: d.days.map((t) => t.date) } : {}),
    verhuetung: x.r.contraceptive.status,
  };
}

const VOLL = [tag(1), tag(10), tag(30)];
const FREIGABEN = {
  keine: { detail: false, contraceptive: false },
  detail: { detail: true, contraceptive: false },
  verhuetung: { detail: false, contraceptive: true },
  beide: { detail: true, contraceptive: true },
};
const sz = (freigabe, eintraege, extra = {}) => ({
  rls: FREIGABEN[freigabe],
  regel: FREIGABEN[freigabe].detail,
  eintraege,
  ...extra,
});

// Jede Prüfung: [Name, Szenario, Prüffunktion(Lauf) -> {erhalten, erwartet}].
const gleich = (erwartet, f = kurz) => (x) => ({ erhalten: f(x), erwartet });
const PRUEFUNGEN = [
  // A. ohne Fehler
  ["A1 keine Freigabe, 0 Einträge: keine Karte", sz("keine", false), gleich(null)],
  ["A2 keine Freigabe, Einträge: keine Karte", sz("keine", true), gleich(null)],
  ["A3 Detail, 0 Einträge: freigegeben, leer", sz("detail", false), gleich({ tage: "granted", daten: [], verhuetung: "not_visible" })],
  ["A4 Detail, Einträge: die Tage", sz("detail", true), gleich({ tage: "granted", daten: VOLL, verhuetung: "not_visible" })],
  ["A5 nur Verhütung, 0 Einträge: nicht freigegeben", sz("verhuetung", false), gleich({ tage: "not_granted", verhuetung: "visible" })],
  ["A6 nur Verhütung, Einträge: nicht freigegeben", sz("verhuetung", true), gleich({ tage: "not_granted", verhuetung: "visible" })],
  ["A7 beide, 0 Einträge", sz("beide", false), gleich({ tage: "granted", daten: [], verhuetung: "visible" })],
  ["A8 beide, Einträge", sz("beide", true), gleich({ tage: "granted", daten: VOLL, verhuetung: "visible" })],
  ["A9 Verhütung freigegeben, aber keine Angabe gespeichert: keine Karte", sz("verhuetung", true, { verhuetung: false }), gleich(null)],
  [
    "A10 Inhalt eines Tages (Symptome, eigenes Symptom, Menge, Notiz)",
    sz("beide", true),
    (x) => {
      const d = x.r?.days?.days ?? [];
      const c1 = d.find((t) => t.date === tag(1));
      const c3 = d.find((t) => t.date === tag(30));
      return {
        erhalten: {
          c1: c1 && { m: c1.menstruation, ml: c1.ml, bleeding: c1.bleeding, note: c1.note, sym: c1.symptoms.map((s) => `${s.label} ${s.intensity}`) },
          c3: c3 && { ml: c3.ml, bleeding: c3.bleeding, sym: c3.symptoms.map((s) => `${s.label} ${s.intensity}`) },
          verhuetung: x.r?.contraceptive,
        },
        erwartet: {
          // pad/regular/Stufe 2 = 6 ml × 2, tampon/regular/Stufe 3 = 3 ml × 1 (lib/cycle/menge).
          c1: { m: true, ml: 15, bleeding: null, note: "Demo-Notiz", sym: ["Unterleibskrämpfe 3", "Demo-Symptom 2"] },
          c3: { ml: null, bleeding: 2, sym: ["Kopfschmerzen 1"] },
          verhuetung: { status: "visible", use: true, type: "pill" },
        },
      };
    },
  ],

  // B. Fehler je Abfrage, Freigabe beide, Einträge da
  ...["fehler", "wurf"].flatMap((art) => [
    [`B regel ${art}: Tage nicht lesbar`, sz("beide", true, { fehler: { cycle_can_see: art } }), gleich({ tage: "unreadable", verhuetung: "visible" })],
    [`B tage ${art}: Tage nicht lesbar`, sz("beide", true, { fehler: { cycle_checkins: art } }), gleich({ tage: "unreadable", verhuetung: "visible" })],
    [`B verhuetung ${art}: Verhütung nicht lesbar`, sz("beide", true, { fehler: { cycle_settings: art } }), gleich({ tage: "granted", daten: VOLL, verhuetung: "unreadable" })],
    [`B symptome ${art}: Tage nicht lesbar`, sz("beide", true, { fehler: { cycle_checkin_symptoms: art } }), gleich({ tage: "unreadable", verhuetung: "visible" })],
    [`B eigene ${art}: Tage nicht lesbar`, sz("beide", true, { fehler: { cycle_custom_symptoms: art } }), gleich({ tage: "unreadable", verhuetung: "visible" })],
    [`B mengen ${art}: Tage nicht lesbar`, sz("beide", true, { fehler: { cycle_bleeding_items: art } }), gleich({ tage: "unreadable", verhuetung: "visible" })],
  ]),
  ["B regel ohne Wert: Tage nicht lesbar", sz("beide", true, { regel: null }), gleich({ tage: "unreadable", verhuetung: "visible" })],
  ["B nur Detail, regel fehler: Karte mit „nicht lesbar“", sz("detail", false, { fehler: { cycle_can_see: "fehler" } }), gleich({ tage: "unreadable", verhuetung: "not_visible" })],
  ["B nur Detail, 0 Einträge, tage fehler: nicht lesbar statt leer", sz("detail", false, { fehler: { cycle_checkins: "fehler" } }), gleich({ tage: "unreadable", verhuetung: "not_visible" })],
  ["B keine Freigabe, verhuetung fehler: Fehler genannt", sz("keine", true, { fehler: { cycle_settings: "fehler" } }), gleich({ tage: "not_granted", verhuetung: "unreadable" })],

  // C. Regel nein, Zeilen trotzdem da
  ["C Regel nein trotz Zeilen: verworfen", { rls: FREIGABEN.beide, regel: false, eintraege: true }, gleich({ tage: "not_granted", verhuetung: "visible" })],

  // D. Regel richtig gefragt, eine Runde, kein Abschneiden
  ["D1 Regel: diese Athletin, Kategorie detail", sz("beide", true), (x) => ({ erhalten: x.rpcAufrufe, erwartet: [{ name: "cycle_can_see", args: { p_player: P, p_category: "detail" } }] })],
  [
    "D2 Regel, Tage und Verhütung in einer Runde",
    sz("beide", true),
    (x) => {
      const ersteEnde = x.log.findIndex((l) => l.startsWith("ende "));
      const vorher = x.log.slice(0, ersteEnde).sort();
      return { erhalten: vorher, erwartet: ["start cycle_can_see", "start cycle_checkins", "start cycle_settings"] };
    },
  ],
  [
    "D3 1 037 Symptome an einem Tag kommen alle an",
    sz("beide", true, { vieleSymptome: true }),
    (x) => ({ erhalten: x.r?.days?.days?.find((t) => t.date === tag(10))?.symptoms.length ?? null, erwartet: 1037 }),
  ],

  // E. Protokoll
  [
    "E1 Fehler: eine Zeile mit Code, ohne Kennung und Meldung",
    sz("beide", true, { fehler: { cycle_checkins: "fehler" } }),
    (x) => ({
      erhalten: { zeilen: x.fehlerZeilen, kennung: x.fehlerZeilen.some((z) => z.includes(P) || z.includes(S) || z.includes("kaputt")) },
      erwartet: { zeilen: ["Zyklus-Akte nicht lesbar: cycle_checkins XX000"], kennung: false },
    }),
  ],
  [
    "E2 Wurf in selectIn: Zeile ohne Meldung",
    sz("beide", true, { fehler: { cycle_checkin_symptoms: "wurf" } }),
    (x) => ({ erhalten: x.fehlerZeilen, erwartet: ["Zyklus-Akte nicht lesbar: cycle_checkin_symptoms Wurf"] }),
  ],
  ["E3 ohne Fehler: kein Protokoll", sz("beide", true), (x) => ({ erhalten: x.fehlerZeilen, erwartet: [] })],
];

let fail = 0, total = 0;
async function alle(mod) {
  const rot = [];
  for (const [name, szenario, pruef] of PRUEFUNGEN) {
    const x = await lauf(mod, szenario);
    let erhalten, erwartet;
    try {
      ({ erhalten, erwartet } = pruef(x));
    } catch (e) {
      // Falsche Form des Ergebnisses: rot mit Grund, kein Absturz des Tests.
      erwartet = "auswertbares Ergebnis";
      erhalten = `Form passt nicht: ${e instanceof Error ? e.message : e}`;
    }
    if (JSON.stringify(erhalten) !== JSON.stringify(erwartet)) rot.push({ name, erhalten, erwartet });
  }
  return rot;
}

const QUELLE = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-9t7-akte-nicht-freigegeben/backend/cycleFlagsServer-vorher.ts";
const quelle = readFileSync(QUELLE, "utf8");

// ---- A bis E: der echte Lader ----
for (const r of await alle(require(QUELLE))) {
  fail++;
  console.error(`FAIL ${r.name}\n  erwartet ${JSON.stringify(r.erwartet)}\n  erhalten ${JSON.stringify(r.erhalten)}`);
}
total += PRUEFUNGEN.length;

// ---- F. Gegenproben ----
const out = mkdtempSync(join(tmpdir(), "zyklus-akte-"));
let nr = 0;
const GEGENPROBEN = [
  {
    name: "Fehler der Tage verschluckt",
    ersetze: [
      ["if (checkins.error || !Array.isArray(checkins.data))", "if (false)"],
      ["const rows = checkins.data as", "const rows = (checkins.data ?? []) as"],
    ],
    rot: "B nur Detail, 0 Einträge, tage fehler: nicht lesbar statt leer",
  },
  {
    name: "Fehler der Verhütung verschluckt",
    ersetze: [["if (cfg.error) {", "if (false) {"]],
    rot: "B verhuetung fehler: Verhütung nicht lesbar",
  },
  {
    name: "Fehler der Symptome verschluckt",
    ersetze: [
      ["if (syms === null || items", "if (items"],
      ["for (const s of syms)", "for (const s of syms ?? [])"],
    ],
    rot: "B symptome fehler: Tage nicht lesbar",
  },
  {
    name: "Fehler der eigenen Symptome verschluckt",
    ersetze: [
      ["|| customs.error || !Array.isArray(customs.data))", ")"],
      ["(customs.data as { id: string; label: string }[])", "((customs.data ?? []) as { id: string; label: string }[])"],
    ],
    rot: "B eigene fehler: Tage nicht lesbar",
  },
  {
    name: "Regel nicht gefragt (nur Zeilen zählen)",
    ersetze: [['supabase.rpc("cycle_can_see", { p_player: playerId, p_category: "detail" })', "Promise.resolve({ data: true, error: null })"]],
    rot: "A5 nur Verhütung, 0 Einträge: nicht freigegeben",
  },
  {
    name: "Regel mit falscher Kategorie gefragt",
    ersetze: [['p_category: "detail"', 'p_category: "contraceptive"']],
    rot: "D1 Regel: diese Athletin, Kategorie detail",
  },
  {
    name: "Regel umgekehrt",
    ersetze: [['if (!darf) return ergebnis({ status: "not_granted" });', 'if (darf) return ergebnis({ status: "not_granted" });']],
    rot: "A4 Detail, Einträge: die Tage",
  },
  {
    name: "Zeilen trotz „nein“ gezeigt",
    ersetze: [['if (!darf) return ergebnis({ status: "not_granted" });', 'if (!darf && !(Array.isArray(checkins.data) && checkins.data.length)) return ergebnis({ status: "not_granted" });']],
    rot: "C Regel nein trotz Zeilen: verworfen",
  },
  {
    name: "Regelfehler als „nicht freigegeben“",
    ersetze: [['if (darf === null) return ergebnis({ status: "unreadable" });', 'if (darf === null) return ergebnis({ status: "not_granted" });']],
    rot: "B nur Detail, regel fehler: Karte mit „nicht lesbar“",
  },
  {
    name: "Regel vor Tagen und Verhütung abgewartet (zwei Runden)",
    ersetze: [["antwort(\n      supabase.rpc(", "await antwort(\n      supabase.rpc("]],
    rot: "D2 Regel, Tage und Verhütung in einer Runde",
  },
  {
    name: "Symptome ohne Blättern gelesen",
    ersetze: [[
      'import { selectIn } from "@/lib/supabase/selectIn";',
      // Der alte Weg: eine `in`-Abfrage ohne range.
      "const selectIn = async (sb: any, t: string, c: string, col: string, vals: string[]) => { const { data, error } = await sb.from(t).select(c).in(col, vals); if (error) throw new Error(t); return data ?? []; };",
    ]],
    rot: "D3 1 037 Symptome an einem Tag kommen alle an",
  },
  {
    name: "Kennung ins Protokoll",
    ersetze: [['console.error("Zyklus-Akte nicht lesbar:", teil, c);', 'console.error("Zyklus-Akte nicht lesbar:", teil, c, playerIdFuerTest);']],
    vorspann: `const playerIdFuerTest = "${P}";\n`,
    rot: "E1 Fehler: eine Zeile mit Code, ohne Kennung und Meldung",
  },
];
for (const g of GEGENPROBEN) {
  total++;
  let text = quelle;
  let greift = true;
  for (const [alt, neu] of g.ersetze) {
    if (text.split(alt).length !== 2) { greift = false; break; }
    text = text.replace(alt, neu);
  }
  if (!greift) {
    fail++;
    console.error(`FAIL F. ${g.name}: Ersetzung greift nicht (nicht genau einmal) – Quelltext umgebaut, Gegenprobe anpassen`);
    continue;
  }
  if (g.vorspann) text = g.vorspann + text;
  const datei = join(out, `cycleFlagsServer-${nr++}.ts`);
  writeFileSync(datei, text);
  const rot = await alle(require(datei));
  if (!rot.some((r) => r.name === g.rot)) {
    fail++;
    console.error(`FAIL F. ${g.name}: „${g.rot}“ bleibt grün (rot: ${rot.map((r) => r.name).join("; ") || "nichts"})`);
  }
}

if (fail > 0) {
  console.error(`ROT – ${fail} von ${total} Pruefungen`);
  process.exit(1);
}
console.log(`OK – ${total} Pruefungen gruen (davon ${GEGENPROBEN.length} Gegenproben)`);
