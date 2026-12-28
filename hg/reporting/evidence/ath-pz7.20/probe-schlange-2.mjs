// critical ath-pz7.20 Runde 2: Reihenfolgen an der echten Warteschlange
// (src/components/training/beginnWarteschlange.ts, unveraendert geladen; Mutanten nur im Speicher).
// Aufruf: node probe-schlange-2.mjs <worktree> [mutante]
import { readFileSync } from "node:fs";
import Module, { createRequire } from "node:module";

const root = process.argv[2];
const mutName = process.argv[3] && !process.argv[3].startsWith("--") ? process.argv[3] : null;
const req = createRequire(root + "/package.json");
const ts = req("typescript");
const OPT = { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020, esModuleInterop: true };
const DATEI = root + "/src/components/training/beginnWarteschlange.ts";

// Eigene Mutanten (nur im Speicher, die Datei bleibt unberuehrt).
const MUT = {
  // Verlassen nimmt die gescheiterten (nachholen) nicht mit, solange etwas unterwegs ist.
  X3: [["const ids = new Set<string>(nachholen);", "const ids = new Set<string>();"], ["    nachholen.clear();\n    zusammenraeumen();", "    zusammenraeumen();"]],
  // Merkliste ab der Antwort statt ab dem Absenden.
  X9: [["gemeldet.set(id, { tag: e.heute, um: e.um })", "gemeldet.set(id, { tag: e.heute, um: u.jetzt() })"]],
  // Ein eiliges Zurücknehmen zaehlt nicht als offen (eilig++ weg).
  X1: [["    eilig++;\n", "\n"]],
  // Gescheitertes Zuruecknehmen geht HINTER Wartendes statt voran.
  X6: [['vorne("zuruecknehmen", nachholen);', 'anhaengen("zuruecknehmen", nachholen);']],
  // Probe-Selbsttest I2: Nachzuholendes wird verworfen statt geschickt.
  X10: [['vorne("zuruecknehmen", nachholen);', "void 0;"]],
  // Probe-Selbsttest I3: nach der Antwort eines eiligen Zuruecknehmens geht die Schlange nicht weiter.
  X11: [["      if (!a.ok) for (const id of ids) nachholen.add(id);\n      weiter();", "      if (!a.ok) for (const id of ids) nachholen.add(id);"]],
};

let quelle = readFileSync(DATEI, "utf8");
if (mutName) {
  for (const [alt, neu] of MUT[mutName]) {
    if (!quelle.includes(alt)) throw new Error("Mutante passt nicht: " + alt);
    quelle = quelle.replace(alt, neu);
  }
}
const m = new Module(DATEI);
m.filename = DATEI;
m._compile(ts.transpileModule(quelle, { fileName: DATEI, compilerOptions: OPT }).outputText, DATEI);
const Q = m.exports;

const tick = () => new Promise((r) => setImmediate(r));
const ticks = async (n = 4) => { for (let i = 0; i < n; i++) await tick(); };

function welt() {
  let t = 1_000_000, nr = 0, seq = 0;
  const timer = [], sendungen = [];
  const w = { abgemeldet: false, sendungen };
  const u = {
    senden(a, o) {
      return new Promise((res) => {
        sendungen.push({ seq: seq++, art: a.art, ids: [...a.uebungen], keepalive: o.keepalive, signal: o.signal, res, offen: true, ergebnis: null });
      });
    },
    abgemeldet: () => w.abgemeldet,
    heute: () => "2026-12-28",
    jetzt: () => t,
    timer(fn, ms) { const e = { at: t + ms, fn, aktiv: true, id: nr++ }; timer.push(e); return () => { e.aktiv = false; }; },
  };
  w.q = Q.neueBeginnWarteschlange(u);
  w.seq = () => seq++;
  w.vor = async (ms) => {
    const ziel = t + ms;
    for (;;) {
      await ticks();
      const n = timer.filter((e) => e.aktiv && e.at <= ziel).sort((a, b) => a.at - b.at || a.id - b.id)[0];
      if (!n) break;
      n.aktiv = false; t = Math.max(t, n.at); n.fn();
    }
    t = ziel; await ticks();
  };
  w.antworte = async (i, ok) => {
    const s = sendungen[i];
    if (!s.offen) return;
    s.offen = false; s.ergebnis = ok ? "ok" : "fehl";
    s.res(ok ? { ok: true, gemeldet: s.art === "melden" ? s.ids : [], abgelehnt: [] } : { ok: false });
    await ticks();
  };
  w.offen = () => sendungen.filter((s) => s.offen && !s.signal.aborted);
  w.liste = () => sendungen.map((s) => `${s.art === "melden" ? "M" : "Z"}:${s.ids.length > 6 ? s.ids.length + " ids" : s.ids.join(",")}${s.keepalive ? "(k)" : ""}`);
  return w;
}

