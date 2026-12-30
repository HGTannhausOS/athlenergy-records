// Runden, Abfragen, ohne Riegel fuer die beiden Akten-Seiten (zaehle.mjs).
import { join } from "node:path";
const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-9t7-akte-nicht-freigegeben";
const { analysiereSeite, echtesDateisystem, PROTOKOLL } = await import(join(WT, "scripts/ladezeit/zaehle.mjs"));
const fs = echtesDateisystem(WT);
for (const s of ["admin", "physio"]) {
  PROTOKOLL.length = 0;
  const a = analysiereSeite(fs, join(WT, `src/app/${s}/akte/[playerId]/page.tsx`));
  console.log(`/${s}/akte/[playerId]`, JSON.stringify(a));
  for (const p of PROTOKOLL.filter((p) => p.datei.includes("cycleFlagsServer"))) console.log("   ", p.datei, p.zeile, p.art);
}
