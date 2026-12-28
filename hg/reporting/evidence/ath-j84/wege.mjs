// Misst die drei Wege, ein Konto zu loeschen, mit echtem COMMIT (ath-j84, nach 0167),
// gegen die LOKALE Datenbank. Laeuft nur ueber scripts/stack-env.sh (URL und Schluessel
// kommen aus der Umgebung und werden nie ausgegeben). Wegwerfkonten mit zufaelligem
// Passwort, das nur in diesem Prozess existiert. Am Ende raeumt das Skript alles weg
// und zaehlt nach.
//   scripts/stack-env.sh node <scratch>/wege.mjs
import { createRequire } from "node:module";
import { execFileSync } from "node:child_process";
import { randomBytes, randomUUID } from "node:crypto";

const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-j84/";
const { createClient } = createRequire(WT + "package.json")("@supabase/supabase-js");
const URL_ = process.env.SUPABASE_URL || process.env.NEXT_PUBLIC_SUPABASE_URL || "";
const SRK = process.env.SUPABASE_SERVICE_ROLE_KEY || "";
const ANON = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || "";
if (!/^https?:\/\/(127\.0\.0\.1|localhost)(:\d+)?(\/|$)/.test(URL_) || !SRK || !ANON) {
  console.error("Nur gegen die lokale Supabase ueber scripts/stack-env.sh");
  process.exit(2);
}
const opts = { auth: { persistSession: false, autoRefreshToken: false } };
const dienst = createClient(URL_, SRK, opts);
const psql = (sql) => execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-AtX", "-v", "ON_ERROR_STOP=1"], { input: sql, stdio: ["pipe", "pipe", "pipe"] }).toString().trim();
const psqlFehler = (sql) => {
  try { return { ok: true, aus: psql(sql) }; }
  catch (e) { return { ok: false, aus: String(e.stdout ?? "").trim(), fehler: String(e.stderr ?? "").trim() }; }
};
const zeige = (titel, o) => console.log(`${titel}: ${JSON.stringify(o)}`);

const tag = randomBytes(3).toString("hex");
const konten = {};
async function anlegen(kurz, rolle) {
  const pw = randomBytes(24).toString("base64url");
  const email = `probe-wege-${kurz}-${tag}@example.invalid`;
  const { data, error } = await dienst.auth.admin.createUser({ email, password: pw, email_confirm: true });
  if (error) throw new Error(`createUser ${kurz}: ${error.message}`);
  const id = data.user.id;
  psql(`update public.profiles set role='${rolle}', name='Probe ${kurz}' where id='${id}';`);
  konten[kurz] = { id, email, pw };
  return id;
}
async function anmelden(kurz) {
  const c = createClient(URL_, ANON, opts);
  const { error } = await c.auth.signInWithPassword({ email: konten[kurz].email, password: konten[kurz].pw });
  if (error) throw new Error(`Anmelden ${kurz}: ${error.message}`);
  return c;
}
const stand = (id, extra = "") => psql(`select
  (select count(*) from auth.users where id='${id}') || '|' ||
  (select count(*) from public.profiles where id='${id}') || '|' ||
  (select count(*) from auth.sessions where user_id='${id}') || '|' ||
  (select count(*) from auth.identities where user_id='${id}') || '|' ||
  (select count(*) from auth.refresh_tokens where user_id::text='${id}')${extra};`);
const STAND = "Konto|Profil|Sitzungen|Identitaeten|Refresh-Tokens";

const vorher = psql("select (select count(*) from auth.users) || '|' || (select count(*) from public.profiles) || '|' || (select count(*) from public.akte_access_log) || '|' || (select count(*) from public.anamnesis_templates) || '|' || (select count(*) from public.anamnesis_records);");
console.log(`VORHER auth.users|profiles|akte_access_log|anamnesis_templates|anamnesis_records = ${vorher}`);

const X = psql("select id from public.profiles where role='player' and username is distinct from 'demo_aaron.mayer48' order by id limit 1;");
const B = await anlegen("b", "physio");
const C = await anlegen("c", "physio");
const D = await anlegen("d", "admin");
const sitzungB = await anmelden("b");
const sitzungD = await anmelden("d");
const L = randomUUID(), T = randomUUID(), R = randomUUID();
psql(`insert into public.akte_access_log(id, actor_id, player_id, action) values ('${L}', '${B}', '${X}', 'view');
insert into public.anamnesis_templates(id, owner_id, name, schema) values ('${T}', '${B}', 'Probe', '[]');
insert into public.anamnesis_records(id, player_id, template_id) values ('${R}', '${X}', '${T}');`);
const zeileB = ` || '|' || (select count(*) from public.akte_access_log where id='${L}') || '|' || (select count(*) from public.anamnesis_templates where id='${T}') || '|' || (select count(*) from public.anamnesis_records where id='${R}')`;
const STAND_B = `${STAND}|Protokollzeile|Vorlage|Bogen`;
console.log(`B vorher ${STAND_B} = ${stand(B, zeileB)}`);

