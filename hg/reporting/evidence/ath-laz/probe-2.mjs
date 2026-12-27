// Proben critical Runde 2 (ath-laz): spielt die Ablaeufe von TrainingDayView mit den
// ECHTEN Funktionen am Stand 03bc2d4 nach (slotStand inkl. zeilenZahl, satzAusZeile,
// day.buildSetStates, offeneSeite.planeSpeichern). Liest die Quellen des Worktrees
// nur (Uebersetzung im Speicher), schreibt nichts dorthin.
// Aufruf: node probe-2.mjs <worktree>
import { readFileSync } from "node:fs";
import { join, resolve } from "node:path";
import Module, { createRequire } from "node:module";

const root = resolve(process.argv[2]);
const req = createRequire(join(root, "package.json"));
const ts = req("typescript");
Module._extensions[".ts"] = (m, datei) =>
  m._compile(
    ts.transpileModule(readFileSync(datei, "utf8"), {
      fileName: datei,
      compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020, esModuleInterop: true },
    }).outputText,
    datei
  );
const origResolve = Module._resolveFilename;
Module._resolveFilename = function (r, ...rest) {
  if (r.startsWith("@/")) {
    for (const end of [".ts", ".tsx", "/index.ts"]) {
      try { return origResolve.call(this, join(root, "src", r.slice(2) + end), ...rest); } catch { /* weiter */ }
    }
  }
  return origResolve.call(this, r, ...rest);
};
const S = req(join(root, "src/components/training/slotStand.ts"));
const A = req(join(root, "src/components/training/satzAusZeile.ts"));
const D = req(join(root, "src/lib/training/day.ts"));
const O = req(join(root, "src/lib/training/offeneSeite.ts"));

const out = (name, wert) => console.log(`${name}: ${JSON.stringify(wert)}`);

