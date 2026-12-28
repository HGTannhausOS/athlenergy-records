// Zaehne der Vor- und Selbstpruefung von 0167: Kopien mit eingefuegter Aenderung, `commit;` am Ende
// durch `rollback;` ersetzt (die lokale DB bleibt, wie sie ist). Ausgabe: die ERROR-Zeile je Mutante.
import { readFileSync } from "node:fs";
import { execFileSync } from "node:child_process";
const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-j84/";
const orig = readFileSync(WT + "supabase/migrations/0167_konto_mit_eintraegen.sql", "utf8");
const VOR = "-- ---------- Vorher: Stand pruefen, sonst Abbruch ohne Aenderung ----------";
const SELBST = "-- ---------- Selbstpruefung, sonst Abbruch ----------";
if (orig.split(VOR).length !== 2 || orig.split(SELBST).length !== 2 || !orig.trimEnd().endsWith("commit;")) throw new Error("Anker fehlen");
const ohneCommit = orig.trimEnd().replace(/commit;$/, "rollback;\n");
const lauf = (name, wo, sql, vorab = "") => {
  // Ersetzung als Funktion: sonst wird `$$` im SQL zu `$` (erster Lauf: Syntaxfehler statt Messung).
  const s = ohneCommit.replace(wo, () => `${sql}\n${wo}`).replace(VOR, () => `${vorab}\n${VOR}`);
  try {
    execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-AtX", "-v", "ON_ERROR_STOP=1"], { input: s, stdio: ["pipe", "pipe", "pipe"] });
    console.log(`${name}: KEIN ABBRUCH`);
  } catch (e) {
    console.log(`${name}: ${String(e.stderr).split("\n").filter((z) => /ERROR|^  \S/.test(z)).join(" / ")}`);
  }
};
lauf("MV-0 heil (Kopie mit rollback)", SELBST, "");
lauf("MV-1 templates.owner_id auf cascade, zwischen Vor- und Selbstpruefung", SELBST,
  "alter table public.templates drop constraint templates_owner_id_fkey, add constraint templates_owner_id_fkey foreign key (owner_id) references public.profiles(id) on delete cascade;");
lauf("MV-2 UPDATE fuer authenticated zurueck", SELBST, "grant update on public.cycle_access_log to authenticated;");
lauf("MV-3 Ausloeser auf cycle_access_log", SELBST,
  "create function public.zz_t() returns trigger language plpgsql as $$ begin return new; end $$; create trigger zz before insert on public.cycle_access_log for each row execute function public.zz_t();");
lauf("MV-3b Ausloeser auf cycle_access_log, Funktion schon vor dem Schnappschuss da", SELBST,
  "create trigger zz before insert on public.cycle_access_log for each row execute function public.zz_t();",
  "create function public.zz_t() returns trigger language plpgsql as $$ begin return new; end $$;");
lauf("MV-4 vbg_export_log.actor_id set null, vor der Vorpruefung", VOR,
  "alter table public.vbg_export_log drop constraint vbg_export_log_actor_id_fkey, add constraint vbg_export_log_actor_id_fkey foreign key (actor_id) references public.profiles(id) on delete set null;");
lauf("MV-5 ist_betreuerkonto mit anderem Rumpf, vor der Vorpruefung", VOR,
  "create or replace function public.ist_betreuerkonto(p_konto uuid) returns boolean language sql stable security definer set search_path = public as $$ select true $$;");
lauf("MV-6 Einfuegeregel ohne Rollenbedingung, zwischen Regeln und Selbstpruefung", SELBST,
  readFileSync("/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-j84/storage/mutante14-ohne-eigenrolle.sql", "utf8"));
lauf("MV-7 ist_betreuerkonto fuer anon ausfuehrbar", SELBST, "grant execute on function public.ist_betreuerkonto(uuid) to anon;");
lauf("MV-8 injury_notes.author_id initially immediate, zwischen", SELBST, "alter table public.injury_notes alter constraint injury_notes_author_id_fkey deferrable initially immediate;");
