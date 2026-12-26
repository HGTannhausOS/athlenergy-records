// Probe fuer critical-1 (ath-pz7.13). Schreibt nichts: Die Variante von
// src/lib/auth.ts existiert nur im Speicher (Dateisystem-Huelle um zaehle.mjs).
// Frage: Was meldet die Ratsche fuer ALLE Seiten, wenn das Profil hinter
// `const ladeProfil = cache(async …)` in derselben Datei geladen wird?
import { readdirSync, statSync } from "node:fs";
import { join, relative, resolve } from "node:path";
const WT = process.argv[2];
const { analysiereSeite, echtesDateisystem, route } = await import(`${WT}/scripts/ladezeit/zaehle.mjs`);

const echt = echtesDateisystem(WT);
const AUTH = resolve(WT, "src/lib/auth.ts");
const alt = echt.lesen(AUTH);
const ALT_ABFRAGE = `await supabase
    .from("profiles")
    .select("*, teams(name, access_until, clubs(access_until))")
    .eq("id", userId)
    .single();`;
if (!alt.includes(ALT_ABFRAGE)) { console.log("FAIL: Abfragetext in auth.ts nicht gefunden"); process.exit(1); }
const neu =
  `import { cache } from "react";\n` +
  alt.replace(ALT_ABFRAGE, `await ladeProfil(supabase, userId);`) +
  `\nconst ladeProfil = cache(async (supabase: any, userId: string) => supabase.from("profiles").select("*, teams(name, access_until, clubs(access_until))").eq("id", userId).single());\n`;

function seiten(dir) {
  const aus = [];
  for (const n of readdirSync(dir)) {
    const p = join(dir, n);
    if (statSync(p).isDirectory()) aus.push(...seiten(p));
    else if (n === "page.tsx") aus.push(p);
  }
  return aus;
}
const appDir = resolve(WT, "src/app");
function zaehle(fs) {
  const ist = {};
  for (const p of seiten(appDir)) {
    const a = analysiereSeite(fs, p);
    if (a) ist[route(relative(appDir, p))] = a;
  }
  return ist;
}
const vorher = zaehle(echt);
// eigene Wurzel, damit der Quelltext-Speicher in zaehle.mjs (Schluessel root::pfad) nicht greift
const fsNeu = { root: WT + "/.", lesen: (p) => (resolve(p) === AUTH ? neu : echt.lesen(p)) };
// root muss fuer aufloesen() derselbe Ordner sein; resolve(WT + "/.", "src") == resolve(WT, "src")
const nachher = zaehle(fsNeu);
let seitenWeniger = 0, rundenWeniger = 0, abfragenWeniger = 0;
for (const s of Object.keys(vorher)) {
  const dr = vorher[s].runden - nachher[s].runden;
  const da = vorher[s].abfragen - nachher[s].abfragen;
  if (dr || da) seitenWeniger++;
  rundenWeniger += dr;
  abfragenWeniger += da;
}
const sum = (o, k) => Object.values(o).reduce((s, x) => s + x[k], 0);
console.log(`Seiten: ${Object.keys(vorher).length}`);
console.log(`vorher: ${sum(vorher, "runden")} Runden, ${sum(vorher, "abfragen")} Abfragen`);
console.log(`nachher (cache in auth.ts): ${sum(nachher, "runden")} Runden, ${sum(nachher, "abfragen")} Abfragen`);
console.log(`Seiten mit anderer Zahl: ${seitenWeniger}; Runden weniger: ${rundenWeniger}; Abfragen weniger: ${abfragenWeniger}`);
console.log("Beispiel /admin/monitoring", JSON.stringify(vorher["/admin/monitoring"]), "->", JSON.stringify(nachher["/admin/monitoring"]));
