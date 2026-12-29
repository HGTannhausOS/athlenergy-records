# Implementation Plan — ath-e3y

## Task
Ein gesperrtes Konto (abgelaufen oder deaktiviert) landet auf `/expired` und kann dort nur abmelden. Es soll dort seine Zyklus-Freigaben an Betreuer und seine Freigabe des Zyklus-Ampelstatus für den VBG-Export **zurücknehmen** können, sonst nichts.

## Context
- **HG 28.12.:** eigene Aufgabe direkt nach ath-7xd. **HG 29.12. (Dialog):** „Beide, Anmeldesperre bleibt (Recommended)“: abgelaufene Konten und deaktivierte mit laufender Sitzung; die Anmeldesperre für Deaktivierte ändert sich nicht.
- `src/lib/auth.ts:40,73`: jede Seite mit `requireUser` führt ein gesperrtes Konto auf `/expired`; `setCycleAccess` und `setVbgExportConsent` (`src/app/training/zyklus/actions.ts`) sind damit unerreichbar.
- Migrationen 0168/0169: Die Datenbank lehnt **jede** Anfrage eines gesperrten Kontos über die Schnittstelle ab (PT403). Lesen und Schreiben gehen hier also nur mit dem Dienstzugang (`createAdminClient`), nach eigener Prüfung der Sitzung.
- `src/app/nickname/actions.ts`: Vorbild für eine Aktion ohne `requireUser` mit Dienstzugang. Dort sperrt sie Gesperrte aus; hier ist genau das Gegenteil gewollt.
- B-02 (Kommentar in `setCycleAccess`): Zurücknehmen geht immer, auch an Personen, die nicht mehr zur Mannschaft gehören; protokolliert wird nur, was wirklich gelöscht wurde.
- 0086/0133/0167: `cycle_access_log.action` ist `grant`, `revoke`, `auto_revoke`. `service_role` darf in `cycle_access_grants` und `cycle_access_log` schreiben (0167 prüft das Protokoll; für die Freigaben am laufenden Stack messen).
- `src/app/admin/progress/vbg/export-actions.ts` liest `cycle_settings.vbg_export_ok` und nimmt auch deaktivierte Spieler mit: Die Rücknahme wirkt also im Export.
- `ARCHITEKTUR.md` Zeilen 25, 26 und Abschnitt Zyklus; `lib/actionGuard` für mehrteiliges Schreiben.
- Nicht betroffen: Eltern-Widerruf `/widerruf/[token]`, VBG-Einwilligung mit Unterschrift.
- **Ob Art. 7 Abs. 3 DSGVO genau dies verlangt, ist eine Vermutung**, keine Rechtsberatung.
- Ledger: N 95/60, Grenze erreicht. Ausnahme gilt: ath-e3y ist Klasse a.
- ath-mwd (h, S) nennt `src/app/expired/page.tsx`. **Nicht eingefaltet:** Die drei Teile betreffen Passwort-, Nickname- und Einverständnisseite; hier bleibt der Satz auf `/expired` unverändert.
- **Keine Migration** (critical 1 bestätigt es aus dem Quelltext für lokal). Für die echte Datenbank ist es eine Vermutung; die Abfrage steht unter Documentation.
- **Fenster für Deaktivierte:** Die Anmeldesperre verhindert das Erneuern der Sitzung. Eine deaktivierte Athletin kann also nur zurücknehmen, bis ihr Zugangstoken abläuft (lokal 3600 s; echter Wert ungeprüft). Folge von HGs Entscheidung; die Lücke danach ist ein eigener Befund.
- **Planprüfung critical 1:** concerns, 11 Befunde. Neun eingearbeitet (unten als „c1-n“), zwei außerhalb als Befund-Beads (deaktiviert ohne Sitzung; Freundschaft nur hinter `requireUser` lösbar).

## Overall goal
Wer auf „Kein Zugang“ steht und noch etwas freigegeben hat, sieht es und kann jede Freigabe einzeln zurücknehmen. Freigeben, Zyklusdaten lesen oder ein fremdes Konto berühren kann man dort nicht.

## Agent tasks

