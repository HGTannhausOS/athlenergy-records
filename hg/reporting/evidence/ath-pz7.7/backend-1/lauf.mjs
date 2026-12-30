// ============================================================
// ath-pz7.7 – Lauf je Kopierweg gegen die LOKALE Datenbank.
//
// Aufruf (aus dem Worktree):
//   scripts/stack-env.sh node <scratch>/stack/lauf.mjs <worktree>
//
// Was der Lauf zeigt, das die Attrappe nicht zeigen kann: die echte Spalte
// `unit_symbol` (0173) samt Pruefregel, die echte Funktion `block_week_cells`
// (0174) mit `unit_symbol`/`exercise_ids`, und die 14 Kopierwege, 3 Leerwege
// und 2 Setz-Aktionen mit echtem PostgREST (Filter, maybeSingle, count,
// selectIn). Was er NICHT zeigt: Zeilenrechte – die Aktionen laufen mit dem
// Dienstschluessel (RLS aus); die Rechte prueft die Aktion selbst
// (pruefePlanZugang/darfVorlageSchreiben, gegen die Attrappe getestet) und
// storage mit angriffe.mjs.
//
// Daten: eigene Probe-Konten (3), eine Probe-Mannschaft, eigene Plaene,
// Vorlagen und ein Block, alle mit dem Praefix „ZEICHEN-PROBE“. Am Ende wird
// alles geloescht und nachgezaehlt (0 Reste), auch wenn ein Schritt scheitert.
// Kein Demo-Datensatz wird geschrieben. Kein Schluessel wird ausgegeben.
// ============================================================

import { createRequire } from "node:module";
import { readFileSync, statSync } from "node:fs";
import { join } from "node:path";
import { randomBytes } from "node:crypto";

const root = process.argv[2];
if (!root) throw new Error("Aufruf: lauf.mjs <worktree>");
const require = createRequire(join(root, "package.json"));
const ts = require("typescript");
const { createClient } = require("@supabase/supabase-js");

const URL_ = process.env.SUPABASE_URL || process.env.NEXT_PUBLIC_SUPABASE_URL || "";
const KEY = process.env.SUPABASE_SERVICE_ROLE_KEY || "";
if (!URL_ || !KEY) throw new Error("Fehlt: Stack-Umgebung (scripts/stack-env.sh).");
{
  const h = new URL(URL_).hostname;
  if (!["localhost", "127.0.0.1", "::1"].includes(h)) throw new Error("Nur gegen den lokalen Stack.");
}
const db = createClient(URL_, KEY, { auth: { persistSession: false } });
const PRAEFIX = "ZEICHEN-PROBE";

let total = 0, fail = 0;
const zeilen = [];
const check = (label, got, exp) => {
  total++;
  const ok = JSON.stringify(got) === JSON.stringify(exp);
  if (!ok) fail++;
  const z = `${ok ? "ok  " : "FAIL"} ${label}${ok ? "" : `\n     erwartet ${JSON.stringify(exp)}  erhalten ${JSON.stringify(got)}`}`;
  zeilen.push(z);
  console.log(z);
};
const muss = async (p, was) => {
  const r = await p;
  if (r.error) throw new Error(`${was}: ${r.error.message}`);
  return r.data;
};

