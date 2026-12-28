// Ersetzt in scripts/sicherheit/angriffe.mjs genau zwei Stellen (ath-dh4,
// critical Runde 1, Befund 1). Liest und schreibt die Datei selbst und gibt nur
// aus, wie oft jede alte Stelle vorkam: Der Kopf der Datei enthaelt eine
// Verbindung mit Demo-Zugangsdaten und soll in keiner Ausgabe stehen.
// Aufruf: node angriffe-aendern.mjs <pfad zu angriffe.mjs>
import { readFileSync, writeFileSync } from "node:fs";
const pfad = process.argv[2];
let text = readFileSync(pfad, "utf8");

const ersetzungen = [
  [
`    // „Keine Berechtigung“: die eigene Pruefung einer security-definer-Funktion
    // (setze_tageswerte_einrichtung, 0151/0158), die an den Zeilenregeln vorbei
    // schreibt und deshalb selbst abweist (ath-cs5).
    if (/permission denied|row-level security|koennen nicht|Keine Berechtigung/.test(m)) return "gesperrt";`,
`    // „Keine Berechtigung“: die eigene Pruefung einer security-definer-Funktion
    // (setze_tageswerte_einrichtung, 0151/0158), die an den Zeilenregeln vorbei
    // schreibt und deshalb selbst abweist (ath-cs5).
    // „you don't own it“: die Eigentuemerregel von pg_cron in cron.alter_job.
    // Ohne sie endete die Probe „haelt den Loeschauftrag an“ als „Probe selbst
    // fehlerhaft“, sobald jemand EXECUTE auf alter_job vergibt (ath-dh4, critical
    // Runde 1).
    if (/permission denied|row-level security|koennen nicht|Keine Berechtigung|does not exist or you don't own it/.test(m)) return "gesperrt";`,
  ],
  [
`// ath-dh4 (0159): Die Loeschung laeuft als taeglicher pg_cron-Auftrag. 0139 gab
// service_role die Funktion, 0159 nimmt sie (kein Weg der App ruft sie).
// cron.schedule und cron.unschedule haben auf Supabase EXECUTE fuer PUBLIC,
// vergeben von supabase_admin; postgres kann es nicht entziehen. Sperren muss
// die fehlende USAGE am Schema cron: Diese Proben rufen die Funktionen
// wirklich auf, statt nur die Rechteliste zu lesen.
angriff("service_role loest Nachweis-Loeschung aus", als("service_role", "select vbg_purge_consent_proof()"));
const loeschAuftrag = ein("select count(*)||' '||coalesce(min(jobid)::text,'') from cron.job where jobname='vbg_nachweise_loeschen'").split(" ");
// Ohne den Auftrag gaebe es nichts anzugreifen: „entfernt“ und „haelt an“
// muessen an den Rechten scheitern, nicht an einem fehlenden Auftrag (Satz 4).
// Gegenprobe mit USAGE am Schema: alle Saetze gehen durch (Bericht storage ath-dh4).
erlaubt("Loeschauftrag vbg_nachweise_loeschen genau einmal geplant", loeschAuftrag[0] === "1" ? 1 : 0);
for (const [wer, name] of [["anon", "Unangemeldeter"], [spieler, "Spieler"], [at, "Athletiktrainer"], ["service_role", "service_role"]]) {
  angriff(\`\${name} plant einen cron-Auftrag\`, als(wer, "select cron.schedule('probe_angriff', '* * * * *', 'select 1')"));
  angriff(\`\${name} entfernt den Loeschauftrag\`, als(wer, "select cron.unschedule('vbg_nachweise_loeschen')"));
  angriff(\`\${name} haelt den Loeschauftrag an\`, als(wer, \`select cron.alter_job(\${loeschAuftrag[1] || 0}, active := false)\`));
  angriff(\`\${name} liest die cron-Auftraege\`, als(wer, "select jobid from cron.job"));
}`,
`// ath-dh4 (0159): Die Loeschung laeuft als taeglicher pg_cron-Auftrag. 0139 gab
// service_role die Funktion, 0159 nimmt sie (kein Weg der App ruft sie).
// cron.schedule und cron.unschedule haben auf Supabase EXECUTE fuer PUBLIC,
// vergeben von supabase_admin; postgres kann es nicht entziehen. Sperren muss
// die fehlende USAGE am Schema cron: Diese Proben rufen die Funktionen
// wirklich auf, statt nur die Rechteliste zu lesen.
angriff("service_role loest Nachweis-Loeschung aus", als("service_role", "select vbg_purge_consent_proof()"));
const loeschAuftrag = ein("select count(*)||' '||coalesce(min(jobid)::text,'') from cron.job where jobname='vbg_nachweise_loeschen'").split(" ");
// Ohne den Auftrag gaebe es nichts anzugreifen: „entfernt“ und „haelt an“
// muessen an den Rechten scheitern, nicht an einem fehlenden Auftrag (Satz 4).
// Welcher Riegel welche Probe haelt, gemessen mit der Gegenprobe
// evidence/ath-dh4/gegenprobe-cron-3.mjs (ath-dh4, storage Durchgang 2): je Rolle
// dieselben vier Saetze, je Variante ein Riegel geoeffnet, zurueckgerollt.
// - „plant“: nur USAGE am Schema cron (0159). Mit USAGE OFFEN fuer alle vier.
// - „liest“, service_role: nur USAGE (BYPASSRLS). Mit USAGE OFFEN.
// - „liest“, die drei anderen: USAGE und die Zeilenregel von pg_cron auf
//   cron.job (username = current_user; SELECT hat PUBLIC). Mit USAGE allein 0,
//   also abgewehrt; OFFEN erst ohne die Zeilenregel.
// - „entfernt“ (unschedule ueber die jobid): USAGE und DELETE auf cron.job, das
//   pg_cron von Fremden verlangt und das nur supabase_admin vergeben kann. Mit
//   USAGE allein gesperrt; OFFEN erst mit DELETE dazu. Ueber den Namen wuerde
//   pg_cron nur eigene Auftraege suchen und mit „could not find valid entry“
//   abbrechen, die Probe also nie rot, sondern kaputt (critical Runde 1).
// - „haelt an“ (alter_job): USAGE, EXECUTE auf alter_job (0159 prueft beides)
//   und die Eigentuemerregel von pg_cron. Mit USAGE allein oder mit EXECUTE dazu
//   gesperrt; OFFEN erst, wenn der Auftrag der Rolle gehoert.
// Den Riegel, den 0159 setzt, pruefen also „plant“ (alle) und „liest“
// (service_role). Die uebrigen elf pruefen Riegel von pg_cron und Supabase,
// die 0159 nicht setzt; sie stehen hier, weil die Loeschung an ihnen haengt.
erlaubt("Loeschauftrag vbg_nachweise_loeschen genau einmal geplant", loeschAuftrag[0] === "1" ? 1 : 0);
for (const [wer, name] of [["anon", "Unangemeldeter"], [spieler, "Spieler"], [at, "Athletiktrainer"], ["service_role", "service_role"]]) {
  angriff(\`\${name} plant einen cron-Auftrag\`, als(wer, "select cron.schedule('probe_angriff', '* * * * *', 'select 1')"));
  angriff(\`\${name} entfernt den Loeschauftrag\`, als(wer, \`select cron.unschedule(\${loeschAuftrag[1] || 0}::bigint)\`));
  angriff(\`\${name} haelt den Loeschauftrag an\`, als(wer, \`select cron.alter_job(\${loeschAuftrag[1] || 0}, active := false)\`));
  angriff(\`\${name} liest die cron-Auftraege\`, als(wer, "select jobid from cron.job"));
}`,
  ],
];
for (const [alt, neu] of ersetzungen) {
  const n = text.split(alt).length - 1;
  console.log(`alte Stelle ${ersetzungen.findIndex((e) => e[0] === alt) + 1}: ${n}x`);
  if (n !== 1) { console.log("nicht genau einmal, nichts geschrieben"); process.exit(1); }
  text = text.replace(alt, () => neu);
}
writeFileSync(pfad, text);
console.log("geschrieben");
