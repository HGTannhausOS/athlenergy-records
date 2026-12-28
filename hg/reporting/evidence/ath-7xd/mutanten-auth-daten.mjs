// Mutanten fuer Abschnitt 4 (auth.ts vor ath-7xd) und fuer die Falldatei.
// VORHERSAGE (vor dem ersten Lauf geschrieben): genau diese FAIL-Zeilen.
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const hier = dirname(fileURLToPath(import.meta.url));
const root = process.cwd();
mkdirSync(join(hier, "mutanten"), { recursive: true });
const auth = readFileSync(join(root, "src/lib/auth.ts"), "utf8");
const json = readFileSync(join(root, "scripts/testdaten/zugang-frist.json"), "utf8");
const beide = (praefix, name) => [`${praefix} (Einbettung als objekt): ${name}`, `${praefix} (Einbettung als liste): ${name}`];
const ZITAT = ["Zitat im Kopf = src/lib/auth.ts Zeilen 72-97, Wort fuer Wort", "auth.ts: der Block ist das Zitat"];
const ALT = (n) => beide("auth.ts vor ath-7xd", n);

const MUTANTEN = [
  {
    name: "A1 auth.ts: <= beim eigenen Datum", option: "--auth", quelle: auth, datei: "A1-auth.ts",
    alt: "let blocked = p.access_until != null && p.access_until < today;",
    neu: "let blocked = p.access_until != null && p.access_until <= today;",
    rot: [...ZITAT, ...ALT("eigenes Datum heute"), ...ALT("Winter 23:30"), ...ALT("Silvester 23:59")],
  },
  {
    name: "A2 auth.ts: Mannschaft und Verein nie gelesen", option: "--auth", quelle: auth, datei: "A2-auth.ts",
    alt: "if (!blocked && p.team_id) {",
    neu: "if (false) {",
    rot: [...ZITAT, ...ALT("Mannschaft gestern"), ...ALT("Verein gestern"), ...ALT("eigenes Datum morgen, Mannschaft gestern"), ...ALT("Mannschaft morgen, Verein gestern")],
  },
  {
    name: "D1 Falldatei: bisAth7xd am fuenfstelligen Jahr fehlt", option: "--faelle", quelle: json, datei: "D1-faelle.json",
    alt: "\"gesperrt\": false, \"bisAth7xd\": true,",
    neu: "\"gesperrt\": false,",
    rot: [...ALT("fuenfstelliges Jahr"), "genau ein Fall weicht von auth.ts ab: das fuenfstellige Jahr"],
  },
  {
    name: "D2 Falldatei: Mannschaft heute als gesperrt erwartet", option: "--faelle", quelle: json, datei: "D2-faelle.json",
    alt: "\"mannschaft\": \"2027-01-01\", \"verein\": null, \"mitMannschaft\": true, \"profilVerein\": null, \"gesperrt\": false,",
    neu: "\"mannschaft\": \"2027-01-01\", \"verein\": null, \"mitMannschaft\": true, \"profilVerein\": null, \"gesperrt\": true,",
    rot: ["zugangAbgelaufen: Mannschaft heute", ...beide("zugangAbgelaufen(fristAusProfil)", "Mannschaft heute"), ...ALT("Mannschaft heute")],
  },
];

let alleOk = true;
for (const m of MUTANTEN) {
  const anzahl = m.quelle.split(m.alt).length - 1;
  if (anzahl !== 1) { console.log(`${m.name}: Muster ${anzahl}× gefunden – nicht angewandt`); alleOk = false; continue; }
  const pfad = join(hier, "mutanten", m.datei);
  writeFileSync(pfad, m.quelle.replace(m.alt, m.neu));
  const r = spawnSync(process.execPath, [join(root, "scripts/test-zugang-frist.mjs"), m.option, pfad], { cwd: root, encoding: "utf8" });
  const ist = new Set([...`${r.stderr}`.matchAll(/^FAIL (.*)$/gm)].map((x) => x[1]));
  const soll = new Set(m.rot);
  const fehlt = [...soll].filter((x) => !ist.has(x));
  const extra = [...ist].filter((x) => !soll.has(x));
  const ok = r.status === 1 && !fehlt.length && !extra.length;
  if (!ok) alleOk = false;
  console.log(`${ok ? "OK " : "ABW"} ${m.name}: Ausgang ${r.status}, ${ist.size} FAIL-Zeilen` +
    (fehlt.length ? `\n    vorhergesagt, aber gruen: ${fehlt.join(" | ")}` : "") +
    (extra.length ? `\n    rot, aber nicht vorhergesagt: ${extra.join(" | ")}` : ""));
}
console.log(alleOk ? "\nALLE wie vorhergesagt rot." : "\nABWEICHUNG von der Vorhersage.");
process.exit(alleOk ? 0 : 1);
