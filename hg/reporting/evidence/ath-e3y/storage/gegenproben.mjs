// Gegenproben fuer scripts/sicherheit/zuruecknehmen.mjs (storage ath-e3y, Durchgang 1).
// Verdirbt den ECHTEN Kern src/lib/cycle/zuruecknehmen.ts je an einer Stelle,
// schreibt die Fassung hierher (gegenproben/<name>.ts) und laesst die Probe
// mit --kern <fassung> laufen, eine nach der anderen. Verlangt: Exit 1 (nicht 2)
// und JEDE vorhergesagte Pruefung rot. Dazu eine heile Kopie ueber denselben
// Weg: Exit 0.
// Aufruf: scripts/stack-env.sh node <dieser Pfad> <worktree>
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { join, resolve } from "node:path";
import { spawnSync } from "node:child_process";

const root = resolve(process.argv[2] ?? ".");
const hier = import.meta.dirname;
const aus = join(hier, "gegenproben");
mkdirSync(aus, { recursive: true });
const kern = readFileSync(join(root, "src/lib/cycle/zuruecknehmen.ts"), "utf8");

function ersetze(text, alt, neu) {
  const n = text.split(alt).length - 1;
  if (n !== 1) throw new Error(`Ersetzung trifft ${n}-mal statt einmal: ${alt.slice(0, 60)}`);
  return text.replace(alt, neu);
}

const FASSUNGEN = [
  { name: "heil", text: kern, exit: 0, rot: [] },
  {
    name: "M1-loescht-nichts",
    text: ersetze(kern, '.eq("category", category)\n    .select("id");', '.eq("category", "keine")\n    .select("id");'),
    exit: 1,
    rot: [
      "freigabeZuruecknehmen S1 detail → „Freigabe zurückgenommen.“",
      "nachher: S1 liest von A checkins nicht mehr",
      "nachher: S2 liest von A checkins nicht mehr",
      "nachher: S1 liest von A settings nicht mehr",
      "nachher: S1 liest von A freigaben nicht mehr",
      "A cycle_access_grants: keine mehr",
      "Protokoll A: genau eine Zeile revoke",
      "Lader als A nachher",
    ],
  },
  {
    name: "M2-ohne-spielerfilter",
    text: ersetze(kern, '.eq("player_id", playerId)\n    .eq("staff_id", staffId)', '.eq("staff_id", staffId)'),
    exit: 1,
    rot: ["nachher: S1 liest von B checkins wie vorher", "nachher: S1 liest von B settings wie vorher", "B cycle_access_grants unveraendert"],
  },
  {
    name: "M3-falsche-spielerin",
    text: ersetze(kern, '.eq("player_id", playerId)\n    .eq("staff_id", staffId)', '.neq("player_id", playerId)\n    .eq("staff_id", staffId)'),
    exit: 1,
    rot: [
      "nachher: S1 liest von A checkins nicht mehr",
      "nachher: S2 liest von A checkins nicht mehr",
      "nachher: S1 liest von B checkins wie vorher",
      "B cycle_access_grants unveraendert",
      "freigabeZuruecknehmen S2 detail → „Freigabe zurückgenommen.“",
      "Protokoll A: genau eine Zeile revoke",
    ],
  },
  {
    name: "M4-ohne-protokoll",
    text: ersetze(kern, "if (n === 0) return 0;", "if (n >= 0) return n;"),
    exit: 1,
    rot: ["Protokoll A: genau eine Zeile revoke"],
  },
  {
    name: "M5-vbg-bleibt-an",
    text: ersetze(kern, ".update({ vbg_export_ok: false,", ".update({ vbg_export_ok: true,"),
    exit: 1,
    rot: ["A cycle_settings: VBG aus", "VBG zweimal", "Lader als A nachher"],
  },
  {
    // Falsche Spielerin bei der VBG-Freigabe, auf die Wegwerf-Mannschaft
    // begrenzt: Ohne Filter traefe die Fassung jede Demo-Spielerin.
    name: "M6-vbg-ganze-mannschaft",
    text: ersetze(
      kern,
      '  const { data, error } = await client\n    .from("cycle_settings")',
      '  const { data: ich } = await client.from("profiles").select("team_id").eq("id", playerId).single();\n  const { data: kader } = await client.from("profiles").select("id").eq("team_id", (ich as { team_id: string }).team_id);\n  const { data, error } = await client\n    .from("cycle_settings")'
    ).replace(
      '.eq("player_id", playerId)\n    .eq("vbg_export_ok", true)',
      '.in("player_id", (kader ?? []).map((k: { id: string }) => k.id))\n    .eq("vbg_export_ok", true)'
    ),
    exit: 1,
    rot: ["B cycle_settings unveraendert"],
  },
];
// M6: die zweite Ersetzung muss gegriffen haben.
if (!FASSUNGEN.at(-1).text.includes('.in("player_id"')) throw new Error("M6: zweite Ersetzung griff nicht");

let schlecht = 0;
for (const f of FASSUNGEN) {
  const datei = join(aus, `${f.name}.ts`);
  writeFileSync(datei, f.text);
  const t0 = Date.now();
  const r = spawnSync(process.execPath, [join(root, "scripts/sicherheit/zuruecknehmen.mjs"), "--kern", datei, "-q"], { cwd: root, env: process.env, encoding: "utf8", timeout: 600000 });
  writeFileSync(join(aus, `${f.name}.aus.txt`), `exit ${r.status}\n--- stdout\n${r.stdout}\n--- stderr\n${r.stderr}`);
  const fehl = r.stdout.split("\n").filter((z) => z.startsWith("!!! FEHL"));
  const fehlend = f.rot.filter((label) => !fehl.some((z) => z.includes(label)));
  const ok = r.status === f.exit && fehlend.length === 0 && (f.exit === 0 ? fehl.length === 0 : fehl.length > 0);
  if (!ok) schlecht++;
  console.log(`${ok ? "ok  " : "FEHL"} ${f.name}: exit ${r.status} (erwartet ${f.exit}), ${fehl.length} rote Pruefungen, vorhergesagt ${f.rot.length}, davon nicht rot ${fehlend.length}${fehlend.length ? `: ${fehlend.join(" | ")}` : ""} (${((Date.now() - t0) / 1000).toFixed(1)} s)`);
  console.log(`     letzte Zeile: ${r.stdout.trim().split("\n").at(-1)}`);
  if (r.stderr.trim()) console.log(`     stderr: ${r.stderr.trim().split("\n").slice(-2).join(" / ")}`);
}
console.log(schlecht ? `${schlecht} Fassungen NICHT wie vorhergesagt` : `ALLE ${FASSUNGEN.length - 1} Gegenproben rot wie vorhergesagt, heile Kopie gruen`);
process.exit(schlecht ? 1 : 0);
