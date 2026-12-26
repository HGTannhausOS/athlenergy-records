// Probe (critical, ath-pz7.13 r1): Funktion wörtlich aus scripts/test-ladezeit.mjs @ 2a85112 kopiert.
const SCHWER = "jspdf";
function statischeSchwerImporte(quelltext) {
  const q = quelltext
    .replace(/\/\*[\s\S]*?\*\//g, "")
    .replace(/(^|[^:\\])\/\/[^\n]*/g, "$1");
  const treffer = [];
  const mitNamen = new RegExp(
    `(?:^|[\\s;}])(?:import|export)\\s+(?!type\\b)(?:(?:(?!\\bfrom\\b)[^;"'\`])*?)\\bfrom\\s*["'](${SCHWER}[^"']*)["']`,
    "g"
  );
  const ohneNamen = new RegExp(`(?:^|[\\s;}])import\\s*["'](${SCHWER}[^"']*)["']`, "g");
  const verlangt = new RegExp(`\\brequire\\s*\\(\\s*["'](${SCHWER}[^"']*)["']\\s*\\)`, "g");
  for (const re of [mitNamen, ohneNamen, verlangt])
    for (const m of q.matchAll(re)) treffer.push(m[1]);
  return treffer;
}

const faelle = {
  // erwartet 1
  "use client davor": [`"use client";\nimport jsPDF from "jspdf";`, 1],
  "default + type-Name": [`import jsPDF, { type X } from "jspdf";`, 1],
  "export *": [`export * from "jspdf-autotable";`, 1],
  "import-equals": [`import J = require("jspdf");`, 1],
  "Kommentar direkt davor": [`/* x */import jsPDF from "jspdf";`, 1],
  "nach accept image/* und spaeterem Blockkommentar (require in Funktion)": [
    `const a = <input accept="image/*" />;\nfunction f() { const p = require("jspdf"); }\n/** doc */`, 1],
  "Import nach String mit image/* oben und Blockkommentar spaeter": [
    `const A = "image/*";\nimport jsPDF from "jspdf";\n/** doc */ const b = 1;`, 1],
  "zwei Anweisungen auf einer Zeile, // im String davor": [
    `const u = "a//b"; import jsPDF from "jspdf";`, 1],
  "Default-Import heisst type": [`import type from "jspdf";`, 1],
  "export type gemischt": [`export { type T, default } from "jspdf";`, 1],
  // erwartet 0
  "export type": [`export type { T } from "jspdf";`, 0],
  "import mit Leerzeichen vor Klammer": [`const m = await import ("jspdf");`, 0],
  "Array.from davor": [`import a from "x"\nconst b = Array.from(c)\nimport type { T } from "jspdf"`, 0],
};
let falsch = 0;
for (const [name, [text, soll]] of Object.entries(faelle)) {
  const n = statischeSchwerImporte(text).length;
  const ok = n === soll;
  if (!ok) falsch++;
  console.log(`${ok ? "ok  " : "ABW "} ${name}: ${n} Treffer, erwartet ${soll}`);
}
console.log(`${falsch} Abweichungen`);
