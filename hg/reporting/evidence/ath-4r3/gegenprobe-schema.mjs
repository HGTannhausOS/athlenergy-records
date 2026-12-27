// Gegenprobe zum Schemavergleich (ath-4r3): Kann der Abdruck abweichen?
// Am Stand Nummernfolge wird in einer zurueckgerollten Transaktion die
// Wirkung von 0142 aufgehoben (execute fuer public, anon, authenticated wie
// vor 0142) und der Abdruck genommen. Er muss sich vom Abdruck der echten
// Reihenfolge unterscheiden, und zwar in der Zeile von handle_new_user.
//   node gegenprobe-schema.mjs <abdruck-echte-reihenfolge.tsv> <ausgabe.tsv>
import { readFileSync, writeFileSync } from "node:fs";
import { psql, FINGERABDRUCK } from "./probe.mjs";

const [soll, aus] = process.argv.slice(2);
const r = psql(`begin;
grant execute on function public.handle_new_user() to public, anon, authenticated;
${FINGERABDRUCK}
rollback;`, { einzeln: true, args: ["-A", "-t", "-F", "\t"] });
if (r.status !== 0) { console.error(r.err); process.exit(1); }
writeFileSync(aus, r.out);
const a = new Set(readFileSync(soll, "utf8").split("\n"));
const b = new Set(r.out.split("\n"));
const nurSoll = [...a].filter((z) => !b.has(z));
const nurGegen = [...b].filter((z) => !a.has(z));
console.log(`abweichende Zeilen: ${nurSoll.length} nur echte Reihenfolge, ${nurGegen.length} nur Gegenprobe`);
for (const z of nurSoll) console.log(`  echte Reihenfolge: ${z}`);
for (const z of nurGegen) console.log(`  ohne 0142:         ${z}`);
process.exit(nurSoll.length + nurGegen.length > 0 ? 0 : 1);
