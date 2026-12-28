// Beweis der Abfrage „auffaellig“ (ath-04b, storage Durchgang 1; Durchgang 3:
// Abschnitt 3c, blinde Flecken aus critical F1 und weitere, je mit der Abfrage
// UND mit evaluateConsent, damit belegt ist, dass die Faelschung beim Export wirkt).
//   scripts/stack-env.sh node <dieser Ordner>/beweis-auffaellig.mjs <worktree> <abfrage.sql | docs/grosses-update.md>
// 1. Legt Einwilligungen mit den ECHTEN Aktionen an (consent-actions.ts, ueber
//    transpileModule geladen; echter Dienstzugang auf den lokalen Stack, echtes
//    darfAthlet). Ersetzt sind nur requireManager (der lokale Athletiktrainer),
//    next/headers (IP 192.0.2.10, Browser „Probe-Browser/1.0“) und next/cache.
// 2. Abfrage -> jede Zahl 0 erwartet.
// 3. Je Bedingung eine Veraenderung einer echten Zeile in einer zurueckgerollten
//    Transaktion -> genau diese Bedingung 1, alles andere 0.
// 4. Raeumt auf: loescht die angelegten Zeilen und die Vereinsangaben, prueft 0.
// Gibt keinen Schluessel aus; Werte kommen nur ueber die Umgebung von stack-env.sh.
import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import Module, { createRequire } from "node:module";
import { spawnSync } from "node:child_process";

const [wt, quelle] = process.argv.slice(2);
const hier = new URL(".", import.meta.url).pathname;
const require = createRequire(join(wt, "scripts", "x.mjs"));
const ts = require("typescript");

// ---------- Abfrage lesen (aus der Datei oder hinter der Marke im Fahrplan) ----------
let abfrage = readFileSync(quelle, "utf8");
if (quelle.endsWith(".md")) {
  const m = abfrage.match(/<!-- abfrage: 0160-auffaellig -->\n```sql\n([\s\S]*?)```/);
  if (!m) { console.error("Marke 0160-auffaellig nicht gefunden"); process.exit(2); }
  abfrage = m[1];
}

const psql = (sql) => {
  const r = spawnSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-A", "-t", "-F", "|", "-v", "ON_ERROR_STOP=1"], { input: sql, encoding: "utf8" });
  if (r.status !== 0) throw new Error(`psql: ${r.stderr.split("\n").find((z) => /ERROR/.test(z)) ?? r.stderr}`);
  return r.stdout;
};
const auswerten = (aus) => {
  const z = {};
  for (const l of aus.split("\n")) {
    const t = l.split("|");
    if (t.length === 5) z[t[0]] = t.slice(1).map(Number);
  }
  return z;
};

// ---------- Lader wie scripts/test-vbg-consent-aktionen.mjs ----------
Module._extensions[".ts"] = (m, datei) =>
  m._compile(ts.transpileModule(readFileSync(datei, "utf8"), { fileName: datei, compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020, esModuleInterop: true } }).outputText, datei);
const origResolve = Module._resolveFilename;
Module._resolveFilename = function (r, ...rest) {
  if (r.startsWith("@/")) for (const end of [".ts", ".tsx", "/index.ts"]) {
    try { return origResolve.call(this, join(wt, "src", r.slice(2) + end), ...rest); } catch { /* weiter */ }
  }
  return origResolve.call(this, r, ...rest);
};
const ein = (sql) => psql(sql).trim();
const AT_ID = ein("select id from profiles where role='athletic_trainer' order by id limit 1");
const ICH = { id: AT_ID, role: "athletic_trainer", team_id: ein(`select coalesce(team_id::text,'') from profiles where id='${AT_ID}'`) || null };
const ERSATZ = {
  "@/lib/auth": { requireManager: async () => ICH },
  "next/cache": { revalidatePath: () => {} },
  "next/headers": {
    headers: () => new Map([["x-forwarded-for", "192.0.2.10"], ["user-agent", "Probe-Browser/1.0"]]),
    cookies: () => ({ getAll: () => [], get: () => undefined, set: () => {} }),
  },
};
const origLoad = Module._load;
Module._load = function (r, ...rest) { return ERSATZ[r] ?? origLoad.call(this, r, ...rest); };
const A = require(join(wt, "src/app/admin/progress/vbg/consent-actions.ts"));
const { evaluateConsent } = require(join(wt, "src/lib/vbgConsent.ts"));

