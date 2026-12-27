// Zeitnachweis fuer 0156, lokal, jede Abfrage in einer eigenen Transaktion,
// die zurueckgerollt wird. Die Uhr wird NICHT verstellt: Aus den gespeicherten
// Definitionen (vor 0156 = alt, nach 0156 = neu, beide aus pg_get_functiondef)
// entstehen Kopien im Schema probe_0156, in denen der Uhr-Ausdruck durch einen
// festen Zeitpunkt T ersetzt ist:
//   alt: current_date -> ('T'::timestamptz)::date  (so rechnet current_date:
//        Beginn der Transaktion als Datum in der Zeitzone der Sitzung)
//   neu: now()        -> 'T'::timestamptz           (der Rest bleibt
//        "(... at time zone 'Europe/Berlin')::date")
// Ausgegeben werden nur Kennungen der Demokonten, Tage, Zaehler und md5,
// keine Messwerte.
// Aufruf: node zeitprobe.mjs <scratch-dir>
import { spawnSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { join } from "node:path";

const dir = process.argv[2];
const [altAB, altSPM] = readFileSync(join(dir, "def-vor-0156.sql"), "utf8").split("\n-----\n");
const [neuAB, neuSPM] = readFileSync(join(dir, "def-nach-0156.sql"), "utf8").split("\n-----\n");

// Demokonten (synthetisch, lokal): P Athlet der Mannschaft a134…, Q zweiter
// Athlet derselben Mannschaft, F Athlet einer anderen Mannschaft (c4c2…).
const K = {
  P: "a7cd80a3-7c22-49c8-a23e-fbee227d13d1",
  Q: "aaf28c11-e09a-433f-8f3f-4d59a7e81303",
  F: "667c67f9-868e-4bcf-a0dd-d5dbef72c257",
  AT: "9d3743b5-4d81-41ff-b7e2-41fffe4ab0f5",
  TR: "56e230e5-0730-4460-99b7-524885dde24a",
  PH: "c08e1d21-bbd3-4b31-bb00-7757bdc38f17",
  AD: "a050886a-b439-45a8-b3cf-85913cbc1e93",
};

function kopie(def, fn, name, T, art) {
  const kopf = `public.${fn}(`;
  if (!def.includes(kopf)) throw new Error(`Kopf ${kopf} fehlt`);
  let d = def.replace(kopf, `probe_0156.${name}(`);
  const von = art === "alt" ? "current_date" : "now()";
  const n = d.split(von).length - 1;
  const soll = fn === "athlet_belastung" ? 1 : 2;
  if (n !== soll) throw new Error(`${name}: ${von} ${n}-mal statt ${soll}-mal`);
  d = d.split(von).join(art === "alt" ? `('${T}'::timestamptz)::date` : `'${T}'::timestamptz`);
  return `${d};`;
}
const aufbau = (T) => [
  "create schema probe_0156;",
  "grant usage on schema probe_0156 to authenticated, service_role;",
  kopie(altAB, "athlet_belastung", "ab_alt", T, "alt"),
  kopie(neuAB, "athlet_belastung", "ab_neu", T, "neu"),
  kopie(altSPM, "set_player_meta", "spm_alt", T, "alt"),
  kopie(neuSPM, "set_player_meta", "spm_neu", T, "neu"),
  "grant execute on all functions in schema probe_0156 to authenticated, service_role;",
].join("\n");
const anmelden = (wer) => wer === "service_role" ? "set local role service_role;"
  : wer === "anon" ? "set local role anon;"
  : `select set_config('request.jwt.claims', json_build_object('sub','${wer}','role','authenticated')::text, true); set local role authenticated;`;

function psql(sql) {
  const r = spawnSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-A", "-t", "-q", "-v", "ON_ERROR_STOP=1"],
    { input: `begin;\n${sql}\nrollback;\n`, encoding: "utf8" });
  const fehler = (r.stderr.match(/ERROR:.*$/m) ?? [null])[0];
  return { out: r.stdout.trim(), fehler, status: r.status };
}
// Eine Anfrage: Aufbau als postgres, Vorbereitung (Zeilen), dann als `wer`.
function als(wer, T, vorher, satz) {
  return psql(`${aufbau(T)}\n${vorher}\n${anmelden(wer)}\n\\echo ---\n${satz}`);
}
const nachStrich = (r) => r.fehler ? `FEHLER ${r.fehler.replace(/^ERROR:\s*/, "")}` : r.out.split("---\n").pop().trim();

