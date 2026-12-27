// Vergleicht zwei gespeicherte Definitionen (pg_get_functiondef) Zeichen fuer
// Zeichen. Mit --berlin-zurueck wird in der zweiten Datei der Berliner Ausdruck
// vorher zu current_date getauscht: gleich heisst dann "ausser dem Ausdruck
// nichts geaendert". Ausgabe: gleich/verschieden, Laengen, Anzahl Ausdruecke,
// erste abweichende Stelle.
import { readFileSync } from "node:fs";
const [a, b, opt] = process.argv.slice(2);
const BERLIN = "(now() at time zone 'Europe/Berlin')::date";
const A = readFileSync(a, "utf8");
let B = readFileSync(b, "utf8");
const zaehle = (s, t) => s.split(t).length - 1;
console.log(`A: ${A.length} Zeichen, current_date ${zaehle(A, "current_date")}, Berlin ${zaehle(A, BERLIN)}`);
console.log(`B: ${B.length} Zeichen, current_date ${zaehle(B, "current_date")}, Berlin ${zaehle(B, BERLIN)}`);
if (opt === "--berlin-zurueck") B = B.split(BERLIN).join("current_date");
if (A === B) { console.log(`gleich${opt ? ` (${opt})` : ""}: Zeichen fuer Zeichen`); process.exit(0); }
let i = 0; while (i < A.length && A[i] === B[i]) i++;
console.log(`VERSCHIEDEN ab Zeichen ${i}: A «${A.slice(i, i + 40)}» B «${B.slice(i, i + 40)}»`);
process.exit(1);
