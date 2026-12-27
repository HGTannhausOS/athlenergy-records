// Proben critical 1B (ath-laz): spielt die Ablaeufe von TrainingDayView mit den
// echten Funktionen aus slotStand, satzAusZeile, day (buildSetStates) und
// offeneSeite (planeSpeichern) nach. Liegt nur in der Kopie im Scratch.
import { readFileSync } from "node:fs";
import { join, resolve } from "node:path";
import Module, { createRequire } from "node:module";
import ts from "typescript";

const root = resolve(import.meta.dirname, "..");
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
const req = createRequire(import.meta.url);
const S = req(join(root, "src/components/training/slotStand.ts"));
const A = req(join(root, "src/components/training/satzAusZeile.ts"));
const D = req(join(root, "src/lib/training/day.ts"));
const O = req(join(root, "src/lib/training/offeneSeite.ts"));

const out = (name, wert) => console.log(`${name}: ${JSON.stringify(wert)}`);

// --- Nachbau der Komponente (TrainingDayView.tsx) -------------------------------
// FIX_ZEILEN=1: Vorschlag des Befunds – so viele Zeilen wie Plan ODER hoechste gespeicherte Satznummer.
const zeilenZahl = (ex) => (process.env.FIX_ZEILEN ? Math.max(ex.sets, 0, ...Object.keys(ex.existing ?? {}).map(Number)) : ex.sets);
const initState = (exs) => Object.fromEntries(exs.map((ex) => [ex.training_exercise_id, D.buildSetStates(zeilenZahl(ex), ex.existing)]));
const initNotes = (exs) => Object.fromEntries(exs.map((ex) => [ex.training_exercise_id, ex.note ?? ""]));
function seite(exs) {
  return { exs, form: initState(exs), notes: initNotes(exs), basis: S.basisVon(exs, initState(exs)), vorige: exs };
}
// handleSave: Eintraege wie Z. 1716-1741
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
// Server: planeSpeichern gegen eine Datenbank { saetze: Map(id -> Map(nr -> Zeile)), notizen: Map(id -> text) }
function speichern(p, db) {
  const e = eintraege(p);
  const plan = O.planeSpeichern(e, db);
  for (const v of plan.vorhaben) {
    const m = new Map(v.endstand.map((z) => [z.set_nr, z]));
    db.saetze.set(v.training_exercise_id, m);
    if (v.notiz != null) { if (v.notiz === "") db.notizen.delete(v.training_exercise_id); else db.notizen.set(v.training_exercise_id, v.notiz); }
  }
  // ok -> basisNachSpeichern wie Z. 1762-1769
  const einseitig = new Map(p.exs.map((ex) => [ex.training_exercise_id, ex.is_unilateral]));
  p.basis = S.basisNachSpeichern(p.basis, p.exs.map((x) => x.training_exercise_id), p.form, p.notes,
    (zeile, id) => O.satzTraegtEtwas(A.satzAusZeile(einseitig.get(id) ?? false, zeile, 0)));
  return { eintraege: e, vorhaben: plan.vorhaben, geaendert: plan.geaendert, geloescht: plan.geloescht };
}
// Lader: existing/note aus der Datenbank (buildTrainingDay: existing = alle Saetze, sets = Planzahl)
function lade(plan, db) {
  return plan.map((ex) => ({
    ...ex,
    existing: Object.fromEntries([...(db.saetze.get(ex.training_exercise_id) ?? new Map())].map(([nr, z]) => [nr, z])),
    note: db.notizen.get(ex.training_exercise_id) ?? "",
  }));
}
// Effekt bei neuen `exercises` wie Z. 1516-1530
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
const zeile = (nr, o) => O.alsZeile({ set_nr: nr, ...o });
const kurz = (m) => [...(m ?? new Map()).values()].map((z) => [z.set_nr, z.weight, z.reps]);

