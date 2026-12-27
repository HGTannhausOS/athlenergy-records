// Proben critical Runde 3 (ath-laz): Fix „Frontend 3“ (338ba68). Spielt die Ablaeufe von
// TrainingDayView mit den ECHTEN Funktionen am Stand 338ba68 nach (slotStand inkl.
// basisOhneUngesehenes, satzAusZeile, day.buildSetStates, offeneSeite.planeSpeichern).
// Liest die Quellen des Worktrees nur (Uebersetzung im Speicher), schreibt nichts dorthin.
// Aufruf: node probe-3.mjs <worktree>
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

// --- Nachbau der Komponente (TrainingDayView.tsx an 338ba68) --------------------
const initState = (exs) => Object.fromEntries(exs.map((ex) => [ex.training_exercise_id, D.buildSetStates(S.zeilenZahl(ex.sets, ex.existing), ex.existing)]));
const initNotes = (exs) => Object.fromEntries(exs.map((ex) => [ex.training_exercise_id, ex.note ?? ""]));
// Entwurf: geschrieben, wenn sich `form` (Objekt) aendert und dirty (Effekt Z. 1374-1391); traegt basis.current
function schreibeEntwurf(p) {
  if (p.form !== p.entwurfForm) {
    p.entwurfForm = p.form;
    p.entwurf = JSON.parse(JSON.stringify({ form: p.form, notes: p.notes, basis: p.basis }));
  }
}
function seite(exs) {
  const p = { exs, form: initState(exs), notes: initNotes(exs), basis: S.basisVon(exs, initState(exs)), vorige: exs, entwurf: null, entwurfForm: null };
  p.entwurfForm = p.form;
  return p;
}
function eintraege(p, form = p.form) {
  return p.exs.map((ex) => ({
    training_exercise_id: ex.training_exercise_id,
    exercise_id: "x",
    note: p.notes[ex.training_exercise_id] ?? "",
    ...(S.notizUnveraendert(p.basis?.[ex.training_exercise_id], p.notes[ex.training_exercise_id] ?? "") ? { notizUnveraendert: true } : {}),
    bekannteSaetze: S.bekannteSaetzeVon(p.basis?.[ex.training_exercise_id]),
    sets: (form[ex.training_exercise_id] ?? []).map((s, i) => ({
      ...A.satzAusZeile(ex.is_unilateral, s, i + 1),
      ...(S.satzUnveraendert(p.basis?.[ex.training_exercise_id], i + 1, s) ? { unveraendert: true } : {}),
    })),
  }));
}
function speichern(p, db, { form = p.form } = {}) {
  const e = eintraege(p, form);
  const plan = O.planeSpeichern(e, db);
  for (const v of plan.vorhaben) {
    db.saetze.set(v.training_exercise_id, new Map(v.endstand.map((z) => [z.set_nr, z])));
    if (v.notiz != null) { if (v.notiz === "") db.notizen.delete(v.training_exercise_id); else db.notizen.set(v.training_exercise_id, v.notiz); }
  }
  const einseitig = new Map(p.exs.map((ex) => [ex.training_exercise_id, ex.is_unilateral]));
  p.basis = S.basisNachSpeichern(p.basis, p.exs.map((x) => x.training_exercise_id), form, p.notes,
    (zeile, id) => O.satzTraegtEtwas(A.satzAusZeile(einseitig.get(id) ?? false, zeile, 0)));
  p.entwurf = null; p.entwurfForm = p.form; // clearDraft
  return { eintraege: e, meldung: O.geaendertSatz(plan.geaendert) + O.auchAngelegtSatz(plan.auchAngelegt) + O.geloeschtSatz(plan.geloescht) };
}
function lade(plan, db) {
  return plan.map((ex) => ({
    ...ex,
    existing: Object.fromEntries([...(db.saetze.get(ex.training_exercise_id) ?? new Map())].map(([nr, z]) => [nr, z])),
    note: db.notizen.get(ex.training_exercise_id) ?? "",
  }));
}
// Effekt bei neuen `exercises`, Z. 1525-1552, in zwei Haelften: der Effektkoerper (sofort) und der
// setForm-Updater (beim naechsten Zeichnen). `vorschlag`: Basis bleibt bis zum Updater die alte.
function effekt(p, exs, { vorschlag = false } = {}) {
  const weg = S.geloeschteSlots(p.vorige, exs);
  const altBasis = p.basis;
  p.vorige = exs; p.exs = exs;
  const neuerZustand = initState(exs);
  const frischeBasis = S.basisVon(exs, neuerZustand);
  if (!vorschlag) p.basis = frischeBasis;
  let meineBasis = vorschlag ? altBasis : frischeBasis;
  const neueNotizen = initNotes(exs);
  const updater = () => {
    const ohne = S.saetzeOhneGeloeschtes(p.form, altBasis, exs, neuerZustand, weg);
    const erg = S.ersetzeSlots(ohne, weg, neuerZustand);
    if (p.basis === meineBasis) { meineBasis = S.basisOhneUngesehenes(frischeBasis, erg, altBasis); p.basis = meineBasis; }
    p.form = erg;
    p.notes = S.ersetzeSlots(S.notizenOhneGeloeschtes(p.notes, altBasis, exs, neueNotizen, weg), weg, neueNotizen);
    schreibeEntwurf(p);
  };
  return updater;
}
const neuGeladen = (p, exs) => effekt(p, exs)();
// Seite ganz neu geladen: Entwurf wiederherstellen (Z. 1299-1329), danach der Neulade-Effekt beim ersten Zeichnen
function ausEntwurf(entwurf, exs) {
  const p = seite(exs);
  const baseForm = initState(exs), baseNotes = initNotes(exs);
  if (S.entwurfSaetzeGelten(entwurf.basis, exs)) {
    const merged = {}; for (const k of Object.keys(baseForm)) merged[k] = entwurf.form[k] ?? baseForm[k];
    p.form = S.saetzeOhneGeloeschtes(merged, entwurf.basis, exs, baseForm);
    if (p.basis) p.basis = S.basisOhneUngesehenes(p.basis, p.form, entwurf.basis);
    p.notes = S.notizenOhneGeloeschtes({ ...baseNotes, ...entwurf.notes }, entwurf.basis, exs, baseNotes);
  }
  neuGeladen(p, exs); // Effekt auf `exercises` laeuft beim Mount mit
  return p;
}
const zeile = (nr, o) => O.alsZeile({ set_nr: nr, ...o });
const kurz = (m) => [...(m ?? new Map()).values()].map((z) => [z.set_nr, z.weight, z.reps]);
const db3 = () => ({ saetze: new Map([["a", new Map([1, 2, 3].map((n) => [n, zeile(n, { weight: 60, reps: 8, rpe: 8 })]))]]), notizen: new Map() });
const PLAN3 = [{ training_exercise_id: "a", sets: 3, is_unilateral: false }];
const tippe4 = (p) => { p.form = { ...p.form, a: [...p.form.a, { ...D.emptySet(), weight: "50", reps: "10", rpe: "7" }] }; schreibeEntwurf(p); };
const setze = (p, i, werte) => { const a = [...p.form.a]; a[i] = { ...a[i], ...werte }; p.form = { ...p.form, a }; schreibeEntwurf(p); };
const betreuer4 = (db) => db.saetze.get("a").set(4, zeile(4, { weight: 90, reps: 3, rpe: 9 }));

