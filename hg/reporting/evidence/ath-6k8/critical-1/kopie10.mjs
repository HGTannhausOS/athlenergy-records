// Baut eine Kopie von angriffe.mjs, in der Abschnitt 10 eine Mutante vor jeder
// Probe einspielt (in der Transaktion der Probe, zurueckgerollt). Gibt nur
// Trefferzahlen aus, nie Dateiinhalt.
//   node kopie10.mjs <angriffe.mjs> <repo> <ziel.mjs>
// Aufruf der Kopie: scripts/stack-env.sh node <ziel.mjs> --mutante10 <datei.sql>
import { readFileSync, writeFileSync } from "node:fs";
const [quelle, repo, ziel] = process.argv.slice(2);
let t = readFileSync(quelle, "utf8");
const ersetze = (alt, neu) => {
  const n = t.split(alt).length - 1;
  console.log(`${n}x  ${alt.slice(0, 60).replace(/\n/g, " ")}`);
  if (n !== 1) { console.error("nicht genau einmal"); process.exit(1); }
  t = t.replace(alt, neu);
};
ersetze("// ---------- 10. Eintragen nur, was die App anbietet",
  'const MUT = argv.includes("--mutante10") ? readFileSync(argv[argv.indexOf("--mutante10") + 1], "utf8") + "\\n" : "";\n' +
  'if (MUT) console.log("HINWEIS    Abschnitt 10 mit Mutante");\n' +
  "// ---------- 10. Eintragen nur, was die App anbietet");
ersetze("const v = vorb + s.zeile(p);", "const v = MUT + vorb + s.zeile(p);");
ersetze("position(wer, p, vorb));", "position(wer, p, MUT + vorb));");
ersetze("meta(wer, p, vorb));", "meta(wer, p, MUT + vorb));");
ersetze('meta(atP, betreuer, ""));', "meta(atP, betreuer, MUT));");
ersetze('new URL("../../src/lib/vbgConsent.ts", import.meta.url)', JSON.stringify(`${repo}/src/lib/vbgConsent.ts`));
writeFileSync(ziel, t);
console.log("geschrieben");
