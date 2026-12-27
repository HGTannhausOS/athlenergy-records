// Vergleicht die Aufnahme des alten Skripts mit der des erweiterten fuer die
// gemeinsamen Schluessel (alte 15 Tabellen, alte 14 Rollen). Lesemengen ohne
// die Saatzeilen des neuen Kontos trainer_staff.
//   node regression.mjs <alt.json> <neu.json>
import { readFileSync } from "node:fs";
import { createHash } from "node:crypto";
const [alt, neu] = process.argv.slice(2).map((p) => JSON.parse(readFileSync(p, "utf8")));
const uuid = (s) => { const h = createHash("md5").update(`ath-pz7.14|${s}`).digest("hex"); return `${h.slice(0, 8)}-${h.slice(8, 12)}-${h.slice(12, 16)}-${h.slice(16, 20)}-${h.slice(20)}`; };
let gleich = 0, anders = 0, fehlt = 0;
for (const [k, a] of Object.entries(alt.ergebnis)) {
  const b = neu.ergebnis[k];
  if (b === undefined) { fehlt++; console.log(`fehlt im neuen: ${k}`); continue; }
  let bb = b;
  if (k.endsWith("|lesen") && b.startsWith("ids=")) {
    const t = k.split("|")[1];
    const weg = uuid(`saat|${t}|trainer_staff`);
    bb = "ids=" + b.slice(4).split(",").filter((x) => x && x !== weg).join(",");
  }
  if (a === bb) gleich++; else { anders++; if (anders <= 20) console.log(`anders: ${k}: ${a.slice(0, 60)} -> ${bb.slice(0, 60)}`); }
}
const bestandAnders = Object.keys(alt.bestand).filter((t) => alt.bestand[t] !== neu.bestand[t]);
console.log(`gemeinsame Schluessel ${gleich + anders}, gleich ${gleich}, anders ${anders}, fehlen ${fehlt}; Bestand anders: ${bestandAnders.join(",") || "nein"}`);
process.exit(anders || fehlt || bestandAnders.length ? 1 : 0);