// --- Nachbau der Komponente (TrainingDayView.tsx an 03bc2d4) --------------------
// initState Z. 231-238: buildSetStates(zeilenZahl(ex.sets, ex.existing), ex.existing)
const initState = (exs) => Object.fromEntries(exs.map((ex) => [ex.training_exercise_id, D.buildSetStates(S.zeilenZahl(ex.sets, ex.existing), ex.existing)]));
const initNotes = (exs) => Object.fromEntries(exs.map((ex) => [ex.training_exercise_id, ex.note ?? ""]));
function seite(exs) {
  return { exs, form: initState(exs), notes: initNotes(exs), basis: S.basisVon(exs, initState(exs)), vorige: exs };
}
// handleSave: Eintraege wie Z. 1725-1745
function eintraege(p) {
  return p.exs.map((ex) => ({
    training_exercise_id: ex.training_exercise_id,
    exercise_id: "x",
    note: p.notes[ex.training_exercise_id] ?? "",
    ...(S.notizUnveraendert(p.basis?.[ex.training_exercise_id], p.notes[ex.training_exercise_id] ?? "") ? { notizUnveraendert: true } : {}),
    bekannteSaetze: S.bekannteSaetzeVon(p.basis?.[ex.training_exercise_id]),
    sets: (p.form[ex.training_exercise_id] ?? []).map((s, i) => ({
      ...A.satzAusZeile(ex.is_unilateral, s, i + 1),
      ...(S.satzUnveraendert(p.basis?.[ex.training_exercise_id], i + 1, s) ? { unveraendert: true } : {}),
    })),
  }));
}
// Server: planeSpeichern gegen { saetze: Map(id -> Map(nr -> Zeile)), notizen: Map(id -> text) }
// antwort=false: Verbindungsabbruch nach dem Schreiben (catch, keine basisNachSpeichern).
function speichern(p, db, { antwort = true } = {}) {
  const e = eintraege(p);
  const plan = O.planeSpeichern(e, db);
  for (const v of plan.vorhaben) {
    db.saetze.set(v.training_exercise_id, new Map(v.endstand.map((z) => [z.set_nr, z])));
    if (v.notiz != null) { if (v.notiz === "") db.notizen.delete(v.training_exercise_id); else db.notizen.set(v.training_exercise_id, v.notiz); }
  }
  if (antwort) {
    const einseitig = new Map(p.exs.map((ex) => [ex.training_exercise_id, ex.is_unilateral]));
    p.basis = S.basisNachSpeichern(p.basis, p.exs.map((x) => x.training_exercise_id), p.form, p.notes,
      (zeile, id) => O.satzTraegtEtwas(A.satzAusZeile(einseitig.get(id) ?? false, zeile, 0)));
  }
  return { eintraege: e, vorhaben: plan.vorhaben, geaendert: plan.geaendert, geloescht: plan.geloescht, auchAngelegt: plan.auchAngelegt,
    meldung: O.geaendertSatz(plan.geaendert) + O.auchAngelegtSatz(plan.auchAngelegt) + O.geloeschtSatz(plan.geloescht) };
}
function lade(plan, db) {
  return plan.map((ex) => ({
    ...ex,
    existing: Object.fromEntries([...(db.saetze.get(ex.training_exercise_id) ?? new Map())].map(([nr, z]) => [nr, z])),
    note: db.notizen.get(ex.training_exercise_id) ?? "",
  }));
}
// Effekt bei neuen `exercises` wie Z. 1519-1533 (router.refresh: Speichern, Warm-up, Wahl)
function neuGeladen(p, exs) {
  const weg = S.geloeschteSlots(p.vorige, exs);
  const altBasis = p.basis;
  p.vorige = exs;
  p.exs = exs;
  p.basis = S.basisVon(exs, initState(exs));
  const neuerZustand = initState(exs);
  const neueNotizen = initNotes(exs);
  p.form = S.ersetzeSlots(S.saetzeOhneGeloeschtes(p.form, altBasis, exs, neuerZustand, weg), weg, neuerZustand);
  p.notes = S.ersetzeSlots(S.notizenOhneGeloeschtes(p.notes, altBasis, exs, neueNotizen, weg), weg, neueNotizen);
}
// Seite ganz neu geladen, Entwurf wiederhergestellt wie Z. 1298-1328 (basis.current = basisVon(frisch))
function ausEntwurf(entwurf, exs) {
  const p = seite(exs);
  const baseForm = initState(exs), baseNotes = initNotes(exs);
  if (S.entwurfSaetzeGelten(entwurf.basis, exs)) {
    const merged = {}; for (const k of Object.keys(baseForm)) merged[k] = entwurf.form[k] ?? baseForm[k];
    p.form = S.saetzeOhneGeloeschtes(merged, entwurf.basis, exs, baseForm);
    p.notes = S.notizenOhneGeloeschtes({ ...baseNotes, ...entwurf.notes }, entwurf.basis, exs, baseNotes);
  }
  return p;
}
const entwurfVon = (p) => JSON.parse(JSON.stringify({ form: p.form, notes: p.notes, basis: p.basis }));
const zeile = (nr, o) => O.alsZeile({ set_nr: nr, ...o });
const kurz = (m) => [...(m ?? new Map()).values()].map((z) => [z.set_nr, z.weight, z.reps]);
const db3 = () => ({ saetze: new Map([["a", new Map([1, 2, 3].map((n) => [n, zeile(n, { weight: 60, reps: 8, rpe: 8 })]))]]), notizen: new Map() });
const PLAN3 = [{ training_exercise_id: "a", sets: 3, is_unilateral: false }];
const tippe4 = (p) => { p.form.a = [...p.form.a, { ...D.emptySet(), weight: "50", reps: "10", rpe: "7" }]; };

// ================================================================================
// A0: Kontrolle (Befund 1A): Athletin tippt mit „+“ Satz 4, Betreuer legt Satz 4 an, Athletin speichert, KEIN Neuladen
{
  const db = db3();
  const p = seite(lade(PLAN3, db));
  tippe4(p);
  db.saetze.get("a").set(4, zeile(4, { weight: 90, reps: 3, rpe: 9 })); // Betreuer in Live
  const r = speichern(p, db);
  out("A0 ohne Neuladen: bekannteSaetze", r.eintraege[0].bekannteSaetze);
  out("A0 ohne Neuladen: DB", kurz(db.saetze.get("a")));
  out("A0 ohne Neuladen: Meldung", r.meldung);
}
// A1: wie A0, aber zwischen Betreuer-Satz und Speichern laedt die Seite neu (router.refresh, z. B. Warm-up abgehakt)
{
  const db = db3();
  const p = seite(lade(PLAN3, db));
  tippe4(p);
  db.saetze.get("a").set(4, zeile(4, { weight: 90, reps: 3, rpe: 9 }));
  neuGeladen(p, lade(PLAN3, db));
  out("A1 nach Neuladen: Zeile 4 im Formular", [p.form.a[3].weight, p.form.a[3].reps]);
  out("A1 nach Neuladen: Basis Satz 4", p.basis.a.saetze[4] ? [p.basis.a.saetze[4].weight, p.basis.a.saetze[4].reps] : null);
  const r = speichern(p, db);
  out("A1 nach Neuladen: bekannteSaetze", r.eintraege[0].bekannteSaetze);
  out("A1 nach Neuladen: Satz 4 gekennzeichnet", r.eintraege[0].sets[3].unveraendert ?? false);
  out("A1 nach Neuladen: DB", kurz(db.saetze.get("a")));
  out("A1 nach Neuladen: Meldung", r.meldung);
}
// A2: wie A0, aber das Handy war gesperrt / Seite ganz neu geladen: Entwurf wiederhergestellt
{
  const db = db3();
  const alt = seite(lade(PLAN3, db));
  tippe4(alt);
  const entwurf = entwurfVon(alt);
  db.saetze.get("a").set(4, zeile(4, { weight: 90, reps: 3, rpe: 9 }));
  const p = ausEntwurf(entwurf, lade(PLAN3, db));
  out("A2 Entwurf: Zeile 4 im Formular", [p.form.a[3].weight, p.form.a[3].reps]);
  const r = speichern(p, db);
  out("A2 Entwurf: bekannteSaetze", r.eintraege[0].bekannteSaetze);
  out("A2 Entwurf: DB", kurz(db.saetze.get("a")));
  out("A2 Entwurf: Meldung", r.meldung);
}
// A3: falsche Meldung nach Verbindungsabbruch: eigener Satz 4 geschrieben, Antwort fehlt, Athletin aendert Satz 4
{
  const db = db3();
  const p = seite(lade(PLAN3, db));
  tippe4(p);
  speichern(p, db, { antwort: false });
  p.form.a[3] = { ...p.form.a[3], reps: "11" };
  const r = speichern(p, db);
  out("A3 nach Abbruch: DB", kurz(db.saetze.get("a")));
  out("A3 nach Abbruch: Meldung", r.meldung);
}

