// Mutante: letzte Rueckkehr (nach anon) wieder `reset role`. Zurueckgerollt.
// Erwartet in einer Sitzung mit `set role postgres`: Abbruch mit
// „Rolle nach der Selbstpruefung supabase_admin statt postgres“.
import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";
const repo = process.argv[2];
const aus = import.meta.dirname;
const mig = readFileSync(join(repo, "supabase/migrations/0168_deaktiviert_liest_nichts.sql"), "utf8");
const rumpf = mig.split("\n").filter((z) => z !== "begin;" && z !== "commit;").join("\n");
const anker = "    execute format('set local role %I', ich);\n    perform set_config('request.jwt.claims', '', true);";
const n = rumpf.split(anker).length - 1;
if (n !== 1) throw new Error(`Anker ${n}-mal statt einmal`);
const s = rumpf.replace(anker, () => "    execute 'reset role';\n    perform set_config('request.jwt.claims', '', true);");
writeFileSync(join(aus, "rolle-mutante.sql"), `\\set ON_ERROR_STOP 0\nset role postgres;\nbegin;\n${s}\nrollback;\nselect 'nachher' as stand, current_user, session_user;\n`);
console.log("gebaut: rolle-mutante.sql");
