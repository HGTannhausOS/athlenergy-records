// N2 (critical ath-pz7.17, Runde 2): zwei Mutationen des Rueckwegs 0155, je
// als eigene Datei im Scratch. Jede Ersetzung muss GENAU einmal greifen,
// sonst Abbruch (sonst waere die Mutation still keine).
//   R1: in der Unterschied-Schleife gibt der Zweig „dazu“ nur noch PUBLIC
//       zurueck, anon nicht (y.grantee in (0)).
//   R2: der Block „Was Schritt 3 gegeben hat, zuruecknehmen“ laeuft nicht.
import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

const quelle = process.argv[2];
const hier = import.meta.dirname;
const text = readFileSync(quelle, "utf8");

function ersetze(t, alt, neu) {
  const n = t.split(alt).length - 1;
  if (n !== 1) throw new Error(`erwartet genau 1 Treffer, gefunden ${n}: ${alt.slice(0, 60)}`);
  return t.replace(alt, neu);
}

const r1 = ersetze(text,
  "      where y.grantee in (0, anon_oid)\n        and not exists (select 1 from aclexplode(nullif(ist, '{}')) x",
  "      where y.grantee in (0) -- MUTATION R1\n        and not exists (select 1 from aclexplode(nullif(ist, '{}')) x");
writeFileSync(join(hier, "rueckweg-r1.sql"), r1);

const r2 = ersetze(text,
  "  if to_regclass('rechte_sicherung.gegeben_0155') is not null then\n    for g in",
  "  if false and to_regclass('rechte_sicherung.gegeben_0155') is not null then -- MUTATION R2\n    for g in");
writeFileSync(join(hier, "rueckweg-r2.sql"), r2);
console.log("R1 und R2 geschrieben");
