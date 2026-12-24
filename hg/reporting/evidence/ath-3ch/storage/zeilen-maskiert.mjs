// Zeigt Zeilen einer Datei, die ein Wort enthalten, mit geschwaerzten String-Literalen (scratch, storage 2).
// Aufruf: node zeilen-maskiert.mjs <datei> <regex>
import { readFileSync } from "node:fs";
const re = new RegExp(process.argv[3], "i");
readFileSync(process.argv[2], "utf8").split("\n").forEach((z, i) => {
  if (!re.test(z)) return;
  const m = z.replace(/(["'`])((?:\\.|(?!\1).)*)\1/g, (_, q, inhalt) => `${q}<str ${inhalt.length}>${q}`);
  console.log(`${i + 1}: ${m}`);
});
