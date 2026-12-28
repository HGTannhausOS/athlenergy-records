// Mutanten fuer frontend 2 (ath-9bs): die neuen Pruefungen in scripts/test-nachtrag.mjs.
// Je Mutante genau EINE Ersetzung (genau ein Treffer) in einer KOPIE (kopie2/, `src` und das
// Testskript kopiert, node_modules verlinkt). Danach laeuft das Testskript der Kopie; gesucht
// werden die VORHERGESAGTEN FAIL-Zeilen (Text `erwartet`), die Datei wird wiederhergestellt.
// Die Vorhersagen stehen hier, BEVOR der erste Lauf stattfindet. Der Worktree wird nur gelesen.
// Aufruf: node mutanten-2.mjs <Worktree>
import { readFileSync, writeFileSync, cpSync, mkdirSync, symlinkSync, existsSync } from "node:fs";
import { execFileSync } from "node:child_process";
import { join, resolve } from "node:path";

const worktree = resolve(process.argv[2]);
const hier = import.meta.dirname;
const kopie = join(hier, "kopie2");
if (!existsSync(kopie)) {
  mkdirSync(join(kopie, "scripts"), { recursive: true });
  cpSync(join(worktree, "src"), join(kopie, "src"), { recursive: true });
  symlinkSync(join(worktree, "node_modules"), join(kopie, "node_modules"));
}
// Immer den heutigen Stand des Worktrees in die Kopie (die Kopie ist nur ein Arbeitsplatz).
for (const p of ["src/components/training/TrainingDayView.tsx", "src/components/training/nachtrag.ts", "src/components/training/modus/Start.tsx", "src/components/training/modus/Abschluss.tsx", "src/components/training/NachtragHinweise.tsx"])
  writeFileSync(join(kopie, p), readFileSync(join(worktree, p)));
writeFileSync(join(kopie, "scripts/test-nachtrag.mjs"), readFileSync(join(worktree, "scripts/test-nachtrag.mjs")));
const test = join(kopie, "scripts/test-nachtrag.mjs");

function lauf() {
  try {
    const out = execFileSync("node", [test], { encoding: "utf8", stdio: ["ignore", "pipe", "pipe"], maxBuffer: 1 << 24 });
    return { exit: 0, out };
  } catch (e) {
    return { exit: e.status ?? 1, out: (e.stdout ?? "") + (e.stderr ?? "") };
  }
}

const NT = "src/components/training/nachtrag.ts";
const TDV = "src/components/training/TrainingDayView.tsx";
const ST = "src/components/training/modus/Start.tsx";
const AB = "src/components/training/modus/Abschluss.tsx";

