// Gegenproben, Durchgang 2 (ath-dc3): verdorbene Fassungen der UMGEBAUTEN
// Aktionsdatei, je eine eigene Kopie in fassungen-2/, gegen den unveraenderten
// Festhalte-Test scripts/test-zyklus-morgencheck-vorher.mjs (ueber
// TAGES_AKTIONEN_DATEI). Jede muss an den genannten Pruefungen rot werden.
// Aufruf: node gegenproben-2.mjs <worktree>
import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { spawnSync } from "node:child_process";

const wt = process.argv[2];
const hier = import.meta.dirname;
const echt = readFileSync(join(wt, "src/app/training/wellness/tages-actions.ts"), "utf8");
function verdirb(ersetzungen) {
  let s = echt;
  for (const [alt, neu] of ersetzungen) {
    if (s.split(alt).length !== 2) throw new Error(`Stelle nicht genau einmal: ${alt.slice(0, 60)}`);
    s = s.replace(alt, () => neu);
  }
  return s;
}
const PRUEF = "  const z = input.zyklus;\n  if (z) {\n    const zyklusFehler = pruefeZyklusTag(z);\n    if (zyklusFehler) return { ok: false, message: zyklusFehler };\n  }\n";
const FASSUNGEN = [
  ["00-unveraendert", echt, []],
  ["01-zykluspruefung-nach-wellness", verdirb([
    [PRUEF, "  const z = input.zyklus;\n"],
    ["  // ---------- Zyklus ----------\n", "  // ---------- Zyklus ----------\n  if (z) {\n    const zf = pruefeZyklusTag(z);\n    if (zf) return { ok: false, message: zf };\n  }\n"],
  ]), ["A Symptomstärke 0: kein Schreibzugriff", "A Posten Produkt unbekannt: kein Schreibzugriff"]],
  ["02-schrittname-geaendert", verdirb([['      "Symptome schreiben"\n', '      "Symptome speichern"\n']]), ["G Symptome schreiben scheitert: Meldung"]],
  ["03-zyklus-ohne-await", verdirb([["  if (z) await schreibeZyklusTag(", "  if (z) void schreibeZyklusTag("]]), ["G Zyklus-Check-in schreiben scheitert: Meldung"]],
];
const aus = [];
for (const [name, text, erwartet] of FASSUNGEN) {
  const datei = join(hier, "fassungen-2", `${name}.ts`);
  writeFileSync(datei, text);
  const r = spawnSync("node", [join(wt, "scripts/test-zyklus-morgencheck-vorher.mjs")], {
    cwd: wt, env: { ...process.env, TAGES_AKTIONEN_DATEI: datei }, encoding: "utf8",
  });
  const rot = (r.stdout.match(/^FAIL .*/gm) ?? []).map((l) => l.slice(5));
  const fehlt = erwartet.filter((e) => !rot.some((l) => l.startsWith(e)));
  const zeile = `${name}: Ausgang ${r.status}, rot ${rot.length}${fehlt.length ? `, NICHT rot: ${fehlt.join(" | ")}` : ""}\n  ${rot.slice(0, 8).join("\n  ")}\n  letzte Zeile: ${r.stdout.trim().split("\n").pop()}`;
  aus.push(zeile);
  console.log(zeile);
}
writeFileSync(join(hier, "gegenproben-2-ergebnis.txt"), aus.join("\n") + "\n");
