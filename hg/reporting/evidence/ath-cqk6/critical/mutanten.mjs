// Mutanten fuer ath-cqk6, critical Runde 1. Je Mutant eine frische Kopie von
// src/lib und scripts/test-hub-ampel.mjs unter ./mut/<nr>/, node_modules als
// Verweis auf die Worktree. Laeuft die Mutanten nacheinander, ein Prozess zur
// Zeit. Schreibt nichts in die Worktree.
import { cpSync, mkdirSync, readFileSync, writeFileSync, symlinkSync, existsSync } from "node:fs";
import { join } from "node:path";
import { spawnSync } from "node:child_process";

const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-cqk6-r1";
const HIER = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-cqk6-r1/critical";
const TMP = join(HIER, "tmp");
mkdirSync(TMP, { recursive: true });

const F = "src/lib/cycle/freigabeServer.ts";
const H = "src/lib/hub.ts";
const K = "src/lib/hubKachel.ts";

const MUTANTEN = [
  { name: "0 unveraendert", datei: null, paare: [] },
  { name: "1 harmlos (Kommentar)", datei: F, paare: [["// Erst die Freigabe, dann der Dienstzugang:", "// Erst die Freigabe (harmlos), dann der Dienstzugang:"]] },
  { name: "2 Freigaben nicht mit Liste geschnitten", datei: F, paare: [["    .filter((g) => gefragt.has(g.player_id))\n", ""]] },
  { name: "3 Kategorie ignoriert", datei: F, paare: [["return freigegebenFuer(grants, staffId);", "return [...new Set(grants.map((g) => g.playerId))].sort();"]] },
  { name: "4 Freigabe-Fehler wird leere Liste (Stille)", datei: F, paare: [["if (zeilen === null) return null;", "if (zeilen === null) return [];"]] },
  { name: "5 Profile-Fehler toleriert", datei: F, paare: [
    ["if (profs === null || setts === null || checkins === null)", "if (setts === null || checkins === null)"],
    ["profs.filter((p) =>", "(profs ?? []).filter((p) =>"],
  ] },
  { name: "6 Tage-Fehler toleriert", datei: F, paare: [
    ["if (profs === null || setts === null || checkins === null)", "if (profs === null || setts === null)"],
    ["for (const c of checkins) {", "for (const c of checkins ?? []) {"],
  ] },
  { name: "7 Verhuetungs-Fehler: alle als nicht hormonell, ohne Dienstzugangs-Wurf", datei: F, paare: [
    ["if (profs === null || setts === null || checkins === null)", "if (profs === null || checkins === null)"],
    ["    setts\n      .filter(", "    (setts ?? [])\n      .filter("],
  ] },
  { name: "8 hormonell-Pruefung entfernt", datei: F, paare: [["    if (hormonell.has(id)) continue;\n", ""]] },
  { name: "9 weiblich-Pruefung entfernt", datei: F, paare: [["    if (!weiblich.has(id)) continue;\n", ""]] },
  { name: "10 createAdminClient ohne try", datei: F, paare: [[
    "  try {\n    admin = createAdminClient();\n  } catch {",
    "  admin = createAdminClient();\n  if (false) {",
  ]] },
  { name: "11 Kachel: Luecke heisst unauffaellig", datei: K, paare: [[`      ? "unbekannt"\n`, `      ? "unauffaellig"\n`]] },
  { name: "12 Kachel: unbekannt gleichrangig mit unauffaellig", datei: K, paare: [["  unbekannt: 1,", "  unbekannt: 2,"]] },
  { name: "13 Kachel: unbekannt nach unauffaellig", datei: K, paare: [["  unbekannt: 1,", "  unbekannt: 3,"]] },
  { name: "14 Kachel: Plaene-Luecke nicht genannt", datei: K, paare: [[`  if (ids.length > 0 && mitPlan === null) nichtGeladen.push("plaene");\n`, ""]] },
  { name: "15 Kachel: Kader-Fehler zeigt 0", datei: K, paare: [[`return { ...basis, athletenZahl: null, markierung: "unbekannt", nichtGeladen: ["kader"] };`, `return { ...basis, athletenZahl: 0, markierung: "unbekannt", nichtGeladen: ["kader"] };`]] },
  { name: "16 Hub: Plaene-Fehler wirft (Startseite reisst)", datei: H, paare: [[`      hubNichtLesbar("training_plans");\n      withPlan = null;`, `      throw new Error("training_plans");`]] },
  { name: "17 Hub: Zyklus-Ergebnis ignoriert Status (Map leer)", datei: H, paare: [[`if (ergebnis.status === "unreadable") zyklusFlag = null;\n    else for (const [id, a] of ergebnis.ampeln)`, `if (ergebnis.status === "unreadable") {} else for (const [id, a] of ergebnis.ampeln)`]] },
];

function ersetze(text, paare) {
  let t = text;
  for (const [alt, neu] of paare) {
    const i = t.indexOf(alt);
    if (i < 0 || t.indexOf(alt, i + 1) >= 0) return null;
    t = t.slice(0, i) + neu + t.slice(i + alt.length);
  }
  return t;
}

const zeilen = [];
MUTANTEN.forEach((m, nr) => {
  const ziel = join(HIER, "mut", String(nr));
  if (existsSync(ziel)) { zeilen.push(`${m.name}: Ordner existiert schon, uebersprungen`); return; }
  mkdirSync(join(ziel, "scripts"), { recursive: true });
  cpSync(join(WT, "src/lib"), join(ziel, "src/lib"), { recursive: true });
  cpSync(join(WT, "scripts/test-hub-ampel.mjs"), join(ziel, "scripts/test-hub-ampel.mjs"));
  symlinkSync(join(WT, "node_modules"), join(ziel, "node_modules"));
  if (m.datei) {
    const p = join(ziel, m.datei);
    const alt = readFileSync(p, "utf8");
    const neu = ersetze(alt, m.paare);
    if (neu === null || neu === alt) { zeilen.push(`${m.name}: ERSETZUNG GREIFT NICHT`); return; }
    writeFileSync(p, neu);
  }
  const r = spawnSync("node", ["scripts/test-hub-ampel.mjs"], {
    cwd: ziel,
    env: { ...process.env, TMPDIR: TMP },
    encoding: "utf8",
    maxBuffer: 64 * 1024 * 1024,
  });
  const fails = (r.stderr ?? "").split("\n").filter((l) => l.startsWith("FAIL") || l.startsWith("ROT") || l.startsWith("echte Fassung"));
  const ok = (r.stdout ?? "").split("\n").filter((l) => l.startsWith("OK"));
  const namen = [...new Set(fails.filter((l) => l.startsWith("FAIL")).map((l) => l.replace(/^FAIL /, "")))];
  zeilen.push(`## ${m.name}\nexit ${r.status}${r.signal ? ` signal ${r.signal}` : ""}\n${ok.join("\n")}\n${fails.filter((l) => !l.startsWith("FAIL")).join("\n")}\nrote Pruefungen (${namen.length}):\n${namen.slice(0, 25).map((n) => "  - " + n).join("\n")}${namen.length > 25 ? `\n  … ${namen.length - 25} weitere` : ""}\n${r.status !== 0 && namen.length === 0 ? "stderr-Ende:\n" + (r.stderr ?? "").slice(-1500) : ""}`);
});
writeFileSync(join(HIER, "mutanten-ergebnis.md"), zeilen.join("\n\n") + "\n");
console.log(zeilen.join("\n\n"));
