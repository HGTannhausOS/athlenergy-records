// Mutanten von Abschnitt 9 auf einer Kopie (nie im Worktree). Aufruf:
//   node mutante-abschnitt9.mjs <quelle> <ziel> <art>
// art: signatur  – am Anker zaehlt jede Signatur (alter Stand, Befund 2)
//      alter     – jedes alter loest auf (alter Stand)
import { readFileSync, writeFileSync } from "node:fs";
const [quelle, ziel, art] = process.argv.slice(2);
let s = readFileSync(quelle, "utf8");
const ersetze = (alt, neu) => {
  const n = s.split(alt).length - 1;
  if (n !== 1) { console.error(`Ziel ${n}-mal gefunden: ${alt}`); process.exit(2); }
  s = s.replace(alt, neu);
};
if (art === "signatur") ersetze("namen.includes(name) && (name !== SPERRE_ANKER || typen == null || typen === SPERRE_SIGNATUR)", "namen.includes(name)");
else if (art === "alter") ersetze("if (/^\\s*(?:rename\\s+to|set\\s+schema)\\b/i.test(rest)) entfernt.add(name);", "if (true) entfernt.add(name);");
else { console.error("art?"); process.exit(2); }
writeFileSync(ziel, s);
console.log(`Mutante ${art} -> ${ziel}`);
