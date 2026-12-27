# Implementation Plan — ath-pz7.4

## Task
Die Datenschutz-Unterlagen ziehen aus dem App-Repo ins private Records-Repo um; die eigene Zitatprüfung weicht dem Prüfwerkzeug des Packs. Danach wird je Gesetz (DSGVO, BDSG) bewertet, was für athlenergy gilt.

## Context
- HG 16.12.2026: das Records-Repo bekommt den Compliance-Korpus. HG 27.12.2026 (Dialog): **„Umzug und Bewertung"**, beide Gesetze nacheinander auf Grundlage der alten Liste, Ungeklärtes bleibt als Frage stehen; die Liste der Tabellen mit Gesundheitsdaten bleibt im App-Repo.
- Pack `compliance-eu-de` (1.0.0-rc.1): Korpus und Register stehen dort. `compliance-pack verify --project …` heute: 0 stop, 15 warn (keine Anwendbarkeitsdateien).
- Alt: `docs/datenschutz/` (Register: DSGVO 32, BDSG 7 Einträge laut `anzahl.json`; Korpus; Prüfläufe 08. und 09.11.; `gesundheitsdaten.md`; Fragenkatalog in `README.md`).
- Leser im App-Repo: `scripts/test-datenschutz-zitate.mjs`, `scripts/test-cod-tests.mjs:110`, `scripts/datenschutz/pruefe.mjs` (:74 liest die Liste, :322 schreibt Berichte), Skills `datenschutz`, `athlenergy-compliance`, `athlenergy-storage`, `team/profile.md`, Kommentar in 0133.
- `check.mjs` darf nicht vom Records-Repo abhängen: Auf GitHub gibt es dort keinen Zugriff.

Ledger: N 12/60 · G 12/15. HG 27.12.2026: Durchgang auf den 28.12.2026 verschoben.

## Overall goal
Eine Stelle für das Recht (Pack), eine für athlenergys Bewertung (Records), im App-Repo nur, was Code und Tests brauchen. Kein Inhalt geht verloren.

## Agent tasks
### Lead (Umzug, Dateien ohne Rolle)
1. `register/`, `korpus/`, `pruefungen/` und das alte `README.md` byte-gleich nach `athlenergy-records/athlenergy/compliance/altbestand/` kopieren, Prüfsummen vergleichen, dort committen; **erst danach** im App-Repo auf dem Aufgabenzweig entfernen.
2. Skills `datenschutz`, `athlenergy-compliance`, `athlenergy-storage` und `team/profile.md` auf die neuen Orte umstellen.

### Storage
1. `scripts/test-datenschutz-zitate.mjs` entfernen. Vorher belegen: jede Prüfung darin (Zitat wörtlich, Prüfsumme, Pflichtfelder, Zusatzfelder je Klasse, Anzahl) hat ein Gegenstück in `compliance-pack verify`; was fehlt, wird genannt.
2. `scripts/datenschutz/pruefe.mjs`: `--bericht` verlangt den Zielordner als Angabe und schreibt nie ins App-Repo. `gesundheitsdaten.md` bleibt an ihrem Ort.
3. Kein Skript liest danach noch einen entfernten Pfad (`grep`), `check.mjs` grün. Die Migration 0133 wird wegen eines Kommentars nicht geändert.

### Compliance
Zwei Durchgänge nacheinander: `register/dsgvo.md`, dann `register/bdsg.md` des Packs. Je Eintrag Klasse, konkrete Anforderung, Umfang, Kippt-bei, Geklärt-durch, wie Pack und Rolle es verlangen. Der Altbestand ist Ausgangsmaterial, nicht Vorlage: jede Übernahme am Zitat des Packs und am heutigen Code geprüft. Was eine Rechtsfrage oder eine Tatsache über den Verein ist, wird „ungeklärt" mit genannter Frage, nie „erfüllt". Keine Bewertung, ob athlenergy eine Pflicht **erfüllt**.

### Backend
not needed for this task
### Frontend
not needed for this task

### Critical
Review depth: standard — es geht um Vollständigkeit und um Behauptungen, nicht um Rechte.
Look at:
- Altbestand im Records-Repo — vollständig und byte-gleich.
- App-Repo — kein toter Verweis; `check.mjs` prüft sonst nichts weniger als vorher, außer den genannten Zitatprüfungen.
- `applicability/dsgvo.md`, `applicability/bdsg.md` — Einträge zu Gesundheitsdaten, Einwilligung, Minderjährigen, Löschung, Auskunft, Weitergabe an die VBG, Datenschutzbeauftragter: Begründung trägt, nichts Ungeklärtes steht als geklärt da, kein alter Eintrag fehlt ohne Grund.

