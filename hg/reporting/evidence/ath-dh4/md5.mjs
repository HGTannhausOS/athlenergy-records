// Rechnet die md5-Werte nach, die 0159 und ihr Rueckweg fuer den Rumpf von
// vbg_purge_consent_proof erwarten: md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')).
// btrim ohne zweites Argument entfernt nur Leerzeichen; Postgres-\s = [ \t\n\r\f\v].
import { readFileSync } from "node:fs";
import { createHash } from "node:crypto";
const repo = "/Users/lukaslue/orca/workspaces/athlenergy/ath-dh4-crit";
function ruempfe(datei) {
  const t = readFileSync(`${repo}/${datei}`, "utf8");
  const aus = [];
  let i = 0;
  for (;;) {
    const a = t.indexOf("create or replace function public.vbg_purge_consent_proof()", i);
    if (a < 0) break;
    const s = t.indexOf("$$", a) + 2;
    const e = t.indexOf("$$", s);
    const src = t.slice(s, e);
    const norm = src.replace(/^ +| +$/g, "").replace(/[ \t\n\r\f\v]+/g, " ");
    aus.push(createHash("md5").update(norm).digest("hex"));
    i = e;
  }
  return aus;
}
for (const d of ["supabase/migrations/0093_vbg_consent_legal.sql", "supabase/migrations/0159_nachweise_loeschen.sql", "supabase/rueckweg/0159_rueckweg.sql"])
  console.log(d, ruempfe(d).join(" "));
// Kommentar aus 0093 und Rueckweg gleich?
const k = (d) => { const t = readFileSync(`${repo}/${d}`, "utf8"); const a = t.indexOf("comment on function public.vbg_purge_consent_proof() is"); return t.slice(a, t.indexOf("';", a)); };
console.log("kommentar 0093 == rueckweg:", k("supabase/migrations/0093_vbg_consent_legal.sql") === k("supabase/rueckweg/0159_rueckweg.sql"));