// [id, datei, alt, neu, [Texte, die in einer FAIL-Zeile vorkommen muessen]]
const M = [
  // --- nachtrag.ts: uebungenDesAngebots, wocheWort (Teil A) ---
  ["N1 eigener Tag gibt nichts frei", NT, "if (a.angebot.dayId === a.dayId) return [...a.uebungenHier];", "if (false) return [...a.uebungenHier];", ["Freigabe: Entwurf dieses Tages"]],
  ["N2 Vorwoche gibt die Uebungen dieser Seite frei", NT, "return [...a.vorwoche.uebungen];", "return [...a.uebungenHier];", ["Freigabe: Entwurf der Vorwoche"]],
  ["N3 fremder Tag gibt die Seite frei", NT, "  return [];\n}\n\n/**\n * Das Wort hinter", "  return [...a.uebungenHier];\n}\n\n/**\n * Das Wort hinter", ["Freigabe: Entwurf eines unbekannten Tages", "Freigabe: Vorwoche nennt der Server nicht"]],
  ["N4 Antwort ist die Liste der Lage", NT, "return [...a.vorwoche.uebungen];", "return a.vorwoche.uebungen;", ["Freigabe: die Antwort ist eine Kopie"]],
  ["N5 Wort immer diese Woche", NT, 'montag === mondayOf(a.heute) ? "diese Woche"', 'true ? "diese Woche"', ["Woche: Nachtrag vom Sonntag am Montag", "Woche: Jahreswechsel, Sonntag zu Montag", "Woche: zwei Wochen zurueck"]],
  ["N6 Woche nach Monat verglichen", NT, "montag === mondayOf(a.heute)", "a.logDate.slice(0, 7) === a.heute.slice(0, 7)", ["Woche: Nachtrag vom Sonntag am Montag", "Woche: Jahreswechsel, Sonntag zu Montag", "Woche: Jahreswechsel, dieselbe Woche ueber den 1. Januar"]],
  ["N7 unbekannt sagt diese Woche", NT, 'return "in dieser Planwoche";', 'return "diese Woche";', ["Woche: Datum der Einheit unbekannt", "Woche: Tag des Servers unbekannt", "Woche: kein Kalenderdatum"]],
  ["N8 zeigt das Datum der Einheit statt des Montags", NT, "formatDateShort(montag)", "formatDateShort(a.logDate)", ["Woche: Nachtrag vom Sonntag am Montag", "Woche: zwei Wochen zurueck"]],
  ["N9 vergleicht mit dem Tag statt der Woche", NT, "montag === mondayOf(a.heute)", "montag === a.heute", ["Woche: Dienstag, Nachtrag vom Montag", "Woche: Nachtrag vom Samstag am Sonntag"]],
  // --- TrainingDayView: Punkt 1, 3, 4 (Teil B) ---
  ["S1 Verwerfen ohne Zuruecknehmen", TDV, "if (frei.length > 0)\n          beginn.current?.zuruecknehmen(", "if (frei.length > 0)\n          void (", ["W3b angebotVerwerfen: nimmt die begonnenen Uebungen nicht zurueck"]],
  ["S2 Zuruecknehmen auch fuer den Betreuer", TDV, "if (beginnMeldet) {\n        const stand", "if (true) {\n        const stand", ["W3b angebotVerwerfen: Zuruecknehmen nicht an beginnMeldet gebunden"]],
  ["S3 Heutiges wird nicht neu gemeldet", TDV, "jetzt.dayId === dayId\n              ? begonneneUebungen(", "false\n              ? begonneneUebungen(", ["W3b angebotVerwerfen: meldet nicht neu"]],
  ["S4 gibt alle Uebungen der Seite frei", TDV, "beginn.current?.zuruecknehmen(\n            frei,", "beginn.current?.zuruecknehmen(\n            beginnTag(),", ["W3b angebotVerwerfen: nimmt nicht die Uebungen des Angebots"]],
  ["S11 Abschluss bekommt das Datum der Einheit als heute", TDV, "wocheWort({ logDate, heute: datumLage?.heute })", "wocheWort({ logDate, heute: logDate })", ["W11 TrainingDayView: das Wort kommt nicht aus wocheWort"]],
  ["S12 Sperre auch bei Zu heute", TDV, "const eingabeGesperrt = wegLaeuft && gehtWeg.current;", "const eingabeGesperrt = wegLaeuft;", ["W12 TrainingDayView: die Sperre haengt nicht an wegLaeuft UND gehtWeg"]],
  ["S13 Erfassung ohne Sperre", TDV, '<div className="space-y-4" {...sperre}>', '<div className="space-y-4">', ["W12 TrainingDayView: inert steht nicht an beiden Darstellungen"]],
  ["S14 Sperre setzt ein falsches Attribut", TDV, '({ inert: "" } as Record<string, string>)', '({ inertx: "" } as Record<string, string>)', ["W12 TrainingDayView: sperre setzt nicht inert"]],
  // --- Start (Punkt 2) ---
  ["S5 Kasten scrollt nicht", ST, '"-mx-4 overflow-y-auto px-4"', '"-mx-4 px-4"', ["W10 Start: der Kasten scrollt nicht mit Hinweis"]],
  ["S6 justify-end auch mit Hinweis (der alte Fehler)", ST, '"-mx-4 overflow-y-auto px-4"', '"-mx-4 overflow-y-auto px-4 justify-end"', ["W10 Start: der Kasten scrollt nicht mit Hinweis", "W10 Start: justify-end steht nicht genau einmal"]],
  ["S7 Hinweis ohne mt-auto", ST, '<div className="mt-auto shrink-0">{hinweis}</div>', "<div className=\"shrink-0\">{hinweis}</div>", ["W10 Start: der Hinweis sitzt nicht ueber mt-auto"]],
  ["S8 ohne Hinweis zentriert statt unten", ST, ': "justify-end"', ': "justify-center"', ["W10 Start: der Kasten scrollt nicht mit Hinweis, oder er sieht ohne Hinweis anders aus", "W10 Start: justify-end steht nicht genau einmal"]],
  // --- Abschluss (Punkt 3) ---
  ["S9 Zeile mit festem Text", AB, "Einheiten {wocheWort}", "Einheiten diese Woche", ["W11 Abschluss"]],
  ["S10 Ring-Beschriftung mit festem Text", AB, "Einheiten ${wocheWort}`", "Einheiten diese Woche`", ["W11 Abschluss"]],
];

const heil = lauf();
console.log(`Grundlauf (heile Kopie): exit ${heil.exit}, FAIL-Zeilen ${(heil.out.match(/^FAIL /gm) ?? []).length}, letzte Zeile: ${heil.out.trim().split("\n").pop()}`);

let abweichend = 0;
for (const [id, datei, alt, neu, erwartet] of M) {
  const pfad = join(kopie, datei);
  const original = readFileSync(pfad, "utf8");
  const teile = original.split(alt);
  if (teile.length !== 2) {
    console.log(`${id}: die Stelle steht ${teile.length - 1}-mal im Quelltext (soll 1): ${alt.slice(0, 70)}`);
    abweichend++;
    continue;
  }
  writeFileSync(pfad, original.replace(alt, () => neu));
  const r = lauf();
  writeFileSync(pfad, original);
  const fails = r.out.split("\n").filter((z) => z.startsWith("FAIL "));
  const gefehlt = erwartet.filter((e) => !fails.some((z) => z.includes(e)));
  const ok = r.exit !== 0 && gefehlt.length === 0;
  if (!ok) abweichend++;
  console.log(`${ok ? "wie vorhergesagt" : "ANDERS"}: ${id} (exit ${r.exit}, ${fails.length} FAIL-Zeilen)${gefehlt.length ? ` – nicht rot: ${JSON.stringify(gefehlt)}` : ""}`);
  if (fails.length) console.log(`    z. B.: ${fails[0].slice(0, 170)}`);
}
const danach = lauf();
console.log(`Nach allen Mutanten (Kopie wiederhergestellt): exit ${danach.exit}`);
console.log(`${M.length} Mutanten, ${abweichend} anders als vorhergesagt`);
