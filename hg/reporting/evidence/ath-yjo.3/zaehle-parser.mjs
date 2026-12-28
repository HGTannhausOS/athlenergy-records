// ath-yjo.3 storage: laedt die Lesefunktionen aus scripts/test-migrations.mjs
// (Text zwischen den Markern, ohne Selbsttest und Lauf) und zaehlt, was sie
// in den Migrationen sehen. Aendert nichts.
// Aufruf: node zaehle-parser.mjs <repo-root>
import { readFileSync, readdirSync } from "node:fs";
import { join } from "node:path";

const root = process.argv[2];
const text = readFileSync(join(root, "scripts/test-migrations.mjs"), "utf8");
const a = text.indexOf("const nurCode = ");
const b = text.indexOf("\n// 1. Klammern");
const c = text.indexOf("const EXEMPT = new Map");
const d = text.indexOf("// Selbsttest mit heiler und kaputter Fassung, bei jedem Lauf, wie Abschnitt 4");
const quelle = text.slice(a, text.lastIndexOf("\n", b)) + "\n" + text.slice(c, d)
  + "\nreturn { leseDatei, pruefeFunktionen, argTypen, EXEMPT, HILFSFUNKTIONEN };";
const { leseDatei, pruefeFunktionen } = new Function(quelle)();

const dir = join(root, "supabase/migrations");
const files = readdirSync(dir).filter((f) => f.endsWith(".sql")).sort();
const gelesen = files.map((f) => leseDatei(f, readFileSync(join(dir, f), "utf8")));
const fn = gelesen.flatMap((g) => g.funktionen);
const an = gelesen.flatMap((g) => g.anweisungen);
const definer = fn.filter((x) => /\bsecurity\s+definer\b/i.test(x.klauseln));
console.log(`Funktionsanlagen: ${fn.length}; security definer: ${definer.length}; Lesefehler: ${gelesen.flatMap((g) => g.fehler).length}`);
console.log(`ohne search_path (definer): ${definer.filter((x) => !/\bset\s+search_path\s*=\s*public\b/i.test(x.klauseln)).length}`);
console.log(`Anweisungen: grant ${an.filter((x) => x.art === "grant").length}, revoke ${an.filter((x) => x.art === "revoke").length}, drop ${an.filter((x) => x.art === "drop").length}`);
console.log(`drop: ${an.filter((x) => x.art === "drop").map((x) => `${x.f}: ${x.text}`).join(" | ")}`);
console.log(`revoke/grant ohne Funktionsziel (Tabellen u. a.): ${an.filter((x) => x.art !== "drop" && x.ziele.length === 0).length}`);
console.log(`revoke auf alle Funktionen: ${an.filter((x) => x.ziele.some((z) => z.alle)).map((x) => `${x.f}: ${x.text}`).join(" | ")}`);
const signaturen = new Map();
for (const x of fn) signaturen.set(x.name, new Set([...(signaturen.get(x.name) ?? []), x.typen]));
console.log(`Namen mit mehr als einer Argumentliste: ${[...signaturen].filter(([, v]) => v.size > 1).map(([k, v]) => `${k}: ${[...v].join(" / ")}`).join("; ") || "keine"}`);
// Grants, deren Schluessel keine angelegte Funktion trifft (Typen falsch gelesen?)
const keys = new Set(fn.map((x) => `${x.name}(${x.typen})`));
const namen = new Set(fn.map((x) => x.name));
const daneben = an.filter((x) => x.art !== "drop").flatMap((x) => x.ziele.filter((z) => !z.alle && namen.has(z.name) && z.typen != null && !keys.has(`${z.name}(${z.typen})`)).map((z) => `${x.f}: ${z.name}(${z.typen})`));
console.log(`grant/revoke mit Typen, die keine Anlage tragen: ${daneben.join(" | ") || "keine"}`);
const app = ["athlet_uebung_saetze", "athlet_gps_tag", "block_week_cells", "exercise_in_use", "set_player_position", "setze_tageswerte_einrichtung", "set_player_meta", "athlet_belastung", "athlet_uebungen", "analytics_attendance", "analytics_focus_e1rm", "analytics_exercise_intro", "analytics_exercise_series", "analytics_load_buckets", "analytics_player_load", "analytics_player_buckets"];
for (const n of app) console.log(`  App ruft ${n}: Anlagen ${fn.filter((x) => x.name === n).map((x) => `${x.f.slice(0, 4)}(${x.typen})`).join(", ")}`);
console.log(`Gesamtpruefung: ${pruefeFunktionen(files.map((f) => ({ f, s: readFileSync(join(dir, f), "utf8") })), (n) => app.includes(n)).length} Meldungen`);
