// Probe critical ath-pz7.21 Runde 2: Regel 2 (Kombination 2a ODER 2b) als
// Ganzes gegen die echte src/lib/tracker/umhaengen.ts.
// Prueft je Zufallsfall am Endstand der Referenz UND nach Abbruechen:
//   (V) kein Wert geht verloren, der beim Ziel nicht anderswo steht: jede
//       geloeschte Gruppe hat beim Ziel am selben Tag eine Einheit, die jede
//       ihrer Zeilen mit gleicher Kennzahl und gleichem Wert enthaelt;
//       keine Zeile, die vorher beim Ziel stand, wurde geloescht oder
//       umnummeriert;
//   (D) keine Messung (gleiche Kennzahlen, gleiche Werte) steht beim Ziel an
//       einem Tag zweimal, die vorher nicht schon zweimal dort stand;
//   (K) Schluessel (Athlet, Tag, Einheit, Kennzahl) eindeutig, Einheit 1–9;
//   (W) Abbruch vor jedem Schreibaufruf, dann zweiter Lauf -> Endstand der
//       Referenz; dazu ZWEI Abbrueche (im ersten und im zweiten Lauf), dann
//       ein dritter Lauf -> Endstand der Referenz.
// Breiter als probe-konvergenz.mjs (Runde 1): bis 3 Quell-Athleten, bis
// 2 Tage, Einheiten 1–5, 1–3 Kennzahlen, Werte 1–2.
// Gegenproben (muessen rot werden): 2b entfernt (nur 2a), 2a entfernt
// (nur 2b), Loeschen vor dem Umhaengen.
// Aufruf: node probe-runde2.mjs <repo-root> [faelle]
import { readFileSync, writeFileSync, mkdtempSync } from "node:fs";
import { join } from "node:path";
import { tmpdir } from "node:os";
import Module, { createRequire } from "node:module";

const root = process.argv[2];
const FAELLE = Number(process.argv[3] ?? 6000);
const require = createRequire(join(root, "package.json"));
const ts = require("typescript");
Module._extensions[".ts"] = (m, f) =>
  m._compile(ts.transpileModule(readFileSync(f, "utf8"), { fileName: f, compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020, esModuleInterop: true } }).outputText, f);
const orig = Module._resolveFilename;
Module._resolveFilename = function (r, ...rest) {
  if (r.startsWith("@/")) for (const e of [".ts", "/index.ts"]) { try { return orig.call(this, join(root, "src", r.slice(2) + e), ...rest); } catch {} }
  return orig.call(this, r, ...rest);
};
const libPfad = join(root, "src/lib/tracker/umhaengen.ts");
const libText = readFileSync(libPfad, "utf8");
const L = require(libPfad);

const dir = mkdtempSync(join(tmpdir(), "probe-r2-"));
function mutiert(name, alt, neu) {
  if (libText.split(alt).length !== 2) throw new Error(`Gegenprobe ${name}: Text nicht eindeutig gefunden`);
  const p = join(dir, `umhaengen-${name}.ts`);
  writeFileSync(p, libText.replace(alt, neu));
  return require(p);
}
const ohne2b = mutiert("ohne2b", "const gleicheMessung = gehalten.find((x) => gleicheEinheit(x.einheit, einheit)); // Regel 2b", "const gleicheMessung = undefined as Gehalten | undefined;");
const ohne2a = mutiert("ohne2a", "const teilmenge = h != null && g.zeilen.every(", "const teilmenge = false && g.zeilen.every(");

const ZIEL = "B";
function lauf(lib, stand, abbruchVor, loeschenZuerst = false) {
  const rows = stand.map((r) => ({ ...r }));
  const quelle = rows.filter((r) => r.name && r.player_id !== ZIEL);
  const tage = new Set(quelle.map((r) => r.entry_date));
  const ziel = rows.filter((r) => r.player_id === ZIEL && tage.has(r.entry_date));
  const v = lib.verteileUmhaengen({ quelle, ziel });
  if (!v.ok) return { rows, status: "abgelehnt" };
  let aufrufe = lib.schreibaufrufe(v.gruppen);
  if (loeschenZuerst) aufrufe = [...aufrufe.filter((a) => a.art === "loeschen"), ...aufrufe.filter((a) => a.art !== "loeschen")];
  for (let i = 0; i < aufrufe.length; i++) {
    if (i === abbruchVor) return { rows, status: "abbruch" };
    const a = aufrufe[i];
    if (a.art === "loeschen") { for (const id of a.ids) rows.splice(rows.findIndex((r) => r.id === id), 1); continue; }
    const neu = rows.map((r) => (a.ids.includes(r.id) ? { ...r, player_id: ZIEL, session_no: a.nummer ?? r.session_no } : r));
    const keys = new Set();
    for (const r of neu) {
      const k = `${r.player_id}|${r.entry_date}|${r.session_no}|${r.parameter_key}`;
      if (keys.has(k) || r.session_no < 1 || r.session_no > 9) return { rows, status: "schluessel" };
      keys.add(k);
    }
    rows.splice(0, rows.length, ...neu);
  }
  return { rows, status: "ok", aufrufe: aufrufe.length };
}
const fp = (rows) => rows.map((r) => `${r.id}|${r.player_id}|${r.session_no}`).sort().join(";");
const einheitenZiel = (rows) => {
  const u = new Map();
  for (const r of rows.filter((x) => x.player_id === ZIEL)) {
    const k = `${r.entry_date}|${r.session_no}`;
    u.set(k, [...(u.get(k) ?? []), r]);
  }
  return u;
};
const sig = (rs) => rs.map((r) => `${r.parameter_key}=${r.value}`).sort().join(",");
const doppelt = (rows) => {
  const proTag = new Map();
  for (const [k, rs] of einheitenZiel(rows)) { const t = k.split("|")[0]; proTag.set(t, [...(proTag.get(t) ?? []), sig(rs)]); }
  let n = 0;
  for (const s of proTag.values()) n += s.length - new Set(s).size;
  return n;
};
/** (V): Verlust oder Eingriff beim Ziel? */
function verlust(vorher, nachher) {
  const ids = new Set(nachher.map((r) => r.id));
  const nachId = new Map(nachher.map((r) => [r.id, r]));
  for (const r of vorher) if (r.player_id === ZIEL) {
    const n = nachId.get(r.id);
    if (!n || n.session_no !== r.session_no || n.player_id !== ZIEL) return "Zielzeile geaendert";
  }
  const weg = vorher.filter((r) => !ids.has(r.id));
  const gruppen = new Map();
  for (const r of weg) { const k = `${r.player_id}|${r.entry_date}|${r.session_no}`; gruppen.set(k, [...(gruppen.get(k) ?? []), r]); }
  const einheiten = [...einheitenZiel(nachher)];
  for (const g of gruppen.values()) {
    const ok = einheiten.some(([k, rs]) => k.split("|")[0] === g[0].entry_date && g.every((r) => rs.some((x) => x.parameter_key === r.parameter_key && x.value === r.value)));
    if (!ok) return "geloeschte Gruppe steht beim Ziel nirgends";
  }
  return null;
}

