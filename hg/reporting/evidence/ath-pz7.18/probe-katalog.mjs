// ============================================================
// WELCHE TAGE TRAGEN SCHON ERFASSTE WERTE? – UND ZWAR ALLE.
//
// ANLASS (ath-pz7.15, Pass 2). `deleteBlock` und `clearCells` lasen Tage,
// Übungen und Einträge ohne Seitengrenze. PostgREST liefert höchstens 1 000
// Zeilen und sagt nicht, dass es abgeschnitten hat. Lag ein Eintrag hinter der
// 1 000. Übung, galt sein Tag als „nichts erfasst": Die Übungen wurden
// gelöscht und die Einträge per Cascade mit (0001_init.sql). Erbrachte
// Leistung, nicht wiederherstellbar.
//
// Die Antwort steht jetzt einmal, in lib/blocks/belegung. Dieser Test prüft
// sie mit einer Attrappe, die die Grenze so hart durchsetzt wie PostgREST:
// ohne `range()` die ersten 1 000 Zeilen in Ablageordnung, kommentarlos.
//
// GEGENPROBE IM TEST SELBST (Satz 4): Die alte Leseform aus HEAD (vor Pass 2,
// `deleteBlock` und `clearCells`) läuft gegen dieselbe Attrappe und MUSS den
// gesperrten Plan bzw. Tag übersehen. Tut sie das nicht, hat die Attrappe
// keine Zähne, und der Test schlägt an.
//
// Seit critical Runde 1 (backend 3) außerdem:
//   6b  getOrCreatePlanDayByDate trägt einen angelegten Tag ins Protokoll (F9).
//   7   Runden: Die Stücke laufen begrenzt gleichzeitig; ein Lesefehler
//       stoppt, und danach beginnt kein Stück mehr (F7).
//   8   Die sechs Stellen in admin/blocks/actions.ts rufen dieses Modul und
//       lesen training_logs nicht selbst (F2) – auf dem Syntaxbaum, mit
//       Gegenproben, die aus dem echten Text abgeleitet sind.
// Seit critical Runde 2 (backend 4):
//   9   Dieselben sechs Stellen laufen als echte Aktionen gegen die
//       Attrappe: Ein Tag mit erfassten Werten bleibt stehen (N1).
// Seit ath-pz7.18 (Einträge schützen):
//   1b  Drei Quellen: Satz, Einheit mit Dauer > 0 oder Anstrengung, Notiz mit
//       Text – je eine Gegenprobe (ohne die Quelle sperrt nichts), dazu
//       (0 Minuten, keine Anstrengung) und eine leere Notiz.
//   3b  Dieselben drei Quellen über die Attrappe, auch die Einheit an einem
//       Tag ohne Übungen; die Übungsregel (nur Satz und Notiz).
//   6   dayHasLogs fragt diese Antwort (umgedreht: vorher zählte es nur Sätze).
//   7   Runden mit Einheiten und Notizen: weiter 25.
//   9   Die Meldungen nennen Namen; Sperre je Athlet und Datum.
//   10  Jede Löschung auf training_plans, training_days, training_exercises
//       und exercises in src/ fragt vorher die Regel – auf dem Syntaxbaum,
//       mit Ausnahmen nur aus einer Liste mit Grund.
//   11  KASKADE gegen die Migrationen.
//   12  Die Aktionen in admin/plans laufen gegen die Attrappe.
//   13  Meldungen: höchstens drei Namen, Einzahl und Mehrzahl.
//
// Ausführen:  node scripts/test-belegung.mjs
// ============================================================

import { execSync } from "node:child_process";
import { mkdtempSync, existsSync, writeFileSync, readFileSync } from "node:fs";
import ts from "typescript";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { createRequire } from "node:module";

