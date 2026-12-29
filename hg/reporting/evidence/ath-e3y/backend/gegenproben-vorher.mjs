// Gegenproben für scripts/test-zyklus-zuruecknehmen-vorher.mjs (ath-e3y, backend 1).
// Jede Fassung verdirbt die echte Aktionsdatei an genau einer Stelle; der Test
// muss rot werden, und zwar an der genannten Prüfung.
// Aufruf: node gegenproben-vorher.mjs <worktree>
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { join } from "node:path";
import { spawnSync } from "node:child_process";

const wt = process.argv[2];
const quelle = readFileSync(join(wt, "src/app/training/zyklus/actions.ts"), "utf8");
const out = join(import.meta.dirname, "gegenproben-vorher");
mkdirSync(out, { recursive: true });

const M = [
  ["protokolliert grant statt revoke", 'action: input.on ? "grant" : "revoke",', 'action: "grant",', "entziehen: genau ein Protokolleintrag revoke"],
  ["Löschfehler verschluckt",
    '      .select("id");\n    if (error) return { ok: false, message: error.message };',
    '      .select("id");\n    void error;', "Löschen scheitert: rohe Meldung"],
  ["Löschen ohne Spielerfilter", '      .delete()\n      .eq("player_id", me.id)\n', '      .delete()\n', "entziehen: genau diese Freigabe weg, alle anderen da"],
  ["0 Zeilen protokolliert", '    if (!weg || weg.length === 0) return { ok: true, message: "Keine Freigabe vorhanden." };\n', "", "keine Freigabe: kein Protokolleintrag"],
  ["Protokollfehler verschluckt", "  mussKlappen(\n", "  ((a: unknown, _w: string) => a)(\n", "Protokoll scheitert: die Aktion wirft"],
  ["mit dem Dienstzugang", "  const supabase = createClient();\n  if (input.on) {", "  const supabase = createAdminClient();\n  if (input.on) {", "entziehen: schreibt nur mit dem Zugang der Spielerin"],
  ["Zurücknehmen nur an Zuständige (B-02 gebrochen)", "  if (input.on) {\n    let eligible", "  if (true) {\n    let eligible", "entziehen: Antwort"],
  ["Meldung entziehen geändert", '"Freigabe entzogen."', '"Entzogen."', "entziehen: Antwort"],
  ["VBG Zeitpunkt bleibt", "vbg_export_at: on ? nowIso : null,", "vbg_export_at: nowIso,", "VBG widerrufen: eigene Zeile aus, ohne Zeitpunkt, Rest bleibt"],
  ["VBG Fehler verschluckt",
    '    { onConflict: "player_id" }\n  );\n  if (error) return { ok: false, message: error.message };\n  revalidatePath("/training/zyklus");\n  return {\n    ok: true,\n    message: on',
    '    { onConflict: "player_id" }\n  );\n  void error;\n  revalidatePath("/training/zyklus");\n  return {\n    ok: true,\n    message: on', "VBG Schreiben scheitert: rohe Meldung"],
  ["VBG Meldung geändert", '"Freigabe widerrufen."', '"Widerrufen."', "VBG widerrufen: Antwort"],
];

let schlecht = 0;
M.forEach(([name, alt, neu, mussRot], i) => {
  if (quelle.split(alt).length !== 2) { console.log(`FEHLT  ${name}: Stelle nicht genau einmal`); schlecht++; return; }
  const datei = join(out, `actions-${i}.ts`);
  writeFileSync(datei, quelle.replace(alt, neu));
  const r = spawnSync("node", [join(wt, "scripts/test-zyklus-zuruecknehmen-vorher.mjs")], {
    env: { ...process.env, ZYKLUS_AKTIONEN_DATEI: datei }, encoding: "utf8",
  });
  const rot = r.status !== 0 && r.stderr.includes(`FAIL ${mussRot}\n`);
  if (!rot) schlecht++;
  console.log(`${rot ? "ROT ok" : "NICHT ROT"}  ${name}  (Exit ${r.status}; erwartet rot an „${mussRot}“; letzte Zeile: ${r.stdout.trim().split("\n").pop()})`);
});
// Heile Fassung über denselben Weg: muss grün sein.
const heil = join(out, "actions-heil.ts");
writeFileSync(heil, quelle);
const h = spawnSync("node", [join(wt, "scripts/test-zyklus-zuruecknehmen-vorher.mjs")], { env: { ...process.env, ZYKLUS_AKTIONEN_DATEI: heil }, encoding: "utf8" });
console.log(`heile Kopie: Exit ${h.status}, ${h.stdout.trim()}`);
if (h.status !== 0) schlecht++;
console.log(schlecht === 0 ? `ALLE ${M.length} Gegenproben rot, heile Kopie gruen` : `${schlecht} Probleme`);
process.exit(schlecht === 0 ? 0 : 1);
