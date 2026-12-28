// Zweite Fassung der Suche (ath-wam backend 1): Dienstschluessel TRANSITIV.
// Eine Funktion (exportiert oder nicht, ueberall in src ausser
// lib/supabase/server.ts) "nutzt den Dienstschluessel", wenn ihr Rumpf
// createAdminClient( enthaelt oder eine solche Funktion beim Namen ruft
// (Fixpunkt). Endpunkte: jede exportierte Funktion einer "use server"-Datei,
// die Default-Funktion jeder page.tsx/layout.tsx, jede exportierte Funktion
// einer route.ts. Je Endpunkt: steht vor dem ersten Dienstschluessel-Aufruf
// eine Pruefung mit dem Zugang des Nutzers (require<Gross>…(, profilLesen(,
// zugangGesperrt()? Grenzen: Namensgleichheit zaehlt als Aufruf (eher zu
// viel), Reihenfolge = Textreihenfolge im Rumpf (Promise.all mit require und
// Admin-Lader in einem Ausdruck zaehlt als "Pruefung davor", wenn require
// zuerst steht).
import { readFileSync, readdirSync, statSync } from "node:fs";
import { join, relative, basename } from "node:path";

const root = process.argv[2];
function dateien(dir) {
  const out = [];
  for (const n of readdirSync(dir)) {
    const p = join(dir, n);
    if (statSync(p).isDirectory()) out.push(...dateien(p));
    else if (/\.(ts|tsx)$/.test(n)) out.push(p);
  }
  return out;
}
function ohneKommentare(src) {
  return src
    .replace(/\/\*[\s\S]*?\*\//g, (m) => m.replace(/[^\n]/g, " "))
    .replace(/(^|[^:"'`])\/\/[^\n]*/g, (m, a) => a + " ".repeat(m.length - a.length));
}
function rumpfAb(src, k) {
  const i = src.indexOf("{", k);
  if (i < 0) return null;
  // Pfeilfunktion ohne Block: "=> ausdruck" – dann bis Zeilenende/Semikolon
  const zwischen = src.slice(k, i);
  if (/=>\s*[^\s{]/.test(zwischen)) { const e = src.indexOf(";", k); return { text: src.slice(k, e < 0 ? src.length : e) }; }
  let t = 0;
  for (let j = i; j < src.length; j++) {
    if (src[j] === "{") t++;
    else if (src[j] === "}") { t--; if (t === 0) return { text: src.slice(i, j + 1) }; }
  }
  return null;
}
function funktionen(src) {
  const out = [];
  const re = /(export\s+)?(default\s+)?(async\s+)?function\s*(\w*)\s*(<[^>]*>)?\s*\(|(export\s+)?const\s+(\w+)\s*(:[^=]+)?=\s*(async\s*)?(\([^)]*\)|\w+)\s*(:[^=]+)?=>/g;
  let m;
  while ((m = re.exec(src))) {
    const exportiert = !!(m[1] || m[6]);
    const name = m[4] || m[7] || (m[2] ? "default" : "");
    let k;
    if (m[4] !== undefined || m[2]) {
      let t = 0; k = m.index + m[0].length - 1;
      for (; k < src.length; k++) { if (src[k] === "(") t++; else if (src[k] === ")") { t--; if (t === 0) break; } }
    } else k = m.index + m[0].length - 2;
    const r = rumpfAb(src, k);
    if (r && name) out.push({ name, exportiert, istDefault: !!m[2], zeile: src.slice(0, m.index).split("\n").length, text: r.text });
  }
  return out;
}
const alle = dateien(join(root, "src")).filter((p) => relative(root, p) !== "src/lib/supabase/server.ts");
const info = alle.map((p) => {
  const roh = readFileSync(p, "utf8");
  const t = ohneKommentare(roh);
  return { p, rel: relative(root, p), useServer: /^\s*["']use server["']/.test(roh), fns: funktionen(t) };
});
const admin = new Set();
let wuchs = true;
while (wuchs) {
  wuchs = false;
  for (const d of info) for (const f of d.fns) {
    if (admin.has(f.name)) continue;
    const ruft = f.text.includes("createAdminClient(") || [...admin].some((h) => h !== f.name && new RegExp(`(?<![\\w.])${h}\\s*\\(`).test(f.text));
    if (ruft) { admin.add(f.name); wuchs = true; }
  }
}
const PRUEF = /\brequire[A-Z]\w*\s*\(|\beigenesProfil\s*\(|\bzugangGesperrt\s*\(/;
const adminRe = new RegExp(`createAdminClient\\s*\\(|(?<![\\w.])(${[...admin].join("|")})\\s*\\(`);
const zeilen = [];
for (const d of info) {
  const b = basename(d.p);
  for (const f of d.fns) {
    const endpunkt = (d.useServer && f.exportiert) || ((b === "page.tsx" || b === "layout.tsx") && f.istDefault) || (b === "route.ts" && f.exportiert);
    if (!endpunkt) continue;
    const a = f.text.search(adminRe);
    if (a < 0) continue;
    const vorher = f.text.slice(0, a);
    const pr = vorher.search(PRUEF);
    zeilen.push({ datei: d.rel, fn: f.name, zeile: f.zeile, admin: f.text.slice(a).match(adminRe)[0].replace(/\s*\($/, ""), pruefung: pr >= 0 ? vorher.slice(pr).match(PRUEF)[0].replace(/\s*\($/, "") : "—" });
  }
}
zeilen.sort((x, y) => x.datei.localeCompare(y.datei) || x.zeile - y.zeile);
console.log(`Funktionen mit Dienstschluessel (transitiv): ${admin.size}`);
console.log(`Endpunkte mit Dienstschluessel: ${zeilen.length} in ${new Set(zeilen.map((z) => z.datei)).size} Dateien; ohne Pruefung davor: ${zeilen.filter((z) => z.pruefung === "—").length}`);
for (const z of zeilen) console.log(`${z.pruefung === "—" ? "OHNE" : "ok  "} ${z.datei}:${z.zeile} ${z.fn}  admin=${z.admin}  vorher=${z.pruefung}`);