const root = resolve(import.meta.dirname, "..");
const out = mkdtempSync(join(tmpdir(), "belegung-"));
writeFileSync(
  join(out, "tsconfig.json"),
  JSON.stringify({
    compilerOptions: {
      outDir: out, module: "commonjs", target: "es2020",
      // `dom` wegen `console` in lib/actionGuard.
      lib: ["es2020", "dom"], skipLibCheck: true,
      baseUrl: root, paths: { "@/*": ["src/*"] },
    },
    files: [
      join(root, "src/lib/blocks/belegung.ts"),
      join(root, "src/lib/actionGuard.ts"),
      join(root, "src/lib/plans/applyTemplate.ts"),
    ],
  })
);
execSync(`npx tsc -p "${join(out, "tsconfig.json")}"`, { stdio: "pipe" });

const require = createRequire(import.meta.url);
const Module = require("node:module");
const origResolve = Module._resolveFilename;
// `tsc` legt die Ausgabe relativ zum gemeinsamen Wurzelpfad ab (hier
// `src/lib` → `blocks/…`, `supabase/…`). `@/lib/x` wird dorthin umgelenkt.
// Was tsc nicht übersetzt hat, kommt aus src/lib (nur für die Aktionsdatei in
// Abschnitt 9, über den .ts-Lader dort).
Module._resolveFilename = function (r, ...rest) {
  if (r.startsWith("@/lib/")) {
    const pfad = r.slice("@/lib/".length);
    const uebersetzt = existsSync(join(out, `${pfad}.js`)) || existsSync(join(out, pfad, "index.js"));
    return origResolve.call(this, uebersetzt ? join(out, pfad) : join(root, "src/lib", pfad), ...rest);
  }
  return origResolve.call(this, r, ...rest);
};
const holen = (n) => {
  for (const p of [`${n}.js`, `lib/${n}.js`]) if (existsSync(join(out, p))) return require(join(out, p));
  throw new Error(`${n}.js nicht gefunden in ${out}`);
};
const {
  belegungAus, tagesBelegung, tageDerPlaene, planeMitErfasstenWerten, GLEICHZEITIG,
  einheitTraegt, uebungenMitEintraegen, gesperrteSchluessel, gesperrteWochentage, wochentagSchluessel,
  namensListe, nichtGeaendertBei, nichtGeaendertAn,
  katalogUebungErfasstAus, katalogUebungErfasst, eintraegeDerSlots, eintraegeDerSlotsAus,
  gesperrteEinheiten, einheitSchluessel, mitTagen,
} = holen("blocks/belegung");
const { Schritte, SchrittFehler, meldungNachFehler } = holen("actionGuard");
const { dayHasLogs, getOrCreatePlanDayByDate } = holen("plans/applyTemplate");

let fail = 0, total = 0;
const check = (label, got, exp) => {
  total++;
  if (JSON.stringify(got) !== JSON.stringify(exp)) {
    fail++;
    console.error(`FAIL ${label}\n  erwartet ${JSON.stringify(exp)}  erhalten ${JSON.stringify(got)}`);
  }
};
const sortiert = (set) => [...set].sort();

// ------------------------------------------------------------
// Die Attrappe: PostgREST mit Seitengrenze.
// ------------------------------------------------------------
const PAGE = 1000;

// ------------------------------------------------------------
// Der Takt zählt RUNDEN, nicht Anfragen: Alle Anfragen, die gestellt sind,
// bevor die Antworten kommen, laufen in derselben Runde. Eine Runde endet,
// wenn nichts mehr ohne Antwort weitergehen kann (setTimeout 0 nach allen
// Mikroaufgaben). So ist die Zahl der Runden die Länge des Weges
// hintereinander, wie sie die Ladezeit bestimmt (Skill `ladezeit`).
// ------------------------------------------------------------
function takt() {
  let wartend = [];
  let geplant = false;
  const t = {
    runden: 0,
    /** Die meisten Anfragen in einer Runde. */
    groesste: 0,
    warte(fn) {
      return new Promise((res) => {
        wartend.push(() => res(fn()));
        if (geplant) return;
        geplant = true;
        setTimeout(() => {
          geplant = false;
          t.runden++;
          const w = wartend;
          wartend = [];
          t.groesste = Math.max(t.groesste, w.length);
          for (const f of w) f();
        }, 0);
      });
    },
    /**
     * Wartet, bis keine Anfrage mehr aussteht. Nötig nach einem Wurf: Er
     * kommt an, während andere Stücke noch laufen; wer sofort zählt, sieht
     * nicht, ob danach noch welche begonnen werden.
     */
    async ruhig() {
      do await new Promise((res) => setTimeout(res, 0));
      while (geplant);
    },
  };
  return t;
}

