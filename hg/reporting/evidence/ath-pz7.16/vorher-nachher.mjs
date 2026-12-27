// ============================================================
// VORHER / NACHHER – ath-pz7.16 (Punkt 6 der Planung)
//
// Feste Eingaben, alte und neue Fassung des echten Codes nebeneinander.
// "Alt" ist src/lib im Stand des letzten Commits (git show HEAD:…), "neu"
// der Arbeitsstand des Worktrees. Keine Datenbank, keine echten Daten.
//
// Ausführen (Server-Zeitzone wie vermutlich bei Vercel):
//   TZ=UTC node vorher-nachher.mjs <Worktree>
// ============================================================

import { execFileSync } from "node:child_process";
import { mkdtempSync, mkdirSync, writeFileSync, readFileSync, realpathSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, dirname, resolve } from "node:path";
import Module, { createRequire } from "node:module";

const wt = resolve(process.argv[2] ?? process.cwd());
const require = createRequire(join(wt, "package.json"));
const ts = require("typescript");

// --- alte Fassung von src/lib aus git ---
const alt = realpathSync(mkdtempSync(join(tmpdir(), "vn-alt-")));
const dateien = execFileSync("git", ["ls-tree", "-r", "--name-only", "HEAD", "src/lib"], { cwd: wt, encoding: "utf8" }).trim().split("\n");
for (const d of dateien) {
  const ziel = join(alt, d);
  mkdirSync(dirname(ziel), { recursive: true });
  writeFileSync(ziel, execFileSync("git", ["show", `HEAD:${d}`], { cwd: wt, maxBuffer: 1 << 26 }));
}
const commit = execFileSync("git", ["rev-parse", "--short", "HEAD"], { cwd: wt, encoding: "utf8" }).trim();

Module._extensions[".ts"] = (m, datei) =>
  m._compile(ts.transpileModule(readFileSync(datei, "utf8"), { fileName: datei, compilerOptions: { module: 1, target: 7, esModuleInterop: true } }).outputText, datei);
const origResolve = Module._resolveFilename;
Module._resolveFilename = function (r, parent, ...rest) {
  if (r.startsWith("@/")) {
    const basis = parent?.filename?.startsWith(alt) ? join(alt, "src") : join(wt, "src");
    for (const end of [".ts", "/index.ts"]) {
      try { return origResolve.call(this, join(basis, r.slice(2) + end), parent, ...rest); } catch { /* weiter */ }
    }
  }
  return origResolve.call(this, r, parent, ...rest);
};
const A = (p) => require(join(alt, "src", p));
const N = (p) => require(join(wt, "src", p));

const tabelle = (titel, kopf, zeilen) => {
  const breite = kopf.map((k, i) => Math.max(String(k).length, ...zeilen.map((z) => String(z[i]).length)));
  const linie = (z) => "| " + z.map((x, i) => String(x).padEnd(breite[i])).join(" | ") + " |";
  console.log(`\n### ${titel}\n`);
  console.log(linie(kopf));
  console.log("|" + breite.map((b) => "-".repeat(b + 2)).join("|") + "|");
  for (const z of zeilen) console.log(linie(z));
};
const leer = (v) => (v == null ? "—" : v);

console.log(`# Vorher/Nachher ath-pz7.16 (alt = ${commit}, neu = Arbeitsstand; TZ=${process.env.TZ ?? "System"})`);

