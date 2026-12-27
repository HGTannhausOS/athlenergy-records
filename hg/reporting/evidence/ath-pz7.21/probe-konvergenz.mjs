// Probe critical ath-pz7.21 r1: Konvergenz nach Abbruch, Zufallsfaelle.
// Vergleicht die Regel aus src/lib/tracker/umhaengen.ts mit einer Variante,
// die „doppelt“ gegen JEDE gehaltene Einheit des Tages prueft (symmetrisch:
// gleiche Kennzahlen, gleiche Werte), nicht nur gegen dieselbe Nummer.
// Aufruf: node probe-konvergenz.mjs <repo-root>
import { readFileSync } from "node:fs";
import { join } from "node:path";
import Module, { createRequire } from "node:module";

const root = process.argv[2];
const require = createRequire(join(root, "package.json"));
const ts = require("typescript");
Module._extensions[".ts"] = (m, f) =>
  m._compile(ts.transpileModule(readFileSync(f, "utf8"), { fileName: f, compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020, esModuleInterop: true } }).outputText, f);
const orig = Module._resolveFilename;
Module._resolveFilename = function (r, ...rest) {
  if (r.startsWith("@/")) for (const e of [".ts", "/index.ts"]) { try { return orig.call(this, join(root, "src", r.slice(2) + e), ...rest); } catch {} }
  return orig.call(this, r, ...rest);
};
const L = require(join(root, "src/lib/tracker/umhaengen.ts"));

// ---------- Variante ----------
function variante({ quelle, ziel }) {
  const gruppen = new Map();
  for (const r of quelle) {
    const k = `${r.entry_date}|${r.session_no}|${r.player_id}`;
    const g = gruppen.get(k) ?? { spieler: r.player_id, tag: r.entry_date, von: r.session_no, zeilen: [] };
    g.zeilen.push(r); gruppen.set(k, g);
  }
  const sig = (rows) => rows.map((r) => `${r.parameter_key}=${r.value}`).sort().join(",");
  const jeTag = new Map();
  for (const g of gruppen.values()) jeTag.set(g.tag, [...(jeTag.get(g.tag) ?? []), g]);
  const out = []; const zuViele = [];
  for (const [tag, gs] of [...jeTag].sort()) {
    gs.sort((a, b) => a.von - b.von || (a.spieler < b.spieler ? -1 : 1));
    const zielRows = ziel.filter((z) => z.entry_date === tag);
    const zielNr = new Map();
    for (const z of zielRows) zielNr.set(z.session_no, [...(zielNr.get(z.session_no) ?? []), z]);
    const belegt = new Set(zielNr.keys());
    const gehalten = new Set([...zielNr.values()].map(sig));
    const offen = [];
    for (const g of gs) {
      const ids = g.zeilen.map((r) => r.id).sort();
      const s = sig(g.zeilen);
      if (gehalten.has(s)) { out.push({ spieler: g.spieler, tag, von: g.von, nach: g.von, art: "doppelt", ids }); continue; }
      gehalten.add(s);
      if (!belegt.has(g.von)) { belegt.add(g.von); out.push({ spieler: g.spieler, tag, von: g.von, nach: g.von, art: "behalten", ids }); }
      else offen.push({ g, ids });
    }
    let voll = false;
    for (const { g, ids } of offen) {
      let n = 1; while (n <= 9 && belegt.has(n)) n++;
      if (n > 9) { voll = true; break; }
      belegt.add(n); out.push({ spieler: g.spieler, tag, von: g.von, nach: n, art: "neu", ids });
    }
    if (voll) zuViele.push(tag);
  }
  return zuViele.length ? { ok: false, tage: zuViele } : { ok: true, gruppen: out };
}

