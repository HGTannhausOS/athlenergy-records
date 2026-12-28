// Vergleicht die Abfragen im Kopf von 0159 mit denen in docs/grosses-update.md
// (Marken 0159-pg-cron und 0159), Leerraum zusammengefasst.
import { readFileSync } from "node:fs";
const repo = "/Users/lukaslue/orca/workspaces/athlenergy/ath-dh4-crit";
const mig = readFileSync(`${repo}/supabase/migrations/0159_nachweise_loeschen.sql`, "utf8");
const doku = readFileSync(`${repo}/docs/grosses-update.md`, "utf8");
const norm = (s) => s.replace(/\s+/g, " ").trim();
const ausDoku = (name) => { const i = doku.indexOf(`<!-- abfrage: ${name} -->`); const a = doku.indexOf("```sql\n", i) + 7; return norm(doku.slice(a, doku.indexOf("```", a))); };
// Kopf: Zeilen, die mit "--   " beginnen, zwischen den Markierungen 1) und "Keine Zeile" bzw. 2) und "`erteilt` false"
const kopf = mig.split("\n").map((z) => z.replace(/^--/, ""));
const block = (von, bis) => { const a = kopf.findIndex((z) => z.includes(von)); const b = kopf.findIndex((z, j) => j > a && z.includes(bis)); return norm(kopf.slice(a + 1, b).join("\n")); };
const k1 = block("1) Gibt es pg_cron", "Keine Zeile: das Projekt");
const k2raw = block("2) Was der erste Lauf leert", "`erteilt` false");
const k2 = k2raw.slice(k2raw.indexOf("select c.status"));
console.log("pg-cron gleich:", k1 === ausDoku("0159-pg-cron"));
console.log("0159 gleich:", k2 === ausDoku("0159"));
if (k2 !== ausDoku("0159")) { console.log(k2); console.log(ausDoku("0159")); }
