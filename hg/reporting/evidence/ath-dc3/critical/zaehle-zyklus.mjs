// Zaehlt Runden/Abfragen der Zyklus-Seite mit dem Projektwerkzeug (nur lesen).
// Aufruf: node zaehle-zyklus.mjs <repo-root>
import { resolve } from "node:path";
const root = resolve(process.argv[2]);
const { analysiereSeite, echtesDateisystem } = await import(resolve(root, "scripts/ladezeit/zaehle.mjs"));
const fs = echtesDateisystem(root);
for (const p of ["src/app/training/zyklus/page.tsx", "src/app/training/wellness/page.tsx", "src/app/training/@blatt/(.)wellness/page.tsx"]) {
  const r = analysiereSeite(fs, resolve(root, p));
  console.log(p, JSON.stringify({ runden: r.runden, abfragen: r.abfragen, ohneRiegel: r.ohneRiegel }));
}
