// Erwartete Zahlen fuer /expired, sobald die Seite den Lader ruft (ath-e3y, backend 1).
// Misst mit dem echten zaehle.mjs, nur page.tsx ist durch eine gedachte Fassung
// ersetzt, die `await freigabenZumZuruecknehmen()` ruft (so wie frontend es bauen wird).
// Aufruf: node zaehle-expired.mjs <worktree>
import { join } from "node:path";
const wt = process.argv[2];
const { analysiereSeite, echtesDateisystem } = await import(join(wt, "scripts/ladezeit/zaehle.mjs"));
const echt = echtesDateisystem(wt);
const seite = join(wt, "src/app/expired/page.tsx");
const gedacht = `import SignOutForm from "@/components/SignOutForm";
import { freigabenZumZuruecknehmen } from "@/lib/cycle/zuruecknehmenServer";
export const dynamic = "force-dynamic";
export default async function ExpiredPage() {
  const freigaben = await freigabenZumZuruecknehmen();
  return null;
}
`;
const fs = { root: wt, lesen: (p) => (p === seite ? gedacht : echt.lesen(p)) };
// zaehle.mjs merkt sich Quelltexte je Pfad: nur EINE Fassung je Lauf.
if (process.argv[3] === "heute") console.log("heute (echte Seite):", JSON.stringify(analysiereSeite(echt, seite)));
else console.log("mit Lader (gedacht): ", JSON.stringify(analysiereSeite(fs, seite)));
