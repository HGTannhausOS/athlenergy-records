// Vergleicht den ausfuehrbaren Teil zweier SQL-Dateien: alle Zeilen, die nach
// Abzug fuehrender Leerzeichen NICHT mit "--" beginnen, unveraendert (auch
// Leerzeilen innerhalb von Rumpf-Zeichenketten zaehlen mit, nur reine
// Kommentarzeilen fallen weg). Gibt md5 und Zeilenzahl beider aus und
// "GLEICH" oder die erste abweichende Zeile; Exitcode 1 bei Abweichung.
//   node p2-ausfuehrbar.mjs <alt.sql> <neu.sql>
import { readFileSync } from "node:fs";
import { createHash } from "node:crypto";
const teil = (f) => readFileSync(f, "utf8").split("\n").filter((l) => !l.trimStart().startsWith("--"));
const [a, b] = process.argv.slice(2).map(teil);
const md5 = (z) => createHash("md5").update(z.join("\n")).digest("hex");
console.log(`alt: ${a.length} Zeilen md5 ${md5(a)}`);
console.log(`neu: ${b.length} Zeilen md5 ${md5(b)}`);
const n = Math.max(a.length, b.length);
for (let i = 0; i < n; i++) if (a[i] !== b[i]) { console.log(`ABWEICHUNG an ausfuehrbarer Zeile ${i + 1}:\n  alt: ${a[i]}\n  neu: ${b[i]}`); process.exit(1); }
console.log("GLEICH");