// ---------- Simulator ----------
const ZIEL = "B";
function lauf(regel, stand, abbruchVor) {
  const rows = stand.map((r) => ({ ...r }));
  const quelle = rows.filter((r) => r.name && r.player_id !== ZIEL);
  const tage = new Set(quelle.map((r) => r.entry_date));
  const ziel = rows.filter((r) => r.player_id === ZIEL && tage.has(r.entry_date));
  const v = regel({ quelle, ziel });
  if (!v.ok) return { rows, status: "abgelehnt" };
  const aufrufe = L.schreibaufrufe(v.gruppen);
  for (let i = 0; i < aufrufe.length; i++) {
    if (i === abbruchVor) return { rows, status: "abbruch" };
    const a = aufrufe[i];
    if (a.art === "loeschen") { for (const id of a.ids) rows.splice(rows.findIndex((r) => r.id === id), 1); continue; }
    const neu = rows.map((r) => (a.ids.includes(r.id) ? { ...r, player_id: ZIEL, session_no: a.nummer ?? r.session_no } : r));
    const keys = new Set();
    for (const r of neu) { const k = `${r.player_id}|${r.entry_date}|${r.session_no}|${r.parameter_key}`; if (keys.has(k)) return { rows, status: "schluessel" }; keys.add(k); }
    rows.splice(0, rows.length, ...neu);
  }
  return { rows, status: "ok", aufrufe: aufrufe.length };
}
const fp = (rows) => rows.map((r) => `${r.id}|${r.player_id}|${r.session_no}`).sort().join(";");
/** Messungen beim Ziel, die zweimal am selben Tag stehen (gleiche Kennzahlen, gleiche Werte). */
const doppeltBeimZiel = (rows) => {
  const u = new Map();
  for (const r of rows.filter((x) => x.player_id === ZIEL)) { const k = `${r.entry_date}|${r.session_no}`; u.set(k, [...(u.get(k) ?? []), `${r.parameter_key}=${r.value}`]); }
  const s = [...u.values()].map((x) => x.sort().join(","));
  return s.length - new Set(s).size;
};

let seed = 1;
const rnd = () => ((seed = (seed * 1103515245 + 12345) % 2147483648) / 2147483648);
const pick = (n) => Math.floor(rnd() * n);
function fixture() {
  let id = 0; const rows = [];
  const unit = (p, s, name) => {
    const ks = [["dist"], ["hsr"], ["dist", "hsr"]][pick(3)];
    for (const k of ks) rows.push({ id: `r${String(++id).padStart(3, "0")}`, player_id: p, entry_date: "T", session_no: s, parameter_key: k, value: 1 + pick(2), name });
  };
  const nummern = (n) => { const s = new Set(); while (s.size < n) s.add(1 + pick(4)); return [...s]; };
  for (const s of nummern(pick(3))) unit(ZIEL, s, rnd() < 0.5);
  for (const p of ["A", "C"]) for (const s of nummern(pick(4))) unit(p, s, true);
  return rows;
}

// Gegenproben fuer den Simulator selbst (muessen rot werden):
// (1) die Regel ohne „behalten belegt“ (alte Verteilung), (2) die Variante mit
// Teilmengen-Gleichheit statt symmetrischer (Reihenfolge der Aufrufe zaehlt).
const { writeFileSync, mkdtempSync } = await import("node:fs");
const { tmpdir } = await import("node:os");
const dir = mkdtempSync(join(tmpdir(), "probe-konv-"));
const kaputtPfad = join(dir, "umhaengen-kaputt.ts");
const libText = readFileSync(join(root, "src/lib/tracker/umhaengen.ts"), "utf8");
if (!libText.includes("belegt.add(g.von); // behalten belegt")) throw new Error("Gegenprobe greift nicht");
writeFileSync(kaputtPfad, libText.replace("belegt.add(g.von); // behalten belegt", ""));
const Lkaputt = require(kaputtPfad);
const varianteTeil = ({ quelle, ziel }) => {
  const gruppen = new Map();
  for (const r of quelle) { const k = `${r.entry_date}|${r.session_no}|${r.player_id}`; const g = gruppen.get(k) ?? { spieler: r.player_id, tag: r.entry_date, von: r.session_no, zeilen: [] }; g.zeilen.push(r); gruppen.set(k, g); }
  const jeTag = new Map();
  for (const g of gruppen.values()) jeTag.set(g.tag, [...(jeTag.get(g.tag) ?? []), g]);
  const out = [];
  for (const [tag, gs] of [...jeTag].sort()) {
    gs.sort((a, b) => a.von - b.von || (a.spieler < b.spieler ? -1 : 1));
    const zielNr = new Map();
    for (const z of ziel.filter((z) => z.entry_date === tag)) zielNr.set(z.session_no, new Map([...(zielNr.get(z.session_no) ?? []), [z.parameter_key, z.value]]));
    const belegt = new Set(zielNr.keys());
    const gehalten = [...zielNr.values()];
    const offen = [];
    for (const g of gs) {
      const ids = g.zeilen.map((r) => r.id).sort();
      if (gehalten.some((h) => g.zeilen.every((r) => h.get(r.parameter_key) === r.value))) { out.push({ spieler: g.spieler, tag, von: g.von, nach: g.von, art: "doppelt", ids }); continue; }
      gehalten.push(new Map(g.zeilen.map((r) => [r.parameter_key, r.value])));
      if (!belegt.has(g.von)) { belegt.add(g.von); out.push({ spieler: g.spieler, tag, von: g.von, nach: g.von, art: "behalten", ids }); }
      else offen.push({ g, ids });
    }
    for (const { g, ids } of offen) { let n = 1; while (belegt.has(n)) n++; belegt.add(n); out.push({ spieler: g.spieler, tag, von: g.von, nach: n, art: "neu", ids }); }
  }
  return { ok: true, gruppen: out };
};