// Berliner Ortszeit -> UTC-Zeitpunkt, ausgerechnet (Winter +1, Sommer +2):
const ZEITEN = [
  ["Winter 00:30 Berlin (28.12.)", "2026-12-27T23:30:00Z", "2026-12-28"],
  ["Winter 23:30 Berlin (28.12.)", "2026-12-28T22:30:00Z", "2026-12-28"],
  ["Winter 12:00 Berlin (28.12.)", "2026-12-28T11:00:00Z", "2026-12-28"],
  ["Sommer 00:30 Berlin (15.07.)", "2026-07-14T22:30:00Z", "2026-07-15"],
  ["Sommer 01:30 Berlin (15.07.)", "2026-07-14T23:30:00Z", "2026-07-15"],
  ["Sommer 23:30 Berlin (15.07.)", "2026-07-15T21:30:00Z", "2026-07-15"],
  ["Sommer 12:00 Berlin (15.07.)", "2026-07-15T10:00:00Z", "2026-07-15"],
];

let abweichungen = 0;
const erwarte = (bed, text) => { if (!bed) { abweichungen++; console.log(`  !! ERWARTUNG VERLETZT: ${text}`); } };

// ---------- 1. Der Ausdruck selbst, Sitzung in UTC und in Berlin ----------
console.log("1. Ausdruck: alt = current_date (Zeitzone der Sitzung), neu = Berliner Tag");
console.log("   Zeitpunkt | Berliner Tag | alt TZ=UTC | alt TZ=Berlin | neu TZ=UTC | neu TZ=Berlin");
for (const [name, T, tag] of ZEITEN) {
  const r = psql(`set local timezone = 'UTC'; select ('${T}'::timestamptz)::date, ('${T}'::timestamptz at time zone 'Europe/Berlin')::date;
                  set local timezone = 'Europe/Berlin'; select ('${T}'::timestamptz)::date, ('${T}'::timestamptz at time zone 'Europe/Berlin')::date;`);
  const [u, b] = r.out.split("\n").map((z) => z.split("|"));
  console.log(`   ${name} | ${tag} | ${u[0]} | ${b[0]} | ${u[1]} | ${b[1]}`);
  erwarte(u[1] === tag && b[1] === tag, `${name}: neu ist nicht der Berliner Tag`);
}

// ---------- 2. athlet_belastung: Einheit am Berliner Tag ----------
console.log("\n2. athlet_belastung als Athlet P: steht die Einheit vom Berliner Tag in der Liste?");
console.log("   (eingefuegt in der Transaktion: daily_loads fuer P am Berliner Tag, 60 min; zurueckgerollt)");
console.log("   Zeitpunkt | Tag | alt: Tag drin / juengster Tag | neu: Tag drin / juengster Tag");
for (const [name, T, tag] of ZEITEN) {
  const vorher = `insert into public.daily_loads (player_id, log_date, session_no, duration_min, rpe) values ('${K.P}', '${tag}', 1, 60, 5);`;
  const satz = (f) => `select (select count(*) from jsonb_array_elements(${f}) e where e->>'datum' = '${tag}') > 0, (select max(e->>'datum') from jsonb_array_elements(${f}) e)`;
  const a = nachStrich(als(K.P, T, vorher, `${satz(`probe_0156.ab_alt('${K.P}')`)};`));
  const n = nachStrich(als(K.P, T, vorher, `${satz(`probe_0156.ab_neu('${K.P}')`)};`));
  console.log(`   ${name} | ${tag} | ${a} | ${n}`);
  erwarte(n.startsWith("t|"), `${name}: neu zeigt die Einheit vom Berliner Tag nicht`);
  const nacht = /00:30|01:30/.test(name);
  erwarte(nacht ? a.startsWith("f|") : a.startsWith("t|"), `${name}: alt ${nacht ? "zeigt die Einheit (erwartet: fehlt)" : "zeigt die Einheit nicht"}`);
}

// ---------- 3. set_player_meta: der 8. Geburtstag ----------
console.log("\n3. set_player_meta als Athletiktrainer fuer P: Geburtsdatum genau 8 Jahre vor dem Berliner Tag");
console.log("   Zeitpunkt | Geburtsdatum | alt | neu");
for (const [name, T, tag] of ZEITEN) {
  const geb = `${Number(tag.slice(0, 4)) - 8}${tag.slice(4)}`;
  const satz = (f) => `select ${f}('${K.P}', '${geb}', true, null, false);`;
  const a = nachStrich(als(K.AT, T, "", satz("probe_0156.spm_alt")));
  const n = nachStrich(als(K.AT, T, "", satz("probe_0156.spm_neu")));
  console.log(`   ${name} | ${geb} | ${a} | ${n}`);
  erwarte(n === "ok", `${name}: neu lehnt den 8. Geburtstag ab`);
  const nacht = /00:30|01:30/.test(name);
  erwarte(a === (nacht ? "birthdate" : "ok"), `${name}: alt gibt ${a}`);
}
{
  // Grenzfall: Geburtsdatum = Berliner Tag selbst. Beide lehnen ab (alt:
  // "Zukunft" am UTC-Vortag, neu: Alter 0) - gleiches Ergebnis, anderer Grund.
  const [name, T, tag] = ZEITEN[0];
  const a = nachStrich(als(K.AT, T, "", `select probe_0156.spm_alt('${K.P}', '${tag}', true, null, false);`));
  const n = nachStrich(als(K.AT, T, "", `select probe_0156.spm_neu('${K.P}', '${tag}', true, null, false);`));
  console.log(`   ${name} | ${tag} (= Berliner Tag) | ${a} | ${n}`);
  erwarte(a === "birthdate" && n === "birthdate", "Geburtsdatum heute: nicht beide abgelehnt");
}