// ------------------------------------------------------------
// 1. Welcher Tag ist heute?
// ------------------------------------------------------------
{
  const altAcwr = A("lib/acwr.ts"), neuFormat = N("lib/format.ts");
  const faelle = [
    ["Winter 23:30", "2026-12-27T22:30:00Z"], ["Winter 00:30", "2026-12-27T23:30:00Z"],
    ["Sommer 00:30", "2026-07-14T22:30:00Z"], ["Sommer 01:30", "2026-07-14T23:30:00Z"],
    ["29.03. 00:30 (Umstellung)", "2026-03-28T23:30:00Z"], ["25.10. 01:30 (Umstellung)", "2026-10-24T23:30:00Z"],
    ["Neujahr 00:30", "2026-12-31T23:30:00Z"], ["Mittag", "2026-07-14T10:00:00Z"],
  ];
  tabelle("Heute (Berliner Uhrzeit → Tag)", ["Berlin", "Zeitpunkt UTC", "alt dateKey(new Date())", "alt toISOString", "neu heuteBerlin", "Folge alt"],
    faelle.map(([n, t]) => {
      const d = new Date(t);
      const a1 = altAcwr.dateKey(d), a2 = d.toISOString().slice(0, 10), neu = neuFormat.heuteBerlin(d);
      return [n, t, a1, a2, neu, a1 !== neu || a2 !== neu ? "Vortag" : "gleich"];
    }));
}

// ------------------------------------------------------------
// 2. Physio-Termine: welche Slots sind noch buchbar?
// ------------------------------------------------------------
{
  const altS = A("lib/physio/slots.ts"), neuS = N("lib/physio/slots.ts");
  const rule = { id: "r1", physio_id: "P", weekday: 3, start_time: "14:00", end_time: "16:00", slot_minutes: 30, location: "Kabine", valid_from: "2026-01-01", valid_until: null, active: true };
  const extra = { id: "e", physio_id: "P", ex_date: "2026-07-28", kind: "extra", start_time: "23:00", end_time: "23:59", slot_minutes: 30, location: null, note: null };
  const lauf = (m, now, mitExtra) =>
    m.buildSlots({ from: mitExtra ? "2026-07-28" : "2026-07-29", days: mitExtra ? 2 : 1, rules: [rule], exceptions: mitExtra ? [extra] : [], booked: [], now: new Date(now) })
      .map((d) => `${d.date.slice(5)}: ${d.slots.map((s) => s.start).join(" ")}`).join(" · ") || "keine";
  tabelle("Physio: angebotene Slots (Mi 14:00–16:00, dazu Di 23:00 extra)", ["Jetzt Berlin", "alt", "neu"], [
    ["Mi 14:40", lauf(altS, "2026-07-29T12:40:00Z", false), lauf(neuS, "2026-07-29T12:40:00Z", false)],
    ["Mi 00:30 (Di 22:30 UTC)", lauf(altS, "2026-07-28T22:30:00Z", true), lauf(neuS, "2026-07-28T22:30:00Z", true)],
  ]);
}

// ------------------------------------------------------------
// 3. Volljährig für die VBG-Einwilligung?
// ------------------------------------------------------------
{
  const altV = A("lib/vbgConsent.ts"), neuV = N("lib/vbgConsent.ts");
  const z = [["Mi 29.07.2026 00:30", "2026-07-28T22:30:00Z"], ["Di 28.07.2026 23:30", "2026-07-28T21:30:00Z"]];
  tabelle("VBG: geboren 29.07.2008 – volljährig?", ["Berlin", "alt isAdult", "neu isAdult"],
    z.map(([n, t]) => [n, altV.isAdult("2008-07-29", new Date(t)) ? "ja" : "nein", neuV.isAdult("2008-07-29", new Date(t)) ? "ja" : "nein"]));
}