// Kombination: heutige Regel (Teilmenge gegen den Halter DERSELBEN Nummer)
// ODER symmetrisch gleich zu irgendeiner gehaltenen Einheit des Tages.
const kombi = ({ quelle, ziel }) => {
  const gruppen = new Map();
  for (const r of quelle) { const k = `${r.entry_date}|${r.session_no}|${r.player_id}`; const g = gruppen.get(k) ?? { spieler: r.player_id, tag: r.entry_date, von: r.session_no, zeilen: [] }; g.zeilen.push(r); gruppen.set(k, g); }
  const sig = (rows) => rows.map((r) => `${r.parameter_key}=${r.value}`).sort().join(",");
  const jeTag = new Map();
  for (const g of gruppen.values()) jeTag.set(g.tag, [...(jeTag.get(g.tag) ?? []), g]);
  const out = [];
  for (const [tag, gs] of [...jeTag].sort()) {
    gs.sort((a, b) => a.von - b.von || (a.spieler < b.spieler ? -1 : 1));
    const zr = ziel.filter((z) => z.entry_date === tag);
    const halter = new Map();
    for (const z of zr) halter.set(z.session_no, new Map([...(halter.get(z.session_no) ?? []), [z.parameter_key, z.value]]));
    const belegt = new Set(halter.keys());
    const sigs = new Set([...halter.keys()].map((n) => sig(zr.filter((z) => z.session_no === n))));
    const offen = [];
    for (const g of gs) {
      const ids = g.zeilen.map((r) => r.id).sort();
      const s = sig(g.zeilen);
      const h = halter.get(g.von);
      if (sigs.has(s) || (h && g.zeilen.every((r) => h.get(r.parameter_key) === r.value))) { out.push({ spieler: g.spieler, tag, von: g.von, nach: g.von, art: "doppelt", ids }); continue; }
      sigs.add(s);
      if (!h) { halter.set(g.von, new Map(g.zeilen.map((r) => [r.parameter_key, r.value]))); belegt.add(g.von); out.push({ spieler: g.spieler, tag, von: g.von, nach: g.von, art: "behalten", ids }); }
      else offen.push({ g, ids });
    }
    for (const { g, ids } of offen) { let n = 1; while (belegt.has(n)) n++; belegt.add(n); out.push({ spieler: g.spieler, tag, von: g.von, nach: n, art: "neu", ids }); }
  }
  return { ok: true, gruppen: out };
};

for (const [name, regel] of [["umhaengen.ts", L.verteileUmhaengen], ["Variante", variante], ["Kombination", kombi], ["Gegenprobe alte Verteilung", Lkaputt.verteileUmhaengen], ["Gegenprobe Variante mit Teilmenge", varianteTeil]]) {
  seed = 1;
  let faelle = 0, laeufe = 0, abweichend = 0, schluessel = 0, doppeltRef = 0, abgelehnt = 0;
  for (let n = 0; n < 20000; n++) {
    const st = fixture();
    const ref = lauf(regel, st, -1);
    if (ref.status === "abgelehnt") { abgelehnt++; continue; }
    if (ref.status !== "ok") { schluessel++; continue; }
    faelle++;
    if (doppeltBeimZiel(ref.rows) > doppeltBeimZiel(st)) doppeltRef++;
    for (let k = 0; k < ref.aufrufe; k++) {
      laeufe++;
      const eins = lauf(regel, st, k);
      const zwei = lauf(regel, eins.rows, -1);
      if (zwei.status !== "ok") { schluessel++; continue; }
      if (fp(zwei.rows) !== fp(ref.rows)) abweichend++;
    }
  }
  console.log(`${name}: ${faelle} Faelle, ${laeufe} Abbrueche; zweiter Lauf anders als Referenz: ${abweichend}; Schluesselfehler: ${schluessel}; abgelehnt: ${abgelehnt}; Referenz mit neuer Doppelmessung beim Ziel: ${doppeltRef}`);
}
