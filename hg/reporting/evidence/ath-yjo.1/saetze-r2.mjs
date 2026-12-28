// Runde 2 (critical ath-yjo.1, F1/F2): Die Meldungen von deleteBlock und
// reactivateBlockPlans je Zweig, mit den ECHTEN Satzfunktionen aus
// src/lib/auth/planZugang.ts des Worktrees. Die Zusammensetzung ist aus
// blocks/actions.ts:1621-1638 bzw. 773-785 abgeschrieben (Zeilen genannt),
// `anzahl` und `nichtGeaendertBei` aus derselben Datei nachgebaut, soweit
// für die Fälle ohne gesperrte Pläne nötig.
// Aufruf: node saetze-r2.mjs
import { readFileSync } from "node:fs";
import Module, { createRequire } from "node:module";
import { join } from "node:path";

const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-yjo1-crit2";
const require = createRequire(join(WT, "scripts/x.mjs"));
const ts = require("typescript");
Module._extensions[".ts"] = (m, datei) =>
  m._compile(ts.transpileModule(readFileSync(datei, "utf8"), { fileName: datei, compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020, esModuleInterop: true } }).outputText, datei);
const origResolve = Module._resolveFilename;
Module._resolveFilename = function (r, ...rest) {
  if (r.startsWith("@/")) for (const end of [".ts", ".tsx", "/index.ts"]) { try { return origResolve.call(this, join(WT, "src", r.slice(2) + end), ...rest); } catch {} }
  return origResolve.call(this, r, ...rest);
};
const origLoad = Module._load;
Module._load = function (r, ...rest) {
  if (r === "@/lib/supabase/server") return { createAdminClient: () => null, createClient: () => null };
  return origLoad.call(this, r, ...rest);
};
const { ausgelassenSatz, nurAusgelasseneSatz, weiterAlsEinzelplanSatz } = require(join(WT, "src/lib/auth/planZugang.ts"));

// deleteBlock ohne „Pläne löschen“ (1621-1638), sichtbare Pläne n, ausgelassen a Athleten / p Pläne.
const ohne = (n, a, p) => {
  const ausgelassen = weiterAlsEinzelplanSatz({ athleten: a, plaene: p });
  const weiter = n + p;
  return `Block gelöscht. ${weiter === 1 ? "1 Plan läuft als Einzelplan" : `${weiter} Pläne laufen als Einzelpläne`} weiter.` + ausgelassen;
};
// deleteBlock mit „Pläne löschen“, keine gesperrten Pläne: deleted = n.
const mit = (n, a, p) => {
  const ausgelassen = weiterAlsEinzelplanSatz({ athleten: a, plaene: p });
  const anz = n === 1 ? "1 Plan" : `${n} Pläne`; // Annahme für `anzahl`, siehe Bericht
  return `Block gelöscht · ${anz} entfernt.` + ausgelassen;
};
// reactivateBlockPlans (773-785), keine sichtbaren Pläne bzw. alle passend.
const reakt = (n, a) =>
  n === 0 ? (a > 0 ? nurAusgelasseneSatz(a) : "Dieser Block hat keine Pläne.") : "Die Pläne passen bereits zum Block." + ausgelassenSatz(a);

const faelle = [
  ["ohne, 0 sichtbar, 0 ausgelassen", ohne(0, 0, 0)],
  ["ohne, 3 sichtbar, 0", ohne(3, 0, 0)],
  ["ohne, 3 sichtbar, 1 Athlet 1 Plan", ohne(3, 1, 1)],
  ["ohne, 0 sichtbar, 1 Athlet 1 Plan", ohne(0, 1, 1)],
  ["ohne, 0 sichtbar, 1 Athlet 2 Pläne", ohne(0, 1, 2)],
  ["ohne, 2 sichtbar, 2 Athleten 3 Pläne", ohne(2, 2, 3)],
  ["mit, 3 entfernt, 0", mit(3, 0, 0)],
  ["mit, 3 entfernt, 1 Athlet 1 Plan", mit(3, 1, 1)],
  ["mit, 0 entfernt, 2 Athleten 2 Pläne", mit(0, 2, 2)],
  ["reakt, 0 sichtbar, 0", reakt(0, 0)],
  ["reakt, 0 sichtbar, 1", reakt(0, 1)],
  ["reakt, 0 sichtbar, 3", reakt(0, 3)],
  ["reakt, 2 sichtbar, 1", reakt(2, 1)],
];
for (const [k, s] of faelle) console.log(`${k}:\n  ${s}`);
