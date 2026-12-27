# Applicability — BDSG (Bundesdatenschutzgesetz)

Pack: compliance-eu-de 1.0.0-rc.1
Register: register/bdsg.md
Register-SHA-256: `43252cb827cf55b03fba05accf25771e7a83f212d2c0b5fbeba4fb1cca60a4d9`

## Hinweise

Bewertet am 2026-12-27 für athlenergy (ath-pz7.4, Durchgang 2), alle 75 Einträge des Registers
`register/bdsg.md`. Ausgangsmaterial war `altbestand/register/bdsg.md` (7 Einträge: BDSG-022-02, -022-05,
-022-07, -022-10, -026-03, -026-07, -038-02); jede Übernahme ist am Zitat des Packs, am Korpus
(`corpus/de_health_social/BDSG/BDSG.pdf`) und an den heutigen Tabellen, Policies und Routen geprüft, nicht
übernommen. Am Code ist nur geprüft, dass die in `Demands:` genannten Tabellen, Funktionen und Routen
existieren, nicht, ob eine Pflicht erfüllt ist. `Settled-by:` nennt die offenen Fragen in `ledger.md`.
Die DSGVO-Bewertung (`applicability/dsgvo.md`) ist die Grundlage; wo eine BDSG-Zeile eine DSGVO-Zeile
ergänzt oder einschränkt, nennt sie deren ID. Durchgang 3 (2026-12-27, nach critical Runde 1) hat
Wortlaut und `Settled-by:` berichtigt, keine Klasse: `cycle_access_log` hält nur Freigaben und Entzüge
fest, ein Leseprotokoll für Zyklusdaten gibt es nicht; BDSG-001-03 und -042-* verlangen nur noch, was
ihr Zitat trägt.

Anwendungsbereich, aus dem Text entschieden: Teil 2 gilt für nichtöffentliche Stellen (§ 1 Abs. 1 Satz 2,
§ 2 Abs. 4). Bei jeder Antwort auf Frage 01 (Verein, athlenergy, beide) ist der Verantwortliche eine
Stelle des privaten Rechts (wie DSGVO-A06-05); Zeilen, die nur öffentliche Stellen betreffen, sind
deshalb `excluded`. Teil 3 (§§ 45 bis 84) hat im Register keinen Eintrag; nach § 45 Satz 1 gilt er nur
für „die für die Verhütung, Ermittlung, Aufdeckung, Verfolgung oder Ahndung von Straftaten oder
Ordnungswidrigkeiten zuständigen öffentlichen Stellen", nach § 45 Satz 5 auch für deren
Auftragsverarbeiter. Keiner der möglichen Verantwortlichen ist eine solche Stelle, und athlenergy
verarbeitet nicht in deren Auftrag; Teil 3 bindet athlenergy deshalb nicht. Das kippt, sobald
athlenergy für eine solche Stelle verarbeitet (etwa als Auftragsverarbeiter einer Polizei- oder
Ordnungsbehörde). Keine Zeile ist eine Rechtsberatung oder ein Urteil darüber, ob athlenergy eine
Pflicht erfüllt.

### BDSG-001-01
Class:    binding
Demands:  Die Verarbeitung in der App ist automatisiert (Supabase, Next.js); das BDSG gilt für sie
          neben der DSGVO. Für das Projekt heißt das: Jede BDSG-Zeile, die hier `binding` ist, wird im
          Audit mitgeprüft, und die Dateien, die die App erzeugt und die außerhalb von ihr weiterleben
          (PDF-Berichte aus `lib/analytics/reportPdf`, die VBG-Datei aus `lib/vbg/xlsx`, der Word-Beleg
          aus `lib/vbg/docx`), samt ihren Ausdrucken in einer Ablage, sind im Verzeichnis (DSGVO-A30-01)
          als eigene Ablage benannt, weil auch sie unter das Gesetz fallen. Prüfbar: Nennt das
          Verzeichnis, wo diese Dateien nach dem Export liegen?
Scope:    Ausgenommen sind nur ausschließlich persönliche oder familiäre Tätigkeiten; ein Verein oder
          ein Betreiber, der Daten von Athleten verwaltet, tut das nicht.
Flips-on: Ein Verantwortlicher wird öffentliche Stelle im Sinne von § 2 Abs. 1 bis 3 (dann gelten Teil 1
          und die Vorschriften für öffentliche Stellen statt der für nichtöffentliche).

### BDSG-001-02
Class:    binding
Demands:  Das BDSG gilt, weil im Inland verarbeitet wird: Athleten und Betreuer deutscher Vereine geben
          die Daten in Deutschland ein, und die VBG-Weitergabe (`vbg_consents`, `lib/vbg/xlsx`) richtet
          sich an die deutsche gesetzliche Unfallversicherung. Prüfbar: Liegt ein Verein mit Sitz
          außerhalb Deutschlands in `clubs`? Wenn ja, ist für ihn festzustellen, ob Nr. 1 oder eine andere
          Nummer von § 1 Abs. 4 greift.
Scope:    Wo die Server stehen, ändert Nr. 1 nicht, solange die Eingabe im Inland geschieht; ob Daten in
          ein Drittland gehen, ist eine eigene Frage (Frage 12, DSGVO Kapitel V). Die Annahme „deutsche
          Vereine" stützt sich auf den VBG-Weg und die deutschsprachigen Texte, nicht auf die echte
          Datenbank.
Flips-on: Ein Verein oder Verantwortlicher ohne Verarbeitung im Inland (Verein im Ausland, der die App
          nutzt): dann ist § 1 Abs. 4 Nr. 2 oder 3 zu prüfen.

### BDSG-001-03
Class:    binding
Demands:  Keine eigene Anforderung an die App. § 1 Abs. 2 Satz 3 ist eine Vorrangregel: Gesetzliche
          Geheimhaltungspflichten und Berufs- oder besondere Amtsgeheimnisse, die nicht auf Gesetz
          beruhen, bleiben neben dem BDSG bestehen; keine Erlaubnis des BDSG (etwa § 22, § 26) hebt sie
          auf. Für das Projekt heißt das nur: Wo eine solche Pflicht besteht, wird eine Zugriffsregel auf
          Akte-Tabellen (`injuries`, `injury_notes`, `physio_sessions`, `anamnesis_records`) nicht allein
          mit einer BDSG-Vorschrift begründet. Prüfbar: Begründet eine Zeile dieser Anwendbarkeit, eine
          Policy oder ein Kommentar im Code den Zugriff einer Rolle auf diese Tabellen allein mit einer
          BDSG-Erlaubnis, obwohl für die Rolle eine Schweigepflicht in Frage steht (Frage 07)?
Scope:    Welche Schweigepflicht wen trifft (§ 203 StGB für Physios, Trainer, Athletiktrainer), ist
          Frage 07 und der StGB-Teil des Packs, nicht diese Zeile. Ob die Vertraulichkeit, die Physios
          auf `/consent/physio` (Abschnitt 3, versioniert in `consent_records`) übernehmen, ein
          „Berufsgeheimnis, das nicht auf gesetzlichen Vorschriften beruht" ist, ist eine Rechtsfrage,
          die diese Zeile nicht entscheidet; die Zeile verlangt deshalb nicht, dass die App diese
          Bedingungen einhält (Durchgang 2 hatte das ohne Kennzeichnung angenommen). Dass deren Satz
          „Jeder Zugriff auf Verletzungsakten wird protokolliert" laut Code nicht stimmt (nur Akte-Seiten,
          Kurzakte und Schreibaktionen schreiben `akte_access_log`), steht im Bericht als Hinweis an HG.
Flips-on: n/a

### BDSG-022-01
Class:    undetermined
Demands:  Stützt sich eine Verarbeitung von Gesundheitsdaten auf Rechte und Pflichten aus dem Recht der
          sozialen Sicherheit (gesetzliche Unfallversicherung, VBG): Die Vorschrift ist benannt, nur die
          Felder, die sie verlangt, werden dafür verarbeitet (heute die VBG-Felder in `injuries`, etwa
          `mechanism_vbg`, `contact_type`, `ground`, `medication`), und die Maßnahmen nach § 22 Abs. 2
          (BDSG-022-05 bis -15) sind zugeordnet.
