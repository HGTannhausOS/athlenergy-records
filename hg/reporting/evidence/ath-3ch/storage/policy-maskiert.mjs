// Zeigt team/stateful-commands.json mit geschwaerzten Mustern der Art value (scratch, storage 2).
import { readFileSync } from "node:fs";
const p = JSON.parse(readFileSync(process.argv[2], "utf8"));
const maske = (v) => {
  if (Array.isArray(v)) return v.map(maske);
  if (v && typeof v === "object") {
    if (v.kind === "value") return { ...v, pattern: `<value, Laenge ${String(v.pattern).length}>` };
    return Object.fromEntries(Object.entries(v).map(([k, w]) => [k, maske(w)]));
  }
  return v;
};
console.log(JSON.stringify(maske(p), null, 2));
