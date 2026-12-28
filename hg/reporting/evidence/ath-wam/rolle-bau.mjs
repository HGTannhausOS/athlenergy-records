// storage ath-wam Durchgang 2: Baut je eine psql-Eingabe, die 0168 in einer
// Sitzung einspielt, die schon mit `set role` ankam, und die Rolle vorher und
// nachher zeigt. Aufruf: node rolle-bau.mjs <repo>
import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";
const repo = process.argv[2];
const aus = import.meta.dirname;
const neu = readFileSync(join(repo, "supabase/migrations/0168_deaktiviert_liest_nichts.sql"), "utf8");
const alt = readFileSync(join(aus, "0168-alt.sql"), "utf8");
const kopf = (mitSetRole) => `\\set ON_ERROR_STOP 1
${mitSetRole ? "set role postgres;" : ""}
select 'vorher' as stand, current_user, session_user, current_setting('role') as rolle_einstellung;
`;
const fuss = `
select 'nachher' as stand, current_user, session_user, current_setting('role') as rolle_einstellung;
select 'einstellung' as stand, array_to_string(setconfig, ',') from pg_db_role_setting where setrole = 'authenticator'::regrole and setdatabase = 0;
`;
writeFileSync(join(aus, "rolle-alt-mit-set-role.sql"), kopf(true) + alt + fuss);
writeFileSync(join(aus, "rolle-neu-mit-set-role.sql"), kopf(true) + neu + fuss);
writeFileSync(join(aus, "rolle-neu-ohne-set-role.sql"), kopf(false) + neu + fuss);
console.log("gebaut: rolle-alt-mit-set-role.sql, rolle-neu-mit-set-role.sql, rolle-neu-ohne-set-role.sql");