// Weg 1: Anmeldedienst (wie src/lib/staff/loeschen.ts, admin/players/actions.ts)
{
  const res = await dienst.auth.admin.deleteUser(B);
  const e = res.error;
  zeige("WEG 1 auth.admin.deleteUser(B)", e ? { name: e.name, status: e.status, code: e.code ?? null, message: e.message } : { ok: true, user: res.data?.user?.id ?? null });
  console.log(`WEG 1 danach ${STAND_B} = ${stand(B, zeileB)}`);
  const { error: eSitz } = await sitzungB.auth.getUser();
  zeige("WEG 1 Sitzung von B gilt noch (getUser mit Bs Token)", { gilt: !eSitz, fehler: eSitz?.message ?? null });
}
// Weg 2: PostgREST, DELETE auf profiles
{
  const r = await sitzungD.from("profiles").delete().eq("id", B).select("id");
  zeige("WEG 2a PostgREST als Admin DELETE /profiles?id=eq.B", { status: r.status, code: r.error?.code ?? null, message: r.error?.message ?? null, details: r.error?.details ?? null, zeilen: r.data?.length ?? null });
  console.log(`WEG 2a danach ${STAND_B} = ${stand(B, zeileB)}`);
  const s = await dienst.from("profiles").delete().eq("id", B).select("id");
  zeige("WEG 2b PostgREST als service_role DELETE /profiles?id=eq.B", { status: s.status, code: s.error?.code ?? null, message: s.error?.message ?? null, details: s.error?.details ?? null, zeilen: s.data?.length ?? null });
  console.log(`WEG 2b danach ${STAND_B} = ${stand(B, zeileB)}`);
}
// Weg 3: SQL auf auth.users mit COMMIT
{
  const r = psqlFehler(`begin;\ndelete from auth.users where id='${B}';\nselect 'nach delete, vor commit: profil=' || count(*) from public.profiles where id='${B}';\ncommit;`);
  zeige("WEG 3 SQL begin; delete from auth.users; commit;", { ok: r.ok, aus: r.aus, fehler: r.fehler?.split("\n").filter((z) => /ERROR|DETAIL|HINT/.test(z)) ?? null });
  console.log(`WEG 3 danach ${STAND_B} = ${stand(B, zeileB)}`);
}
// Vorlage loeschen ueber PostgREST (benutzt)
{
  const r = await sitzungB.from("anamnesis_templates").delete().eq("id", T).select("id");
  zeige("VORLAGE benutzt, PostgREST als Eigentuemer B", { status: r.status, code: r.error?.code ?? null, message: r.error?.message ?? null, details: r.error?.details ?? null, zeilen: r.data?.length ?? null });
  const s = await sitzungD.from("anamnesis_templates").delete().eq("id", T).select("id");
  zeige("VORLAGE benutzt, PostgREST als Admin D", { status: s.status, code: s.error?.code ?? null, message: s.error?.message ?? null, details: s.error?.details ?? null, zeilen: s.data?.length ?? null });
  console.log(`VORLAGE danach Vorlage|Bogen = ${psql(`select (select count(*) from public.anamnesis_templates where id='${T}') || '|' || (select count(*) from public.anamnesis_records where id='${R}');`)}`);
}
// Leeres Konto C
{
  const res = await dienst.auth.admin.deleteUser(C);
  zeige("LEER auth.admin.deleteUser(C)", res.error ? { status: res.error.status, code: res.error.code ?? null, message: res.error.message } : { ok: true });
  console.log(`LEER danach ${STAND} = ${stand(C)}`);
}
// Aufraeumen: Bogen, Vorlage, Protokollzeile weg, dann B und D
psql(`delete from public.anamnesis_records where id='${R}';
delete from public.anamnesis_templates where id='${T}';
delete from public.akte_access_log where id='${L}';`);
for (const k of ["b", "d"]) {
  const res = await dienst.auth.admin.deleteUser(konten[k].id);
  zeige(`AUFRAEUMEN deleteUser(${k.toUpperCase()}) ohne Eintraege`, res.error ? { status: res.error.status, code: res.error.code ?? null, message: res.error.message } : { ok: true });
  console.log(`AUFRAEUMEN ${k.toUpperCase()} danach ${STAND} = ${stand(konten[k].id)}`);
}
const nachher = psql("select (select count(*) from auth.users) || '|' || (select count(*) from public.profiles) || '|' || (select count(*) from public.akte_access_log) || '|' || (select count(*) from public.anamnesis_templates) || '|' || (select count(*) from public.anamnesis_records);");
console.log(`NACHHER auth.users|profiles|akte_access_log|anamnesis_templates|anamnesis_records = ${nachher} (${nachher === vorher ? "gleich" : "ABWEICHUNG"})`);
process.exit(nachher === vorher ? 0 : 1);
