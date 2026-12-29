// Gegenproben fuer den Kontowechsel in scripts/sicherheit/zuruecknehmen.mjs
// (storage ath-e3y, Durchgang 2). Der Vergleich `kontoId` gegen die Sitzung
// steht in src/app/expired/actions.ts, nicht im Kern: Verdorben wird deshalb
// eine KOPIE der Aktionen, je an einer Stelle, geschrieben nach
// gegenproben-2/<name>.ts und mit --aktionen <kopie> geladen, eine nach der
// anderen. Die echte Datei bleibt unberuehrt.
// Verlangt: Exit 1 (nicht 2), JEDE vorhergesagte Pruefung rot und jede als
// gruen genannte Pruefung NICHT rot (so ist der Befund auf die Aktion
// eingegrenzt, deren Vergleich fehlt). Dazu eine heile Kopie ueber denselben
// Weg: Exit 0, nichts rot.
// Aufruf: scripts/stack-env.sh node <dieser Pfad> <worktree>
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { join, resolve } from "node:path";
import { spawnSync } from "node:child_process";

const root = resolve(process.argv[2] ?? ".");
const hier = import.meta.dirname;
const aus = join(hier, "gegenproben-2");
mkdirSync(aus, { recursive: true });
const echt = join(root, "src/app/expired/actions.ts");
const aktionen = readFileSync(echt, "utf8");

function ersetze(text, alt, neu) {
  const n = text.split(alt).length - 1;
  if (n !== 1) throw new Error(`Ersetzung trifft ${n}-mal statt einmal: ${alt.slice(0, 60)}`);
  return text.replace(alt, neu);
}
const VERGLEICH = "      if (geladenFuer !== playerId) return { ok: false, message: ANDERES_KONTO };\n";
const FREIGABE = [
  "Seite A, Sitzung B, freigabeZuruecknehmen: Absage „anderes Konto“",
  "Seite A, Sitzung B, freigabeZuruecknehmen: B unveraendert (sieben Tabellen)",
  "Seite A, Sitzung B, freigabeZuruecknehmen: kein neuer Protokolleintrag",
];
const VBG = [
  "Seite A, Sitzung B, vbgFreigabeZuruecknehmen: Absage „anderes Konto“",
  "Seite A, Sitzung B, vbgFreigabeZuruecknehmen: B unveraendert (sieben Tabellen)",
];
const IMMER_GRUEN = [
  "Seite A, Sitzung B, freigabeZuruecknehmen: A unveraendert (sieben Tabellen)",
  "Seite A, Sitzung B, vbgFreigabeZuruecknehmen: A unveraendert (sieben Tabellen)",
  "Seite A, Sitzung B: beide Absagen laden /expired neu",
  "Aufbau: eigeneSitzung() aus den Cookies von B",
];

const FASSUNGEN = [
  { name: "heil", text: aktionen, exit: 0, rot: [], gruen: [] },
  {
    name: "M7-freigabe-ohne-kontovergleich",
    text: ersetze(aktionen, VERGLEICH + "      try {\n        const n = await zyklusFreigabeZuruecknehmen", "      try {\n        const n = await zyklusFreigabeZuruecknehmen"),
    exit: 1,
    rot: FREIGABE,
    // Die VBG-Aktion hat ihren Vergleich noch: ihre Absage bleibt gruen.
    gruen: [...IMMER_GRUEN, "Seite A, Sitzung B, vbgFreigabeZuruecknehmen: Absage „anderes Konto“"],
  },
  {
    name: "M8-vbg-ohne-kontovergleich",
    text: ersetze(aktionen, VERGLEICH + "      try {\n        const n = await vbgZuruecknehmen", "      try {\n        const n = await vbgZuruecknehmen"),
    exit: 1,
    rot: VBG,
    gruen: [...IMMER_GRUEN, ...FREIGABE],
  },
];

let schlecht = 0;
for (const f of FASSUNGEN) {
  const datei = join(aus, `${f.name}.ts`);
  writeFileSync(datei, f.text);
  const t0 = Date.now();
  const r = spawnSync(process.execPath, [join(root, "scripts/sicherheit/zuruecknehmen.mjs"), "--aktionen", datei, "-q"], { cwd: root, env: process.env, encoding: "utf8", timeout: 600000 });
  writeFileSync(join(aus, `${f.name}.aus.txt`), `exit ${r.status}\n--- stdout\n${r.stdout}\n--- stderr\n${r.stderr}`);
  const fehl = r.stdout.split("\n").filter((z) => z.startsWith("!!! FEHL"));
  const fehlend = f.rot.filter((label) => !fehl.some((z) => z.includes(label)));
  const zuviel = f.gruen.filter((label) => fehl.some((z) => z.includes(label)));
  const geladen = r.stdout.includes(`Aktionen: ${datei} (Gegenprobe)`);
  const ok = geladen && r.status === f.exit && fehlend.length === 0 && zuviel.length === 0 && (f.exit === 0 ? fehl.length === 0 : fehl.length > 0);
  if (!ok) schlecht++;
  console.log(`${ok ? "ok  " : "FEHL"} ${f.name}: Kopie geladen ${geladen}, exit ${r.status} (erwartet ${f.exit}), ${fehl.length} rote Pruefungen, vorhergesagt ${f.rot.length}, davon nicht rot ${fehlend.length}${fehlend.length ? `: ${fehlend.join(" | ")}` : ""}; muss gruen ${f.gruen.length}, davon rot ${zuviel.length}${zuviel.length ? `: ${zuviel.join(" | ")}` : ""} (${((Date.now() - t0) / 1000).toFixed(1)} s)`);
  console.log(`     letzte Zeile: ${r.stdout.trim().split("\n").at(-1)}`);
  if (r.stderr.trim()) console.log(`     stderr: ${r.stderr.trim().split("\n").slice(-2).join(" / ")}`);
}
// Die echte Datei ist dieselbe wie vor dem Lauf.
const nachher = readFileSync(echt, "utf8");
if (nachher !== aktionen) { console.log("FEHL: src/app/expired/actions.ts hat sich waehrend des Laufs geaendert"); schlecht++; }
console.log(schlecht ? `${schlecht} Fassungen NICHT wie vorhergesagt` : `ALLE ${FASSUNGEN.length - 1} Gegenproben rot wie vorhergesagt, heile Kopie gruen`);
process.exit(schlecht ? 1 : 0);
