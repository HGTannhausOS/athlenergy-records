// Backend 3 (ath-7xd): Streicht je einen der 42 Faelle aus einer Kopie der
// Falldatei und laesst scripts/test-zugang-frist.mjs mit --faelle <kopie>
// laufen, einen Lauf nach dem anderen. Erwartet: jeder Lauf rot (Exitcode 1),
// mit einer FAIL-Zeile, die den gestrichenen Fall beim Namen nennt
// („Fall am Stichtag vorhanden: <name>“) bzw. die Zaehlpruefung.
// Dazu ein Lauf mit unveraenderter Kopie: gruen.
// Aufruf: node streiche-je-einen-fall.mjs <worktree>
import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { spawnSync } from "node:child_process";

const wt = process.argv[2];
const hier = import.meta.dirname;
const test = join(wt, "scripts/test-zugang-frist.mjs");
const orig = JSON.parse(readFileSync(join(wt, "scripts/testdaten/zugang-frist.json"), "utf8"));
const kopie = join(hier, "faelle-kopie.json");

function lauf(datei) {
  writeFileSync(kopie, JSON.stringify(datei, null, 2));
  const t0 = Date.now();
  const r = spawnSync(process.execPath, [test, "--faelle", kopie], { encoding: "utf8" });
  const fails = (r.stderr.match(/^FAIL .*$/gm) ?? []).map((z) => z.slice(5));
  return { code: r.status, ms: Date.now() - t0, fails, out: r.stdout.trim() };
}

const basis = lauf(orig);
console.log(`unveraendert: Exit ${basis.code}, ${basis.ms} ms, ${basis.fails.length} FAIL, ${basis.out}`);

let ok = 0, schlecht = 0;
for (const liste of ["faelle", "mitternacht"]) {
  for (let i = 0; i < orig[liste].length; i++) {
    const name = orig[liste][i].name;
    const d = structuredClone(orig);
    d[liste].splice(i, 1);
    const r = lauf(d);
    const erwartet = liste === "faelle"
      ? [`Fall am Stichtag vorhanden: ${name}`, "Stichtag: 28 Faelle (Stand ath-7xd)"]
      : ["Mitternacht: 14 Zeitpunkte (Stand ath-7xd)"];
    const getroffen = erwartet.filter((e) => r.fails.some((f) => f.startsWith(e)));
    const gut = r.code === 1 && getroffen.length === erwartet.length;
    gut ? ok++ : schlecht++;
    console.log(`${gut ? "ROT wie erwartet" : "NICHT ERWARTET  "} | ${liste} ohne „${name}“: Exit ${r.code}, ${r.ms} ms, ${r.fails.length} FAIL; Namens-/Zaehlpruefung: ${getroffen.length}/${erwartet.length}; erste FAIL: ${r.fails.slice(0, 3).join(" || ")}`);
  }
}
console.log(`\nGestrichen: ${ok + schlecht}; rot wie erwartet: ${ok}; anders: ${schlecht}; unveraendert: Exit ${basis.code}`);
process.exit(schlecht === 0 && basis.code === 0 ? 0 : 1);
