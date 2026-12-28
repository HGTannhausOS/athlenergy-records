// Baut Zusatz-SQL fuer messwerte-rechte.mjs --zusatz (laeuft IN dessen
// Transaktion, darum ohne begin/commit).
//   node zusatz-bauen.mjs <rueckweg-0158.sql> <ziel-ordner>
import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";
const [rueckweg, ziel] = process.argv.slice(2);
const s = readFileSync(rueckweg, "utf8");
const a = s.indexOf("\nbegin;\n"), e = s.lastIndexOf("\ncommit;");
if (a < 0 || e < 0) throw new Error("begin/commit nicht gefunden");
writeFileSync(join(ziel, "zusatz-vor-0158.sql"), s.slice(0, a) + "\n" + s.slice(a + 8, e) + "\n");
// Mutante: can_plan_team laesst den Athletiktrainer auch ueber
// profiles.team_id planen (eine Regel, die team_id ohne staff_teams fragt).
writeFileSync(join(ziel, "zusatz-mutante-at-team.sql"), `
create or replace function public.can_plan_team(t uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.profiles me
    where me.id = auth.uid()
      and (me.role::text = 'admin'
        or (me.role::text = 'athletic_trainer' and t is not null
            and (me.team_id = t or exists (select 1 from public.staff_teams st where st.profile_id = me.id and st.team_id = t))))
  );
$$;
`);
console.log("geschrieben: zusatz-vor-0158.sql, zusatz-mutante-at-team.sql");