// Cascade wie in den Migrationen: Plan → Tage → Übungen → Einträge
// (0001_init.sql), Übungen → Alternativen (0009). Für Abschnitt 9.
// ath-pz7.18: dazu Tag → Einheit (0003), Tag → Warm-up-Haken (0074),
// Übung → Notiz (0003), Übung → Wahl des Athleten (0009), Katalogübung →
// Plan-Übung (0029). Abschnitt 11 prüft die Liste gegen die Migrationen.
// critical 1A: unter `exercises` stand nur die Kante zu den Plan-Übungen –
// die Attrappe war freundlicher als die Datenbank. Jetzt jede Kante, die auf
// die Katalogübung zeigt (0001, 0009, 0022, 0023, 0029, 0112), und die
// Vorlagenübung → ihre Alternativen (0022).
const KASKADE = {
  training_plans: [["training_days", "plan_id"]],
  training_days: [["training_exercises", "day_id"], ["training_sessions", "day_id"], ["warmup_completions", "day_id"]],
  training_exercises: [
    ["training_logs", "training_exercise_id"],
    ["training_exercise_alternatives", "training_exercise_id"],
    ["training_notes", "training_exercise_id"],
    ["exercise_selections", "training_exercise_id"],
  ],
  exercises: [
    ["training_exercises", "exercise_id"],
    ["template_exercises", "exercise_id"],
    ["estimated_1rm", "exercise_id"],
    ["training_exercise_alternatives", "exercise_id"],
    ["exercise_selections", "exercise_id"],
    ["template_exercise_alternatives", "exercise_id"],
    ["exercise_settings", "exercise_id"],
    ["team_focus_exercises", "exercise_id"],
  ],
  template_exercises: [["template_exercise_alternatives", "template_exercise_id"]],
};
function loesche(tabellen, table, zeile) {
  for (const [kind, spalte] of KASKADE[table] ?? [])
    for (const r of (tabellen[kind] ?? []).filter((x) => x[spalte] === zeile.id)) loesche(tabellen, kind, r);
  // Nach der Zeile selbst, nicht nach `id`: team_focus_exercises hat keine.
  tabellen[table] = tabellen[table].filter((r) => r !== zeile);
}

// Verschachtelte Selects (`training_days(training_plans(player_id))`), aus
// der Probe von critical 1A übernommen: Die Aktionen der Kader- und
// Vorlagenwege lesen so den Athleten eines Slots oder Tages. Über den
// Fremdschlüssel in FK; ein Ziel ohne Zeile gibt `null` wie PostgREST.
const FK = { training_days: "day_id", training_plans: "plan_id", training_exercises: "training_exercise_id", exercises: "exercise_id" };
function teileSpalten(text) {
  const aus = [];
  let tiefe = 0, cur = "";
  for (const c of text) {
    if (c === "(") tiefe++;
    if (c === ")") tiefe--;
    if (c === "," && tiefe === 0) { aus.push(cur.trim()); cur = ""; } else cur += c;
  }
  if (cur.trim()) aus.push(cur.trim());
  return aus;
}
function projiziere(tabellen, r, cols) {
  if (cols == null || cols === "*") return { ...r };
  const o = {};
  for (const p of teileSpalten(cols)) {
    const m = p.match(/^(\w+)(?:!\w+)?\((.*)\)$/);
    if (p === "*") Object.assign(o, r);
    else if (m) {
      const ziel = (tabellen[m[1]] ?? []).find((x) => x.id === r[FK[m[1]]]);
      o[m[1]] = ziel ? projiziere(tabellen, ziel, m[2]) : null;
    } else o[p] = r[p];
  }
  return o;
}

