// Typprobe ath-pz7.19: Zeilen mit „ERWARTET FEHLER“ muss tsc ablehnen, die
// anderen annehmen.
import type { VbgExportResult, VbgExportSummary } from "../../../../../../orca/workspaces/athlenergy/ath-pz719/src/lib/vbg/types";

declare const summary: VbgExportSummary;

export const absage: VbgExportResult = { ok: false, message: "x" };
export const erfolg: VbgExportResult = {
  ok: true, message: "x", base64: "b", filename: "f", keyList: "k", keyListFilename: "kf", summary,
};
export const absageMitDatei: VbgExportResult = { ok: false, message: "x", base64: "b" }; // ERWARTET FEHLER
export const absageMitListe: VbgExportResult = { ok: false, message: "x", keyList: "k" }; // ERWARTET FEHLER
export const absageMitSumme: VbgExportResult = { ok: false, message: "x", summary }; // ERWARTET FEHLER
export const erfolgOhneDatei: VbgExportResult = { ok: true, message: "x" }; // ERWARTET FEHLER
export const mitHinweis: VbgExportResult = { ok: false, message: "x", hinweis: true }; // ERWARTET FEHLER

// Lesen wie im Panel bleibt erlaubt.
export function lies(res: VbgExportResult | null) {
  const s = res?.summary;
  if (res && res.ok) return res.base64.length + res.keyList.length;
  return s ? 1 : 0;
}