### Frontend
- `src/app/expired/page.tsx`: unter dem vorhandenen Text, über „Abmelden“, ein Abschnitt „Deine Freigaben“ aus dem Lader des Backends. Drei Zustände:
  1. nichts freigegeben, keine Sitzung oder kein Athlet: Seite sieht aus wie heute;
  2. Freigaben vorhanden: je Person Name und Rolle, je Kategorie ein Knopf „… zurücknehmen“ (Wortlaut wie der Block „Nicht mehr in deiner Mannschaft“ in `components/cycle/CycleAccessManager.tsx`); dazu, falls gesetzt, „Ampelstatus für den VBG-Export“ mit „Zurücknehmen“;
  3. Lesen gescheitert: ein Satz, dass die Freigaben gerade nicht geladen werden konnten. Nie wie „nichts freigegeben“.
- Neue Client-Komponente unter `src/components/cycle/`. Nicht optimistisch: Eine Freigabe verschwindet erst nach bestätigter Rücknahme. Bei „Ergebnis unbekannt“ neu laden (vorhandenes Muster `useActionResult`).
- Kategorienamen und Rollennamen nicht ein zweites Mal hinschreiben: aus `CycleAccessManager` in eine gemeinsame Stelle ziehen, Aussehen der Zyklus-Seite bleibt gleich.
- Handy zuerst (375 px), Tippflächen mindestens 44 px, längster Name „Maximilian Oberhuber-Stein“ passt. Skills `design-system`, dann `varianten`: drei Anordnungen als statische Fassung unter `docs/prototypen/`, die beste gemessen und gebaut; HG sieht alle drei bei Gate B.

### Backend
- **Lesen:** `src/lib/cycle/zuruecknehmenServer.ts`, Lader für die Seite. Kennung nur aus der geprüften Sitzung (`auth.getUser()` des Nutzer-Clients), nie aus einem Parameter. Gibt zurück: Liste (staffId, Name, Rolle, Kategorien), VBG ja/nein, oder ausdrücklich „nicht lesbar“. Keine anderen Zyklusfelder abfragen. Fehlt ein Name, steht das da, kein Ersatzname.
- **Schreiben:** `src/app/expired/actions.ts` mit zwei Aktionen, die nur zurücknehmen: `freigabeZuruecknehmen({ staffId, category })` und `vbgFreigabeZuruecknehmen()`. Es gibt keinen Parameter `on` und keine Spielerkennung in der Eingabe. Kategorie gegen `FREIGABE_KATEGORIEN`, `staffId` als UUID prüfen.
- **Zuerst ein Charakterisierungstest, dann Halt** (c1-1): `setCycleAccess({ on: false })` gegen eine Attrappe: roher `error.message` bei gescheitertem Löschen, „Keine Freigabe vorhanden.“ bei 0 Zeilen, „Freigabe entzogen.“, Wurf bei gescheitertem Protokoll; ebenso die Antworten von `setVbgExportConsent(false)`. Der Lead committet ihn allein, weil der Zustand davor in git stehen muss; danach geht es weiter.
- **Eine Antwort auf „wie nimmt man zurück“:** der Kern (löschen mit `player_id`, `staff_id`, `category`; nur Gelöschtes protokollieren als `revoke`) steht einmal in `lib/cycle/`, nimmt `(client, playerId, …)` und **wirft** bei Fehlern. Jeder Aufrufer hüllt selbst: die neuen Aktionen unter `schreibAktion`; `setCycleAccess` bleibt ungehüllt und behält Meldungen und Wurf genau wie heute. Zweiter Kern `vbgZuruecknehmen(client, playerId)` daneben (c1-7).
- VBG-Kern: `update … where player_id = <Sitzung> and vbg_export_ok = true` mit `.select()` zum Zählen, kein `upsert`. 0 Zeilen heißt „schon zurückgenommen“: `ok: true`. `setVbgExportConsent(false)` ruft ihn; einziger Unterschied: Ohne vorhandene Zeile entsteht keine mehr mit `false`. Das ist nicht sichtbar und steht im Bericht.
- **Sitzung** (c1-6): „keine Sitzung“ nur bei `user == null` ohne Fehler oder `AuthSessionMissingError`. Jeder andere Fehler von `getUser()` ist „nicht lesbar“, in den Aktionen eine Meldung über `ohneAntwort`, nie „Nicht angemeldet“.
- **Keine Schleife** (c1-2): Weder Lader noch Aktionen noch Komponente rufen einen Wächter (`require…`) oder `redirect(`; der Lader hat kein `"use server"`. Die Prüfung in `test-zugang-gesperrt.mjs:443-449` auf diese drei Dateien ausweiten, je mit kaputter Fassung.
- **Ladezeit** (c1-3, Skill `ladezeit`): Freigaben mit Namen und `cycle_settings` in einem `Promise.all`, `.limit(300)` wie die Zyklus-Seite. Budget für `/expired` in `scripts/ladezeit/budget.json` nur in dieser einen Zeile anheben (erwartet höchstens 2 Runden, 3 Abfragen; geschätzt, mit `zaehle.mjs` messen), nie `--budget` für alle Seiten.
- Lader als `(client, playerId)` schreiben, damit die Zyklus-Seite ihn später rufen kann; ihre Umstellung gehört nicht hierher (c1-9).
- Mehrteiliges über `schreibAktion`: Gelöscht, aber nicht protokolliert, wird als solches gemeldet und nie als „Nicht gespeichert“.
- Kein Gate auf Geschlecht oder Sperre: Zurücknehmen der eigenen Freigabe ist in jedem Zustand erlaubt. Rolle muss nicht `player` sein, wenn Zeilen auf die eigene Kennung bestehen.
- Neues `scripts/test-zuruecknehmen.mjs`: Kern gegen eine Attrappe, dazu Verdrahtung im Syntaxbaum (kein `insert`/`upsert` auf `cycle_access_grants`, Kennung nur aus der Sitzung, Dienstzugang erst nach der Sitzungsprüfung). Jede Prüfung mit einer kaputten Fassung, die rot wird, darunter: Fehler beim Löschen verschluckt, Fehler beim Protokoll verschluckt (c1-8: `test-schreibpruefung.mjs` Teil 2 sieht `lib/` nicht), „Fehler der Anmeldung → keine Sitzung“.
- `test-zugang-gesperrt.mjs` und `test-zugang-frist.mjs` müssen grün bleiben; falls sie jede Aktion mit Dienstzugang auf `kontoGesperrt` festlegen, die Ausnahme benennen statt die Prüfung zu lockern.