// ================================================================================
// Z1: Luecke ueber der Planzahl: Plan 3, gespeichert 1, 2, 3, 5
{
  const db = db3();
  db.saetze.get("a").set(5, zeile(5, { weight: 40, reps: 12, rpe: 6 }));
  const p = seite(lade(PLAN3, db));
  out("Z1 Zeilen", p.form.a.map((z) => [z.weight, z.reps]));
  out("Z1 bekannteSaetze", S.bekannteSaetzeVon(p.basis.a));
  const r0 = speichern(p, db);
  out("Z1 ohne Aenderung: schreiben/loeschen", [r0.vorhaben[0].schreiben.length, r0.vorhaben[0].loeschen, r0.vorhaben[0].aendertSaetze]);
  p.form.a = p.form.a.slice(0, 4); // „−“
  const r1 = speichern(p, db);
  out("Z1 „−“: loeschen", r1.vorhaben[0].loeschen);
  out("Z1 „−“: DB", kurz(db.saetze.get("a")));
  neuGeladen(p, lade(PLAN3, db));
  out("Z1 „−“, nach Neuladen: Zeilen", p.form.a.map((z) => [z.weight, z.reps]));
  out("Z1 „−“, nach Neuladen: bekannteSaetze", S.bekannteSaetzeVon(p.basis.a));
}
// Z2: Luecke, in Zeile 4 getippt
{
  const db = db3();
  db.saetze.get("a").set(5, zeile(5, { weight: 40, reps: 12, rpe: 6 }));
  const p = seite(lade(PLAN3, db));
  p.form.a[3] = { ...p.form.a[3], weight: "45", reps: "10", rpe: "7" };
  const r = speichern(p, db);
  out("Z2 Zeile 4 getippt: DB", kurz(db.saetze.get("a")));
  out("Z2 Zeile 4 getippt: Meldung", r.meldung);
}
// Z3: Zeile mit „0“ kg je Seite? -> einseitige Uebung, Satz 4 nur weight_left/right = 0 und reps
// (Satz ueber der Planzahl ohne Gewicht, nur Wdh.) – zeilenZahl haengt nur an der Nummer
{
  const plan = [{ training_exercise_id: "a", sets: 3, is_unilateral: true }];
  const db = { saetze: new Map([["a", new Map([[1, zeile(1, { weight: 20, reps: 8, reps_left: 8, reps_right: 8, rpe: 8 })], [4, zeile(4, { weight: null, reps: 10, reps_left: 10, reps_right: 10, weight_left: 0, weight_right: 0, rpe: 7 })]])]]), notizen: new Map() };
  const p = seite(lade(plan, db));
  out("Z3 einseitig 1 und 4 (0/0 kg): Zeilen", p.form.a.length);
  const r = speichern(p, db);
  out("Z3 ohne Aenderung: Meldung / schreiben", [r.meldung, r.vorhaben[0].schreiben.length]);
}
// E1: Entwurf von VOR der Aenderung (3 Zeilen, Basis 1-3), gespeichert 1-4; Athletin hatte Satz 1 getippt
{
  const db = db3();
  db.saetze.get("a").set(4, zeile(4, { weight: 90, reps: 3, rpe: 9 }));
  const vorher = { exs: lade(PLAN3, db) };
  vorher.form = { a: D.buildSetStates(3, vorher.exs[0].existing) }; // alter initState: Planzahl
  vorher.basis = S.basisVon(vorher.exs, vorher.form);
  vorher.notes = { a: "" };
  vorher.form.a[0] = { ...vorher.form.a[0], reps: "9" };
  const p = ausEntwurf(entwurfVon(vorher), lade(PLAN3, db));
  out("E1 alter Entwurf: Zeilen", p.form.a.map((z) => [z.weight, z.reps]));
  const r = speichern(p, db);
  out("E1 alter Entwurf: DB", kurz(db.saetze.get("a")));
  out("E1 alter Entwurf: Meldung", r.meldung);
}
// E2: wie E1, aber im alten Entwurf mit „−“ Zeile 3 entfernt (Formular 2 Zeilen)
{
  const db = db3();
  db.saetze.get("a").set(4, zeile(4, { weight: 90, reps: 3, rpe: 9 }));
  const vorher = { exs: lade(PLAN3, db) };
  vorher.form = { a: D.buildSetStates(3, vorher.exs[0].existing).slice(0, 2) };
  vorher.basis = S.basisVon(vorher.exs, { a: D.buildSetStates(3, vorher.exs[0].existing) });
  vorher.notes = { a: "" };
  const p = ausEntwurf(entwurfVon(vorher), lade(PLAN3, db));
  out("E2 alter Entwurf mit „−“: Zeilen", p.form.a.map((z) => [z.weight, z.reps]));
  const r = speichern(p, db);
  out("E2 alter Entwurf mit „−“: DB", kurz(db.saetze.get("a")));
  out("E2 alter Entwurf mit „−“: Meldung", r.meldung);
}
// E3: alter Entwurf, Athletin hatte mit „+“ Satz 4 getippt (4 Zeilen), Basis 1-3; gespeichert 1-3 (nicht gespeichert)
{
  const db = db3();
  const vorher = seite(lade(PLAN3, db));
  tippe4(vorher);
  const p = ausEntwurf(entwurfVon(vorher), lade(PLAN3, db));
  out("E3 Entwurf mit getipptem Satz 4: Zeilen", p.form.a.map((z) => [z.weight, z.reps]));
  const r = speichern(p, db);
  out("E3: DB / Meldung", [kurz(db.saetze.get("a")), r.meldung]);
}

