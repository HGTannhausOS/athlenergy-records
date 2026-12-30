// critical ath-l31 r1: Runden/Abfragen einer Seite mit dem Werkzeug des Repos zaehlen.
// Aufruf: node zaehle-seite.mjs <repo-wurzel> <pfad der page.tsx relativ zur Wurzel>
import { join } from "node:path";
const [root, seite] = process.argv.slice(2);
const z = await import(join(root, "scripts/ladezeit/zaehle.mjs"));
console.log(JSON.stringify(z.analysiereSeite(z.echtesDateisystem(root), join(root, seite))));