// ------------------------------------------------------------
// 4. Bestwert und Perzentil der Mitspieler (B-101)
// ------------------------------------------------------------
{
  const altC = A("lib/compare.ts"), neuC = N("lib/compare.ts");
  const L = { weight: null, height: null, sprint_5: null, sprint_10: null, sprint_15: null, sprint_20: null, sprint_25: null, sprint_30: null, cmj: null, sj: null, lrun: null, vift: null };
  let i = 0;
  const T = (test_date, w) => ({ id: `t${i++}`, test_date, ...L, ...w });
  const ctx = { birthdate: "2004-03-01", gender: "male" };
  const einzel = [
    ["Sprint 30 m: 4,30 s, dann 0", "sprint_30", "low", [T("2026-10-01", { sprint_30: 4.3 }), T("2026-11-01", { sprint_30: 0 })]],
    ["COD: L-Run 5,10/Sprint 4,40, dann L-Run 0", "cod", "low", [T("2026-10-01", { lrun: 5.1, sprint_30: 4.4 }), T("2026-11-01", { lrun: 0, sprint_30: 4.3 })]],
    ["COD echt negativ: L-Run 4,10/Sprint 4,30", "cod", "low", [T("2026-10-01", { lrun: 4.1, sprint_30: 4.3 })]],
    ["VO2max: VIFT 19,5, Gewicht 80, dann Gewicht 0", "vo2max", "high", [T("2026-10-01", { vift: 19.5, weight: 80 }), T("2026-11-01", { vift: 19.5, weight: 0 })]],
    ["Gewicht: 81,2 kg, neuester Test 0", "weight", "neutral", [T("2026-10-01", { weight: 81.2 }), T("2026-11-01", { weight: 0 })]],
    ["CMJ nur 0", "cmj", "high", [T("2026-11-01", { cmj: 0 })]],
  ];
  tabelle("Bestwert eines Athleten", ["Tests", "alt", "neu"],
    einzel.map(([n, k, d, t]) => [n, leer(altC.bestDiagValue(k, t, ctx, d)), leer(neuC.bestDiagValue(k, t, ctx, d))]));

  const kader = {
    A: [T("2026-10-01", { sprint_30: 4.3 }), T("2026-11-01", { sprint_30: 0 })],
    B: [T("2026-10-01", { sprint_30: 4.2 })],
    C: [T("2026-10-01", { sprint_30: 4.4 })],
    D: [T("2026-10-01", { sprint_30: 4.5 })],
  };
  const stand = (m) => {
    const best = Object.fromEntries(Object.entries(kader).map(([k, t]) => [k, m.bestDiagValue("sprint_30", t, ctx, "low")]));
    const alle = Object.values(best).filter((v) => v != null);
    return Object.fromEntries(Object.entries(best).map(([k, v]) => [k, [v, v == null ? null : m.percentile(alle, v, "low")]]));
  };
  const sa = stand(altC), sn = stand(neuC);
  tabelle("Kader von vier, Sprint 30 m (A hat einen 0-Eintrag)", ["Spieler", "Bestwert alt", "Perzentil alt", "Bestwert neu", "Perzentil neu"],
    Object.keys(kader).map((k) => [k, leer(sa[k][0]), leer(sa[k][1]), leer(sn[k][0]), leer(sn[k][1])]));
}

// ------------------------------------------------------------
// 5. Datum der Einheit beim Speichern (B-69)
//    alt: training/actions.ts (HEAD) prüfte nur für den Athleten
//    `startAb(logDate, dateKey(new Date()))`, sonst nichts.
// ------------------------------------------------------------
{
  const altStart = A("lib/training/startseite.ts"), neuE = N("lib/training/einheitDatum.ts");
  const WOCHE = { start_date: "2026-12-07", mode: null }, EINHEIT = { start_date: "2026-12-07", mode: "unit" };
  const tag = { week: 3, weekday: 1, logged_date: null }; // Mo 21.12.2026
  const wege = [
    ["Wochentag, Athlet, richtiger Tag", WOCHE, "2026-12-28", "2026-12-21", "athlet"],
    ["Wochentag, Athlet, falscher Tag", WOCHE, "2026-12-28", "2026-12-28", "athlet"],
    ["Wochentag, Betreuer, falscher Tag", WOCHE, "2026-12-28", "2020-01-01", "betreuer"],
    ["Wochentag, Athlet, vor dem Tag", WOCHE, "2026-12-20", "2026-12-21", "athlet"],
    ["Wochentag, Betreuer, vor dem Tag", WOCHE, "2026-12-20", "2026-12-21", "betreuer"],
    ["Einheit, Athlet, gestern", EINHEIT, "2026-12-28", "2026-12-27", "athlet"],
    ["Einheit, Athlet, morgen", EINHEIT, "2026-12-28", "2026-12-29", "athlet"],
    ["Einheit, Betreuer, in einem Jahr", EINHEIT, "2026-12-28", "2027-12-28", "betreuer"],
    ["ungültiges Datum 2026-02-30", WOCHE, "2026-12-28", "2026-02-30", "betreuer"],
  ];
  tabelle("Speichern mit diesem Datum (heute = Spalte 2)", ["Weg", "heute", "Datum", "alt", "neu"],
    wege.map(([n, plan, heute, d, wer]) => {
      const a = wer === "athlet" ? altStart.startAb(d, heute) : null;
      const neu = neuE.pruefeDatumDerEinheit({ plan, tag, heute, logDate: d, wer });
      return [n, heute, d, a == null ? "gespeichert" : "abgelehnt", neu == null ? "gespeichert" : `abgelehnt: ${neu.replace("Nicht gespeichert: ", "")}`];
    }));
}