const log = (...a) => console.log(...a);
const st = (w) => JSON.stringify(w.q.stand());

// ---------------------------------------------------------------- feste Reihenfolgen
if (!process.argv.includes("--nur-fuzz")) {
  { // P1 (Runde 1): Melden unterwegs, Verwerfen, Verlassen.
    const w = welt();
    w.q.begonnen(["A"]); await w.vor(500);
    w.q.zuruecknehmen(["A"], []); w.q.verlassen();
    log("P1", w.liste(), st(w));
  }
  { // P2 (Runde 1): gemeldet, zweites Geraet loescht, weitergetippt.
    const w = welt();
    w.q.begonnen(["A"]); await w.vor(500); await w.antworte(0, true);
    await w.vor(60_000); w.q.begonnen(["A"]); await w.vor(500);
    log("P2 nach 1 min Tippen an A:", w.liste());
    await w.vor(Q.MERKEN_MS); w.q.begonnen(["A"]); await w.vor(500);
    log("P2 nach MERKEN_MS Tippen an A:", w.liste());
  }
  { // P3: Verwerfen, NICHTS unterwegs, dann sofort Verlassen (Seite schliessen).
    const w = welt();
    w.q.begonnen(["A"]); await w.vor(500); await w.antworte(0, true);
    w.q.zuruecknehmen(["A", "B"], []); // Verwerfen: geht sofort hinaus
    w.q.verlassen(); w.q.verlassen(); // visibilitychange + pagehide
    log("P3 Verwerfen, dann Verlassen:", w.liste(), st(w));
  }
  { // P4: Verlassen, Seite lebt, eiliges Zuruecknehmen ohne Antwort, neu getippt.
    const w = welt();
    w.q.begonnen(["A"]); await w.vor(500);
    w.q.zuruecknehmen(["A"], []); w.q.verlassen();
    await w.antworte(0, true); // alte Meldung antwortet
    w.q.begonnen(["A"]); await w.vor(2000);
    log("P4a neue Meldung wartet:", w.liste());
    await w.vor(Q.ANTWORT_FRIST_MS); // eiliges Z:A abgebrochen
    log("P4b nach Abbruch des eiligen:", w.liste(), "abgebrochen:", w.sendungen[1].signal.aborted, st(w));
    w.q.begonnen(["A"]); await w.vor(500);
    log("P4c Tippen:", w.liste());
    await w.antworte(2, true); await w.vor(500);
    log("P4d danach:", w.liste(), st(w));
  }
  { // P5: zweites Verlassen, waehrend die Meldung noch unterwegs ist und das eilige Zuruecknehmen scheiterte.
    const w = welt();
    w.q.begonnen(["A"]); await w.vor(500); // M:A unterwegs
    w.q.zuruecknehmen(["A", "B"], []); w.q.verlassen(); // eilig Z:A,B
    await w.antworte(1, false); // eiliges scheitert (Funkloch), M:A noch unterwegs
    log("P5a nach dem Scheitern:", w.liste(), st(w));
    w.q.verlassen(); // zweites Verlassen (Hintergrund, dann beendet)
    log("P5b zweites Verlassen:", w.liste(), st(w));
  }
  { // P6: mehr als 100 Uebungen, gescheitertes Zuruecknehmen, spaeter Verlassen ohne etwas unterwegs.
    const w = welt();
    const ids = Array.from({ length: 150 }, (_, i) => `U${i}`);
    w.q.begonnen(["U0"]); await w.vor(500);
    w.q.zuruecknehmen(ids, []); w.q.verlassen(); // eilig 100 + 50
    await w.antworte(0, true); await w.antworte(1, false); await w.antworte(2, false);
    log("P6a beide eiligen gescheitert:", w.liste(), "nachholen wartet:", st(w));
    w.q.verlassen(); // nichts unterwegs: senden(true)
    log("P6b Verlassen ohne etwas unterwegs:", w.liste(), st(w));
  }
  { // P7: Melden von mehr als 100, Verwerfen dazwischen.
    const w = welt();
    const ids = Array.from({ length: 150 }, (_, i) => `U${i}`);
    w.q.begonnen(ids); await w.vor(500);
    w.q.zuruecknehmen(ids, []);
    log("P7a 150 gemeldet, Verwerfen:", w.liste(), st(w));
    w.q.verlassen();
    log("P7b Verlassen:", w.liste(), st(w));
    await w.antworte(0, true);
    log("P7c alte Meldung antwortet:", w.liste(), st(w));
  }
  { // P8: X9 – Merkliste ab Absenden: Antwort kommt 4 min spaet.
    const w = welt();
    w.q.begonnen(["A"]); await w.vor(500);
    await w.vor(4 * 60_000); await w.antworte(0, true); // Antwort nach 4 min (vor Ablauf? Frist 10 s!)
    log("P8 (Antwortfrist 10 s schneidet ab):", w.liste(), st(w));
  }
}

