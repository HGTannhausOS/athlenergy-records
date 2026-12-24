// Gibt je Muster der Policy nur Merkmale aus (nie den Text): Art, ob JS es uebersetzt,
// und Konstrukte, die in Python und JavaScript Verschiedenes bedeuten.
import { readFileSync } from "node:fs";
const eintraege = JSON.parse(readFileSync(process.argv[2], "utf8")).secret;
const merkmale = {
  "\\Z": /\\Z/, "\\A": /\\A/, "(?": /\(\?(?![:=!<])/, "(?<name": /\(\?<(?![=!])/, "\\d": /\\d/, "\\w": /\\w/, "\\b": /\\b/,
  "{,n}": /\{,\d+\}/, "$": /(?<!\\)\$/, "^": /(?<!\\)\^/, "nicht-ASCII": /[^\x00-\x7f]/, "\\p": /\\[pP]/, "\\u/\\x": /\\[ux]/,
  "\\N": /\\N/, "\\g": /\\g/, "[[": /\[\[/, "*+/++": /[*+?}]\+/,
};
eintraege.forEach((e, i) => {
  const [p, k] = typeof e === "string" ? [e, "any(string)"] : [e.pattern, e.kind ?? "any(default)"];
  let js = "ok";
  try { new RegExp(p, "g"); } catch { js = "SyntaxError"; }
  const f = Object.entries(merkmale).filter(([, re]) => re.test(p)).map(([n]) => n);
  console.log(`#${i + 1} kind=${k} js=${js} laenge=${p.length} merkmale=[${f.join(" ")}]`);
});