### Storage
- Keine Migration. Nur eine Probe in `scripts/sicherheit/` (eigener Abschnitt oder eigene Datei, wie `zugang.mjs`) gegen den lokalen Stack: gesperrte Athletin A mit Freigaben und VBG-Freigabe, zweite Athletin B.
  1. Nach der Rücknahme liest der Betreuer A's Zyklusdaten über die Schnittstelle nicht mehr, vorher schon.
  2. B's Freigaben und Einstellungen sind unverändert.
  3. Über die Schnittstelle bleibt A bei PT403 gesperrt.
  4. Protokoll: genau eine Zeile `revoke` je zurückgenommener Freigabe.
- **Der echte Weg wird gemessen, keine Nachbildung** (c1-5): Die Probe ruft den Kern aus `lib/cycle/` mit der Kennung aus `auth.getUser(<Token der gesperrten Athletin>)`, ohne eigenes `delete`. Gemessene Tabellen je Kategorie: `detail` → `cycle_checkins`, `cycle_checkin_symptoms`, `cycle_custom_symptoms`, Blutungsangaben; `contraceptive` → `cycle_settings`; `insights` → die Freigabezeile, die der Betreuer in `cycle_access_grants` liest (den Inhalt rechnet die App mit dem Dienstzugang).
- Beide Sperrarten: abgelaufen und deaktiviert mit laufendem Token. Aufräumen auch bei Abbruch (Fehlerarchiv ath-wam).

### Critical
Review depth: **deep** — Dienstzugang an der Datenbanksperre vorbei, Gesundheitsdaten.
Look at:
- `src/app/expired/actions.ts` — die Kennung stammt nur aus der geprüften Sitzung; keine Eingabe kann eine fremde Zeile treffen; nichts kann freigeben.
- Lader — gibt nur Namen, Rolle, Kategorie und VBG ja/nein heraus; ein Lesefehler sieht nie aus wie „nichts freigegeben“.
- gemeinsamer Kern — `setCycleAccess` verhält sich wie vorher (Meldungen, Protokoll, Reihenfolge); Teilerfolg wird richtig gemeldet.
- VBG — `update` legt keine Zeile an, wirkt im Export.
- `/expired` — keine Schleife, kein Fehler ohne Sitzung, für Betreuer unverändert.
- Tests und Probe — jede Prüfung kann rot werden.