// ------------------------------------------------------------
// 6. Sätze je Übung (B-76): Seite und Export
//    alt: Abfrage mit `training_exercises.exercise_id in (Liste)`, also nach
//    der Plan-Übung des Slots (die Bedingung, nicht der Code: sie stand in
//    der Abfrage). neu: lib/training/saetzeJeUebung.
// ------------------------------------------------------------
{
  const neuS = N("lib/training/saetzeJeUebung.ts");
  const w = (player_id, exercise_id) => ({ player_id, exercise_id });
  const slots = [
    { id: "s1", exercise_id: "Bankdrücken", exercise_selections: [] },
    { id: "s2", exercise_id: "Bankdrücken", exercise_selections: [w("A", "Chestpress")] },
    { id: "s3", exercise_id: "Bankdrücken", exercise_selections: [w("B", "Chestpress")] },
    { id: "s4", exercise_id: "Bankdrücken", exercise_selections: null },
  ];
  const wahlen = [{ training_exercise_id: "s2", exercise_id: "Chestpress" }];
  const satz = (slot, d, n, kg, p = "A") => ({ training_exercise_id: slot, player_id: p, log_date: d, set_nr: n, weight: kg, reps: 8, rpe: null });
  const logs = [satz("s1", "2026-11-02", 1, 60), satz("s1", "2026-11-02", 2, 62.5), satz("s2", "2026-11-04", 1, 40), satz("s2", "2026-11-04", 2, 42.5), satz("s3", "2026-11-06", 1, 61), satz("s4", "2026-11-09", 1, 42)];
  const liste = ["Bankdrücken", "Chestpress"];
  const alt = (ex) => logs.filter((l) => l.player_id === "A" && slots.find((s) => s.id === l.training_exercise_id)?.exercise_id === ex);
  const slotUebung = neuS.slotsJeGemachterUebung({ spielerId: "A", uebungen: liste, slots, wahlen });
  const neu = neuS.ordneSaetzeZu({ spielerId: "A", uebungen: liste, slotUebung, logs });
  const text = (rows, kg) => rows.map((r) => `${r.log_date ?? r.date}·${r.set_nr}:${kg(r)}`).join(" ") || "keine";
  tabelle("Athlet A: Plan Bankdrücken, im Slot s2 Chestpress gewählt (s4: Chestpress aus dem Verlauf, ohne Wahl)", ["Übung", "alt: Sätze", "neu: Sätze"],
    liste.map((ex) => [ex, text(alt(ex), (r) => r.weight), text(neu.filter((r) => r.exerciseId === ex), (r) => r.weight)]));
  console.log("\nGrenze: s4 (42 kg Chestpress aus dem Verlauf übernommen, vor ath-pz7.16 ohne gespeicherte Wahl) steht auch neu unter Bankdrücken; neue Einträge speichern die Wahl (coreSave).");
}