// ---------- 4. Mittag: dasselbe Ergebnis fuer jede Rolle ----------
const ROLLEN = [
  ["Athlet P selbst", K.P], ["Athletiktrainer (Mannschaft von P)", K.AT], ["Trainer (Mannschaft von P)", K.TR],
  ["Physio", K.PH], ["Admin", K.AD], ["Athlet Q, gleiche Mannschaft", K.Q],
  ["Athlet Q als angenommener Freund", K.Q, `insert into public.friendships (requester_id, addressee_id, status) values ('${K.Q}', '${K.P}', 'accepted');`],
  ["Athlet F, andere Mannschaft", K.F], ["service_role", "service_role"], ["anon", "anon"],
];
for (const [mname, T, tag] of [ZEITEN[2], ZEITEN[6]]) {
  // Die Demodaten beginnen im November: Fuer den Sommer stuenden sonst nur
  // leere Listen da. Je eine Einheit am Berliner Tag und 5 Tage davor, und
  // eine am Tag danach (darf nirgends erscheinen).
  const plus = (d, n) => new Date(Date.parse(`${d}T00:00:00Z`) + n * 86400000).toISOString().slice(0, 10);
  const basis = [0, -5, 1].map((n) => `insert into public.daily_loads (player_id, log_date, session_no, duration_min, rpe) values ('${K.P}', '${plus(tag, n)}', 4, 45, 4);`).join("\n");
  console.log(`\n4. ${mname}: alt und neu je Rolle (athlet_belastung fuer P: Eintraege, Tage, juengster Tag, md5 der Antwort; set_player_meta fuer P: Antwort, danach Geburtsdatum/Groesse geschrieben oder unveraendert)`);
  for (const [rname, wer, extra = ""] of ROLLEN) {
    // alt und neu in DERSELBEN Transaktion: Die eingefuegten Zeilen bekommen
    // eine zufaellige id, und die steht im Schluessel ('m:'||id). In zwei
    // Transaktionen waeren die md5 schon deshalb verschieden (erster Lauf).
    const abBeide = nachStrich(als(wer, T, basis + extra, `select jsonb_array_length(a), (select count(distinct e->>'datum') from jsonb_array_elements(a) e), (select max(e->>'datum') from jsonb_array_elements(a) e), md5(a::text), jsonb_array_length(n), md5(n::text), a = n from (select probe_0156.ab_alt('${K.P}') as a, probe_0156.ab_neu('${K.P}') as n) s;`));
    const ab = (f) => {
      if (abBeide.startsWith("FEHLER")) return abBeide;
      const t = abBeide.split("|");
      if (t[6] !== "t") return `alt ${t.slice(0, 4).join("|")} / neu ${t[4]}|${t[5]} UNGLEICH`;
      return t.slice(0, 4).join("|"); // gleich: dieselbe Zeile fuer alt und neu
    };
    const spm = (f) => nachStrich(als(wer, T, basis + extra, `select probe_0156.${f}('${K.P}', '2000-05-05', true, 181, true);\n\\echo +++\nreset role;\nselect case when birthdate = '2000-05-05' and height_cm = 181 then 'geschrieben' else 'unveraendert' end from public.profiles where id = '${K.P}';`)).replace(/\n\+\+\+\n/, " -> ");
    const [a1, n1, a2, n2] = [ab("ab_alt"), ab("ab_neu"), spm("spm_alt"), spm("spm_neu")];
    const gleich = a1 === n1 && a2 === n2;
    if (!gleich) abweichungen++;
    console.log(`   ${gleich ? "gleich" : "VERSCHIEDEN"} | ${rname} | belastung ${a1}${a1 === n1 ? "" : ` / neu ${n1}`} | meta ${a2}${a2 === n2 ? "" : ` / neu ${n2}`}`);
  }
}
console.log(abweichungen === 0 ? "\nalle Erwartungen erfuellt" : `\n${abweichungen} Abweichungen`);
process.exit(abweichungen === 0 ? 0 : 1);