// A1 (wiederholt): Neuladen zwischen Betreuer-Satz und Speichern
{
  const db = db3(); const p = seite(lade(PLAN3, db));
  tippe4(p); betreuer4(db); neuGeladen(p, lade(PLAN3, db));
  out("A1 Zeile 4 / bekannteSaetze", [[p.form.a[3].weight, p.form.a[3].reps], S.bekannteSaetzeVon(p.basis.a)]);
  const r = speichern(p, db);
  out("A1 DB / Meldung", [kurz(db.saetze.get("a")), r.meldung]);
}
// A2 (wiederholt): Entwurf (Handy gesperrt), Seite ganz neu
{
  const db = db3(); const alt = seite(lade(PLAN3, db));
  tippe4(alt); betreuer4(db);
  const p = ausEntwurf(alt.entwurf, lade(PLAN3, db));
  out("A2 Zeile 4 / bekannteSaetze", [[p.form.a[3].weight, p.form.a[3].reps], S.bekannteSaetzeVon(p.basis.a)]);
  const r = speichern(p, db);
  out("A2 DB / Meldung", [kurz(db.saetze.get("a")), r.meldung]);
}
// A2b: Entwurf nach einem Neuladen geschrieben (Basis gekuerzt), dann Handy gesperrt
{
  const db = db3(); const p0 = seite(lade(PLAN3, db));
  tippe4(p0); betreuer4(db); neuGeladen(p0, lade(PLAN3, db));
  setze(p0, 0, { reps: "9" }); // weiter getippt -> Entwurf mit gekuerzter Basis
  const p = ausEntwurf(p0.entwurf, lade(PLAN3, db));
  const r = speichern(p, db);
  out("A2b bekannteSaetze / DB / Meldung", [r.eintraege[0].bekannteSaetze, kurz(db.saetze.get("a")), r.meldung]);
}
// L1: nach A1 die Zeile 4 mit „−“ entfernt, gespeichert, neu geladen
{
  const db = db3(); const p = seite(lade(PLAN3, db));
  tippe4(p); betreuer4(db); neuGeladen(p, lade(PLAN3, db));
  p.form = { a: p.form.a.slice(0, 3) };
  const r = speichern(p, db);
  out("L1 „−“ auf ungesehenem 4: DB / Meldung", [kurz(db.saetze.get("a")), r.meldung]);
  neuGeladen(p, lade(PLAN3, db));
  out("L1 danach Neuladen: Zeile 4 / bekannt", [p.form.a[3] ? [p.form.a[3].weight, p.form.a[3].reps] : null, S.bekannteSaetzeVon(p.basis.a)]);
}
// G1: GESEHEN: Zeile 4 leer, Betreuer legt 4 an, Neuladen zeigt ihn; Athletin leert die Zeile -> geloescht
{
  const db = db3(); const p = seite(lade(PLAN3, db));
  p.form = { a: [...p.form.a, D.emptySet()] }; // „+“ ohne Tippen
  betreuer4(db); neuGeladen(p, lade(PLAN3, db));
  out("G1 Zeile 4 nach Neuladen / bekannt", [[p.form.a[3].weight, p.form.a[3].reps], S.bekannteSaetzeVon(p.basis.a)]);
  setze(p, 3, D.emptySet());
  const r = speichern(p, db);
  out("G1 geleert: DB / Meldung", [kurz(db.saetze.get("a")), r.meldung]);
}
// G2: GESEHEN wie G1, dann „−“ -> geloescht
{
  const db = db3(); const p = seite(lade(PLAN3, db));
  p.form = { a: [...p.form.a, D.emptySet()] };
  betreuer4(db); neuGeladen(p, lade(PLAN3, db));
  p.form = { a: p.form.a.slice(0, 3) };
  const r = speichern(p, db);
  out("G2 „−“ auf gesehenem 4: DB / Meldung", [kurz(db.saetze.get("a")), r.meldung]);
}
// G3: GESEHEN ueber Entwurf: Zeile 4 vom Betreuer im Formular, Entwurf, Seite neu, „−“
{
  const db = db3(); const p0 = seite(lade(PLAN3, db));
  setze(p0, 0, { reps: "9" });
  betreuer4(db); neuGeladen(p0, lade(PLAN3, db)); // Zeile 4 erscheint, Entwurf neu geschrieben
  const p = ausEntwurf(p0.entwurf, lade(PLAN3, db));
  out("G3 Entwurf: bekannt", S.bekannteSaetzeVon(p.basis.a));
  p.form = { a: p.form.a.slice(0, 3) };
  const r = speichern(p, db);
  out("G3 „−“ nach Entwurf: DB / Meldung", [kurz(db.saetze.get("a")), r.meldung]);
}
// G4: gesehen und von der Athletin geaendert (Widerspruch): bleibt bekannt, ihre Fassung gilt
{
  const db = db3(); const p = seite(lade(PLAN3, db));
  p.form = { a: [...p.form.a, D.emptySet()] };
  betreuer4(db); neuGeladen(p, lade(PLAN3, db));
  setze(p, 3, { reps: "4" });
  neuGeladen(p, lade(PLAN3, db)); // weiteres Neuladen (z. B. Warm-up)
  const r = speichern(p, db);
  out("G4 gesehen, geaendert, Neuladen: bekannt / DB / Meldung", [r.eintraege[0].bekannteSaetze, kurz(db.saetze.get("a")), r.meldung]);
}

