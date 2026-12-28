// Pass 3 (ath-yjo.1, N3): Je Mutante eine Kopie von
// scripts/test-plan-zugang-aufrufe.mjs mit der alten Logik an EINER Stelle,
// `root` auf den Worktree gesetzt, ein Lauf nach dem anderen. Gelesen werden
// die FAIL-Zeilen, nicht nur der Exit.
// Aufruf: node mutiere-aufrufe-r3.mjs <worktree>
import { readFileSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

const wt = process.argv[2];
const quelle = readFileSync(join(wt, "scripts/test-plan-zugang-aufrufe.mjs"), "utf8");
const ROOT_ALT = 'const root = resolve(import.meta.dirname, "..");';
const M = [
  ["V1 let wieder angenommen",
    "...rumpf.matchAll(new RegExp(`(?<![\\\\w$])const\\\\s+(\\\\w+)\\\\s*=",
    "...rumpf.matchAll(new RegExp(`(?<![\\\\w$])(?:const|let)\\\\s+(\\\\w+)\\\\s*="],
  ["V1b let im Promise.all wieder angenommen",
    "...rumpf.matchAll(new RegExp(`(?<![\\\\w$])const\\\\s*\\\\[",
    "...rumpf.matchAll(new RegExp(`(?<![\\\\w$])(?:const|let)\\\\s*\\\\["],
  ["V2 Default-Import nicht gezaehlt", "if (standard && w.standard) importiert.add(standard);", ""],
  ["V2b unlesbarer Default nicht schreibend", "  return true;\n}\nfunction modulSchreiber", "  return false;\n}\nfunction modulSchreiber"],
  ["V2c alter Importausdruck (nur `import { … } from`)",
    "const IMPORT = /(?<![\\w$.])import(?:\\s+(?!type\\s)([\\w$]+)\\s*,?)?\\s*(?:\\{([^}]*)\\})?\\s*from",
    "const IMPORT = /import\\s*(?:type\\s*)?()\\{([^}]*)\\}\\s*from"],
  ["Z1 Wortlaut nicht geprueft", "const grund = zweigGrundFehlt(e.rumpf, a);", 'const grund = "";'],
  ["Z1b nurImZweig nicht geprueft", "  if (nurImZweig)\n", "  if (false)\n"],
  ["Z1c Block hinter dem Kopf nicht geprueft", "if (!bindung.some((b) => drin(b.index)))", "if (false)"],
];
const datei = join(import.meta.dirname, "aufrufe-mutante.mjs");
for (const [name, alt, neu] of M) {
  const n = quelle.split(alt).length - 1;
  if (n !== 1 || !quelle.includes(ROOT_ALT)) { console.log(`## ${name}: ERSETZUNG GREIFT ${n}-mal`); continue; }
  writeFileSync(datei, quelle.replace(ROOT_ALT, `const root = ${JSON.stringify(wt)};`).replace(alt, neu));
  const r = spawnSync("node", [datei], { encoding: "utf8" });
  const z = (r.stdout + r.stderr).split("\n").filter((x) => /^FAIL|^OK|fehlgeschlagen/.test(x));
  console.log(`## ${name} → exit ${r.status}\n   ${z.join("\n   ")}`);
}
