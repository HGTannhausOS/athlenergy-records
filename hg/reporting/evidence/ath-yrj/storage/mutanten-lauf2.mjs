// Durchgang 2: laeuft angriffe.mjs je Mutante nacheinander und zeigt Abschnitt 15 und den Exitcode.
//   scripts/stack-env.sh node <scratch>/mutanten-lauf2.mjs [mutante ...]
// Ohne Argument: alle aus erwartung-mutanten-2.md, nacheinander (nie parallel).
import { spawnSync } from "node:child_process";
import { join } from "node:path";
const hier = import.meta.dirname;
const ALLE = ["m1-ohne-ausloeser", "m2-jede-aenderung", "m5-false-auf-false", "m6-ausfuehrbar", "p2-m3-alle-freigaben", "p2-m4-schluckt-fehler", "p2-m7-nur-athletin", "p2-m8-zu-weit", "p2-m9-vbg-der-athletinnen"];
const MUT = process.argv.length > 2 ? process.argv.slice(2) : ALLE;
for (const m of MUT) {
  const r = spawnSync("node", ["scripts/sicherheit/angriffe.mjs", "--mutante-deaktiviert", join(hier, `${m}.sql`)], { encoding: "utf8", maxBuffer: 64 * 1024 * 1024 });
  const z = r.stdout.split("\n");
  const ab = z.findIndex((x) => x.includes("Abschnitt 15 mit Mutante"));
  const vorher = z.slice(0, ab).filter((x) => /^(!!!|abgewehrt|geht)/.test(x));
  const rotVorher = vorher.filter((x) => x.startsWith("!!!")).length;
  console.log(`=== ${m}: Exitcode ${r.status}; vor Abschnitt 15: ${vorher.length} Proben, ${rotVorher} rot`);
  const ab15 = z.slice(ab + 1).filter((x) => x.trim());
  ab15.forEach((x, i) => console.log(`  ${String(i + 1).padStart(2)} ${x.slice(0, 200)}`));
  if (r.stderr.trim()) console.log(`  stderr: ${r.stderr.trim().split("\n").slice(0, 3).join(" | ")}`);
}
