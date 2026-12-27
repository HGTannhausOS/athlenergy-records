# Implementation Plan — ath-pz7.17

## Task
Wer nicht angemeldet ist, hat in der Datenbank keine Rechte mehr. Dazu zwei Tempo-Reste: Leserechte einmal je Abfrage statt je Zeile auf den wachsenden Trainingstabellen, und keine unnötige Zählabfrage in `selectIn`.

## Context
- HG 27.12.2026 (Dialog): Nachtprogramm Technik, „Ja, durcharbeiten"; die lokale Testdatenbank darf zurückgesetzt werden. Migrationen spielt HG mit dem großen Update ein.
- Aufgenommen: B-04 (`docs/befunde.md`), ath-4de (h, S), ath-aui (h, S), ath-dtd (h, M) **teilweise**.
- Skills `migration` (vor allem §3), `datenschutz`, `ladezeit`. Vorbilder: 0138, 0153 samt `supabase/rueckweg/`.
- Runbook `docs/grosses-update.md` Abschnitt 2; Stand der echten Datenbank laut HGs Abfrage vom 27.12.: 0133–0136, 0142, 0145–0147, 0149, 0151–0153 fehlen.

**Gemessen lokal, 27.12.2026**
- `anon` hat SELECT und INSERT auf 83 von 83 Tabellen und Sichten, darf 37 Funktionen ausführen. 33 von 48 Funktionen sind für PUBLIC ausführbar, also auch nach einem Entzug nur bei `anon`.
- Die Standardrechte der Rolle `postgres` geben `anon` jede neue Tabelle, Sequenz und Funktion. Die von `supabase_admin` gehören uns nicht.
- Vor der Anmeldung laufen Login (Auth-Dienst, nicht PostgREST) und die Seiten `/einwilligung/[token]`, `/widerruf/[token]`.
- Lokal 0 Zeilen in `topup_runs`, `warmup_completions`, `exercise_selections`, `exercise_settings`, `training_notes`, 146 in `pain_reports`: Tempo braucht erzeugte Zeilen in einer zurückgerollten Transaktion.

**Bewusst nicht Teil:** Leseregeln von Zyklus, Akte und Reha (wenige Zeilen, höchste Empfindlichkeit, eigene Regeln wie `auth.uid() <> player_id`); bleibt in ath-dtd. Rechte von `authenticated`.

Ledger: N 12/60 · G 12/15. HG 27.12.2026: Durchgang auf den 28.12.2026 verschoben.

## Overall goal
Zweite Schutzschicht unter den Zeilenrechten, ohne dass ein angemeldeter Mensch oder die beiden Seiten ohne Anmeldung etwas merken.

## Agent tasks
### Storage
1. **Migration 0154, anonyme Rechte.** Alle Rechte von `anon` auf Tabellen, Sichten und Sequenzen in `public` entziehen. Ausführrecht auf Funktionen `anon` **und** PUBLIC entziehen und den Rollen, die es über PUBLIC hatten und brauchen (`authenticated`, `service_role`, bei Bedarf `supabase_auth_admin`), vorher ausdrücklich geben. Standardrechte der Rolle, die Migrationen ausführt, für `anon` und PUBLIC anpassen; was uns nicht gehört, benennen. Idempotent. Fehlt in der echten Datenbank noch eine Funktion oder Tabelle, darf die Migration nicht scheitern (über den Katalog gehen, keine festen Namen).
2. **Vorher belegen, wer `anon` braucht:** jeden Weg ohne Anmeldung im Code (Login, Middleware, `/einwilligung`, `/widerruf`, `beleg/route.ts`, Spitzname) mit seinem Client auflisten. Braucht einer `anon`, wird genau dieses Recht behalten und begründet.
3. **Migration 0155, Leseregeln** nach dem Muster 0138/0153 für `topup_runs`, `warmup_completions`, `exercise_selections`, `exercise_settings`, `training_notes`, `pain_reports`: `lesbare_spieler()` in einer Unterabfrage, `FOR ALL` in Anlegen/Ändern/Löschen aufgeteilt, Bedingungen sonst wörtlich. Eine Tabelle, bei der die Messung mit erzeugten Zeilen keinen Gewinn zeigt, bleibt unverändert und wird genannt.
4. **Rückwege** `supabase/rueckweg/0154…`, `0155…`, **Zählabfragen** ohne Platzhalter (was vorher und nachher herauskommen muss), Kopf nach Skill `migration`. Die Rückwege im Ablauf mit den vorhandenen prüfen.
5. **`src/lib/supabase/selectIn.ts`:** erst die erste Seite, gezählt wird nur, wenn sie voll ist, in `selectIn`, `selectInBetween` und `selectAll`, so wie der Kopfkommentar es sagt. Ein Test zählt die Anfragen: 999 Zeilen → 1, 1000 → 2, 2500 → 4. Kein Griff hinter das Ende.
6. **Prüfungen:** `scripts/test-migrations.mjs` (Fahrplan-Abschnitt erwartet 0154 und 0155), und eine dauerhafte Prüfung in `scripts/sicherheit/angriffe.mjs`: `anon` hat auf keiner Tabelle, Sicht, Sequenz und Funktion in `public` ein Recht; eine neu angelegte Probe-Tabelle auch nicht.
7. `docs/grosses-update.md` ändert die Doku; Storage liefert Reihenfolge zum Code, Zählabfragen und Rückweg im Bericht.

