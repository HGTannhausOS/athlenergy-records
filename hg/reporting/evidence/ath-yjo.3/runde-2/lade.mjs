// Laedt Abschnitt 2/3 einer Fassung von scripts/test-migrations.mjs als Funktionen,
// wahlweise mit Aenderungen (Mutanten der Pruefung), und laesst Selbsttest und
// echten Lauf laufen. Liest den Worktree nur; schreibt nichts.
import { readFileSync, readdirSync } from "node:fs";
import { join } from "node:path";

export const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-yjo3-crit2";
export const SCR = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-yjo3-crit2/critical";

export function quelle(fassung) {
  if (fassung === "v2") return readFileSync(join(WT, "scripts/test-migrations.mjs"), "utf8");
  if (fassung === "v1") return readFileSync(join(SCR, "v1.mjs.txt"), "utf8");
  throw new Error(fassung);
}

/** edits: [[alt, neu], ...], jedes alt genau einmal im Stueck. */
export function lade(text, edits = []) {
  const zeilen = text.split("\n");
  const von = (re) => zeilen.findIndex((z) => re.test(z));
  const helfer = zeilen.slice(von(/^const nurCode = /), von(/^const nurCodeOhneQuotes/) + 1).join("\n");
  const a = von(/^const EXEMPT = new Map/);
  const b = von(/^\/\/ Selbsttest mit heiler und kaputter Fassung, bei jedem Lauf, wie Abschnitt 4/);
  const c = zeilen.findIndex((z, i) => i > b && /^const all = files\.map/.test(z));
  let kern = zeilen.slice(a, b).join("\n");
  let selbst = zeilen.slice(b, c).join("\n");
  for (const [alt, neu] of edits) {
    const n1 = kern.split(alt).length - 1;
    const n2 = selbst.split(alt).length - 1;
    if (n1 + n2 !== 1) throw new Error(`Edit trifft ${n1 + n2}x: ${alt.slice(0, 60)}`);
    if (n1) kern = kern.replace(alt, () => neu); else selbst = selbst.replace(alt, () => neu);
  }
  const fn = new Function(`${helfer}\n${kern}\nreturn { pruefeFunktionen, leseDatei, EXEMPT, argTypen, nurCodeOhneQuotes };`);
  const api = fn();
  const selbsttest = () => {
    const rot = [];
    const ok = (label, cond, hint) => { if (!cond) rot.push(`${label} :: ${hint}`); };
    new Function("pruefeFunktionen", "ok", selbst)(api.pruefeFunktionen, ok);
    return rot;
  };
  return { ...api, selbsttest };
}

export function migrationen() {
  const dir = join(WT, "supabase/migrations");
  return readdirSync(dir).filter((f) => f.endsWith(".sql")).sort().map((f) => ({ f, s: readFileSync(join(dir, f), "utf8") }));
}

export function appRuft() {
  const root = join(WT, "src");
  const q = readdirSync(root, { recursive: true })
    .filter((p) => typeof p === "string" && /\.(ts|tsx)$/.test(p))
    .map((p) => { try { return readFileSync(join(root, p), "utf8"); } catch { return ""; } })
    .join("\n");
  return (name) => new RegExp(`rpc\\(\\s*["'\`]${name}["'\`]`).test(q);
}
