// Probe des Fahrplans ath-4r3 auf dem LOKALEN Stack von athlenergy.
// Verbindung nur ueber `docker exec` in den Container supabase_db_athlenergy
// (lokaler Socket, Rolle postgres) – keine URL, kein Passwort, kein Schluessel.
// Vor jedem Aufruf wird geprueft, dass der Container dieses Projekts ist
// (Port 55322), nie physyncs Stack (5432x).
//
//   node probe.mjs datei <sql-datei> [--einzeln]   Datei einspielen: psql -v ON_ERROR_STOP=1 -1
//                                                  (--einzeln: ohne -1, fuer Dateien mit begin/commit)
//   node probe.mjs abfrage <name>                  Abfrage aus docs/grosses-update.md, woertlich
//   node probe.mjs sql "<sql>"                     eine Abfrage (nur lesend gedacht)
//   node probe.mjs fingerabdruck <ausgabe>         Schemaabdruck von public in eine Datei
//
// Ausgabe: der Exitcode von psql steht in der letzten Zeile („exit N“).
import { execFileSync, spawnSync } from "node:child_process";
import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

export const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-4r3-update-fahrplan";
const CONTAINER = "supabase_db_athlenergy";

function pruefeContainer() {
  const ports = execFileSync("docker", ["ps", "--filter", `name=^${CONTAINER}$`, "--format", "{{.Names}} {{.Ports}}"], { encoding: "utf8" }).trim();
  if (!ports.startsWith(`${CONTAINER} `) || !ports.includes(":55322->5432")) {
    throw new Error(`Container ${CONTAINER} mit Port 55322 laeuft nicht – abgebrochen`);
  }
}

/** psql im Container; sql kommt ueber stdin. */
export function psql(sql, { einzeln = false, args = [] } = {}) {
  pruefeContainer();
  const a = ["exec", "-i", CONTAINER, "psql", "-U", "postgres", "-d", "postgres", "-X", "-q", "-v", "ON_ERROR_STOP=1", ...args];
  if (!einzeln) a.push("-1");
  a.push("-f", "-");
  const r = spawnSync("docker", a, { input: sql, encoding: "utf8", maxBuffer: 64 * 1024 * 1024 });
  return { status: r.status, out: r.stdout, err: r.stderr };
}

/** Abfrage hinter `<!-- abfrage: name -->` aus dem Fahrplan, woertlich. */
export function abfrageAusFahrplan(name) {
  const text = readFileSync(join(WT, "docs/grosses-update.md"), "utf8");
  const marke = `<!-- abfrage: ${name} -->`;
  const i = text.indexOf(marke);
  if (i < 0 || text.indexOf(marke, i + 1) >= 0) throw new Error(`Abfrage ${name}: Marke fehlt oder doppelt`);
  const m = text.slice(i + marke.length).match(/^\s*```sql\n([\s\S]*?)\n```/);
  if (!m) throw new Error(`Abfrage ${name}: kein sql-Block direkt hinter der Marke`);
  return m[1];
}

export const FINGERABDRUCK = `
select 'policy' as art, tablename || '.' || policyname as name,
       concat_ws(' | ', cmd, permissive, roles::text, qual, with_check) as wert
  from pg_policies where schemaname = 'public'
union all
select 'function', p.proname || '(' || pg_get_function_identity_arguments(p.oid) || ')',
       concat_ws(' | ', md5(p.prosrc), p.prosecdef::text, p.provolatile::text, coalesce(p.proconfig::text, '-'),
                 coalesce(p.proacl::text, '-'), pg_get_function_result(p.oid), (select l.lanname from pg_language l where l.oid = p.prolang))
  from pg_proc p where p.pronamespace = 'public'::regnamespace
union all
select 'relacl', c.relname || ':' || c.relkind::text, coalesce(c.relacl::text, '-') || ' | rls=' || c.relrowsecurity::text || ' force=' || c.relforcerowsecurity::text
  from pg_class c where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'v', 'm', 'S', 'p')
union all
select 'column', c.relname || '.' || a.attname,
       concat_ws(' | ', row_number() over (partition by c.oid order by a.attnum)::text, format_type(a.atttypid, a.atttypmod),
                 a.attnotnull::text, coalesce(pg_get_expr(d.adbin, d.adrelid), '-'), coalesce(a.attacl::text, '-'),
                 coalesce(col_description(c.oid, a.attnum), '-'))
  from pg_attribute a join pg_class c on c.oid = a.attrelid
  left join pg_attrdef d on d.adrelid = a.attrelid and d.adnum = a.attnum
  where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'v', 'p') and a.attnum > 0 and not a.attisdropped
union all
select 'constraint', c.conrelid::regclass::text || '.' || c.conname, pg_get_constraintdef(c.oid)
  from pg_constraint c where c.connamespace = 'public'::regnamespace
union all
select 'trigger', t.tgrelid::regclass::text || '.' || t.tgname, pg_get_triggerdef(t.oid)
  from pg_trigger t join pg_class c on c.oid = t.tgrelid
  where c.relnamespace = 'public'::regnamespace and not t.tgisinternal
union all
select 'index', indexname, indexdef from pg_indexes where schemaname = 'public'
order by 1, 2;
`;

export function fingerabdruck() {
  const r = psql(FINGERABDRUCK, { args: ["-A", "-t", "-F", "\t"] });
  if (r.status !== 0) throw new Error(`Fingerabdruck: exit ${r.status}: ${r.err}`);
  return r.out;
}

if (import.meta.url === `file://${process.argv[1]}`) {
  const [cmd, a1, a2] = process.argv.slice(2);
  let r;
  if (cmd === "datei") {
    r = psql(readFileSync(a1, "utf8"), { einzeln: a2 === "--einzeln" });
  } else if (cmd === "abfrage") {
    r = psql(abfrageAusFahrplan(a1), { einzeln: true });
  } else if (cmd === "sql") {
    r = psql(a1, { einzeln: true });
  } else if (cmd === "fingerabdruck") {
    writeFileSync(a1, fingerabdruck());
    r = { status: 0, out: `geschrieben: ${a1}\n`, err: "" };
  } else {
    console.error("usage: node probe.mjs datei|abfrage|sql|fingerabdruck …");
    process.exit(2);
  }
  process.stdout.write(r.out);
  if (r.err) process.stdout.write(r.err.split("\n").filter((z) => !/^NOTICE|^DETAIL|^HINT/.test(z) || /0153|Konten|abgebrochen/.test(z)).join("\n"));
  console.log(`\nexit ${r.status}`);
  process.exit(r.status ?? 1);
}