let seed = 7;
const rnd = () => ((seed = (seed * 1103515245 + 12345) % 2147483648) / 2147483648);
const pick = (n) => Math.floor(rnd() * n);
function fixture() {
  let id = 0; const rows = [];
  const KS = ["dist", "hsr", "spr"];
  const tage = ["T1", "T2"].slice(0, 1 + pick(2));
  const unit = (p, tag, s, name) => {
    const ks = KS.filter(() => rnd() < 0.6);
    if (ks.length === 0) ks.push(KS[pick(3)]);
    for (const k of ks) rows.push({ id: `r${String(++id).padStart(3, "0")}`, player_id: p, entry_date: tag, session_no: s, parameter_key: k, value: 1 + pick(2), name });
  };
  const nummern = (n) => { const s = new Set(); while (s.size < n) s.add(1 + pick(5)); return [...s]; };
  for (const tag of tage) {
    for (const s of nummern(pick(4))) unit(ZIEL, tag, s, rnd() < 0.5);
    for (const p of ["A", "C", "D"].slice(0, 1 + pick(3))) for (const s of nummern(pick(4))) unit(p, tag, s, rnd() < 0.85);
  }
  return rows;
}

function pruefe(name, lib, loeschenZuerst = false) {
  seed = 7;
  const z = { faelle: 0, abgelehnt: 0, referenzFehler: 0, verlust: 0, doppelt: 0, einAbbruch: 0, einAbweichend: 0, zweiAbbrueche: 0, zweiAbweichend: 0, schluessel: 0, verlustNachAbbruch: 0 };
  for (let n = 0; n < FAELLE; n++) {
    const st = fixture();
    const ref = lauf(lib, st, -1, loeschenZuerst);
    if (ref.status === "abgelehnt") { z.abgelehnt++; continue; }
    if (ref.status !== "ok") { z.referenzFehler++; continue; }
    z.faelle++;
    if (verlust(st, ref.rows)) z.verlust++;
    if (doppelt(ref.rows) > doppelt(st)) z.doppelt++;
    for (let k = 0; k < ref.aufrufe; k++) {
      const eins = lauf(lib, st, k, loeschenZuerst);
      z.einAbbruch++;
      const zwei = lauf(lib, eins.rows, -1, loeschenZuerst);
      if (zwei.status !== "ok") { z.schluessel++; continue; }
      if (fp(zwei.rows) !== fp(ref.rows)) z.einAbweichend++;
      if (verlust(st, zwei.rows)) z.verlustNachAbbruch++;
      // zweiter Abbruch im zweiten Lauf, dann ein dritter Lauf
      const probe = lauf(lib, eins.rows, -1, loeschenZuerst);
      for (let j = 0; j < (probe.aufrufe ?? 0); j++) {
        const zweiAb = lauf(lib, eins.rows, j, loeschenZuerst);
        z.zweiAbbrueche++;
        const drei = lauf(lib, zweiAb.rows, -1, loeschenZuerst);
        if (drei.status !== "ok") { z.schluessel++; continue; }
        if (fp(drei.rows) !== fp(ref.rows)) z.zweiAbweichend++;
      }
    }
  }
  console.log(`${name}: ${JSON.stringify(z)}`);
  return z;
}

const echt = pruefe("umhaengen.ts", L);
const g1 = pruefe("Gegenprobe ohne 2b", ohne2b);
const g2 = pruefe("Gegenprobe ohne 2a", ohne2a);
const g3 = pruefe("Gegenprobe Loeschen zuerst", L, true);
const rot = (z) => z.verlust + z.doppelt + z.einAbweichend + z.zweiAbweichend + z.schluessel + z.verlustNachAbbruch + z.referenzFehler > 0;
const echtRot = rot(echt);
const zaehne = [g1, g2, g3].map(rot);
console.log(`Ergebnis: echt ${echtRot ? "ROT" : "gruen"}; Gegenproben rot: ${zaehne.join(", ")}`);
process.exit(echtRot || zaehne.includes(false) ? 1 : 0);
