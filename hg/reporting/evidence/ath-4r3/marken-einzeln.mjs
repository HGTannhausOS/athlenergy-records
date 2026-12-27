// Erkennt Schritt 1 jede der 21 Migrationen EINZELN? Auf einem Stand bis 0132
// werden 0133–0153 in Nummernfolge eingespielt; nach jeder Datei laeuft die
// Abfrage aus dem Fahrplan (woertlich). Soll: genau die bisher eingespielten
// stehen auf true. Eine Marke, die zu frueh oder nie true wird, faellt auf.
//   node marken-einzeln.mjs
import { readFileSync, readdirSync } from "node:fs";
import { join } from "node:path";
import { psql, abfrageAusFahrplan, WT } from "./probe.mjs";

const dir = join(WT, "supabase/migrations");
const dateien = readdirSync(dir).filter((f) => /^01(3[3-9]|4\d|5[0-3])_.*\.sql$/.test(f)).sort();
const abfrage = abfrageAusFahrplan("schritt-1");
const lies = () => {
  const r = psql(abfrage, { einzeln: true, args: ["-A", "-t", "-F", "|"] });
  if (r.status !== 0) throw new Error(r.err);
  return new Set(r.out.trim().split("\n").map((z) => z.split("|")).filter(([, d]) => d === "t").map(([m]) => m));
};

let fehler = 0;
const vorher = lies();
console.log(`vor 0133: true = ${[...vorher].join(", ") || "keine"} ${vorher.size === 0 ? "(wie erwartet)" : "UNERWARTET"}`);
if (vorher.size !== 0) fehler++;
const drin = new Set();
for (const f of dateien) {
  const sql = readFileSync(join(dir, f), "utf8");
  const r = psql(sql, { einzeln: /^begin;/m.test(sql) });
  if (r.status !== 0) { console.log(`${f}: exit ${r.status}\n${r.err}`); process.exit(1); }
  drin.add(f.slice(0, 4));
  const ist = lies();
  const zuviel = [...ist].filter((m) => !drin.has(m));
  const fehlt = [...drin].filter((m) => !ist.has(m));
  const ok = zuviel.length === 0 && fehlt.length === 0;
  if (!ok) fehler++;
  console.log(`${f.slice(0, 4)} eingespielt (exit 0): ${ist.size} true ${ok ? "– genau die eingespielten" : `– UNERWARTET, zu viel: ${zuviel} fehlt: ${fehlt}`}`);
}
console.log(fehler === 0 ? "jede Marke wird genau mit ihrer Migration true" : `${fehler} Abweichungen`);
process.exit(fehler === 0 ? 0 : 1);
