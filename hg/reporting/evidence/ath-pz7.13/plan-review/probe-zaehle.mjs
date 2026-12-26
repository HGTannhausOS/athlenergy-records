// Probe fuer critical-1 (ath-pz7.13, Planpruefung). Aendert nichts im Repo.
// Liest zaehle.mjs aus dem Worktree und prueft drei Fragen:
//  A. Was zaehlt das Werkzeug heute fuer die drei Layouts (echte Dateien)?
//  B. Sieht es eine Abfrage, die in eine Kind-Komponente (JSX) wandert?
//  C. Sieht es eine Abfrage hinter `const x = cache(async () => …)` in DERSELBEN Datei,
//     und hinter einem importierten `cache(...)`-Export?
const WT = process.argv[2];
const { analysiereSeite, echtesDateisystem } = await import(`${WT}/scripts/ladezeit/zaehle.mjs`);

// A
const fsEcht = echtesDateisystem(WT);
for (const l of ["admin", "hub", "trainer"]) {
  console.log(`A ${l}/layout.tsx`, JSON.stringify(analysiereSeite(fsEcht, `${WT}/src/app/${l}/layout.tsx`)));
}
console.log("A admin/planung/page.tsx", JSON.stringify(analysiereSeite(fsEcht, `${WT}/src/app/admin/planung/page.tsx`)));

// B und C: erfundenes Projekt
const R = "/fake";
const d = {
  "/fake/src/lib/rail.ts": `
    export async function railAthletes(sb, id) {
      const { data } = await sb.from("staff_teams").select("team_id").eq("profile_id", id);
      return sb.from("profiles").select("id").in("team_id", data);
    }`,
  // heute: Layout wartet auf die Liste
  "/fake/src/app/vorher/layout.tsx": `
    import { railAthletes } from "@/lib/rail";
    export default async function L({ children }) {
      const people = await railAthletes(sb, "x");
      return <div><Palette athletes={people} />{children}</div>;
    }`,
  // geplant: Liste in eigener Server-Komponente
  "/fake/src/app/nachher/AthletenLader.tsx": `
    import { railAthletes } from "@/lib/rail";
    export default async function AthletenLader() {
      const people = await railAthletes(sb, "x");
      return <Palette athletes={people} />;
    }`,
  "/fake/src/app/nachher/layout.tsx": `
    import AthletenLader from "./AthletenLader";
    export default async function L({ children }) {
      return <div><Suspense><AthletenLader /></Suspense>{children}</div>;
    }`,
  // C1: cache() in derselben Datei
  "/fake/src/lib/auth1.ts": `
    import { cache } from "react";
    const ladeProfil = cache(async () => sb.from("profiles").select("*").eq("id", 1).single());
    export async function requireUser() { const p = await ladeProfil(); return p; }`,
  "/fake/src/app/c1/page.tsx": `
    import { requireUser } from "@/lib/auth1";
    export default async function S() { const me = await requireUser(); return null; }`,
  // C0: heute (Funktionsdeklaration)
  "/fake/src/lib/auth0.ts": `
    export async function requireUser() { const p = await sb.from("profiles").select("*").eq("id", 1).single(); return p; }`,
  "/fake/src/app/c0/page.tsx": `
    import { requireUser } from "@/lib/auth0";
    export default async function S() { const me = await requireUser(); return null; }`,
  // C2: cache() in eigenem Modul, importiert
  "/fake/src/lib/profilCache.ts": `
    import { cache } from "react";
    export const ladeProfil = cache(async () => sb.from("profiles").select("*").eq("id", 1).single());`,
  "/fake/src/lib/auth2.ts": `
    import { ladeProfil } from "@/lib/profilCache";
    export async function requireUser() { const p = await ladeProfil(); return p; }`,
  "/fake/src/app/c2/page.tsx": `
    import { requireUser } from "@/lib/auth2";
    export default async function S() { const me = await requireUser(); return null; }`,
};
const fs = { root: R, lesen: (p) => d[p] ?? null };
for (const p of ["vorher/layout.tsx", "nachher/layout.tsx", "c0/page.tsx", "c1/page.tsx", "c2/page.tsx"])
  console.log(`B/C ${p}`, JSON.stringify(analysiereSeite(fs, `/fake/src/app/${p}`)));
