// Erzeugt mutierte Kopien von src/lib/training/entwuerfe.ts in diesem Ordner
// (ath-a13, backend pass 1). Jede Ersetzung muss genau einmal treffen.
// Aufruf: node mutanten.mjs <repo-wurzel>
import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

const root = process.argv[2];
const quelle = readFileSync(join(root, "src/lib/training/entwuerfe.ts"), "utf8");
const hier = import.meta.dirname;

const M = {
  m01_genau7: ["jetzt - stempel > FRIST_MS", "jetzt - stempel >= FRIST_MS"],
  m02_ohneDatumsschutz: ["if (datum !== null && daysBetween(datum, heute) < FRIST_TAGE) continue;", ""],
  m03_utcTag: ["heuteBerlin(new Date(jetzt))", "new Date(jetzt).toISOString().slice(0, 10)"],
  m04_vorschlagZaehlt: ["anfrage.vorschlag !== true && ", ""],
  m05_ohneNotiz: ["if (!unveraendert) out.push(`notiz ${id} ${text}`);", ""],
  m06_zukunftGilt: ["istZahl(stempel) && stempel <= jetzt", "istZahl(stempel)"],
  m07_stempelImmer: ["if (neu.some((x) => !alt.has(x))) return a.jetzt;", "return a.jetzt;"],
  m08_unlesbarBleibt: ["if (d === null) {\n      out.loeschen.push(schluessel);", "if (d === null) {"],
  m09_offenIgnoriert: ["offen.has(schluessel) || ", ""],
  m10_praefixOhneDoppelpunkt: ['ENTWURF_PRAEFIX = "atapp:draft:"', 'ENTWURF_PRAEFIX = "atapp:draft"'],
  m11_ohneDauer: ["out.push(`dauer ${anfrage.duration_min}`);", "{}"],
  m12_entferntZaehltNicht: ["for (const nr of bekannt) if (nr > zeilen.length) out.push(`satz ${id} ${nr} entfernt`);", ""],
  m13_geleertZaehltNicht: ["if (bekannt.includes(nr) || !gleicherSatz(zeile, {}))", "if (!gleicherSatz(zeile, {}))"],
  m14_unauswertbarLeer: ["return [UNAUSWERTBAR];", "return [];"],
  m15_ohneStempelLoeschen: ["if (stempel === null) {\n      out.stempeln.push", "if (stempel === null) {\n      out.loeschen.push(schluessel); continue;\n      out.stempeln.push"],
};

for (const [name, [alt, neu]] of Object.entries(M)) {
  const treffer = quelle.split(alt).length - 1;
  if (treffer !== 1) {
    console.log(`FEHLER ${name}: ${treffer} Treffer`);
    process.exitCode = 1;
    continue;
  }
  writeFileSync(join(hier, `${name}.ts`), quelle.replace(alt, neu));
  console.log(`geschrieben ${name}.ts`);
}
