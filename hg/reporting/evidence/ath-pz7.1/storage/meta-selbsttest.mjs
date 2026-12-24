// Kann der Selbsttest selbst rot werden? (ath-pz7.1, storage Durchgang 2)
// Baut Kopien von scripts/test-zaehle-geheimnisse.mjs mit absichtlich falschen Erwartungen und
// erwartet jeweils Ausgang 1 und die genannte FAIL-Zeile. Danach baut es das zip des Tests nach und
// laesst Pythons zipfile es pruefen.
//   node meta-selbsttest.mjs <worktree>
import { spawnSync } from "node:child_process";
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const wt = process.argv[2];
const quelle = readFileSync(join(wt, "scripts/test-zaehle-geheimnisse.mjs"), "utf8");
const tmp = mkdtempSync(join(tmpdir(), "meta-selbsttest-"));
process.on("exit", () => rmSync(tmp, { recursive: true, force: true }));

const ROOT = 'const root = resolve(import.meta.dirname, "..");';
let fail = 0;
function fall(name, ersetzen, erwartetFail) {
  if (!quelle.includes(ROOT)) throw new Error("root-Zeile nicht gefunden");
  const neu = ersetzen(quelle.replace(ROOT, `const root = ${JSON.stringify(wt)};`));
  const p = join(tmp, `t-${name.replace(/\W+/g, "-")}.mjs`);
  writeFileSync(p, neu);
  const r = spawnSync(process.execPath, [p], { encoding: "utf8", timeout: 300000 });
  const failZeilen = (r.stderr ?? "").split("\n").filter((l) => l.startsWith("FAIL"));
  const ok = neu !== quelle.replace(ROOT, `const root = ${JSON.stringify(wt)};`) || name === "unveraendert";
  const treffer = erwartetFail === null ? r.status === 0 && failZeilen.length === 0 : r.status === 1 && failZeilen.some((l) => l.includes(erwartetFail));
  console.log(`${ok && treffer ? "ok  " : "FAIL"} ${name}: Ausgang ${r.status}, FAIL-Zeilen ${failZeilen.length}${failZeilen.length ? `\n     ${failZeilen.join("\n     ")}` : ""}`);
  if (!(ok && treffer)) fail++;
}

fall("unveraendert", (s) => s, null);
// Erwartung zu eng: ein Label aus der Liste genommen → „zuviel“ beim genauen Vergleich.
fall("genau erkennt zuviel", (s) => s.replace("const alleNichtText = [...NICHT_TEXT.map(([n]) => NICHT_TEXT_LABEL(n)), \"zip neben Textdatei: Ausgang 2, keine Zahl\"];",
  "const alleNichtText = [...NICHT_TEXT.map(([n]) => NICHT_TEXT_LABEL(n))];"), "Selbsttest nachsichtig dekodiert");
// Erwartung zu weit: ein Label, das nicht rot wird → „fehlt“.
fall("erkennt fehlendes Rot", (s) => s.replace('[NICHT_TEXT_LABEL("NUL-Byte in sonst gueltigem UTF-8")], true]',
  '[NICHT_TEXT_LABEL("NUL-Byte in sonst gueltigem UTF-8"), "sauber: 0"], true]'), "Selbsttest NUL-Byte nicht abgewiesen");

// Das zip des Tests: dieselbe Funktion, von Python geprueft (testzip und Inhalt).
const start = quelle.indexOf("function zipMit(");
const ende = quelle.indexOf("\n}\n", start) + 3;
const zipMit = new Function("Buffer", "deflateRawSync", "crc32", `${quelle.slice(start, ende)}; return zipMit;`)(
  Buffer, (await import("node:zlib")).deflateRawSync, (await import("node:zlib")).crc32);
const zp = join(tmp, "probe.zip");
writeFileSync(zp, zipMit("1_datenbank.txt", "Zeile eins\nZeile zwei\n"));
const py = spawnSync("python3", ["-I", "-c",
  "import sys,zipfile; z=zipfile.ZipFile(sys.argv[1]); print(z.testzip(), z.namelist(), z.read('1_datenbank.txt').count(b'\\n'))", zp], { encoding: "utf8" });
const zipOk = py.status === 0 && py.stdout.trim() === "None ['1_datenbank.txt'] 2";
console.log(`${zipOk ? "ok  " : "FAIL"} zip des Tests ist ein gueltiges Archiv: ${py.stdout.trim() || py.stderr.trim()}`);
if (!zipOk) fail++;

console.log(fail === 0 ? "OK – der Selbsttest kann rot werden, das zip ist echt" : `${fail} Faelle falsch`);
process.exit(fail === 0 ? 0 : 1);