### Device check
not needed for this task

### Documentation
`docs/datenschutz/README.md` neu und kurz: wohin was gezogen ist, wie geprüft wird, was hier bleibt. `ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/befunde.md` (B-07, falls die Liste ergänzt wird: `akte_access_log`, `cycle_access_log`, `cycle_access_grants` als Tabellen mit Gesundheitsbezug prüfen und eintragen).

## Controls per layer
- **Umzug:** SHA-256 je Datei, vorher gegen nachher.
- **App-Repo:** `check.mjs` und Suche nach den alten Pfaden.
- **Bewertung:** `compliance-pack verify` ohne STOP; ob eine Einordnung **richtig** ist, prüft kein Werkzeug, nur critical und am Ende HG oder die Rechtsberatung.

## Sequencing
Lead kopiert → Storage und Compliance (DSGVO, dann BDSG) nebeneinander, verschiedene Repos → critical → Doku. Gate B morgens durch HG.

## Acceptance criteria
- [ ] Alle alten Dateien byte-gleich im Records-Repo, Prüfsummen im Bericht.
- [ ] Im App-Repo bleiben nur Hinweis und Liste der Gesundheitstabellen; kein toter Verweis.
- [ ] `check.mjs` läuft ohne Records-Repo und ist grün.
- [ ] Jeder Eintrag von DSGVO und BDSG ist eingeordnet oder als ungeklärt mit Frage benannt; Prüfwerkzeug ohne STOP.
- [ ] Eine kurze Liste der Fragen an HG und an die Rechtsberatung.

## Änderungen nach der Planprüfung (27.12.2026; gehen dem Text oben vor)
Bericht: `../reporting/evidence/ath-pz7.4/planpruefung-1.md`, Urteil concerns. Jeder dort unter „Fix (Plantext)“ stehende Vorschlag gilt wörtlich, außer wo hier etwas anderes steht.

- **Fragenkatalog:** Alle 16 Fragen stehen mit ihren Nummern in `ledger.md` (Lead, vor den Durchgängen); neue ab 17. Jedes `Settled-by:` nennt eine Nummer. Neue Fragen schreibt der Durchgang in seinen Bericht, der Lead trägt sie ein.
- **`compliance/README.md`:** Der Verantwortliche ist als Annahme markiert (Frage 01), die Zyklus-Zeile mit Frage 08 verbunden (Lead, vor den Durchgängen).
- **Feldprüfung:** Storage baut `scripts/datenschutz/pruefe-anwendbarkeit.mjs --project <ordner>` mit Selbstprobe (kaputte und heile Fassung), weil das Pack-Werkzeug Klassen und Pflichtfelder nicht prüft. Es heißt nicht `test-*` und läuft nicht in `check.mjs`.
- **Verlust benennen:** Die 14 Punkte aus dem Bericht kommen in den Bericht; die das Register betreffen, sind ein Vorschlag an das Pack. Dass keine Datenschutz-Prüfung mehr auf GitHub läuft, nimmt HG an Gate B ausdrücklich an oder nicht.
- **`pruefe.mjs --bericht`:** verlangt einen Ordner, bricht vor jedem Datenbankzugriff ab, wenn er im App-Repo liegt.
- **B-07** ist nicht Teil der Aufgabe und bleibt offen.
- **Altbestand `gesundheitsdaten.md`:** eingefrorener Stand vom 27.12.; gültig ist nur die Liste im App-Repo (Hinweis im README).
- **Durchgänge:** Feldnamen und Klassen genau wie im Pack. Umfang: alle 229 und 75 Einträge, die 39 alten zuerst (Lesart des Leads, HG bestätigt an Gate B). Unvollständig ist erlaubt: Dann bleibt der Entwurf im Scratch, und der Bericht nennt „N von M".
- **Kriterien ersetzt:** je Gesetz vollständig (verify ohne STOP und ohne „not assessed", Feldprüfung grün) oder ausdrücklich unvollständig; kein toter Verweis außer in unveränderlichen Stellen (Migrationen, alte Änderungszeilen).

## Gate A decisions
- 27.12.2026, HG, Dialog: „Wie weit soll ich bei den Datenschutz-Unterlagen gehen?" → **Umzug und Bewertung**. Umsetzen ohne Rückfrage nach Planprüfung → **Ja, durcharbeiten**. Mängelliste → **Ja, auf morgen**.