// ---- Module laden wie test-zeichen-kopierwege (transpileModule, Ersatz fuer next/*, auth) ----
const Module = require("node:module");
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
    const basis = join(root, "src", r.slice(2));
    for (const k of [`${basis}.ts`, `${basis}.tsx`, join(basis, "index.ts")])
      try { if (statSync(k).isFile()) return k; } catch { /* weiter */ }
  }
  return origResolve.call(this, r, ...rest);
};
let ich = null;
const ERSATZ = {
  "next/cache": { revalidatePath() {} },
  "@/lib/supabase/server": { createClient: () => db, createAdminClient: () => db },
  "@/lib/auth": {
    requireManagerWrite: async () => ich,
    requireManager: async () => ich,
    requireAdmin: async () => ich,
  },
  "@/lib/auth/teamZugangServer": { darfAthlet: async () => true, darfAthleten: async () => true },
};
const origLoad = Module._load;
Module._load = function (r, ...rest) { return ERSATZ[r] ?? origLoad.call(this, r, ...rest); };
const echterPlanZugang = require(join(root, "src/lib/auth/planZugang.ts"));
ERSATZ["@/lib/auth/planZugang"] = { ...echterPlanZugang, pruefePlanZugang: async () => ({ ok: true, ausgelasseneMitglieder: 0, ausgelassenePlaene: 0 }) };
const plans = require(join(root, "src/app/admin/plans/actions.ts"));
const templates = require(join(root, "src/app/admin/templates/actions.ts"));
const blocks = require(join(root, "src/app/admin/blocks/actions.ts"));
const weekActions = require(join(root, "src/app/admin/blocks/week-actions.ts"));
const { ensureRollingWeeks } = require(join(root, "src/lib/rollingPlan.ts"));
const { applyTemplateDay } = require(join(root, "src/lib/plans/applyTemplate.ts"));
const lader = require(join(root, "src/lib/plans/zeichenServer.ts"));
const { heuteBerlin } = require(join(root, "src/lib/format.ts"));
const { mondayOfWeek } = require(join(root, "src/lib/week.ts"));
const plusTage = (iso, n) => new Date(Date.parse(`${iso}T00:00:00Z`) + n * 86_400_000).toISOString().slice(0, 10);
const START = plusTage(mondayOfWeek(heuteBerlin()), -21);

// ---- Probe-Konten und Mannschaft ----
const konten = {};
let teamId = null;
async function konto(rolle, name) {
  const username = `zeichen.probe.${rolle}.${randomBytes(3).toString("hex")}`;
  const { data, error } = await db.auth.admin.createUser({
    email: `${username}@probe.invalid`,
    password: randomBytes(24).toString("base64url"),
    email_confirm: true,
    user_metadata: { name: `${PRAEFIX} ${name}`, username },
  });
  if (error || !data?.user?.id) throw new Error(`Konto ${rolle}: ${error?.message ?? "keine ID"}`);
  return data.user.id;
}

async function aufbauen() {
  // Eine vorhandene Mannschaft als Vorlage fuer die Pflichtspalten, mit neuem Namen.
  const vorbild = await muss(db.from("teams").select("*").limit(1).maybeSingle(), "Mannschaft lesen");
  if (!vorbild) throw new Error("Keine Mannschaft im lokalen Stack (Demodaten fehlen?).");
  const { id: _i, created_at: _c, ...rest } = vorbild;
  const neu = await muss(db.from("teams").insert({ ...rest, name: `${PRAEFIX} Mannschaft` }).select("id").single(), "Probe-Mannschaft anlegen");
  teamId = neu.id;
  konten.at = await konto("at", "Trainer");
  konten.A = await konto("a", "Anna");
  konten.B = await konto("b", "Ben");
  await muss(db.from("profiles").update({ role: "athletic_trainer", team_id: teamId }).eq("id", konten.at), "Rolle AT");
  await muss(db.from("profiles").update({ team_id: teamId }).in("id", [konten.A, konten.B]), "Mannschaft der Athleten");
  ich = await muss(db.from("profiles").select("*").eq("id", konten.at).single(), "Profil AT");
}

async function aufraeumen() {
  const ids = Object.values(konten);
  if (ids.length) {
    await db.from("templates").delete().in("owner_id", ids);
    await db.from("training_plans").delete().in("player_id", ids);
  }
  if (teamId) await db.from("training_blocks").delete().eq("team_id", teamId);
  for (const id of ids) {
    const { error } = await db.auth.admin.deleteUser(id);
    if (error) console.log(`Konto loeschen: ${error.message}`);
  }
  if (teamId) await db.from("teams").delete().eq("id", teamId);
  {
    const r = await db.from("exercises").delete().like("name", `${PRAEFIX}%`);
    if (r.error) console.log(`Probe-Uebung loeschen: ${r.error.message}`);
  }
  // Nachzaehlen.
  const zaehle = async (t, f) => (await f(db.from(t).select("id", { count: "exact", head: true }))).count ?? -1;
  const reste = {
    profiles: ids.length ? await zaehle("profiles", (q) => q.in("id", ids)) : 0,
    training_plans: ids.length ? await zaehle("training_plans", (q) => q.in("player_id", ids)) : 0,
    templates: ids.length ? await zaehle("templates", (q) => q.in("owner_id", ids)) : 0,
    training_blocks: teamId ? await zaehle("training_blocks", (q) => q.eq("team_id", teamId)) : 0,
    teams: await zaehle("teams", (q) => q.like("name", `${PRAEFIX}%`)),
    templates_praefix: await zaehle("templates", (q) => q.like("name", `${PRAEFIX}%`)),
    exercises_praefix: await zaehle("exercises", (q) => q.like("name", `${PRAEFIX}%`)),
  };
  return reste;
}

