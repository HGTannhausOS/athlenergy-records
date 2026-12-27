// ohneRiegel je Abfrage fuer /admin/progress (analysiereSeite + PROTOKOLL aus zaehle.mjs).
// Aufruf: node riegel.mjs <wurzel>
import { join } from "node:path";
import { pathToFileURL } from "node:url";

const root = process.argv[2];
const { analysiereSeite, echtesDateisystem, PROTOKOLL } = await import(pathToFileURL(join(root, "scripts/ladezeit/zaehle.mjs")).href);
const fs = echtesDateisystem(root);
const a = analysiereSeite(fs, join(root, "src/app/admin/progress/page.tsx"));
console.log("/admin/progress", JSON.stringify(a));
const gesehen = new Set();
for (const p of PROTOKOLL) {
  if (!/saetzeJeUebung|diagnostics\/laden/.test(p.datei)) continue;
  const k = `${p.datei}:${p.zeile} ${p.art}`;
  if (gesehen.has(k)) continue;
  gesehen.add(k);
  console.log(k);
}
