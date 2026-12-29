# Implementation Plan — ath-za8o

## Task
Auf einem geteilten Gerät schreibt der Morgen-Check aus einem alten Tab in das Konto, das inzwischen angemeldet ist. Er soll ablehnen, wie die Zyklus-Seite seit ath-jmw3.

## Context
- HG 29.12. (Gate B ath-jmw3): „Als Nächstes, vor ath-qlq (Recommended)“. Sprint `sprint-2912`, Spur A.
- Die Regel gibt es: `src/lib/auth/kontoDerSeite.ts` (`kontoDerSeitePasst`, `ANDERES_KONTO_SATZ`). Keine zweite bauen.
- Drei Aktionen hängen am Morgen-Check und nehmen die Kennung nur aus der Sitzung: `saveTagescheckin` (`wellness/tages-actions.ts`), `addCustomSymptom` (`zyklus/actions.ts`), `saveHrv` (`hrv/actions.ts`).
- **`saveHrv` steht nicht im Bead**, ist aber derselbe Fehler im selben Bauteil: Ohne sie lehnte Schritt 1 ab, und Schritt 2 schriebe weiter in das fremde Konto. Gehört zum Umfang.
- **Nicht im Umfang:** Dieselbe Form haben laut Quelltext auch Belastung (`acwr/actions.ts`), Trainingstag und Absage (`training/actions.ts`), Körpermaße (`profil/actions.ts`) und Freunde (`freunde/actions.ts`). Eigener Befund ath-0ntu, nicht am Bildschirm nachgestellt.
- `MorgenCheck` steht an zwei Stellen: `wellness/page.tsx` und `@blatt/(.)wellness/page.tsx`. Beide bauen die Props über `morgenCheckProps` (`wellness/daten.ts`): Dort kommt die Kennung einmal hinein.
- **Falle:** Alle Eingaben liegen in `useState`. Liest die Seite für das neue Konto neu, ohne dass das Bauteil neu beginnt, trägt es die Antworten der einen Spielerin mit der Kennung der anderen, und der Vergleich ließe sie durch.
- `CycleFields` fängt einen Wurf von `addCustomSymptom` nicht; eine leere Antwort nach Sitzungsende behandelt ath-qlq. Beides bleibt hier unberührt.
- ath-dc3 (Nachtragen) ändert später dieselbe Aktion und baut auf der neuen Signatur auf.
- Ledger: N 110/60 · G 63/15. Ausnahme: Klasse a. Einziger Hygiene-Eintrag zu diesen Dateien: ath-rf65 (rohe Datenbankmeldungen), nicht eingefaltet, weil er die Meldungen aller Zyklus-Aktionen betrifft.
- Keine Migration, keine neue Abfrage.
- **Schon falsch abgelegte Einträge** lassen sich nur zum Teil finden: ein Check-in mit dem eigenen Symptom einer anderen Spielerin. Ob es solche Zeilen gibt, ist Vermutung, ich kann sie nicht prüfen. Diese Abfrage zeigt es (für HG, jederzeit, ändert nichts):
  `select count(*) from cycle_checkin_symptoms s join cycle_checkins c on c.id = s.checkin_id join cycle_custom_symptoms cs on cs.id = s.custom_symptom_id where cs.player_id <> c.player_id;`
  Über 0: HG entscheidet, was mit den Zeilen geschieht.
- **Grenze:** Wechselt das Konto genau zwischen dem Speichern von HRV und dem Nachspeichern geänderter Tageswerte, ist HRV für das richtige Konto gespeichert, und der Satz sagt trotzdem „nichts wurde geändert“. Kein Wert landet falsch.
- **Planprüfung critical 1 (concerns, 5 Befunde, alle h):** eingearbeitet, unten „c1-n“.

## Overall goal
Was eine Athletin im Morgen-Check einträgt, landet in ihrem Konto oder nirgends.

## Agent tasks
### Frontend
- `wellness/daten.ts`: `kontoId` (aus `profile.id`) in die geladenen Daten und in `morgenCheckProps`. Beide Einbaustellen bekommen sie so ohne eigene Zeile.
- `MorgenCheck`: gibt `kontoId` an `saveTagescheckin`, `saveHrv` und über `CycleFields` an `addCustomSymptom`. Das Bauteil beginnt bei anderer `kontoId` als neue Instanz (c1-2): `export default function MorgenCheck(p) { return <MorgenCheckInhalt key={p.kontoId} {...p} /> }`, eine Stelle für alle Einbauorte. Kein Zurücksetzen per `useEffect`; `kontoId` nur aus den Props desselben Zeichnens, nie aus einer Ref oder einem Kontext.
- Absage: der Satz aus der Aktion an der vorhandenen Fehlerstelle (`role="alert"` über dem Knopf; bei eigenen Symptomen am Feld). Die Eingaben bleiben stehen, der Ablauf geht nicht weiter, die Seite lädt nicht von selbst neu.
- Sonst keine Änderung am Aussehen.
### Backend
- `saveTagescheckin(kontoId, input)`, `saveHrv(kontoId, input)`, `addCustomSymptom(kontoId, label)`: Vergleich direkt nach `requireUser()`, vor Rolle, Schalter (`verfahrenSperre` liest eine Tabelle) und jeder Prüfung. Geschrieben wird weiter nur mit `me.id`.
- `requireFemalePlayer` entfällt, wenn niemand sie mehr ruft. Kommentare in `zyklus/actions.ts` und `kontoDerSeite.ts` nachziehen, die ath-za8o als offen nennen.
- `scripts/test-konto-der-seite.mjs`: die drei Aktionen mit denselben Fällen wie die vorhandenen, dazu je Aktion die kaputten Fassungen „Regel nicht gerufen“, „Kennung aus der Eingabe“, „erst nach dem ersten Schreiben“. Die Erwartung über die Exporte ohne Ausnahme, auch für `tages-actions.ts` und `hrv/actions.ts`. Dazu (c1-3):
  - Der Schnappschuss „beide Konten unverändert“ umfasst `wellness_entries`, `hrv_entries`, `cycle_checkins`, `cycle_checkin_symptoms`, `cycle_bleeding_items`, `cycle_custom_symptoms`, für beide Konten vorbelegt.
  - Der Schalter (`verfahrenSperre`) zählt als Zugriff; kaputte Fassung „Vergleich nach dem Schalter“ muss rot werden.
  - `saveTagescheckin` mit und ohne Zyklusteil, `addCustomSymptom` neu und als Duplikat.
