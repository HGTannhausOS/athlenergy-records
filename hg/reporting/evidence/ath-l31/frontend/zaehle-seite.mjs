import { analysiereSeite, echtesDateisystem } from "/Users/lukaslue/orca/workspaces/athlenergy/ath-l31-freunde-gesperrt/scripts/ladezeit/zaehle.mjs";
const root = "/Users/lukaslue/orca/workspaces/athlenergy/ath-l31-freunde-gesperrt";
const x = analysiereSeite(echtesDateisystem(root), root + "/src/app/training/freunde/[friendId]/page.tsx");
console.log(JSON.stringify({ runden: x.runden, abfragen: x.abfragen, ohneRiegel: x.ohneRiegel }));
