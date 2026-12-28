// storage ath-a3f Durchgang 3: Mutanten fuer test-akte-schreibwege.mjs und
// test-briefing-load.mjs, NUR auf Kopien in diesem Scratch-Ordner. Das Repo
// wird nur gelesen. Vorhersage: s3-vorhersage.md (vorher geschrieben).
//   node s3-mutanten.mjs
import { readFileSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-a3f";
const S = import.meta.dirname;

/** Ersetzt `alt` (String oder Regex) genau einmal, sonst Abbruch. */
function ersetze(text, alt, neu, name) {
  const n = typeof alt === "string" ? text.split(alt).length - 1 : (text.match(new RegExp(alt.source, "g")) ?? []).length;
  if (n !== 1) throw new Error(`${name}: Anker ${n}-mal statt einmal: ${String(alt).slice(0, 60)}`);
  return typeof alt === "string" ? text.replace(alt, () => neu) : text.replace(alt, () => neu);
}
function lauf(datei, env = {}) {
  const r = spawnSync("node", [datei], { cwd: S, encoding: "utf8", env: { ...process.env, ...env } });
  return { status: r.status, aus: r.stdout + r.stderr };
}
function zeige(name, r) {
  const z = r.aus.split("\n").filter((l) => /^(FAIL|OK|ROT|Schreibaufrufe|\d+ von)/.test(l) || /^  erwartet \{/.test(l));
  console.log(`${name}: exit ${r.status}\n  ${z.join("\n  ")}`);
}

// ---------- test-akte-schreibwege.mjs ----------
const ROOT_ALT = 'const root = join(import.meta.dirname, "..");';
const ROOT_NEU = `const root = ${JSON.stringify(WT)};`;
const DUMP_ALT = "  const nutzer = aufrufe.filter((a) => !a.admin);";
const DUMP_NEU = `${DUMP_ALT}\n  if (process.env.S3_DUMP) console.log("DUMP " + JSON.stringify(aufrufe.map((a) => [a.datei, a.zeile, a.tab, a.verb, a.admin])));`;
function kopie(text, name) {
  return ersetze(ersetze(text, ROOT_ALT, ROOT_NEU, name), DUMP_ALT, DUMP_NEU, name);
}
const neu = readFileSync(join(WT, "scripts/test-akte-schreibwege.mjs"), "utf8");
const alt = readFileSync(join(S, "s3-schreibwege-alt.mjs"), "utf8");

// D0: Aufrufliste alt gegen neu.
{
  writeFileSync(join(S, "s3-m-D0-alt.mjs"), kopie(alt, "D0 alt"));
  writeFileSync(join(S, "s3-m-D0-neu.mjs"), kopie(neu, "D0 neu"));
  const a = lauf(join(S, "s3-m-D0-alt.mjs"), { S3_DUMP: "1" });
  const b = lauf(join(S, "s3-m-D0-neu.mjs"), { S3_DUMP: "1" });
  const da = a.aus.split("\n").find((l) => l.startsWith("DUMP "));
  const db = b.aus.split("\n").find((l) => l.startsWith("DUMP "));
  const la = da ? JSON.parse(da.slice(5)) : null;
  const lb = db ? JSON.parse(db.slice(5)) : null;
  zeige("D0 alt (HEAD)", a);
  zeige("D0 neu", b);
  console.log(`D0 Aufrufliste: alt ${la?.length}, neu ${lb?.length}, gleich: ${la != null && JSON.stringify(la) === JSON.stringify(lb)}`);
}

const MS = {
  M1: [["const ohne = new Map([...quellen].map(([name, text]) => [name, ohneKommentare(text)]));", "const ohne = new Map(quellen);"]],
  M2: [['    if (s[i] === "/") {\n      teile.push', "    if (true) {\n      teile.push"]],
  M3: [["function ohneKommentare(s) {\n", 'function ohneKommentare(s) {\n  return s.replace(/\\/\\/[^\\n]*/g, (m) => " ".repeat(m.length)).replace(/\\/\\*[\\s\\S]*?\\*\\//g, (m) => m.replace(/[^\\n]/g, " "));\n']],
  M4: [[
    '    const j = ueberspringe(s, i);\n    if (j === i) {\n      i++;\n      continue;\n    }\n    if (s[i] === "/") {',
    '    let j = ueberspringe(s, i);\n    if (j === i) {\n      i++;\n      continue;\n    }\n    if (s[i] === "/" && s[i + 1] === "*") { const e = s.indexOf("\\n", j); j = e < 0 ? s.length : e; }\n    if (s[i] === "/") {',
  ]],
  M5: [[/const ZUWEISUNG = ".*";/, 'const ZUWEISUNG = "=(?!=)";']],
  M6: [['    if (t.startsWith("[")) berechnet = true;\n', ""]],
};
for (const [name, ers] of Object.entries(MS)) {
  let t = kopie(neu, name);
  for (const [a, b] of ers) t = ersetze(t, a, b, name);
  const datei = join(S, `s3-m-${name}.mjs`);
  writeFileSync(datei, t);
  zeige(name, lauf(datei));
}

// ---------- test-briefing-load.mjs ----------
const tb = readFileSync(join(WT, "scripts/test-briefing-load.mjs"), "utf8");
const load = readFileSync(join(WT, "src/lib/briefing/load.ts"), "utf8");
const HAKEN = '.eq("injury_id", openInj.id)\n          .eq("player_id", playerId)';
function testKopie(name, quelle, extra = []) {
  let t = ersetze(tb, 'const root = resolve(import.meta.dirname, "..");', `const root = ${JSON.stringify(WT)};`, name);
  t = ersetze(t, 'import ts from "typescript";', `import ts from ${JSON.stringify(join(WT, "node_modules/typescript/lib/typescript.js"))};`, name);
  t = ersetze(t, 'const QUELLE = join(root, "src/lib/briefing/load.ts");', `const QUELLE = ${JSON.stringify(quelle)};`, name);
  for (const [a, b] of extra) t = ersetze(t, a, b, name);
  const datei = join(S, `s3-m-${name}.mjs`);
  writeFileSync(datei, t);
  return datei;
}
// Gesunde Kopie zuerst: zeigt, dass das Kopieren selbst nichts aendert.
{
  const q = join(S, "s3-load-heil.ts");
  writeFileSync(q, load);
  zeige("B0 heil (Kopie)", lauf(testKopie("B0", q)));
}
for (const [name, neuText] of [["B6", '.eq("player_id", playerId)'], ["B1", '.eq("injury_id", openInj.id)']]) {
  const q = join(S, `s3-load-${name}.ts`);
  writeFileSync(q, ersetze(load, HAKEN, neuText, name));
  zeige(name, lauf(testKopie(name, q)));
}
{
  const q = join(S, "s3-load-heil.ts");
  zeige("T1", lauf(testKopie("T1", q, [["    { injury_id: W, player_id: A, check_date: tag(4) },\n", ""]])));
}
