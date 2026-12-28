// critical ath-pz7.20 Runde 1: zwei Reihenfolgen an der echten Warteschlange
// (src/components/training/beginnWarteschlange.ts, unveraendert geladen).
// P1: Melden unterwegs, dann Verwerfen, dann Seite verlassen.
// P2: Gemeldet, Server loescht (zweites Geraet speichert), weitergetippt.
import { readFileSync } from "node:fs";
import Module, { createRequire } from "node:module";

const root = "/Users/lukaslue/orca/workspaces/athlenergy/ath-pz720-crit";
const req = createRequire(root + "/package.json");
const ts = req("typescript");
const OPT = { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020, esModuleInterop: true };
Module._extensions[".ts"] = (m, f) =>
  m._compile(ts.transpileModule(readFileSync(f, "utf8"), { fileName: f, compilerOptions: OPT }).outputText, f);
const { neueBeginnWarteschlange } = req(root + "/src/components/training/beginnWarteschlange.ts");

function umgebung() {
  const timers = [];
  const sendungen = [];
  let t = 0;
  const u = {
    senden(a, o) {
      let erledige;
      const p = new Promise((r) => (erledige = r));
      sendungen.push({ a: { art: a.art, uebungen: [...a.uebungen] }, keepalive: o.keepalive, erledige });
      return p;
    },
    abgemeldet: () => false,
    heute: () => "2026-12-28",
    jetzt: () => t,
    timer(fn, ms) {
      const e = { at: t + ms, fn, aus: false };
      timers.push(e);
      return () => (e.aus = true);
    },
  };
  const vor = (ms) => {
    t += ms;
    for (const e of timers) if (!e.aus && e.at <= t) { e.aus = true; e.fn(); }
  };
  return { u, sendungen, vor };
}
const tick = () => new Promise((r) => setTimeout(r, 0));

// P1
{
  const { u, sendungen, vor } = umgebung();
  const q = neueBeginnWarteschlange(u);
  q.begonnen(["A"]);
  vor(500); // Sammelfrist
  console.log("P1 nach Frist, gesendet:", JSON.stringify(sendungen.map((s) => [s.a, s.keepalive])));
  q.zuruecknehmen(["A"], []); // Verwerfen, Meldung noch unterwegs
  q.verlassen(); // pagehide / visibilitychange hidden / Abbau
  console.log("P1 nach Verwerfen+Verlassen, stand:", JSON.stringify(q.stand()));
  console.log("P1 Anfragen insgesamt:", sendungen.length, "davon keepalive:", sendungen.filter((s) => s.keepalive).length);
  console.log("P1 -> Seite tot: die Meldung (upsert) erreicht den Server, das Zuruecknehmen geht nie hinaus.");
}

// P2
{
  const { u, sendungen, vor } = umgebung();
  const q = neueBeginnWarteschlange(u);
  q.begonnen(["A"]);
  vor(500);
  sendungen[0].erledige({ ok: true, gemeldet: ["A"], abgelehnt: [] });
  await tick();
  // Server: zweites Geraet speichert -> coreSave loescht den Beginn von A.
  // Hier: weiter getippt an A (und B).
  q.begonnen(["A"]);
  vor(500);
  vor(10_000);
  console.log("P2 Anfragen nach dem Weitertippen an A:", sendungen.length - 1, JSON.stringify(q.stand()));
  q.begonnen(["A", "B"]);
  vor(500);
  console.log("P2 nach Tippen an B, neue Anfrage:", JSON.stringify(sendungen.slice(1).map((s) => s.a)));
}
