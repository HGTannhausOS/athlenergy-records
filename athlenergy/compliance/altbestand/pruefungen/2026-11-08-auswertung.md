# Prüfung 2026-11-08 – Auswertung

Register: `docs/datenschutz/register/` (Stand dieses Commits)
athlenergy: `8fc1232` + Arbeitsbaum chore/datenschutz-register
Datenbank: lokale Supabase (Docker), Demo-Daten aus `scripts/lokal-aufsetzen.mjs` – **eine** Datenlage
Rohausgabe: `2026-11-08-lauf.md` (vom Skript geschrieben, unverändert)

**Unveränderlich.** Diese Datei hält fest, was am 08.11.2026 auf diesem
Stand beobachtet wurde. Was danach passiert, steht in `docs/befunde.md`.

**Gilt für die lokale Datenbank.** Schema und RLS sind dieselben wie in
der echten (gleiche Migrationen), die Daten nicht. Eine Aussage über die
echte Datenbank ist eine Vermutung.

**Vorgeschichte des Laufs:** Ein erster Lauf am selben Abend hatte zwei
Lücken, die der Agent `pruefer` fand: Der Trainer-Fall konnte nicht rot
werden, und „fremd = 0“ unterschied nicht zwischen „gesperrt“ und „nichts
da“. Das Skript zeigt jetzt je Tabelle `moeglich=` und rechnet für jeden
Vereinswechsel zuerst einen Kontrollfall. Die Rohausgabe hier stammt aus
dem verbesserten Skript.

## Zusammenfassung

Gezählt per Skript über beide Register (39 Einträge):

| Bahn | Einträge | Ergebnis |
|---|---|---|
| Bewertet: `gilt`, Ebene rls/schema/client | 9 | 1 erfüllt (nur lokal) · 6 teilweise · 1 Lücke · 1 nicht geprüft |
| Nicht Sache des Codes: `gilt`, Ebene betrieb/recht | 9 | nicht bewertet – Stand je Eintrag unten |
| Offene Fragen: `unklar` | 21 | nicht bewertet, nie als bestanden gezählt |

Keine Gesamtquote (README, „Prüfungen“).

## Was die Messung kann

- **Selbstprobe:** Mit abgeschaltetem RLS sieht `anon` 2 997 fremde Zeilen in
  `wellness_entries` (Besitz über `player_id`) und 36 in `injury_phases`
  (Besitz über `injury_id→injuries`). Beide Wege schlagen also an.
- **Kontrollfälle vor dem Vereinswechsel:** Trainer sieht 149, Athletiktrainer
  257, Physio 149, Admin 306 Zeilen der beiden Verschobenen. „fremd = 0“
  danach ist damit ein echtes „gesperrt“.
- **Fingerabdruck** (Mannschaften, Vereine, Profile, Zyklus-Freigaben,
  RLS-Status aller Tabellen) vorher = nachher.

## Bewertet

### DSGVO-A25-03 – erfüllt, nur lokal
Verlangt: Ohne Anmeldung, nur mit dem öffentlichen Schlüssel, ist keine Zeile lesbar.
Beleg: Q3 `anon`: 27 deklarierte Tabellen, sichtbar 0 von 9 214 vorhandenen Zeilen, verweigert 0.
Urteil: Für die 27 deklarierten Tabellen auf der lokalen Datenbank liest `anon` nichts. Nicht geprüft: die übrigen Tabellen, Dateiablage (Storage), der echte Server.

### DSGVO-A05-06 – teilweise
Verlangt: RLS an; `anon` liest nichts; Staff liest nur die eigene(n) Mannschaft(en).
Beleg:
- Q1: RLS in allen 27 Tabellen an, nirgends erzwungen (`force`); `anon` und `authenticated` haben überall SELECT- und INSERT-**Rechte** – RLS ist die einzige Sperre.
- Q3, auf eine Mannschaft beschränkt [konstruiert]: Trainer und Physio fremd 0 (von 7 630 möglichen).
- **Q3 Athletiktrainer, auf eine Mannschaft beschränkt: 259 fremde Zeilen**, alle Zyklus (cycle_checkins 101, cycle_checkin_symptoms 155, cycle_custom_symptoms 1, cycle_settings 2) – von Athletinnen anderer Mannschaften, die ihm Zyklusdaten freigegeben haben (`cycle_access_grants`).
- **Q3 Vereinswechsel [konstruiert]: Athletiktrainer sieht weiter 108 Zeilen** der gewechselten Athletin (Zyklus; Q3.G: sie hat ihm detail, contraceptive und insights freigegeben). Trainer und Physio: 0.
- **Q3 Admin sieht den fremden Verein: 306 Zeilen.** Im Code gewollt (`src/lib/auth/teamZugang.ts`: `role === "admin"` → jede Mannschaft); ob das passt, hängt daran, ob Admin der Plattformbetreiber ist.
Urteil: Die Mannschafts- und Vereinsgrenze hält für Trainer und Physio. Persönliche Zyklus-Freigaben gelten über Mannschafts- und Vereinsgrenzen hinweg. Admin ist vereinsübergreifend. Nur lokal, eine Datenlage.

### DSGVO-A32-03 – teilweise
Verlangt: Vertraulichkeit wie A05-06; Integrität: kein Schreiben in fremde Mannschaften.
Beleg: Vertraulichkeit siehe A05-06. Schreibrechte nicht gemessen.
Urteil: Lesen teilweise (wie A05-06), Schreiben nicht geprüft.