// ---- Welt je Szenario (wie welt() im Testskript, mit echten Kennungen) ----
let uebung = null; // eine Kraftuebung Unterkoerper aus dem Katalog
async function welt({ block = false, ohneQuelle = null } = {}) {
  // Vorige Szenarien raeumen: je Athlet genau die Plaene dieses Szenarios.
  const ids = Object.values(konten);
  await muss(db.from("templates").delete().in("owner_id", ids), "Vorlagen raeumen");
  await muss(db.from("training_plans").delete().in("player_id", ids), "Plaene raeumen");
  await muss(db.from("training_blocks").delete().eq("team_id", teamId), "Bloecke raeumen");
  const w = { plan: {}, tag: {}, tpl: {}, tplTag: {} };
  if (block)
    w.block = (await muss(db.from("training_blocks").insert({ team_id: teamId, title: `${PRAEFIX} Block`, start_date: START, weeks_count: 3, weekdays: [1, 2] }).select("id").single(), "Block")).id;
  for (const sp of ["A", "B"]) {
    const p = await muss(db.from("training_plans").insert({ player_id: konten[sp], title: `${PRAEFIX} ${sp}`, start_date: START, weeks_count: 3, ...(block ? { block_id: w.block } : {}) }).select("id").single(), `Plan ${sp}`);
    w.plan[sp] = p.id;
    for (const [week, weekday] of [[1, 1], [1, 2], [2, 1], [2, 2], [3, 1], [3, 2]]) {
      if (ohneQuelle && ohneQuelle.sp === sp && ohneQuelle.week === week && ohneQuelle.weekday === weekday) continue;
      const wahl = week === 1 && weekday === 1 ? "sprint" : week === 2 ? "lower" : null;
      const d = await muss(db.from("training_days").insert({ plan_id: p.id, week, weekday, unit_no: 1, date: plusTage(START, (week - 1) * 7 + weekday - 1), unit_symbol: wahl }).select("id").single(), "Tag");
      w.tag[`${sp}-${week}-${weekday}`] = d.id;
      const te = await muss(db.from("training_exercises").insert({ day_id: d.id, exercise_id: uebung, sort_order: 0, sets: 3 }).select("id").single(), "Uebung");
      if (sp === "A" && week === 2 && weekday === 1)
        await muss(db.from("training_logs").insert({ player_id: konten.A, training_exercise_id: te.id, log_date: plusTage(START, 7), set_nr: 1, weight: 40, reps: 5 }), "Annas Satz");
    }
  }
  for (const [key, kind, wahl, extra] of [
    ["tag", "day", "power", {}],
    ["tag0", "day", null, {}],
    ["woche", "week", "power", {}],
    ["block", "block", "mobility", { weeks_count: 1 }],
  ]) {
    const t = await muss(db.from("templates").insert({ name: `${PRAEFIX} ${key}`, kind, owner_id: konten.at, ...extra }).select("id").single(), `Vorlage ${key}`);
    w.tpl[key] = t.id;
    const tage = key === "woche" ? [[1, wahl], [2, null]] : [[1, wahl]];
    for (const [weekday, wv] of tage) {
      const td = await muss(db.from("template_days").insert({ template_id: t.id, week: 1, weekday, unit_no: 1, unit_symbol: wv }).select("id").single(), "Vorlagentag");
      w.tplTag[`${key}-${weekday}`] = td.id;
      await muss(db.from("template_exercises").insert({ template_day_id: td.id, exercise_id: uebung, sort_order: 0, sets: 3 }), "Vorlagenuebung");
    }
  }
  return w;
}
// Lauf 2 (30.12.): `?.unit_symbol ?? "(fehlt)"` machte aus einer Wahl `null`
// „(fehlt)“ – 8 falsche Befunde. „Zeile fehlt“ und „Wahl null“ getrennt.
const wahlAus = (z) => (z ? z.unit_symbol : "(Zeile fehlt)");
const wahlTag = async (id) => wahlAus(await muss(db.from("training_days").select("unit_symbol").eq("id", id).maybeSingle(), "lesen"));
const wahlTplTag = async (id) => wahlAus(await muss(db.from("template_days").select("unit_symbol").eq("id", id).maybeSingle(), "lesen"));
const tageVon = async (planId) => muss(db.from("training_days").select("week, weekday, unit_symbol").eq("plan_id", planId).order("week").order("weekday"), "Tage lesen");

