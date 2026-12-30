// Zweiter Schritt der Suche (ath-qlq, backend 1): Für jeden Aufruf einer Aktion
// in einer Client-Datei, der NICHT direkt in `run(`/`melde(` des Hooks steht,
// die ersten Verwendungen der Ergebnisvariable (oder die Zeilen danach).
// Aufruf: node aufrufer.mjs <root> > a.txt; node verwendung.mjs <root> a.txt
import { readFileSync } from "node:fs";
import { join } from "node:path";

const [root, liste] = process.argv.slice(2);
const zeilen = readFileSync(liste, "utf8").split("\n");
let datei = null, client = false;
const HOOK = /<< ?[^>]*\b(run|melde)\b/;
for (const z of zeilen) {
  const kopf = z.match(/^== (\S+) \[(client|server)\]/);
  if (kopf) { datei = kopf[1]; client = kopf[2] === "client"; continue; }
  const m = z.match(/^\s+(\d+): (\S+)\s+<<(.*)>>\s+\|/);
  if (!m || !datei || !client) continue;
  const [, nrS, name, kette] = m;
  const nr = Number(nrS);
  const quelle = readFileSync(join(root, datei), "utf8").split("\n");
  const glied = kette.split(" < ");
  // direkt im Hook: erstes Glied nach dem Namen ist run/melde (oder await davor)
  const innen = glied.slice(1).filter((g) => g !== "await");
  const helfer = innen[0] ?? "";
  if (/^(run|melde)$/.test(helfer)) continue;
  const v = glied.find((g) => g.startsWith("var:"))?.slice(4);
  console.log(`\n### ${datei}:${nr} ${name}  [Kette: ${kette}]`);
  if (v && !/^(save|submit|run|start|undo|saveFocus|saveRules|fetchOne|requestLoadDetail|aeltere|warmupSetzenJetzt|warmupWeg|anwenden|toggleOne|toggleAll|change|pull|remove|DefRow|speichereTageswerte)$/.test(v)) {
    let gezeigt = 0;
    for (let i = nr; i < Math.min(quelle.length, nr + 60) && gezeigt < 5; i++) {
      if (new RegExp(`\\b${v}\\b`).test(quelle[i]) ) {
        console.log(`  ${i + 1}: ${quelle[i].trim().slice(0, 160)}`);
        gezeigt++;
      }
    }
  } else {
    for (let i = nr - 1; i < Math.min(quelle.length, nr + 7); i++) console.log(`  ${i + 1}: ${quelle[i].trim().slice(0, 160)}`);
  }
}