### DSGVO-A25-02 – teilweise
Verlangt: Voreinstellung so wenig wie nötig.
Beleg: Zyklus-Rohdaten nur mit Freigabe (Physio ohne Freigabe: 0). **Der Trainer sieht die Verletzungsakte seiner Mannschaft samt Behandlungen** (Kontrollfall: injuries 7, physio_sessions 69, pain_reports 37, anamnesis_records 2 sichtbar) – Migration 0006 beschreibt seine Leserechte als „Monitoring + Fortschritt“. Die Zyklus-Ampel ist laut Migration 0086 ohne Freigabe sichtbar (gelesen, nicht gemessen).
Urteil: Zyklus-Rohdaten ja; Akte für Trainer und Zyklus-Ampel offen (Fragen 06, 08).

### DSGVO-A09-01 – teilweise
Verlangt: Deklaration aller Gesundheitstabellen/-spalten; Neues wird gemeldet.
Beleg: `gesundheitsdaten.md`: 22 Tabellen Art. 9, 3 Spalten in anderen Tabellen (davon 2 „Einordnung offen“), 5 Tabellen offen. Q2.1: 7 nicht deklarierte Tabellen mit Gesundheitswort – `akte_access_log`, `cycle_access_log`, `cycle_access_grants` gehören in die Deklaration; `anamnesis_templates`, `rehab_test_defs`, `physio_availability_*` sind Wortfehltreffer. Q2.2: 10 Spalten, keine Gesundheitsangabe. Q2.3: keine deklarierte Tabelle fehlt.
Urteil: Deklaration existiert und wird geprüft; drei Tabellen nachtragen.

### DSGVO-A05-03 – teilweise
Verlangt: Jede Gesundheitsspalte hat einen deklarierten Zweck.
Beleg: Zweck je Tabelle in `gesundheitsdaten.md`. Nicht geprüft: Kopien in `report_snapshots`, PDF/CSV.
Urteil: Tabellen ja, Kopien nicht untersucht.

### DSGVO-A17-01 – teilweise
Verlangt: Löschen eines Athleten löscht seine Zeilen überall.
Beleg: Q4: 26 von 77 Fremdschlüsseln auf `profiles` ohne `cascade`, alle auf Autor-Spalten (`created_by`, `filled_by`, `booked_by` …); kein `player_id`-Schlüssel darunter.
Urteil: Die `player_id`-Zeilen löschen mit (Katalog, Löschung nicht ausgeführt). Ob ein Athlet als Autor in Zeilen steht, die die Löschung blockieren, ist nicht geprüft. Staff-Konten, die Einträge angelegt haben, lassen sich nicht löschen, ohne die Einträge umzuhängen.

### DSGVO-A05-05 – Lücke
Verlangt: Je Gesundheitstabelle eine Löschfrist und ein Mechanismus.
Beleg: Q5: keine Trigger auf den 27 Tabellen; Erweiterungen ohne `pg_cron`; keine geplanten Jobs in den Migrationen; keine `vercel.json`.
Urteil: Kein automatisches Löschen vorhanden. Die Frist selbst ist Frage 13.

### DSGVO-A15-11 – nicht geprüft
Verlangt: Kopie aller eigenen Zeilen für den Athleten.
Urteil: In diesem Lauf nicht untersucht.

## Nicht Sache des Codes (Ebene betrieb/recht)

| Eintrag | Stand |
|---|---|
| A12-03 Antwort in einem Monat | kein Weg, alle Daten einer Person zu finden |
| A13-03 Datenschutzerklärung | nicht im Repo |
| A28-03 Auftragsverarbeitung | Verträge mit Supabase/Vercel: Selbstcheck HG |
| A30-01 Verzeichnis | fehlt |
| A32-02 Verschlüsselung | Transport per HTTPS/TLS; im Ruhezustand: Supabase-Tarif, ungeprüft; VBG-Export pseudonymisiert |
| A32-04 Wiederherstellung | Backups: Selbstcheck HG |
| A32-05 regelmäßige Prüfung | `check.mjs` und `pruefe.mjs` vorhanden; fester Rhythmus nicht vereinbart |
| A33-01, A33-08 Datenpannen | kein Ablauf, kein Protokoll |

## Offene Fragen (Klasse `unklar`, 21)

| Einträge | Beobachtung heute | geklärt durch |
|---|---|---|
| DSGVO-A07-01, A07-03, A07-05, A09-02, A13-09, A17-02 | allgemeine Einwilligung = Zeitpunkt am Profil, ohne Version und Widerruf | Frage 02, 05 |
| DSGVO-A08-01, A08-02 | keine Eltern-Zustimmung beim Erststart; VBG-Ablauf hat sie | Frage 04 |
| DSGVO-A09-09, BDSG-022-02 | Athletiktrainer liest die Akte (Migration 0077), Trainer ebenso (Kontrollfall oben) | Frage 02, 06, 07 |
| BDSG-022-05, BDSG-022-07, BDSG-022-10 | kein Trigger-Protokoll; Akte- und Zyklus-Zugriffe protokolliert die App selbst; Zugangsgrenze siehe A05-06 | Frage 02 |
| DSGVO-A07-06, BDSG-026-03, BDSG-026-07 | – | Frage 03 |
| DSGVO-A35-01, A35-05, A37-03, BDSG-038-02 | – | Frage 10, 11 |
| DSGVO-A20-01 | – | Frage 02, 16 |

## Was dieser Lauf nicht geprüft hat

- Die echte Datenbank (kein Zugriff, CLAUDE.md).
- Eine zweite Datenlage.
- Schreibrechte je Rolle (nur Lesen gemessen).
- Dateiablage (Supabase Storage), Server-Aktionen der App, PDF/CSV-Exporte.
- Tabellen außerhalb der Deklaration (nur deren Namen per Q2).
- Ob ein Zitat aus dem genannten Artikel stammt – der Zitatprüfer sucht im ganzen Gesetzestext.
