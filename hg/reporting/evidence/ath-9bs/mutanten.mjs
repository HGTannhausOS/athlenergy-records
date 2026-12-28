// Mutanten fuer ath-9bs backend 1, nur auf einer KOPIE im Scratch.
// Aufruf: node mutanten.mjs <Worktree> <Scratch>
// Je Mutante: genau eine Stelle (oder die genannten Stellen) in der Kopie
// ersetzen, das Testskript in der Kopie laufen lassen, pruefen, dass GENAU die
// vorhergesagten Pruefungen unter den roten sind, Datei wiederherstellen und
// vergleichen. Der Worktree wird nur gelesen.
import { cpSync, existsSync, mkdirSync, readFileSync, symlinkSync, writeFileSync, realpathSync } from "node:fs";
import { join, resolve } from "node:path";
import { spawnSync } from "node:child_process";

const wt = resolve(process.argv[2]);
const scratch = resolve(process.argv[3]);
if (!scratch.startsWith("/Users/lukaslue/.cache/claude-team/scratch/")) throw new Error("Kopie nur im Scratch");
const kopie = join(scratch, "kopie");
if (!existsSync(kopie)) {
  mkdirSync(kopie);
  for (const x of ["src", "scripts", "package.json", "tsconfig.json"]) cpSync(join(wt, x), join(kopie, x), { recursive: true });
  symlinkSync(realpathSync(join(wt, "node_modules")), join(kopie, "node_modules"));
} else {
  // Stand des Worktrees uebernehmen (Dateien koennen sich seit dem letzten Lauf geaendert haben).
  for (const x of ["src", "scripts"]) cpSync(join(wt, x), join(kopie, x), { recursive: true });
}

const liste = JSON.parse(readFileSync(join(scratch, "mutanten.json"), "utf8"));
const lauf = (skript) => {
  const r = spawnSync(process.execPath, [join("scripts", skript)], { cwd: kopie, encoding: "utf8", maxBuffer: 64 * 1024 * 1024 });
  const text = `${r.stdout}\n${r.stderr}`;
  return { code: r.status, fail: text.split("\n").filter((z) => z.startsWith("FAIL")) };
};

// Grundlauf: heile Kopie muss gruen sein.
for (const skript of [...new Set(liste.map((m) => m.skript))]) {
  const g = lauf(skript);
  console.log(`Grundlauf ${skript}: exit ${g.code}, FAIL ${g.fail.length}`);
  if (g.code !== 0) process.exit(2);
}

let anders = 0;
for (const m of liste) {
  const datei = join(kopie, m.datei);
  const original = readFileSync(join(wt, m.datei), "utf8");
  let text = original;
  let greift = true;
  for (const [alt, neu] of m.ersetze) {
    const n = text.split(alt).length - 1;
    if (n !== 1) { greift = false; console.log(`${m.id}: greift nicht (${n} Treffer fuer ${JSON.stringify(alt.slice(0, 50))})`); break; }
    text = text.replace(alt, neu);
  }
  if (!greift) { anders++; continue; }
  writeFileSync(datei, text);
  const r = lauf(m.skript);
  writeFileSync(datei, original);
  const wieder = readFileSync(datei, "utf8") === original;
  const fehlt = m.erwartet.filter((e) => !r.fail.some((z) => z.includes(e)));
  const ok = r.code !== 0 && fehlt.length === 0 && wieder;
  if (!ok) anders++;
  console.log(`${m.id} ${m.was}: exit ${r.code}, rot ${r.fail.length}, vorhergesagt ${ok ? "ja" : "NEIN"}, wiederhergestellt ${wieder}`);
  for (const e of fehlt) console.log(`   blieb gruen: ${e}`);
  for (const z of r.fail.slice(0, 6)) console.log(`   ${z.slice(0, 160)}`);
}
console.log(`${liste.length} Mutanten, ${anders} anders als vorhergesagt`);
process.exit(anders === 0 ? 0 : 1);
