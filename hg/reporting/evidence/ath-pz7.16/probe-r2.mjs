// ============================================================
// UNTER WELCHEM DATUM DARF EINE EINHEIT GESPEICHERT WERDEN – UND WIRD DIE
// GEMACHTE ÜBUNG FESTGEHALTEN?
//
// ANLASS (ath-pz7.16):
//   B-69  `saveDayLogs` nahm `logDate` ungeprüft vom Gerät.
//   B-76  Wer die Alternative aus dem Verlauf übernahm, hatte für den Slot
//         keine Wahl gespeichert; `gemachteUebung` gab die Plan-Übung zurück.
//   critical (Planprüfung): `saveDayLogsForPlayer` prüfte die Mannschaft nicht.
//
// Teil A prüft die Regeln in lib/training/einheitDatum (rein).
// Teil B lässt die ECHTE Aktionsdatei src/app/training/actions.ts gegen eine
// Attrappe laufen: jeder ehrliche Weg wird gespeichert, jedes falsche Datum
// abgelehnt, OHNE dass vorher etwas geschrieben wurde; die Wahl steht vor
// den Sätzen; ein Slot, der nicht zu diesem Tag gehört, schreibt nichts
// (critical Runde 1). Teil C nimmt aus dem echten Text je eine Prüfung
// heraus und verlangt, dass Teil B dann rot wird (Satz 4). Teil D spielt
// die Korrektur eines alten Tages durch – Seite, Speichern, Umzug,
// Zuordnung wie Fortschritt/PDF – gegen einen Stand, der sich beim
// Schreiben ändert, mit Gegenprobe an lib/trainingDay. `ZEIGE=1` druckt je
// Fall, was die Seite vorher und nachher zeigt.
//
// „Heute" ist der echte Berliner Tag (heuteBerlin); die Pläne werden um ihn
// herum gebaut. Wer diesen Test genau um Mitternacht startet, kann einen
// Tageswechsel zwischen Aufbau und Aktion erwischen (dann einfach neu laufen).
//
// Ausführen:  TZ=UTC node scripts/test-einheit-datum.mjs
//             TZ=Europe/Berlin node scripts/test-einheit-datum.mjs
// ============================================================