- Vorher mechanisch suchen, wer die drei Aktionen und ihre Dateien noch liest (`src`, `scripts`).
### Storage
not needed for this task
### Critical
Review depth: standard — Gesundheitswerte, aber eine vorhandene Regel an drei weiteren Stellen.
Look at:
- die drei Aktionen — Vergleich vor jedem Zugriff, auch vor dem Lesen der Schalter; keine Kennung aus der Eingabe in einem Schreibzugriff.
- `MorgenCheck` — kein Weg, auf dem Antworten des alten Kontos mit der Kennung des neuen abgeschickt werden (Neuladen durch `router.refresh`, Blatt, Zurück).
- `gehe` aus dem HRV-Schritt — geänderte Tageswerte werden bei einer Absage nicht verworfen und nicht als gespeichert gezählt.
- Tests — jede Prüfung kann rot werden.
### Device check
Lanes: web, Port 3115.
Start data: zwei Demo-Athletinnen A und B einer Mannschaft mit eingeschaltetem Wellness und HRV, beide mit eingerichtetem Zyklus, heute noch ohne Eintrag. Nicht die drei aus ath-jmw3.
Steps (web, iPhone-Ansicht):
  1. Als A `/training/wellness` öffnen, vier Fragen und Menstruation beantworten. A’s Sitzung ohne den Knopf beenden (Anmelde-Cookies des Browserprofils nach Namen löschen, nie Werte lesen; c1-1: der Knopf lädt den ersten Tab neu, und `/login` leitet Angemeldete um), dann im zweiten Tab B anmelden. Im ersten Tab speichern → Satz „Inzwischen ist ein anderes Konto angemeldet, nichts wurde geändert.“, die Antworten stehen noch da.
  2. Im ersten Tab ein eigenes Symptom anlegen → derselbe Satz, kein neues Symptom.
  3. Dasselbe im HRV-Schritt: als A bis HRV, dann wie in Schritt 1 auf B wechseln, RMSSD speichern → derselbe Satz.
  4. Den ersten Tab neu laden → leerer Morgen-Check von B, keine Antwort von A.
  5. Als B ausfüllen und speichern, mit HRV → läuft durch wie heute.
  6. Schritt 1 über die Startseite (Blatt) → derselbe Satz.
  Gegenprobe: Schritt 1 einmal auf dem alten Stand (3d33d0f); dort muss der Eintrag bei B landen.
  Der Lead zählt vorher und nachher je Konto die sechs Tabellen aus dem Test in der lokalen Datenbank.
### Documentation
`ARCHITEKTUR.md` (Zeile „Gehört die Seite … zum angemeldeten Konto?“: Aufrufer, Grenze ath-za8o streichen), `docs/aenderungen.md`, `docs/datenschutz/gesundheitsdaten.md` (Satz zu ath-za8o), `docs/grosses-update.md` (nur Code, dazu die Abfrage oben).

## Controls per layer
- **Aktionen:** Der Test fängt fehlenden, späten oder verkehrten Vergleich je Aktion.
- **Oberfläche:** Kein Test (die Skripte kompilieren kein JSX). `tsc` fängt eine vergessene Einbaustelle, weil `kontoId` Pflicht ist; device fängt verlorene Antworten.
- **Neubeginn bei anderem Konto:** nur gelesen (critical, Diff), kein Test und kein Schritt am Gerät fängt ein fehlendes `key`.
- **Offen:** echtes iPhone mit Safari.

## Sequencing
backend → frontend → critical (Diff) → device → docs bei `/team:close-task`. Vor ath-qlq und ath-dc3. Unabhängig von ath-6h2, ath-9t7 und ath-l31.

## Acceptance criteria
- [ ] Mit fremder Kennung schreiben die drei Aktionen nichts, bei keinem der beiden Konten (Test und Browser).
- [ ] Die Seite sagt es in einem Satz, und die Antworten bleiben stehen.
- [ ] Nach dem Neuladen steht keine Antwort des alten Kontos mehr da.
- [ ] Mit richtigem Konto wirkt alles wie vorher, auf der Seite und im Blatt.
- [ ] `check.mjs`, `tsc`, `next build` grün.

## Gate A decisions
- HG 29.12.2026, Dialog „Gate A für ath-za8o freigeben?“: „Freigeben (Recommended)“, samt den sichtbaren Änderungen.
- HG 29.12.2026, Dialog ath-0ntu (übrige Athleten-Seiten): „In den Sprint, nach ath-za8o (Recommended)“, eigene Aufgabe.
- CI: GitHub-Läufe gesperrt (ath-ruq); stattdessen lokal `check.mjs` und `next build`, dazu die Prüfungen im Plan.