// ---------- Athleten waehlen: in Mannschaften des AT, minderjaehrig (14–17) und volljaehrig ----------
const kandidaten = (bed) => ein(`select p.id from profiles p join staff_teams st on st.team_id = p.team_id and st.profile_id = '${AT_ID}'
  where p.role = 'player' and p.birthdate is not null and ${bed} order by p.id limit 4`).split("\n").filter(Boolean);
const minder = kandidaten("date_part('year', age(current_date, p.birthdate)) between 14 and 17");
const voll = kandidaten("date_part('year', age(current_date, p.birthdate)) between 19 and 40");
if (minder.length < 4 || voll.length < 3) { console.error("zu wenige Athleten"); process.exit(2); }
const [P2, P3, P4, P6] = minder, [P1, P5, P7] = voll;
// Durchgang 3: je ein weiterer Athlet derselben Mannschaft ohne Einwilligung,
// volljaehrig (Q1) und minderjaehrig (Q2), als Ziel fuer „anderem zugeschrieben“.
const teamVon = (p) => ein(`select team_id from profiles where id='${p}'`);
const weiterer = (p, bed) => ein(`select p.id from profiles p where p.role='player' and p.team_id='${teamVon(p)}' and p.birthdate is not null
  and ${bed} and p.id not in (${[...minder, ...voll].map((x) => `'${x}'`).join(",")}) order by p.id limit 1`);
const Q1 = weiterer(P7, "date_part('year', age(current_date, p.birthdate)) between 19 and 40");
const Q2 = weiterer(P3, "date_part('year', age(current_date, p.birthdate)) between 14 and 17");
if (!Q1 || !Q2) { console.error("kein weiterer Athlet derselben Mannschaft"); process.exit(2); }
const alle = [P1, P2, P3, P4, P5, P6, P7, Q1, Q2];
if (ein(`select count(*) from vbg_consents where player_id in (${alle.map((p) => `'${p}'`).join(",")})`) !== "0") { console.error("Athleten haben schon Einwilligungen"); process.exit(2); }

// Vereinsangaben (Art. 13), sonst verweigert requestConsent. Nur Vereine ohne Zeile; danach geloescht.
const vereine = ein(`select distinct t.club_id from profiles p join teams t on t.id = p.team_id
  where p.id in (${alle.map((p) => `'${p}'`).join(",")}) and not exists (select 1 from vbg_controller_settings s where s.club_id = t.club_id)`).split("\n").filter(Boolean);
for (const c of vereine) psql(`insert into vbg_controller_settings(club_id, controller_name, controller_address, controller_contact, dpo_contact, processors, retention, transmission_route, supervisory_authority)
  values ('${c}', 'Testverein e. V.', 'Teststrasse 1, 12345 Teststadt', 'verein@example.invalid', 'Kein Datenschutzbeauftragter benannt', 'Hosting, Datenbank', 'Bis zum Widerruf', 'Upload im Portal', 'Landesbeauftragte, Teststadt');`);
writeFileSync(`${hier}beweis-angelegt.json`, JSON.stringify({ alle, vereine }, null, 1));

