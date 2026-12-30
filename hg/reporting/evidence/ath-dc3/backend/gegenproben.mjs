// Gegenproben für scripts/test-zyklus-morgencheck-vorher.mjs (ath-dc3, backend 1).
//
// Je Gegenprobe: eine eigene verdorbene Kopie der Aktionsdatei unter
// ./fassungen/, der Test läuft mit TAGES_AKTIONEN_DATEI=<Kopie> und muss mit
// Ausgang 1 enden, und zwar an den genannten Prüfungen (FAIL-Zeilen gelesen,
// nicht nur der Ausgang). Dazu eine unveränderte Kopie, die grün sein muss
// (der Weg über die Kopie ist nicht selbst rot).
//
// Die Anker stammen aus src/app/training/wellness/tages-actions.ts auf
// 930e20b. Nach dem Umbau passen sie nicht mehr; dann braucht es neue
// Gegenproben gegen den neuen Text, nicht einen geänderten Test.
//
// Ausführen (aus dem Worktree): node <dieser Pfad> <Worktree>

import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { join, resolve } from "node:path";
import { spawnSync } from "node:child_process";

const hier = import.meta.dirname;
const wt = resolve(process.argv[2] ?? process.cwd());
const TEST = join(wt, "scripts/test-zyklus-morgencheck-vorher.mjs");
const QUELLE = join(wt, "src/app/training/wellness/tages-actions.ts");
const ORIG = readFileSync(QUELLE, "utf8");
const ORDNER = join(hier, "fassungen");
mkdirSync(ORDNER, { recursive: true });

// ---------- Textstücke der echten Datei ----------
const SCHALTER = '  {\n    const sperre = await verfahrenSperre(me.team_id, "wellness_enabled");\n    if (sperre) return { ok: false, message: sperre };\n  }\n';
const ROLLE = '  if (me.role !== "player")\n    return { ok: false, message: "Nur Athleten können einen Check-in abgeben." };\n';
const W_START = "  const w = input.wellness;\n";
const W_ENDE = '    return { ok: false, message: "Stimmung muss zwischen 1 und 7 liegen." };\n';
const Z_START = "  const z = input.zyklus;\n";
const RETURN_AKTION = '\n  return schreibAktion("saveTagescheckin",';
const between = (s, a, b) => {
  const i = s.indexOf(a);
  const j = s.indexOf(b, i + a.length);
  if (i < 0 || j < 0) throw new Error(`Stück nicht gefunden: ${a.slice(0, 40)}`);
  return s.slice(i + a.length, j);
};
/** Der Block `if (z) { … }` der Prüfung, ohne die Zeile `const z`. */
const Z_PRUEFUNG = between(ORIG, Z_START, RETURN_AKTION);
const WELLNESS_PRUEFUNG = W_START + between(ORIG, W_START, W_ENDE) + W_ENDE;
const POSTEN = "    for (const p of z.posten) {\n      const f = postenFehler(p);\n      if (f) return { ok: false, message: f };\n    }\n";
const BLUTUNG = "    const fehlt = blutungAngabeFehlt(z.menstruation, z.staerke, z.posten);\n    if (fehlt) return { ok: false, message: fehlt };\n";
const S_STAERKE = '      if (!inScale4(s.intensity))\n        return { ok: false, message: "Symptomstärke muss 1–4 sein." };\n';
const S_DAUER = '      if (!istDauer(s.dauer))\n        return { ok: false, message: "Unbekannte Dauerangabe." };\n';
const WELLNESS_GESCHRIEBEN = '    "Wellness schreiben"\n  );\n';

const A = (name, teil) => `A ${name}: ${teil}`;
const ABSAGE_OHNE_SCHREIBEN = (name) => [A(name, "kein Schreibzugriff, gelesen höchstens der Schalter"), A(name, "Welt unverändert"), A(name, "nichts neu geladen")];