async function laeufe() {
  // 0173: die Pruefregel der Spalte (acht Werte), direkt.
  {
    const w = await welt();
    const r = await db.from("training_days").update({ unit_symbol: "rot" }).eq("id", w.tag["B-1-2"]);
    check("0173: neunter Wert wird von der Pruefregel abgelehnt", r.error?.code ?? null, "23514");
    const r2 = await db.from("template_days").update({ unit_symbol: "rot" }).eq("id", w.tplTag["tag-1"]);
    check("0173: auch an template_days", r2.error?.code ?? null, "23514");
  }
  // Die vier Lader gegen echtes PostgREST (eingebettete Abfragen, selectIn).
  {
    const w = await welt();
    // Bens Di Woche 1: Warm-up dazu, Mo Woche 3: ohne Wahl → Vorschlag aus dem Katalog.
    const p = await lader.ladeZeichenDesPlans(db, { planId: w.plan.B, wochen: [1, 3] });
    check("ladeZeichenDesPlans: Wahl, Vorschlag aus Katalog, nur die genannten Wochen", [p.fehler, p.zeichen.get(w.tag["B-1-1"]), p.zeichen.get(w.tag["B-3-1"]), p.zeichen.has(w.tag["B-2-1"])], [null, { zeichen: "sprint", gewaehlt: true }, { zeichen: "lower", gewaehlt: false }, false]);
    const h = await lader.ladeZeichenDerPlantage(db, [w.tag["A-2-1"], w.tag["B-3-2"]]);
    check("ladeZeichenDerPlantage: Wahl und Vorschlag", [h.fehler, h.zeichen.get(w.tag["A-2-1"]), h.zeichen.get(w.tag["B-3-2"])], [null, { zeichen: "lower", gewaehlt: true }, { zeichen: "lower", gewaehlt: false }]);
    const v = await lader.ladeZeichenDerVorlagen(db, [w.tpl.woche, w.tpl.tag0]);
    check("ladeZeichenDerVorlagen: je Einheit, mit Vorlage", [v.fehler, v.zeichen.get(w.tplTag["woche-1"]), v.zeichen.get(w.tplTag["tag0-1"]), v.vorlageJeEinheit.get(w.tplTag["woche-2"]) === w.tpl.woche], [null, { zeichen: "power", gewaehlt: true }, { zeichen: "lower", gewaehlt: false }, true]);
    const k = await lader.ladeUebungsKatalog(db);
    check("ladeUebungsKatalog: ganzer Katalog, die Probeübung darin", [k.fehler, k.katalog?.get(uebung)], [null, { category: "strength", body_region: "lower" }]);
  }
  // 1. applyTemplateToDayId
  {
    let w = await welt();
    check("applyTemplateToDayId: Wahl der Vorlage am Ziel", [await applyTemplateDay(db, w.tplTag["tag-1"], w.plan.B, 2, 1), await wahlTag(w.tag["B-2-1"])], ["geladen", "power"]);
    check("applyTemplateToDayId: Vorlage ohne Wahl setzt zurück", [await applyTemplateDay(db, w.tplTag["tag0-1"], w.plan.B, 2, 2), await wahlTag(w.tag["B-2-2"])], ["geladen", null]);
    check("applyTemplateToDayId: gesperrtes Ziel behält Wahl", [await applyTemplateDay(db, w.tplTag["tag-1"], w.plan.A, 2, 1), await wahlTag(w.tag["A-2-1"])], ["eingetragen", "lower"]);
    w = await welt();
    const r = await templates.loadDayTemplate(w.tpl.tag, w.plan.B, 2, 1);
    check("loadDayTemplate (Aktion): Wahl am Ziel", [r.ok, await wahlTag(w.tag["B-2-1"])], [true, "power"]);
  }
  // 2. applyDayTemplateForRoster
  {
    const w = await welt();
    const r = await plans.applyDayTemplateForRoster([konten.A, konten.B], plusTage(START, 7), w.tpl.tag);
    check("applyDayTemplateForRoster: Ben bekommt die Wahl, Anna gesperrt", [r.ok, await wahlTag(w.tag["B-2-1"]), await wahlTag(w.tag["A-2-1"])], [true, "power", "lower"]);
  }
  // 3. kopiereTage
  {
    const w = await welt();
    const r = await plans.copyDay(w.plan.B, { week: 1, weekday: 1 }, { week: 2, weekday: 1 });
    check("kopiereTage/copyDay: Wahl am Ziel", [r.ok, await wahlTag(w.tag["B-2-1"])], [true, "sprint"]);
    const r2 = await plans.copyDay(w.plan.B, { week: 1, weekday: 2 }, { week: 2, weekday: 2 });
    check("kopiereTage/copyDay: ohne Wahl zurück", [r2.ok, await wahlTag(w.tag["B-2-2"])], [true, null]);
    const r3 = await plans.copyDay(w.plan.A, { week: 1, weekday: 1 }, { week: 2, weekday: 1 });
    check("kopiereTage/copyDay: gesperrt behält", [r3.ok, await wahlTag(w.tag["A-2-1"])], [false, "lower"]);
    const wf = await welt({ ohneQuelle: { sp: "B", week: 1, weekday: 2 } });
    await plans.copyWeekForRoster([konten.B], 1, 2, [1, 2]);
    check("kopiereTage/copyWeekForRoster: Mo sprint, fehlende Quelle lässt Di unberührt", [await wahlTag(wf.tag["B-2-1"]), await wahlTag(wf.tag["B-2-2"])], ["sprint", "lower"]);
  }
  // 4. createDayTemplateFromPlanDay
  {
    const w = await welt();
    const r = await plans.createDayTemplateFromPlanDay(w.plan.B, 1, 1, 1, `${PRAEFIX} aus Plan`);
    const t = await muss(db.from("templates").select("id").eq("name", `${PRAEFIX} aus Plan`).maybeSingle(), "lesen");
    const td = t ? await muss(db.from("template_days").select("unit_symbol").eq("template_id", t.id), "lesen") : [];
    check("createDayTemplateFromPlanDay: Wahl in der Vorlage", [r.ok, td.map((x) => x.unit_symbol)], [true, ["sprint"]]);
  }
  // 5.–7. copyTemplateDay, duplicateTemplate, doCopyWeek
  {
    const w = await welt();
    const ziel = await muss(db.from("template_days").insert({ template_id: w.tpl.tag0, week: 1, weekday: 1, unit_no: 2, unit_symbol: "upper" }).select("id").single(), "Ziel");
    await muss(db.from("template_exercises").insert({ template_day_id: ziel.id, exercise_id: uebung, sort_order: 0, sets: 3 }), "Zieluebung");
    const r = await templates.copyTemplateDay(w.tpl.tag, 1, w.tpl.tag0, 1, 1, 2);
    check("copyTemplateDay: Wahl am Ziel", [r.ok, await wahlTplTag(ziel.id)], [true, "power"]);
    const r2 = await templates.copyTemplateDay(w.tpl.tag0, 1, w.tpl.tag0, 1, 1, 2);
    check("copyTemplateDay: ohne Wahl zurück", [r2.ok, await wahlTplTag(ziel.id)], [true, null]);
    const rd = await templates.duplicateTemplate(w.tpl.woche);
    const kopie = rd.id ? await muss(db.from("template_days").select("weekday, unit_symbol").eq("template_id", rd.id).order("weekday"), "lesen") : [];
    check("duplicateTemplate: Mo power, Di null", [rd.ok, kopie.map((d) => d.unit_symbol)], [true, ["power", null]]);
    await muss(db.from("templates").update({ weeks_count: 2 }).eq("id", w.tpl.block), "Blockvorlage 2 Wochen");
    const rb = await templates.copyTemplateWeek(w.tpl.block, 1, 2);
    const w2 = await muss(db.from("template_days").select("unit_symbol").eq("template_id", w.tpl.block).eq("week", 2), "lesen");
    check("doCopyWeek (copyTemplateWeek): Woche 2 trägt die Wahl", [rb.ok, w2.map((d) => d.unit_symbol)], [true, ["mobility"]]);
  }
  // 8.–10. Plaene aus Vorlagen, Plan als Blockvorlage
  {
    let w = await welt();
    const r = await templates.createPlansFromWeekTemplate(w.tpl.woche, [konten.B], `${PRAEFIX} Neu`, START, 2);
    const neu = await muss(db.from("training_plans").select("id").eq("title", `${PRAEFIX} Neu`).maybeSingle(), "lesen");
    check("createPlansFromWeekTemplate: je Woche Mo power, Di null", [r.ok, neu ? (await tageVon(neu.id)).map((d) => d.unit_symbol) : null], [true, ["power", null, "power", null]]);
    w = await welt();
    const rb = await templates.createPlansFromBlockTemplate(w.tpl.block, [konten.B], `${PRAEFIX} Blockplan`, START, true);
    const nb = await muss(db.from("training_plans").select("id").eq("title", `${PRAEFIX} Blockplan`).maybeSingle(), "lesen");
    check("createPlansFromBlockTemplate: Wahl der Blockvorlage", [rb.ok, nb ? (await tageVon(nb.id)).map((d) => d.unit_symbol) : null], [true, ["mobility"]]);
    w = await welt();
    const rs = await templates.savePlanAsBlockTemplate(w.plan.B, `${PRAEFIX} Als Block`);
    const tdays = rs.id ? await muss(db.from("template_days").select("week, weekday, unit_symbol").eq("template_id", rs.id).order("week").order("weekday"), "lesen") : [];
    check("savePlanAsBlockTemplate: Wahl je Einheit", [rs.ok, tdays.map((d) => d.unit_symbol)], [true, ["sprint", null, "lower", "lower", null, null]]);
  }
  // 11. ensureRollingWeeks
  {
    await welt();
    const p = await muss(db.from("training_plans").insert({ player_id: konten.B, title: `${PRAEFIX} Rollend`, start_date: START, weeks_count: 1, mode: "unit", rolling: true }).select("*").single(), "rollender Plan");
    for (const [weekday, unit_no, wahl] of [[1, 1, "conditioning"], [2, 2, null]]) {
      const d = await muss(db.from("training_days").insert({ plan_id: p.id, week: 1, weekday, unit_no, unit_symbol: wahl }).select("id").single(), "Tag");
      await muss(db.from("training_exercises").insert({ day_id: d.id, exercise_id: uebung, sort_order: 0, sets: 3 }), "Uebung");
    }
    await ensureRollingWeeks(db, p);
    const w2 = (await tageVon(p.id)).filter((d) => d.week === 2);
    check("ensureRollingWeeks: neue Woche trägt die Wahl der Woche 1", w2.map((d) => d.unit_symbol), ["conditioning", null]);
  }
  // 12.–14. Block
  {
    let w = await welt({ block: true });
    const zellen = [konten.A, konten.B].map((playerId) => ({ playerId, date: plusTage(START, 7), unitNo: 1 }));
    const r = await blocks.vorlageAnwenden(w.block, { templateId: w.tpl.tag, woche: null, weekday: null, unitNo: null }, { reichweite: "tag", cells: zellen }, "ersetzen");
    check("vorlageAnwenden: Ben bekommt die Wahl, Anna gesperrt", [r.ok, await wahlTag(w.tag["B-2-1"]), await wahlTag(w.tag["A-2-1"])], [true, "power", "lower"]);
    const rl = await blocks.vorlageAnwenden(w.block, { templateId: w.tpl.tag0, woche: null, weekday: null, unitNo: null }, { reichweite: "tag", cells: [zellen[1]] }, "luecken");
    check("vorlageAnwenden: „nur Lücken“ lässt belegtes Ziel unberührt", [rl.ok !== undefined, await wahlTag(w.tag["B-2-1"])], [true, "power"]);
    w = await welt({ block: true });
    const rc = await weekActions.copyBlockWeek(w.block, 1, 2, "weekday");
    check("copyBlockWeek: Ben Mo sprint, Di null; Anna gesperrt", [rc.ok, await wahlTag(w.tag["B-2-1"]), await wahlTag(w.tag["B-2-2"]), await wahlTag(w.tag["A-2-1"])], [true, "sprint", null, "lower"]);
    // 0174: die Blockansicht liest Wahl und Kennungen aus block_week_cells.
    const lb = await blocks.loadBlock(w.block, 2);
    const zelle = lb.cells.find((c) => c.playerId === konten.B && c.date === plusTage(START, 7) && c.unitNo === 1);
    const kat = await muss(db.from("exercises").select("category, body_region").eq("id", uebung).single(), "Katalog");
    check("loadBlock (0174): Zeichen der Zelle aus unit_symbol, kein Lesefehler", [lb.zellenFehler ?? null, zelle?.zeichen], [null, { zeichen: "sprint", gewaehlt: true }]);
    const rpc = await db.rpc("block_week_cells", { p_block: w.block, p_from: plusTage(START, 7), p_to: plusTage(START, 13) });
    const bz = (rpc.data ?? []).find((x) => x.player_id === konten.B && x.day_date === plusTage(START, 8));
    check("block_week_cells (0174): unit_symbol und exercise_ids, Länge = exercise_count", [rpc.error?.message ?? null, bz?.unit_symbol, Array.isArray(bz?.exercise_ids) && bz.exercise_ids.length === bz.exercise_count], [null, null, true]);
    void kat;
  }
  {
    // uebernehmenSchritte: Bens fremder Plan (Woche 3 Mo „full“) in den Block.
    const w = await welt({ block: true });
    const pf = await muss(db.from("training_plans").insert({ player_id: konten.B, title: `${PRAEFIX} Fremd`, start_date: START, weeks_count: 3 }).select("id").single(), "fremder Plan");
    const d = await muss(db.from("training_days").insert({ plan_id: pf.id, week: 3, weekday: 1, unit_no: 1, date: plusTage(START, 14), unit_symbol: "full" }).select("id").single(), "Tag");
    await muss(db.from("training_exercises").insert({ day_id: d.id, exercise_id: uebung, sort_order: 0, sets: 3 }), "Uebung");
    await muss(db.from("training_exercises").delete().eq("day_id", w.tag["B-3-1"]), "Zieltag leeren");
    await muss(db.from("training_days").update({ unit_symbol: "upper" }).eq("id", w.tag["B-3-1"]), "alte Wahl");
    const r = await blocks.adoptPlansIntoBlock(w.block, [konten.B]);
    check("uebernehmenSchritte: übertragene Einheit trägt die Wahl", [r.ok, await wahlTag(w.tag["B-3-1"])], [true, "full"]);
  }
  // Leerwege
  {
    let w = await welt();
    check("clearDay: geleert, ohne Wahl", [(await plans.clearDay(w.plan.B, 1, 1)).ok, await wahlTag(w.tag["B-1-1"])], [true, null]);
    check("clearDay: gesperrt behält", [(await plans.clearDay(w.plan.A, 2, 1)).ok, await wahlTag(w.tag["A-2-1"])], [false, "lower"]);
    w = await welt();
    await plans.clearDayForRoster([konten.A, konten.B], plusTage(START, 7));
    check("clearDayForRoster: Ben ohne Wahl, Anna behält", [await wahlTag(w.tag["B-2-1"]), await wahlTag(w.tag["A-2-1"])], [null, "lower"]);
    w = await welt({ block: true });
    await blocks.clearCells(w.block, [konten.A, konten.B].map((playerId) => ({ playerId, date: plusTage(START, 7), unitNo: 1 })));
    check("clearCells: Ben ohne Wahl, Anna behält", [await wahlTag(w.tag["B-2-1"]), await wahlTag(w.tag["A-2-1"])], [null, "lower"]);
  }
  // Setzen
  {
    const w = await welt();
    check("setUnitSymbol: setzt", [(await plans.setUnitSymbol(w.plan.B, 1, 2, 1, "upper")).ok, await wahlTag(w.tag["B-1-2"])], [true, "upper"]);
    check("setUnitSymbol: nimmt zurück", [(await plans.setUnitSymbol(w.plan.B, 1, 2, 1, null)).ok, await wahlTag(w.tag["B-1-2"])], [true, null]);
    check("setUnitSymbol: neunter Wert → Absage", (await plans.setUnitSymbol(w.plan.B, 1, 2, 1, "rot")).ok, false);
    check("setTemplateUnitSymbol: Besitzer setzt", [(await templates.setTemplateUnitSymbol(w.tpl.tag0, 1, 1, "sprint")).ok, await wahlTplTag(w.tplTag["tag0-1"])], [true, "sprint"]);
  }
}

