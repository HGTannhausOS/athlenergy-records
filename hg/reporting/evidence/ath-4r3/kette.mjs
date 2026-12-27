// Spielt Dateien der Reihe nach ein und meldet den Exitcode je Datei; haelt
// beim ersten Fehler an. Datei mit eigenem `begin;` am Zeilenanfang laeuft
// ohne -1 (sonst schloesse ihr commit die aeussere Transaktion vorzeitig);
// alle anderen mit -1 (alles oder nichts).
//   node kette.mjs <datei> [<datei> ...]
import { readFileSync } from "node:fs";
import { basename } from "node:path";
import { psql } from "./probe.mjs";

let rc = 0;
for (const f of process.argv.slice(2)) {
  const sql = readFileSync(f, "utf8");
  const einzeln = /^begin;/m.test(sql);
  const t0 = Date.now();
  const r = psql(sql, { einzeln });
  const notizen = r.err.split("\n").filter((z) => /^(ERROR|FEHLER|psql:|WARNING|NOTICE:  0153|NOTICE:  .*Konten)/.test(z));
  console.log(`exit ${r.status} | ${basename(f)} | ${einzeln ? "eigene Transaktion" : "-1"} | ${Date.now() - t0} ms`);
  for (const z of notizen) console.log(`    ${z}`);
  if (r.status !== 0) { rc = r.status ?? 1; break; }
}
process.exit(rc);