/** [Name, Ersetzungen [alt, neu] (je genau einmal), Prüfungen, die rot werden müssen] */
const PROBEN = [
  ["Zyklusprüfung nach dem Schreiben der Wellness",
    [[Z_START + Z_PRUEFUNG, Z_START], [WELLNESS_GESCHRIEBEN, WELLNESS_GESCHRIEBEN + Z_PRUEFUNG.replace(/^\n/, "") + "\n"]],
    [...ABSAGE_OHNE_SCHREIBEN("Posten Anzahl 0"), ...ABSAGE_OHNE_SCHREIBEN("Blutung ohne Menge und Stärke"),
     ...ABSAGE_OHNE_SCHREIBEN("Symptomstärke 5"), ...ABSAGE_OHNE_SCHREIBEN("Dauer unbekannt")]],
  ["Tag aus der UTC-Uhr",
    [["  const today = heuteBerlin();\n", "  const today = new Date().toISOString().slice(0, 10);\n"]],
    ["C Winter 23:30 UTC (00:30 MEZ): Wellness und Zyklustag am Berliner Tag 2026-12-30",
     "C Sommer 22:30 UTC (00:30 MESZ): Wellness und Zyklustag am Berliner Tag 2026-07-16",
     "C Jahreswechsel 23:30 UTC: Wellness und Zyklustag am Berliner Tag 2027-01-01"]],
  ["Zyklus vor Wellness geprüft",
    [[WELLNESS_PRUEFUNG + "\n" + Z_START + Z_PRUEFUNG, Z_START + Z_PRUEFUNG + "\n" + WELLNESS_PRUEFUNG]],
    [A("Wellness ungültig und Zyklus ungültig", "Absage wörtlich"), A("Stimmung ungültig und Zyklus ungültig", "Absage wörtlich")]],
  ["Schalter nach der Prüfung der Eingabe",
    [[SCHALTER, ""], [Z_START + Z_PRUEFUNG, Z_START + Z_PRUEFUNG + SCHALTER]],
    [A("Schalter aus, Wellness und Zyklus ungültig", "Absage wörtlich"),
     A("Schalter aus, Wellness und Zyklus ungültig", "kein Schreibzugriff, gelesen höchstens der Schalter"),
     A("Schlaf 0", "kein Schreibzugriff, gelesen höchstens der Schalter")]],
  ["Rolle nach dem Schalter",
    [[ROLLE, ""], [SCHALTER, SCHALTER + ROLLE]],
    [A("Betreuerin mit ungültiger Wellness, Schalter aus", "Absage wörtlich"), A("Betreuerin", "kein Schreibzugriff, gelesen höchstens der Schalter")]],
  ["Blutungsangabe vor den Posten geprüft",
    [[POSTEN + BLUTUNG, BLUTUNG + POSTEN]],
    [A("ungültiger Posten und Blutung ohne Angabe", "Absage wörtlich")]],
  ["Posten nur bei Blutung geprüft",
    [["    for (const p of z.posten) {\n", "    for (const p of z.menstruation ? z.posten : []) {\n"]],
    [A("ungültiger Posten ohne Blutung", "Absage wörtlich"), ...ABSAGE_OHNE_SCHREIBEN("ungültiger Posten ohne Blutung")]],
  ["Dauer vor Symptomstärke geprüft",
    [[S_STAERKE + S_DAUER, S_DAUER + S_STAERKE]],
    [A("Symptom: Stärke und Dauer ungültig", "Absage wörtlich")]],
  ["Symptome nach allen anderen Symptomen geprüft (Quelle zuletzt)",
    [['      if (hatKey === hatCustom)\n        return { ok: false, message: "Ungültiges Symptom." };\n', ""],
     [S_DAUER, S_DAUER + '      if (hatKey === hatCustom)\n        return { ok: false, message: "Ungültiges Symptom." };\n']],
    [A("Symptom: beide Quellen und Stärke ungültig", "Absage wörtlich")]],
  ["ohne Zyklusteil ein Tag „keine Blutung“ erfunden",
    [[Z_START, "  const z = input.zyklus ?? { menstruation: false, staerke: null, posten: [], note: null, symptome: [] };\n"]],
    ["D zyklus null: keine Zyklustabelle angefasst, auch nicht gelesen", "D zyklus null: Zyklustabellen unverändert",
     "D zyklus fehlt: keine Zyklustabelle angefasst, auch nicht gelesen",
     "F Speichern ohne Zyklusteil nach einem Zyklustag: Zyklustabellen bleiben, Wellness neu"]],
  ["Stärke auch ohne Blutung geschrieben",
    [["            bleeding_intensity: z.menstruation ? z.staerke : null,\n", "            bleeding_intensity: z.staerke,\n"]],
    ["E ohne Blutung: Zyklustag mit menstruation false und Stärke null",
     "F drittes Speichern ohne Blutung: dieselbe Zeile, Stärke null, keine Symptome, keine Posten"]],
  ["Posten auch ohne Blutung geschrieben",
    [["    if (z.menstruation && z.posten.length > 0) {\n", "    if (z.posten.length > 0) {\n"]],
    ["E ohne Blutung: keine Mengenposten, Symptome geschrieben"]],
  ["Symptome angehängt statt ersetzt",
    [['    s.muss(\n      await supabase.from("cycle_checkin_symptoms").delete().eq("checkin_id", checkinId),\n      "alte Symptome entfernen"\n    );\n', ""]],
    ["F zweites Speichern: nur die neuen Symptome", "G alte Symptome entfernen scheitert: Meldung"]],
  ["Mengenposten angehängt statt ersetzt",
    [['    s.muss(\n      await supabase.from("cycle_bleeding_items").delete().eq("checkin_id", checkinId),\n      "alte Mengenangaben entfernen"\n    );\n', ""]],
    ["F zweites Speichern: nur die neuen Mengenposten",
     "F drittes Speichern ohne Blutung: dieselbe Zeile, Stärke null, keine Symptome, keine Posten",
     "G alte Mengenangaben entfernen scheitert: Meldung"]],
  ["Symptome ungeprüft geschrieben",
    [['      s.muss(\n        await supabase.from("cycle_checkin_symptoms").insert(', '      void (\n        await supabase.from("cycle_checkin_symptoms").insert(']],
    ["G Symptome schreiben scheitert: Meldung", "G alte Mengenangaben entfernen scheitert: Meldung"]],
  ["Wellness nicht im Teilprotokoll",
    [['  s.muss(\n    await supabase.from("wellness_entries").upsert(', '  s.lies(\n    await supabase.from("wellness_entries").upsert(']],
    ["G Zyklus-Check-in schreiben scheitert: Meldung", "G Zyklustag ohne Antwort: teilweise, Schritt unbekannt"]],
  ["ein Pfad nicht neu geladen",
    [['      revalidatePath("/training/zyklus");\n', ""]],
    ["B neu geladen: die drei Pfade", "D zyklus null: neu geladen: die drei Pfade", "G Wellness schreiben scheitert: trotzdem neu geladen"]],
  ["Neuladen nur nach Erfolg",
    [["    danach: () => {\n", "    nurNachErfolg: () => {\n"],
     ['  return schreibAktion("saveTagescheckin", (s) => checkinSchreiben(s, me.id, w, z), {\n',
      '  const r = await schreibAktion("saveTagescheckin", (s) => checkinSchreiben(s, me.id, w, z), {\n'],
     ['      revalidatePath("/training/zyklus");\n    },\n  });\n',
      '      revalidatePath("/training/zyklus");\n    },\n  } as never);\n  if (r.ok) { revalidatePath("/training"); revalidatePath("/training/wellness"); revalidatePath("/training/zyklus"); }\n  return r;\n']],
    ["G Wellness schreiben scheitert: trotzdem neu geladen", "G Mengenangaben schreiben scheitert: trotzdem neu geladen",
     "G ohne Zyklusteil, Wellness scheitert: Welt unverändert, neu geladen"]],
  ["updated_at nicht gesetzt",
    [["            updated_at: new Date().toISOString(),\n", ""]],
    ["B Zyklustag: genau eine Zeile für heute, Stärke null ohne Angabe, Notiz getrimmt, updated_at aus der Uhr",
     "C Winter 22:30 UTC (23:30 MEZ): updated_at ist der Zeitpunkt"]],
  ["Wellness-Notiz ungetrimmt",
    [["        note: w.note?.trim() || null,\n", "        note: w.note || null,\n"]],
    ["B Wellness: genau eine Zeile für heute, Summe, Notiz getrimmt",
     "B Stärke statt Posten: Wellness mit Stimmung null und Notiz null"]],
  ["Zyklusnotiz ungetrimmt",
    [["            note: z.note?.trim() || null,\n", "            note: z.note ?? null,\n"]],
    ["B Zyklustag: genau eine Zeile für heute, Stärke null ohne Angabe, Notiz getrimmt, updated_at aus der Uhr",
     "B Stärke statt Posten: Zyklustag mit Stärke 3, Notiz null"]],
  ["Summe mit Stimmung",
    [["        total: wellnessTotal({\n", "        total: (w.mood ?? 0) + wellnessTotal({\n"]],
    ["B Wellness: genau eine Zeile für heute, Summe, Notiz getrimmt"]],
  ["Zyklusteil nur für Weibliche angenommen (H gilt: heute angenommen)",
    [[ROLLE, ROLLE + '  if (input.zyklus && me.gender !== "female") return { ok: false, message: "Nicht verfügbar." };\n']],
    ["H Spieler mit Zyklusteil: angenommen und geschrieben"]],
];

