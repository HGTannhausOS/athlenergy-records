// Mutanten fuer zugangAbgelaufen / fristAusProfil (ath-7xd, Backend 1).
// VORHERSAGE steht hier, geschrieben VOR dem ersten Lauf: je Mutante die
// Faelle (Name aus der Falldatei) und die TS-eigenen Pruefungen, die rot
// werden muessen – und keine anderen.
// Lauf: node <diese Datei>   (aus dem Worktree; schreibt Kopien nach ./mutanten/)
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const hier = dirname(fileURLToPath(import.meta.url));
const root = process.cwd();
const libPfad = join(root, "src/lib/auth/zugangGesperrt.ts");
const lib = readFileSync(libPfad, "utf8");
mkdirSync(join(hier, "mutanten"), { recursive: true });

const TRENNEND = ["Winter 00:00", "Winter 00:30", "Sommer 00:30", "Sommer 01:30", "29.03. 00:30 MEZ", "25.10. 00:30 MESZ", "25.10. 01:30 MESZ", "Neujahr 00:30"];

const MUTANTEN = [
  {
    name: "M1 <= statt <",
    alt: "return b == null || h == null || b < h;",
    neu: "return b == null || h == null || b <= h;",
    rot: ["eigenes Datum heute", "Mannschaft heute", "Verein heute", "Winter 23:30", "Silvester 23:59", ...TRENNEND.map((n) => `UTC:${n}`)],
  },
  {
    name: "M2 erstes statt fruehestes Datum (coalesce)",
    alt: "(fristVorbei(f.eigenBis, f.heute) || fristVorbei(f.mannschaftBis, f.heute) || fristVorbei(f.vereinBis, f.heute))",
    neu: "fristVorbei(f.eigenBis ?? f.mannschaftBis ?? f.vereinBis, f.heute)",
    rot: ["eigenes Datum morgen, Mannschaft gestern", "Mannschaft morgen, Verein gestern"],
  },
  {
    name: "M3 Klammer um die Rolle fehlt",
    alt: "f.rolle === \"player\" &&\n    (fristVorbei(f.eigenBis, f.heute) || fristVorbei(f.mannschaftBis, f.heute) || fristVorbei(f.vereinBis, f.heute))",
    neu: "f.rolle === \"player\" &&\n    fristVorbei(f.eigenBis, f.heute) || fristVorbei(f.mannschaftBis, f.heute) || fristVorbei(f.vereinBis, f.heute)",
    rot: ["Trainer in abgelaufener Mannschaft", "Trainer in abgelaufenem Verein"],
  },
  {
    name: "M4 Rolle fehlt",
    alt: "f.rolle === \"player\" &&\n",
    neu: "",
    rot: ["Trainer in abgelaufener Mannschaft", "Trainer in abgelaufenem Verein", "Admin mit eigenem Datum gestern", "Trainer mit eigenem Datum gestern",
      "Athletiktrainer mit eigenem Datum gestern", "Physio mit eigenem Datum gestern",
      "TS:kein lesbarer Tag als Frist: Trainer frei", "TS:Rolle fehlt, Frist vorbei: frei (wie auth.ts: nur role === \"player\")"],
  },
  {
    name: "M5 Verein fehlt",
    alt: " || fristVorbei(f.vereinBis, f.heute))",
    neu: ")",
    rot: ["Verein gestern", "Mannschaft morgen, Verein gestern"],
  },
  {
    name: "M6 Mannschaft fehlt",
    alt: " || fristVorbei(f.mannschaftBis, f.heute)",
    neu: "",
    rot: ["Mannschaft gestern", "eigenes Datum morgen, Mannschaft gestern"],
  },
  {
    // Ergebnis rot nur an den Faellen, deren Ausgang sich aendert; die Pruefung
    // „dieselben Parameter“ zusaetzlich an jedem Fall mit Verein der Mannschaft
    // oder profiles.club_id (unten: param).
    name: "M7a Verein aus profiles.club_id (statt Verein der Mannschaft)",
    alt: "vereinBis: erstes(team?.clubs)?.access_until ?? null,",
    neu: "vereinBis: erstes((zeile as { clubs?: unknown }).clubs)?.access_until ?? null,",
    rot: ["Verein gestern", "Mannschaft morgen, Verein gestern", "ohne Mannschaft, Verein nur ueber profiles.club_id gestern",
      "Verein der Mannschaft morgen, profiles.club_id auf anderem Verein gestern"],
    param: ["Verein gestern", "Verein heute", "Verein morgen", "eigenes Datum keines, Mannschaft und Verein morgen",
      "Mannschaft keines, eigenes Datum und Verein morgen", "Trainer in abgelaufenem Verein", "Mannschaft morgen, Verein gestern",
      "ohne Mannschaft, Verein nur ueber profiles.club_id gestern", "Verein der Mannschaft morgen, profiles.club_id auf anderem Verein gestern"],
  },
  {
    name: "M7b profiles.club_id als Rueckfall, wenn die Mannschaft keinen Verein liefert",
    alt: "vereinBis: erstes(team?.clubs)?.access_until ?? null,",
    neu: "vereinBis: erstes(team?.clubs)?.access_until ?? erstes((zeile as { clubs?: unknown }).clubs)?.access_until ?? null,",
    rot: ["ohne Mannschaft, Verein nur ueber profiles.club_id gestern"],
    param: ["ohne Mannschaft, Verein nur ueber profiles.club_id gestern"],
  },
];