/**
 * `fehler`: Tabelle → Meldung, jede Zeilenanfrage scheitert.
 * `fehlerBei`: { table, nr } – genau die nr-te Zeilenanfrage an die Tabelle scheitert.
 * `uhr`: ein Takt; ohne ihn antwortet die Attrappe sofort.
 * Schreiben (Abschnitt 9): delete mit Cascade, update, insert; `.select()`
 * danach gibt die betroffenen Zeilen zurück.
 */
function attrappe(tabellen, { fehler = {}, fehlerBei = null, uhr = null } = {}) {
  const anfragen = [];
  const gestellt = {};
  let neu = 0;
  const schreiben = (st) => {
    const { table } = st;
    tabellen[table] ??= [];
    if (st.op === "insert" || st.op === "upsert") {
      const zeilen = st.werte.map((w) => ({ ...w, id: w.id ?? id("neu", ++neu) }));
      tabellen[table].push(...zeilen);
      const kopie = zeilen.map((r) => ({ ...r }));
      return { data: st.zurueck ? (st.single ? kopie[0] : kopie) : null, count: null, error: null };
    }
    const treffer = tabellen[table].filter((r) => st.filter.every((f) => f(r)));
    if (st.op === "update") {
      for (const r of treffer) Object.assign(r, st.werte);
      return { data: st.zurueck ? treffer.map((r) => ({ id: r.id })) : null, count: null, error: null };
    }
    for (const r of treffer) loesche(tabellen, table, r);
    return { data: st.zurueck ? treffer.map((r) => ({ id: r.id })) : null, count: st.count ? treffer.length : null, error: null };
  };
  return {
    anfragen,
    rpc: async () => ({ data: false, error: null }),
    from(table) {
      const st = { table, op: "select", cols: "*", filter: [], order: [], range: null, count: false, head: false, inGroesse: 0 };
      const ausfuehren = () => {
        st.runde = uhr ? uhr.runden : null;
        anfragen.push(st);
        if (st.op !== "select") return schreiben(st);
        if (fehler[table]) return { data: null, count: null, error: { message: fehler[table], code: "57014" } };
        if (!st.head) gestellt[table] = (gestellt[table] ?? 0) + 1;
        if (fehlerBei && fehlerBei.table === table && !st.head && gestellt[table] === fehlerBei.nr) {
          st.gescheitert = true;
          return { data: null, count: null, error: { message: "statement timeout", code: "57014" } };
        }
        let rows = (tabellen[table] ?? []).filter((r) => st.filter.every((f) => f(r)));
        if (st.head) return { data: null, count: st.count ? rows.length : null, error: null };
        if (st.order.length)
          rows = [...rows].sort((a, b) => {
            for (const k of st.order) if (a[k] !== b[k]) return a[k] < b[k] ? -1 : 1;
            return 0;
          });
        const [von, bis] = st.range ?? [0, PAGE - 1];
        // Wie PostgREST: ein Bereich hinter der letzten Zeile ist ein Fehler.
        if (st.range && von > 0 && von >= rows.length)
          return { data: null, count: null, error: { message: "Requested range not satisfiable", code: "PGRST103" } };
        // Höchstens PAGE Zeilen je Antwort, auch mit einem größeren Bereich.
        rows = rows.slice(von, Math.min(bis + 1, von + PAGE));
        const data = rows.map((r) => projiziere(tabellen, r, st.cols));
        if (st.single) return { data: data[0] ?? null, count: null, error: null };
        return { data, count: null, error: null };
      };
      const api = {
        select(cols, opts) {
          if (st.op !== "select") { st.zurueck = true; return api; }
          st.cols = cols ?? "*"; st.count = !!opts?.count; st.head = !!opts?.head; return api;
        },
        delete(opts) { st.op = "delete"; st.count = !!opts?.count; return api; },
        update(w) { st.op = "update"; st.werte = w; return api; },
        insert(w) { st.op = "insert"; st.werte = Array.isArray(w) ? w : [w]; return api; },
        upsert(w) { st.op = "upsert"; st.werte = Array.isArray(w) ? w : [w]; return api; },
        not(k, op, v) {
          if (op === "is" && v === null) st.filter.push((r) => r[k] != null);
          return api;
        },
        maybeSingle() { st.single = true; return api; },
        single() { st.single = true; return api; },
        limit(n) { st.range = [0, n - 1]; st.limit = true; return api; },
        gte(k, v) { st.filter.push((r) => r[k] >= v); return api; },
        lte(k, v) { st.filter.push((r) => r[k] <= v); return api; },
        gt(k, v) { st.filter.push((r) => r[k] > v); return api; },
        in(k, vals) { const s = new Set(vals); st.inGroesse = Math.max(st.inGroesse, vals.length); st.filter.push((r) => s.has(r[k])); return api; },
        eq(k, v) { st.filter.push((r) => r[k] === v); return api; },
        // Wie PostgREST: `neq` lässt NULL NICHT durch (SQL `<>` ist dann unbekannt).
        neq(k, v) { st.filter.push((r) => r[k] != null && r[k] !== v); return api; },
        is(k, v) { st.filter.push((r) => (v === null ? r[k] == null : r[k] === v)); return api; },
        // Nur die eine Form, die die Aktionen benutzen: "unit_no.eq.1,unit_no.is.null".
        or(ausdruck) {
          const teile = ausdruck.split(",").map((t) => t.split("."));
          st.filter.push((r) => teile.some(([k, op, v]) => (op === "is" && v === "null" ? r[k] == null : op === "eq" && String(r[k]) === v)));
          return api;
        },
        order(k) { st.order.push(k); return api; },
        range(a, b) { st.range = [a, b]; return api; },
        then(ok, nein) { return (uhr ? uhr.warte(ausfuehren) : Promise.resolve(ausfuehren())).then(ok, nein); },
      };
      return api;
    },
  };
}

