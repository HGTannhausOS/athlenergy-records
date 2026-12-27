// Kontrolle am lokalen Stack, NUR LESEN (ath-pz7.16, Backend Durchgang 2):
// `ladeSaetzeJeUebung` (verschachtelter Filter training_days!inner(
// training_plans!inner(player_id))) gegen die Demodaten. Gibt je Spieler die
// Zahl der Slots (aus der Satzabfrage mitgeschnitten) und der Sätze aus, und
// je Spieler und gemachter Übung die Zahl der Sätze – im selben Format wie
// die SQL-Zählung (psql -A -t -F'|'), damit beide per diff verglichen werden.
//
// Aufruf (Worktree als Wurzel):
//   scripts/stack-env.sh node <dieses Skript> <worktree> <ausgabe-datei>
// Schlüssel und URL kommen aus der Umgebung des Wrappers; nichts davon wird
// ausgegeben.
import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import Module, { createRequire } from "node:module";

const root = process.argv[2];
const ziel = process.argv[3];
const require = createRequire(join(root, "package.json"));
const ts = require("typescript");
Module._extensions[".ts"] = (m, datei) =>
  m._compile(ts.transpileModule(readFileSync(datei, "utf8"), { fileName: datei, compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020, esModuleInterop: true } }).outputText, datei);
const origResolve = Module._resolveFilename;
Module._resolveFilename = function (r, ...rest) {
  if (r.startsWith("@/")) return origResolve.call(this, join(root, "src", r.slice(2) + ".ts"), ...rest);
  return origResolve.call(this, r, ...rest);
};
const { createClient } = require("@supabase/supabase-js");
const { ladeSaetzeJeUebung } = require(join(root, "src/lib/training/saetzeJeUebung.ts"));

const url = process.env.SUPABASE_URL ?? process.env.NEXT_PUBLIC_SUPABASE_URL;
if (!/^http:\/\/(127\.0\.0\.1|localhost):55321\/?$/.test(url ?? "")) { console.error("kein lokaler Stack"); process.exit(1); }
const sb = createClient(url, process.env.SUPABASE_SERVICE_ROLE_KEY, { auth: { persistSession: false } });

// Nur lesende Aufrufe: Jeder Schreibweg wirft.
const echtesFrom = sb.from.bind(sb);
let mitgeschnitten = [];
sb.from = (t) => {
  const qb = echtesFrom(t);
  for (const w of ["insert", "update", "upsert", "delete"]) qb[w] = () => { throw new Error(`Schreiben verboten: ${t}.${w}`); };
  const echtesSelect = qb.select.bind(qb);
  qb.select = (...a) => {
    const fb = echtesSelect(...a);
    if (t === "training_logs") {
      const echtesIn = fb.in.bind(fb);
      fb.in = (c, v) => { if (c === "training_exercise_id") mitgeschnitten.push(...v); return echtesIn(c, v); };
    }
    return fb;
  };
  return qb;
};

const alle = async (bau) => {
  const out = [];
  for (let von = 0; ; von += 1000) {
    const { data, error } = await bau().range(von, von + 999);
    if (error) throw new Error(error.message);
    out.push(...data);
    if (data.length < 1000) return out;
  }
};
// Optional: nur die ersten n Spieler (für die Gegenprobe ohne Spielerfilter).
const spieler = [...new Set((await alle(() => sb.from("training_plans").select("player_id").order("id"))).map((r) => r.player_id))].sort().slice(0, Number(process.argv[4] ?? Infinity));
const uebungen = (await alle(() => sb.from("exercises").select("id").order("id"))).map((r) => r.id);

const zeilenSpieler = [], zeilenUebung = [];
for (const pid of spieler) {
  mitgeschnitten = [];
  const r = await ladeSaetzeJeUebung(sb, pid, uebungen);
  zeilenSpieler.push(`${pid}|${new Set(mitgeschnitten).size}|${r.saetze.length}`);
  const jeUebung = new Map();
  for (const s of r.saetze) jeUebung.set(s.exerciseId, (jeUebung.get(s.exerciseId) ?? 0) + 1);
  for (const [ex, n] of jeUebung) zeilenUebung.push(`${pid}|${ex}|${n}`);
}
writeFileSync(ziel, [...zeilenSpieler.sort(), "--", ...zeilenUebung.sort()].join("\n") + "\n");
console.log(`Spieler mit Plan: ${spieler.length}, Übungen in der Liste: ${uebungen.length}, Zeilen je Übung: ${zeilenUebung.length}`);
