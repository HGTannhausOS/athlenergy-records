// Mutationen des Fahrplans fuer Abschnitt 4 von scripts/test-migrations.mjs.
// Liest docs/grosses-update.md aus dem Worktree (nur lesen), schreibt Kopien
// in den Scratch und laesst test-migrations.mjs je Kopie einmal laufen
// (FAHRPLAN=<kopie>). Aufruf aus dem Worktree: node <dieses Skript>
import { readFileSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

const scratch = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-4r3-crit/critical";
const orig = readFileSync("docs/grosses-update.md", "utf8");

function ohneZeile(text, start) {
  const zeilen = text.split("\n");
  const i = zeilen.findIndex((z) => z.startsWith(start));
  if (i < 0) throw new Error("nicht gefunden: " + start);
  zeilen.splice(i, 1);
  return zeilen.join("\n");
}

const uebersichtAnfang = orig.indexOf("### 2.1 Übersicht");
const uebersichtEnde = orig.indexOf("### 2.2 Schritt 1");

const varianten = [
  ["M0 heil", orig, 0],
  ["M1 nur Zeile 0145 der Uebersicht 2.1 entfernt", (() => {
    const kopf = orig.slice(0, uebersichtAnfang);
    const teil = orig.slice(uebersichtAnfang, uebersichtEnde);
    const rest = orig.slice(uebersichtEnde);
    return kopf + ohneZeile(teil, "| 0145 |") + rest;
  })(), 1],
  ["M2 ganze Uebersicht 2.1 entfernt", orig.slice(0, uebersichtAnfang) + orig.slice(uebersichtEnde), 1],
  ["M3 Haken 0145 in Schritt 2 entfernt (Dateiname)", orig.replace(
    "- [ ] `supabase/migrations/0145_uebungshistorie.sql` – zwei Funktionen für\n      die Übungshistorie. Meldet sie `column l.weight_left does not exist`,\n      fehlt 0134.\n", ""), 1],
  ["M4 Marke mit unlesbarem Teil", orig.replace("0143, 0144 (Stand", "0143, 0144, etwa 0150 (Stand"), 1],
  ["M5 Marke mit Rueckwaerts-Bereich", orig.replace("0137–0141, 0143, 0144", "0137–0141, 0144–0143"), 1],
  ["M6 Tabellenzeile fuer fehlende Migration", orig.replace("| 0153 | Leseregeln", "| 0199 | erfunden | – | – | – | – |\n| 0153 | Leseregeln"), 1],
  ["M7 Marke auf zwei Zeilen umbrochen", orig.replace("0137–0141, 0143, 0144 (Stand", "0137–0141,\n0143, 0144 (Stand"), 1],
  ["M8 Rueckweg-Tabelle 2.6 und Uebersicht 2.1 ohne 0145", (() => {
    let t = orig.slice(0, uebersichtAnfang) + ohneZeile(orig.slice(uebersichtAnfang, uebersichtEnde), "| 0145 |") + orig.slice(uebersichtEnde);
    return ohneZeile(t, "| 0145 |");
  })(), 1],
];

for (const [name, text, soll] of varianten) {
  if (text === orig && name !== "M0 heil") { console.log(`${name}: MUTATION GRIFF NICHT`); continue; }
  const pfad = join(scratch, `fahrplan-${name.split(" ")[0]}.md`);
  writeFileSync(pfad, text);
  const r = spawnSync("node", ["scripts/test-migrations.mjs"], { env: { ...process.env, FAHRPLAN: pfad }, encoding: "utf8" });
  const fahrplanZeilen = (r.stdout + r.stderr).split("\n").filter((z) => /Fahrplan|weder|Marke|Tabellenzeile|Dateiname|UND/.test(z) && !/Selbsttest/.test(z));
  console.log(`${name}: exit ${r.status} (erwartet ${soll === 0 ? "0" : "≠0"}) ${(soll === 0) === (r.status === 0) ? "wie erwartet" : "ABWEICHUNG"}`);
  for (const z of fahrplanZeilen.slice(0, 4)) console.log("    " + z.trim());
}