// ================================================================================
// F: FENSTER zwischen Effektkoerper und Updater. Speichern liest die Basis aus dem Effekt
// und das Formular des letzten Zeichnens.
{
  const db = db3(); const p = seite(lade(PLAN3, db));
  tippe4(p); betreuer4(db);
  const formVorher = p.form;
  const updater = effekt(p, lade(PLAN3, db));
  const r = speichern(p, db, { form: formVorher });
  out("F1 Fenster, Satz 4: bekannteSaetze / DB / Meldung", [r.eintraege[0].bekannteSaetze, kurz(db.saetze.get("a")), r.meldung]);
  updater();
  out("F1 Updater danach: bekannt (Speichern-Basis bleibt)", S.bekannteSaetzeVon(p.basis.a));
}
{
  // Betreuer loescht Satz 2 in Live; Fenster; Speichern mit altem Formular (Satz 2 unangefasst)
  const db = db3(); const p = seite(lade(PLAN3, db));
  setze(p, 0, { reps: "9" });
  db.saetze.get("a").delete(2);
  const formVorher = p.form;
  effekt(p, lade(PLAN3, db));
  const r = speichern(p, db, { form: formVorher });
  out("F2 Fenster, Satz 2 geloescht: DB / Meldung", [kurz(db.saetze.get("a")), r.meldung]);
}
{
  // Vergleich: Basis bleibt bis zum Updater die alte (Vorschlag)
  const db = db3(); const p = seite(lade(PLAN3, db));
  tippe4(p); betreuer4(db);
  const formVorher = p.form;
  const updater = effekt(p, lade(PLAN3, db), { vorschlag: true });
  const r = speichern(p, db, { form: formVorher });
  out("F1v Vorschlag, Satz 4: bekannteSaetze / DB / Meldung", [r.eintraege[0].bekannteSaetze, kurz(db.saetze.get("a")), r.meldung]);
  updater();
  out("F1v Updater danach: bekannt", S.bekannteSaetzeVon(p.basis.a));
}
{
  const db = db3(); const p = seite(lade(PLAN3, db));
  setze(p, 0, { reps: "9" });
  db.saetze.get("a").delete(2);
  const formVorher = p.form;
  effekt(p, lade(PLAN3, db), { vorschlag: true });
  const r = speichern(p, db, { form: formVorher });
  out("F2v Vorschlag, Satz 2 geloescht: DB / Meldung", [kurz(db.saetze.get("a")), r.meldung]);
}
{
  // Vorschlag, normaler Weg ohne Fenster: A1 und zweites Neuladen
  const db = db3(); const p = seite(lade(PLAN3, db));
  tippe4(p); betreuer4(db); effekt(p, lade(PLAN3, db), { vorschlag: true })();
  effekt(p, lade(PLAN3, db), { vorschlag: true })();
  const r = speichern(p, db);
  out("A1v Vorschlag, zweimal neu geladen: bekannteSaetze / DB / Meldung", [r.eintraege[0].bekannteSaetze, kurz(db.saetze.get("a")), r.meldung]);
}
// Updater zweimal (StrictMode): Ergebnis gleich
{
  const db = db3(); const p = seite(lade(PLAN3, db));
  tippe4(p); betreuer4(db);
  const formVorher = p.form;
  const u = effekt(p, lade(PLAN3, db));
  u(); const b1 = S.bekannteSaetzeVon(p.basis.a);
  p.form = formVorher; u(); // zweiter Aufruf mit demselben prev
  out("U2 Updater zweimal: bekannt nach 1. / 2.", [b1, S.bekannteSaetzeVon(p.basis.a)]);
}
// Speichern antwortet zwischen Effekt und Updater (Speichern vor dem Neuladen begonnen)
{
  const db = db3(); const p = seite(lade(PLAN3, db));
  tippe4(p);
  const e = eintraege(p); const plan = O.planeSpeichern(e, db); // Anfrage unterwegs, schreibt 4
  for (const v of plan.vorhaben) db.saetze.set(v.training_exercise_id, new Map(v.endstand.map((z) => [z.set_nr, z])));
  const u = effekt(p, lade(PLAN3, db)); // Neuladen aus anderem Grund (Warm-up), sieht 4 schon
  p.basis = S.basisNachSpeichern(p.basis, ["a"], p.form, p.notes, (z) => O.satzTraegtEtwas(A.satzAusZeile(false, z, 0))); // Antwort
  u();
  out("S1 Antwort vor Updater: bekannt / Satz 4 unveraendert", [S.bekannteSaetzeVon(p.basis.a), S.satzUnveraendert(p.basis.a, 4, p.form.a[3])]);
}
// D: veralteter Entwurf-Basis (Formular unveraendert beim Neuladen -> kein neuer Entwurf)
{
  const db = db3(); const p0 = seite(lade(PLAN3, db));
  tippe4(p0); speichern(p0, db); neuGeladen(p0, lade(PLAN3, db));
  setze(p0, 3, { reps: "12" }); // eigener Satz 4 geaendert -> Entwurf mit Basis, die 4 kennt
  db.saetze.get("a").delete(4); neuGeladen(p0, lade(PLAN3, db)); // Betreuer loescht 4
  betreuer4(db); neuGeladen(p0, lade(PLAN3, db)); // Betreuer legt 4 neu an
  out("D offene Seite: bekannt", S.bekannteSaetzeVon(p0.basis.a));
  const p = ausEntwurf(p0.entwurf, lade(PLAN3, db));
  const r = speichern(p, db);
  out("D Entwurf: bekannteSaetze / DB / Meldung", [r.eintraege[0].bekannteSaetze, kurz(db.saetze.get("a")), r.meldung]);
}
