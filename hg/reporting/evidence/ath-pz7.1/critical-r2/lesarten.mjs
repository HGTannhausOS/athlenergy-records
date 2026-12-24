// Weitere Lesarten Python gegen JavaScript (gu), nur fuer den Text von ath-ayh. Gedruckt nur Zahlen.
import { spawnSync } from "node:child_process";
const faelle = [
  ["\\s an U+001C", "a\\sb", "a\u001cb"],
  ["\\s an U+0085", "a\\sb", "a\u0085b"],
  [". an U+2028", "a.b", "a\u2028b"],
  [". an U+2029", "a.b", "a\u2029b"],
];
for (const [name, muster, text] of faelle) {
  const js = [...text.matchAll(new RegExp(muster, "gu"))].length;
  const py = spawnSync("python3", ["-I", "-c", "import re,sys\nprint(len(re.findall(sys.argv[1], sys.argv[2])))", muster, text], { encoding: "utf8" }).stdout.trim();
  console.log(`${name}: JavaScript ${js}, Python ${py}`);
}
