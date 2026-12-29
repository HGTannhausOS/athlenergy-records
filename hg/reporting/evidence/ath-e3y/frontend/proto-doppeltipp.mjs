// Doppeltippen im Prototyp: Tippen, nach der Antwort (0,4 s) sofort noch einmal an dieselbe Stelle.
// Ohne Sperre rueckt der naechste Eintrag nach und wird getroffen; mit Sperre nicht.
import { createRequire } from "node:module";
const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-e3y-freigaben-zuruecknehmen";
const { chromium } = createRequire(WT + "/package.json")("playwright");
const b = await chromium.launch();
for (const v of ["a", "b", "c"]) {
  for (const sperre of [true, false]) {
    const p = await b.newPage({ viewport: { width: 1300, height: 1500 } });
    await p.goto("file://" + WT + "/docs/prototypen/expired-freigaben-varianten.html");
    await p.click("[data-z=voll]");
    if (!sperre) await p.uncheck("#sperre");
    const vorher = await p.locator(`#${v} button.knopf[data-k]`).count();
    const ziel = p.locator(`#${v} button.knopf[data-k]`).first();
    const box = await ziel.boundingBox();
    const x = box.x + box.width / 2, y = box.y + box.height / 2;
    await p.mouse.click(x, y);
    await p.waitForTimeout(450); // Antwort ist da, Eintrag weg bzw. markiert
    await p.mouse.click(x, y); // zweites Tippen an dieselbe Stelle
    await p.waitForTimeout(1400);
    const nachher = await p.locator(`#${v} button.knopf[data-k]`).count();
    console.log(`${v} sperre=${sperre ? "an" : "aus"}: Knoepfe vorher ${vorher}, nachher ${nachher}, zurueckgenommen ${vorher - nachher}`);
    await p.close();
  }
}
await b.close();