Scope:    Die VBG-Weitergabe steht heute auf Einwilligung (`vbg_consents`). Befund A1 des
          VBG-Prüfberichts nennt eine Pflicht aus dem Unfallversicherungsrecht als möglich; dieses Recht
          liegt nicht im Korpus. Gleiche Frage wie DSGVO-A09-03 und -A09-10.
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### BDSG-022-02
Class:    undetermined
Demands:  Stützt sich die Physio- und Akte-Verarbeitung auf § 22 Abs. 1 Nr. 1 Buchst. b: Akte, Anamnese,
          Reha und Physio-Sitzungen (`injuries`, `injury_notes`, `anamnesis_records`,
          `physio_sessions`, `rehab_goals`, `rehab_plan_items`, `rehab_plan_checks`,
          `rehab_test_results`, `pain_reports`) liest und schreibt nur, wer einer Geheimhaltungspflicht
          unterliegt oder unter der Verantwortung einer solchen Person arbeitet. Heute lesen und
          schreiben Physio und Athletiktrainer der Mannschaft (`can_treat_player`), Trainer lesen
          `injuries` (B-114). Prüfbar per Probe je Rolle (`physio`, `athletic_trainer`, `trainer`,
          Admin) auf diese Tabellen.
Scope:    Physio-Bereich. `/consent/physio` Abschnitt 5 sagt, die App begründe keinen
          Behandlungsvertrag mit dem Betreiber; Behandlung und Dokumentationspflicht bleiben bei der
          Physio oder ihrer Organisation. Ob Buchst. b trägt, ist Frage 02; ob Trainer und
          Athletiktrainer einer entsprechenden Geheimhaltungspflicht unterliegen, Frage 07. Gleiche
          Grenze wie DSGVO-A09-09 und -A09-12.
Flips-on: n/a
Settled-by: Fragen 02 und 07 (ledger.md)

### BDSG-022-03
Class:    undetermined
Demands:  Stützt sich eine Verarbeitung auf das öffentliche Interesse im Bereich der öffentlichen
          Gesundheit (etwa Prävention durch die VBG): Die Vorschrift ist benannt, und die berufs- und
          strafrechtlichen Vorgaben zum Berufsgeheimnis, die das Zitat zusätzlich verlangt, sind in der
          Zugriffsregel der betroffenen Tabellen abgebildet (welche Rolle liest welche Spalte der Akte).
Scope:    athlenergy selbst verfolgt keinen Zweck der öffentlichen Gesundheit; Kandidat ist allein der
          VBG-Weg (Befund A1). Gleiche Frage wie DSGVO-A09-10.
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### BDSG-022-04
Class:    undetermined
Demands:  Stützt sich eine Verarbeitung auf ein erhebliches öffentliches Interesse: Das Interesse ist
          benannt, die Abwägung nach § 22 Abs. 1 letzter Halbsatz (Interessen des Verantwortlichen
          überwiegen) ist festgehalten, und die Maßnahmen nach Abs. 2 sind zugeordnet.
Scope:    Im Code ist kein solcher Zweck erkennbar; ob die Beratung einen sieht, ist Frage 02. Gleiche
          Frage wie DSGVO-A09-08.
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### BDSG-022-05
Class:    undetermined
Demands:  Gilt § 22 Abs. 1 (oder über § 26 Abs. 3, § 27 Abs. 1, § 37 Abs. 2 sein Abs. 2): Die
          Maßnahmen zur Wahrung der Interessen der Athleten sind an einer Stelle schriftlich benannt, je
          Maßnahme Nr. 1 bis 10 aus Abs. 2 Satz 2 mit „gewählt, steckt in …" oder „nicht gewählt, weil …"
          (BDSG-022-06 bis -15). Prüfbar: Gibt es dieses Dokument, und nennt es für jede gewählte
          Maßnahme eine Tabelle, Policy, Funktion oder einen Ablauf?
Scope:    Hängt an der Rechtsgrundlage. Unabhängig davon verlangen DSGVO Art. 5, 25 und 32 (DSGVO-A05-*,
          -A32-*) für dieselben Daten Schutzmaßnahmen; das Dokument kann beide bedienen.
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### BDSG-022-06
Class:    undetermined
Demands:  Gilt § 22: Unter Nr. 1 ist benannt, welche technisch-organisatorischen Maßnahmen sicherstellen,
          dass die Verarbeitung der DSGVO folgt: mindestens RLS auf jeder Tabelle mit Gesundheitsdaten
          (Deklaration `docs/datenschutz/gesundheitsdaten.md`), die Proben `scripts/datenschutz/pruefe.mjs`
          und `scripts/sicherheit/angriffe.mjs`, und die Feldprüfung der Anwendbarkeit.
Scope:    Der Inhalt deckt sich mit DSGVO-A24-01 und -A32-01; die Zeile verlangt nur, dass er für den
          § 22-Fall benannt ist.
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### BDSG-022-07
Class:    undetermined
Demands:  Gilt § 22 und ist Nr. 2 gewählt: Für jede Tabelle der Deklaration lässt sich nachträglich
          feststellen, wer eine Zeile eingegeben, geändert oder entfernt hat. Heute gibt es das für die
          Akte nur auf den Wegen, die eine Zeile in `akte_access_log` schreiben (Server-Aktionen über
          `audit()` in `akte/actions.ts`, „best effort": ein fehlgeschlagener Eintrag bleibt still; kein
          Trigger), und für Änderungen der Zyklus-Freigaben (`cycle_access_log`: `grant`, `revoke`,
          `auto_revoke`), nicht für die Zyklusdaten selbst; für `wellness_entries`, `hrv_entries`,
          `cycle_checkins`, `diagnostics`, `rehab_*` und `pain_reports` gar nicht. Prüfbar:
          Hinterlässt ein direkter Schreibzugriff über PostgREST auf `injuries` (ohne die Server-Aktion)
          eine Protokollzeile? Wird Nr. 2 nicht gewählt, ist begründet, warum nicht.
Scope:    Gilt in den Fällen des § 22 Abs. 1. Dieselbe Nachweisbarkeit verlangt die DSGVO für die
          Rechenschaft (DSGVO-A05-07) unabhängig von der Grundlage. Die Policy `cycle_access_log_player`
          (0086) ist `for all` für die Athletin; ob sie eigene Protokollzeilen ändern oder löschen kann,
          zeigt erst eine Probe (Vermutung aus dem SQL).
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### BDSG-022-08
Class:    undetermined
Demands:  Gilt § 22 und ist Nr. 3 gewählt: Wer mit Gesundheitsdaten arbeitet (Rollen `trainer`,
          `athletic_trainer`, `physio`, Admins), ist vor dem ersten Zugriff auf den Umgang hingewiesen
          worden, und das ist je Person mit Fassung und Datum gespeichert. Heute gibt es das für Physios
          (`/consent/physio`, `consent_records`), für Trainer, Athletiktrainer und Admins nicht.
          Prüfbar: Gibt es für jede Betreuerrolle eine gespeicherte Bestätigung?
Scope:    Gilt in den Fällen des § 22 Abs. 1; dieselbe Unterweisung ist Teil der Weisung nach
          DSGVO-A29-01 und -A32-07.
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### BDSG-022-09
Class:    undetermined
Demands:  Gilt § 22 und ist Nr. 4 gewählt, oder ist eine Beauftragte ohnehin Pflicht (BDSG-038-01,
          -038-02): Sie ist benannt, und ihr Kontakt steht in `vbg_controller_settings.dpo_contact` und in
          der Information nach Art. 13.
Scope:    Nr. 4 ist eine wählbare Maßnahme, keine eigene Benennungspflicht; die Pflicht folgt aus § 38
          (Frage 11).
Flips-on: n/a
Settled-by: Fragen 02 und 11 (ledger.md)

