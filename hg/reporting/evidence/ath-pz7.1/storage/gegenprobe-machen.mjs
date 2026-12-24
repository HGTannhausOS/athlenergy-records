// Gegenprobe zu Punkt 1 (ath-pz7.1): eine Kopie von angriffe.mjs im Scratch, in der die Transaktion
// der Trainerprobe fuer pain_reports zusaetzlich eine offene Leseregel anlegt (zurueckgerollt wie
// alles andere). Erwartet: genau diese Probe meldet „OFFEN“. Das Repo bleibt unberuehrt.
import { readFileSync, writeFileSync } from "node:fs";
const [quelle, ziel] = process.argv.slice(2);
const text = readFileSync(quelle, "utf8");
const marke = "const fremdeSchmerzmeldung = `";
if (text.split(marke).length !== 2) { console.error("Marke nicht genau einmal gefunden"); process.exit(1); }
const offen = text.replace(marke, marke + "create policy probe_offen on pain_reports for select to authenticated using (true); ");
writeFileSync(ziel, offen);
console.log("Gegenprobe geschrieben: offene Leseregel in der Transaktion der Trainerprobe pain_reports");