// ================================================================================
// N1: leere Notiz, Betreuer legt eine an, Athlet speichert zweimal (dazwischen Neuladen)
{
  const plan = [{ training_exercise_id: "a", sets: 3, is_unilateral: false }];
  const db = { saetze: new Map([["a", new Map([[1, zeile(1, { weight: 60, reps: 8, rpe: 8 })]])]]), notizen: new Map() };
  const p = seite(lade(plan, db));
  db.notizen.set("a", "Schulter zwickt"); // Betreuer in Live
  p.form.a = p.form.a.map((z, i) => (i === 1 ? { ...z, weight: "60", reps: "8", rpe: "8" } : z)); // Athlet tippt Satz 2
  const r1 = speichern(p, db);
  out("N1 Speichern 1: notizUnveraendert geschickt", r1.eintraege[0].notizUnveraendert ?? false);
  out("N1 nach Speichern 1: Notiz in der DB", db.notizen.get("a") ?? null);
  neuGeladen(p, lade(plan, db)); // router.refresh nach dem Speichern
  out("N1 nach Neuladen: Notiz im Formular", p.notes.a);
  out("N1 nach Neuladen: Notiz der Basis", p.basis.a.notiz);
  p.form.a = p.form.a.map((z, i) => (i === 2 ? { ...z, weight: "60", reps: "6", rpe: "9" } : z)); // Athlet tippt Satz 3
  const r2 = speichern(p, db);
  out("N1 Speichern 2: notizUnveraendert geschickt", r2.eintraege[0].notizUnveraendert ?? false);
  out("N1 Speichern 2: Vorhaben notiz", r2.vorhaben[0].notiz);
  out("N1 nach Speichern 2: Notiz in der DB", db.notizen.get("a") ?? null);
  out("N1 Meldung geaendert/geloescht", [r2.geaendert, r2.geloescht]);
}

// N2: dasselbe ueber den Entwurf: Athlet tippt (Entwurf mit Notiz ""), Betreuer legt Notiz an, Seite ganz neu geladen
{
  const plan = [{ training_exercise_id: "a", sets: 3, is_unilateral: false }];
  const db = { saetze: new Map([["a", new Map([[1, zeile(1, { weight: 60, reps: 8, rpe: 8 })]])]]), notizen: new Map() };
  const alt = seite(lade(plan, db));
  alt.form.a = alt.form.a.map((z, i) => (i === 1 ? { ...z, weight: "60", reps: "8", rpe: "8" } : z));
  const entwurf = JSON.parse(JSON.stringify({ form: alt.form, notes: alt.notes, basis: alt.basis }));
  db.notizen.set("a", "Schulter zwickt");
  const exs = lade(plan, db);
  const p = seite(exs); // frisch geladen, dann Entwurf wiederherstellen wie Z. 1306-1325
  const baseForm = initState(exs), baseNotes = initNotes(exs);
  const merged = {}; for (const k of Object.keys(baseForm)) merged[k] = entwurf.form[k] ?? baseForm[k];
  p.form = S.saetzeOhneGeloeschtes(merged, entwurf.basis, exs, baseForm);
  p.notes = S.notizenOhneGeloeschtes({ ...baseNotes, ...entwurf.notes }, entwurf.basis, exs, baseNotes);
  out("N2 Entwurf: Notiz im Formular", p.notes.a);
  const r = speichern(p, db);
  out("N2 Speichern: notizUnveraendert geschickt", r.eintraege[0].notizUnveraendert ?? false);
  out("N2 nach Speichern: Notiz in der DB", db.notizen.get("a") ?? null);
}

