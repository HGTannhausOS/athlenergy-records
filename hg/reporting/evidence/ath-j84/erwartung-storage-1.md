# Vorhersagen zu den Mutanten (ath-j84, storage, vor jeder Messung geschrieben, 28.12.2026)

Jede Mutante laeuft zurueckgerollt. Vorhergesagt: welche Proben rot werden, mit Name. Alles andere bleibt gruen.

## Abschnitt 14 von angriffe.mjs (`--mutante14 <datei>`, SQL vor jeder Probe des Abschnitts)

M14-1 `mutante14-cascade.sql`: injury_notes.author_id zurueck auf `on delete cascade` (nicht aufschiebbar).
  Rot: „Katalog: Loeschregeln …“ (injury_notes.author_id: cascade statt no action);
  „Betreuer mit Notiz in fremder Akte: abgelehnt“ (geloescht, 0|0|0);
  „Athlet mit Notiz in fremder Akte (Rolle gewechselt): abgelehnt“;
  „Ohne Ende der Transaktion meldet die Datenbank … noch nichts“ bleibt gruen (geloescht ist 0|0);
  Selbsttests Katalog: „heiler Stand ohne Meldung“ und „neue Spalte ohne Loeschregel ist erlaubt ohne Meldung“ rot (die Mutante meldet sich dort),
  die Selbsttests „… wird gemeldet“ bleiben gruen, ausser „haltender Schluessel zurueck auf cascade“ (dessen drop/add laeuft auf dem Mutantenstand, Meldung kommt trotzdem) → gruen.
  Verletzung loeschen: gruen (Notiz geht mit der Verletzung so oder so).

M14-2 `mutante14-sofort.sql`: akte_access_log.actor_id `on delete no action` NICHT aufschiebbar.
  Rot: Katalog (akte_access_log.actor_id: nicht aufschiebbar);
  „Athlet als eigener Akteur, player_id-Schluessel juenger“ (abgelehnt statt geloescht: Pruefausloeser des
  aelteren akte_access_log_actor_id_fkey feuert vor der Kaskade ueber player_id) — UNSICHER: Ob die
  Reihenfolge zu „abgelehnt“ fuehrt, haengt an der OID-Folge; Vorhersage: genau eine der drei
  „eigener Akteur“-Proben wird rot, mindestens die mit juengerem player_id-Schluessel;
  Selbsttests „heiler Stand“ und „neue Spalte ohne Loeschregel“ rot.
  „Betreuer mit Zugriffsprotokoll der Akte: abgelehnt“ bleibt gruen (sofort abgelehnt, Zeilen da).

M14-3 `mutante14-rolle.sql`: Einfuegeregel ohne `ist_betreuerkonto(staff_id)` und ohne `me.role = 'player'`.
  Rot: „Athletin protokolliert revoke fuer einen anderen Athleten“ (1 Zeile),
  „Athletin protokolliert revoke fuer ein Konto, das es nicht gibt“ → NEIN: scheitert am Fremdschluessel
  (staff_id muss es geben) → Probe wirft „Probe selbst fehlerhaft“ (Fremdschluessel ist aufgeschoben, also
  erst am Ende: in `als` nicht geprueft, Zeile zaehlt 1) → Vorhersage: rot mit 1 Zeile;
  „Athletin protokolliert grant fuer einen anderen Athleten (mit Freigabe an ihn)“ rot;
  „<Rolle> protokolliert fuer sich mit eigener Freigabe“ fuer Trainer, Athletiktrainer, Physio, Admin rot.
  Alle setCycleAccess-Proben gruen.

M14-4 `mutante14-spalte.sql`: neue Spalte `public.injury_notes.gegengelesen uuid references profiles on delete cascade`.
  Rot: Katalog (injury_notes.gegengelesen: cascade auf profiles, nicht in der Liste);
  Selbsttests „heiler Stand“, „neue Spalte ohne Loeschregel“ rot. Loeschproben gruen (Spalte leer).

## Statischer Test (test-migrations.mjs Abschnitt 8)

Die vier Faelle stehen als Selbsttests darin (kaputte und heile Fassung):
„haltender Schluessel zurueck auf cascade“, „haltender Schluessel nicht aufschiebbar“ /
„… not deferrable geschrieben“ / „… per alter constraint not deferrable“, „neue Spalte mit fremdem Namen …“
(vier Schreibweisen). Die Einfuegeregel prueft er nicht (keine Policy-Pruefung in Abschnitt 8; die Regel
prueft 0167 selbst und angriffe.mjs Abschnitt 14 C).
Zusaetzlich: echte Mutante MS-1 – eine Kopie des Migrationsordners mit einer Datei 0168, die
injury_notes.author_id auf cascade zurueckstellt → der echte Lauf meldet „injury_notes.author_id:
zurueckgedreht auf cascade (0168_…)“. MS-2: Datei 0168 mit `create table public.zz (x uuid references
public.profiles(id) on delete cascade)` → „zz.x: cascade auf profiles, nicht in der Liste“.

## Selbstpruefung von 0167 (Kopie mit eingefuegter Aenderung, `commit` → `rollback`)

MV-1 vor der Vorpruefung: templates.owner_id auf cascade → Selbstpruefung 2 bricht ab
  („Andere Fremdschluessel geaendert: templates.templates_owner_id_fkey …“)? NEIN – der Schnappschuss wird
  NACH der Mutation genommen. Vorhersage: kein Abbruch durch 2. Stattdessen Mutation zwischen Vorpruefung
  und Selbstpruefung einfuegen: dann Abbruch „Andere Fremdschluessel geaendert“.
MV-2 zwischen Regeln und Selbstpruefung: `grant update on public.cycle_access_log to authenticated`
  → Abbruch „Rechte auf cycle_access_log nicht wie erwartet: authenticated UPDATE noch da“.
MV-3 dort: Ausloeser auf cycle_access_log → Abbruch „Ausloeser auf cycle_access_log, die keine Migration kennt“.
MV-4 vor der Vorpruefung: vbg_export_log.actor_id auf set null → Abbruch der Vorpruefung
  („vbg_export_log.actor_id: unerwartet (loeschen n …)“).
MV-5 dort: ist_betreuerkonto mit anderem Rumpf → Abbruch „gibt es schon mit anderem Rumpf“.
