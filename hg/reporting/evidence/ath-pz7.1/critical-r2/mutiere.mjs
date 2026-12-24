// critical Runde 2: eine Abwandlung des Werkzeugs in der Kopie, dann der Selbsttest; danach Original zurueck.
// Aufruf: node mutiere.mjs <kopie> <variante>
import { spawnSync } from "node:child_process";
import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

const [kopie, variante] = process.argv.slice(2);
const pfad = join(kopie, "scripts/zaehle-geheimnisse.mjs");
const original = readFileSync(pfad, "utf8");
const VARIANTEN = {
  // Nur der $-Zweig faellt weg (der Selbsttest schaltet sonst die ganze Funktion ab).
  "ohne-dollar": (s) => s.replace('    if (c === "$") return true;\n', ""),
  // Nur der Zweig fuer \A \Z \z faellt weg: faengt `u` das allein?
  "ohne-azz": (s) => s.replace('      if ("AZz".includes(muster[i + 1] ?? "")) return true;\n', ""),
  // Nur der {,n}-Zweig faellt weg.
  "ohne-komma": (s) => s.replace('    if (c === "{" && /^\\{,[0-9]*\\}/.test(muster.slice(i))) return true;\n', ""),
  // Klassenende nicht erkannt: $ in einer Klasse wird abgewiesen (zu breit).
  "klasse-endet-nie": (s) => s.replace('      if (c === "]") klasse = false;\n', ""),
  // Vorgeschlagener Fix: `]` direkt am Klassenanfang abweisen.
  "fix-klassenanfang": (s) => s.replace('      if (muster[i + 1] === "]") i++;\n', '      if (muster[i + 1] === "]") return true;\n'),
  // BOM nicht entfernt (ignoreBOM): aendert die Zahl nicht, solange kein Muster am Anfang haengt.
  "nul-pruefung-am-ende": (s) => s.replace("if (roh.includes(0)) abbruch", "if (roh.at(-1) === 0) abbruch"),
};
const neu = VARIANTEN[variante](original);
if (neu === original) { console.log(`${variante}: Abwandlung greift NICHT`); process.exit(3); }
writeFileSync(pfad, neu);
try {
  const r = spawnSync(process.execPath, [join(kopie, "scripts/test-zaehle-geheimnisse.mjs")], { encoding: "utf8" });
  const fails = (r.stderr + r.stdout).split("\n").filter((z) => z.startsWith("FAIL ") || /Pruefungen/.test(z));
  console.log(`${variante}: Ausgang ${r.status}`);
  for (const z of fails) console.log(`  ${z}`);
} finally {
  writeFileSync(pfad, original);
}
