// Probe (critical ath-pz7.18 Runde 3): slotStand.ts transpilieren und
// die Wiederherstellung eines Entwurfs gegen geaenderte / geloeschte Saetze rechnen.
// Aufruf: node probe-slotstand.cjs <worktree-root>
const fs = require("fs");
const path = require("path");
const root = process.argv[2];
const ts = require(path.join(root, "node_modules/typescript"));
const src = fs.readFileSync(path.join(root, "src/components/training/slotStand.ts"), "utf8");
const js = ts.transpileModule(src, { compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020 } }).outputText;
const m = { exports: {} };
new Function("module", "exports", "require", js)(m, m.exports, require);
const S = m.exports;

const row = (w, r, rpe) => ({ weight: w, reps: r, repsLeft: "", repsRight: "", weightLeft: "", weightRight: "", rpe, distance: "", pace: "", duration: "" });
const leer = () => row("", "", "");

// Entwurf, nach dem Speichern auf der letzten Folie geschrieben: Formular = Basis = 200 kg.
const draftForm = { A: [row("200", "5", "9"), leer()] };
const draftBasis = { A: { saetze: { 1: row("200", "5", "9") }, notiz: "" } };

function fall(name, existing) {
  const exercises = [{ training_exercise_id: "A", existing, note: "" }];
  const baseForm = { A: [existing[1] ? row(String(existing[1].weight), String(existing[1].reps), String(existing[1].rpe)) : leer(), leer()] };
  const merged = { A: draftForm.A };
  const rest = S.saetzeOhneGeloeschtes(merged, draftBasis, exercises, baseForm);
  const frischeBasis = S.basisVon(exercises, baseForm);
  const markiert = S.satzUnveraendert(frischeBasis.A, 1, rest.A[0]);
  console.log(`${name}: Formular Satz 1 = ${rest.A[0].weight || "(leer)"} kg, Server = ${existing[1] ? existing[1].weight + " kg" : "(keiner)"}, unveraendert-Kennzeichen = ${markiert}`);
}

fall("geloescht", {});
fall("unveraendert", { 1: { weight: 200, reps: 5, rpe: 9 } });
fall("korrigiert auf 20 kg (anderes Geraet / Live)", { 1: { weight: 20, reps: 5, rpe: 9 } });