// ---------------------------------------------------------------- Zufallsfolgen
// Invarianten:
//  I1 keine NEUE Meldung ueberholt ein Zuruecknehmen: Wird X gemeldet, ist jedes vorher
//     GESCHICKTE Zuruecknehmen mit X beantwortet oder abgebrochen.
//  I1b nach zuruecknehmen(S) an Stelle k geht keine Meldung von X in S hinaus, bevor ein
//     Zuruecknehmen mit X geschickt wurde, das nach k entstand.
//  I2 kein Zuruecknehmen geht verloren, solange die Seite lebt: nach dem Ablaufen (alle
//     Antworten ok, ein Tastendruck) ist jedes X aus jedem zuruecknehmen(S) in einem
//     spaeter geschickten, erfolgreich beantworteten Zuruecknehmen.
//  I3 die Schlange steht danach nicht still: nichts wartend, nichts unterwegs, eilig 0.
function prng(seed) { return () => { seed |= 0; seed = (seed + 0x6d2b79f5) | 0; let t = Math.imul(seed ^ (seed >>> 15), 1 | seed); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }; }
const IDS = ["A", "B", "C", "D"];
let verletzt = { I1: 0, I1b: 0, I1c: 0, I2: 0, I3a: 0, I3: 0 }, beispiel = {};
const LAEUFE = Number(process.env.LAEUFE ?? 3000);
for (let lauf = 0; lauf < LAEUFE; lauf++) {
  const r = prng(lauf + 1);
  const w = welt();
  const zurueck = []; // { k: sendIndex bei Aufruf, ids }
  const ops = [];
  const pruefeI1 = () => {
    for (const s of w.sendungen) if (s.art === "melden" && !s.geprueft) {
      s.geprueft = true;
      for (const z of w.sendungen) if (z.art === "zuruecknehmen" && z.seq < s.seq && z.ids.some((x) => s.ids.includes(x)) && z.offenBeiSeq?.(s.seq)) { verletzt.I1++; beispiel.I1 ??= [...ops]; }
      for (const zr of zurueck) {
        if (zr.n > s.idx) continue;
        for (const x of s.ids) if (zr.ids.includes(x)) {
          const ok = w.sendungen.some((z) => z.idx >= zr.n && z.idx < s.idx && z.art === "zuruecknehmen" && z.ids.includes(x));
          if (!ok) { verletzt.I1b++; beispiel.I1b ??= [...ops]; }
        }
      }
    }
  };
  // Offen-Zeitpunkte: bei jedem Schicken merken, welche Zuruecknehmen noch offen sind.
  const origPush = w.sendungen.push.bind(w.sendungen);
  w.sendungen.push = (s) => {
    s.idx = w.sendungen.length;
    s.offenAndere = w.sendungen.filter((z) => z.art === "zuruecknehmen" && z.offen && !z.signal.aborted).map((z) => z.seq);
    return origPush(s);
  };
  for (const s of [null]) void s;
  const n = 6 + Math.floor(r() * 14);
  for (let i = 0; i < n; i++) {
    const x = r();
    if (x < 0.3) { const ids = IDS.filter(() => r() < 0.5); ops.push(`begonnen(${ids})`); w.q.begonnen(ids); }
    else if (x < 0.45) { const d = IDS.filter(() => r() < 0.3); ops.push(`zuruecknehmen(alle,[${d}])`); zurueck.push({ n: w.sendungen.length, ids: [...IDS] }); w.q.zuruecknehmen(IDS, d); }
    else if (x < 0.55) { ops.push("verlassen"); w.q.verlassen(); }
    else if (x < 0.8) { const o = w.offen(); if (o.length) { const s = o[Math.floor(r() * o.length)]; const ok = r() < 0.7; ops.push(`antwort ${s.art[0]}#${s.idx} ${ok ? "ok" : "fehl"}`); await w.antworte(s.idx, ok); } }
    else { const ms = [100, 500, 2000, Q.ANTWORT_FRIST_MS, Q.MERKEN_MS][Math.floor(r() * 5)]; ops.push(`vor ${ms}`); await w.vor(ms); }
    // I1 je neue Meldung: kein geschicktes, offenes Zuruecknehmen mit gleicher Uebung
    for (const s of w.sendungen) if (s.art === "melden" && !s.i1) {
      s.i1 = true;
      for (const zseq of s.offenAndere) { const z = w.sendungen.find((q) => q.seq === zseq); if (z.ids.some((y) => s.ids.includes(y))) { verletzt.I1++; beispiel.I1 ??= [...ops]; } }
    }
    pruefeI1();
  }
  // Ablaufen lassen, Seite lebt: alle ok, ein Tastendruck, wieder ablaufen.
  const ablaufen = async () => { for (let j = 0; j < 50; j++) { const o = w.offen(); if (!o.length) { await w.vor(Q.ANTWORT_FRIST_MS); if (!w.offen().length) break; continue; } for (const s of o) await w.antworte(s.idx, true); await w.vor(600); } };
  await ablaufen();
  { // I3a schon VOR dem naechsten Tastendruck: nichts wartet, was ohne Tippen nie hinausginge.
    const sd = w.q.stand();
    if (sd.unterwegs || sd.wartend.length || sd.eilig) { verletzt.I3a = (verletzt.I3a ?? 0) + 1; beispiel.I3a ??= [...ops, JSON.stringify(sd)]; }
  }
  w.q.begonnen(["FRISCH"]); await w.vor(600); await ablaufen();
  for (const s of w.sendungen) if (s.art === "melden" && !s.i1) { s.i1 = true; for (const zseq of s.offenAndere) { const z = w.sendungen.find((q) => q.seq === zseq); if (z.ids.some((y) => s.ids.includes(y))) { verletzt.I1++; beispiel.I1 ??= [...ops]; } } }
  pruefeI1();
  // I1c ein NACHGEHOLTES Zuruecknehmen (ohne neuen Aufruf dazwischen) geht nie nach einer
  //     Meldung derselben Uebung hinaus, die nach dem Aufruf entstand: sonst loeschte es deren Beginn.
  for (const s of w.sendungen) if (s.art === "melden") for (const x of s.ids) {
    const vorher = zurueck.some((zr) => zr.n <= s.idx && zr.ids.includes(x));
    if (!vorher) continue;
    for (const z of w.sendungen) if (z.art === "zuruecknehmen" && z.idx > s.idx && z.ids.includes(x)) {
      const neuerAufruf = zurueck.some((zr) => zr.n > s.idx && zr.n <= z.idx && zr.ids.includes(x));
      if (!neuerAufruf) { verletzt.I1c = (verletzt.I1c ?? 0) + 1; beispiel.I1c ??= [...ops, `-> M#${s.idx} vor Z#${z.idx} (${x})`]; }
    }
  }
  for (const zr of zurueck) for (const x of zr.ids) {
    const ok = w.sendungen.some((z) => z.idx >= zr.n && z.art === "zuruecknehmen" && z.ids.includes(x) && z.ergebnis === "ok");
    if (!ok) { verletzt.I2++; beispiel.I2 ??= [...ops, "-> " + x]; }
  }
  const sd = w.q.stand();
  if (sd.unterwegs || sd.wartend.length || sd.eilig) { verletzt.I3++; beispiel.I3 ??= [...ops, JSON.stringify(sd)]; }
}
log(`FUZZ ${mutName ?? "echt"}: ${LAEUFE} Laeufe, Verletzungen ${JSON.stringify(verletzt)}`);
for (const [k, v] of Object.entries(beispiel)) log(`  Beispiel ${k}: ${v.join(" ; ")}`);