const zeilen = [];
const out = (s) => { zeilen.push(s); console.log(s); };
let probleme = 0;

function laufe(datei) {
  const r = spawnSync(process.execPath, [TEST], { cwd: wt, encoding: "utf8", env: { ...process.env, TAGES_AKTIONEN_DATEI: datei } });
  const text = `${r.stdout ?? ""}${r.stderr ?? ""}`;
  const rot = text.split("\n").filter((l) => l.startsWith("FAIL ")).map((l) => l.slice(5));
  const letzte = text.trim().split("\n").at(-1);
  return { status: r.status, rot, letzte };
}

// Unveränderte Kopie: muss grün sein.
{
  const datei = join(ORDNER, "00-unveraendert.ts");
  writeFileSync(datei, ORIG);
  const x = laufe(datei);
  const ok = x.status === 0 && x.rot.length === 0;
  if (!ok) probleme++;
  out(`${ok ? "ok " : "!! "} 00 unverändert: Ausgang ${x.status}, rot ${x.rot.length} – ${x.letzte}`);
}

PROBEN.forEach(([name, ersetzungen, muessenRot], i) => {
  const nr = String(i + 1).padStart(2, "0");
  let text = ORIG;
  for (const [alt, neu] of ersetzungen) {
    if (text.split(alt).length !== 2) {
      probleme++;
      out(`!!  ${nr} ${name}: Anker nicht genau einmal: ${JSON.stringify(alt.slice(0, 60))}`);
      return;
    }
    text = text.replace(alt, () => neu);
  }
  const slug = name.toLowerCase().replace(/[^a-z0-9äöüß]+/g, "-").replace(/^-|-$/g, "").slice(0, 50);
  const datei = join(ORDNER, `${nr}-${slug}.ts`);
  writeFileSync(datei, text);
  const x = laufe(datei);
  const fehlt = muessenRot.filter((l) => !x.rot.includes(l));
  const ok = x.status === 1 && fehlt.length === 0;
  if (!ok) probleme++;
  out(`${ok ? "ok " : "!! "} ${nr} ${name}: Ausgang ${x.status}, rot ${x.rot.length} – ${x.letzte}`);
  for (const l of muessenRot) out(`      ${x.rot.includes(l) ? "rot   " : "GRÜN! "} ${l}`);
  const sonst = x.rot.filter((l) => !muessenRot.includes(l));
  if (sonst.length) out(`      ausserdem rot (${sonst.length}): ${sonst.join(" | ")}`);
});

out(probleme === 0 ? `ALLE ${PROBEN.length} Gegenproben rot an den genannten Prüfungen, unveränderte Kopie grün` : `${probleme} Gegenproben NICHT wie erwartet`);
writeFileSync(join(hier, "gegenproben-ergebnis.txt"), zeilen.join("\n") + "\n");
process.exit(probleme === 0 ? 0 : 1);
