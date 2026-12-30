// Laesst angriffe.mjs je Mutante einmal laufen, nacheinander, und schreibt
// je Lauf die Ausgabe und eine Zeile mit Exitcode und den roten Proben aus
// Abschnitt 16 (alles nach der ersten Zeile zu gruppen_tage_setzen).
// Aufruf ueber scripts/stack-env.sh, damit die Umgebung dieselbe ist.
import { spawnSync } from "node:child_process";
import { readdirSync, writeFileSync } from "node:fs";
const hier = import.meta.dirname;
const wt = "/Users/lukaslue/orca/workspaces/athlenergy/ath-pz7-12-gruppen";
const nur = process.argv.slice(2);
const dateien = readdirSync(hier).filter((f) => /^M\d+-.*\.sql$/.test(f) && (nur.length === 0 || nur.some((x) => f.startsWith(`${x}-`))))
  .sort((a, b) => Number(a.slice(1, a.indexOf("-"))) - Number(b.slice(1, b.indexOf("-"))));
const zusammen = [];
for (const f of dateien) {
  const t0 = Date.now();
  const r = spawnSync("node", ["scripts/sicherheit/angriffe.mjs", "--mutante-gruppen", `${hier}/${f}`], { cwd: wt, encoding: "utf8", maxBuffer: 64 * 1024 * 1024 });
  const aus = `${r.stdout}${r.stderr}`;
  writeFileSync(`${hier}/${f.replace(/\.sql$/, "")}.txt`, aus);
  const zeilen = aus.split("\n");
  const start = zeilen.findIndex((z) => z.includes("gruppen_tage_setzen(uuid, integer[], jsonb, jsonb, integer): security definer"));
  const vorher = zeilen.slice(0, Math.max(start, 0)).filter((z) => /^!!! /.test(z));
  const rot = zeilen.slice(Math.max(start, 0)).filter((z) => /^!!! /.test(z)).map((z) => z.replace(/ \(.*$/, ""));
  const schluss = zeilen.filter((z) => /Proben/.test(z)).pop() ?? "";
  const zeile = `${f} | exit ${r.status} | ${Math.round((Date.now() - t0) / 1000)} s | vor Abschnitt 16 rot: ${vorher.length} | ${schluss}\n  ${rot.join("\n  ") || "(keine rote Probe in Abschnitt 16)"}`;
  console.log(zeile);
  zusammen.push(zeile);
}
writeFileSync(`${hier}/zusammenfassung${nur.length ? `-${nur.join("-")}` : ""}.txt`, `${zusammen.join("\n")}\n`);
