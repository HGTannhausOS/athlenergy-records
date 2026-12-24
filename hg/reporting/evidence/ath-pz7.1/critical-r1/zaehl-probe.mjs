// Proben am Zaehlwerkzeug, nur im Scratch. Gibt nur Zahlen und Ausgaenge aus, nie einen Wert.
// Aufruf (aus dem Worktree): node <scratch>/zaehl-probe.mjs <scratch>/zaehl-probe
import { mkdirSync, writeFileSync, rmSync, existsSync } from "node:fs";
import { join } from "node:path";
import { spawnSync, execFileSync } from "node:child_process";
import { gzipSync } from "node:zlib";

const dir = process.argv[2];
if (existsSync(dir)) rmSync(dir, { recursive: true });
mkdirSync(dir, { recursive: true });

// Erfundener JWT-foermiger Wert, aus Teilen gebaut, damit er nirgends als Text steht.
const teil = "ey" + "J" + "hbGciOiJIUzI1NiJ9";
const fake = `${teil}.${"ey" + "J"}zdWIiOiJwcm9iZSJ9.abcdefgh`;
const zeile = `Fehler: key ${fake}\n`;

const faelle = {
  "klar.txt": Buffer.from(zeile, "utf8"),
  "leer.txt": Buffer.alloc(0),
  "utf16le.txt": Buffer.concat([Buffer.from([0xff, 0xfe]), Buffer.from(zeile, "utf16le")]),
  "protokoll.txt.gz": gzipSync(Buffer.from(zeile.repeat(3), "utf8")),
  "bom-utf8.txt": Buffer.concat([Buffer.from([0xef, 0xbb, 0xbf]), Buffer.from(zeile, "utf8")]),
  "crlf-ansi.txt": Buffer.from(`\x1b[31m${zeile.trim()}\x1b[0m\r\n`, "utf8"),
};
for (const [n, b] of Object.entries(faelle)) writeFileSync(join(dir, n), b);

// zip ueber das System-zip (deflate), wie GitHubs Log-Download
const zipQuelle = join(dir, "zipquelle");
mkdirSync(zipQuelle);
writeFileSync(join(zipQuelle, "1_datenbank.txt"), zeile.repeat(5));
const zipErg = spawnSync("zip", ["-q", "-j", join(dir, "logs.zip"), join(zipQuelle, "1_datenbank.txt")]);
const tool = "scripts/zaehle-geheimnisse.mjs";
const lauf = (args) => {
  const r = spawnSync("node", [tool, ...args], { encoding: "utf8" });
  return `Ausgang ${r.status} · stdout ${JSON.stringify(r.stdout.trim())} · stderr-Zeilen ${r.stderr.trim() ? r.stderr.trim().split("\n").length : 0}`;
};
for (const n of Object.keys(faelle)) console.log(`${n.padEnd(18)} ${lauf([join(dir, n)])}`);
console.log(`${"logs.zip".padEnd(18)} zip-Ausgang ${zipErg.status} · ${lauf([join(dir, "logs.zip")])}`);
console.log(`${"zipquelle/ (txt)".padEnd(18)} ${lauf([zipQuelle])}`);

// Python-Muster, die JS ohne u-Flag still anders liest
const pol = (muster) => {
  const p = join(dir, `pol-${Math.random().toString(36).slice(2, 8)}.json`);
  writeFileSync(p, JSON.stringify({ secret: [{ pattern: muster, kind: "value" }] }));
  return p;
};
writeFileSync(join(dir, "probe-wert.txt"), "kennwort probewertQ9\n");
for (const [name, muster] of [
  ["\\Z (Python: Textende)", "probewertQ9\\s*\\Z"],
  ["{,3} (Python: 0..3)", "probewert[A-Z]{,3}9"],
  ["(?i) inline", "(?i)PROBEWERTQ9"],
  ["(?i:..) scoped", "(?i:PROBEWERTQ9)"],
  ["Kontrolle literal", "probewertQ9"],
]) {
  const p = pol(muster);
  const js = lauf(["--policy", p, join(dir, "probe-wert.txt")]);
  const py = spawnSync("python3", ["-I", "-c",
    "import re,sys,json;m=json.load(open(sys.argv[1]))['secret'][0]['pattern'];t=open(sys.argv[2]).read();print(len(list(re.compile(m).finditer(t))))",
    p, join(dir, "probe-wert.txt")], { encoding: "utf8" });
  console.log(`${name.padEnd(26)} JS-Werkzeug: ${js} · Python re: ${py.stdout.trim() || "Fehler " + py.status}`);
}
console.log(`node ${process.version}`);
