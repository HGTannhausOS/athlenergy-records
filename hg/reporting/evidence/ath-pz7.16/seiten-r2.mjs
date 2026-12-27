// critical Runde 2, ath-pz7.16: alleSeiten mit Wiederholungssperre gegen
// ehrliche Daten, mit einer Attrappe, die wie PostgREST nur die gewählten
// Spalten liefert (select-Projektion) und `range` beachtet. Liest nur.
import { readFileSync } from "node:fs";
import { join } from "node:path";
import Module, { createRequire } from "node:module";
const root = process.argv[2];
const require = createRequire(join(root, "package.json"));
const ts = require("typescript");
Module._extensions[".ts"] = (m, f) => m._compile(ts.transpileModule(readFileSync(f, "utf8"), { fileName: f, compilerOptions: { module: 1, target: 7, esModuleInterop: true } }).outputText, f);
const orig = Module._resolveFilename;
Module._resolveFilename = function (r, ...rest) {
  if (r.startsWith("@/")) for (const e of [".ts", ".tsx", "/index.ts"]) { try { return orig.call(this, join(root, "src", r.slice(2) + e), ...rest); } catch {} }
  return orig.call(this, r, ...rest);
};
const { uebungenMitE1rm } = require(join(root, "src/lib/training/saetzeJeUebung.ts"));

const NAMEN = { bd: "Bankdrücken", kb: "Kniebeuge", kh: "Kreuzheben" };
function db(rows) {
  return {
    from() {
      const q = { eq: {}, range: null };
      const api = {
        select() { return api; },
        eq(k, v) { q.eq[k] = v; return api; },
        match(m) { Object.assign(q.eq, m); return api; },
        order() { return api; },
        range(a, b) { q.range = [a, b]; return api; },
        then(ok, nein) {
          let z = rows.filter((r) => Object.entries(q.eq).every(([k, v]) => r[k] === v)).sort((a, b) => a.id - b.id);
          z = z.slice(q.range[0], q.range[1] + 1).map((r) => ({ exercise_id: r.exercise_id, exercises: { name: NAMEN[r.exercise_id] } }));
          return Promise.resolve({ data: z, error: null }).then(ok, nein);
        },
      };
      return api;
    },
  };
}
const fall = async (name, rows, nur = null) => {
  try { const m = await uebungenMitE1rm(db(rows), "A", nur); console.log(`${name}: ok ${JSON.stringify([...m])}`); }
  catch (e) { console.log(`${name}: WIRFT ${e.message}`); }
};
// 1. 1 200 e1RM-Zeilen, drei Übungen im Wechsel (Zeile 1 und Zeile 1001: 1000 % 3 = 1 → anders).
await fall("1200 Zeilen, 3 Übungen im Wechsel", Array.from({ length: 1200 }, (_, i) => ({ id: i + 1, player_id: "A", exercise_id: ["bd", "kb", "kh"][i % 3] })));
// 2. dieselbe Menge, zwei Übungen im Wechsel (1000 % 2 = 0 → Zeile 1001 = Zeile 1).
await fall("1200 Zeilen, 2 Übungen im Wechsel", Array.from({ length: 1200 }, (_, i) => ({ id: i + 1, player_id: "A", exercise_id: ["bd", "kb"][i % 2] })));
// 3. Export mit `nur`: 1 001 Zeilen einer Übung.
await fall("1001 Zeilen einer Übung, nur=bd (Export)", Array.from({ length: 1001 }, (_, i) => ({ id: i + 1, player_id: "A", exercise_id: "bd" })), "bd");
// 4. 999 Zeilen: eine Seite, keine Sperre.
await fall("999 Zeilen einer Übung", Array.from({ length: 999 }, (_, i) => ({ id: i + 1, player_id: "A", exercise_id: "bd" })), "bd");
