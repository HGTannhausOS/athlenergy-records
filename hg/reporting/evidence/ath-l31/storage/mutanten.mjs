// Gegenprobe zur Selbstpruefung von 0170: drei falsche Fassungen von
// konto_gesperrt (nur im Rumpf ersetzt), jede mit rollback statt commit.
// Aufruf: node mutanten.mjs <migration.sql> <zielordner>
import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";
const [quelle, ziel] = process.argv.slice(2);
const s = readFileSync(quelle, "utf8").replace(/^commit;$/m, "rollback;");
const von = s.indexOf("create or replace function public.konto_gesperrt(");
const bis = s.indexOf("comment on function public.konto_gesperrt", von);
const rumpf = s.slice(von, bis);
const mutanten = {
  "m1-join": [["left join public.teams t", "join public.teams t"], ["left join public.clubs c", "join public.clubs c"]],
  "m2-profilverein": [["c.id = t.club_id", "c.id = p.club_id"]],
  "m3-ohne-active": [["select p.active is false\n        or public.zugang_abgelaufen", "select public.zugang_abgelaufen"]],
};
for (const [name, ersetzungen] of Object.entries(mutanten)) {
  let r = rumpf;
  for (const [a, b] of ersetzungen) {
    if (!r.includes(a)) throw new Error(`${name}: „${a}“ nicht im Rumpf`);
    r = r.replace(a, b);
  }
  writeFileSync(join(ziel, `0170-${name}.sql`), s.slice(0, von) + r + s.slice(bis));
  console.log(`${name}: geschrieben`);
}