// ================================================================================
// S4a: Plan 3 Saetze, Athlet (oder Betreuer in Live) fuegt mit „+“ Satz 4 an, speichert
{
  const plan = [{ training_exercise_id: "a", sets: 3, is_unilateral: false }];
  const db = { saetze: new Map([["a", new Map([1, 2, 3].map((n) => [n, zeile(n, { weight: 60, reps: 8, rpe: 8 })]))]]), notizen: new Map() };
  const p = seite(lade(plan, db));
  p.form.a = [...p.form.a, { ...D.emptySet(), weight: "50", reps: "10", rpe: "7" }]; // „+“ und getippt
  const r = speichern(p, db);
  out("S4a nach Speichern: DB", kurz(db.saetze.get("a")));
  out("S4a Basis nach dem Speichern", S.bekannteSaetzeVon(p.basis.a));
  neuGeladen(p, lade(plan, db));
  out("S4a nach Neuladen: Zeilen im Formular", p.form.a.map((z) => [z.weight, z.reps]));
  out("S4a nach Neuladen: bekannteSaetze", S.bekannteSaetzeVon(p.basis.a));
  // Ganz neu geladen
  const q = seite(lade(plan, db));
  out("S4a ganz neu geladen: Zeilen im Formular", q.form.a.length);
  // Athlet tippt in die leere Zeile 4 einen weiteren Satz (45 x 12) und speichert
  p.form.a = p.form.a.map((z, i) => (i === 3 ? { ...z, weight: "45", reps: "12", rpe: "7" } : z));
  speichern(p, db);
  out("S4a getippt in leere Zeile 4: DB", kurz(db.saetze.get("a")));
  // Statt dessen: „−“ auf Zeile 4 und speichern -> bleibt Satz 4?
}
{
  const plan = [{ training_exercise_id: "a", sets: 3, is_unilateral: false }];
  const db = { saetze: new Map([["a", new Map([1, 2, 3].map((n) => [n, zeile(n, { weight: 60, reps: 8, rpe: 8 })]))]]), notizen: new Map() };
  const p = seite(lade(plan, db));
  p.form.a = [...p.form.a, { ...D.emptySet(), weight: "50", reps: "10", rpe: "7" }];
  speichern(p, db);
  neuGeladen(p, lade(plan, db));
  p.form.a = p.form.a.slice(0, 3); // „−“
  const r = speichern(p, db);
  out("S4a „−“ nach Neuladen und speichern: DB", kurz(db.saetze.get("a")));
  out("S4a „−“: Meldung", [r.geaendert, r.geloescht]);
}
// S4b: Betreuer hat Satz 4 gespeichert (Plan 3); Athletenseite laedt
{
  const plan = [{ training_exercise_id: "a", sets: 3, is_unilateral: false }];
  const db = { saetze: new Map([["a", new Map([1, 2, 3, 4].map((n) => [n, zeile(n, { weight: 60 + n, reps: 8, rpe: 8 })]))]]), notizen: new Map() };
  const p = seite(lade(plan, db));
  out("S4b geladen: Zeilen im Formular", p.form.a.length);
  out("S4b bekannteSaetze", S.bekannteSaetzeVon(p.basis.a));
  p.form.a = p.form.a.map((z, i) => (i === 0 ? { ...z, reps: "9" } : z));
  const r = speichern(p, db);
  out("S4b nach Speichern: DB", kurz(db.saetze.get("a")));
}

// ================================================================================
// RT: Rundlauf gespeichert -> Formular -> umgerechnet, fuer gekennzeichnete Saetze
function rundlauf(name, einseitig, roh) {
  const db = zeile(1, roh);
  const form = D.buildSetStates(1, { 1: db })[0];
  const z = O.alsZeile(A.satzAusZeile(einseitig, form, 1));
  out(`RT ${name}`, O.gleicheZeile(z, db) ? "gleich" : { gespeichert: db, umgerechnet: z });
}
rundlauf("beidseitig 82,5 x 5 @8,5", false, { weight: 82.5, reps: 5, rpe: 8.5 });
rundlauf("beidseitig nur Wdh.", false, { reps: 12 });
rundlauf("beidseitig Strecke/Pace/Dauer", false, { distance: 400, pace: "4:30", duration: "1:30" });
rundlauf("einseitig gleiches kg 20 x 8/6 @8", true, { weight: 20, reps: 6, reps_left: 8, reps_right: 6, rpe: 8 });
rundlauf("einseitig nur links 20 x 8", true, { weight: 20, reps: 8, reps_left: 8, rpe: 8 });
rundlauf("einseitig getrennt 22,5/20 x 8/8 @8,5", true, { weight: 20, reps: 8, reps_left: 8, reps_right: 8, weight_left: 22.5, weight_right: 20, rpe: 8.5 });
rundlauf("einseitig getrennt 0/0 x 10/10", true, { weight: null, reps: 10, reps_left: 10, reps_right: 10, weight_left: 0, weight_right: 0, rpe: 7 });
rundlauf("einseitig getrennt 30x5 vs 25x8 (rechts schwaecher per e1RM)", true, { weight: 25, reps: 8, reps_left: 5, reps_right: 8, weight_left: 30, weight_right: 25, rpe: 8 });
rundlauf("einseitig getrennt 60,125/60 x 5/5 (Spaltenrundung)", true, { weight: 60, reps: 5, reps_left: 5, reps_right: 5, weight_left: 60.13, weight_right: 60, rpe: 8 });
// Form passt nicht (Katalog umgestellt oder Plan-Uebung getauscht):
rundlauf("gespeichert einseitig, Uebung jetzt beidseitig", false, { weight: 20, reps: 6, reps_left: 8, reps_right: 6, rpe: 8 });
rundlauf("gespeichert beidseitig, Uebung jetzt einseitig", true, { weight: 60, reps: 8, rpe: 8 });