**Live-Proben (Pflicht, Ausgabe im Bericht):**
- Je Rolle (anon, Spieler, Athletin, Trainer, Athletiktrainer, Physio, Admin, `service_role`) vor und nach 0154: Rechte je Tabelle und Funktion. Nur `anon` und PUBLIC ändern sich.
- 0155: je Rolle dieselbe Menge lesbarer Zeilen vor und nach, dazu Anlegen, Ändern, Löschen, auch Freunde, Athlet ohne Mannschaft, abgelaufener Zugang; mit erzeugten Zeilen, zurückgerollt.
- Neues Konto anlegen und anmelden (Auslöser auf `auth.users`), Einwilligung und Widerruf ohne Anmeldung öffnen und absenden.
- `supabase db reset` darf laufen, danach Demodaten; vorher beim Lead ansagen.

### Backend
not needed for this task
### Frontend
not needed for this task

### Critical
Review depth: deep — Rechte auf Gesundheitsdaten.
Look at:
- 0154 — PUBLIC und `anon` sind wirklich leer, auch Sichten, Sequenzen, Standardrechte; niemand sonst verliert etwas; läuft auf dem unvollständigen Stand der echten Datenbank.
- 0154, Funktionen mit `security invoker`, die andere Funktionen rufen, und Auslöser, die unter `supabase_auth_admin` laufen — Ausführrecht noch da.
- 0155 — Bedingungen wörtlich; `lesbare_spieler()` gibt dieselbe Menge wie `can_view_player` je Zeile, auch für `null` als Mannschaft.
- Rückwege — stellen den Stand davor her, nicht einen freieren.
- `selectIn.ts` — keine Zeile fehlt oder doppelt bei 0, 999, 1000, 1001, 2000; Fehler der Zählabfrage wird geworfen.
- neue Prüfung in `angriffe.mjs` — wird rot, wenn ein einzelnes Recht zurückkommt.

### Device check
Lanes: web. Start data: Demodaten nach beiden Migrationen; ein gültiger Einwilligungs-Link vom Lead.
Steps:
  1. Abgemeldet `/login` öffnen → Anmeldeseite.
  2. Je Rolle anmelden → Startseite der Rolle, keine Fehlerseite.
  3. Einwilligungs-Link abgemeldet öffnen → Seite mit Name und Zweck.
  4. Athlet: Training öffnen → Übungen und Aufwärmen stehen da.

### Documentation
`docs/grosses-update.md` Abschnitt 2 (0154, 0155: Reihenfolge, Zählabfragen, Rückweg, Zahl der Migrationen überall), `docs/aenderungen.md`, `docs/befunde.md` B-04, `ARCHITEKTUR.md` falls eine Zeile die Rechte nennt.

## Controls per layer
- **Rechte:** Katalogabfrage je Rolle und dauerhafte Probe. Gegenprobe: ein einzelnes `grant` macht sie rot.
- **Leseregeln:** Mengenvergleich je Rolle; Gegenprobe mit einer absichtlich zu weiten Regel.
- **`selectIn`:** Test mit gezählten Anfragen; Gegenprobe alte Fassung.
- **Echte Datenbank:** kein Mittel außer HGs Zählabfragen. Ob dort eigene Rechte vergeben wurden, ist ungeprüft.

