// Listet zu jeder exportierten Aktion der 21 geänderten Aktionsdateien alle Aufrufer
// ausserhalb der Aktionsdateien (Komponenten und Seiten) mit Datei:Zeile.
import { readFileSync, readdirSync, statSync } from "node:fs";
import { join } from "node:path";

const wurzel = process.argv[2];
const dateien = [
  "src/app/admin/blocks/actions.ts",
  "src/app/admin/briefing-actions.ts",
  "src/app/admin/groups/actions.ts",
  "src/app/admin/live/actions.ts",
  "src/app/admin/monitoring/tracker/actions.ts",
  "src/app/admin/monitoring/tracker/daten-actions.ts",
  "src/app/admin/plans/actions.ts",
  "src/app/admin/players/actions.ts",
  "src/app/admin/players/import-actions.ts",
  "src/app/admin/progress/diagnostics-actions.ts",
  "src/app/admin/progress/reference-actions.ts",
  "src/app/admin/progress/vbg/consent-actions.ts",
  "src/app/admin/progress/vbg/export-actions.ts",
  "src/app/admin/teams/actions.ts",
  "src/app/admin/templates/actions.ts",
  "src/app/akte/actions.ts",
  "src/app/hub/actions.ts",
  "src/app/training/actions.ts",
  "src/app/training/wellness/tages-actions.ts",
];

const namen = new Map(); // name -> datei
for (const d of dateien) {
  const text = readFileSync(join(wurzel, d), "utf8");
  for (const m of text.matchAll(/export\s+async\s+function\s+([A-Za-z0-9_]+)/g)) {
    namen.set(m[1], d);
  }
}

function alle(ordner, aus = []) {
  for (const e of readdirSync(ordner)) {
    const p = join(ordner, e);
    const s = statSync(p);
    if (s.isDirectory()) alle(p, aus);
    else if (/\.(tsx?|mts)$/.test(e)) aus.push(p);
  }
  return aus;
}

const treffer = [];
for (const p of alle(join(wurzel, "src"))) {
  const rel = p.slice(wurzel.length + 1);
  if (/actions?[^/]*\.ts$/.test(rel) && !rel.endsWith(".tsx")) continue; // Aktionsdateien selbst
  const zeilen = readFileSync(p, "utf8").split("\n");
  zeilen.forEach((z, i) => {
    for (const [n, d] of namen) {
      const re = new RegExp(`(?<![A-Za-z0-9_.])${n}\\s*\\(`);
      if (re.test(z) && !/^\s*(\/\/|\*)/.test(z) && !/^\s*(export )?(async )?function /.test(z)) {
        treffer.push(`${rel}:${i + 1}\t${n}\t${z.trim().slice(0, 110)}`);
      }
    }
  });
}
treffer.sort();
console.log(treffer.join("\n"));
console.log(`\n${treffer.length} Treffer, ${namen.size} Aktionen`);
