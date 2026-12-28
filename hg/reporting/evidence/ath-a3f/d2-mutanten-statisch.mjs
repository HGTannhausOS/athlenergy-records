// Durchgang 2 (ath-a3f): Mutanten der statischen Pruefung. Je Mutante eine
// Kopie von scripts/test-akte-schreibwege.mjs in d2-kopie/scripts/ (dort liegt
// src/ mit den Faellen von critical), eine Ersetzung, ein Lauf. Gezeigt werden
// nur die Zeilen „FAIL Selbsttest: …“; Vorhersage je Mutante unten.
import { readFileSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
const D = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-a3f/storage/";
const REPO = "/Users/lukaslue/orca/workspaces/athlenergy/ath-a3f/";
const quelle = readFileSync(REPO + "scripts/test-akte-schreibwege.mjs", "utf8");
const M = {
  // erste Definition der Datei statt der naechsten im Block (Stand 22efd93)
  S1: ["defs.reverse().find((d) => imBlock(datei, d.index, pos))", "defs[0]",
    ["F2 zweite Variable gleichen Namens ohne created_by", "F2 Variable nur in einer anderen Funktion"]],
  // Zuweisungen patch.x = … nicht gelesen
  S2: ['"g"))) keys.add(m[1]);', '"g"))) void m;', ["F3 Zuweisung patch.text"]],
  // `as const` nicht als Tabelle gelesen
  S3: ["(?:\\s+as\\s+const)?$/", "$/", ["heile Fassung", "F6 as const", "Befehle aus nachher gelesen"]],
  // Builder ohne Befehl nicht gemeldet
  S4: ["    if (!v) {\n      fehler.push(", "    if (!v) {\n      void (", ["F1 Builder in einer Variablen"]],
};
let schlecht = 0;
const nur = process.argv.slice(2);
for (const [id, [alt, neu, rot]] of Object.entries(M)) {
  if (nur.length && !nur.includes(id)) continue;
  if (quelle.split(alt).length !== 2) { console.log(`${id}: Ersetzung nicht genau einmal gefunden`); schlecht++; continue; }
  const datei = `${D}d2-kopie/scripts/mutante-${id}.mjs`;
  writeFileSync(datei, quelle.replace(alt, () => neu));
  const r = spawnSync("node", [datei], { encoding: "utf8", env: { ...process.env,
    AKTE_0166: REPO + "supabase/migrations/0166_akte_nur_was_die_app_anbietet.sql",
    AKTE_0166_RUECKWEG: REPO + "supabase/rueckweg/0166_rueckweg.sql" } });
  const fail = r.stdout.split("\n").filter((l) => l.startsWith("FAIL Selbsttest: ")).map((l) => l.slice(17));
  const ok = fail.length === rot.length && rot.every((x) => fail.includes(x));
  if (!ok) schlecht++;
  console.log(`${id}: vorhergesagt rot ${JSON.stringify(rot)}, gemessen ${JSON.stringify(fail)} – ${ok ? "WIE VORHERGESAGT" : "ANDERS"}`);
}
process.exit(schlecht ? 1 : 0);