## Sequencing
Storage → critical → Gerät → lokale Prüfungen → Doku. Läuft parallel zu ath-pz7.15; der Lead vergibt den Stack nacheinander. Gate B morgens durch HG.

## Acceptance criteria
- [ ] `anon` und PUBLIC haben auf keinem Objekt in `public` ein Recht, begründete Ausnahmen einzeln genannt; neue Objekte ebenso.
- [ ] Keine andere Rolle verliert oder gewinnt etwas.
- [ ] Seiten ohne Anmeldung und neue Konten funktionieren.
- [ ] 0155: gleiche Zeilenmengen je Rolle, gemessener Gewinn je umgebauter Tabelle.
- [ ] Unter 1000 Zeilen genau eine Anfrage.
- [ ] Rückwege geprüft, Fahrplan vollständig, `check.mjs`, `next build`, Angriffsproben grün mit SHA.

## Änderungen nach der Planprüfung (27.12.2026; gehen dem Text oben vor)
Bericht: `../reporting/evidence/ath-pz7.17/planpruefung-1.md`, Urteil concerns. Jeder dort unter „Fix (Plantext)“ stehende Vorschlag gilt wörtlich, außer wo hier etwas anderes steht.

- **Reihenfolge (F1):** 0154 läuft als letzte Migration des Updates, nach 0153, und nach jedem erneuten Einspielen von 0138 oder 0153 noch einmal. Damit 0155 nicht dahinter hängt: Die Leseregeln bekommen die Nummer **0154**, der Rechteentzug **0155**. Im übrigen Text sind die Nummern entsprechend getauscht zu lesen. 0153 selbst bleibt unverändert.
- **Rechteentzug (F2):** eine Transaktion: wirksame Rechte jeder Rolle festhalten, nur dort ausdrücklich geben, wo PUBLIC der einzige Weg war, dann entziehen, Selbstprüfung, sonst Abbruch.
- **Standardrecht für Funktionen (F4):** globale Fassung für die Rolle `postgres`. Entscheidung des Leads auf Empfehlung der Prüfung; HG bestätigt an Gate B. Neue Funktionen brauchen danach ein ausdrückliches `grant`; `test-migrations.mjs` prüft das ab der nächsten Nummer, den Skill `migration` ergänzt der Lead.
- **Echte Datenbank (F5):** Vorher- und Nachher-Abfrage mit Vergeber und Eigentümer; Abbruch bei jedem Rest.
- **Rückweg (F6):** spielt den aufgezeichneten Stand zurück, nie ein pauschales `grant all`.
- **Halb umgestellt (F7):** `scripts/datenschutz/pruefe.mjs` Q3.S anpassen und nach dem Entzug laufen lassen.
- **Konten (F8):** Anlegen, Passwort, Löschen über die Auth-Schnittstelle proben, nicht per `psql`.
- **Gerät (F9):** Schritte 1b, 3b, 3c, 5, 6, 7 aus dem Bericht kommen dazu; Öffnen der Seiten macht das Gerät, nicht Storage.
- **Dauerhafte Probe (F10):** über `aclexplode`, mit allen vier Gegenproben.
- **Leseregeln (F11):** nur `topup_runs_write` und `warmup_completions_write` werden aufgeteilt. `pain_reports` bekommt **keine** Löschregel. Vergleich mit dem vorhandenen `messwerte-rechte.mjs`.
- **`selectIn` (F12):** Die eine Runde mehr bei großen Abfragen nehmen wir in Kauf, wenn die Messung keine Seite deutlich langsamer zeigt; sonst bleibt an den großen Aufrufstellen das gleichzeitige Zählen als Option. Abtausch mit Zahlen im Bericht.
- **B-04 (F14):** nur `anon` erledigt, `authenticated` bleibt offen. F13 wird ein eigener Befund.
- **Kriterium 2 gestrichen und ersetzt** (es verbot die richtige Antwort): Jede Rolle außer `anon` behält ihre wirksamen Rechte; Systemrollen, die eine Funktion nur über PUBLIC ausführen durften und keine aufrufen, sind einzeln benannte Ausnahmen. **Kriterium 5:** je Teilabfrage bis 150 Werte.

## Gate A decisions
- 27.12.2026, HG, Dialog: Programm → „2 und 3". Umsetzen ohne Rückfrage nach Planprüfung, lokale Datenbank darf zurückgesetzt werden → **Ja, durcharbeiten**. Mängelliste → **Ja, auf morgen**.
