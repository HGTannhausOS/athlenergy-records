// Vergleicht die Saetze der Athletin in zyklusKartenTexte.ts (Arbeitsbaum)
// mit dem JSX von a7ac00d, Zeichen fuer Zeichen (Codepunkte), unabhaengig
// von den Konstanten im Testskript. Nur lesend.
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { join } from "node:path";

const root = process.argv[2];
const alt = (p) => execFileSync("git", ["-C", root, "show", `a7ac00d:${p}`], { encoding: "utf8" });
const jsxText = (src, start, end) => {
  const i = src.indexOf(start);
  if (i < 0) throw new Error("Anfang fehlt: " + start);
  const j = src.indexOf(end, i);
  if (j < 0) throw new Error("Ende fehlt: " + end);
  return src.slice(i, j + end.length).replace(/\s*\n\s*/g, " ");
};
const ins = alt("src/components/cycle/CycleInsightsCard.tsx");
const wel = alt("src/components/cycle/CycleWellnessMatrix.tsx");
const neu = readFileSync(join(root, "src/components/cycle/zyklusKartenTexte.ts"), "utf8");
const str = (name) => {
  const m = neu.match(new RegExp(`${name}[^]*?athletin:\\s*"([^"]*)"`));
  return m ? m[1] : null;
};
const paare = [
  ["insightsUntertitel", jsxText(ins, "Wiederkehrende Muster", "Bewertung."), str("INSIGHTS_UNTERTITEL")],
  ["insightsKeineMuster", jsxText(ins, "Keine wiederkehrenden", "Phasen."), str("INSIGHTS_KEINE_MUSTER")],
  ["wellnessUntertitel", jsxText(wel, "Ø Wellness je", "vier Werte."), str("WELLNESS_UNTERTITEL")],
  [
    "insightsZuWenig (n=0)",
    jsxText(ins, "Noch nicht genug Daten für Insights", "Check-ins ein.").replace("{result.cycleCount}", "0"),
    (neu.match(/const kern = `([^`]*)`/)?.[1] ?? "").replace("${n}", "0") + " " + (neu.match(/\$\{kern\} (Trag weiter[^`]*)`/)?.[1] ?? ""),
  ],
  [
    "wellnessZuWenig (n=0)",
    jsxText(wel, "Noch nicht genug Daten – ab 2", "Zyklen).").replace("{data.cycleCount}", "0"),
    (neu.match(/return `(Noch nicht genug Daten – ab 2[^`]*)`/)?.[1] ?? "").replace("${n}", "0"),
  ],
];
let rot = 0;
for (const [name, a, n] of paare) {
  const gleich = a === n;
  if (!gleich) rot++;
  console.log(`${gleich ? "gleich " : "ANDERS "} ${name}`);
  if (!gleich) {
    console.log("  alt:", JSON.stringify(a), [...a].map((c) => c.codePointAt(0).toString(16)).join(" "));
    console.log("  neu:", JSON.stringify(n));
  }
}
process.exit(rot ? 1 : 0);
