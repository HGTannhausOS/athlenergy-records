// Vergleicht das alte Formular (entwicklung:src/app/login/page.tsx) mit LoginForm.tsx,
// Zeile fuer Zeile nach Entfernen der Einrueckung.
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const cwd = process.argv[2];
const alt = execFileSync("git", ["show", "entwicklung:src/app/login/page.tsx"], { cwd, encoding: "utf8" });
const neu = readFileSync(`${cwd}/src/app/login/LoginForm.tsx`, "utf8");
const norm = (s) => s.split("\n").map((z) => z.trim()).filter((z) => z !== "");

const a = norm(alt);
const n = norm(neu);
// Logik: von `const router` bis zur Zeile vor `return (`
const logik = (z) => z.slice(z.indexOf("const router = useRouter();"), z.indexOf("return ("));
// Formular: von `<form` bis `</form>`
const form = (z) => z.slice(z.findIndex((x) => x.startsWith("<form")), z.indexOf("</form>") + 1);
const imp = (z) => z.filter((x) => x.startsWith("import "));

function gleich(name, x, y) {
  const ok = x.length === y.length && x.every((v, i) => v === y[i]);
  console.log(`${ok ? "GLEICH" : "ANDERS"} ${name}: ${x.length} / ${y.length} Zeilen`);
  if (!ok) for (let i = 0; i < Math.max(x.length, y.length); i++) if (x[i] !== y[i]) console.log(`  ${i}: ${x[i]} | ${y[i]}`);
  return ok;
}
const r = [gleich("Importe", imp(a), imp(n)), gleich("Logik", logik(a), logik(n)), gleich("Formular", form(a), form(n))];
console.log("Erste Zeile neu:", n[0]);
process.exit(r.every(Boolean) ? 0 : 1);