// ================================================================================
// N1/N2 (Befund 1B) am Stand 03bc2d4
{
  const db = { saetze: new Map([["a", new Map([[1, zeile(1, { weight: 60, reps: 8, rpe: 8 })]])]]), notizen: new Map() };
  const p = seite(lade(PLAN3, db));
  db.notizen.set("a", "Schulter zwickt");
  p.form.a[1] = { ...p.form.a[1], weight: "60", reps: "8", rpe: "8" };
  speichern(p, db);
  neuGeladen(p, lade(PLAN3, db));
  out("N1 nach Neuladen: Notiz im Formular", p.notes.a);
  p.form.a[2] = { ...p.form.a[2], weight: "60", reps: "6", rpe: "9" };
  const r2 = speichern(p, db);
  out("N1 Speichern 2: notizUnveraendert", r2.eintraege[0].notizUnveraendert ?? false);
  out("N1 nach Speichern 2: Notiz in der DB", db.notizen.get("a") ?? null);
}
{
  const db = { saetze: new Map([["a", new Map([[1, zeile(1, { weight: 60, reps: 8, rpe: 8 })]])]]), notizen: new Map() };
  const alt = seite(lade(PLAN3, db));
  alt.form.a[1] = { ...alt.form.a[1], weight: "60", reps: "8", rpe: "8" };
  const entwurf = entwurfVon(alt);
  db.notizen.set("a", "Schulter zwickt");
  const p = ausEntwurf(entwurf, lade(PLAN3, db));
  out("N2 Entwurf: Notiz im Formular", p.notes.a);
  speichern(p, db);
  out("N2 nach Speichern: Notiz in der DB", db.notizen.get("a") ?? null);
}
// N3: Notiz getippt (Leerraum am Ende), gespeichert, Neuladen, nochmal speichern -> keine Meldung, bleibt
{
  const db = db3();
  const p = seite(lade(PLAN3, db));
  p.notes.a = "Knie ";
  speichern(p, db);
  neuGeladen(p, lade(PLAN3, db));
  p.form.a[0] = { ...p.form.a[0], reps: "9" };
  const r = speichern(p, db);
  out("N3 Notiz mit Leerraum: Formular / DB / Meldung", [p.notes.a, db.notizen.get("a") ?? null, r.meldung]);
}
