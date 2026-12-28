// Einordnungstabelle aller Fremdschluessel auf profiles (Katalog lokal, nach 0167) gegen loeschregeln.mjs.
import { execFileSync } from "node:child_process";
const { CASCADE, SET_NULL, HALTEN } = await import("/Users/lukaslue/orca/workspaces/athlenergy/ath-j84/scripts/sicherheit/loeschregeln.mjs");
const aus = execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-AtX"], { input: `select c.conrelid::regclass::text || '.' || a.attname || '|' || c.confdeltype::text || '|' || c.condeferred
from pg_constraint c join pg_attribute a on a.attrelid = c.conrelid and a.attnum = c.conkey[1]
where c.contype = 'f' and c.confrelid = 'public.profiles'::regclass order by 1;` }).toString().trim().split("\n");
const R = { c: "cascade", a: "no action", n: "set null" };
const zeilen = aus.map((z) => { const [k, r, d] = z.split("|"); return { k, r: R[r] ?? r, d: d === "t" || d === "true" }; }); // boolean || text ergibt 'true' (erster Lauf: 5 Scheinabweichungen)
const gruppe = (v) => CASCADE.has(v.k) ? `cascade, ${CASCADE.get(v.k).split(":")[0]}` : SET_NULL.has(v.k) ? "set null" : HALTEN.has(v.k) ? "no action, aufgeschoben (neu, 0167)" : v.r === "no action" ? "no action, sofort (wie bisher)" : "NICHT EINGEORDNET";
const gr = new Map();
for (const v of zeilen) { const g = gruppe(v); if (!gr.has(g)) gr.set(g, []); gr.get(g).push(v); }
console.log(`| Einordnung | Anzahl | Spalten |\n|---|---|---|`);
for (const [g, l] of gr) console.log(`| ${g} | ${l.length} | ${l.map((v) => `\`${v.k}\``).join(", ")} |`);
console.log(`\nSumme ${zeilen.length}`);
// Kontrolle: Regel im Katalog passt zur Gruppe
const falsch = zeilen.filter((v) => (CASCADE.has(v.k) && v.r !== "cascade") || (SET_NULL.has(v.k) && v.r !== "set null") || (HALTEN.has(v.k) && !(v.r === "no action" && v.d)));
console.log(`Abweichungen Katalog/Liste: ${falsch.length}`);
console.log("\nGruende (cascade):");
for (const [k, g] of CASCADE) console.log(`- \`${k}\`: ${g}`);
for (const [k, g] of SET_NULL) console.log(`- \`${k}\` (set null): ${g}`);