// Vorher/Nachher (Lead, 30.12.): Zeilen JEDER beruehrten Tabelle, nicht nur
// die eigenen Reste – ein Weg, der fremde Zeilen anfasst, faellt so auf.
const BERUEHRT = [
  "profiles", "teams", "training_plans", "training_days", "training_exercises", "training_logs",
  "training_sessions", "training_blocks", "templates", "template_days", "template_exercises",
  "template_exercise_alternatives", "training_exercise_alternatives", "exercises",
];
async function zaehleAlle() {
  const out = {};
  for (const t of BERUEHRT) {
    const { count, error } = await db.from(t).select("*", { count: "exact", head: true });
    out[t] = error ? `Fehler: ${error.message}` : count;
  }
  // Summe der Wahl je Wert ueber fremde Zeilen: aendert ein Weg eine Wahl
  // ausserhalb der Probe, aendert sich diese Verteilung.
  for (const t of ["training_days", "template_days"]) {
    const r = await db.from(t).select("unit_symbol", { count: "exact", head: true }).not("unit_symbol", "is", null);
    out[`${t}.unit_symbol gesetzt`] = r.error ? `Fehler: ${r.error.message}` : r.count;
  }
  return out;
}
const vorher = await zaehleAlle();
console.log(`Vorher: ${JSON.stringify(vorher)}`);