// Kennungen, deren Sortierung der Ablage entspricht.
const id = (p, n) => `${p}-${String(n).padStart(5, "0")}`;

// ------------------------------------------------------------
// Ein Block, wie er in der Wirklichkeit vorkommt (angenommene Größen):
// 30 Pläne × 60 Tage = 1 800 Tage, je Tag 8 Übungen = 14 400 Übungen.
// Erfasst hat nur der Athlet des LETZTEN Plans, an seinem letzten Tag,
// 4 Sätze je Übung – alles hinter der 1 000. Zeile jeder Tabelle.
// Davor liegen 1 200 Einträge auf Tagen des ersten Plans, damit auch die
// Eintragstabelle über die Grenze kommt.
// ------------------------------------------------------------
function block() {
  const plaene = Array.from({ length: 30 }, (_, p) => id("plan", p));
  const tage = [], uebungen = [], eintraege = [];
  for (const [p, planId] of plaene.entries())
    for (let t = 0; t < 60; t++) tage.push({ id: id("tag", p * 60 + t), plan_id: planId, date: `2027-01-${String((t % 28) + 1).padStart(2, "0")}`, unit_no: 1 + Math.floor(t / 28), week: 1 + Math.floor(t / 7), weekday: (t % 7) + 1 });
  for (const [i, tag] of tage.entries())
    for (let u = 0; u < 8; u++) uebungen.push({ id: id("ueb", i * 8 + u), day_id: tag.id });
  // 1 200 Einträge auf den ersten 38 Tagen des ersten Plans (300 Übungen × 4 Sätze).
  for (let u = 0; u < 300; u++)
    for (let satz = 1; satz <= 4; satz++) eintraege.push({ id: id("log", eintraege.length), training_exercise_id: uebungen[u].id, set_nr: satz });
  // Der Eintrag, um den es geht: letzter Tag, letzter Plan.
  const letzterTag = tage[tage.length - 1];
  for (const u of uebungen.filter((x) => x.day_id === letzterTag.id))
    for (let satz = 1; satz <= 4; satz++) eintraege.push({ id: id("log", eintraege.length), training_exercise_id: u.id, set_nr: satz });
  return { plaene, tage, uebungen, eintraege, letzterTag, letzterPlan: plaene[plaene.length - 1] };
}