### Device check
Lanes: web. Port 3111.
Start data: Demo-Athletin mit zwei Freigaben an eine Person, einer an eine zweite und gesetzter VBG-Freigabe; danach `access_until` auf gestern. Dazu ein abgelaufener Athlet ohne Freigaben. Anmeldung über den `Sign-in:`-Helfer.
Steps (web, iPhone-Ansicht):
  1. Als abgelaufene Athletin anmelden → „Kein Zugang“, darunter „Deine Freigaben“ mit beiden Personen und dem VBG-Eintrag, darunter „Abmelden“.
  2. Bei Person 1 eine Kategorie zurücknehmen → nur dieser Eintrag verschwindet, die übrigen bleiben.
  3. Seite neu laden → derselbe Stand.
  4. VBG zurücknehmen → der Eintrag verschwindet.
  5. Rest zurücknehmen → Seite wie heute, nur Text und „Abmelden“.
  6. Als abgelaufener Athlet ohne Freigaben anmelden → Seite wie heute.
  7. `/training/zyklus` in der Adresse aufrufen → wieder „Kein Zugang“.
  8. Zweite Athletin mit einer Freigabe anmelden, solange sie aktiv ist → Startseite. Dann deaktiviert der Lead das Konto wie `toggleActive` (Anmeldesperre und `active = false`). Seite neu laden → „Kein Zugang“ mit „Deine Freigaben“. Freigabe zurücknehmen → der Eintrag verschwindet.
Nicht gemessen: dass `/expired` nach Ablauf des Tokens nicht mehr erreichbar ist.

### Documentation
`ARCHITEKTUR.md` (Zeile: Wie nimmt ein gesperrtes Konto Freigaben zurück?), `docs/aenderungen.md`, `docs/grosses-update.md` (keine Migration, nur Code), `docs/gesundheitsdaten.md` (Widerruf, Fenster für Deaktivierte). In den Fahrplan als Prüfung vor dem großen Update, erwartet viermal `t`:
`select has_table_privilege('service_role', 'public.cycle_access_grants', 'DELETE') as grants_delete, has_table_privilege('service_role', 'public.cycle_access_log', 'INSERT') as log_insert, has_table_privilege('service_role', 'public.cycle_settings', 'UPDATE') as settings_update, (select rolbypassrls from pg_roles where rolname = 'service_role') as bypassrls;`

## Controls per layer
- **Regel (lib):** `test-zuruecknehmen.mjs` fängt falsche Filter, Protokoll ohne Löschung, verschluckten Fehler.
- **Server-Aktion:** Syntaxbaum-Prüfung fängt Kennung aus der Eingabe, Freigeben, Dienstzugang vor der Sitzung. Sie sieht nicht, ob die Sitzung zur Laufzeit gilt: das misst die Browser-Prüfung.
- **Datenbank:** Probe fängt fremde Zeilen, weiter lesenden Betreuer, aufgeweichte Sperre.
- **Oberfläche:** device-Durchgang. Der Zustand „Lesen gescheitert“ wird im Test der Komponente nicht gesehen (kein JSX): critical liest ihn, frontend zeigt ihn einmal mit erzwungenem Fehler.
- **Offen:** echtes iPhone mit Safari (ath-pz7.22).

## Sequencing
critical (Plan, erledigt) → backend (Charakterisierungstest, Halt, Commit, weiter) → storage (Probe) → frontend → critical (Diff) → device → docs erst bei `/team:close-task`. Schreibende Durchgänge nacheinander im selben Worktree.

## Acceptance criteria
- [ ] Abgelaufene Athletin, und deaktivierte solange ihr Zugangstoken gilt, nimmt jede Zyklus-Freigabe und die VBG-Freigabe auf `/expired` zurück.
- [ ] Danach liest der Betreuer die Daten über die Schnittstelle nicht mehr (gemessen).
- [ ] Kein Weg, dort etwas freizugeben oder ein anderes Konto zu ändern (gemessen).
- [ ] Ohne Freigaben sieht `/expired` aus wie heute; ein Lesefehler wird genannt.
- [ ] Jede Rücknahme steht im Protokoll; ein fehlender Eintrag wird gemeldet.
- [ ] `node scripts/check.mjs`, `npx tsc --noEmit`, `npx next build` grün; Zyklus-Seite unverändert.

## Gate A decisions
- HG 29.12.2026, Chat und Befehl `/team:plan-task ath-e3y Nacht: Plan nach Prüfung durch critical ohne Rückfrage bauen, nur lokal`: Freigabe im Voraus, gültig nach der Planprüfung.
- Nach critical 1 (concerns) eingearbeitet, Umfang unverändert; HGs Freigabe im Voraus gilt damit.
- HG 29.12.2026, Dialog: „Beide, Anmeldesperre bleibt (Recommended)“.
- Nur lokal: kein Push, kein CI (GitHub-Läufe gesperrt, ath-ruq); stattdessen die lokalen Prüfungen. Gate B durch HG am Morgen.
