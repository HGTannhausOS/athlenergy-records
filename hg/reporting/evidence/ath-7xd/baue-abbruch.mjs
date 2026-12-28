// Baut zwei Probedateien fuer den Abbruch von 0169 (critical ath-7xd Befund 4):
// eine Kopie von 0169 ohne ihre eigene Zeile "begin;" und "commit;", in einer
// aeusseren Transaktion, die die Einstellung an authenticator entfernt bzw.
// umbiegt und am Ende zurueckrollt. Prueft, dass genau je eine Zeile
// entfernt wurde, sonst Abbruch (die Kopie haette sonst ihr eigenes commit).
import { readFileSync, writeFileSync } from "node:fs";

const [quelle, ziel] = process.argv.slice(2);
const zeilen = readFileSync(quelle, "utf8").split("\n");
const begins = zeilen.flatMap((z, i) => (z === "begin;" ? [i] : []));
const commits = zeilen.flatMap((z, i) => (z === "commit;" ? [i] : []));
if (begins.length !== 1 || commits.length !== 1) {
  console.error(`erwartet je 1, gefunden begin ${begins.length}, commit ${commits.length}`);
  process.exit(1);
}
const kopie = zeilen.filter((_, i) => i !== begins[0] && i !== commits[0]).join("\n");
if (/^\s*(begin|commit|rollback|end)\s*;\s*$/im.test(kopie.replace(/\$[a-z_]*\$[\s\S]*?\$[a-z_]*\$/gi, ""))) {
  console.error("Kopie enthaelt ausserhalb der Dollar-Bloecke noch eine Transaktionszeile");
  process.exit(1);
}

const kopf = (titel, eingriff) => `-- ${titel}
\\pset footer off
\\echo '=== ${titel} ==='
begin;
${eingriff}
\\echo '--- Einstellung an authenticator in dieser Transaktion:'
select coalesce(s.setdatabase::text, '-') as db, c as einstellung
  from pg_db_role_setting s cross join lateral unnest(s.setconfig) c
 where s.setrole = 'authenticator'::regrole and c like 'pgrst.%';
\\echo '--- Kopie von 0169 ohne begin/commit:'
`;
const fuss = `
\\echo '--- aeussere Transaktion:'
rollback;
`;

writeFileSync(`${ziel}/abbruch-ohne.sql`,
  kopf("0169 ohne Einstellung", "alter role authenticator reset pgrst.db_pre_request;") + kopie + fuss);
writeFileSync(`${ziel}/abbruch-anders.sql`,
  kopf("0169 mit Einstellung auf eine andere Funktion",
    "alter role authenticator set pgrst.db_pre_request = 'public.andere_pruefung';") + kopie + fuss);
console.log(`entfernt: Zeile ${begins[0] + 1} (begin;), Zeile ${commits[0] + 1} (commit;); ${zeilen.length} -> ${zeilen.length - 2} Zeilen`);