// ------------------------------------------------------------
// Die alte Leseform aus HEAD (vor Pass 2), Zeile für Zeile übernommen:
// `deleteBlock` (Tage → Übungen → Einträge je Plan) und `clearCells`
// (Übungen → Einträge je Zieltag). Nur `s.lies(...)` ist weggelassen – es
// prüfte den Fehler, nicht die Vollständigkeit.
// ------------------------------------------------------------
async function alteFormDeleteBlock(supabase, planIds) {
  const { data: dayRows } = await supabase.from("training_days").select("id, plan_id").in("plan_id", planIds);
  const days = dayRows ?? [];
  const lockedPlans = new Set();
  if (days.length > 0) {
    const { data: exRows } = await supabase.from("training_exercises").select("id, day_id").in("day_id", days.map((d) => d.id));
    const exs = exRows ?? [];
    if (exs.length > 0) {
      const { data: logRows } = await supabase.from("training_logs").select("training_exercise_id").in("training_exercise_id", exs.map((e) => e.id));
      const planByDay = new Map(days.map((d) => [d.id, d.plan_id]));
      const dayByEx = new Map(exs.map((e) => [e.id, e.day_id]));
      for (const l of logRows ?? []) {
        const dayId = dayByEx.get(l.training_exercise_id);
        const planId = dayId ? planByDay.get(dayId) : null;
        if (planId) lockedPlans.add(planId);
      }
    }
  }
  return lockedPlans;
}
async function alteFormClearCells(supabase, targetDays) {
  const { data: exRows } = await supabase.from("training_exercises").select("id, day_id").in("day_id", targetDays);
  const exs = exRows ?? [];
  const locked = new Set();
  if (exs.length > 0) {
    const { data: logRows } = await supabase.from("training_logs").select("training_exercise_id").in("training_exercise_id", exs.map((e) => e.id));
    const dayByEx = new Map(exs.map((e) => [e.id, e.day_id]));
    for (const l of logRows ?? []) {
      const d = dayByEx.get(l.training_exercise_id);
      if (d) locked.add(d);
    }
  }
  return locked;
}