import { readFileSync, writeFileSync, mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import Module, { createRequire } from "node:module";
import ts from "typescript";

const root = resolve(import.meta.dirname, "..");
const require = createRequire(import.meta.url);

// Alles aus src/ wird über transpileModule geladen (ohne Typprüfung, die macht
// tsc). `@/x` → src/x.ts.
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

// Attrappen für Server-Client, Anmeldung, Mannschaftsrecht und Cache.
let db = null;
let ich = null;
let darf = true;
const ERSATZ = {
  "next/cache": { revalidatePath() {} },
  "@/lib/supabase/server": { createClient: () => db, createAdminClient: () => db },
  "@/lib/auth": {
    requireUser: async () => ich,
    requireManagerWrite: async () => ich,
  },
  "@/lib/auth/teamZugangServer": { darfAthlet: async () => darf },
};
const origLoad = Module._load;
Module._load = function (r, ...rest) {
  return ERSATZ[r] ?? origLoad.call(this, r, ...rest);
};

const { heuteBerlin } = require(join(root, "src/lib/format.ts"));
const { addDays, daysBetween, mondayOf } = require(join(root, "src/lib/kalender.ts"));
const { istKalenderdatum, datumDerEinheit, pruefeDatumDerEinheit } = require(join(root, "src/lib/training/einheitDatum.ts"));
const { gemachteUebung } = require(join(root, "src/lib/training/rueckblick.ts"));

let fail = 0, total = 0;
const check = (label, got, exp) => {
  total++;
  if (JSON.stringify(got) !== JSON.stringify(exp)) {
    fail++;
    console.error(`FAIL ${label}\n  erwartet ${JSON.stringify(exp)}  erhalten ${JSON.stringify(got)}`);
  }
};

// ============================================================
// A. Die Regeln, rein.
// ============================================================
// critical 1b: die Prüfung steht in lib/kalender; einheitDatum reicht sie nur weiter.
check("istKalenderdatum ist die aus lib/kalender", istKalenderdatum === require(join(root, "src/lib/kalender.ts")).istKalenderdatum, true);
check("Kalenderdatum: 2026-12-28", istKalenderdatum("2026-12-28"), true);
check("Kalenderdatum: 2028-02-29 (Schaltjahr)", istKalenderdatum("2028-02-29"), true);
check("kein Kalenderdatum: 2026-02-29", istKalenderdatum("2026-02-29"), false);
check("kein Kalenderdatum: 2026-02-30", istKalenderdatum("2026-02-30"), false);
check("kein Kalenderdatum: 2026-13-01", istKalenderdatum("2026-13-01"), false);
check("kein Kalenderdatum: Muster ohne Nullen", istKalenderdatum("2026-1-5"), false);
check("kein Kalenderdatum: leer", istKalenderdatum(""), false);
check("kein Kalenderdatum: null", istKalenderdatum(null), false);
check("kein Kalenderdatum: Zeitstempel", istKalenderdatum("2026-12-28T00:00:00Z"), false);

const WOCHE = { start_date: "2026-12-07", mode: null }; // Montag
const EINHEIT = { start_date: "2026-12-07", mode: "unit" };
const tagW = { week: 3, weekday: 1, logged_date: null }; // Mo 21.12.2026
check("datumDerEinheit Wochentags-Plan = dateForDay", datumDerEinheit({ plan: WOCHE, tag: tagW, heute: "2026-12-28" }), "2026-12-21");
check("datumDerEinheit Einheiten-Plan ohne Datum = heute", datumDerEinheit({ plan: EINHEIT, tag: tagW, heute: "2026-12-28" }), "2026-12-28");
check("datumDerEinheit Einheiten-Plan mit Datum = gesichertes", datumDerEinheit({ plan: EINHEIT, tag: { ...tagW, logged_date: "2026-12-20" }, heute: "2026-12-28" }), "2026-12-20");

// Jeder Weg einmal: [Name, Plan, Tag, heute, logDate, wer, erwartet null = angenommen]
const P = (plan, tag, heute, logDate, wer) => pruefeDatumDerEinheit({ plan, tag, heute, logDate, wer });
const WEGE = [
  ["Wochentags-Plan, heute", WOCHE, tagW, "2026-12-21", "2026-12-21", "athlet", null],
  ["Wochentags-Plan, Nachtragen nach einer Woche", WOCHE, tagW, "2026-12-28", "2026-12-21", "athlet", null],
  ["Wochentags-Plan, nach Mitternacht gespeichert", WOCHE, tagW, "2026-12-22", "2026-12-21", "athlet", null],
  ["Wochentags-Plan, Athlet vor dem Tag", WOCHE, tagW, "2026-12-20", "2026-12-21", "athlet", "Diese Einheit startet erst am 21.12.2026."],
  ["Wochentags-Plan, Betreuer vor dem Tag", WOCHE, tagW, "2026-12-20", "2026-12-21", "betreuer", null],
  ["Wochentags-Plan, falsches Datum (Athlet)", WOCHE, tagW, "2026-12-28", "2026-12-28", "athlet", "Nicht gespeichert: Dieser Trainingstag steht am 21.12.2026, nicht am 28.12.2026."],
  ["Wochentags-Plan, falsches Datum (Betreuer)", WOCHE, tagW, "2026-12-28", "2026-12-20", "betreuer", "Nicht gespeichert: Dieser Trainingstag steht am 21.12.2026, nicht am 20.12.2026."],
  ["Einheiten-Plan, heute", EINHEIT, tagW, "2026-12-28", "2026-12-28", "athlet", null],
  ["Einheiten-Plan, Seite vor Mitternacht geöffnet", EINHEIT, tagW, "2026-12-29", "2026-12-28", "athlet", null],
  ["Einheiten-Plan, alter Entwurf", EINHEIT, tagW, "2026-12-28", "2026-11-02", "athlet", null],
  ["Einheiten-Plan, schon gesichert, neu gespeichert", EINHEIT, { ...tagW, logged_date: "2026-12-20" }, "2026-12-28", "2026-12-20", "athlet", null],
  ["Einheiten-Plan, Zukunft", EINHEIT, tagW, "2026-12-28", "2026-12-29", "athlet", "Nicht gespeichert: Eine Einheit kann nicht in der Zukunft liegen."],
  ["Einheiten-Plan, Zukunft (Betreuer)", EINHEIT, tagW, "2026-12-28", "2026-12-29", "betreuer", "Nicht gespeichert: Eine Einheit kann nicht in der Zukunft liegen."],
  ["ungültiges Datum", WOCHE, tagW, "2026-12-28", "2026-02-30", "betreuer", "Nicht gespeichert: Das Datum der Einheit ist ungültig."],
  ["kein Datum", EINHEIT, tagW, "2026-12-28", undefined, "athlet", "Nicht gespeichert: Das Datum der Einheit ist ungültig."],
];
for (const [name, plan, tag, heute, logDate, wer, soll] of WEGE) check(`Weg: ${name}`, P(plan, tag, heute, logDate, wer), soll);

// ============================================================
// B. Die echte Aktion gegen eine Attrappe.
// ============================================================

/**
 * Attrappe für genau die Aufrufe von coreSave: liest `training_days` (mit
 * Plan) und `training_exercises` (mit Alternativen und Wahlen) aus `stand`,
 * schreibt alles ins Protokoll `log` (Tabelle, Art, Werte, Filter).
 */
function attrappe(stand) {
  const log = [];
  return {
    log,
    from(table) {
      const q = { table, op: "select", filter: {}, werte: null };
      const ergebnis = () => {
        if (q.op !== "select") {
          log.push({ table, op: q.op, werte: q.werte, filter: { ...q.filter } });
          return { data: null, error: null, count: null };
        }
        log.push({ table, op: "select", filter: { ...q.filter } });
        if (table === "training_days") {
          const tag = stand.tage.find((t) => t.id === q.filter.id) ?? null;
          return { data: tag && { ...tag, training_plans: stand.plaene.find((p) => p.id === tag.plan_id) }, error: null };
        }
        // waehleUebung (lib/training/e1rmNachTausch) liest einen Slot und die
        // bisherige Wahl einzeln, dann die Saetze des Slots (keine: Normalfall).
        if (table === "training_exercises" && typeof q.filter.id === "string") {
          const sl = stand.slots.find((x) => x.id === q.filter.id);
          return { data: sl ? { exercise_id: sl.exercise_id } : null, error: null };
        }
        if (table === "exercise_selections") {
          const w = (stand.wahlen ?? []).find((x) => x.player_id === q.filter.player_id && x.training_exercise_id === q.filter.training_exercise_id);
          return { data: w ? { exercise_id: w.exercise_id, created_at: "2026-11-01T00:00:00Z" } : null, error: null };
        }
        if (table === "training_exercises") {
          const ids = new Set(q.filter.id ?? []);
          return {
            data: stand.slots
              .filter((s) => s.day_id === q.filter.day_id && ids.has(s.id))
              .map((s) => ({
                id: s.id,
                exercise_id: s.exercise_id,
                training_exercise_alternatives: s.alternativen.map((exercise_id) => ({ exercise_id })),
                exercise_selections: (stand.wahlen ?? []).filter((w) => w.training_exercise_id === s.id),
              })),
            error: null,
          };
        }
        return { data: [], error: null };
      };
      const api = {
        select() { return api; },
        eq(k, v) { q.filter[k] = v; return api; },
        in(k, v) { q.filter[k] = v; return api; },
        not() { return api; },
        maybeSingle() { return api; },
        upsert(w) { q.op = "upsert"; q.werte = w; return api; },
        insert(w) { q.op = "insert"; q.werte = w; return api; },
        update(w) { q.op = "update"; q.werte = w; return api; },
        delete() { q.op = "delete"; return api; },
        then(ok, nein) { return Promise.resolve(ergebnis()).then(ok, nein); },
      };
      return api;
    },
  };
}

const HEUTE = heuteBerlin();
const START = addDays(mondayOf(HEUTE), -14); // Montag, zwei Wochen vor dieser
const tagAm = (id, plan, datum, extra = {}) => {
  const n = daysBetween(START, datum);
  return { id, plan_id: plan, week: Math.floor(n / 7) + 1, weekday: (n % 7) + 1, logged_date: null, ...extra };
};
const BD = "bankdruecken", CP = "chestpress", KH = "kurzhantel";
const satz = (n) => ({ set_nr: n, weight: 60, reps: 8, reps_left: null, reps_right: null, weight_left: null, weight_right: null, rpe: null, distance: null, pace: null, duration: null });
const leerSatz = { ...satz(1), weight: 0, reps: 0 };
const eintrag = (tex, ex, saetze = [satz(1), satz(2)]) => ({ training_exercise_id: tex, exercise_id: ex, sets: saetze, note: "", computeE1rm: true });
const OHNE_BELASTUNG = { duration_min: null, session_rpe: null };

function stand(o = {}) {
  return {
    plaene: [
      { id: "plan-w", player_id: "A", mode: null, start_date: START },
      { id: "plan-e", player_id: "A", mode: "unit", start_date: START },
      { id: "plan-b", player_id: "B", mode: null, start_date: START },
    ],
    tage: [
      tagAm("t-heute", "plan-w", HEUTE),
      tagAm("t-vor3", "plan-w", addDays(HEUTE, -3)),
      tagAm("t-morgen", "plan-w", addDays(HEUTE, 1)),
      tagAm("t-einheit", "plan-e", HEUTE),
      tagAm("t-fremd", "plan-b", HEUTE),
    ],
    slots: [
      { id: "s1", day_id: "t-heute", exercise_id: BD, alternativen: [CP] },
      { id: "s2", day_id: "t-heute", exercise_id: "kniebeuge", alternativen: [] },
      { id: "s-vor3", day_id: "t-vor3", exercise_id: BD, alternativen: [] },
      { id: "s-morgen", day_id: "t-morgen", exercise_id: BD, alternativen: [] },
      { id: "s-einheit", day_id: "t-einheit", exercise_id: BD, alternativen: [CP] },
      { id: "s-fremd", day_id: "t-fremd", exercise_id: BD, alternativen: [] },
    ],
    wahlen: [],
    ...o,
  };
}

const ATHLET = { id: "A", role: "player", collect_acwr: false };
const TRAINER = { id: "T", role: "athletic_trainer" };
const schreibt = (l) => l.filter((x) => x.op !== "select");
const geschriebenIn = (l, t) => schreibt(l).filter((x) => x.table === t);

/** Eine Aktion mit frischem Stand; Ergebnis, Protokoll. */
async function lauf(aktionen, wer, fn, o = {}) {
  db = attrappe(stand(o));
  ich = wer;
  darf = o.darf ?? true;
  const r = await fn(aktionen);
  return { r, log: db.log };
}

/** Alle Prüfungen von Teil B gegen eine Fassung der Aktionsdatei. */
async function teilB(aktionen, pruefe) {
  const save = (dayId, logDate, entries) => (a) => a.saveDayLogs(dayId, logDate, entries, OHNE_BELASTUNG);
  const saveT = (pid, dayId, logDate, entries) => (a) => a.saveDayLogsForPlayer(pid, dayId, logDate, entries, OHNE_BELASTUNG);
  const ok = { ok: true, message: "Training gespeichert." };

  // --- Ehrliche Wege ---
  {
    const { r, log } = await lauf(aktionen, ATHLET, save("t-heute", HEUTE, [eintrag("s1", BD)]));
    pruefe("Athlet heute: gespeichert", r, ok);
    pruefe("Athlet heute: Sätze unter heute", geschriebenIn(log, "training_logs").filter((x) => x.op === "upsert").map((x) => x.werte.map((w) => w.log_date)), [[HEUTE, HEUTE]]);
    pruefe("Athlet heute: logged_date = Berliner heute", geschriebenIn(log, "training_days").map((x) => x.werte), [{ logged_date: HEUTE }]);
  }
  {
    const d = addDays(HEUTE, -3);
    const { r, log } = await lauf(aktionen, ATHLET, save("t-vor3", d, [eintrag("s-vor3", BD)]));
    pruefe("Athlet Nachtragen (vor 3 Tagen): gespeichert", r, ok);
    pruefe("Athlet Nachtragen: Sätze unter dem Tag des Plans", geschriebenIn(log, "training_logs").filter((x) => x.op === "upsert").map((x) => x.werte[0].log_date), [d]);
  }
  {
    const { r } = await lauf(aktionen, TRAINER, saveT("A", "t-morgen", addDays(HEUTE, 1), [eintrag("s-morgen", BD)]));
    pruefe("Betreuer trägt morgen ein: frei (HG 06.12.2026)", r, ok);
  }
  {
    const gestern = addDays(HEUTE, -1);
    const { r, log } = await lauf(aktionen, ATHLET, save("t-einheit", gestern, [eintrag("s-einheit", BD)]));
    pruefe("Einheiten-Plan, Seite vor Mitternacht geöffnet: gespeichert", r, ok);
    pruefe("Einheiten-Plan: logged_date = Datum der Seite", geschriebenIn(log, "training_days").map((x) => x.werte), [{ logged_date: gestern }]);
  }

  // --- Abgelehnt, und NICHTS geschrieben ---
  const abgelehnt = async (name, wer, fn, satzSoll, o) => {
    const { r, log } = await lauf(aktionen, wer, fn, o);
    pruefe(`${name}: abgelehnt`, r, { ok: false, message: satzSoll });
    pruefe(`${name}: nichts geschrieben`, schreibt(log).map((x) => `${x.op} ${x.table}`), []);
  };
  await abgelehnt("Athlet morgen", ATHLET, save("t-morgen", addDays(HEUTE, 1), [eintrag("s-morgen", BD)]),
    `Diese Einheit startet erst am ${addDays(HEUTE, 1).split("-").reverse().join(".")}.`);
  await abgelehnt("Athlet, falsches Datum", ATHLET, save("t-heute", addDays(HEUTE, -1), [eintrag("s1", BD)]),
    `Nicht gespeichert: Dieser Trainingstag steht am ${HEUTE.split("-").reverse().join(".")}, nicht am ${addDays(HEUTE, -1).split("-").reverse().join(".")}.`);
  await abgelehnt("Betreuer, falsches Datum", TRAINER, saveT("A", "t-heute", "2020-01-01", [eintrag("s1", BD)]),
    `Nicht gespeichert: Dieser Trainingstag steht am ${HEUTE.split("-").reverse().join(".")}, nicht am 01.01.2020.`);
  await abgelehnt("ungültiges Datum", ATHLET, save("t-einheit", "2026-02-30", [eintrag("s-einheit", BD)]), "Nicht gespeichert: Das Datum der Einheit ist ungültig.");
  await abgelehnt("Einheiten-Plan, Zukunft", ATHLET, save("t-einheit", addDays(HEUTE, 1), [eintrag("s-einheit", BD)]), "Nicht gespeichert: Eine Einheit kann nicht in der Zukunft liegen.");
  await abgelehnt("fremde Tageskennung", ATHLET, save("t-fremd", HEUTE, [eintrag("s-fremd", BD)]), "Kein Trainingstag.");
  await abgelehnt("Betreuer ohne Mannschaftsrecht (critical, Klasse a)", TRAINER, saveT("B", "t-fremd", "2020-01-01", []), "Keine Berechtigung für diesen Athleten.", { darf: false });
  {
    const { log } = await lauf(aktionen, TRAINER, saveT("B", "t-fremd", "2020-01-01", []), { darf: false });
    pruefe("Betreuer ohne Mannschaftsrecht: nicht einmal gelesen", log.length, 0);
  }

  // --- Slot, der nicht zu diesem Tag gehört (critical Runde 1, Klasse a) ---
  const PLAN_GEAENDERT = "Nicht gespeichert: Der Plan für diesen Tag wurde inzwischen geändert. Deine Eingaben stehen noch hier – schreib sie dir ab, bevor du die Seite neu lädst.";
  await abgelehnt("fremder Slot (Plan von B)", ATHLET, save("t-heute", HEUTE, [eintrag("s-fremd", BD)]), PLAN_GEAENDERT);
  await abgelehnt("Slot eines anderen eigenen Tages", ATHLET, save("t-einheit", HEUTE, [eintrag("s-vor3", BD)]), PLAN_GEAENDERT);
  // Ehrlicher Weg: Seite offen, während der Betreuer den Slot gelöscht hat.
  // Die andere Übung derselben Speicherung wird auch nicht geschrieben.
  await abgelehnt("verschwundener Slot mit Sätzen neben gültigem", ATHLET, save("t-heute", HEUTE, [eintrag("s1", BD), eintrag("s-weg", BD)]), PLAN_GEAENDERT);
  await abgelehnt("verschwundener Slot nur mit Notiz", ATHLET, save("t-heute", HEUTE, [eintrag("s1", BD), { ...eintrag("s-weg", BD, [leerSatz]), note: "Knie" }]), PLAN_GEAENDERT);
  {
    // Leer und verschwunden: Der Rest wird gespeichert, für den Slot nichts.
    const { r, log } = await lauf(aktionen, ATHLET, save("t-heute", HEUTE, [eintrag("s1", BD), eintrag("s-weg", BD, [leerSatz])]));
    pruefe("verschwundener leerer Slot: der Rest gespeichert", r, ok);
    pruefe("verschwundener leerer Slot: Sätze und Notizen nur für s1",
      [...new Set(schreibt(log).filter((x) => x.table === "training_logs" || x.table === "training_notes").map((x) => x.filter.training_exercise_id ?? [x.werte].flat()[0]?.training_exercise_id))], ["s1"]);
  }

  // --- Die gemachte Übung wird festgehalten (B-76) ---
  const wahlNach = async (name, entries, o, soll) => {
    const { r, log } = await lauf(aktionen, ATHLET, save("t-heute", HEUTE, entries), o);
    pruefe(`${name}: gespeichert`, r, ok);
    const w = geschriebenIn(log, "exercise_selections");
    // Je Schreibaufruf die Zeilen: genau ein Aufruf mit genau einer Zeile.
    const zeilen = (x) => [x.werte].flat();
    pruefe(`${name}: Wahl`, w.map((x) => zeilen(x).map((z) => [z.player_id, z.training_exercise_id, z.exercise_id])), soll == null ? [] : [[soll]]);
    if (soll != null && w.length > 0) {
      // Vor den Sätzen: nie Sätze unter der falschen Übung.
      const i = log.indexOf(w[0]), j = log.findIndex((x) => x.table === "training_logs" && x.op === "upsert");
      pruefe(`${name}: Wahl vor den Sätzen geschrieben`, i >= 0 && j > i, true);
      // Danach antwortet gemachteUebung (rueckblick, 0145) mit der gemachten Übung.
      const neueWahl = zeilen(w[0]).map((z) => ({ player_id: z.player_id, exercise_id: z.exercise_id }));
      pruefe(`${name}: gemachteUebung danach`, gemachteUebung(BD, neueWahl, "A"), soll[2]);
    }
  };
  await wahlNach("Alternative aus dem Verlauf, keine Slot-Wahl", [eintrag("s1", CP)], {}, ["A", "s1", CP]);
  await wahlNach("Slot-Wahl entfernt (KH), Vorgabe eingetragen", [eintrag("s1", BD)], { wahlen: [{ training_exercise_id: "s1", player_id: "A", exercise_id: KH }] }, ["A", "s1", BD]);
  await wahlNach("Plan-Übung ohne Wahl", [eintrag("s1", BD)], {}, null);
  await wahlNach("eigene Wahl = eingetragene", [eintrag("s1", CP)], { wahlen: [{ training_exercise_id: "s1", player_id: "A", exercise_id: CP }] }, null);
  await wahlNach("Wahl eines anderen Spielers im Slot", [eintrag("s1", BD)], { wahlen: [{ training_exercise_id: "s1", player_id: "B", exercise_id: CP }] }, null);
  await wahlNach("Übung, die im Slot nicht vorkommt", [eintrag("s1", "kreuzheben")], {}, null);
  await wahlNach("Alternative ohne Satz", [eintrag("s1", CP, [leerSatz])], {}, null);
  await wahlNach("Slot ohne Alternativen", [eintrag("s2", "kniebeuge")], {}, null);
}

const quelle = readFileSync(join(root, "src/app/training/actions.ts"), "utf8");
const out = mkdtempSync(join(tmpdir(), "einheit-datum-"));
let nr = 0;
function lade(text) {
  const datei = join(out, `actions-${nr++}.ts`);
  writeFileSync(datei, text);
  return require(datei);
}

await teilB(lade(quelle), check);

// ============================================================
// C. Gegenproben aus dem echten Text. Greift eine Ersetzung nicht (der Code
//    hat sich geändert), ist das selbst ein Fehler – sonst prüfte die
//    Gegenprobe still nichts.
// ============================================================
async function gegenprobe(name, a, b, erwartet) {
  const n = quelle.split(a).length - 1;
  if (n !== 1) {
    fail++; total++;
    console.error(`FAIL Gegenprobe ${name} greift nicht: ${n} Treffer`);
    return;
  }
  const rot = [];
  await teilB(lade(quelle.replace(a, b)), (label, got, exp) => {
    if (JSON.stringify(got) !== JSON.stringify(exp)) rot.push(label);
  });
  // Rot werden muss mindestens die genannte Prüfung (Konventionen C: lesen,
  // welche Prüfung anschlägt, nicht nur ob).
  check(`Gegenprobe ${name}: „${erwartet}“ wird rot`, rot.includes(erwartet), true);
}
await gegenprobe("ohne Datumsprüfung",
  "  if (datumFehler) return { ok: false, message: datumFehler };",
  "",
  "Athlet, falsches Datum: nichts geschrieben");
await gegenprobe("Startsperre auch für Betreuer",
  'wer: "betreuer" }),',
  'wer: "athlet" }),',
  "Betreuer trägt morgen ein: frei (HG 06.12.2026)");
await gegenprobe("ohne darfAthlet",
  "  if (!(await darfAthlet(betreuer, playerId)))\n    return { ok: false, message: \"Keine Berechtigung für diesen Athleten.\" };",
  "",
  "Betreuer ohne Mannschaftsrecht (critical, Klasse a): abgelehnt");
await gegenprobe("ohne Wahl",
  "    await waehleUebung(supabase, playerId, w.training_exercise_id, w.exercise_id);\n",
  "",
  "Alternative aus dem Verlauf, keine Slot-Wahl: Wahl");
await gegenprobe("logged_date wieder UTC",
  "update({ logged_date: heute })",
  "update({ logged_date: new Date(Date.now() - 864e5).toISOString().slice(0, 10) })",
  "Athlet heute: logged_date = Berliner heute");
// critical Runde 1 (Klasse a): fremder Slot und Slot eines anderen Tages.
const OHNE_SLOTPRUEFUNG = ["  if (entries.some((e) => !slots.has(e.training_exercise_id) && traegtEtwas(e)))", "  if (false)"];
await gegenprobe("ohne Slotprüfung: fremder Slot", ...OHNE_SLOTPRUEFUNG, "fremder Slot (Plan von B): nichts geschrieben");
await gegenprobe("ohne Slotprüfung: anderer eigener Tag", ...OHNE_SLOTPRUEFUNG, "Slot eines anderen eigenen Tages: nichts geschrieben");
await gegenprobe("verschwundener leerer Slot wird doch geschrieben",
  "    if (!slots.has(entry.training_exercise_id)) continue;\n",
  "",
  "verschwundener leerer Slot: Sätze und Notizen nur für s1");
await gegenprobe("Notiz zählt nicht als Inhalt",
  '  const traegtEtwas = (e: ExerciseEntry) => e.sets.some(hasContent) || e.note.trim() !== "";',
  "  const traegtEtwas = (e: ExerciseEntry) => e.sets.some(hasContent);",
  "verschwundener Slot nur mit Notiz: abgelehnt");

// ============================================================
// D. Korrektur eines alten Tages (critical Runde 1, Klasse a): Seite
//    (lib/trainingDay.buildTrainingDay), Speichern (echte Aktionsdatei),
//    Umzug (lib/training/e1rmNachTausch) und Zuordnung wie Fortschritt/PDF
//    (lib/training/saetzeJeUebung) gegen EINEN Stand, der sich beim
//    Schreiben ändert. Anders als in B stehen hier Sätze in `training_logs`,
//    also läuft der Umzug in `waehleUebung` wirklich.
//
//    Woche 1: Slot k1 (Bankdrücken, Alternative Chestpress), mit Bankdrücken
//    trainiert, e1RM unter Bankdrücken, keine Slot-Wahl. Woche 3: Slot k3,
//    dort hat der Athlet Chestpress gewählt (jüngste Wahl im Verlauf).
//    Woche 2: Slot k2 ohne Sätze.
//
//    Die Attrappe kennt die Abfragen dieser vier Wege, sonst nichts:
//    Abfragen mit Filter auf eine eingebettete Spalte (der Rückblick
//    „Letztes Training“) antworten leer – der Rückblick ist hier nicht
//    Gegenstand.
// ============================================================
const { buildTrainingDay } = require(join(root, "src/lib/trainingDay.ts"));
const { slotsJeGemachterUebung, ordneSaetzeZu } = require(join(root, "src/lib/training/saetzeJeUebung.ts"));
const { bestE1RM } = require(join(root, "src/lib/1rm.ts"));

function lebend(t) {
  const log = [];
  const passt = (z, f) => f.every(({ k, art, v }) => {
    if (art === "eq") return z[k] === v;
    if (art === "in") return v.includes(z[k]);
    if (art === "lt") return z[k] < v;
    if (art === "notIn") return !v.includes(z[k]);
    return true;
  });
  const einbetten = (table, sel, z) => {
    const r = { ...z };
    if (table === "training_days") {
      if (sel.includes("training_plans(")) r.training_plans = t.training_plans.find((p) => p.id === z.plan_id) ?? null;
      if (sel.includes("training_exercises(count)")) r.training_exercises = [{ count: t.training_exercises.filter((s) => s.day_id === z.id).length }];
    }
    if (table === "training_exercises") {
      if (/(^|[ ,*])exercises\(/.test(sel)) r.exercises = t.exercises.find((e) => e.id === z.exercise_id) ?? null;
      if (sel.includes("training_exercise_alternatives(")) r.training_exercise_alternatives = t.training_exercise_alternatives.filter((a) => a.training_exercise_id === z.id).map((a) => ({ exercise_id: a.exercise_id }));
      if (sel.includes("exercise_selections(")) r.exercise_selections = t.exercise_selections.filter((w) => w.training_exercise_id === z.id).map((w) => ({ player_id: w.player_id, exercise_id: w.exercise_id }));
    }
    if (table === "training_exercise_alternatives" && sel.includes("exercises(")) r.exercises = t.exercises.find((e) => e.id === z.exercise_id) ?? null;
    if (table === "training_logs" && sel.includes("training_exercises(")) r.training_exercises = { exercise_id: t.training_exercises.find((s) => s.id === z.training_exercise_id)?.exercise_id };
    return r;
  };
  const ON_CONFLICT = { exercise_selections: ["player_id", "training_exercise_id"], training_logs: ["training_exercise_id", "log_date", "set_nr"] };
  return {
    log,
    t,
    from(table) {
      const q = { op: "select", sel: "", f: [], order: [], werte: null, eins: false, verschachtelt: false };
      const rows = () => (t[table] ??= []);
      const ausfuehren = () => {
        log.push({ table, op: q.op, werte: q.werte, f: q.f });
        if (q.op === "select") {
          if (q.verschachtelt) return { data: [], error: null };
          let z = rows().filter((r) => passt(r, q.f)).map((r) => einbetten(table, q.sel, r));
          for (const { k, auf } of [...q.order].reverse()) z.sort((a, b) => (a[k] < b[k] ? -1 : a[k] > b[k] ? 1 : 0) * (auf ? 1 : -1));
          if (q.eins) return { data: z[0] ?? null, error: null };
          return { data: z, error: null };
        }
        if (q.op === "delete") { t[table] = rows().filter((r) => !passt(r, q.f)); return { data: null, error: null }; }
        if (q.op === "update") { for (const r of rows()) if (passt(r, q.f)) Object.assign(r, q.werte); return { data: null, error: null }; }
        for (const w of [q.werte].flat()) {
          const schluessel = q.op === "upsert" ? ON_CONFLICT[table] : null;
          const alt = schluessel && rows().find((r) => schluessel.every((k) => r[k] === w[k]));
          if (alt) Object.assign(alt, w); else rows().push({ ...w });
        }
        return { data: null, error: null };
      };
      const api = {
        select(s = "") { if (q.op === "select") q.sel = s; return api; },
        eq(k, v) { if (k.includes(".")) q.verschachtelt = true; else q.f.push({ k, art: "eq", v }); return api; },
        in(k, v) { q.f.push({ k, art: "in", v }); return api; },
        lt(k, v) { q.f.push({ k, art: "lt", v }); return api; },
        not(k, _op, liste) { q.f.push({ k, art: "notIn", v: liste.replace(/[()]/g, "").split(",").map(Number) }); return api; },
        order(k, o) { q.order.push({ k, auf: o?.ascending !== false }); return api; },
        limit() { return api; },
        single() { q.eins = true; return api; },
        maybeSingle() { q.eins = true; return api; },
        upsert(w) { q.op = "upsert"; q.werte = w; return api; },
        insert(w) { q.op = "insert"; q.werte = w; return api; },
        update(w) { q.op = "update"; q.werte = w; return api; },
        delete() { q.op = "delete"; return api; },
        then(ok, nein) { return Promise.resolve(ausfuehren()).then(ok, nein); },
      };
      return api;
    },
  };
}

const W1 = START, W2 = addDays(START, 7), W3 = addDays(START, 14);
const S = (n, reps = 8) => ({ ...satz(n), reps });
const e1rmVon = (saetze) => bestE1RM(saetze.map((x) => ({ weight: x.weight, reps: x.reps, rpe: x.rpe })));
function standD({ wahlK1 = null } = {}) {
  const logs = [S(1), S(2)].map((x) => ({ player_id: "A", training_exercise_id: "k1", log_date: W1, set_nr: x.set_nr, weight: 60, reps: 8, rpe: null }));
  return {
    training_plans: [{ id: "plan-k", player_id: "A", mode: null, start_date: START, weeks_count: 4 }],
    training_days: [tagAm("k-w1", "plan-k", W1), tagAm("k-w2", "plan-k", W2), tagAm("k-w3", "plan-k", W3)].map((d) => ({ ...d, note: null, unit_no: null, rest_hint: null })),
    training_exercises: ["k1", "k2", "k3"].map((id, i) => ({ id, day_id: ["k-w1", "k-w2", "k-w3"][i], exercise_id: BD, sort_order: 1, is_warmup: false, sets: 2, reps_target: "8" })),
    training_exercise_alternatives: ["k1", "k2", "k3"].map((id) => ({ training_exercise_id: id, exercise_id: CP })),
    exercise_selections: [
      { player_id: "A", training_exercise_id: "k3", exercise_id: CP, created_at: "2026-12-20T10:00:00Z" },
      ...(wahlK1 ? [{ player_id: "A", training_exercise_id: "k1", exercise_id: wahlK1, created_at: "2026-11-01T10:00:00Z" }] : []),
    ],
    exercises: [BD, CP].map((id) => ({ id, name: id, description: null, category: "strength", is_isometric: false, iso_type: null, is_unilateral: false, equipment: null, is_eccentric: false, muscle_group: null, cardio_modality: null })),
    training_logs: logs,
    estimated_1rm: [{ player_id: "A", exercise_id: wahlK1 ?? BD, log_date: W1, e1rm_value: e1rmVon([S(1), S(2)]) }],
  };
}
/** Was Fortschritt und PDF für k1 zeigen: Übung je Satz und e1RM je Übung am Tag W1. */
function nachFortschritt(t) {
  const slots = t.training_exercises.map((s) => ({ id: s.id, exercise_id: s.exercise_id, exercise_selections: t.exercise_selections.filter((w) => w.training_exercise_id === s.id) }));
  const slotUebung = slotsJeGemachterUebung({ spielerId: "A", uebungen: [BD, CP], slots, wahlen: t.exercise_selections.filter((w) => w.player_id === "A") });
  const saetze = ordneSaetzeZu({ spielerId: "A", uebungen: [BD, CP], slotUebung, logs: t.training_logs.filter((l) => l.log_date === W1) });
  return {
    saetze: [...new Set(saetze.map((x) => x.exerciseId))],
    e1rm: t.estimated_1rm.filter((e) => e.log_date === W1).map((e) => e.exercise_id).sort(),
  };
}

const ZEIGE = process.env.ZEIGE === "1";
async function teilD(aktionen, tagModul, pruefe) {
  const seite = async (db, dayId) => (await tagModul.buildTrainingDay(db, dayId)).exercises[0].exercise_id;
  const korrektur = (ex) => [eintrag("k1", ex, [S(1), S(2, 9)])];
  const zeige = (name, x) => ZEIGE && console.log(`D ${name}: ${JSON.stringify(x)}`);

  // 1. Korrektur ohne gespeicherte Wahl (der Fall des Befunds).
  {
    db = lebend(standD()); ich = ATHLET; darf = true;
    const vorher = await seite(db, "k-w1");
    pruefe("Korrektur ohne Wahl: Seite zeigt die Übung der Sätze", vorher, BD);
    const r = await aktionen.saveDayLogs("k-w1", W1, korrektur(vorher), OHNE_BELASTUNG);
    pruefe("Korrektur ohne Wahl: gespeichert", r, { ok: true, message: "Training gespeichert." });
    const nach = { seite: await seite(db, "k-w1"), wahl: db.t.exercise_selections.filter((w) => w.training_exercise_id === "k1").map((w) => w.exercise_id), ...nachFortschritt(db.t) };
    pruefe("Korrektur ohne Wahl: Sätze und e1RM bleiben unter Bankdrücken", nach, { seite: BD, wahl: [], saetze: [BD], e1rm: [BD] });
    pruefe("Korrektur ohne Wahl: e1RM ist der korrigierte", db.t.estimated_1rm.find((e) => e.log_date === W1)?.e1rm_value, e1rmVon([S(1), S(2, 9)]));
    zeige("Korrektur ohne Wahl", { vorher, ...nach });
  }
  // 2. Korrektur mit gespeicherter Wahl Chestpress.
  {
    db = lebend(standD({ wahlK1: CP })); ich = ATHLET;
    const vorher = await seite(db, "k-w1");
    pruefe("Korrektur mit Wahl: Seite zeigt die Wahl", vorher, CP);
    await aktionen.saveDayLogs("k-w1", W1, korrektur(vorher), OHNE_BELASTUNG);
    const nach = { seite: await seite(db, "k-w1"), ...nachFortschritt(db.t) };
    pruefe("Korrektur mit Wahl: alles bleibt unter Chestpress", nach, { seite: CP, saetze: [CP], e1rm: [CP] });
    zeige("Korrektur mit Wahl", { vorher, ...nach });
  }
  // 3. Bewusster Wechsel an einem alten Tag über das Auswahlfeld.
  {
    db = lebend(standD()); ich = ATHLET;
    const vorher = await seite(db, "k-w1");
    const w = await aktionen.setExerciseSelection("k1", CP);
    pruefe("Wechsel: Wahl gespeichert", w.ok, true);
    const zwischen = { seite: await seite(db, "k-w1"), ...nachFortschritt(db.t) };
    pruefe("Wechsel: Seite, Sätze und e1RM ziehen zu Chestpress", zwischen, { seite: CP, saetze: [CP], e1rm: [CP] });
    await aktionen.saveDayLogs("k-w1", W1, korrektur(zwischen.seite), OHNE_BELASTUNG);
    const nach = { seite: await seite(db, "k-w1"), wahl: db.t.exercise_selections.filter((x) => x.training_exercise_id === "k1").map((x) => x.exercise_id), ...nachFortschritt(db.t) };
    pruefe("Wechsel, dann gespeichert: alles unter Chestpress", nach, { seite: CP, wahl: [CP], saetze: [CP], e1rm: [CP] });
    zeige("Wechsel über das Auswahlfeld", { vorher, zwischen, ...nach });
  }
  // 4. Tag ohne Sätze: Quelle 2 (jüngste Wahl) gilt weiter.
  {
    db = lebend(standD()); ich = ATHLET;
    const vorher = await seite(db, "k-w2");
    pruefe("Tag ohne Sätze: Seite zeigt die jüngste Wahl", vorher, CP);
    await aktionen.saveDayLogs("k-w2", W2, [eintrag("k2", vorher)], OHNE_BELASTUNG);
    pruefe("Tag ohne Sätze: Wahl festgehalten, e1RM unter Chestpress",
      [db.t.exercise_selections.filter((x) => x.training_exercise_id === "k2").map((x) => x.exercise_id), db.t.estimated_1rm.filter((e) => e.log_date === W2).map((e) => e.exercise_id)], [[CP], [CP]]);
    zeige("Tag ohne Sätze", { vorher, nach: await seite(db, "k-w2") });
  }
}

const tagQuelle = readFileSync(join(root, "src/lib/trainingDay.ts"), "utf8");
const ladeTag = (text) => {
  const datei = join(out, `trainingDay-${nr++}.ts`);
  writeFileSync(datei, text);
  return require(datei);
};
await teilD(lade(quelle), { buildTrainingDay }, check);

// Gegenprobe: die Seite wie vor critical Runde 1 (Sätze am Tag zählen nicht).
{
  const a = "uebungBeimOeffnen({ kandidaten: candIds, slotWahl: sel, verlauf: wahlVerlauf, gemachtAmTag })";
  const n = tagQuelle.split(a).length - 1;
  total++;
  if (n !== 1) { fail++; console.error(`FAIL Gegenprobe Seite greift nicht: ${n} Treffer`); }
  else {
    const rot = [];
    if (ZEIGE) console.log("--- Gegenprobe: Seite ohne gemachtAmTag (Stand 632f1bd) ---");
    await teilD(lade(quelle), ladeTag(tagQuelle.replace(a, a.replace("gemachtAmTag })", "gemachtAmTag: null })"))), (label, got, exp) => {
      if (JSON.stringify(got) !== JSON.stringify(exp)) rot.push(label);
    });
    const soll = ["Korrektur ohne Wahl: Seite zeigt die Übung der Sätze", "Korrektur ohne Wahl: Sätze und e1RM bleiben unter Bankdrücken"];
    if (!soll.every((x) => rot.includes(x))) { fail++; console.error(`FAIL Gegenprobe Seite: ${JSON.stringify(soll)} nicht beide rot (rot: ${JSON.stringify(rot)})`); }
  }
}

// ================= PROBE critical Runde 2 =================
{
  const aktionen = lade(quelle);
  const seiteAlle = async (dayId) => (await buildTrainingDay(db, dayId)).exercises.map((e) => [e.training_exercise_id, e.exercise_id]);
  const jeSlot = (t) => Object.fromEntries(t.training_exercises.filter((s) => t.training_logs.some((l) => l.training_exercise_id === s.id)).map((s) => [s.id, gemachteUebung(s.exercise_id, t.exercise_selections.filter((w) => w.training_exercise_id === s.id), "A")]));
  const e1 = (t) => t.estimated_1rm.filter((e) => e.log_date === W1).map((e) => [e.exercise_id, e.e1rm_value]).sort();
  const P = (name, x) => console.log(`PROBE ${name}: ${JSON.stringify(x)}`);

  // P1: Alternative CP entfernt, nachdem Woche 1 mit CP (Slot-Wahl) trainiert wurde.
  {
    const t = standD({ wahlK1: CP });
    t.training_exercise_alternatives = t.training_exercise_alternatives.filter((a) => a.training_exercise_id !== "k1");
    db = lebend(t); ich = ATHLET; darf = true;
    P("P1 vorher", { seite: await seiteAlle("k-w1"), gemacht: jeSlot(db.t), e1: e1(db.t) });
    const ex = (await seiteAlle("k-w1"))[0][1];
    const r = await aktionen.saveDayLogs("k-w1", W1, [eintrag("k1", ex, [S(1), S(2, 9)])], OHNE_BELASTUNG);
    P("P1 nach Korrektur", { r, seite: await seiteAlle("k-w1"), wahl: db.t.exercise_selections.filter((w) => w.training_exercise_id === "k1"), gemacht: jeSlot(db.t), e1: e1(db.t) });
  }
  // P1b: wie P1, aber eine zweite Alternative KH bleibt und ein offener Slot am selben Tag kennt CP/KH im Verlauf.
  {
    const t = standD({ wahlK1: CP });
    t.exercises.push({ ...t.exercises[0], id: KH, name: KH });
    t.training_exercise_alternatives = t.training_exercise_alternatives.filter((a) => a.training_exercise_id !== "k1");
    t.training_exercise_alternatives.push({ training_exercise_id: "k1", exercise_id: KH }, { training_exercise_id: "k1x", exercise_id: KH });
    t.training_exercises.push({ id: "k1x", day_id: "k-w1", exercise_id: BD, sort_order: 2, is_warmup: false, sets: 2, reps_target: "8" });
    t.exercise_selections.push({ player_id: "A", training_exercise_id: "k9", exercise_id: KH, created_at: "2026-12-22T10:00:00Z" });
    db = lebend(t); ich = ATHLET;
    P("P1b vorher", { seite: await seiteAlle("k-w1"), gemacht: jeSlot(db.t), e1: e1(db.t) });
    const ex = (await seiteAlle("k-w1"))[0][1];
    await aktionen.saveDayLogs("k-w1", W1, [eintrag("k1", ex, [S(1), S(2, 9)])], OHNE_BELASTUNG);
    P("P1b nach Korrektur", { seite: await seiteAlle("k-w1"), gemacht: jeSlot(db.t), e1: e1(db.t) });
  }
  // P2: Betreuer korrigiert stellvertretend (Fall D1).
  {
    db = lebend(standD()); ich = TRAINER; darf = true;
    const ex = (await seiteAlle("k-w1"))[0][1];
    const r = await aktionen.saveDayLogsForPlayer("A", "k-w1", W1, [eintrag("k1", ex, [S(1), S(2, 9)])], OHNE_BELASTUNG);
    P("P2 Betreuer", { ex, r, gemacht: jeSlot(db.t), wahl: db.t.exercise_selections.filter((w) => w.training_exercise_id === "k1").length, e1: e1(db.t) });
  }
  // P3: zwei Slots derselben Übung am selben Tag, k1 mit BD (ohne Wahl), k1b mit CP (Wahl).
  {
    const t = standD();
    t.training_exercises.push({ id: "k1b", day_id: "k-w1", exercise_id: BD, sort_order: 2, is_warmup: false, sets: 2, reps_target: "8" });
    t.training_exercise_alternatives.push({ training_exercise_id: "k1b", exercise_id: CP });
    t.exercise_selections.push({ player_id: "A", training_exercise_id: "k1b", exercise_id: CP, created_at: "2026-11-01T10:00:00Z" });
    for (const n of [1, 2]) t.training_logs.push({ player_id: "A", training_exercise_id: "k1b", log_date: W1, set_nr: n, weight: 40, reps: 8, rpe: null });
    t.estimated_1rm.push({ player_id: "A", exercise_id: CP, log_date: W1, e1rm_value: bestE1RM([{ weight: 40, reps: 8, rpe: null }]) });
    db = lebend(t); ich = ATHLET;
    const s = await seiteAlle("k-w1");
    P("P3 vorher", { seite: s, gemacht: jeSlot(db.t), e1: e1(db.t) });
    const k40 = (n, reps = 8) => ({ ...satz(n), weight: 40, reps });
    const r = await aktionen.saveDayLogs("k-w1", W1, [eintrag("k1", s[0][1], [S(1), S(2, 9)]), eintrag("k1b", s[1][1], [k40(1), k40(2, 9)])], OHNE_BELASTUNG);
    P("P3 nach Korrektur", { r, seite: await seiteAlle("k-w1"), gemacht: jeSlot(db.t), e1: e1(db.t) });
  }
  // P4: Plan-Übung von BD auf KH getauscht (Umzug art plan von Hand nachgestellt), dann Korrektur.
  {
    const t = standD();
    t.exercises.push({ ...t.exercises[0], id: KH, name: KH });
    t.training_exercises.find((s) => s.id === "k1").exercise_id = KH;
    t.estimated_1rm = t.estimated_1rm.map((e) => ({ ...e, exercise_id: KH }));
    db = lebend(t); ich = ATHLET;
    const ex = (await seiteAlle("k-w1"))[0][1];
    await aktionen.saveDayLogs("k-w1", W1, [eintrag("k1", ex, [S(1), S(2, 9)])], OHNE_BELASTUNG);
    P("P4 Plan getauscht", { ex, gemacht: jeSlot(db.t), e1: e1(db.t) });
  }
  // P5: veraltete Seite – Plan-Übung getauscht, während die Seite (mit BD) offen war.
  {
    const t = standD();
    t.exercises.push({ ...t.exercises[0], id: KH, name: KH });
    db = lebend(t); ich = ATHLET;
    const ex = (await seiteAlle("k-w1"))[0][1];
    t.training_exercises.find((s) => s.id === "k1").exercise_id = KH;
    t.estimated_1rm = t.estimated_1rm.map((e) => ({ ...e, exercise_id: KH }));
    const r = await aktionen.saveDayLogs("k-w1", W1, [eintrag("k1", ex, [S(1), S(2, 9)])], OHNE_BELASTUNG);
    P("P5 veraltete Seite", { ex, r, gemacht: jeSlot(db.t), e1: e1(db.t) });
  }
}

if (fail) {
  console.error(`\neinheit-datum: ${fail} von ${total} Prüfungen fehlgeschlagen (TZ=${process.env.TZ ?? "System"}).`);
  process.exit(1);
}
console.log(`einheit-datum: ${total} Prüfungen bestanden (TZ=${process.env.TZ ?? "System"}).`);