const daten = JSON.parse(readFileSync(join(root, "scripts/testdaten/zugang-frist.json"), "utf8"));
const NAMEN = [...daten.faelle, ...daten.mitternacht].map((f) => f.name).sort((a, b) => b.length - a.length);

/** Ordnet eine FAIL-Zeile einem Fall zu: "<art>:<name>". */
function zuordnen(label) {
  if (label.startsWith("zugangAbgelaufen: ")) return "erg:" + label.slice("zugangAbgelaufen: ".length);
  const m1 = label.match(/^zugangAbgelaufen\(fristAusProfil\) \(Einbettung als (objekt|liste)\): (.*)$/);
  if (m1) return "erg:" + m1[2];
  const m2 = label.match(/^fristAusProfil \(Einbettung als (objekt|liste)\): (.*): dieselben Parameter$/);
  if (m2) return "param:" + m2[2];
  const n = NAMEN.find((x) => label.startsWith(x + ": mit dem UTC-Tag"));
  if (n) return "UTC:" + n;
  return "TS:" + label;
}

let alleOk = true;
for (const m of MUTANTEN) {
  const anzahl = lib.split(m.alt).length - 1;
  if (anzahl !== 1) { console.log(`${m.name}: Muster ${anzahl}× gefunden – nicht angewandt`); alleOk = false; continue; }
  const datei = join(hier, "mutanten", m.name.split(" ")[0] + ".ts");
  writeFileSync(datei, lib.replace(m.alt, m.neu));
  const r = spawnSync(process.execPath, [join(root, "scripts/test-zugang-frist.mjs"), "--lib", datei], { cwd: root, encoding: "utf8" });
  const fails = [...`${r.stderr}`.matchAll(/^FAIL (.*)$/gm)].map((x) => x[1]);
  const ist = new Set(fails.map(zuordnen));
  const soll = new Set([
    ...m.rot.map((x) => (x.startsWith("UTC:") || x.startsWith("TS:") ? x : "erg:" + x)),
    ...(m.param ?? []).map((x) => "param:" + x),
  ]);
  const fehlt = [...soll].filter((x) => !ist.has(x));
  const extra = [...ist].filter((x) => !soll.has(x));
  const ok = r.status === 1 && fehlt.length === 0 && extra.length === 0;
  if (!ok) alleOk = false;
  console.log(`${ok ? "OK " : "ABW"} ${m.name}: Ausgang ${r.status}, ${fails.length} FAIL-Zeilen, ${ist.size} Faelle rot` +
    (fehlt.length ? `\n    vorhergesagt, aber gruen: ${fehlt.join(" | ")}` : "") +
    (extra.length ? `\n    rot, aber nicht vorhergesagt: ${extra.join(" | ")}` : ""));
  console.log(`    rot: ${[...ist].sort().join(" | ")}`);
}
console.log(alleOk ? "\nALLE MUTANTEN wie vorhergesagt rot." : "\nABWEICHUNG von der Vorhersage (siehe oben).");
process.exit(alleOk ? 0 : 1);
