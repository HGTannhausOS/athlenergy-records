// Planpruefung ath-yjo.2, critical: liest die Migrationen (nur lesen) und
// zaehlt, was die geplanten Regeln in scripts/test-migrations.mjs treffen wuerden.
// Aufruf: node analyse-funktionen.mjs <repo-root>
import { readFileSync, readdirSync } from "node:fs";
import { join } from "node:path";

const root = process.argv[2];
const dir = join(root, "supabase/migrations");
const files = readdirSync(dir).filter((f) => f.endsWith(".sql")).sort();
const ohneKommentar = (s) => s.replace(/--[^\n]*/g, "").replace(/\/\*[\s\S]*?\*\//g, "");

const funktionen = []; // {f, name, args, definer, spNachRumpf, defNachRumpf, quote, rumpfPruef, blockPruef}
const PRUEF = /can_view_player|can_coach_player|can_manage_player|can_treat_player|can_plan_team|can_enter_player|coaches_team|is_strict_admin|is_admin/;

for (const f of files) {
  const s = ohneKommentar(readFileSync(join(dir, f), "utf8"));
  const re = /create\s+(?:or\s+replace\s+)?function\s+(?:public\.)?"?(\w+)"?\s*\(/gi;
  let m;
  while ((m = re.exec(s)) !== null) {
    const name = m[1];
    const start = m.index;
    // Argumentliste bis zur passenden Klammer
    let i = re.lastIndex, tiefe = 1;
    while (i < s.length && tiefe > 0) { if (s[i] === "(") tiefe++; else if (s[i] === ")") tiefe--; i++; }
    const args = s.slice(re.lastIndex, i - 1).replace(/\s+/g, " ").trim();
    // erstes Dollar-Zitat nach dem Kopf
    const q = /\$(\w*)\$/g; q.lastIndex = i;
    const qm = q.exec(s);
    let kopf, rumpf, nach, quote = null;
    if (!qm) { kopf = s.slice(i, s.indexOf(";", i)); rumpf = ""; nach = ""; }
    else {
      quote = qm[0];
      kopf = s.slice(i, qm.index);
      const ende = s.indexOf(quote, qm.index + quote.length);
      rumpf = s.slice(qm.index + quote.length, ende);
      const semi = s.indexOf(";", ende + quote.length);
      nach = s.slice(ende + quote.length, semi < 0 ? undefined : semi);
    }
    // heutiger Block wie test-migrations: bis zur naechsten create or replace function
    const naechste = s.slice(start + 10).search(/create or replace function/);
    const block = naechste < 0 ? s.slice(start) : s.slice(start, start + 10 + naechste);
    const ohneNamen = (x) => x.replace(new RegExp(`\\b${name}\\b`, "g"), "");
    funktionen.push({
      f, name, args,
      quote,
      definerKopf: /security\s+definer/i.test(kopf),
      definerNach: /security\s+definer/i.test(nach),
      spKopf: /set\s+search_path/i.test(kopf),
      spNach: /set\s+search_path/i.test(nach),
      definerBlockHeute: /security definer/.test(block),
      pruefRumpf: PRUEF.test(ohneNamen(rumpf)),
      pruefBlockHeute: PRUEF.test(ohneNamen(block)),
      trigger: /returns\s+trigger/i.test(kopf),
    });
  }
}

const out = [];
out.push(`Funktionsanlagen: ${funktionen.length} in ${files.length} Dateien`);
out.push(`Dollar-Zitate mit Marke (nicht $$): ${funktionen.filter((x) => x.quote && x.quote !== "$$").map((x) => `${x.f}:${x.name} ${x.quote}`).join(", ") || "keine"}`);
out.push(`ohne Dollar-Zitat (Rumpf als Zeichenkette?): ${funktionen.filter((x) => !x.quote).map((x) => `${x.f}:${x.name}`).join(", ") || "keine"}`);
out.push(`security definer HINTER dem Rumpf: ${funktionen.filter((x) => x.definerNach).map((x) => `${x.f}:${x.name}`).join(", ") || "keine"}`);
out.push(`search_path HINTER dem Rumpf: ${funktionen.filter((x) => x.spNach).map((x) => `${x.f}:${x.name}`).join(", ") || "keine"}`);
const definer = funktionen.filter((x) => x.definerKopf || x.definerNach);
out.push(`security definer gesamt: ${definer.length}`);
out.push(`heute als definer erkannt, obwohl nicht definer (Block reicht weiter): ${funktionen.filter((x) => x.definerBlockHeute && !(x.definerKopf || x.definerNach)).map((x) => `${x.f}:${x.name}`).join(", ") || "keine"}`);
const muster = definer.filter((x) => /^(can_|is_|coaches_)/.test(x.name));
out.push(`definer mit Namensmuster can_/is_/coaches_ (heute uebersprungen): ${[...new Set(muster.map((x) => x.name))].join(", ")}`);
out.push(`  davon ohne search_path: ${muster.filter((x) => !(x.spKopf || x.spNach)).map((x) => `${x.f}:${x.name}`).join(", ") || "keine"}`);
out.push(`  davon ohne Pruefname im Rumpf: ${muster.filter((x) => !x.pruefRumpf).map((x) => `${x.f}:${x.name}`).join(", ") || "keine"}`);
const EXEMPT = ["current_team", "eigene_plaene", "lesbare_spieler_kraft", "cycle_can_see", "handle_new_user", "are_friends", "vbg_purge_consent_proof", "cycle_freigaben_aufraeumen"];
const neuRot = definer.filter((x) => !/^(can_|is_|coaches_)/.test(x.name) && !EXEMPT.includes(x.name) && x.pruefBlockHeute && !x.pruefRumpf);
out.push(`heute gruen nur dank Pruefname HINTER dem Rumpf (wird mit Rumpfgrenze rot): ${neuRot.map((x) => `${x.f}:${x.name}`).join(", ") || "keine"}`);
// Signaturen je Name
const sig = new Map();
for (const x of funktionen) { const k = x.name; if (!sig.has(k)) sig.set(k, new Set()); sig.get(k).add(x.args.replace(/\b(p_\w+|\w+)\s+(?=(uuid|text|date|int|integer|boolean|numeric|timestamptz|uuid\[\]|int\[\]|text\[\]|smallint|bigint|jsonb)\b)/gi, "")); }
out.push(`Namen mit mehr als einer Argumentliste (Ueberladung oder geaenderte Signatur):`);
for (const [k, v] of sig) if (v.size > 1) out.push(`  ${k}: ${[...v].map((a) => `(${a})`).join(" | ")} — Dateien ${funktionen.filter((x) => x.name === k).map((x) => x.f.slice(0, 4)).join(", ")}`);
console.log(out.join("\n"));