### BDSG-022-10
Class:    undetermined
Demands:  Gilt § 22 und ist Nr. 5 gewählt: Der Zugang zu Gesundheitsdaten ist je Rolle und Mannschaft
          beschränkt, über die vorhandenen Helfer (`can_view_player`, `can_coach_player`,
          `can_treat_player`, `cycle_can_see`, `staff_teams`), belegt per Probe je Rolle; innerhalb
          der Rolle `athletic_trainer` ist festgehalten, warum sie Akte-Tabellen schreibt
          (`can_treat_player` über `coaches_team`, 0078). Auftragsverarbeiter (Supabase, Vercel) haben
          Zugang nur über ihre Verträge.
Scope:    Gilt in den Fällen des § 22 Abs. 1; dieselbe Grenze verlangt unabhängig davon die DSGVO
          (DSGVO-A05-06, -A32-03).
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### BDSG-022-11
Class:    undetermined
Demands:  Gilt § 22 und ist Nr. 6 gewählt: Wo Daten die App verlassen, sind sie pseudonymisiert, wenn der
          Zweck den Namen nicht braucht. Heute: VBG-Datei über `lib/vbg/pseudonym` und
          `profiles.vbg_code` (0125). PDF-Berichte und ACWR-CSV tragen Namen; je Export ist begründet,
          warum.
Scope:    Gilt in den Fällen des § 22 Abs. 1; Pseudonymisierung verlangt auch DSGVO-A25-01 und -A32-02.
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### BDSG-022-12
Class:    undetermined
Demands:  Gilt § 22 und ist Nr. 7 gewählt: Transport nur verschlüsselt (HTTPS, TLS zu Supabase), der Weg
          der VBG-Datei zur VBG ist verschlüsselt (`vbg_controller_settings.transmission_route`,
          Befund B2), und ob die Datenbank im Ruhezustand verschlüsselt ist, ist festgestellt.
Scope:    Gilt in den Fällen des § 22 Abs. 1; dieselbe Forderung steht in DSGVO-A32-02.
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### BDSG-022-13
Class:    undetermined
Demands:  Gilt § 22 und ist Nr. 8 gewählt: Vertraulichkeit und Integrität per Probe belegt (wie
          DSGVO-A32-03); Verfügbarkeit: Backups der echten Datenbank mit bekannter Frist und eine
          ausprobierte Wiederherstellung mit Datum (wie DSGVO-A32-04).
Scope:    Gilt in den Fällen des § 22 Abs. 1; die Forderung besteht über DSGVO Art. 32 ohnehin.
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### BDSG-022-14
Class:    undetermined
Demands:  Gilt § 22 und ist Nr. 9 gewählt: Es gibt ein festes Verfahren, das die Maßnahmen regelmäßig
          prüft, mit datiertem Ergebnis: `scripts/sicherheit/angriffe.mjs` (CI-Job `datenbank`),
          `scripts/datenschutz/pruefe.mjs` und `compliance-pack verify` vor jedem großen Update
          (`docs/grosses-update.md`); jedes Werkzeug hat eine Selbstprobe, die rot werden kann.
Scope:    Gilt in den Fällen des § 22 Abs. 1; deckt sich mit DSGVO-A32-05. Dass seit ath-pz7.4 keine
          Datenschutzprüfung mehr in CI läuft, nimmt HG an Gate B an oder nicht.
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### BDSG-022-15
Class:    undetermined
Demands:  Gilt § 22 und ist Nr. 10 gewählt: Für jede Übermittlung und jede Verarbeitung zu einem anderen
          Zweck gibt es eine Verfahrensregel. Heute: VBG-Weitergabe nur bei wirksamer Einwilligung
          (`vbg_consents`, aktive Fassung in `vbg_consent_texts`), protokolliert in `vbg_export_log`;
          für `report_snapshots` und PDF-Berichte an Dritte und für die Statistik aus `/consent` §4
          gibt es keine solche Regel. Prüfbar: Gibt es je Weg aus der Liste von DSGVO-A05-02 eine
          Regel, wer ihn auslöst und was vorher geprüft wird?
Scope:    Gilt in den Fällen des § 22 Abs. 1; Berichte an Dritte hängen zusätzlich an Frage 15, die
          Statistik an Frage 17.
Flips-on: n/a
Settled-by: Fragen 02, 15 und 17 (ledger.md)

### BDSG-024-01
Class:    conditional
Demands:  Gibt der Verantwortliche Daten aus der App zur Gefahrenabwehr oder Strafverfolgung heraus
          (etwa auf Anfrage der Polizei): Das geschieht über einen schriftlichen Handablauf, nicht über
          eine Funktion der App; festgehalten sind Anfrage, Erforderlichkeit, Abwägung gegen die
          Interessen der Person und was herausging. Prüfbar: Gibt es keinen Code-Pfad, der Daten für
          diesen Zweck außerhalb der Rollen und Mannschaften öffnet?
Scope:    Heute gibt es weder eine solche Funktion noch einen bekannten Fall.
Flips-on: Eine Behörde verlangt Daten aus der App, oder eine Funktion wird gebaut, die Daten für
          Gefahrenabwehr oder Strafverfolgung bereitstellt.

### BDSG-024-02
Class:    conditional
Demands:  Nutzt der Verantwortliche Daten aus der App für zivilrechtliche Ansprüche (Haftung des Vereins,
          Unfall, Vertragsstreit mit einem Spieler, Freistellung nach `/consent` Abschnitt 5): Die
          Nutzung ist je Fall festgehalten (welche Daten, welcher Anspruch, Abwägung gegen die Interessen
          der Person), und sie geschieht über die vorhandenen Exporte, nicht über einen Zugang außerhalb
          der Rollen.
Scope:    Die App hat keinen Weg für diesen Zweck; ein solcher Fall wäre eine Handlung des Vereins mit
          einem Export (PDF, CSV). Für Gesundheitsdaten gilt zusätzlich BDSG-024-03.
Flips-on: Ein Rechtsstreit oder Anspruch, für den Daten aus der App genutzt werden sollen.

### BDSG-024-03
Class:    conditional
Demands:  Werden Gesundheitsdaten für einen der Zwecke aus BDSG-024-01 oder -024-02 weiterverarbeitet:
          Zusätzlich zur Voraussetzung dort ist eine Ausnahme nach Art. 9 Abs. 2 DSGVO oder § 22 benannt
          (für Rechtsansprüche Art. 9 Abs. 2 lit. f, DSGVO-A09-07), und das ist im Handablauf
          festgehalten.
Scope:    Die bekannten Zweckwechsel der App (VBG, Berichte, Statistik, Freunde; DSGVO-A05-02) fallen
          nicht unter § 24, sondern stehen auf Einwilligung oder sind offen (Fragen 15, 17).
Flips-on: Wie BDSG-024-01 und -024-02, für Gesundheitsdaten (Akte, Befinden, HRV, Zyklus).

### BDSG-026-01
Class:    undetermined
Demands:  Sind Athleten oder Betreuer Beschäftigte (§ 26 Abs. 8: Arbeitnehmer, arbeitnehmerähnliche
          Personen, Auszubildende, auch ehemalige): Ihre Daten werden für das Beschäftigungsverhältnis nur
          verarbeitet, soweit erforderlich, und die App trennt Beschäftigte von anderen dort, wo die
          Grundlage verschieden ist (heute kennt `profiles` keinen solchen Status). Betrifft auch die
          Protokolle mit Daten über Betreuer: `akte_access_log.actor_id` hält fest, wer eine Akte auf
          einem protokollierten Weg geöffnet oder geändert hat; `cycle_access_log.staff_id` ist der
          Betreuer, dem eine Athletin Zyklusdaten freigegeben oder entzogen hat (geschrieben von der
          Athletin oder vom Trigger aus 0133), nicht der, der etwas getan hat. Ein Protokoll, das
          festhält, welcher Betreuer Zyklusdaten gelesen hat, gibt es nicht; das ist eine Lücke. Ist
          der Betreuer Beschäftigter, ist der Zweck dieser Protokolle (Datenschutzkontrolle, nicht
          Leistungskontrolle) benannt.
