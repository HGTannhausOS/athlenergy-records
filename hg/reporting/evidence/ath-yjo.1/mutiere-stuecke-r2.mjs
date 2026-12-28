// Runde 2 (critical ath-yjo.1, F5): Mutanten an Schritte.stueckweise der
// KOPIE, je eine pro Lauf von scripts/test-actionguard.mjs der Kopie.
// Aufruf: node mutiere-stuecke-r2.mjs
import { readFileSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

const K = join(import.meta.dirname, "kopie");
const AG = "src/lib/actionGuard.ts";
const SCHLEIFE = `    for (let i = 0; i < ids.length; i += groesse) {
      const stueck = ids.slice(i, i + groesse);
      const antwort = await schreib(stueck);
      if (antwort?.error) {
        if (fertig === 0) this.pruefen(antwort, was);
        this.erledigt.push(\`\${was}: \${fertig} von \${wort(ids.length)}\`);
        this.pruefen(antwort, \`\${was}, übrige \${wort(ids.length - fertig)}\`);
      }
      fertig += stueck.length;
    }`;
const NUR_S6 = process.argv.includes("--s6");
const S6 = ["S6 erstes Stueck bricht sofort ab, ein spaeteres erst am Ende",
    SCHLEIFE,
    `    let spaeter: { antwort: A; fertig: number } | null = null;
    for (let i = 0; i < ids.length; i += groesse) {
      const stueck = ids.slice(i, i + groesse);
      const antwort = await schreib(stueck);
      if (antwort?.error) {
        if (fertig === 0) this.pruefen(antwort, was);
        if (!spaeter) spaeter = { antwort, fertig };
        continue;
      }
      if (!spaeter) fertig += stueck.length;
    }
    if (spaeter) {
      this.erledigt.push(\`\${was}: \${spaeter.fertig} von \${wort(ids.length)}\`);
      this.pruefen(spaeter.antwort, \`\${was}, übrige \${wort(ids.length - spaeter.fertig)}\`);
    }`];
const M = NUR_S6 ? [S6] : [
  ["S1 nach einem gescheiterten Stueck weiterschreiben, Fehler erst am Ende",
    SCHLEIFE,
    `    let erster: { antwort: A; fertig: number } | null = null;
    for (let i = 0; i < ids.length; i += groesse) {
      const stueck = ids.slice(i, i + groesse);
      const antwort = await schreib(stueck);
      if (antwort?.error) { if (!erster) erster = { antwort, fertig }; }
      else fertig += stueck.length;
    }
    if (erster) {
      if (erster.fertig === 0) this.pruefen(erster.antwort, was);
      this.erledigt.push(\`\${was}: \${erster.fertig} von \${wort(ids.length)}\`);
      this.pruefen(erster.antwort, \`\${was}, übrige \${wort(ids.length - erster.fertig)}\`);
    }`],
  ["S2 alle Stuecke gleichzeitig",
    SCHLEIFE,
    `    const stuecke: string[][] = [];
    for (let i = 0; i < ids.length; i += groesse) stuecke.push(ids.slice(i, i + groesse));
    const antworten = await Promise.all(stuecke.map((s) => schreib(s)));
    antworten.forEach((antwort, k) => {
      if (antwort?.error) {
        if (fertig === 0) this.pruefen(antwort, was);
        this.erledigt.push(\`\${was}: \${fertig} von \${wort(ids.length)}\`);
        this.pruefen(antwort, \`\${was}, übrige \${wort(ids.length - fertig)}\`);
      }
      fertig += stuecke[k].length;
    });`],
  ["S3 gescheitertes Stueck mitgezaehlt", "        if (fertig === 0) this.pruefen(antwort, was);\n", "        fertig += stueck.length;\n        if (fertig === stueck.length) this.pruefen(antwort, was);\n"],
  ["S4 ohne Sonderfall erstes Stueck", "        if (fertig === 0) this.pruefen(antwort, was);\n", ""],
  ["S5 Einzahl falsch", "n === 1 ? einheit[0] : einheit[1]", "einheit[1]"],
];
const datei = join(K, AG);
for (const [name, alt, neu] of M) {
  const orig = readFileSync(datei, "utf8");
  const n = orig.split(alt).length - 1;
  if (n !== 1) { console.log(`## ${name}: ERSETZUNG GREIFT ${n}-mal`); continue; }
  writeFileSync(datei, orig.replace(alt, neu));
  const r = spawnSync("node", [join(K, "scripts/test-actionguard.mjs")], { cwd: K, encoding: "utf8" });
  writeFileSync(datei, orig);
  const z = (r.stdout + r.stderr).split("\n").filter((x) => /^FAIL|fehlgeschlagen|^OK|Stücke/.test(x)).slice(0, 10);
  console.log(`## ${name} → exit ${r.status}\n   ${z.join("\n   ")}`);
}
