// critical Runde 2, ath-pz7.16: rohwerteDesTests (neu) gegen die alte Liste
// aus report-actions.ts (be7f0a7), wörtlich nachgebaut. Liest nur.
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
const { rohwerteDesTests } = require(join(root, "src/lib/diagnostics/rohwerte.ts"));
const { COD_TESTS } = require(join(root, "src/lib/diagnostics/codTests.ts"));
const { geraetDesTests } = require(join(root, "src/lib/diagnostics/messgeraet.ts"));

function alt(latest) {
  const f = (v, unit) => (v != null ? `${v} ${unit}`.trim() : "—");
  return [
    { label: "Gewicht", value: f(latest.weight, "kg") },
    { label: "Größe", value: f(latest.height, "cm") },
    { label: "5m", value: f(latest.sprint_5, "s") },
    { label: "10m", value: f(latest.sprint_10, "s") },
    { label: "15m", value: f(latest.sprint_15, "s") },
    { label: "20m", value: f(latest.sprint_20, "s") },
    { label: "25m", value: f(latest.sprint_25, "s") },
    { label: "30m", value: f(latest.sprint_30, "s") },
    { label: "CMJ", value: f(latest.cmj, "cm") },
    { label: "SJ", value: f(latest.sj, "cm") },
    { label: "L-Run", value: f(latest.lrun, "s") },
    ...COD_TESTS.filter((t) => latest[t.key] != null).map((t) => ({ label: t.name, value: f(latest[t.key], "s") })),
    { label: "VIFT", value: f(latest.vift, "km/h") },
    { label: "Temperatur", value: f(latest.temperature, "°C") },
    { label: "Druck", value: f(latest.pressure, "hPa") },
    { label: "Equipment Sprung", value: geraetDesTests(latest, "sprung") ?? "—" },
    { label: "Equipment Sprint", value: geraetDesTests(latest, "sprint") ?? "—" },
  ];
}
const MESS = ["weight", "height", "sprint_5", "sprint_10", "sprint_15", "sprint_20", "sprint_25", "sprint_30", "cmj", "sj", "lrun", "vift", ...COD_TESTS.map((t) => t.key)];
const NORMAL = [0.01, 1, 1.5, 1.73, 5.1, 32.25, 78.4, 180, 2300.5, null, undefined];
const SONDER = [0, -1, -0.0, "5.10", "abc", "", NaN, Infinity];
let n = 0, gleich = 0, abw = [];
// Normale Werte: zufällige Kombinationen über alle Messspalten, Temperatur/Druck mit 0 und Minus.
let seed = 7; const rnd = () => ((seed = (seed * 1103515245 + 12345) % 2 ** 31) / 2 ** 31);
for (let i = 0; i < 20000; i++) {
  const d = {};
  for (const k of MESS) d[k] = NORMAL[Math.floor(rnd() * NORMAL.length)];
  d.temperature = [null, 0, -3.5, 21][Math.floor(rnd() * 4)];
  d.pressure = [null, 0, 1013][Math.floor(rnd() * 3)];
  n++;
  if (JSON.stringify(alt(d)) === JSON.stringify(rohwerteDesTests(d))) gleich++; else if (abw.length < 3) abw.push(d);
}
console.log(`normale Werte: ${gleich} von ${n} Datensätzen gleich; erste Abweichungen: ${JSON.stringify(abw)}`);
for (const v of SONDER) {
  const d = Object.fromEntries(MESS.map((k) => [k, null])); d.sprint_30 = v; d.cod_505_left = v;
  const a = alt(d).filter((x) => x.label === "30m" || x.label === "5-0-5 links");
  const b = rohwerteDesTests(d).filter((x) => x.label === "30m" || x.label === "5-0-5 links");
  console.log(`Sonderwert ${JSON.stringify(v)} (${typeof v}): alt ${JSON.stringify(a)} | neu ${JSON.stringify(b)}`);
}
