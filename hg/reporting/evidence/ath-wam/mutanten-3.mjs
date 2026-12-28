// Mutanten (ath-wam backend 3) auf der KOPIE kopie3 im Scratch-Ordner, nie im
// Arbeitsbaum. Je Mutante: Ersetzungen, die je genau einmal greifen muessen,
// ein Lauf von kopie3/scripts/test-zugang-gesperrt.mjs, Datei zurueck.
// N1–N8: woertlich aus critical mutanten-r2.mjs. N1b/N1c/N4b/N5b/N6b: weitere
// Formen derselben Achsen. M*/A*/L*: die 19 Mutanten aus backend 2
// (mutanten-2.mjs), unveraendert.
// Aufruf: node mutanten-3.mjs   (aus dem Arbeitsbaum, damit npx tsc dort liegt)
import { readFileSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

const K = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-wam/backend/kopie3";

// critical Runde 2 (ohne Zeilenende, wie dort)
const SP = '  if (kontoGesperrt(p)) redirect("/expired");';
const NICK = '  if (lesen === "gesperrt" || (eigen.data != null && kontoGesperrt(eigen.data)))';
const PW = '  if (lesen === "gesperrt" || (profile != null && kontoGesperrt(profile))) {';
// backend 2 (mit Zeilenende)
const SPERRE = SP + "\n";
const RET = "  return { profil: p, mannschaft: team?.name ?? null };\n";
const PW_BLOCK = PW + '\n    return { ok: false, message: "Dein Zugang ist abgelaufen oder gesperrt. Nichts geändert." };\n  }\n';

const M = [
  // --- critical Runde 2 ---
  ["N1  auth.ts: Sperre mehrzeilig nur fuer player", "src/lib/auth.ts", [[SP, '  if (p.role === "player") {\n' + SP + "\n  }"]]],
  ["N2  auth.ts: einzeiliges fruehes return vor der Sperre", "src/lib/auth.ts", [[SP, '  if (p.role === "admin") return { profil: p, mannschaft: null };\n' + SP]]],
  ["N3  auth.ts: mehrzeiliges fruehes return vor der Sperre (Gegenprobe)", "src/lib/auth.ts", [[SP, '  if (p.role === "admin") {\n    return { profil: p, mannschaft: null };\n  }\n' + SP]]],
  ["N4  setNickname: Abbruch nur unter Bedingung", "src/app/nickname/actions.ts", [[NICK, '  if (input.startsWith("#"))' + NICK]]],
  ["N5  setNickname: Schreiben mit Nutzer-Client vor dem Abbruch", "src/app/nickname/actions.ts", [["  const lesen = eigenesProfil(eigen);\n", '  const lesen = eigenesProfil(eigen);\n  await supabase.from("profiles").update({ must_set_nickname: false }).eq("id", user.id);\n']]],
  ["N6  setOwnUsername: Abbruch nur unter Bedingung", "src/app/change-password/actions.ts", [[PW, '  if (newUsername.startsWith("#"))' + PW.replace(" {", "") + " {"]]],
  ["N7  setOwnUsername: zweite Antwort als !profile.active", "src/app/change-password/actions.ts", [["(profile != null && kontoGesperrt(profile))", "(profile != null && !profile.active)"]]],
  ["N8  neue Stelle in src mit zweiter Antwort `!p.active`", "src/app/page.tsx", [["export default async function", 'function istGesperrt(p: { active: boolean }) { return !p.active; }\nvoid istGesperrt;\nexport default async function']]],
  // --- weitere Formen (backend 3) ---
  ["N1b auth.ts: Sperre unter if ohne Klammern, gleiche Einrueckung", "src/lib/auth.ts", [[SP, '  if (p.role === "player")\n' + SP]]],
  ["N1c auth.ts: Sperre in Klammern, sauber eingerueckt", "src/lib/auth.ts", [[SP, '  if (p.role === "player") {\n  ' + SP + "\n  }"]]],
  ["N4b setNickname: Abbruch unter if ohne Klammern in der Zeile davor", "src/app/nickname/actions.ts", [[NICK, '  if (input.startsWith("#"))\n' + NICK]]],
  ["N5b setOwnUsername: upsert mit Nutzer-Client vor dem Abbruch", "src/app/change-password/actions.ts", [["  const lesen = eigenesProfil(eigen);\n", '  const lesen = eigenesProfil(eigen);\n  await supabase.from("profiles").upsert({ id: user.id });\n']]],
  ["N6b setOwnUsername: Abbruch in einem eingerueckten Block", "src/app/change-password/actions.ts", [[PW_BLOCK, '  if (newUsername.startsWith("#")) {\n  ' + PW_BLOCK.replace(/\n/g, "\n  ").trimEnd() + "\n  }\n"]]],
  // --- backend 2: requireUser ---
  ["M1  auth.ts: Sperre der App entfernt", "src/lib/auth.ts", [[SPERRE, ""]]],
  ["M1b auth.ts: Sperre vor dem keine-zeile-Ausgang", "src/lib/auth.ts", [[SPERRE, ""], ['  if (lesen === "keine-zeile") redirect("/login");\n', SPERRE + '  if (lesen === "keine-zeile") redirect("/login");\n']]],
  ["M1c auth.ts: Sperre nach dem return", "src/lib/auth.ts", [[SPERRE, ""], [RET, RET + SPERRE]]],
  ["M1d auth.ts: Sperre nach der Passwort-Weiterleitung", "src/lib/auth.ts", [[SPERRE, ""], ['  if (p.must_change_password) redirect("/change-password");\n', '  if (p.must_change_password) redirect("/change-password");\n' + SPERRE]]],
  ["M1e auth.ts: Sperre in requireManager statt requireUserMitMannschaft", "src/lib/auth.ts", [[SPERRE, ""], ["  const profile = await requireUser();\n  if (!(MANAGER_ROLES", "  const profile = await requireUser();\n  const p = profile;\n" + SPERRE + "  if (!(MANAGER_ROLES"]]],
  ["M1f auth.ts: alte zweite Antwort p.active === false", "src/lib/auth.ts", [[SPERRE, '  if (p.active === false) redirect("/expired");\n']]],
  ["M1g auth.ts: Sperre unter falscher Bedingung", "src/lib/auth.ts", [[SPERRE, '  if (p.role === "player") if (kontoGesperrt(p)) redirect("/expired");\n']]],
  // --- backend 2: Server-Aktionen ---
  ["A1  setNickname: App-Sperre entfernt", "src/app/nickname/actions.ts", [[' || (eigen.data != null && kontoGesperrt(eigen.data))', ""]]],
  ["A2  setNickname: Dienstschluessel vor der Pruefung", "src/app/nickname/actions.ts", [['  if (!user) return { ok: false, message: "Nicht angemeldet." };\n', '  if (!user) return { ok: false, message: "Nicht angemeldet." };\n  const vorab = createAdminClient(); void vorab;\n']]],
  ["A3  setOwnUsername: alte zweite Antwort profile?.active === false", "src/app/change-password/actions.ts", [["(profile != null && kontoGesperrt(profile))", "profile?.active === false"]]],
  ["A4  setOwnUsername: Dienstschluessel vor der Pruefung", "src/app/change-password/actions.ts", [['  if (!user) return { ok: false, message: "Nicht angemeldet." };\n', '  if (!user) return { ok: false, message: "Nicht angemeldet." };\n  const vorab = createAdminClient(); void vorab;\n']]],
  ["A5  setNickname: liest active nicht mit", "src/app/nickname/actions.ts", [['.select("id, active")', '.select("id")']]],
  // --- backend 2: throwOnError / head ---
  ["M4  auth.ts: .single().throwOnError()", "src/lib/auth.ts", [["    .single();\n", "    .single().throwOnError();\n"]]],
  ["M4b page.tsx: .single().throwOnError()", "src/app/page.tsx", [["    .single();\n", "    .single().throwOnError();\n"]]],
  ["M4c page.tsx: head: true", "src/app/page.tsx", [['.select("role, active, must_change_password, consent_accepted_at")', '.select("role, active, must_change_password, consent_accepted_at", { head: true })']]],
  ["M4d auth.ts: throwOnError in einer Variablen davor", "src/lib/auth.ts", [['  const antwort = await supabase\n    .from("profiles")\n', '  const basis = supabase.from("profiles").throwOnError();\n  const antwort = await basis\n']]],
  ["M4e setNickname: .maybeSingle().throwOnError()", "src/app/nickname/actions.ts", [['.eq("id", user.id).maybeSingle();', '.eq("id", user.id).maybeSingle().throwOnError();']]],
  // --- backend 2: Bibliothek ---
  ["L1  kontoGesperrt sagt immer nein", "src/lib/auth/zugangGesperrt.ts", [["  return konto.active === false;\n", "  return false && konto.active === false;\n"]]],
  ["L2  kontoGesperrt: fehlender Wert sperrt", "src/lib/auth/zugangGesperrt.ts", [["  return konto.active === false;\n", "  return konto.active !== true;\n"]]],
];

function lauf() {
  const r = spawnSync("node", [join(K, "scripts/test-zugang-gesperrt.mjs")], { encoding: "utf8", timeout: 120000 });
  const zeilen = `${r.stdout}${r.stderr}`.split("\n").filter(Boolean);
  return { code: r.status, zeilen };
}

const nur = process.argv[2];
const aus = lauf();
console.log(`Ausgang (Kopie unveraendert): exit ${aus.code}, ${aus.zeilen.at(-1)}`);
if (aus.code !== 0) process.exit(1);
let ueberlebt = 0, rot = 0;
for (const [name, datei, ersetzungen] of M) {
  if (nur && !name.startsWith(nur)) continue;
  const pfad = join(K, datei);
  const orig = readFileSync(pfad, "utf8");
  let t = orig;
  for (const [von, nach] of ersetzungen) {
    const n = t.split(von).length - 1;
    if (n !== 1) { console.log(`${name}: Ersetzung greift ${n}-mal – Mutante ungueltig`); process.exitCode = 1; t = null; break; }
    t = t.replace(von, () => nach);
  }
  if (t == null) continue;
  writeFileSync(pfad, t);
  try {
    const r = lauf();
    const fails = r.zeilen.filter((z) => z.startsWith("FAIL"));
    console.log(`\n${name}: exit ${r.code}, ${r.code === 0 ? "UEBERLEBT" : "rot"} – ${r.zeilen.at(-1)}`);
    for (const z of fails) console.log(`    ${z}`);
    if (r.code === 0) { ueberlebt++; process.exitCode = 1; } else rot++;
  } finally {
    writeFileSync(pfad, orig);
  }
}
const ende = lauf();
console.log(`\nrot ${rot}, ueberlebt ${ueberlebt}`);
console.log(`Kopie zurueckgesetzt: exit ${ende.code}, ${ende.zeilen.at(-1)}`);