// ============================================================
// PROBE critical 2A: katalogUebungErfasst, Grenzfälle aus dem Brief.
// Nur im Scratch. Kein Teil des Projekts.
// ============================================================
{
  const basis = () => ({
    training_exercises: [{ id: "pX", exercise_id: "X" }, { id: "pY", exercise_id: "Y" }],
    exercise_selections: [], training_logs: [], training_notes: [], estimated_1rm: [],
  });
  const K = async (fn, opt) => { const t = basis(); fn(t); return katalogUebungErfasst(attrappe(t, opt), "X"); };

  // 1. als Alternative gemacht (Wahl + Satz desselben Athleten an pY)
  console.log("P1 Alternative gemacht:", await K((t) => {
    t.exercise_selections.push({ id: "w", player_id: "A", training_exercise_id: "pY", exercise_id: "X" });
    t.training_logs.push({ id: "l", player_id: "A", training_exercise_id: "pY" });
  }));
  // 2. nur Maximalwert
  console.log("P2 nur Maximalwert:", await K((t) => t.estimated_1rm.push({ id: "m", player_id: "A", exercise_id: "X" })));
  // 3. Wahl ohne Satz
  console.log("P3 Wahl ohne Satz:", await K((t) => t.exercise_selections.push({ id: "w", player_id: "A", training_exercise_id: "pY", exercise_id: "X" })));
  // 4. Satz eines anderen Athleten am gewählten Slot
  console.log("P4 Satz eines anderen am gewählten Slot:", await K((t) => {
    t.exercise_selections.push({ id: "w", player_id: "A", training_exercise_id: "pY", exercise_id: "X" });
    t.training_logs.push({ id: "l", player_id: "B", training_exercise_id: "pY" });
  }));
  // 4b. Satz eines anderen Athleten an Plan-Übung X selbst
  console.log("P4b Satz eines anderen an pX:", await K((t) => t.training_logs.push({ id: "l", player_id: "B", training_exercise_id: "pX" })));

  // 5. Mehr als 1000 Zeilen: 1200 Plan-Übungen mit X, nur die letzte hat einen Satz.
  {
    const t = basis();
    t.training_exercises = Array.from({ length: 1200 }, (_, i) => ({ id: id("pX", i), exercise_id: "X" }));
    t.training_logs.push({ id: "l", player_id: "A", training_exercise_id: id("pX", 1199) });
    const sb = attrappe(t);
    const r = await katalogUebungErfasst(sb, "X");
    const seiten = sb.anfragen.filter((a) => a.table === "training_exercises" && !a.head).map((a) => a.range);
    const maxIn = Math.max(...sb.anfragen.filter((a) => a.table === "training_logs").map((a) => a.inGroesse));
    console.log("P5 1200 Plan-Übungen, Satz an der letzten:", r, "Seiten training_exercises:", JSON.stringify(seiten), "größte in()-Liste training_logs:", maxIn);
  }
  // 5b. 1200 Wahlen von X (1200 Athleten an je einem Slot pY-i), Satz nur beim letzten.
  {
    const t = basis();
    t.training_exercises = Array.from({ length: 1200 }, (_, i) => ({ id: id("pY", i), exercise_id: "Y" }));
    t.exercise_selections = Array.from({ length: 1200 }, (_, i) => ({ id: id("w", i), player_id: id("A", i), training_exercise_id: id("pY", i), exercise_id: "X" }));
    t.training_logs.push({ id: "l", player_id: id("A", 1199), training_exercise_id: id("pY", 1199) });
    console.log("P5b 1200 Wahlen, Satz nur beim letzten Wählenden:", await katalogUebungErfasst(attrappe(t), "X"));
  }
  // 5c. 1200 Sätze ANDERER Athleten an pY-0, Satz des Wählenden dahinter.
  {
    const t = basis();
    t.exercise_selections.push({ id: "w", player_id: "A", training_exercise_id: "pY", exercise_id: "X" });
    for (let i = 0; i < 1200; i++) t.training_logs.push({ id: id("lb", i), player_id: "B", training_exercise_id: "pY" });
    t.training_logs.push({ id: "la", player_id: "A", training_exercise_id: "pY" });
    console.log("P5c 1200 fremde Sätze vor dem eigenen:", await katalogUebungErfasst(attrappe(t), "X"));
  }

  // 6. Lesefehler in jeder Tabelle → wirft (deleteExercise löscht dann nicht).
  for (const tabelle of ["training_exercises", "exercise_selections", "estimated_1rm", "training_logs", "training_notes"]) {
    let e = null, r;
    try {
      r = await K((t) => {
        t.exercise_selections.push({ id: "w", player_id: "A", training_exercise_id: "pY", exercise_id: "X" });
      }, { fehler: { [tabelle]: "timeout" } });
    } catch (x) { e = x; }
    console.log(`P6 Lesefehler ${tabelle}:`, e ? `wirft (${e.message})` : `KEIN Wurf, Ergebnis ${r}`);
  }
  // 6b. Lesefehler auf Seite 2 der Plan-Übungen (fehlerBei nr 2).
  {
    const t = basis();
    t.training_exercises = Array.from({ length: 1200 }, (_, i) => ({ id: id("pX", i), exercise_id: "X" }));
    let e = null, r;
    try { r = await katalogUebungErfasst(attrappe(t, { fehlerBei: { table: "training_exercises", nr: 2 } }), "X"); } catch (x) { e = x; }
    console.log("P6b Lesefehler Seite 2 training_exercises:", e ? `wirft (${e.message})` : `KEIN Wurf, Ergebnis ${r}`);
  }
}
