// Durchgang 4: Fahrplan-Abfragen gegen die geprueften Dateien, und
// 0160-auffaellig Byte fuer Byte gegen den Stand im letzten Commit (HEAD).
// Schreibt nichts.  node vergleiche-fahrplan-4.mjs <worktree>
import { readFileSync } from "node:fs";
import { execFileSync } from "node:child_process";
import { createHash } from "node:crypto";

const wt = process.argv[2];
const hier = new URL(".", import.meta.url).pathname;
const jetzt = readFileSync(`${wt}/docs/grosses-update.md`, "utf8");
const head = execFileSync("git", ["-C", wt, "show", "HEAD:docs/grosses-update.md"], { encoding: "utf8" });
const block = (text, name) => {
  const marke = `<!-- abfrage: ${name} -->\n\`\`\`sql\n`;
  const a = text.indexOf(marke);
  if (a < 0 || text.indexOf(marke, a + 1) >= 0) throw new Error(`${name}: Marke fehlt oder doppelt`);
  const s = a + marke.length;
  return text.slice(s, text.indexOf("```", s));
};
const sha = (s) => createHash("sha256").update(Buffer.from(s, "utf8")).digest("hex").slice(0, 16);
let fehler = 0;
const vergleiche = (was, a, b) => {
  const gleich = Buffer.from(a, "utf8").equals(Buffer.from(b, "utf8"));
  if (!gleich) fehler++;
  console.log(`${was}: ${gleich ? "gleich" : "VERSCHIEDEN"} (${Buffer.byteLength(a)} / ${Buffer.byteLength(b)} Bytes, sha256 ${sha(a)} / ${sha(b)})`);
};
vergleiche("0160-auffaellig jetzt gegen HEAD", block(jetzt, "0160-auffaellig"), block(head, "0160-auffaellig"));
vergleiche("0160-auffaellig jetzt gegen auffaellig.sql", block(jetzt, "0160-auffaellig"), readFileSync(`${hier}auffaellig.sql`, "utf8"));
vergleiche("0160-rechte jetzt gegen HEAD", block(jetzt, "0160-rechte"), block(head, "0160-rechte"));
vergleiche("0160-sicherung-0155 jetzt gegen sicherung-0155-4.sql", block(jetzt, "0160-sicherung-0155"), readFileSync(`${hier}sicherung-0155-4.sql`, "utf8"));
vergleiche("0160-geburtsdatum jetzt gegen geburtsdatum-4.sql", block(jetzt, "0160-geburtsdatum"), readFileSync(`${hier}geburtsdatum-4.sql`, "utf8"));
process.exit(fehler ? 1 : 0);