const pruefe = (name, r, soll = true) => { if (!r || r.ok !== soll) { console.error(`Aktion ${name}: ${JSON.stringify(r)}`); throw new Error(name); } };
const widerrufsLink = (p) => ein(`select revoke_token from vbg_consents where player_id='${p}' and token not like 'revoked:%'`);
let fehler = 0;
try {
  // ---------- 1. Echte Vorgaenge ----------
  let r;
  r = await A.requestConsent(P1, "self"); pruefe("P1 anfordern", r);
  pruefe("P1 unterschreibt", await A.grantConsent({ token: r.token, signerName: "Probe Volljaehrig", relation: "selbst", accepted: true }));
  pruefe("P1 Verein widerruft", await A.revokeConsent(P1, "auf Zuruf"));
  r = await A.requestConsent(P2, "guardian"); pruefe("P2 anfordern", r);
  pruefe("P2 Mutter", await A.grantConsent({ token: r.token, signerName: "Probe Mutter", relation: "mutter", accepted: true }));
  pruefe("P2 Vater", await A.grantConsent({ token: r.token, signerName: "Probe Vater", relation: "vater", accepted: true }));
  r = await A.grantConsent({ token: r.token, signerName: "Probe Kind", relation: "", accepted: true, role: "minor" }); pruefe("P2 Kind", r);
  if (!r.complete) throw new Error("P2 nicht vollstaendig");
  pruefe("P2 Widerruf ueber Link", await A.revokeByToken(widerrufsLink(P2)));
  r = await A.requestConsent(P3, "guardian"); pruefe("P3 anfordern", r);
  pruefe("P3 alleinsorgeberechtigt", await A.grantConsent({ token: r.token, signerName: "Probe Allein", relation: "mutter", accepted: true, soleCustody: true }));
  r = await A.grantConsent({ token: r.token, signerName: "Probe Kind Drei", relation: "", accepted: true, role: "minor" }); pruefe("P3 Kind", r);
  if (!r.complete) throw new Error("P3 nicht vollstaendig");
  r = await A.requestConsent(P4, "guardian"); pruefe("P4 anfordern", r);
  r = await A.grantConsent({ token: r.token, signerName: "Probe Erste", relation: "vater", accepted: true }); pruefe("P4 erste Unterschrift", r);
  if (r.complete) throw new Error("P4 sollte offen bleiben");
  r = await A.requestConsent(P5, "self"); pruefe("P5 anfordern", r);
  pruefe("P5 Widerruf ueber Link (offen)", await A.revokeByToken(widerrufsLink(P5), "  "));
  r = await A.requestConsent(P6, "guardian"); pruefe("P6 anfordern", r);
  pruefe("P6 Verein widerruft", await A.revokeConsent(P6, ""));
  r = await A.requestConsent(P7, "self"); pruefe("P7 anfordern", r);
  pruefe("P7 unterschreibt", await A.grantConsent({ token: r.token, signerName: "Probe Sieben", relation: "selbst", accepted: true }));
  // Gegenprobe: eine Unterschrift, die die App ABWEIST, schreibt nichts.
  pruefe("abgewiesen: Eltern als selbst", await A.grantConsent({ token: ein(`select token from vbg_consents where player_id='${P4}' and token not like 'revoked:%'`), signerName: "Probe Selbst", relation: "selbst", accepted: true, role: "guardian2" }), false);

  const stand = ein(`select status || ':' || (token like 'revoked:%') || ':' || count(*) from vbg_consents where player_id in (${alle.map((p) => `'${p}'`).join(",")}) group by status, token like 'revoked:%' order by 1`);
  console.log(`Angelegt mit den echten Aktionen (status:Widerrufszeile:Anzahl): ${stand.replace(/\n/g, ", ")}`);

  // ---------- 2. Abfrage auf echten Zeilen ----------
  const echt = auswerten(psql(abfrage));
  const namen = Object.keys(echt);
  const sumAuff = namen.reduce((s, k) => s + echt[k][1] + echt[k][2] + echt[k][3], 0);
  console.log(`\nEchte Zeilen: ${namen.length} Ergebniszeilen, Summe auffaellig = ${sumAuff} (erwartet 0)`);
  for (const k of namen) console.log(`  ${k.padEnd(68)} geprueft ${String(echt[k][0]).padStart(2)}  auffaellig ${echt[k].slice(1).join("/")}`);
  if (sumAuff !== 0) fehler++;

  // ---------- 3. Je Bedingung eine Veraenderung ----------
  const link = (p) => `player_id='${p}' and token not like 'revoked:%'`;
  const wid = (p) => `player_id='${p}' and token like 'revoked:%'`;
  const faelle = [
    ["E01", `update vbg_consents set created_at = created_at + interval '1 day', token_expires_at = token_expires_at + interval '1 day' where ${link(P6)}`, 0],
    ["E02", `update vbg_consents set created_by = null where ${link(P7)}`, 1],
    ["E03", `update vbg_consents set revoke_token = null where ${link(P7)}`, 1],
    ["E04", `update vbg_consents set purposes = array['stammdaten'] where ${link(P7)}`, 1],
    ["E05", `update vbg_consents set token = 'probe-link-kurz' where ${link(P6)}`, 0],
    ["E06", `update vbg_consents set token_expires_at = created_at + interval '60 days' where ${link(P6)}`, 0],
    ["E07", `update vbg_consents set granted_at = now() where ${link(P6)}`, 0],
    ["E08", `update vbg_consents set revoked_note = 'Probe' where ${link(P7)}`, 1],
    ["E09", `update vbg_consents set guardian2_at = null where ${link(P2)}`, 2],
    ["E10", `update vbg_consents set minor_cosign_at = null where ${link(P3)}`, 1],
    ["E11", `update vbg_consents set granted_at = null where ${link(P7)}`, 1],
    ["E12", `update vbg_consents set proof_ip = null, proof_user_agent = null where ${link(P7)}`, 1],
    ["E13", `update vbg_consents set signer_name = 'Al' where ${link(P7)}`, 1],
    ["E14", `update vbg_consents set signer_relation = null where ${link(P4)}`, 0],
    ["E15", `update vbg_consents set signer_relation = 'selbst' where ${link(P4)}`, 0],
    ["E16", `update vbg_consents set granted_at = token_expires_at + interval '1 day' where ${link(P3)}`, 1],
    ["E17", `update vbg_consents set minor_cosign_at = created_at - interval '1 day' where ${link(P3)}`, 1],
    ["E18", `update vbg_consents set revoked_by = 'club' where ${link(P5)}`, 2],
    ["E19", `delete from vbg_consents where ${wid(P2)}`, 2],
    ["E20", `update vbg_consents set status = 'granted' where ${wid(P1)}`, 1],
    ["E21", `update vbg_consents set revoked_at = revoked_at - interval '1 hour' where ${wid(P6)}`, 2],
    ["E22", `update vbg_consents set created_by = null where ${wid(P1)}`, 2],
    ["E23", `update vbg_consents set signer_name = 'Probe Name' where ${wid(P1)}`, 2],
    ["E24", `update vbg_consents set token = 'revoked:kurz' where ${wid(P1)}`, 2],
  ];
  console.log("\nJe Bedingung eine veraenderte echte Zeile (zurueckgerollt):");
  for (const [code, satz, spalte] of faelle) {
    const z = auswerten(psql(`begin;\n${satz};\n${abfrage}\nrollback;`));
    const ziel = Object.keys(z).find((k) => k.startsWith(code));
    const andere = Object.keys(z).filter((k) => k !== ziel && !k.startsWith("Zeilen")).filter((k) => z[k].slice(1).some((x) => x !== 0));
    const sollZiel = [0, 0, 0]; sollZiel[spalte] = 1;
    const istZiel = z[ziel].slice(1);
    const ok = istZiel.join() === sollZiel.join() && andere.length === 0 && z["Zeilen mit mindestens einer Auffaelligkeit"].slice(1).join() === sollZiel.join();
    if (!ok) fehler++;
    console.log(`  ${ok ? "ok    " : "FALSCH"} ${ziel}: ${istZiel.join("/")}${andere.length ? `  daneben: ${andere.map((k) => `${k.slice(0, 3)} ${z[k].slice(1).join("/")}`).join(", ")}` : ""}`);
  }

  // ---------- 3b. Angriffe in der Form der Proben aus angriffe.mjs ----------
  console.log("\nAngriffe, wie ein Betreuer sie vor 0160 schreiben konnte (zurueckgerollt):");
  const angriffe = [
    ["erteilte Einwilligung angelegt (wie die Probe)", `insert into vbg_consents(player_id,scope,status,token,token_expires_at,granted_at,signer_name,signer_relation) values ('${P6}','guardian','granted','probe04bgxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx',now()+interval '30 days',now(),'Erfundene Unterschrift','mutter')`],
    ["offene auf erteilt gesetzt (wie die Probe)", `update vbg_consents set status='granted', granted_at=now(), signer_name='Erfundene Unterschrift', signer_relation='mutter' where ${link(P6)}`],
    ["teilweise unterschriebene auf erteilt gesetzt", `update vbg_consents set status='granted', granted_at=now() where ${link(P4)}`],
    ["Widerruf des Vereins geloescht", `delete from vbg_consents where ${wid(P6)}`],
    ["sorgfaeltig nachgebaut: offene auf erteilt mit allen Feldern und Nachweis", `update vbg_consents set status='granted', granted_at=now(), signer_name='Erfundene Mutter', signer_relation='mutter', sole_custody=true, minor_cosign_name='Erfundenes Kind', minor_cosign_at=now(), proof_ip='192.0.2.99', proof_user_agent='Mozilla/5.0' where ${link(P6)}`],
  ];
  for (const [name, satz] of angriffe) {
    const z = auswerten(psql(`begin;\n${satz};\n${abfrage}\nrollback;`));
    const treffer = Object.keys(z).filter((k) => !k.startsWith("Zeilen") && z[k].slice(1).some((x) => x !== 0)).map((k) => `${k.slice(0, 3)} ${z[k].slice(1).join("/")}`);
    console.log(`  ${name}: ${treffer.length ? treffer.join(", ") : "nichts auffaellig"}`);
  }

  // ---------- 3c. Durchgang 3: blinde Flecken (critical F1) und weitere ----------
  // Je Faelschung: Abfrage (Treffer) und evaluateConsent je betroffenem Athleten
  // vorher/nachher, alles in einer zurueckgerollten Transaktion.
  const zustand = (p, satz, opts = {}) => {
    const aus = psql(`begin;\n${satz};\nselect 'JSON|' || coalesce(jsonb_agg(to_jsonb(v))::text, '[]') from vbg_consents v where player_id='${p}';\nrollback;`);
    const zeile = aus.split("\n").find((l) => l.startsWith("JSON|"));
    const rows = JSON.parse(zeile.slice(5));
    const geb = ein(`select birthdate from profiles where id='${p}'`);
    return evaluateConsent(rows, geb, new Date(), opts).state;
  };
  const p7granted = ein(`select to_char(granted_at at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.US') from vbg_consents where ${link(P7)}`);
  const ueberholt = new Date(new Date(p7granted + "Z").getTime() + 1000).toISOString(); // gedachte Textaenderung 1 s nach der Erteilung
  const schiebe = (bed, um) => `update vbg_consents set created_at = created_at + (${um}), token_expires_at = token_expires_at + (${um}),
    granted_at = granted_at + (${um}), guardian2_at = guardian2_at + (${um}), minor_cosign_at = minor_cosign_at + (${um}),
    revoked_at = revoked_at + (${um}) where ${bed}`;
  const abstand = `(select w.created_at from vbg_consents w where ${wid(P1)}) - (select v.created_at from vbg_consents v where ${link(P1)}) + interval '1 minute'`;
  const blind = [
    ["F1a Widerruf ueber den Link zurueckgedreht, Nachweiszeile geloescht",
      `update vbg_consents set status='granted', revoked_at=null, revoked_by=null, revoked_note=null where ${link(P2)};\ndelete from vbg_consents where ${wid(P2)}`, [P2], {}],
    ["F1a' dasselbe, Nachweiszeile bleibt",
      `update vbg_consents set status='granted', revoked_at=null, revoked_by=null, revoked_note=null where ${link(P2)}`, [P2], {}],
    ["F1b erteilte (selbst) einem anderen Athleten derselben Mannschaft zugeschrieben",
      `update vbg_consents set player_id='${Q1}' where ${link(P7)}`, [P7, Q1], {}],
    ["F1b' erteilte (Eltern) einem anderen minderjaehrigen Athleten zugeschrieben",
      `update vbg_consents set player_id='${Q2}' where ${link(P3)}`, [P3, Q2], {}],
    ["N1 Erteilung zeitlich hinter den Widerruf des Vereins geschoben (alle Zeitpunkte der Link-Zeile)",
      schiebe(link(P1), abstand), [P1], {}],
    ["N2 Widerruf des Vereins vor die Erteilung zurueckdatiert (alle Zeitpunkte der Widerrufszeile)",
      schiebe(wid(P1), `- (${abstand})`), [P1], {}],
    ["N3 Widerruf des Vereins einem anderen Athleten zugeschrieben",
      `update vbg_consents set player_id='${Q1}' where ${wid(P1)}`, [P1, Q1], {}],
    ["N4 erteilte Einwilligung 60 Tage rueckdatiert (alle Zeitpunkte)",
      schiebe(link(P3), "- interval '60 days'"), [P3], {}],
    [`N5 erteilte Einwilligung 2 Minuten nach vorn geschoben, Text wesentlich geaendert 1 s nach der echten Erteilung (supersededAfter ${ueberholt})`,
      schiebe(link(P7), "interval '2 minutes'"), [P7], { supersededAfter: ueberholt }],
  ];
  console.log("\nDurchgang 3 – Faelschungen ohne Spur in der Abfrage? (zurueckgerollt; evaluateConsent vorher -> nachher)");
  for (const [name, satz, spieler, opts] of blind) {
    const z = auswerten(psql(`begin;\n${satz};\n${abfrage}\nrollback;`));
    const treffer = Object.keys(z).filter((k) => !k.startsWith("Zeilen") && z[k].slice(1).some((x) => x !== 0)).map((k) => `${k.slice(0, 3)} ${z[k].slice(1).join("/")}`);
    const wirkung = spieler.map((p) => `${p === Q1 ? "Q1" : p === Q2 ? "Q2" : "P" + (alle.indexOf(p) + 1)} ${zustand(p, "select 1", opts)} -> ${zustand(p, satz, opts)}`);
    console.log(`  ${name}\n      Abfrage: ${treffer.length ? treffer.join(", ") : "nichts auffaellig"}\n      Export (evaluateConsent): ${wirkung.join("; ")}`);
  }
} finally {
  // ---------- 4. Aufraeumen ----------
  psql(`delete from vbg_consents where player_id in (${alle.map((p) => `'${p}'`).join(",")});`);
  for (const c of vereine) psql(`delete from vbg_controller_settings where club_id = '${c}';`);
  const rest = ein(`select (select count(*) from vbg_consents) || ' ' || (select count(*) from vbg_controller_settings)`);
  console.log(`\nAufgeraeumt: vbg_consents, vbg_controller_settings = ${rest} (vorher 0 0)`);
  if (rest !== "0 0") fehler++;
}
console.log(fehler ? `\n${fehler} FEHLER` : "\nalles wie erwartet");
process.exit(fehler ? 1 : 0);