Scope:    Vertragsspieler sind nach dem VBG-Prüfbericht (Befund A1) Arbeitnehmer des Vereins; ob es sie
          in den Vereinen der App gibt, ist der Tatsachenteil von Frage 03. Ob Trainer,
          Athletiktrainer, Physios und Admins Beschäftigte sind oder ehrenamtlich bzw. selbstständig
          arbeiten, ist Frage 18.
Flips-on: n/a
Settled-by: Fragen 03 und 18 (ledger.md)

### BDSG-026-02
Class:    conditional
Demands:  Werden Daten eines Beschäftigten zur Aufdeckung einer Straftat verarbeitet (etwa
          `akte_access_log` ausgewertet, um einem Betreuer unbefugtes Öffnen einer Akte nachzuweisen,
          vgl. BDSG-042-02): Die tatsächlichen Anhaltspunkte des Verdachts sind vorher dokumentiert, und
          die Auswertung bleibt auf den Anlass begrenzt. Lesen kann `akte_access_log` heute nur
          `is_strict_admin()` (0077); diese Grenze bleibt. `cycle_access_log` taugt für einen solchen
          Nachweis nicht: Es hält nur Freigaben und Entzüge der Athletin fest. Lesezugriffe auf
          Zyklusdaten protokolliert keine Tabelle; ein Verdacht auf unbefugtes Lesen von Zyklusdaten
          ließe sich aus der App heute nicht belegen, und das ist eine Lücke.
Scope:    Setzt voraus, dass der Betreuer Beschäftigter ist (Frage 18) und ein Verdacht besteht.
Flips-on: Ein Verdacht gegen einen beschäftigten Betreuer oder Spieler, für dessen Aufklärung Daten aus
          der App ausgewertet werden sollen.

### BDSG-026-03
Class:    undetermined
Demands:  Stützt sich die Verarbeitung von Daten angestellter Spieler auf Einwilligung (VBG-Weitergabe,
          `vbg_consents`; Statistik aus `/consent` §4): Je Verein ist schriftlich festgehalten, warum die
          Einwilligung trotz Abhängigkeit freiwillig ist, und die App sperrt bei einem Nein oder
          Widerruf keine Funktion ohne Bezug zum Zweck. Prüfbar: Hängt an `vbg_consents.status` oder
          `profiles.consent_accepted_at` irgendeine Funktion des Trainings, der Aufstellung oder des
          Kaders? Der VBG-Text (`lib/vbg/consentText.ts`) sagt, ein Nachteil entstehe „nicht".
Scope:    Betrifft Vertrags- und Profispieler. `/consent` ist heute Bedingung für jede Nutzung der App
          (`consent_accepted_at`); ob das für Beschäftigte eine freiwillige Einwilligung sein kann, ist
          Teil derselben Frage. Verwandt mit DSGVO-A07-06 (keine Funktion an eine Einwilligung
          geknüpft, die sie nicht braucht).
Flips-on: Antwort auf Frage 02, dass für Vertragsspieler nicht Einwilligung, sondern Art. 9 Abs. 2 lit. b
          mit § 26 Abs. 3 die Grundlage ist (dann entfällt diese Zeile für sie).
Settled-by: Frage 03 (ledger.md)

### BDSG-026-04
Class:    undetermined
Demands:  Willigen Beschäftigte ein: Die Einwilligung liegt schriftlich oder elektronisch vor, mit
          Fassung und Zeitpunkt je Person. VBG: `vbg_consents` mit Fassung aus `vbg_consent_texts`.
          `/consent`: nur `profiles.consent_accepted_at`, ohne Fassung (anders als `/consent/physio`
          mit `consent_records`). Prüfbar: Lässt sich je beschäftigtem Spieler sagen, welcher Fassung von
          `/consent` er wann zugestimmt hat?
Scope:    Betrifft Beschäftigte, die einwilligen; ob es sie gibt, ist Frage 03.
Flips-on: n/a
Settled-by: Frage 03 (ledger.md)

