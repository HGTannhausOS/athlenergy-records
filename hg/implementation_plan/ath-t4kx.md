# Implementation Plan — ath-t4kx

## Task
Scheitert beim Deaktivieren eines Kontos der zweite Schritt (Profil, und mit ihm ab 0172 das Beenden der Freigaben), bleibt die Anmeldesperre bestehen.

## Context
- HG 30.12.2026 (Frage 4 aus ath-f8k4): Die Anmeldesperre soll bleiben, auch wenn das Beenden der Freigaben scheitert.
- `aktivSchalten` (`src/lib/staff/aktivSchalten.ts:100`) sperrt zuerst die Anmeldung und schreibt dann das Profil. Lehnt die Datenbank das Profil ab, nimmt es die Sperre zurück: „Nicht gespeichert. … Die Anmeldung ist wieder wie vorher.“
- 0172 beendet die Freigaben in einem Auslöser auf `profiles`. Scheitert er, scheitert das Schreiben des Profils. Für die Aktion ist das derselbe Fall wie jede andere Ablehnung des Profils.
- Bleibt die Antwort des Profils aus, bleibt die Sperre schon heute (Regel 3 im Kopf der Datei). Die Änderung macht daraus: Beim Deaktivieren wird die Sperre nie zurückgenommen.
- Aufrufer: `toggleActive` (Admin), `setPlayerActiveAsAT` und `setPhysioActiveAsAT` (Athletiktrainer). Alle drei bekommen die neue Regel ohne eigene Änderung.
- Zustand danach: Anmeldung gesperrt, Konto in der Liste „aktiv“, Freigaben laufen weiter. Weil die Liste „aktiv“ zeigt, bietet sie wieder „Deaktivieren“ an; ein zweiter Versuch setzt die Sperre erneut (ohne Wirkung) und holt das Profil nach.
- Kein Weg zurück in der App: Solange die Liste „aktiv“ zeigt, bietet sie nur „Deaktivieren“ an. War es ein Fehlklick und die Datenbank lehnt ab, ist die Person ausgesperrt, bis ein zweiter Versuch gelingt und danach jemand aktiviert (critical 1, Klasse a, Gate-A-Frage 2).
- Lehnt die Datenbank dauerhaft ab (Fahrplan: 0133 nach 0172 erneut eingespielt), sperrt jeder Versuch die Anmeldung, und das Konto bleibt „aktiv“. Ausweg: 0172 noch einmal, danach die betroffenen Konten noch einmal deaktivieren.
- Im halben Zustand zählt das Konto überall als aktiv: Ein Betreuer steht weiter zur Wahl für neue Zyklus-Freigaben, ein Physio bleibt sichtbar.
- Grenze: Eine offene Sitzung läuft weiter, bis ihr Zugangstoken abläuft (lokal 3600 s, echt ungeprüft; dass das Erneuern an der Sperre scheitert, ist ungeprüft). Heute nimmt die Rücknahme die Sperre weg, und die Sitzung läuft ohne Grenze weiter.
- Planprüfung critical 1 (30.12.2026, concerns): eingearbeitet, `evidence/ath-t4kx/critical-plan-1.md`.
- Zurückgestellte Befunde in der Nähe: ath-rm6y und ath-wal6 (Freigabe an ein deaktiviertes Betreuerkonto), andere Dateien, bleiben.

## Overall goal
Wer ein Konto deaktiviert, bekommt im Fehlerfall die sichere Seite und liest genau, was gilt und was zu tun ist.

