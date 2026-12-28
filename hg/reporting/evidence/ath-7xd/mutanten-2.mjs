// Mutanten (ath-7xd backend 2) auf der KOPIE kopie/ im Scratch-Ordner, nie im
// Arbeitsbaum. Je Mutante: Ersetzungen, die je genau einmal greifen muessen
// (oder neue Dateien), Lauf der Testskripte der Kopie, Datei(en) zurueck.
// Vorhersage `rot`: Teile von FAIL-Zeilen, die erscheinen MUESSEN (je Skript).
// Geschrieben vor dem ersten Lauf. Eine Mutante gilt als getoetet, wenn ein
// Skript mit Ausgang != 0 endet UND jede vorhergesagte Zeile erscheint.
//
// W*/S*: neu in ath-7xd. N*/M*/A*/L*: die Mutanten aus ath-wam
// (records evidence/ath-wam/mutanten-3.mjs) in ihrer neuen Form.
// Aufruf: node mutanten-2.mjs [Praefix]
import { existsSync, readFileSync, unlinkSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

const K = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-7xd/backend/kopie";

const SP = '  if (kontoGesperrt({ ...p, teams: teamEmbed }, heuteBerlin())) redirect("/expired");';
const NICK = '  if (lesen === "gesperrt" || (eigen.data != null && kontoGesperrt(eigen.data, heuteBerlin())))';
const PW = '  if (lesen === "gesperrt" || (profile != null && kontoGesperrt(profile, heuteBerlin()))) {';
const SPERRE = SP + "\n";
const RET = "  return { profil: p, mannschaft: team?.name ?? null };\n";
const PW_BLOCK = PW + '\n    return { ok: false, message: "Dein Zugang ist abgelaufen oder gesperrt. Nichts geändert." };\n  }\n';
const AUTH = "src/lib/auth.ts", NICKF = "src/app/nickname/actions.ts", PWF = "src/app/change-password/actions.ts", LIB = "src/lib/auth/zugangGesperrt.ts", PAGE = "src/app/page.tsx";
const RUECK = "  return konto.active === false || zugangAbgelaufen({ ...fristAusProfil(konto), heute });\n";

// Labels (Teile der FAIL-Zeilen)
const G = "gesperrt", F = "frist";
const SPERRE_EINE = `${AUTH}: genau eine Zeile „if (kontoGesperrt({ ...p, teams: teamEmbed }, heuteBerlin())) redirect("/expired");“`;
const ARG = (rel) => `${rel}: zweites Argument ist woertlich heuteBerlin()`;
const ABBRUCH = (rel) => `${rel}: gesperrt (Datenbank) oder kontoGesperrt (App) → Abbruch`;

// Eine ausgedachte 0169 / 0170 (nur Form, kein echtes SQL der Aufgabe).
const fn = (rumpf, marke = "") => `create or replace function public.zugang_pruefen()\nreturns void\nlanguage plpgsql\nstable\nsecurity definer\nset search_path = public\nas $${marke}$\nbegin\n${rumpf}\nend\n$${marke}$;\n`;
const BEIDE = "  if exists (select 1 from public.profiles where id = auth.uid() and active = false) then\n    raise sqlstate 'PT403' using message = 'Konto deaktiviert';\n  end if;\n  if public.zugang_frist_vorbei() then\n    raise sqlstate 'PT403' using message = 'Zugang abgelaufen';\n  end if;";
const M169 = "supabase/migrations/0169_ausgedacht.sql", M170 = "supabase/migrations/0170_ausgedacht.sql";

const M = [
  // --- ath-wam, critical Runde 2 ---
  ["N1  auth.ts: Sperre mehrzeilig nur fuer player", [[AUTH, SP, '  if (p.role === "player") {\n' + SP + "\n  }"]], { [G]: ["Sperre der App auf Klammertiefe 1"] }],
  ["N2  auth.ts: einzeiliges fruehes return vor der Sperre", [[AUTH, SP, '  if (p.role === "admin") return { profil: p, mannschaft: null };\n' + SP]], { [G]: ["kein return vor der Sperre der App"] }],
  ["N3  auth.ts: mehrzeiliges fruehes return vor der Sperre", [[AUTH, SP, '  if (p.role === "admin") {\n    return { profil: p, mannschaft: null };\n  }\n' + SP]], { [G]: ["kein return vor der Sperre der App"] }],
  ["N4  setNickname: Abbruch nur unter Bedingung", [[NICKF, NICK, '  if (input.startsWith("#"))' + NICK]], { [G]: [ABBRUCH(NICKF)] }],
  ["N5  setNickname: Schreiben mit Nutzer-Client vor dem Abbruch", [[NICKF, "  const lesen = eigenesProfil(eigen);\n", '  const lesen = eigenesProfil(eigen);\n  await supabase.from("profiles").update({ must_set_nickname: false }).eq("id", user.id);\n']], { [G]: ["vor dem Abbruch bei gesperrt kein Schreiben"] }],
  ["N6  setOwnUsername: Abbruch nur unter Bedingung", [[PWF, PW, '  if (newUsername.startsWith("#"))' + PW.replace(" {", "") + " {"]], { [G]: [ABBRUCH(PWF)] }],
  ["N7  setOwnUsername: zweite Antwort als !profile.active", [[PWF, "(profile != null && kontoGesperrt(profile, heuteBerlin()))", "(profile != null && !profile.active)"]], { [G]: [ABBRUCH(PWF), "kein `!x.active`"], [F]: ["kontoGesperrt wird genau in"] }],
  ["N8  neue Stelle in src mit zweiter Antwort `!p.active`", [[PAGE, "export default async function", "function istGesperrt(p: { active: boolean }) { return !p.active; }\nvoid istGesperrt;\nexport default async function"]], { [G]: ["kein `!x.active`"] }],
  ["N1b auth.ts: Sperre unter if ohne Klammern", [[AUTH, SP, '  if (p.role === "player")\n' + SP]], { [G]: ["Sperre der App: davor eine abgeschlossene Anweisung"] }],
  ["N1c auth.ts: Sperre in Klammern, eingerueckt", [[AUTH, SP, '  if (p.role === "player") {\n  ' + SP + "\n  }"]], { [G]: ["Sperre der App auf Klammertiefe 1"] }],
  ["N4b setNickname: Abbruch unter if ohne Klammern davor", [[NICKF, NICK, '  if (input.startsWith("#"))\n' + NICK]], { [G]: ["Abbruch bei gesperrt: davor eine abgeschlossene Anweisung"] }],
  ["N5b setOwnUsername: upsert mit Nutzer-Client vor dem Abbruch", [[PWF, "  const lesen = eigenesProfil(eigen);\n", '  const lesen = eigenesProfil(eigen);\n  await supabase.from("profiles").upsert({ id: user.id });\n']], { [G]: ["vor dem Abbruch bei gesperrt kein Schreiben"] }],
  ["N6b setOwnUsername: Abbruch in eingeruecktem Block", [[PWF, PW_BLOCK, '  if (newUsername.startsWith("#")) {\n  ' + PW_BLOCK.replace(/\n/g, "\n  ").trimEnd() + "\n  }\n"]], { [G]: ["Abbruch bei gesperrt auf Klammertiefe 1"] }],
  // --- ath-wam, backend 2: requireUser ---
  ["M1  auth.ts: Sperre der App entfernt", [[AUTH, SPERRE, ""]], { [G]: [SPERRE_EINE], [F]: ["kontoGesperrt wird genau in"] }],
  ["M1b auth.ts: Sperre vor dem keine-zeile-Ausgang", [[AUTH, SPERRE, ""], [AUTH, '  if (lesen === "keine-zeile") redirect("/login");\n', SPERRE + '  if (lesen === "keine-zeile") redirect("/login");\n']], { [G]: ["Sperre der App nach „keine-zeile“"] }],
  ["M1c auth.ts: Sperre nach dem return", [[AUTH, SPERRE, ""], [AUTH, RET, RET + SPERRE]], { [G]: ["Sperre der App vor dem return"] }],
  ["M1d auth.ts: Sperre nach der Passwort-Weiterleitung", [[AUTH, SPERRE, ""], [AUTH, '  if (p.must_change_password) redirect("/change-password");\n', '  if (p.must_change_password) redirect("/change-password");\n' + SPERRE]], { [G]: ["Sperre der App vor jeder anderen Weiterleitung"] }],
  ["M1e auth.ts: Sperre in requireManager", [[AUTH, SPERRE, ""], [AUTH, "  const profile = await requireUser();\n  if (!(MANAGER_ROLES", "  const profile = await requireUser();\n  const p = profile;\n" + SPERRE + "  if (!(MANAGER_ROLES"]], { [G]: [SPERRE_EINE] }],
  ["M1f auth.ts: alte zweite Antwort p.active === false", [[AUTH, SPERRE, '  if (p.active === false) redirect("/expired");\n']], { [G]: [SPERRE_EINE, "kein zweites `active === false`"], [F]: ["kontoGesperrt wird genau in"] }],
  ["M1g auth.ts: Sperre unter falscher Bedingung", [[AUTH, SPERRE, '  if (p.role === "player") if (kontoGesperrt({ ...p, teams: teamEmbed }, heuteBerlin())) redirect("/expired");\n']], { [G]: [SPERRE_EINE] }],
  // --- ath-wam, backend 2: Aktionen ---
  ["A1  setNickname: App-Sperre entfernt", [[NICKF, " || (eigen.data != null && kontoGesperrt(eigen.data, heuteBerlin()))", ""]], { [G]: [ABBRUCH(NICKF)], [F]: ["kontoGesperrt wird genau in"] }],
  ["A2  setNickname: Dienstschluessel vor der Pruefung", [[NICKF, '  if (!user) return { ok: false, message: "Nicht angemeldet." };\n', '  if (!user) return { ok: false, message: "Nicht angemeldet." };\n  const vorab = createAdminClient(); void vorab;\n']], { [G]: [`${NICKF}: Dienstschluessel erst nach dem Abbruch`] }],
  ["A3  setOwnUsername: alte zweite Antwort profile?.active === false", [[PWF, "(profile != null && kontoGesperrt(profile, heuteBerlin()))", "profile?.active === false"]], { [G]: [ABBRUCH(PWF), "kein zweites `active === false`"], [F]: ["kontoGesperrt wird genau in"] }],
  ["A4  setOwnUsername: Dienstschluessel vor der Pruefung", [[PWF, '  if (!user) return { ok: false, message: "Nicht angemeldet." };\n', '  if (!user) return { ok: false, message: "Nicht angemeldet." };\n  const vorab = createAdminClient(); void vorab;\n']], { [G]: [`${PWF}: Dienstschluessel erst nach dem Abbruch`] }],
  ["A5  setNickname: liest active nicht mit", [[NICKF, '"id, active, role,', '"id, role,']], { [G]: [`${NICKF}: select liest active`] }],
  // --- ath-wam: throwOnError / head ---
  ["M4  auth.ts: .single().throwOnError()", [[AUTH, "    .single();\n", "    .single().throwOnError();\n"]], { [G]: [`${AUTH}: Lesen des eigenen Profils ohne .throwOnError()`] }],
  ["M4b page.tsx: .single().throwOnError()", [[PAGE, "    .single();\n", "    .single().throwOnError();\n"]], { [G]: [`${PAGE}: Lesen des eigenen Profils ohne .throwOnError()`] }],
  ["M4c page.tsx: head: true", [[PAGE, '.select("role, active, must_change_password, consent_accepted_at")', '.select("role, active, must_change_password, consent_accepted_at", { head: true })']], { [G]: [`${PAGE}: Lesen des eigenen Profils ohne head:`] }],
  ["M4d auth.ts: throwOnError in einer Variablen davor", [[AUTH, '  const antwort = await supabase\n    .from("profiles")\n', '  const basis = supabase.from("profiles").throwOnError();\n  const antwort = await basis\n']], { [G]: [`${AUTH}: eigenes Profil in einer Anweisung gelesen`] }],
  ["M4e setNickname: .maybeSingle().throwOnError()", [[NICKF, '    .eq("id", user.id)\n    .maybeSingle();', '    .eq("id", user.id)\n    .maybeSingle().throwOnError();']], { [G]: [`${NICKF}: Lesen des eigenen Profils ohne .throwOnError()`] }],
  // --- ath-wam: Bibliothek ---
  ["L1  kontoGesperrt sagt immer nein", [[LIB, RUECK, "  return false && (konto.active === false || zugangAbgelaufen({ ...fristAusProfil(konto), heute }));\n"]], { [G]: ["kontoGesperrt: active false"], [F]: ["kontoGesperrt (active false"] }],
  ["L2  kontoGesperrt: fehlender Wert sperrt", [[LIB, RUECK, "  return konto.active !== true || zugangAbgelaufen({ ...fristAusProfil(konto), heute });\n"]], { [G]: ["kontoGesperrt: active null", "kontoGesperrt: active fehlt"], [F]: ["kontoGesperrt (active null"] }],
  // --- ath-7xd: Tag ---
  ["W1  setNickname uebergibt einen festen Tag", [[NICKF, "kontoGesperrt(eigen.data, heuteBerlin())", 'kontoGesperrt(eigen.data, "2000-01-01")']], { [F]: [ARG(NICKF)], [G]: [ABBRUCH(NICKF)] }],
  ["W1b setOwnUsername uebergibt den Tag von gestern", [[PWF, "kontoGesperrt(profile, heuteBerlin())", "kontoGesperrt(profile, heuteBerlin(new Date(Date.now() - 864e5)))"]], { [F]: [ARG(PWF)], [G]: [ABBRUCH(PWF)] }],
  ["W1c setNickname uebergibt todayISO() (andere Funktion)", [[NICKF, "kontoGesperrt(eigen.data, heuteBerlin())", "kontoGesperrt(eigen.data, todayISO())"]], { [F]: [ARG(NICKF)] }],
  ["W2  auth.ts: heute in UTC", [[AUTH, "kontoGesperrt({ ...p, teams: teamEmbed }, heuteBerlin())", "kontoGesperrt({ ...p, teams: teamEmbed }, new Date().toISOString().slice(0, 10))"]], { [F]: [ARG(AUTH)], [G]: [SPERRE_EINE] }, ["heute-berlin"]],
  ["W2b setOwnUsername: heuteBerlin lokal als UTC-Tag neu gebunden", [[PWF, 'import { heuteBerlin } from "@/lib/format";\n', "const heuteBerlin = () => new Date().toISOString().slice(0, 10);\n"]], { [F]: [`${PWF}: heuteBerlin genau einmal importiert`, `${PWF}: heuteBerlin in der Datei nicht neu gebunden`] }, ["heute-berlin"]],
  ["W2c setNickname: heuteBerlin aus anderem Modul", [[NICKF, 'import { heuteBerlin } from "@/lib/format";', 'import { heuteBerlin } from "@/lib/zeit-utc";']], { [F]: [`${NICKF}: heuteBerlin genau einmal importiert`] }],
  // --- ath-7xd: select ---
  ["W3  setNickname: teams fehlt im select", [[NICKF, ", teams(access_until, clubs(access_until))\")\n    .eq", "\")\n    .eq"]], { [G]: [`${NICKF}: select bettet teams(…) genau einmal ein`] }],
  ["W3b setOwnUsername: teams ohne access_until (tsc schweigt)", [[PWF, "teams(access_until, clubs(access_until))", "teams(clubs(access_until))"]], { [G]: [`${PWF}: teams(…) liest access_until`] }],
  ["W3c setNickname: clubs fehlt in teams (tsc schweigt)", [[NICKF, "teams(access_until, clubs(access_until))", "teams(access_until)"]], { [G]: [`${NICKF}: teams(…) bettet clubs(…) genau einmal ein`] }],
  ["W3d auth.ts: select ohne teams (tsc schweigt)", [[AUTH, '.select("*, teams(name, access_until, clubs(access_until))")', '.select("*")']], { [G]: [`${AUTH}: select bettet teams(…) genau einmal ein`] }],
  ["W3e auth.ts: teams!inner", [[AUTH, '.select("*, teams(name, access_until, clubs(access_until))")', '.select("*, teams!inner(name, access_until, clubs(access_until))")']], { [G]: [`${AUTH}: select ohne !`] }],
  ["W3f setOwnUsername: role fehlt im select", [[PWF, "active, role, access_until", "active, access_until"]], { [G]: [`${PWF}: select liest role`] }],
  ["W3g setNickname: Einbettung unter Alias team:teams(…)", [[NICKF, "team_id, teams(access_until", "team_id, team:teams(access_until"]], { [G]: [`${NICKF}: select bettet teams(…) genau einmal ein`] }],
  // --- ath-7xd: nur das Datum des Athleten ---
  ["W4  kontoGesperrt rechnet nur mit dem Datum des Athleten", [[LIB, RUECK, "  return konto.active === false || zugangAbgelaufen({ rolle: konto.role, eigenBis: konto.access_until, mannschaftBis: null, vereinBis: null, heute });\n"]], { [F]: ["kontoGesperrt (active true, Einbettung als objekt): Mannschaft gestern", "kontoGesperrt (active true, Einbettung als liste): Verein gestern"] }],
  ["W4b auth.ts: Aufruf ohne die Einbettung (teams: null, tsc schweigt)", [[AUTH, "kontoGesperrt({ ...p, teams: teamEmbed }, heuteBerlin())", "kontoGesperrt({ ...p, teams: null }, heuteBerlin())"]], { [G]: [SPERRE_EINE] }],
  ["W4c kontoGesperrt ohne Frist (nur deaktiviert, Stand vor ath-7xd)", [[LIB, RUECK, "  return konto.active === false;\n"]], { [F]: ["kontoGesperrt (active true, Einbettung als objekt): eigenes Datum gestern"] }],
  // --- ath-7xd: zweite Regel ---
  ["W5  zweite Regel in briefing/load.ts (Vergleich)", [["src/lib/briefing/load.ts", "      accessUntil: player.access_until,\n", "      accessUntil: player.access_until,\n      abgelaufen: player.access_until != null && player.access_until < heuteBerlin(),\n"]], { [F]: ["keine andere Stelle in src vergleicht access_until"] }],
  ["W5b alter Block zurueck in auth.ts", [[AUTH, SPERRE, SPERRE + '  if (p.role === "player" && p.access_until != null && p.access_until < heuteBerlin()) redirect("/expired");\n']], { [F]: ["keine andere Stelle in src vergleicht access_until"] }],
  ["W5c zweite Regel als Datenbankfilter in page.tsx", [[PAGE, '.select("role, active, must_change_password, consent_accepted_at")', '.select("role, active, must_change_password, consent_accepted_at").gte("access_until", heuteBerlin())']], { [F]: ["keine andere Stelle in src vergleicht access_until"] }],
  ["W5d zweite Regel mit umbenanntem Wert teamUntil", [[PAGE, "export default async function", "function alt(teamUntil: string | null, today: string) { return teamUntil != null && teamUntil < today; }\nvoid alt;\nexport default async function"]], { [F]: ["keine andere Stelle in src vergleicht access_until"] }],
  ["W6  zugangAbgelaufen ausserhalb der Bibliothek gerufen", [[PAGE, "export default async function", 'import { zugangAbgelaufen } from "@/lib/auth/zugangGesperrt";\nvoid zugangAbgelaufen({ rolle: "player", eigenBis: null, mannschaftBis: null, vereinBis: null, heute: "x" });\nexport default async function']], { [F]: ["zugangAbgelaufen kommt in src nur in der Bibliothek vor"] }],
  ["W6b vierter Aufrufer von kontoGesperrt (page.tsx)", [[PAGE, "export default async function", 'import { kontoGesperrt } from "@/lib/auth/zugangGesperrt";\nimport { heuteBerlin } from "@/lib/format";\nvoid kontoGesperrt({ role: null, access_until: null, team_id: null, teams: null, active: true }, heuteBerlin());\nexport default async function']], { [F]: ["kontoGesperrt wird genau in"] }],
  ["W6c zweiter Aufruf von kontoGesperrt in setNickname", [[NICKF, "  const admin = createAdminClient();\n", "  if (kontoGesperrt(eigen.data!, heuteBerlin())) return { ok: false, message: \"x\" };\n  const admin = createAdminClient();\n"]], { [F]: [`${NICKF}: genau ein Aufruf von kontoGesperrt`] }],
  // --- ath-7xd: Migrationen (ausgedachte Dateien) ---
  ["S0  0169 definiert zugang_pruefen mit zwei raise PT403 (gruen erwartet)", [], {}, [], { [M169]: fn(BEIDE) }, "gruen"],
  ["S0b 0169 mit Dollar-Marke $fn$ (gruen erwartet)", [], {}, [], { [M169]: fn(BEIDE, "fn") }, "gruen"],
  ["S1  0169 wirft fuer die Frist einen anderen Code", [], { [G]: ["die Funktion wirft genau einen Code"] }, [], { [M169]: fn(BEIDE.replace("'PT403' using message = 'Zugang abgelaufen'", "'PT410' using message = 'Zugang abgelaufen'")) }],
  ["S2  0169 wirft nur einen anderen Code", [], { [G]: ["Code der Bibliothek = Code aus 0169_ausgedacht.sql"] }, [], { [M169]: fn("  raise sqlstate 'PT499' using message = 'x';") }],
  ["S3  0169 ohne raise (Wurf in eine Hilfsfunktion verschoben)", [], { [G]: ["die Funktion wirft mindestens einmal"] }, [], { [M169]: fn("  perform public.zugang_werfen();") }],
  ["S4  0170 wirft den Code auch", [], { [G]: ["nur 0168 und 0169 werfen den Code"] }, [], { [M169]: fn(BEIDE), [M170]: "do $$ begin raise sqlstate 'PT403'; end $$;\n" }],
  ["S5  0170 definiert zugang_pruefen neu", [], { [G]: ["die juengste Definition von zugang_pruefen steht in 0168 oder 0169"] }, [], { [M170]: fn("  null;") }],
  ["S6  0169 zeigt die Einstellung auf eine andere Funktion", [], { [G]: ["die juengste Migration, die pgrst.db_pre_request setzt"] }, [], { [M169]: fn(BEIDE) + "alter role authenticator set pgrst.db_pre_request = 'public.andere';\n" }],
  ["S7  zwei Dateien 0169", [], { [G]: ["hoechstens eine Datei 0169_*.sql"] }, [], { [M169]: fn(BEIDE), "supabase/migrations/0169_zweite.sql": "select 1;\n" }],
];

const SKRIPTE = { [F]: "scripts/test-zugang-frist.mjs", [G]: "scripts/test-zugang-gesperrt.mjs", "heute-berlin": "scripts/test-heute-berlin.mjs" };
function lauf(name) {
  const r = spawnSync("node", [join(K, SKRIPTE[name])], { encoding: "utf8", timeout: 180000, cwd: K });
  const zeilen = `${r.stdout}${r.stderr}`.split("\n").filter(Boolean);
  return { code: r.status, zeilen, fails: zeilen.filter((z) => z.startsWith("FAIL")) };
}

const nur = process.argv[2];
for (const s of [F, G]) {
  const a = lauf(s);
  console.log(`Ausgang (Kopie unveraendert) ${s}: exit ${a.code}, ${a.zeilen.at(-1)}`);
  if (a.code !== 0) process.exit(1);
}
let ok = 0, schlecht = 0;
for (const [name, ersetzungen, rot, extra = [], neu = {}, soll = "rot"] of M) {
  if (nur && !name.startsWith(nur)) continue;
  const orig = new Map();
  let gueltig = true;
  for (const [datei, von, nach] of ersetzungen) {
    const pfad = join(K, datei);
    if (!orig.has(pfad)) orig.set(pfad, readFileSync(pfad, "utf8"));
    const t = readFileSync(pfad, "utf8");
    const n = t.split(von).length - 1;
    if (n !== 1) { console.log(`${name}: Ersetzung in ${datei} greift ${n}-mal – Mutante ungueltig`); gueltig = false; break; }
    writeFileSync(pfad, t.replace(von, () => nach));
  }
  const angelegt = [];
  if (gueltig) for (const [datei, inhalt] of Object.entries(neu)) {
    const pfad = join(K, datei);
    if (existsSync(pfad)) { console.log(`${name}: ${datei} existiert schon – ungueltig`); gueltig = false; break; }
    writeFileSync(pfad, inhalt); angelegt.push(pfad);
  }
  try {
    if (!gueltig) { schlecht++; process.exitCode = 1; continue; }
    const skripte = [...new Set([F, G, ...Object.keys(rot), ...extra])];
    const erg = Object.fromEntries(skripte.map((s) => [s, lauf(s)]));
    const rotIrgendwo = skripte.some((s) => erg[s].code !== 0);
    const fehlt = Object.entries(rot).flatMap(([s, teile]) => teile.filter((t) => !erg[s].fails.some((z) => z.includes(t))).map((t) => `${s}: ${t}`));
    const getroffen = soll === "gruen" ? !rotIrgendwo : rotIrgendwo && fehlt.length === 0;
    console.log(`\n${name}: ${skripte.map((s) => `${s} exit ${erg[s].code}`).join(", ")} – ${getroffen ? "WIE VORHERGESAGT" : "ABWEICHUNG"}${soll === "gruen" ? " (gruen erwartet)" : ""}`);
    for (const s of skripte) {
      if (erg[s].code === 0) console.log(`    [${s}] ${erg[s].zeilen.at(-1)}`);
      for (const z of erg[s].fails) console.log(`    [${s}] ${z.split("\n")[0]}`);
      if (erg[s].code !== 0 && erg[s].fails.length === 0) console.log(`    [${s}] (ohne FAIL-Zeile) ${erg[s].zeilen.slice(-3).join(" | ")}`);
    }
    for (const t of fehlt) console.log(`    VORHERGESAGT, NICHT ROT: ${t}`);
    if (getroffen) ok++; else { schlecht++; process.exitCode = 1; }
  } finally {
    for (const [pfad, t] of orig) writeFileSync(pfad, t);
    for (const pfad of angelegt) unlinkSync(pfad);
  }
}
for (const s of [F, G]) {
  const e = lauf(s);
  console.log(`\nKopie zurueckgesetzt ${s}: exit ${e.code}, ${e.zeilen.at(-1)}`);
}
console.log(`\nwie vorhergesagt ${ok}, Abweichung ${schlecht}`);
