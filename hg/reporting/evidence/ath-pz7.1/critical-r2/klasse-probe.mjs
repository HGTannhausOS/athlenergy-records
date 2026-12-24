// critical Runde 2: Klassenanfang-`]` mit spaeterem `[` – liest JavaScript (gu) das still anders als Python?
// Nur erfundene Werte, nur Zahlen und Ausgaenge werden gedruckt.
import { spawnSync } from "node:child_process";
import { writeFileSync } from "node:fs";
import { join } from "node:path";

const repo = process.argv[2];
const hier = import.meta.dirname;
const log = join(hier, "klasse.log");
writeFileSync(log, "ERFUNDEN-K]Z ERFUNDEN-KxZ ERFUNDEN-K[Z ERFUNDEN-KqZ\n");

const faelle = [
  ["[]x[] (Klasse beginnt mit ])", "ERFUNDEN-K[]x[]Z"],
  ["[^]x[] (negiert, beginnt mit ])", "ERFUNDEN-K[^]x[]Z"],
  ["[]] (Gegenfall, u wirft)", "ERFUNDEN-K[]]Z"],
  ["Backslash am Ende", "ERFUNDEN-K\\"],
];
for (const [name, muster] of faelle) {
  const pol = join(hier, `klasse-${faelle.findIndex((f) => f[1] === muster)}.json`);
  writeFileSync(pol, JSON.stringify({ secret: [{ pattern: muster, kind: "value" }] }));
  const r = spawnSync(process.execPath, [join(repo, "scripts/zaehle-geheimnisse.mjs"), "--policy", pol, log], { encoding: "utf8" });
  const py = spawnSync("python3", ["-I", "-c",
    "import re,sys\ntry:\n print(len(re.findall(sys.argv[1], open(sys.argv[2]).read())))\nexcept re.error as e:\n print('re.error')",
    muster, log], { encoding: "utf8" });
  console.log(`${name}: Werkzeug Ausgang ${r.status}, stdout ${JSON.stringify(r.stdout.trim())}, stderr ${JSON.stringify(r.stderr.trim())} · Python ${py.stdout.trim()}`);
}
console.log(`"AZz".includes("") = ${"AZz".includes("")}`);