## Agent tasks
### Backend
- `aktivSchalten`: Beim Deaktivieren keine Rücknahme der Sperre mehr. Beim Aktivieren bleibt alles, wie es ist.
- Meldung bei abgelehntem Profil, `ok: false`: Anmeldung gesperrt; das Konto steht noch auf „aktiv“, Freigaben laufen weiter, falls es welche gibt; bitte noch einmal versuchen (in der Kaderliste heißt der Knopf „entfernen“); scheitert es wieder, beim Admin melden, die Anmeldung bleibt bis dahin gesperrt; danach die Ursache der Datenbank. Sie beginnt nie mit „Nicht gespeichert“. Der Satz zu den Freigaben hängt an der Rolle wie `freigabenBeendetSatz`, aus derselben Stelle.
- Die Meldung bei ausbleibender Antwort bleibt.
- Kopfkommentar (Regel 2 und 3) und die Zweige, die beim Deaktivieren nicht mehr erreichbar sind, aufräumen.
- `scripts/test-aktiv-schalten.mjs`: Aufrufprotokoll beim Deaktivieren mit abgelehntem Profil ist Sperre, Profil, Ende; zweiter Versuch gelingt und nennt die beendeten Freigaben; Aktivieren unverändert mit Rücknahme. Über beide Aufrufe hinweg steht kein `sperre:frei` im Protokoll.
- Alle betroffenen Teststellen mit Begründung umstellen: Kopf 13-28, 133-149, 403-409, Gegenproben G5 und G6 (auf den neuen Text beim Deaktivieren, nicht abschwächen). Neue Gegenproben: alte Rücknahme zurück; Rolle im Satz übersehen.
- ath-76ta (falls Gate A Frage 3 ja): `setPlayerActiveAsAT` verlangt `role === "player"`, wie `deletePlayerAsAT`; Test und Gegenprobe.
### Frontend
not needed for this task
### Storage
not needed for this task
### Critical
Review depth: standard — Zugang und Freigaben von Gesundheitsdaten.
Look at:
- `aktivSchalten` — kein Weg, auf dem Deaktivieren die Anmeldung wieder freigibt; Aktivieren unverändert.
- Die drei Aufrufer — die Meldung stimmt für Athletin, Betreuer und Admin und kommt beim Bediener an.
- Zweiter Versuch — holt Profil und Freigaben nach, ohne die Sperre zu verlieren.
### Device check
Lanes: none — der Fehlerfall lässt sich an der Oberfläche nicht auslösen; der Normalfall ändert sich nicht.
### Documentation
`ARCHITEKTUR.md` (Zeilen „Konto aktiv/inaktiv schalten“, „Was endet, wenn ein Konto deaktiviert wird“, Prüfzeile), `docs/aenderungen.md`, `docs/grosses-update.md` (Abschnitt 0172, „Ausweg“: danach die betroffenen Konten noch einmal deaktivieren), `docs/aenderungen.md` Zeile ath-yrj (zitiert die alte Meldung), `ARCHITEKTUR.md` „nie bei Misserfolg“.

## Controls per layer
- **Regel:** Aufrufprotokoll im Test; Gegenprobe mit der alten Rücknahme wird rot.
- **Aktionen:** Teil B/C des Tests fährt die drei echten Aktionen gegen die Attrappe.
- **Datenbank:** unverändert; dass ein Fehler im Auslöser das Profil scheitern lässt, hat ath-yrj live geprobt.

## Sequencing
backend → critical (Diff) → docs.

## Acceptance criteria
- [ ] Scheitert das Profil beim Deaktivieren, ist die Anmeldung danach gesperrt.
- [ ] Die Meldung nennt Sperre, Anzeige, Freigaben und den nächsten Schritt.
- [ ] Ein zweiter Versuch deaktiviert vollständig.
- [ ] Aktivieren verhält sich wie bisher.

## Gate A decisions
HG am 30.12.2026 („Ja“ auf den Plan mit den drei Empfehlungen): 1. jede Ablehnung, 2. die Meldung reicht, kein eigener Knopf, 3. ath-76ta mitnehmen. Die Fragen im Wortlaut:
1. Gilt das für jede Ablehnung des Profils oder nur, wenn das Beenden der Freigaben scheitert? Empfehlung: jede. Eine Regel, und im Zweifel gesperrt.
2. Fehlklick und Ablehnung zugleich: In der App lässt sich die Sperre dann nicht aufheben. Empfehlung: in Kauf nehmen, die Meldung sagt es; ein eigener Knopf „Anmeldung wieder freigeben“ wäre Oberfläche für einen seltenen Fall.
3. ath-76ta mitnehmen: Athletiktrainer können nur Athletenkonten schalten, keine Trainerkonten. Empfehlung: ja, eine Zeile in derselben Kette.
Gate A: von HG freigegeben am 30.12.2026.
