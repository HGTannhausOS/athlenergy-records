// Mutation des Tests (nicht der Regeldatei): je ein Sperrfall fehlt, den ein neuer Selbsttest nennt.
// Aufruf: node mutiere3.mjs <quelle> <ziel> <variante>   variante: env | start
import { readFileSync, writeFileSync } from "node:fs";
const [quelle, ziel, variante] = process.argv.slice(2);
const weg = { env: String.raw`"ls\nenv\nls", `, start: `"supabase start && scripts/stack-status.sh >/dev/null", ` }[variante];
const src = readFileSync(quelle, "utf8");
const n = src.split(weg).length - 1;
if (n !== 1) { console.log(`Stelle ${n}-mal gefunden, erwartet 1`); process.exit(1); }
writeFileSync(ziel, src.replace(weg, ""));
console.log(`Variante ${variante}: Sperrfall entfernt`);
