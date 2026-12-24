// Startet ein Angriffsskript, nennt Ausgang und Probenzahl und legt die sortierten Ergebniszeilen
// (Urteil und Probe) in eine Datei. Aufruf: node lauf-angriffe.mjs <skript> <ausgabedatei>
import { spawnSync } from "node:child_process";
import { writeFileSync } from "node:fs";

const [skript, ziel] = process.argv.slice(2);
const r = spawnSync("node", [skript], { encoding: "utf8" });
const zeilen = r.stdout.split("\n").filter((l) => /^(abgewehrt|geht|!!! OFFEN|!!! KAPUTT)/.test(l));
const sortiert = [...zeilen].map((l) => l.replace(/\s+/g, " ").trim()).sort((x, y) => (x < y ? -1 : x > y ? 1 : 0));
writeFileSync(ziel, sortiert.join("\n") + "\n");
const schluss = r.stdout.trim().split("\n").at(-1);
console.log(`Ausgang ${r.status} (Signal ${r.signal}) · Ergebniszeilen ${zeilen.length} · letzte Zeile: ${schluss}`);
console.log(`OFFEN/KAPUTT: ${zeilen.filter((l) => l.startsWith("!!!")).length}`);
if (r.stderr.trim()) console.log(`stderr: ${r.stderr.trim().split("\n")[0]}`);
