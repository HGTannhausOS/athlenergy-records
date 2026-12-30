// Baut aus scripts/test-konto-der-seite.mjs eine Fassung mit der ALTEN
// Erkennung (Regex am Dateianfang, nicht aufgelöste Pfade übersprungen, keine
// Suche nach eingebetteten Aktionen), damit sich zeigt, dass die neuen
// Gegenproben gegen die alte Prüfung rot werden. Nur für scratch.
import { readFileSync, writeFileSync } from "node:fs";
const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-0ntu-tab-konto";
let s = readFileSync(`${WT}/scripts/test-konto-der-seite.mjs`, "utf8");
const ers = (alt, neu) => {
  const n = s.split(alt).length - 1;
  if (n !== 1) throw new Error(`${n}x: ${alt}`);
  s = s.replace(alt, () => neu);
};
ers('const root = resolve(import.meta.dirname, "..");', `const root = ${JSON.stringify(WT)};`);
ers('import ts from "typescript";', `import ts from ${JSON.stringify(`${WT}/node_modules/typescript/lib/typescript.js`)};`);
ers("istServer.set(d, hatServerDirektive(quelle(d).statements))", "istServer.set(d, /^\\s*([\"'])use server\\1/.test(lies(d)))");
ers("if (ziel === null) { unaufgeloest.push(`${rel(d)}: ${von}`); continue; }", "if (ziel === null) continue;");
ers("    eingebettet.push(...eingebetteteAktionen(quelle(d)).map((z) => `${rel(d)}:${z}`));\n", "");
writeFileSync(process.argv[2], s);
console.log("geschrieben:", process.argv[2]);