let fehler = null;
try {
  // Eigene Probe-Uebung: der lokale Katalog hat keine Kraftuebung mit
  // Koerperregion Unterkoerper (Lauf 1, 30.12.). Am Ende geloescht.
  const neu = await muss(db.from("exercises").insert({ name: `${PRAEFIX} Kniebeuge`, muscle_group: "Beine", category: "strength", body_region: "lower" }).select("id").single(), "Probe-Uebung");
  uebung = neu.id;
  await aufbauen();
  await laeufe();
} catch (e) {
  fehler = e;
  console.log(`ABBRUCH: ${e.message}`);
}
const reste = await aufraeumen();
console.log(`Reste nach dem Aufraeumen: ${JSON.stringify(reste)}`);
const nachher = await zaehleAlle();
console.log(`Nachher: ${JSON.stringify(nachher)}`);
const abweichend = Object.keys(vorher).filter((k) => vorher[k] !== nachher[k]);
console.log(abweichend.length ? `ABWEICHUNG vorher/nachher: ${abweichend.map((k) => `${k} ${vorher[k]}→${nachher[k]}`).join(", ")}` : "Vorher = nachher in allen beruehrten Tabellen.");
const sauber = Object.values(reste).every((n) => n === 0) && abweichend.length === 0;
console.log(fehler || fail ? `ROT – ${fail} von ${total} Pruefungen fehlgeschlagen${fehler ? ", Lauf abgebrochen" : ""}` : `OK – ${total} Pruefungen gruen`);
process.exit(fehler || fail || !sauber ? 1 : 0);
