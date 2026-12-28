// Mutanten für ath-pz7.20 (backend): je Mutante eine Ersetzung in einer
// Datei, ein Testskript, die vorhergesagte rote Prüfung. Danach wird die Datei
// wörtlich wiederhergestellt und das per Vergleich geprüft.
// Aufruf: node mutanten.mjs <worktree>  → schreibt das Ergebnis nach stdout.
import { readFileSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

const root = process.argv[2];
const M = JSON.parse(readFileSync(new URL("./" + (process.argv[3] ?? "mutanten.json"), import.meta.url), "utf8"));
let unerwartet = 0;
for (const m of M) {
  const datei = join(root, m.datei);
  const orig = readFileSync(datei, "utf8");
  const n = orig.split(m.von).length - 1;
  if (n !== 1) {
    console.log(`${m.name}: GREIFT NICHT (${n} Treffer)`);
    unerwartet++;
    continue;
  }
  let r;
  try {
    writeFileSync(datei, orig.replace(m.von, m.zu));
    r = spawnSync("node", [join(root, "scripts", m.test)], { cwd: root, encoding: "utf8", timeout: 300000 });
  } finally {
    writeFileSync(datei, orig);
  }
  const zurueck = readFileSync(datei, "utf8") === orig;
  const text = (r.stdout ?? "") + (r.stderr ?? "");
  const rote = text.split("\n").filter((z) => /FAIL/.test(z));
  const getroffen = rote.some((z) => z.includes(m.rot));
  if (r.status === 0 || !getroffen || !zurueck) unerwartet++;
  console.log(`${m.name}: exit ${r.status}, vorhergesagt „${m.rot}“ ${getroffen ? "ROT" : "NICHT rot"}, ${rote.length} FAIL-Zeilen, wiederhergestellt ${zurueck}`);
  if (!getroffen) console.log("   " + rote.slice(0, 4).join("\n   "));
}
console.log(`\n${M.length} Mutanten, ${unerwartet} anders als vorhergesagt`);
process.exit(unerwartet === 0 ? 0 : 1);
