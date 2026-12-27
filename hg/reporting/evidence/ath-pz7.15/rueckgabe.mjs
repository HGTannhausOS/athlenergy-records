// Welche exportierten Aktionen haben ihren Rueckgabetyp geaendert? HEAD gegen Arbeitsbaum.
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";
import ts from "/Users/lukaslue/orca/workspaces/athlenergy/ath-pz715/node_modules/typescript/lib/typescript.js";

const wt = "/Users/lukaslue/orca/workspaces/athlenergy/ath-pz715";
const dateien = execFileSync("git", ["diff", "--name-only", "--", "src"], { cwd: wt, encoding: "utf8" })
  .split("\n")
  .filter((d) => /actions[^/]*\.ts$/.test(d));

function typen(quelle) {
  const sf = ts.createSourceFile("x.ts", quelle, ts.ScriptTarget.Latest, true);
  const m = new Map();
  for (const s of sf.statements) {
    if (ts.isFunctionDeclaration(s) && s.name && s.modifiers?.some((x) => x.kind === ts.SyntaxKind.ExportKeyword))
      m.set(s.name.text, s.type ? s.type.getText(sf) : "(ohne)");
  }
  return m;
}

for (const d of dateien) {
  const alt = typen(execFileSync("git", ["show", `HEAD:${d}`], { cwd: wt, encoding: "utf8" }));
  const neu = typen(readFileSync(`${wt}/${d}`, "utf8"));
  for (const [name, t] of neu) {
    const a = alt.get(name);
    if (a !== t) console.log(`${d}\t${name}\t${a ?? "(neu)"} -> ${t}`);
  }
}