### BDSG-026-05
Class:    undetermined
Demands:  Willigen Beschäftigte ein: Der Arbeitgeber klärt sie in Textform über Zweck und Widerrufsrecht
          auf. VBG: der Word-Beleg (`/einwilligung/[token]/beleg`, `lib/vbg/docx`) mit Wortlaut und
          Widerrufslink. `/consent`: Die Bestätigung bleibt nur als Zeitstempel; ein Text, den die Person
          behält, und ein Hinweis auf den Widerruf fehlen (Abschnitt 4 nennt nur, dass eine Rücknahme für
          schon anonymisierte Daten „technisch ausgeschlossen" sei). Prüfbar: Erhält ein beschäftigter
          Spieler für jede Einwilligung einen Text mit Zweck und Widerrufsrecht, den er behalten kann?
Scope:    Pflicht des Arbeitgebers, also des Vereins; die App liefert den Text. Ob es Beschäftigte gibt,
          ist Frage 03.
Flips-on: n/a
Settled-by: Frage 03 (ledger.md)

### BDSG-026-06
Class:    undetermined
Demands:  Stützt sich die Verarbeitung von Gesundheitsdaten angestellter Spieler auf Arbeits- oder
          Sozialrecht (Befund A1: Art. 9 Abs. 2 lit. b mit § 26 Abs. 3): Die Vorschrift ist je Datenart
          benannt (etwa Unfallmeldung, Arbeitsfähigkeit), die App unterscheidet angestellte Spieler, und
          nur die Daten, die die Vorschrift verlangt, laufen über diese Grundlage; die Abwägung
          (kein überwiegendes schutzwürdiges Interesse) ist festgehalten.
Scope:    Gleiche Frage wie DSGVO-A09-03. Ob Spieler Beschäftigte sind, ist Frage 03; ob Arbeits- oder
          Sozialrecht die Verarbeitung verlangt, Frage 02.
Flips-on: n/a
Settled-by: Fragen 02 und 03 (ledger.md)

### BDSG-026-07
Class:    undetermined
Demands:  Willigen Beschäftigte in die Verarbeitung von Gesundheitsdaten ein: Die Einwilligung nennt diese
          Daten ausdrücklich und liegt schriftlich oder elektronisch vor. VBG: Der Text
          (`lib/vbg/consentText.ts`) nennt Verletzungsdaten und sagt „Ein Teil davon sind
          Gesundheitsdaten". `/consent` §4 nennt „Stamm-, Trainings-, Leistungs- und Diagnostikdaten",
          aber keine Gesundheitsdaten (Befinden, HRV, Zyklus, Akte). Prüfbar: Nennt jeder
          Einwilligungstext, auf den sich eine Verarbeitung von Gesundheitsdaten Beschäftigter stützt,
          diese Daten ausdrücklich?
Scope:    Betrifft Vertrags- und Profispieler (Frage 03).
Flips-on: n/a
Settled-by: Frage 03 (ledger.md)

### BDSG-026-08
Class:    undetermined
Demands:  Gilt § 26 Abs. 3 für Gesundheitsdaten angestellter Spieler: Die Maßnahmen nach § 22 Abs. 2 sind
          benannt wie in BDSG-022-05 bis -15, und das Dokument nennt diesen Fall.
Scope:    Hängt an BDSG-026-06 (Fragen 02 und 03) und -026-07 (Frage 03).
Flips-on: n/a
Settled-by: Fragen 02 und 03 (ledger.md)

### BDSG-026-09
Class:    undetermined
Demands:  Regelt eine Kollektivvereinbarung (Tarifvertrag, Betriebs- oder Dienstvereinbarung) die
          Verarbeitung von Spieler- oder Betreuerdaten in der App: Sie ist dem Verantwortlichen bekannt,
          im Verzeichnis (DSGVO-A30-01) als Grundlage genannt, und die App verarbeitet nicht mehr, als sie
          erlaubt.
Scope:    Im Code und in den Texten der App ist keine solche Vereinbarung genannt. Ob es sie in einem
          Verein gibt, für Betreuer oder für angestellte Spieler, ist eine Tatsache des Vereins: der
          Tatsachenteil von Frage 18, der seit Durchgang 3 beide nennt; die Antwort darauf klärt die
          Zeile (gibt es keine Vereinbarung, entfällt sie). Art. 88 Abs. 2 bindet die
          Verhandlungspartner, nicht die App.
Flips-on: n/a
Settled-by: Frage 18 (ledger.md)

### BDSG-026-10
Class:    undetermined
Demands:  Verarbeitet die App Daten von Beschäftigten: Die Grundsätze aus Art. 5 sind für sie umgesetzt
          wie in DSGVO-A05-01 bis -07, ausdrücklich auch für die Protokolle mit Daten über Betreuer:
          `akte_access_log.actor_id` (wer eine Akte auf einem protokollierten Weg geöffnet oder geändert
          hat), `vbg_export_log.actor_id` (wer exportiert hat), `cycle_access_log.staff_id` (wem eine
          Athletin Zyklusdaten freigegeben oder entzogen hat; kein Protokoll dessen, was der Betreuer
          gelesen hat, ein solches gibt es nicht, und das ist eine Lücke). Je Protokoll: Zweck benannt,
          Speicherfrist benannt (heute keine), Leser begrenzt (`akte_access_log` und `vbg_export_log`
          nur `is_strict_admin()`; `cycle_access_log` über `cycle_access_log_player` `for all` für die
          Athletin auf eigenen Zeilen, 0086). Prüfbar: Haben diese Protokolle eine Frist und eine
          Leseregel, die ihrem Zweck entspricht?
Scope:    Hängt daran, ob Spieler (Frage 03) oder Betreuer (Frage 18) Beschäftigte sind.
Flips-on: n/a
Settled-by: Fragen 03 und 18 (ledger.md)

### BDSG-027-01
Class:    undetermined
Demands:  Werden Gesundheitsdaten aus der App für Forschung oder Statistik verarbeitet, ohne Einwilligung:
          Erforderlichkeit und die Abwägung (Interessen des Verantwortlichen überwiegen „erheblich")
          sind je Vorhaben festgehalten. Mit Einwilligung (`/consent` §4) gilt stattdessen DSGVO-A09-02.
Scope:    `/consent` §4 kündigt die Nutzung anonymisierter Daten zu „statistischen, wissenschaftlichen,
          produktverbessernden" Zwecken an, auch „Vergleichs-, Benchmark- und Normwerte"; im Code gibt es
          keine vereinsübergreifende Auswertung (gesucht: keine). Die Anonymisierung selbst ist
          Verarbeitung personenbezogener Daten. Ob das stattfindet, ist Frage 17.
Flips-on: n/a
Settled-by: Frage 17 (ledger.md)

### BDSG-027-02
Class:    undetermined
Demands:  Gilt § 27 Abs. 1: Die Maßnahmen nach § 22 Abs. 2 Satz 2 sind für das Vorhaben benannt (wie
          BDSG-022-05), mindestens Pseudonymisierung vor der Auswertung und eine Zugangsgrenze für die,
          die auswerten.
Scope:    Hängt an BDSG-027-01.
Flips-on: n/a
Settled-by: Frage 17 (ledger.md)

### BDSG-027-03
Class:    undetermined
Demands:  Beruft sich der Verantwortliche bei Forschung oder Statistik auf die Beschränkung der Rechte aus
          Art. 15, 16, 18, 21: Je Recht ist festgehalten, warum es den Zweck unmöglich machen oder
          ernsthaft beeinträchtigen würde. Die Rechte an den Daten in der App selbst (DSGVO-A15-*,
          -A16-*, -A18-*) bleiben davon unberührt.
Scope:    Hängt an BDSG-027-01.
Flips-on: n/a
Settled-by: Frage 17 (ledger.md)

### BDSG-027-04
Class:    undetermined
Demands:  Wird Auskunft für Forschungsdaten wegen unverhältnismäßigen Aufwands verweigert: Das betrifft nur
          die Kopie für die Forschung, nie die Zeilen in der App, und der Aufwand ist begründet.
Scope:    Hängt an BDSG-027-01; nur für wissenschaftliche Forschung, nicht für Statistik oder
          Produktverbesserung.
Flips-on: n/a
Settled-by: Frage 17 (ledger.md)

### BDSG-027-05
Class:    undetermined
Demands:  Gilt § 27 für Gesundheitsdaten: Sie werden anonymisiert, sobald der Zweck es erlaubt; bis dahin
          liegen die Merkmale, die eine Zeile einer Person zuordnen (`profiles.id`, Name,
          `profiles.vbg_code`), getrennt von den Einzelangaben, und die Zusammenführung ist auf den
          Zweck begrenzt. Prüfbar: Enthält ein Datensatz für Statistik oder Forschung eine Spalte, die eine
          Person zuordnet?
Scope:    Hängt an BDSG-027-01. Was „anonymisiert" heißt, wenn Normwerte aus kleinen Kadern entstehen,
          gehört zu Frage 17.
Flips-on: n/a
Settled-by: Frage 17 (ledger.md)

### BDSG-027-06
Class:    undetermined
Demands:  Werden Ergebnisse aus Forschung oder Statistik veröffentlicht (Benchmark- und Normwerte nach
          `/consent` §4): Sie enthalten keine personenbezogenen Daten, oder die Personen haben in die
          Veröffentlichung eingewilligt.
Scope:    Hängt an BDSG-027-01; die Ausnahme für Zeitgeschichte trifft Trainingsdaten nicht.
Flips-on: n/a
Settled-by: Frage 17 (ledger.md)

### BDSG-029-01
Class:    conditional
Demands:  Hält der Verantwortliche eine Information nach Art. 14 (DSGVO-A14-*) über Daten, die nicht von
          der Person stammen (Betreuer-Einträge in `injuries`, `injury_notes`, `hub_notes`,
          `training_notes`; Importe in `load_entries`, `tracker_uploads`, `diagnostics`), zurück, weil
          sie geheim zu haltende Angaben offenbaren würde: Es entfällt nur der geheime Teil („soweit"),
          nicht die ganze Information, und der Grund ist je Fall festgehalten.
Scope:    Schränkt DSGVO-A14-* ein, hebt sie nicht auf. Ein typischer Fall wäre eine Betreuer-Notiz mit
          Angaben eines Dritten (Mitspieler, Eltern). Heute beruft sich niemand darauf.
Flips-on: Der Verantwortliche lässt eine Information nach Art. 14 unter Berufung auf Geheimhaltung ganz
          oder teilweise weg.

### BDSG-029-02
Class:    conditional
Demands:  Werden in einer Auskunft (Kopie nach DSGVO-A15-11) Betreuer-Freitexte (`injury_notes.text`,
          `hub_notes`, `training_notes`) oder Angaben Dritter weggelassen, dann nur, soweit genau dieser
          Inhalt nach einer Rechtsvorschrift oder seinem Wesen nach geheim zu halten ist; der Grund steht
          je Text fest (BDSG-034-04). Alles andere gehört in die Kopie. Prüfbar: Nennt die Kopie diese
          Tabellen, oder nennt sie je ausgelassener Zeile den Grund?
Scope:    Athleten sehen diese Texte heute in der App nicht (DSGVO-A15-01). Das allein ist kein Grund
          nach § 29; Geheimhaltung gegenüber der Person selbst braucht einen Grund im Inhalt.
Flips-on: Eine Auskunft lässt Inhalte unter Berufung auf Geheimhaltung weg.

### BDSG-029-03
Class:    conditional
Demands:  Bei einer Datenpanne mit hohem Risiko (DSGVO-A34-01) unterbleibt die Benachrichtigung wegen
          Geheimhaltung nur, soweit die Benachrichtigung geheim zu haltende Angaben offenbaren würde; der
          Ablauf für Datenpannen (DSGVO-A33-01) nennt diese Ausnahme und verlangt die Entscheidung mit
          Grund schriftlich.
Scope:    Ergänzt die Ausnahme in Art. 34 Abs. 3. Wie Pannen gemeldet werden, ist Frage 14; die Zeile
          greift erst bei einer Panne.
Flips-on: Eine Datenpanne mit hohem Risiko, bei der die Benachrichtigung Angaben offenbaren würde, die
          geheim zu halten sind.

### BDSG-029-04
Class:    conditional
Demands:  Liegt der Fall aus BDSG-029-03 vor, wird trotzdem benachrichtigt, wenn die Interessen der
          Person, besonders drohende Schäden, überwiegen; die Abwägung ist festgehalten. Für
          Minderjährige werden auch die Sorgeberechtigten erreicht (wie DSGVO-A34-01).
Scope:    Gegenausnahme zu BDSG-029-03.
Flips-on: Wie BDSG-029-03.

### BDSG-029-05
Class:    conditional
Demands:  Übermittelt der Verantwortliche Daten Dritter im Zuge der Aufnahme oder eines Mandats an einen
          Berufsgeheimnisträger (etwa Daten von Mitspielern an einen Anwalt oder Arzt) und unterlässt
          er deshalb die Information nach Art. 13 Abs. 3: Die Abwägung, dass das Interesse der Person an
          der Information nicht überwiegt, ist festgehalten. Die App selbst hat dafür keinen
          Übermittlungsweg.
Scope:    Betrifft Handlungen des Vereins außerhalb der App mit Exporten aus ihr. Ob Physios in der App
          Berufsgeheimnisträger sind, ist Frage 07; Daten, die sie als Nutzer in der App lesen, werden
          ihnen nicht im Sinne dieser Vorschrift übermittelt.
Flips-on: Der Verantwortliche übermittelt Daten Dritter an einen Berufsgeheimnisträger und will auf die
          Information nach Art. 13 Abs. 3 verzichten.

### BDSG-032-01
Class:    excluded
Demands:  Die App verarbeitet keine analog gespeicherten Daten und kommuniziert mit Athleten digital; die
          Ausnahme von Art. 13 Abs. 3 für Nr. 1 steht athlenergy nicht offen. Prüfbar: Kein Ablauf, der
          Papierakten (etwa ausgedruckte PDF-Berichte) weiterverarbeitet und die Person nur auf Papier
          anspricht.
Scope:    Nr. 1 verlangt analoge Speicherung und nicht digitale Kommunikation zugleich; die App ist
          beides nicht.
Flips-on: Der Verein verarbeitet ausgedruckte Daten aus der App weiter und schreibt der Person nur auf
          Papier.

### BDSG-032-02
Class:    excluded
Demands:  Keine Information über eine Weiterverarbeitung wird mit Gefahr für die öffentliche Sicherheit
          oder Ordnung oder für das Wohl des Bundes oder eines Landes begründet. Prüfbar: Kein
          Verarbeitungszweck der App (Verzeichnis, DSGVO-A30-01) berührt öffentliche Sicherheit.
Scope:    Trainingssteuerung, Akte und VBG-Weitergabe haben keinen Bezug zur öffentlichen Sicherheit.
Flips-on: Eine Weiterverarbeitung für Gefahrenabwehr oder Strafverfolgung (BDSG-024-01).

### BDSG-032-03
Class:    conditional
Demands:  Unterlässt der Verantwortliche die Information über eine Weiterverarbeitung, weil sie die
          Geltendmachung oder Abwehr rechtlicher Ansprüche beeinträchtigen würde: Die Abwägung ist je
          Fall festgehalten. Nach § 32 Abs. 2 Satz 3 entfallen in diesem Fall die Ersatzmaßnahmen aus
          Abs. 2 Satz 1 und 2 (BDSG-032-05, -032-06); die Nachholpflicht aus Abs. 3 (BDSG-032-07) bleibt.
Scope:    Setzt eine Weiterverarbeitung für Rechtsansprüche voraus (BDSG-024-02).
Flips-on: Wie BDSG-024-02, und der Verantwortliche will die Person darüber nicht informieren.

### BDSG-032-04
Class:    excluded
Demands:  Keine Information wird zurückgehalten, um eine vertrauliche Übermittlung an eine öffentliche
          Stelle zu schützen. Die einzige Übermittlung an eine öffentliche Stelle, die an die VBG, ist der
          Person angekündigt (`lib/vbg/consentText.ts`, `vbg_consents`) und nicht vertraulich.
Scope:    Die VBG ist eine öffentliche Stelle; ihre Übermittlung steht auf Einwilligung und wird
          angekündigt.
Flips-on: Eine Übermittlung an eine öffentliche Stelle, über die die Person nicht informiert werden soll.

### BDSG-032-05
Class:    excluded
Demands:  Keine Ersatzinformation für die Öffentlichkeit nach § 32 Abs. 2 Satz 1 nötig: Nach Abs. 2
          Satz 3 gilt sie nicht in den Fällen der Nr. 4 und 5, und Nr. 1 bis 3 erreichen athlenergy nicht
          (BDSG-032-01, -032-02; Nr. 2 betrifft nur öffentliche Stellen).
Scope:    Aus dem Wortlaut von § 32 Abs. 2 Satz 3.
Flips-on: Wie BDSG-032-01 oder -032-02.

### BDSG-032-06
Class:    excluded
Demands:  Keine Niederschrift nach § 32 Abs. 2 Satz 2 nötig, aus demselben Grund wie BDSG-032-05.
Scope:    Aus dem Wortlaut von § 32 Abs. 2 Satz 3.
Flips-on: Wie BDSG-032-01 oder -032-02.

### BDSG-032-07
Class:    conditional
Demands:  Unterbleibt eine Information nach § 32 Abs. 1 nur vorübergehend (etwa bis ein Rechtsstreit
          entschieden ist), wird sie nach Wegfall des Hindernisses nachgeholt, spätestens nach zwei
          Wochen; das Datum des Wegfalls und der Nachholung ist festgehalten.
Scope:    Setzt BDSG-032-03 voraus.
Flips-on: Wie BDSG-032-03.

### BDSG-033-01
Class:    conditional
Demands:  Unterlässt der Verantwortliche die Information nach Art. 14 über Daten, die nicht von der
          Person stammen (Betreuer-Einträge, Importe; DSGVO-A14-*), weil sie zivilrechtliche Ansprüche
          beeinträchtigen würde: Die Abwägung (das Interesse der Person überwiegt nicht) ist je Fall
          festgehalten, und es gelten BDSG-033-03 und -033-04.
Scope:    Die App hat keinen solchen Ablauf; denkbar ist ein Haftungsfall nach einer Verletzung.
Flips-on: Der Verantwortliche will eine Information nach Art. 14 wegen zivilrechtlicher Ansprüche
          zurückhalten.

### BDSG-033-02
Class:    excluded
Demands:  Keine zuständige öffentliche Stelle hat gegenüber dem Verantwortlichen eine Gefahr für die
          öffentliche Sicherheit festgestellt, und keine Daten der App werden für Strafverfolgung
          verarbeitet. Prüfbar wie BDSG-024-01.
Scope:    Trainings- und Gesundheitsdaten im Vereinssport haben keinen solchen Bezug.
Flips-on: Eine öffentliche Stelle trifft eine solche Feststellung, oder Daten der App werden für
          Strafverfolgung verarbeitet.

### BDSG-033-03
Class:    conditional
Demands:  Unterbleibt eine Information nach § 33 Abs. 1: Die Angaben nach Art. 14 Abs. 1 und 2 sind für
          die Öffentlichkeit klar und leicht zugänglich bereitgestellt (etwa eine Datenschutzerklärung
          der App ohne Anmeldung, die alle Verarbeitungen nennt). Anders als § 32 kennt § 33 keine
          Ausnahme davon.
Scope:    Setzt BDSG-033-01 voraus.
Flips-on: Wie BDSG-033-01.

### BDSG-033-04
Class:    conditional
Demands:  Unterbleibt eine Information nach § 33 Abs. 1: Der Grund ist schriftlich festgehalten, je Fall,
          beim Verantwortlichen abrufbar.
Scope:    Setzt BDSG-033-01 voraus.
Flips-on: Wie BDSG-033-01.

### BDSG-034-01
Class:    excluded
Demands:  Keine Auskunft wird mit § 34 Abs. 1 Nr. 1 verweigert: Die Fälle, auf die er verweist (§ 33
          Abs. 1 Nr. 1 und Abs. 3 für öffentliche Stellen, Nr. 2 Buchst. b, BDSG-033-02), erreichen
          athlenergy nicht.
Scope:    Aus dem Wortlaut und BDSG-033-02.
Flips-on: Wie BDSG-033-02.

### BDSG-034-02
Class:    conditional
Demands:  Wird Auskunft über Daten verweigert, die nur noch wegen einer gesetzlichen oder satzungsmäßigen
          Aufbewahrungspflicht gespeichert sind: Diese Zeilen sind technisch von jeder anderen Nutzung
          ausgeschlossen (Zustand wie DSGVO-A18-01, von allen Auswertungen und Exporten beachtet,
          DSGVO-A18-05), der Aufwand einer Auskunft ist begründet, und die Verweigerung ist
          dokumentiert (BDSG-034-04). Heute gibt es keinen solchen Zustand; ohne ihn steht die Ausnahme
          nicht offen.
Scope:    Ob es Aufbewahrungspflichten gibt, ist Frage 13.
Flips-on: Daten einer Person werden nur noch wegen einer Aufbewahrungspflicht gehalten, und der
          Verantwortliche will über sie keine Auskunft geben.

### BDSG-034-03
Class:    binding
Demands:  Für jede Protokoll- und Sicherungsablage ist festgelegt, ob sie ausschließlich der
          Datensicherung oder Datenschutzkontrolle dient, denn davon hängt ab, ob sie in die Kopie nach
          DSGVO-A15-11 gehört: `akte_access_log` und `vbg_export_log` (Lesen nur
          `is_strict_admin()`, kein Leser im App-Code, nur Einfügungen), `cycle_access_log` (Freigaben
          und Entzüge, kein Leseprotokoll; kein Leser im App-Code, die Policy `cycle_access_log_player`
          ist `for all` für die Athletin auf eigenen Zeilen), die Backups der echten Datenbank. Nur für eine Ablage, die ausschließlich diesem Zweck dient, deren andere Nutzung
          technisch ausgeschlossen ist und deren Auskunft unverhältnismäßig wäre, darf die Auskunft
          unterbleiben. Prüfbar: Liest irgendein Code-Pfad, eine Policy oder eine Funktion eines dieser
          Protokolle für einen anderen Zweck (Briefing, Leistungskontrolle, Anzeige an Betreuer)?
Scope:    Die Protokolle existieren heute; ob sie in die Auskunft gehören, ist eine Frage an den Code,
          nicht an die Zukunft.
Flips-on: Ein Protokoll wird für einen anderen Zweck gelesen: dann fällt es aus der Ausnahme und gehört
          in jede Auskunft.

### BDSG-034-04
Class:    conditional
Demands:  Wird eine Auskunft ganz oder teilweise verweigert (nach BDSG-027-04, -029-02, -034-02 oder
          -034-03), sind die Gründe dokumentiert, je Anfrage, beim Verantwortlichen abrufbar.
Scope:    Gilt für jede Verweigerung.
Flips-on: Eine Auskunft wird ganz oder teilweise verweigert.

### BDSG-034-05
Class:    conditional
Demands:  Wird eine Auskunft verweigert, erhält die Person eine Begründung mit den tatsächlichen und
          rechtlichen Gründen, außer die Begründung würde den Zweck der Verweigerung gefährden; dann ist
          auch das festgehalten. Bei Minderjährigen geht die Begründung auch an die Sorgeberechtigten,
          wenn sie die Auskunft verlangt haben.
Scope:    Wie BDSG-034-04.
Flips-on: Wie BDSG-034-04.

### BDSG-034-06
Class:    binding
Demands:  Daten, die für eine Auskunft gesammelt werden (die Kopie nach DSGVO-A15-11, die Anfrage
          selbst), werden nur dafür und für Datenschutzkontrolle verarbeitet: Die Kopie liegt nicht in
          einer Tabelle, die andere Funktionen lesen (nicht in `report_snapshots`, nicht in einem Bucket
          der App), sie hat ein Löschdatum, und Anfragen werden nicht für andere Zwecke ausgewertet.
          Prüfbar, sobald es den Weg aus DSGVO-A15-11 gibt: Wo landet die Kopie, und wer kann sie danach
          lesen?
Scope:    Das Auskunftsrecht bindet heute (DSGVO-A15-01); jede Auskunft, auch eine von Hand
          zusammengestellte, erzeugt solche Daten.
Flips-on: n/a

### BDSG-035-01
Class:    excluded
Demands:  Die App verarbeitet automatisiert; die Ausnahme von der Löschpflicht für nicht automatisierte
          Verarbeitung greift für ihre Daten nicht. Gelöscht wird nach DSGVO-A17-01.
Scope:    Ausdrucke und heruntergeladene Dateien liegen beim Verein außerhalb der App.
Flips-on: Der Verein hält Daten aus der App nicht automatisiert (ausgedruckte Berichte in Papierakten) und
          will eine Löschung wegen der Art der Speicherung verweigern.

### BDSG-035-02
Class:    excluded
Demands:  Kein Ersatz der Löschung durch Einschränkung nach § 35 Abs. 1 Satz 2, weil Satz 1 nicht greift
          (BDSG-035-01).
Scope:    Folgt aus BDSG-035-01.
Flips-on: Wie BDSG-035-01.

### BDSG-035-03
Class:    undetermined
Demands:  Gilt § 35 Abs. 2 für die App: Bevor Daten einer Person wegen Zweckwegfalls oder
          Unrechtmäßigkeit gelöscht werden (`deleteAccount` über `lib/staff/loeschen.kontoLoeschen`, eine
          künftige Fristlöschung nach DSGVO-A05-05), prüft der Ablauf, ob Grund zur Annahme besteht, dass
          die Löschung schutzwürdige Interessen der Person beeinträchtigt (etwa eine Verletzung in
          `injuries` mit offenem Unfall- oder Versicherungsfall), und schränkt dann ein statt zu löschen
          (Zustand wie DSGVO-A18-01). Prüfbar: Kennt der Löschweg diesen Schritt?
Scope:    Ob Abs. 2 mit seinem Verweis auf Abs. 1 („entsprechend") auch für automatisierte Verarbeitung
          gilt, beantwortet der Wortlaut nicht eindeutig; das ist eine Rechtsfrage, die zu den
          Löschfristen gehört (Frage 13). Den Zustand der Einschränkung gibt es heute nicht.
Flips-on: n/a
Settled-by: Frage 13 (ledger.md)

### BDSG-035-04
Class:    undetermined
Demands:  Gilt BDSG-035-03 und wird eingeschränkt statt gelöscht: Die Person (bei Minderjährigen auch die
          Sorgeberechtigten) wird darüber unterrichtet, und das Datum ist festgehalten.
Scope:    Hängt an BDSG-035-03.
Flips-on: n/a
Settled-by: Frage 13 (ledger.md)

### BDSG-035-05
Class:    undetermined
Demands:  Stehen einer Löschung satzungsgemäße oder vertragliche Aufbewahrungsfristen entgegen (Satzung
          des Vereins, Spielervertrag): Sie sind je Datenart benannt, die betroffenen Zeilen werden
          eingeschränkt statt gelöscht (Zustand wie DSGVO-A18-01), und nach Ablauf der Frist gelöscht.
Scope:    Ob es solche Fristen gibt, ist eine Tatsache des Vereins, und ob Abs. 3 für automatisierte
          Verarbeitung gilt, eine Rechtsfrage; beides gehört zu Frage 13.
Flips-on: n/a
Settled-by: Frage 13 (ledger.md)

### BDSG-036-01
Class:    excluded
Demands:  Kein Verantwortlicher der App ist eine öffentliche Stelle; die Einschränkung des
          Widerspruchsrechts gegenüber öffentlichen Stellen steht nicht offen. Widersprüche werden nach
          DSGVO-A21-01 behandelt.
Scope:    Bei jeder Antwort auf Frage 01 ist der Verantwortliche privat (wie DSGVO-A06-05).
Flips-on: Eine öffentliche Stelle wird Verantwortlicher oder gemeinsam Verantwortlicher.

### BDSG-037-01
Class:    excluded
Demands:  Die App trifft keine automatisierte Entscheidung im Rahmen eines Versicherungsvertrags; die
          zusätzliche Ausnahme von Art. 22 Abs. 1 ist nicht nötig. Prüfbar wie DSGVO-A22-01.
Scope:    Kein Verantwortlicher der App ist Versicherer; die VBG entscheidet über ihre Leistungen
          außerhalb der App.
Flips-on: Die App trifft oder bereitet automatisierte Entscheidungen über Leistungen aus einem
          Versicherungsvertrag vor (etwa für die VBG oder eine Sportversicherung).

### BDSG-037-02
Class:    excluded
Demands:  Keine Entscheidung der App beruht auf Entgeltregelungen für Heilbehandlungen. Prüfbar: Kein
          Code-Pfad rechnet Behandlungen ab.
Scope:    Physio-Sitzungen (`physio_sessions`) werden dokumentiert, nicht abgerechnet.
Flips-on: Wie BDSG-037-01, oder die App rechnet Heilbehandlungen ab.

### BDSG-037-03
Class:    excluded
Demands:  Keine Entscheidung nach § 37 Abs. 1 stützt sich auf Gesundheitsdaten aus der App, weil es keine
          solche Entscheidung gibt (BDSG-037-01).
Scope:    Folgt aus BDSG-037-01.
Flips-on: Wie BDSG-037-01.

### BDSG-038-01
Class:    undetermined
Demands:  Beschäftigt der Verantwortliche oder Auftragsverarbeiter in der Regel mindestens 20 Personen
          ständig mit der automatisierten Verarbeitung: Eine Beauftragte ist benannt, ihr Kontakt steht in
          `vbg_controller_settings.dpo_contact` und in der Information nach Art. 13. Die Zahl ist je
          Verantwortlichem festgestellt (beim Verein: Betreuer und Admins, die regelmäßig in der App
          arbeiten, als Zählung durch HG ohne Personendaten; bei athlenergy: wer betreibt und
          entwickelt).
Scope:    Eine Tatsache des Vereins und von athlenergy; wer zählt, hängt an Frage 01. Ergänzt
          DSGVO-A37-04.
Flips-on: n/a
Settled-by: Fragen 01 und 11 (ledger.md)

### BDSG-038-02
Class:    undetermined
Demands:  Unterliegt eine Verarbeitung der App einer Folgenabschätzung (DSGVO-A35-01), oder werden Daten
          geschäftsmäßig zur Übermittlung oder anonymisierten Übermittlung verarbeitet: Eine Beauftragte ist
          benannt, unabhängig von der Personenzahl, und ihr Kontakt steht wie in BDSG-038-01.
Scope:    Folgt aus DSGVO-A35-01 (Frage 10). Neu gegenüber dem Altbestand: `/consent` §4 kündigt an, dass
          anonymisierte Daten durch den Betreiber und Dritte „genutzt, ausgewertet und weitergegeben"
          werden; ob das eine geschäftsmäßige anonymisierte Übermittlung ist, hängt an Frage 17.
Flips-on: n/a
Settled-by: Fragen 10, 11 und 17 (ledger.md)

### BDSG-038-03
Class:    undetermined
Demands:  Ist eine Beauftragte benannt: Wer sie um Rat fragt, bleibt gegenüber dem Verein verborgen. Heute
          zeigt die App nur ihren Kontakt (`vbg_controller_settings.dpo_contact`); jede künftige
          Nachrichten- oder Anfragefunktion an sie speichert nichts, was Betreuer oder Admins lesen. Ist
          die Benennung Pflicht, gilt zusätzlich der Abberufungs- und Kündigungsschutz (§ 6 Abs. 4).
Scope:    Hängt an Frage 11; ein Verein kann schon eine Beauftragte haben.
Flips-on: n/a
Settled-by: Frage 11 (ledger.md)

### BDSG-040-01
Class:    binding
Demands:  Der Verantwortliche kann der Aufsichtsbehörde auf Verlangen Auskunft geben: Es ist benannt, wer
          Anfragen entgegennimmt, und die Belege sind lieferbar (Verzeichnis DSGVO-A30-01, Maßnahmen und
          Probeläufe DSGVO-A24-01, diese Anwendbarkeit und die Audits unter `hg/compliance/`).
Scope:    Jede nichtöffentliche Stelle unterliegt der Aufsicht des Landes (§ 40 Abs. 1). Deckt sich mit
          DSGVO-A31-01.
Flips-on: Antwort auf Frage 01 (athlenergy Auftragsverarbeiter): Der Verein antwortet der Behörde,
          athlenergy liefert ihm die Belege zu.

### BDSG-040-02
Class:    binding
Demands:  Der Verantwortliche kann Beauftragten der Aufsichtsbehörde Zugang zu allen Anlagen geben, auf
          denen Daten der App liegen: Diese Orte sind benannt (Supabase-Projekt, Vercel, das
          Records-Repo, die Ablage exportierter Dateien beim Verein), und der Verantwortliche selbst hat
          dort Zugang, ohne erst einen Anbieter fragen zu müssen. Prüfbar: Gibt es eine Liste dieser Orte
          mit dem, der dort Zugang gewähren kann?
Scope:    Die Duldungspflicht trifft die Stelle (§ 40 Abs. 5 Satz 2). Exporte auf privaten Geräten von
          Betreuern liegen außerhalb dessen, was der Verantwortliche öffnen kann.
Flips-on: Antwort auf Frage 01: Wessen Anlagen gemeint sind, hängt am Verantwortlichen.

### BDSG-042-01
Class:    binding
Demands:  Keine eigene Anforderung an die App über DSGVO-A32-* hinaus. § 42 Abs. 1 bedroht Personen mit
          Strafe, die Daten einer großen Zahl von Personen unbefugt übermitteln oder zugänglich machen
          und dabei gewerbsmäßig handeln; eine Pflicht des Verantwortlichen, Massenwege zu begrenzen oder
          zu protokollieren, enthält die Vorschrift nicht. Was das Projekt dafür tun muss, verlangen
          DSGVO-A32-03 (Vertraulichkeit je Rolle und Mannschaft), -A32-06 (Risiko „Offenlegung durch
          Exporte") und -A05-07 (Nachweis); das Audit wertet diese Zeile nicht eigens, sondern dort.
Scope:    Die Strafvorschrift gilt heute für jeden, der mit Daten der App arbeitet, daher `binding`; sie
          bindet Personen, nicht den Code. Durchgang 2 hatte aus ihr Pflichten zu Exportprotokollen
          abgeleitet, die das Zitat nicht trägt (critical Runde 1); die Tatsachen zu den Exporten stehen
          jetzt bei DSGVO-A32-06. Antragsberechtigt ist nach § 42 Abs. 3 auch der Verantwortliche; das
          ist ein Recht, keine Pflicht.
Flips-on: n/a

### BDSG-042-02
Class:    binding
Demands:  Keine eigene Anforderung an die App über DSGVO-A32-* hinaus. § 42 Abs. 2 bedroht Personen mit
          Strafe, die nicht allgemein zugängliche Daten unbefugt verarbeiten oder erschleichen und dabei
          gegen Entgelt oder mit Bereicherungs- oder Schädigungsabsicht handeln; eine Pflicht des
          Verantwortlichen, das technisch zu verhindern oder nachzuweisen, enthält die Vorschrift nicht.
          Was das Projekt dafür tun muss, verlangen DSGVO-A32-03 (Zugang endet mit der Zuordnung, per
          Probe), -A32-07 (Service-Role-Schlüssel nur nach Prüfung von Rolle und Mannschaft) und
          -A05-07 (Nachweis); das Audit wertet diese Zeile nicht eigens, sondern dort.
Scope:    Wie BDSG-042-01: Die Vorschrift bindet Personen. Durchgang 2 hatte hier Prüfungen verlangt,
          die zu DSGVO Art. 32 gehören; sie stehen jetzt bei DSGVO-A32-03 und -A32-07. `access_until`
          ist dabei weggefallen: Es befristet Konten von Athleten, Mannschaften und Vereinen
          (`lib/auth.ts` sperrt damit nur die Rolle `player`), nicht die Zuordnung eines Betreuers.
Flips-on: n/a
