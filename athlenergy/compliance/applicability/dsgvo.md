# Applicability — DSGVO (Regulation (EU) 2016/679)

Pack: compliance-eu-de 1.0.0-rc.1
Register: register/dsgvo.md
Register-SHA-256: `75aae62247ada16a387575b4553f4bb3ebc74a21a944b1bd06486ef383eac9dd`

## Hinweise

Bewertet am 2026-12-27 für athlenergy (ath-pz7.4, Durchgang 1), alle 229 Einträge des Registers.
Ausgangsmaterial war `altbestand/register/dsgvo.md` (32 Einträge); jede Übernahme ist am Zitat des
Packs und an den heutigen Tabellen, Policies und Routen geprüft, nicht übernommen. Am Code ist nur
geprüft, dass die in `Demands:` genannten Tabellen, Funktionen und Routen existieren, nicht, ob eine
Pflicht erfüllt ist. `Settled-by:` nennt die offenen Fragen in `ledger.md`. Wer der Verantwortliche
ist (Frage 01), ist offen; Pflichten „des Verantwortlichen" binden, wer immer es ist, und
`Flips-on:` nennt, was sich bei der Antwort ändert. Keine Zeile ist eine Rechtsberatung oder ein
Urteil darüber, ob athlenergy eine Pflicht erfüllt. Durchgang 3 (2026-12-27, nach critical Runde 1)
hat Wortlaut und `Settled-by:` berichtigt, keine Klasse: `cycle_access_log` hält nur Freigaben und
Entzüge fest, ein Leseprotokoll für Zyklusdaten gibt es nicht; `Settled-by:` nennt jede Frage, die
der `Scope:` braucht; die Einordnung von Leistungs- und Körperdaten ist Frage 19. Wo `Demands:` ein
Werkzeug, eine Funktion oder ein Protokoll als wirkend nennt, ist am Quelltext geprüft, dass es tut,
was dort steht (berichtigt: A05-03, A05-05, A05-07, A09-01, A25-01, A33-04, A33-08).

### DSGVO-A05-01
Class:    binding
Demands:  Jede Verarbeitung der App hat einen benannten Zweck und eine benannte Rechtsgrundlage, und die
          Person erfährt beides vorher (DSGVO-A13-03). Transparenz heißt hier konkret: Der Text auf
          `/consent` widerspricht der Verarbeitung nicht. Heute nennt er Zustimmung „für die Dauer der
          Nutzung" mit Haftungsausschluss und die Nutzung anonymisierter Daten „dauerhaft und zeitlich
          unbegrenzt" durch „von ihm beauftragte Dritte"; Befund E des VBG-Prüfberichts hält ihn für missverständlich.
          Prüfbar: Deckt sich jeder Satz über Daten auf `/consent` und in `vbg_consent_texts` mit dem,
          was Code und Datenbank tun (Empfänger, Dauer, Zwecke)?
Scope:    Rechtmäßigkeit selbst hängt an der Grundlage (Frage 02); dieser Eintrag verlangt, dass Text und
          Verarbeitung übereinstimmen, wie Befund B1 (Speicherdauer ausgeschiedener Spieler) es für den
          VBG-Text verlangte.
Flips-on: n/a

### DSGVO-A05-02
Class:    binding
Demands:  Daten, die für die Trainingssteuerung erhoben werden, werden nicht für einen unvereinbaren Zweck
          weiterverarbeitet. Die bekannten Zweckwechsel sind benannt und je begründet: die VBG-Weitergabe
          (Einwilligung, `vbg_consents`), die Berichte an Dritte (`report_snapshots`, PDF-Berichte), die
          anonymisierte Statistik aus `/consent` §4 und der Vergleich unter Freunden
          (`friendships`, `are_friends`). Prüfbar: Gibt es einen Lese- oder Exportweg, der Gesundheitsdaten
          an einen Empfänger oder Zweck gibt, der in dieser Liste fehlt?
Scope:    Ob die statistische Nutzung aus §4 überhaupt stattfindet und wer die „beauftragten Dritten" sind,
          ist Frage 17.
Flips-on: n/a

### DSGVO-A05-03
Class:    binding
Demands:  Jede Tabelle und jede Spalte mit Gesundheitsbezug steht mit ihrem Zweck in der Deklaration
          `docs/datenschutz/gesundheitsdaten.md` (App-Repo). `scripts/datenschutz/pruefe.mjs` (Q2)
          meldet gegen die laufende Datenbank nur Tabellen und Spalten außerhalb der Deklaration, deren
          Name ein Wort seiner Liste trägt (`WORT`: injur, wellness, cycle, weight …); eine
          Gesundheitsspalte mit anderem Namen findet es nicht, dort bleibt die Deklaration Handarbeit.
          Kopien zählen als eigener Zweck und müssen benannt sein: `report_snapshots.payload`
          (jsonb mit den Zahlen eines Berichts), die PDF-Exporte (`lib/analytics/reportPdf`,
          `components/progress/PdfExportButton`), der ACWR-CSV-Export (`AcwrExportButton`) und die
          VBG-Datei (`lib/vbg/xlsx`). Prüfbar: Gibt es eine Spalte mit Gesundheitsbezug ohne Zweck in der
          Deklaration, und enthält eine dieser Kopien eine Spalte, die ihr Zweck nicht braucht?
Scope:    Datensparsamkeit trifft athlenergy vor allem in den Kopien, die die App selbst erzeugt. Ob eine
          Spalte überhaupt erhoben werden soll, ist eine Produktentscheidung, die dieser Eintrag nicht
          trifft. Ob Leistungs- und Körperdaten (`diagnostics`, `profiles.weight_kg`) Gesundheitsdaten
          sind, ist Frage 19.
Flips-on: n/a

### DSGVO-A05-04
Class:    binding
Demands:  Unrichtige Daten lassen sich berichtigen: Athleten ändern eigene Einträge (Befinden, HRV, Zyklus,
          RPE, Körperwerte über `saveBodyMetrics`), Betreuer die von ihnen erfassten (Akte, Diagnostik,
          GPS-Importe). Importierte Werte (`tracker_uploads`, `load_entries`, Spieler-CSV unter
          `admin/players/import`, Diagnostik-Import) werden vor dem Speichern angezeigt und erst durch
          eine Handlung gespeichert. Prüfbar: Gibt es eine Tabelle mit Gesundheits- oder Leistungsdaten,
          deren Zeilen niemand berichtigen kann, oder einen Import, der ohne Bestätigung schreibt?
Scope:    Verlangt nicht, dass Daten wahr sind, sondern dass die App die zumutbaren Schritte erlaubt.
          `data_fixes` (0124) zeigt, dass Korrekturen per Migration vorkommen; auch sie müssen die alte
          Fassung nachvollziehbar lassen.
Flips-on: n/a

### DSGVO-A05-05
Class:    binding
Demands:  Für jede Tabelle der Deklaration und für die Kopien aus DSGVO-A05-03 gibt es eine benannte
          Speicherfrist und einen Mechanismus, der sie umsetzt (Funktion, Zeitplan oder dokumentierter
          Handablauf mit Datum). Heute gibt es dafür nur eine Funktion, `vbg_purge_consent_proof()`
          (0093) für `vbg_consents.proof_ip`/`proof_user_agent`, gesteuert über
          `vbg_controller_settings.proof_retention_days`; sie ist nur für `service_role` ausführbar
          (0139), und nichts ruft sie auf: kein Zeitplan in den Migrationen, kein Aufruf in `src`, kein
          Schritt in CI (ihr Kommentar sagt „Regelmaessig aufrufen, z. B. per Cron"). Ohne Aufruf setzt
          sie keine Frist um; das ist eine Lücke. Prüfbar je Tabelle: Frist genannt ja/nein,
          Mechanismus vorhanden und tatsächlich ausgelöst ja/nein. Ein auf `profiles.active = false` gesetztes Konto ist kein
          solcher Mechanismus: Seine Zeilen bleiben identifizierbar gespeichert.
Scope:    Dass es Fristen geben muss, folgt aus dem Zitat; wie lang sie sind, ist Frage 13. Ausgeschiedene
          Athleten bleiben heute mit allen Zeilen im System, bis ein Admin `deleteAccount` ruft.
Flips-on: n/a

### DSGVO-A05-06
Class:    binding
Demands:  `enable row level security` auf jeder Tabelle in `public`; die Rolle `anon` liest keine Zeile
          einer Tabelle mit personenbezogenen Daten; Betreuer (`trainer`, `athletic_trainer`, `physio`)
          lesen Gesundheitstabellen nur für Athleten ihrer Mannschaften, über die vorhandenen Helfer
          (`can_view_player`, `can_coach_player`, `can_treat_player`, `coaches_team`, `cycle_can_see`,
          `staff_teams`), nicht über nachgebaute Bedingungen. Jede Server-Aktion (`src/**/*actions*.ts`)
          prüft Rolle und Mannschaft der Zeile. Prüfbar per Probe gegen den laufenden Stack je Rolle
          (`scripts/datenschutz/pruefe.mjs`, `scripts/sicherheit/angriffe.mjs`); das SQL zu lesen reicht
          nicht.
Scope:    Mehrere Vereine liegen in einer Datenbank; die Mannschafts- und Vereinsgrenze ist die
          wichtigste Grenze (Fehlerfamilie „Oberfläche mit Sperre verwechselt"). Die Maßnahmen im
          Einzelnen trägt Art. 32 (DSGVO-A32-*); dieser Eintrag verlangt die Abdeckung jeder Tabelle.
Flips-on: n/a

### DSGVO-A05-07
Class:    binding
Demands:  Die Einhaltung ist aus gespeicherten Daten nachweisbar, nicht aus Erinnerung: wer welche Akte
          geöffnet und geändert hat (`akte_access_log`, `action` view/create/update/delete; heute nur
          auf den Wegen, die eine Zeile schreiben: Akte-Seiten von Physio und Admin, Kurzakte
          `admin/briefing-actions.ts`, Schreibaktionen über `audit()` in `akte/actions.ts`, ohne
          Prüfung, ob der Eintrag gelang; Startseiten, Auswertungen, Exporte und direkte Abfragen über
          PostgREST schreiben keine), welche Zyklus-Freigabe die Athletin erteilt oder entzogen hat
          oder der Trigger entzog (`cycle_access_log`, `grant`/`revoke`/`auto_revoke`), welche
          VBG-Exporte es gab (`vbg_export_log`, Zählung je Mannschaft und Halbjahr). Wer Zyklusdaten
          gelesen hat, hält keine Tabelle fest: `cycle_access_log` protokolliert Freigaben, kein Lesen.
          Für Zyklusdaten, Befinden, HRV, Diagnostik und Reha gibt es kein Lese- oder
          Schreibprotokoll; das ist eine Lücke und zu benennen oder zu bauen. Jede neue Gesundheitstabelle bekommt ihr
          Protokoll mit, wenn sie entsteht. Prüfbar: Lässt sich für eine Person aus der Datenbank allein
          sagen, wer ihre Gesundheitsdaten gelesen und geschrieben hat?
Scope:    Dazu gehören Verzeichnis (Art. 30) und Verträge (Art. 28), die keinen Code haben; dieser Eintrag
          ist die technische Hälfte. Wer rechenschaftspflichtig ist, hängt an Frage 01.
Flips-on: Antwort auf Frage 01 (athlenergy Auftragsverarbeiter): Der Verein ist rechenschaftspflichtig,
          athlenergy liefert ihm die Protokolle.

### DSGVO-A06-01
Class:    binding
Demands:  Wo die App auf Einwilligung nach Art. 6 Abs. 1 lit. a baut, ist sie zweckgenau und gespeichert:
          VBG-Weitergabe (`vbg_consents.purposes`), die statistische Nutzung aus `/consent` §4 (heute nur
          `profiles.consent_accepted_at`, ohne Zweck und Fassung). Eine Funktion, die auf Einwilligung
          sendet oder auswertet, liest den aktuellen Stand und tut nichts, wenn er widerrufen ist.
Scope:    Für die nicht gesundheitlichen Daten der VBG-Datei und die Statistik aus §4 ist Einwilligung
          heute gebaut bzw. formuliert. Ob sie die Grundlage der übrigen Verarbeitung ist, ist Frage 02.
Flips-on: Antwort auf Frage 02, dass keine Verarbeitung mehr auf Einwilligung steht.

### DSGVO-A06-02
Class:    undetermined
Demands:  Steht die Verarbeitung auf einem Vertrag mit der Person: Jedes Pflichtfeld, das die App beim
          Anlegen verlangt (`profiles` `not null`-Spalten, Pflichtfelder in `createPlayer` und im
          Spieler-CSV-Import), ist für diesen Vertrag nötig; alles andere ist optional in Schema und
          Formular.
Scope:    Mit wem der Athlet einen Vertrag hat (Verein, athlenergy, keinen über die App), hängt an Frage 01;
          ob der Vertrag die Grundlage ist, an Frage 02.
Flips-on: n/a
Settled-by: Fragen 01 und 02 (ledger.md)

### DSGVO-A06-03
Class:    undetermined
Demands:  Steht eine Verarbeitung auf einer rechtlichen Pflicht des Verantwortlichen (etwa Meldung von
          Arbeitsunfällen nach Unfallversicherungsrecht, Befund A1): Die Pflicht ist benannt, und die
          Daten, die die App dafür hält, gehen nicht über sie hinaus.
Scope:    Befund A1 nennt eine Pflicht aus dem Unfallversicherungsrecht für Vertragsspieler als möglich;
          dieses Recht liegt nicht im Korpus. Ob eine solche Pflicht greift, ist Frage 02.
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### DSGVO-A06-04
Class:    excluded
Demands:  Keine Verarbeitung der App beruft sich auf lebenswichtige Interessen: Es gibt keine
          Notfallfunktion, die Daten ohne Grundlage an Dritte gibt. Prüfbar: kein Code-Pfad, der Daten
          wegen eines Notfalls außerhalb der Rollen und Mannschaften öffnet.
Scope:    athlenergy dokumentiert und steuert Training; Notfallversorgung geschieht außerhalb der App.
Flips-on: Eine Notfallfunktion (etwa Notfallkontakte, Vorerkrankungen für Ersthelfer), die Daten ohne
          Einwilligung zugänglich macht.

### DSGVO-A06-05
Class:    excluded
Demands:  Keine Verarbeitung beruft sich auf eine öffentliche Aufgabe. Prüfbar: Kein Verantwortlicher der
          App (Verein, athlenergy) ist eine Behörde oder mit hoheitlicher Gewalt beliehen.
Scope:    Bei jeder Antwort auf Frage 01 (Verein, athlenergy, beide) ist der Verantwortliche privat.
Flips-on: Eine öffentliche Stelle (Schule, staatliche Sporteinrichtung, Olympiastützpunkt in
          öffentlicher Trägerschaft) wird Verantwortlicher oder gemeinsam Verantwortlicher.

### DSGVO-A06-06
Class:    undetermined
Demands:  Steht eine Verarbeitung auf berechtigtem Interesse: Das Interesse ist je Verarbeitung benannt, die
          Abwägung dokumentiert, und bei Kindern ist sie besonders begründet (U19 in der App). Für
          Art.-9-Daten trägt lit. f allein nicht; dort braucht es zusätzlich eine Ausnahme nach Art. 9
          Abs. 2.
Scope:    Kandidaten sind Leistungs- und Belastungsdaten (`diagnostics`, `load_entries`,
          `training_logs`), soweit sie keine Gesundheitsdaten sind; ob sie es sind, ist Frage 19, welche
          Grundlage gilt, Frage 02.
Flips-on: n/a
Settled-by: Fragen 02 und 19 (ledger.md)

### DSGVO-A06-07
Class:    undetermined
Demands:  Wird ein Datum für einen anderen Zweck weiterverarbeitet, ohne Einwilligung oder Gesetz dafür,
          liegt eine dokumentierte Vereinbarkeitsprüfung je Zweckwechsel vor (Liste aus DSGVO-A05-02).
Scope:    Die VBG-Weitergabe steht auf Einwilligung und braucht die Prüfung nicht. Die anonymisierte
          Statistik aus `/consent` §4 ist als Einwilligung formuliert; ob sie stattfindet und worauf sie
          steht, ist Frage 17. Berichte an Dritte hängen an Frage 15.
Flips-on: n/a
Settled-by: Fragen 15 und 17 (ledger.md)

### DSGVO-A09-01
Class:    binding
Demands:  Welche Tabellen und Spalten Gesundheitsdaten tragen, steht als Deklaration in
          `docs/datenschutz/gesundheitsdaten.md` (App-Repo), einschließlich der Gesundheitsspalten in
          anderen Tabellen (`profiles.injury_status`, `profiles.height_cm`, `profiles.weight_kg`) und
          der Protokolle mit Gesundheitsbezug (`akte_access_log`, `cycle_access_log`,
          `cycle_access_grants`: wer wessen Zyklusdaten sehen darf). Prüfbar: Fehlt eine Tabelle oder
          Spalte mit Gesundheitsbezug in der Deklaration, oder steht dort eine, die es nicht mehr gibt?
          `pruefe.mjs` (Q2) findet Letzteres für Tabellen vollständig, für Einzelspalten nicht, Ersteres nur, wenn der Name ein Wort seiner
          Liste (`WORT`) trägt; der Rest ist Handarbeit.
Scope:    athlenergy verarbeitet Gesundheitsdaten: Verletzungsakte (`injuries` und Folgetabellen),
          Physio, Reha, Schmerz, Anamnese, Befinden, HRV, Zyklus (`cycle_*`). Ob Leistungstests (CMJ,
          Sprint), RPE und Trainingslast, GPS-Werte und Körpergewicht dazugehören, ist Frage 19. Die drei Protokolltabellen stehen seit ath-pz7.4
          in der Deklaration (B-07).
Flips-on: n/a

### DSGVO-A09-02
Class:    binding
Demands:  Wo die App Gesundheitsdaten auf ausdrückliche Einwilligung stützt, nennt die Einwilligung die
          Zwecke einzeln und ist je Zweck gespeichert. VBG: `vbg_consents.purposes` (text[]) gegen die
          aktive Fassung in `vbg_consent_texts`; eine wesentliche Textänderung
          (`vbg_consent_texts.material_change`) setzt alte Einwilligungen außer Kraft. Prüfbar: Lässt
          sich je Athlet sagen, welchem Zweck der VBG-Weitergabe er in welcher Fassung zugestimmt hat?
Scope:    Für die VBG-Weitergabe ist die ausdrückliche Einwilligung heute gebaut. Befund C1 (Bündelung der
          Zwecke) ist offen. Ob sie für die übrigen Gesundheitsdaten die Grundlage ist, ist Frage 02.
Flips-on: Antwort auf Frage 02 (Befund A1), dass die VBG-Weitergabe auf Art. 9 Abs. 2 lit. b oder h oder
          einer gesetzlichen Pflicht steht.

### DSGVO-A09-03
Class:    undetermined
Demands:  Steht die Verarbeitung von Gesundheitsdaten angestellter Spieler auf Arbeits- oder
          Sozialrecht: Die Vorschrift ist benannt, und die App trennt angestellte von nicht angestellten
          Athleten dort, wo die Grundlage verschieden ist (heute kennt `profiles` keinen solchen Status).
          RLS beschränkt den Zugriff auf die, die die Vorschrift nennt.
Scope:    Befund A1 nennt lit. b mit § 26 Abs. 3 BDSG als Kandidaten für Vertragsspieler (gleiche Frage
          wie BDSG-026-06). Ob es angestellte Spieler gibt, ist der Tatsachenteil von Frage 03; ob
          Arbeits- oder Sozialrecht die Verarbeitung trägt, Frage 02.
Flips-on: n/a
Settled-by: Fragen 02 und 03 (ledger.md)

### DSGVO-A09-04
Class:    excluded
Demands:  Keine Verarbeitung von Gesundheitsdaten beruft sich auf lebenswichtige Interessen bei
          Einwilligungsunfähigkeit. Prüfbar wie DSGVO-A06-04.
Scope:    Die App hat keine Notfallfunktion.
Flips-on: Eine Notfallfunktion, die Gesundheitsdaten (Vorerkrankungen, Allergien, Medikation aus
          `injuries.medication`) Ersthelfern ohne Einwilligung zeigt.

### DSGVO-A09-05
Class:    excluded
Demands:  Keine Verarbeitung beruft sich auf lit. d. Prüfbar: Der Verantwortliche verfolgt keinen
          politischen, weltanschaulichen, religiösen oder gewerkschaftlichen Zweck.
Scope:    Das Zitat nennt vier Zwecke; Sport ist keiner davon. Lesart des Zitats, keine Rechtsberatung;
          widerspricht die Beratung zu Frage 02, wird die Zeile neu bewertet.
Flips-on: Verantwortlicher wird eine Organisation mit einem der vier Zwecke (etwa eine
          Spielergewerkschaft), oder die Beratung zu Frage 02 sieht lit. d für Sportvereine als möglich.

### DSGVO-A09-06
Class:    excluded
Demands:  Keine Gesundheitsdaten stammen aus Quellen, die die Person selbst öffentlich gemacht hat; die App
          liest keine öffentlichen Profile oder Medien ein. Prüfbar: kein Import aus öffentlichen Quellen.
Scope:    Alle Gesundheitsdaten werden in der App von der Person oder von Betreuern eingegeben.
Flips-on: Ein Import aus öffentlich zugänglichen Quellen (Vereinsseite, soziale Medien, Spielberichte mit
          Verletzungsangaben).

### DSGVO-A09-07
Class:    undetermined
Demands:  Hält die App Gesundheitsdaten zur Geltendmachung oder Abwehr von Rechtsansprüchen (Unfall- oder
          Versicherungsfall, Haftung des Vereins): Diese Zeilen sind benannt, und ihre Frist folgt dem
          Anspruch, nicht der Trainingssteuerung.
Scope:    Die Verletzungsakte (`injuries.context`, `mechanism`, VBG-Felder) kann bei Unfallmeldungen eine
          Rolle spielen; ob das eine eigene Grundlage ist, ist Frage 02.
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### DSGVO-A09-08
Class:    undetermined
Demands:  Stützt sich eine Verarbeitung auf ein erhebliches öffentliches Interesse nach nationalem Recht:
          Die Vorschrift ist benannt, und die dort verlangten Schutzmaßnahmen sind je Tabelle zugeordnet.
Scope:    Das BDSG (§ 22 Abs. 1 Nr. 1 Buchst. d) kann solche Grundlagen tragen (BDSG-022-04). Welche
          Grundlage gilt, ist Frage 02.
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### DSGVO-A09-09
Class:    undetermined
Demands:  Stützt sich die Verletzungsakte auf Art. 9 Abs. 2 lit. h: Akte, Anamnese, Reha und
          Physio-Sitzungen (`injuries`, `injury_*`, `anamnesis_records`, `physio_sessions`,
          `rehab_*`, `pain_reports`, `physio_recommendations`) liest und schreibt nur, wer unter
          Schweigepflicht steht (DSGVO-A09-12). Heute lesen und schreiben Physio **und** Athletiktrainer
          der Mannschaft (`can_treat_player` über `coaches_team`, 0078), Trainer lesen `injuries`
          (B-114). Prüfbar per Probe je Rolle auf diese Tabellen.
Scope:    Betrifft den Physio- und Akte-Bereich. Welche Grundlage gilt, ist Frage 02; ob Trainer und
          Athletiktrainer der Schweigepflicht unterliegen, ist Frage 07.
Flips-on: n/a
Settled-by: Fragen 02 und 07 (ledger.md)

### DSGVO-A09-10
Class:    undetermined
Demands:  Stützt sich die VBG-Weitergabe oder eine andere Verarbeitung auf öffentliches Interesse im
          Bereich der öffentlichen Gesundheit nach nationalem Recht: Die Vorschrift ist benannt, und das
          Berufsgeheimnis, das das Zitat verlangt, ist in der Zugriffsregel abgebildet.
Scope:    Die VBG ist Träger der gesetzlichen Unfallversicherung; ob ihr Präventions- oder
          Prämienverfahren eine solche Grundlage hat, ist Frage 02 (Befund A1). Unfallversicherungsrecht
          liegt nicht im Korpus.
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### DSGVO-A09-11
Class:    undetermined
Demands:  Werden Gesundheitsdaten für Forschung oder Statistik nach Art. 89 Abs. 1 verarbeitet: Die
          Grundlage ist benannt, und die Daten werden vor der Auswertung pseudonymisiert oder anonymisiert,
          mit einer Prüfung, dass die Anonymisierung trägt.
Scope:    `/consent` §4 kündigt „statistische, wissenschaftliche" Nutzung anonymisierter Daten durch den
          Betreiber und Dritte an; die Anonymisierung selbst ist Verarbeitung personenbezogener Daten. Ob
          sie stattfindet, ist Frage 17; auf welcher Grundlage, Frage 02.
Flips-on: n/a
Settled-by: Fragen 02 und 17 (ledger.md)

### DSGVO-A09-12
Class:    undetermined
Demands:  Stützt sich die Akte auf Art. 9 Abs. 2 lit. h: Jede Rolle, die `injuries`, `injury_*`,
          `anamnesis_records`, `physio_sessions`, `rehab_*`, `pain_reports` oder
          `physio_recommendations` liest, steht unter einer Schweigepflicht nach Gesetz oder unter der
          Verantwortung einer solchen Person. Prüfbar per Probe: welche Rollen (`physio`,
          `athletic_trainer`, `trainer`, Admin) welche dieser Tabellen lesen.
Scope:    Ob Physios Berufsgeheimnisträger sind, beantwortet der StGB/MPhG-Teil des Packs (späterer
          Durchgang); ob Trainer und Athletiktrainer es sind oder unter der Verantwortung eines solchen
          arbeiten, ist Frage 07.
Flips-on: n/a
Settled-by: Frage 07 (ledger.md)

### DSGVO-A12-01
Class:    binding
Demands:  Jede Information und Mitteilung an die Person ist knapp, verständlich und leicht zugänglich, in
          einfacher Sprache, für Kinder altersgerecht: die Information nach Art. 13 in der App, der Text
          auf `/consent`, die VBG-Texte (`vbg_consent_texts`) und der Beleg
          (`/einwilligung/[token]/beleg`, `lib/vbg/docx`). Prüfbar: Ist die Information von jeder Seite
          der App in höchstens zwei Schritten erreichbar, und gibt es für Athleten unter 16 eine
          verständliche Fassung?
Scope:    Befund C3 (Fachbegriffe) und B5 (der Athlet selbst wird nicht informiert) betreffen den VBG-Text.
          Die App wird von U19 am Handy benutzt.
Flips-on: n/a

### DSGVO-A12-02
Class:    binding
Demands:  Die Rechte nach Art. 15 bis 22 sind in der App erreichbar: ein benannter Weg für Auskunft, Kopie,
          Berichtigung, Löschung, Einschränkung und Widerspruch (Formular, Kontakt oder Funktion),
          sichtbar für Athleten unter `/training/profil`. Heute gibt es keinen solchen Weg; Löschen kann
          nur ein Admin (`deleteAccount`).
Scope:    Gilt unabhängig von der Rechtsgrundlage. Wer die Anfragen bearbeitet, hängt an Frage 01.
Flips-on: Antwort auf Frage 01 (athlenergy Auftragsverarbeiter): Der Weg führt zum Verein.

### DSGVO-A12-03
Class:    binding
Demands:  Eine Anfrage nach Art. 15 bis 22 ist innerhalb eines Monats beantwortbar: Es gibt einen Weg, alle
          Zeilen einer Person über alle Tabellen mit Bezug auf `profiles.id` zu finden, aus dem Katalog
          der Fremdschlüssel abgeleitet und nicht von Hand gepflegt, und das Datum des Eingangs jeder
          Anfrage wird festgehalten. Heute gibt es weder diesen Weg noch einen Ort für Anfragen.
Scope:    Ohne einen solchen Weg ist die Frist nur mit Handarbeit an der echten Datenbank zu halten, die
          kein Agent anfasst. Wer antwortet (Verein oder athlenergy), hängt an Frage 01.
Flips-on: Antwort auf Frage 01, dass athlenergy Auftragsverarbeiter der Vereine ist: dann unterstützt
          athlenergy den Verein (DSGVO-A28-08), der Verein beantwortet die Anfrage.

### DSGVO-A12-04
Class:    binding
Demands:  Lehnt der Verantwortliche eine Anfrage ab, erhält die Person innerhalb eines Monats die Gründe
          und den Hinweis auf Beschwerde und Klage. Voraussetzung ist das Eingangsdatum aus DSGVO-A12-03.
Scope:    Betrieb, nicht Code; die App muss nur den Eingang festhalten.
Flips-on: n/a

### DSGVO-A12-05
Class:    binding
Demands:  Information, Auskunft, Kopie und jede Maßnahme nach Art. 15 bis 22 und 34 sind unentgeltlich;
          kein Export für die Person ist an einen Tarif oder eine Zahlung geknüpft.
Scope:    Heute gibt es keine Bezahlfunktion in der App.
Flips-on: n/a

### DSGVO-A13-01
Class:    binding
Demands:  Die Information vor der ersten Eingabe nennt Identität und Kontakt des Verantwortlichen. Für den
          VBG-Weg kommt sie aus `vbg_controller_settings.controller_name`/`controller_address`/
          `controller_contact`, und ohne diese Angaben entsteht kein Einwilligungslink; für die App selbst
          nennt `/consent` nur „den Betreiber" ohne Namen und Anschrift.
Scope:    Wer der Verantwortliche ist, ist Frage 01; dass er genannt wird, nicht.
Flips-on: n/a

### DSGVO-A13-02
Class:    undetermined
Demands:  Gibt es eine Datenschutzbeauftragte: Ihr Kontakt steht in der Information nach Art. 13 und in
          `vbg_controller_settings.dpo_contact`.
Scope:    „Where applicable" hängt daran, ob eine Beauftragte benannt ist oder sein muss.
Flips-on: n/a
Settled-by: Frage 11 (ledger.md)

### DSGVO-A13-03
Class:    binding
Demands:  Vor der ersten Eingabe von Daten sieht die betroffene Person eine Information mit den Zwecken
          und der Rechtsgrundlage je Datenart (Training, Befinden, Zyklus, Akte, VBG-Weitergabe). Für die
          VBG-Weitergabe wird sie aus `vbg_controller_settings` an den Text angefügt; für die App selbst
          gibt es keine: `/consent` nennt als Zweck nur „Bereitstellung der App" und Statistik und keine
          Rechtsgrundlage. Prüfbar: Ist eine solche Information vor dem ersten Speichern erreichbar, und
          nennt sie je Datenart Zweck und Grundlage?
Scope:    Die Fassung ist Sache des Verantwortlichen (Frage 01); die App muss sie anzeigen. Die
          Rechtsgrundlage selbst ist Frage 02.
Flips-on: n/a

### DSGVO-A13-04
Class:    undetermined
Demands:  Steht eine Verarbeitung auf berechtigtem Interesse: Die Information nennt das Interesse je
          Verarbeitung.
Scope:    Folgt aus DSGVO-A06-06; welche Grundlage gilt, ist Frage 02.
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### DSGVO-A13-05
Class:    binding
Demands:  Die Information nennt alle Empfänger oder Kategorien: die VBG (Export), die Auftragsverarbeiter
          (Supabase, Vercel und weitere), Betreuer der Mannschaft je Rolle, bestätigte Freunde
          (`friendships`: Diagnostik und e1RM, 0043), Empfänger von PDF-Berichten. Für den VBG-Text kommen
          die Auftragsverarbeiter aus `vbg_controller_settings.processors`.
Scope:    Befund B2 (der VBG-Text nannte die VBG als einzige Empfängerin) ist dieselbe Lücke.
Flips-on: n/a

### DSGVO-A13-06
Class:    undetermined
Demands:  Übermittelt ein Auftragsverarbeiter Daten in ein Drittland: Die Information nennt das Land und
          ob ein Angemessenheitsbeschluss besteht (für den VBG-Text aus
          `vbg_controller_settings.third_country`).
Scope:    Ob Supabase und Vercel Daten außerhalb der EU verarbeiten, hängt an Region und Vertrag; das ist
          Frage 12.
Flips-on: n/a
Settled-by: Frage 12 (ledger.md)

### DSGVO-A13-07
Class:    binding
Demands:  Die Information nennt je Datenart die Speicherdauer oder die Kriterien dafür; die Angaben decken
          sich mit den Fristen aus DSGVO-A05-05 und für den VBG-Text mit
          `vbg_controller_settings.retention`.
Scope:    Die Längen sind Frage 13; dass sie genannt werden, nicht. Befund B1 zeigte einen Widerspruch
          zwischen Text und Export.
Flips-on: n/a

### DSGVO-A13-08
Class:    binding
Demands:  Die Information nennt die Rechte auf Auskunft, Berichtigung, Löschung, Einschränkung, Widerspruch
          und Übertragbarkeit, und der Weg aus DSGVO-A12-02 ist dort verlinkt.
Scope:    Gilt unabhängig von der Rechtsgrundlage; ob Widerspruch und Übertragbarkeit greifen, hängt an
          Frage 02, der Hinweis gehört trotzdem in den Text.
Flips-on: n/a

### DSGVO-A13-09
Class:    binding
Demands:  Jeder Einwilligungstext der App nennt das Recht, jederzeit zu widerrufen, ohne dass der Widerruf
          die bis dahin erfolgte Verarbeitung berührt: die aktive Fassung in `vbg_consent_texts` und der
          Text auf `/consent`, soweit §4 eine Einwilligung ist. `/consent` nennt heute „kann jederzeit
          widerrufen werden" nur für gesondert eingeholte Einwilligungen und schließt die Rücknahme für
          die Statistik aus.
Scope:    Wie DSGVO-A07-01: Der Auslöser (Verarbeitung auf Einwilligung) ist für den VBG-Weg erfüllt.
Flips-on: Antwort auf Frage 02, dass keine Verarbeitung der App mehr auf Einwilligung steht.

### DSGVO-A13-10
Class:    binding
Demands:  Die Information nennt das Recht auf Beschwerde bei einer Aufsichtsbehörde (für den VBG-Text aus
          `vbg_controller_settings.supervisory_authority`).
Scope:    Gilt immer.
Flips-on: n/a

### DSGVO-A13-11
Class:    binding
Demands:  Die Information sagt je Datenart, ob die Angabe Pflicht ist und was geschieht, wenn sie fehlt:
          etwa ob ein Athlet ohne Befinden, Zyklus oder Akte die App weiter nutzen kann (Zyklus ist heute
          freiwillig, `cycle_settings.contraceptive_use` darf `null` sein; ohne Haken auf `/consent` ist
          die App gesperrt).
Scope:    Hängt mit DSGVO-A07-06 zusammen.
Flips-on: n/a

### DSGVO-A13-12
Class:    excluded
Demands:  Kein Code-Pfad trifft eine Entscheidung im Sinne von Art. 22 (siehe DSGVO-A22-01). Solange das
          gilt, enthält die Information keinen Abschnitt über automatisierte Entscheidungen.
Scope:    Ampeln, ACWR-Zonen und Triage (`lib/heute`, `lib/analytics/triage`, `lib/cycle/freigabe`) zeigen
          Betreuern Hinweise; entschieden wird von Menschen.
Flips-on: Wie DSGVO-A22-01.

### DSGVO-A13-13
Class:    binding
Demands:  Bevor Daten für einen weiteren Zweck verwendet werden, erhält die Person die Information darüber:
          für die VBG-Weitergabe die aktive Fassung von `vbg_consent_texts` mit dem Anhang aus
          `vbg_controller_settings`, angezeigt vor der Einwilligung und damit vor dem ersten Export, der
          die Person enthält; für die Statistik aus `/consent` §4 ein Text vor ihrem Beginn.
Scope:    Die Daten der Akte entstehen für Behandlung und Trainingssteuerung; die VBG-Weitergabe ist ein
          weiterer Zweck. Befund B5: Heute sieht nur der Sorgeberechtigte den Text, nicht der Athlet. Ob
          die Statistik aus §4 stattfindet, ist Frage 17; der Eintrag bindet schon über den VBG-Weg.
Flips-on: n/a

### DSGVO-A14-01
Class:    binding
Demands:  Werden Daten nicht bei der Person selbst erhoben, erhält sie Identität und Kontakt des
          Verantwortlichen. Solche Wege gibt es heute: Spieler-CSV-Import (`admin/players/import`,
          `components/players/CsvImport`), GPS- und Tracker-Importe (`tracker_uploads`, `load_entries`,
          `admin/monitoring/import`), Diagnostik-Import (`components/progress/DiagnosticsImport`) und
          Einträge von Betreuern über einen Athleten (Akte, Diagnostik, CMJ, Submax). Prüfbar: Erreicht
          die Information jeden Athleten, dessen Profil durch Import oder Betreuer entstand, bevor oder
          kurz nachdem seine Daten gespeichert sind?
Scope:    Ob von Betreuern gemessene Werte „bei der Person" erhoben sind, ist auslegbar; Importe aus
          Vereinslisten und Herstellerdateien sind es nicht. Wer der Verantwortliche ist, ist Frage 01.
Flips-on: n/a

### DSGVO-A14-02
Class:    undetermined
Demands:  Gibt es eine Datenschutzbeauftragte: Ihr Kontakt steht in der Information für Athleten, deren
          Daten importiert oder von Betreuern erfasst wurden.
Scope:    Wie DSGVO-A13-02.
Flips-on: n/a
Settled-by: Frage 11 (ledger.md)

### DSGVO-A14-03
Class:    binding
Demands:  Die Information für importierte und von Betreuern erfasste Daten nennt Zwecke und
          Rechtsgrundlage je Datenart (GPS-Werte, Diagnostik, Akte).
Scope:    Wie DSGVO-A13-03; die Grundlage selbst ist Frage 02.
Flips-on: n/a

### DSGVO-A14-04
Class:    binding
Demands:  Die Information nennt die Kategorien der so erhobenen Daten: GPS- und Trackerwerte
          (`load_entries.key`), Diagnostik (`diagnostics`, `cmj_tests`, `submax_hr_tests`), Akte
          (`injuries` und Folgetabellen), Stammdaten aus dem CSV-Import (`profiles`: Name, Geburtsdatum,
          Position, Größe).
Scope:    Gilt nur für Daten, die nicht bei der Person erhoben werden.
Flips-on: n/a

### DSGVO-A14-05
Class:    binding
Demands:  Die Information nennt die Empfänger dieser Daten, wie in DSGVO-A13-05.
Scope:    Dieselben Empfänger wie bei selbst eingegebenen Daten.
Flips-on: n/a

### DSGVO-A14-06
Class:    undetermined
Demands:  Übermittelt ein Auftragsverarbeiter Daten in ein Drittland: Die Information für importierte Daten
          nennt es, wie in DSGVO-A13-06.
Scope:    Hängt an Region und Vertrag von Supabase und Vercel.
Flips-on: n/a
Settled-by: Frage 12 (ledger.md)

### DSGVO-A14-07
Class:    binding
Demands:  Die Information nennt die Speicherdauer importierter und von Betreuern erfasster Daten (GPS-Werte,
          Diagnostik, Akte) oder die Kriterien dafür, gleich den Fristen aus DSGVO-A05-05.
Scope:    Längen: Frage 13.
Flips-on: n/a

### DSGVO-A14-08
Class:    undetermined
Demands:  Steht die Verarbeitung importierter Daten auf berechtigtem Interesse: Die Information nennt es.
Scope:    Etwa GPS-Werte, die der Verein mit eigenen Geräten erhebt; welche Grundlage gilt, ist Frage 02.
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### DSGVO-A14-09
Class:    binding
Demands:  Die Information für importierte Daten nennt die Rechte auf Auskunft, Berichtigung, Löschung,
          Einschränkung, Widerspruch und Übertragbarkeit, mit dem Weg aus DSGVO-A12-02.
Scope:    Wie DSGVO-A13-08.
Flips-on: n/a

### DSGVO-A14-10
Class:    binding
Demands:  Steht die Verarbeitung auf Einwilligung, nennt die Information das Widerrufsrecht. Die
          VBG-Einwilligung wird für Minderjährige von Sorgeberechtigten erteilt, die Daten stammen aber aus
          der Akte, die Betreuer führen; der Athlet erhält den Hinweis auf den Widerruf selbst (Befund B5).
Scope:    Der Auslöser (Einwilligung) ist für den VBG-Weg erfüllt, wie DSGVO-A07-01.
Flips-on: Antwort auf Frage 02, dass die VBG-Weitergabe nicht auf Einwilligung steht.

### DSGVO-A14-11
Class:    binding
Demands:  Die Information für importierte Daten nennt das Beschwerderecht, wie DSGVO-A13-10.
Scope:    Gilt immer.
Flips-on: n/a

### DSGVO-A14-12
Class:    binding
Demands:  Die Herkunft importierter Daten ist gespeichert und der Person nennbar: `tracker_uploads` je
          `load_entries.upload_id` (Datei, Zeitpunkt, wer), `tracker_profiles`/Hersteller
          (`lib/import/hersteller`, 0149), Herkunft des Spieler-CSV-Imports. Prüfbar: Lässt sich für jede
          importierte Zeile sagen, aus welcher Quelle sie stammt? `load_entries.upload_id` ist
          `on delete set null` (0081): Nach dem Löschen eines Uploads geht die Herkunft verloren.
Scope:    Gilt nur für nicht bei der Person erhobene Daten.
Flips-on: n/a

### DSGVO-A14-13
Class:    excluded
Demands:  Wie DSGVO-A13-12: kein Code-Pfad mit einer Entscheidung im Sinne von Art. 22.
Scope:    Gilt auch für importierte Daten (GPS-Werte gehen in ACWR und Korridor ein, entschieden wird von
          Betreuern).
Flips-on: Wie DSGVO-A22-01.

### DSGVO-A14-14
Class:    binding
Demands:  Die Information erreicht den Athleten spätestens einen Monat nach dem Import oder der Erfassung,
          spätestens bei seiner ersten Anmeldung. Prüfbar: Bekommt ein Athlet, dessen Profil per
          CSV-Import angelegt wurde, die Information, bevor oder wenn er sich zum ersten Mal anmeldet, und
          ist das Datum festgehalten?
Scope:    Profile ohne Anmeldung (Athleten, die die App nie öffnen) brauchen einen anderen Weg; der liegt
          beim Verantwortlichen (Frage 01).
Flips-on: n/a

### DSGVO-A14-15
Class:    binding
Demands:  Vor der Weitergabe importierter oder von Betreuern erfasster Daten für einen weiteren Zweck
          (VBG-Export aus der Akte) erhält die Person die Information, wie in DSGVO-A13-13.
Scope:    Die VBG-Daten stammen zum großen Teil aus Einträgen der Betreuer.
Flips-on: n/a

### DSGVO-A15-01
Class:    binding
Demands:  Eine Person erhält Bestätigung, ob Daten über sie verarbeitet werden, und Zugang zu ihnen: über
          alle Tabellen mit Bezug auf ihr `profiles.id` (Katalogabfrage, wie DSGVO-A15-11). Athleten sehen
          viele eigene Daten in der App, aber nicht die Akte-Notizen der Betreuer (`injury_notes`), nicht
          die Protokolle (`akte_access_log`) und nicht Betreuer-Notizen (`hub_notes`, `training_notes`).
Scope:    Gilt unabhängig von der Rechtsgrundlage. Wer antwortet, ist Frage 01; Form und Kopie Frage 16.
Flips-on: Antwort auf Frage 01 (athlenergy Auftragsverarbeiter): athlenergy liefert dem Verein.

### DSGVO-A15-02
Class:    binding
Demands:  Die Auskunft nennt die Zwecke je Datenart, gleich der Information aus DSGVO-A13-03.
Scope:    Ein Text, der zur Auskunft gelegt wird, genügt, wenn er stimmt.
Flips-on: n/a

### DSGVO-A15-03
Class:    binding
Demands:  Die Auskunft nennt die Kategorien der Daten der Person, abgeleitet aus den Tabellen, in denen sie
          Zeilen hat (Deklaration `gesundheitsdaten.md` als Kategorienliste).
Scope:    Die Kategorie folgt der Tabelle; eine Tabelle ohne Zeile der Person entfällt.
Flips-on: n/a

### DSGVO-A15-04
Class:    binding
Demands:  Die Auskunft nennt die Empfänger, an die Daten der Person gingen: VBG-Exporte mit Datum (heute
          zählt `vbg_export_log` nur `player_count` je Team und Halbjahr, nicht, wer darin war), Betreuer
          mit Zugriff, Freunde. Prüfbar: Lässt sich für eine Person sagen, in welchem VBG-Export sie war?
Scope:    Ohne Personenbezug im Exportprotokoll ist nur „möglicherweise" beantwortbar.
Flips-on: n/a

### DSGVO-A15-05
Class:    binding
Demands:  Die Auskunft nennt die geplante Speicherdauer je Kategorie, gleich DSGVO-A05-05.
Scope:    Längen: Frage 13.
Flips-on: n/a

### DSGVO-A15-06
Class:    binding
Demands:  Die Auskunft nennt die Rechte auf Berichtigung, Löschung, Einschränkung und Widerspruch.
Scope:    Gilt immer.
Flips-on: n/a

### DSGVO-A15-07
Class:    binding
Demands:  Die Auskunft nennt das Beschwerderecht.
Scope:    Gilt immer.
Flips-on: n/a

### DSGVO-A15-08
Class:    binding
Demands:  Die Auskunft nennt die Herkunft nicht selbst eingegebener Daten, aus der Herkunftsspur in
          DSGVO-A14-12 (Upload, Hersteller, Import, erfassender Betreuer). Für von Betreuern erfasste
          Akte-Einträge: wer sie angelegt hat, soweit gespeichert (`akte_access_log.actor_id`).
Scope:    Gilt für Importe und Betreuereinträge.
Flips-on: n/a

### DSGVO-A15-09
Class:    excluded
Demands:  Wie DSGVO-A13-12: kein Code-Pfad mit einer Entscheidung im Sinne von Art. 22; die Auskunft muss
          dazu nichts sagen.
Scope:    Hinweise an Betreuer sind keine solche Entscheidung.
Flips-on: Wie DSGVO-A22-01.

### DSGVO-A15-10
Class:    undetermined
Demands:  Gehen Daten in ein Drittland: Die Auskunft nennt die Garantien nach Art. 46.
Scope:    Hängt an Frage 12.
Flips-on: n/a
Settled-by: Frage 12 (ledger.md)

### DSGVO-A15-11
Class:    binding
Demands:  Eine betroffene Person (oder der Verantwortliche für sie) erhält eine Kopie aller Zeilen, die
          sich auf ihr `profiles.id` beziehen, über jede Tabelle mit Fremdschlüssel auf `profiles`, die
          Tabellen über `injury_id → injuries` und `checkin_id → cycle_checkins` eingeschlossen. Die
          Tabellenliste entsteht aus dem Katalog, nicht von Hand. Heute gibt es Exporte für Betreuer
          (PDF, CSV, VBG-Datei), keinen vollständigen für die Person.
Scope:    Gilt unabhängig von der Rechtsgrundlage. Wer die Kopie herausgibt, hängt an Frage 01.
Flips-on: Antwort auf Frage 01 (athlenergy Auftragsverarbeiter): athlenergy liefert dem Verein die Kopie.

### DSGVO-A15-12
Class:    binding
Demands:  Die Kopie aus DSGVO-A15-11 enthält keine Daten anderer Personen: keine Werte von Mitspielern aus
          Mannschaftsvergleichen, Kader-Rängen oder Perzentilen (`lib/percentile`, `lib/compare`), keine
          Namen von Freunden über das Nötige hinaus, und Freitexte von Betreuern (`injury_notes.text`,
          `hub_notes`) werden auf Daten Dritter geprüft.
Scope:    Kaderansichten und Berichte mischen Daten vieler Athleten; die Kopie für eine Person ist keine
          Kopie der Kaderansicht.
Flips-on: n/a

### DSGVO-A16-01
Class:    binding
Demands:  Unrichtige Daten werden auf Antrag ohne Verzögerung berichtigt: Athleten berichtigen eigene
          Einträge selbst; für Betreuereinträge (Akte, Diagnostik, GPS-Werte) gibt es einen Weg, eine
          Berichtigung zu verlangen, und die Berichtigung lässt sich durchführen. Prüfbar wie DSGVO-A05-04.
Scope:    Die Berichtigung selbst wird gegebenenfalls Empfängern mitgeteilt (DSGVO-A19-01).
Flips-on: n/a

### DSGVO-A16-02
Class:    binding
Demands:  Eine Person kann unvollständige Daten ergänzen, auch durch eine eigene Erklärung: etwa einen
          Vermerk zu einem Akte-Eintrag, den sie bestreitet. Prüfbar: Gibt es für Athleten einen Ort, eine
          solche Erklärung zu einem Betreuereintrag zu speichern, oder einen dokumentierten Weg dafür?
Scope:    Heute schreiben Athleten nicht in die Akte; `pain_reports` und `rehab_plan_checks` sind ihre
          einzigen Einträge dort.
Flips-on: n/a

### DSGVO-A17-01
Class:    binding
Demands:  Wird eine Person gelöscht (`deleteAccount` in `admin/players/actions`, über
          `lib/staff/loeschen.kontoLoeschen` und `auth.admin.deleteUser`), verschwinden ihre Zeilen aus
          allen Tabellen: Jeder Fremdschlüssel auf `profiles` hat `on delete cascade` oder eine
          begründete Ausnahme. Fremdschlüssel ohne Regel (etwa `vbg_consents.created_by`,
          `vbg_consent_texts.created_by`) und `on delete set null` (`report_snapshots.created_by`)
          sind je zu begründen. Kopien ohne Fremdschlüssel auf die Person (`report_snapshots.payload`)
          zählen mit. Prüfbar per Katalogabfrage und Löschprobe auf dem lokalen Stack.
Scope:    Was bei Aufbewahrungspflichten bleiben darf, ist Frage 13. Ausgeschiedene Athleten werden
          heute nicht von selbst gelöscht (DSGVO-A05-05).
Flips-on: n/a

### DSGVO-A17-02
Class:    binding
Demands:  Nach einem Widerruf der VBG-Einwilligung (`vbg_consents.status = 'revoked'`) werden die
          ausschließlich für die VBG erhobenen Felder (`injuries.mechanism_vbg`, `contact_type`,
          `ground`, `shoe`, `insoles`, `protection`, `medication`, `vbg_note`, `occasion`,
          `injury_minute`) gelöscht, oder es ist je Feld begründet, auf welcher anderen Grundlage sie
          bleiben. Gleiches gilt für jede weitere Einwilligung der App.
Scope:    Der Auslöser (Verarbeitung auf Einwilligung) ist für den VBG-Weg erfüllt; was mit Daten
          geschieht, die schon bei der VBG liegen, ist Befund C2 und Frage 05.
Flips-on: Antwort auf Frage 02, dass die VBG-Weitergabe nicht auf Einwilligung steht.

### DSGVO-A17-03
Class:    undetermined
Demands:  Widerspricht eine Person nach Art. 21 Abs. 1 und überwiegen keine Gründe: Ihre Daten werden
          gelöscht, über denselben Weg wie DSGVO-A17-01.
Scope:    Das Widerspruchsrecht nach Abs. 1 greift nur bei Grundlage Art. 6 Abs. 1 lit. e oder f;
          Direktwerbung gibt es nicht (DSGVO-A21-02). Welche Grundlage gilt, ist Frage 02.
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### DSGVO-A17-04
Class:    binding
Demands:  Wurden Daten unrechtmäßig verarbeitet (etwa über eine Lücke in RLS gelesen oder ohne Grundlage
          gespeichert), werden sie gelöscht; es gibt einen Weg, einzelne Zeilen oder Spalten einer Person
          gezielt zu löschen, ohne das ganze Konto zu löschen.
Scope:    Heute löscht `deleteAccount` nur das ganze Konto; Athleten löschen eigene Einträge einzeln.
Flips-on: n/a

### DSGVO-A17-05
Class:    binding
Demands:  Verlangt ein Gesetz die Löschung, ist sie über DSGVO-A17-01 oder DSGVO-A17-04 durchführbar.
Scope:    Welche gesetzliche Löschpflicht greift, ist Frage 13; das Werkzeug ist dasselbe.
Flips-on: n/a

### DSGVO-A17-06
Class:    undetermined
Demands:  Wurden Daten eines Kindes im Zusammenhang mit einem Dienst nach Art. 8 Abs. 1 erhoben: Sie werden
          auf Antrag gelöscht, auch wenn die Person inzwischen volljährig ist.
Scope:    Hängt daran, ob DSGVO-A08-01 greift.
Flips-on: n/a
Settled-by: Frage 04 (ledger.md)

### DSGVO-A17-07
Class:    excluded
Demands:  Die App macht keine personenbezogenen Daten öffentlich. Prüfbar: keine Seite, die ohne Anmeldung
          Daten einer Person zeigt, außer der einen Einwilligung auf der Token-Seite
          (`/einwilligung/[token]`) gegenüber dem Inhaber des Tokens.
Scope:    Freundschaften und Betreuer sind bestimmte Personen, keine Öffentlichkeit.
Flips-on: Eine öffentliche Seite, Rangliste oder Teilen-Funktion mit Daten einer Person.

### DSGVO-A18-01
Class:    binding
Demands:  Bestreitet eine Person die Richtigkeit, lässt sich die Verarbeitung ihrer Daten einschränken: Es
          gibt einen Zustand je Person (oder je Zeile), der festgehalten wird und den Server-Aktionen und
          Auswertungen beachten, solange er gilt. Heute gibt es keinen solchen Zustand;
          `profiles.active = false` sperrt die Anmeldung, nicht die Auswertung durch Betreuer.
Scope:    Ein dokumentierter Handablauf genügt, wenn er durchsetzbar ist; ein Hinweis allein nicht.
Flips-on: n/a

### DSGVO-A18-02
Class:    binding
Demands:  Wie DSGVO-A18-01, für den Fall unrechtmäßiger Verarbeitung, wenn die Person statt Löschung die
          Einschränkung verlangt.
Scope:    Derselbe Zustand.
Flips-on: n/a

### DSGVO-A18-03
Class:    binding
Demands:  Wie DSGVO-A18-01, für den Fall, dass der Verantwortliche die Daten nicht mehr braucht, die Person
          sie aber für Rechtsansprüche braucht: Die Daten bleiben gespeichert und werden nicht mehr
          ausgewertet, statt gelöscht zu werden.
Scope:    Betrifft ausgeschiedene Athleten mit offenem Unfall- oder Versicherungsfall.
Flips-on: n/a

### DSGVO-A18-04
Class:    undetermined
Demands:  Hat die Person nach Art. 21 Abs. 1 widersprochen: Einschränkung wie DSGVO-A18-01, bis die
          Abwägung entschieden ist.
Scope:    Greift nur bei Grundlage Art. 6 Abs. 1 lit. e oder f (Frage 02).
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### DSGVO-A18-05
Class:    binding
Demands:  Während eine Einschränkung gilt, verarbeitet die App die Daten nur noch durch Speichern: Keine
          Kaderansicht, Auswertung (`analytics_*`-Funktionen), kein Bericht und kein Export
          (`report_snapshots`, PDF, VBG-Datei) enthält die Person. Prüfbar per Probe, sobald der Zustand
          aus DSGVO-A18-01 existiert.
Scope:    Die Auswertungen laufen über viele `security definer`-Funktionen (`lesbare_spieler`,
          `betreute_spieler`, `analytics_*`); jede muss den Zustand beachten.
Flips-on: n/a

### DSGVO-A18-06
Class:    binding
Demands:  Bevor eine Einschränkung aufgehoben wird, wird die Person informiert; das Datum der Information
          ist festgehalten.
Scope:    Betrieb; der Zustand aus DSGVO-A18-01 braucht dafür ein Datum.
Flips-on: n/a

### DSGVO-A19-01
Class:    binding
Demands:  Berichtigung, Löschung und Einschränkung werden jedem Empfänger mitgeteilt, an den die Daten
          gingen: der VBG für bereits exportierte Halbjahre. Voraussetzung ist, dass bekannt ist, wer in
          welchem Export war (DSGVO-A15-04).
Scope:    Empfänger von PDF-Berichten außerhalb der App sind dem System nicht bekannt; der Verantwortliche
          führt sie selbst.
Flips-on: n/a

### DSGVO-A19-02
Class:    binding
Demands:  Auf Verlangen nennt der Verantwortliche der Person diese Empfänger, aus derselben Grundlage wie
          DSGVO-A15-04.
Scope:    Wie DSGVO-A19-01.
Flips-on: n/a

### DSGVO-A20-01
Class:    undetermined
Demands:  Steht die Verarbeitung auf Einwilligung oder Vertrag: Die von der Person selbst eingegebenen
          Daten (`wellness_entries`, `hrv_entries`, `cycle_*`, `pain_reports`, `training_logs`,
          `training_sessions`, `daily_loads`, Selbstauskünfte in `profiles`) erhält sie strukturiert und
          maschinenlesbar (CSV oder JSON), als Teil der Kopie aus DSGVO-A15-11.
Scope:    Datenübertragbarkeit gilt nur für Daten, die die Person bereitgestellt hat, und nur bei
          Einwilligung oder Vertrag als Grundlage; welche das ist, ist Frage 02 (Frage 16 betrifft die Form).
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### DSGVO-A20-02
Class:    undetermined
Demands:  Gilt Art. 20: Die Daten aus DSGVO-A20-01 lassen sich, wo technisch machbar, direkt an einen
          anderen Verantwortlichen übermitteln (etwa als Datei, die ein anderes System einlesen kann).
Scope:    Wie DSGVO-A20-01.
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### DSGVO-A20-03
Class:    undetermined
Demands:  Gilt Art. 20: Der Export enthält keine Daten anderer Personen, wie DSGVO-A15-12.
Scope:    Wie DSGVO-A20-01.
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### DSGVO-A21-01
Class:    undetermined
Demands:  Steht eine Verarbeitung auf Art. 6 Abs. 1 lit. e oder f: Ein Widerspruch der Person wird
          festgehalten, und danach verarbeitet die App ihre Daten für diesen Zweck nicht mehr, bis die
          Abwägung zugunsten des Verantwortlichen dokumentiert ist (Zustand wie DSGVO-A18-01).
Scope:    lit. e ist ausgeschlossen (DSGVO-A06-05); ob lit. f für einen Teil der Daten gilt, ist Frage 02.
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### DSGVO-A21-02
Class:    excluded
Demands:  Die App verarbeitet keine Daten für Direktwerbung: kein Versand von Werbung, Newsletter oder
          Angeboten an Athleten, keine Weitergabe an Werbende. Prüfbar: kein Mail-, Push- oder
          Exportweg zu Werbezwecken.
Scope:    Die Mitteilungen der App betreffen Training, Termine und Einwilligungen.
Flips-on: Eine Funktion, die Athleten Angebote, Werbung oder Vereinsmarketing schickt oder Daten dafür
          weitergibt.

### DSGVO-A21-03
Class:    excluded
Demands:  Wie DSGVO-A21-02: keine Verarbeitung für Direktwerbung.
Scope:    Ohne Direktwerbung gibt es nichts einzustellen.
Flips-on: Wie DSGVO-A21-02.

### DSGVO-A21-04
Class:    undetermined
Demands:  Greift das Widerspruchsrecht nach Abs. 1: Es wird spätestens bei der ersten Mitteilung an die
          Person ausdrücklich, klar und getrennt von anderen Informationen genannt, etwa als eigener
          Abschnitt vor dem ersten Speichern.
Scope:    Abs. 2 (Direktwerbung) entfällt; Abs. 1 hängt an der Grundlage (Frage 02).
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### DSGVO-A21-05
Class:    undetermined
Demands:  Greift das Widerspruchsrecht nach Abs. 1: Die Person kann es in der App ausüben, ohne Mail oder
          Brief.
Scope:    Wie DSGVO-A21-04.
Flips-on: n/a
Settled-by: Frage 02 (ledger.md)

### DSGVO-A21-06
Class:    undetermined
Demands:  Werden Daten für Forschung oder Statistik nach Art. 89 Abs. 1 verarbeitet: Ein Widerspruch der
          Person schließt sie aus dieser Verarbeitung aus, ab dem Tag des Widerspruchs.
Scope:    `/consent` §4 kündigt statistische Nutzung an und schließt die Rücknahme aus, soweit die Daten
          schon anonymisiert sind. Das Recht nach Abs. 6 hängt nicht an der Grundlage nach Art. 6,
          nur daran, ob die Verarbeitung stattfindet: Frage 17.
Flips-on: n/a
Settled-by: Frage 17 (ledger.md)

### DSGVO-A22-01
Class:    excluded
Demands:  Kein Code-Pfad trifft eine Entscheidung über einen Athleten allein automatisiert, die rechtliche
          Wirkung hat oder ihn ähnlich erheblich beeinträchtigt. Konkret: Keine berechnete Größe (ACWR,
          Befinden, Korridor, Zyklus-Ampel, Triage) setzt Einsatzfähigkeit, Kaderzugehörigkeit,
          Trainingsausschluss oder Spielberechtigung ohne Handlung eines Betreuers.
          `profiles.injury_status` wird aus offenen Verletzungen abgeleitet (`akte/actions.ts`,
          Ampel-Sync), die Betreuer eintragen, oder von Betreuern gesetzt (`hub/actions.ts`). Prüfbar:
          kein Schreibpfad auf `profiles.injury_status`, `injuries.status`, `group_members`,
          `staff_teams` oder Kader, dessen Wert allein aus einer Berechnung stammt.
Scope:    Die App zeigt Hinweise; Betreuer entscheiden. Ob eine menschliche Entscheidung auf Grundlage der
          Hinweise eine Folgenabschätzung verlangt, ist DSGVO-A35-04, nicht dieser Eintrag.
Flips-on: Eine Funktion, die aus einer Berechnung ohne Betreuerhandlung Einsatzfähigkeit, Aufstellung,
          Trainingssperre oder Belastungsvorgaben verbindlich setzt.

### DSGVO-A22-02
Class:    excluded
Demands:  Wie DSGVO-A22-01; ohne Entscheidung nach Abs. 1 braucht es keine Schutzmaßnahmen nach Abs. 3.
Scope:    Hängt an DSGVO-A22-01.
Flips-on: Wie DSGVO-A22-01.

### DSGVO-A22-03
Class:    excluded
Demands:  Wie DSGVO-A22-01; keine Entscheidung nach Abs. 2 beruht auf Gesundheitsdaten.
Scope:    Hängt an DSGVO-A22-01. Würde sie kippen, wären Gesundheitsdaten (Befinden, Zyklus, Akte)
          betroffen und Abs. 4 sofort einschlägig.
Flips-on: Wie DSGVO-A22-01.

### DSGVO-A07-01
Class:    binding
Demands:  Wo die App auf Einwilligung baut, ist je Person und Zweck nachweisbar, welcher Text in welcher
          Fassung wann von wem angenommen wurde. Für die VBG-Weitergabe: `vbg_consents` mit `text_id`
          (Fassung aus `vbg_consent_texts`), `purposes`, `granted_at`, `signer_name`,
          `signer_relation`, bei Minderjährigen `guardian2_*`/`minor_cosign_*`. Für die Zustimmung auf
          `/consent` (dort §4: anonymisierte Statistik, als Einwilligung formuliert) gibt es nur
          `profiles.consent_accepted_at`, einen Zeitpunkt ohne Fassung und ohne Zweck. Prüfbar: Lässt
          sich für jeden Einwilligungsweg der angenommene Wortlaut zu einem vergangenen Datum
          rekonstruieren?
Scope:    Die App verarbeitet laut Code heute auf Einwilligung: Der VBG-Export lässt Athleten ohne
          erteilte Einwilligung aus (`vbg_export_log.excluded_count`). Ob er im echten Betrieb benutzt
          wird, ist eine Vermutung, die kein Agent prüfen kann; diese Abfrage bestätigt oder widerlegt
          sie: `select count(*) from public.vbg_export_log;`. Ob Einwilligung für die übrigen
          Gesundheitsdaten die Grundlage ist, ist Frage 02; die Altfassung hielt die ganze Zeile deshalb
          für ungeklärt, für den VBG-Weg ist der Auslöser aber schon erfüllt. `consent_records` (0077)
          dient der Zustimmung von Physios (`physio-v1`), nicht der der Athleten.
Flips-on: Antwort auf Frage 02 (Befund A1 im VBG-Prüfbericht), dass die VBG-Weitergabe auf einer anderen
          Grundlage steht: dann trifft der Eintrag nur noch Wege, die weiter auf Einwilligung bauen.

### DSGVO-A07-02
Class:    binding
Demands:  Eine Einwilligung, die in einer Erklärung mit anderen Inhalten steht, ist klar davon abgesetzt:
          Auf `/consent` stehen heute Nutzungsbedingungen, Haftungsausschluss, Freistellung und die
          Einwilligung in die anonymisierte Statistik (§4) unter einem einzigen Haken; die Einwilligung
          braucht einen eigenen, abgesetzten Haken in klarer Sprache. Für den VBG-Weg ist die
          Einwilligung ein eigener Ablauf (`/einwilligung/[token]`). Prüfbar: Kann man der Statistik
          nicht zustimmen und die App trotzdem nutzen?
Scope:    Der Auslöser (Einwilligung in einer Erklärung mit anderen Inhalten) ist auf `/consent` heute
          erfüllt, soweit §4 eine Einwilligung ist, wie er formuliert ist. Befund E des VBG-Prüfberichts
          empfiehlt dieselbe Prüfung.
Flips-on: Neufassung von `/consent`, die §4 entfernt oder nicht mehr als Einwilligung formuliert.

### DSGVO-A07-03
Class:    binding
Demands:  Jede Einwilligung ist widerrufbar, der Widerruf wird mit Zeitpunkt gespeichert, und nach ihm
          nimmt die App für den Zweck nichts mehr an und gibt nichts mehr weiter. VBG:
          `vbg_consents.status = 'revoked'`, `revoked_at`, `revoked_by`; ein Export nach dem Widerruf
          enthält die Person nicht mehr. Für `/consent` §4 gibt es heute keinen Widerrufsweg und kein
          Widerrufsfeld. Prüfbar: je Einwilligungsweg ein gespeicherter Widerruf, und kein Export oder
          Schreibpfad nach ihm.
Scope:    Wie DSGVO-A07-01: Der VBG-Weg erfüllt den Auslöser heute. Die Zyklus-Freigaben
          (`cycle_access_grants`, widerrufen über `setCycleAccess`, protokolliert in `cycle_access_log`)
          sind eine Freigabe der Athletin; ob sie rechtlich eine Einwilligung sind, hängt an Frage 08.
Flips-on: Antwort auf Frage 02, dass die VBG-Weitergabe nicht auf Einwilligung steht.

### DSGVO-A07-04
Class:    binding
Demands:  Vor der Einwilligung wird die Person über das Widerrufsrecht informiert: im VBG-Text (Befund A3
          nennt den Hinweis als vorhanden) und auf `/consent`, bevor der Haken gesetzt wird.
Scope:    Wie DSGVO-A07-01; der Auslöser ist für den VBG-Weg erfüllt.
Flips-on: Antwort auf Frage 02, dass keine Verarbeitung der App mehr auf Einwilligung steht.

### DSGVO-A07-05
Class:    binding
Demands:  Der Widerruf ist so leicht wie die Erteilung: Für die VBG-Einwilligung wirkt der Widerruf über
          `/widerruf/[token]` (`vbg_consents.revoke_token`) ohne Login und ohne Umweg über den Verein,
          derselbe Weg wie die Erteilung über `/einwilligung/[token]`. Für jede andere Einwilligung in
          der App gilt dasselbe: ein Weg in der App, nicht über Mail oder Trainer. Prüfbar: Anzahl der
          Schritte Erteilung gegen Widerruf je Weg.
Scope:    Befund A2 des VBG-Prüfberichts war genau diese Lücke und ist nach dem Bericht behoben. Für
          `/consent` §4 gibt es nur „Ablehnen & abmelden", keinen Widerruf.
Flips-on: Antwort auf Frage 02, dass die VBG-Weitergabe nicht auf Einwilligung steht.

### DSGVO-A07-06
Class:    binding
Demands:  Ist eine Funktion an eine Einwilligung in eine Verarbeitung geknüpft, die sie nicht braucht,
          ist festgehalten, warum die Einwilligung trotzdem freiwillig ist (Frage 05; bei angestellten
          Spielern auch Frage 03). Heute ist das der Fall: Der Zugang zur ganzen App (`lib/auth.ts`,
          `src/app/page.tsx`: ohne `profiles.consent_accepted_at` Umleitung auf `/consent`, für Physios
          auf `/consent/physio`) hängt für jede Rolle außer `physio` an
          einem Haken, der die Einwilligung in die anonymisierte Statistik (§4) mit
          Nutzungsbedingungen und Haftungsausschluss bündelt. `vbg_consents` lesen der VBG-Bereich
          (`admin/progress/vbg/*`), der Beleg (`/einwilligung/[token]/beleg`) und die Kurzakte
          (`lib/briefing/load.ts`, zeigt den Stand); keiner sperrt damit eine Funktion außerhalb des
          VBG-Exports. Prüfbar: Ist für jede Lesestelle von `consent_accepted_at` oder `vbg_consents`,
          die eine Funktion sperrt, festgehalten, ob die Funktion die Daten braucht, und wenn nicht,
          warum die Einwilligung trotzdem freiwillig ist?
Scope:    Art. 7 Abs. 4 ist eine Abwägungsregel („utmost account shall be taken"), kein Verbot. Ob der
          gebündelte Haken auf `/consent` die Einwilligung unwirksam macht, ist Frage 05, bei
          angestellten Spielern auch Frage 03 (Tatsache und Freiwilligkeit); diese Zeile entscheidet
          das nicht. `binding`, weil der Auslöser laut Code erfüllt ist (Verarbeitung auf
          Einwilligung, DSGVO-A07-01) und die Abwägung heute zu dokumentieren ist.
Flips-on: Antwort auf Frage 02, dass keine Verarbeitung der App mehr auf Einwilligung steht.

### DSGVO-A08-01
Class:    undetermined
Demands:  Steht eine Verarbeitung der App auf Art. 6 Abs. 1 lit. a und wird die App Athleten unter 16
          Jahren direkt angeboten: Für diese Athleten (Alter aus `profiles.birthdate` am Tag der
          Einwilligung) liegt die Zustimmung eines Sorgeberechtigten vor, bevor die App die darauf
          gestützten Daten annimmt. Heute bestätigt `/consent` nur per Selbstauskunft im Kleingedruckten
          „die Einwilligung deiner/deines Erziehungsberechtigten"; der VBG-Weg verlangt Sorgeberechtigte
          (`vbg_consents.scope = 'guardian'`, `guardian2_*`, `sole_custody`). `profiles.birthdate` ist
          optional (0010).
Scope:    Athleten nutzen die App selbst, darunter U19 und jünger. Verarbeitung auf Art. 6 Abs. 1 lit. a
          gibt es laut Code heute (DSGVO-A06-01: VBG-Weitergabe; ob die Statistik aus
          `/consent` §4 stattfindet und der Text als Einwilligung trägt, ist Frage 17); offen
          ist, ob die App Athleten unter 16 im Sinne des Zitats „directly" angeboten wird und wie weit
          die Prüfung der Zustimmung gehen muss: Frage 04.
Flips-on: n/a
Settled-by: Frage 04 (ledger.md)

### DSGVO-A08-02
Class:    undetermined
Demands:  Gilt DSGVO-A08-01: Die App unternimmt nachweisbare Anstrengungen zu prüfen, dass die Zustimmung
          wirklich vom Sorgeberechtigten kommt, mindestens Name, Beziehung und Zeitpunkt je
          Sorgeberechtigtem wie in `vbg_consents.signer_name`/`signer_relation`/`guardian2_*`. Eine
          Selbstauskunft des Kindes (Kleingedrucktes auf `/consent`) genügt dafür nicht.
Scope:    Wie weit die Prüfung gehen muss, ist Teil von Frage 04; Befund B4 des VBG-Prüfberichts
          (keine Identitätsprüfung) ist dieselbe Frage für den VBG-Weg.
Flips-on: n/a
Settled-by: Frage 04 (ledger.md)

### DSGVO-A10-01
Class:    excluded
Demands:  Die App verarbeitet keine Daten über strafrechtliche Verurteilungen und Straftaten: keine Tabelle
          oder Spalte dafür. Prüfbar: `pruefe.mjs` oder ein Blick in die Deklaration zeigt keine solche
          Spalte; Freitextfelder (`injuries.diagnosis`, `vbg_note`, `hub_notes`) sind nicht dafür gedacht.
Scope:    Vereinssport und Training; Sperren durch Sportgerichte oder Dopingverfahren werden nicht erfasst.
Flips-on: Eine Spalte oder Funktion für Sperren, Dopingverstöße oder Vorfälle mit strafrechtlichem Bezug.

### DSGVO-A10-02
Class:    excluded
Demands:  Wie DSGVO-A10-01; die App führt kein Register von Verurteilungen.
Scope:    Hängt an DSGVO-A10-01.
Flips-on: Wie DSGVO-A10-01.

### DSGVO-A11-01
Class:    excluded
Demands:  Jede Zeile mit personenbezogenen Daten in der App hängt an einem `profiles.id`; der
          Verantwortliche kann die Person immer identifizieren. Prüfbar: keine Tabelle mit Personendaten
          ohne Bezug auf `profiles`.
Scope:    Der VBG-Export ist pseudonymisiert (`profiles.vbg_code`), aber der Schlüssel liegt in der App.
          Anonymisierte Statistik ist keine personenbezogene Verarbeitung.
Flips-on: Eine Verarbeitung, bei der der Verantwortliche die Person nicht mehr zuordnen kann (etwa
          pseudonymisierte Daten ohne Schlüssel bei athlenergy).

### DSGVO-A24-01
Class:    binding
Demands:  Der Verantwortliche hat technische und organisatorische Maßnahmen und kann sie belegen: die
          Kontrollen aus DSGVO-A05-06 und DSGVO-A32-* mit ihren Probeläufen und Ergebnissen, das
          Verzeichnis (DSGVO-A30-01), die Verträge (DSGVO-A28-03). Prüfbar: Liegt zu jeder Maßnahme ein
          datierter Beleg außerhalb der Erinnerung vor?
Scope:    Wer Verantwortlicher ist, ist Frage 01; die technischen Belege entstehen im App-Repo und im
          Records-Repo.
Flips-on: Antwort auf Frage 01 (athlenergy Auftragsverarbeiter): athlenergy liefert dem Verein die Belege.

### DSGVO-A24-02
Class:    binding
Demands:  Die Maßnahmen werden überprüft und angepasst: vor jedem großen Update (`docs/grosses-update.md`)
          laufen `scripts/datenschutz/pruefe.mjs`, `scripts/sicherheit/angriffe.mjs` und
          `compliance-pack verify`, und jede neue Gesundheitstabelle wird mit RLS und Deklaration
          angelegt (Skill `datenschutz`).
Scope:    Deckt sich mit DSGVO-A32-05.
Flips-on: n/a

### DSGVO-A24-03
Class:    binding
Demands:  Es gibt schriftliche Datenschutzvorgaben des Verantwortlichen, die die Arbeit an der App binden:
          Skill `datenschutz`, die Deklaration und dieser Ordner (`applicability/`, `ledger.md`) gelten
          als solche für die Technik; für Vereinsseite (wer Daten eingibt, wer exportiert) braucht es
          eigene.
Scope:    „Where proportionate": bei Gesundheitsdaten Minderjähriger angemessen. Für den Verein ist es
          Frage 01.
Flips-on: n/a

### DSGVO-A25-01
Class:    binding
Demands:  Datenschutz ist in die Verarbeitung eingebaut, schon bei der Planung: Jede neue Tabelle mit
          Personendaten hat ab ihrer Migration `enable row level security` und Policies über die Helfer
          (DSGVO-A05-06); Pseudonymisierung, wo Daten die App verlassen (`profiles.vbg_code` im
          VBG-Export); Zyklus-Einzelheiten nur über Freigabe (`cycle_can_see`). Prüfbar: Hat jede
          Tabelle in `public` `relrowsecurity = true`, und schlägt ein Werkzeug an, wenn eine neue
          Tabelle ohne RLS entsteht? Heute prüft das keines für alle Tabellen:
          `scripts/test-migrations.mjs` prüft Klammern, `grant` und `security definer`,
          `scripts/sicherheit/angriffe.mjs` greift ausgewählte Tabellen an, `pruefe.mjs` (Q1) liest
          RLS nur für die deklarierten Tabellen. Das ist eine Lücke.
Scope:    Gilt für jede Migration ab heute; eine nachträglich angehängte Regel genügt nicht.
Flips-on: n/a

### DSGVO-A25-02
Class:    binding
Demands:  Voreinstellung so wenig wie nötig: Ein Betreuer sieht ohne Freigabe der Athletin keine
          Zyklus-Einzelheiten (`cycle_can_see` über `cycle_access_grants`); neue Mannschaften stehen beim
          Monitoring auf AUS (0136); GPS-Werte sieht der Athlet nur, wenn
          `monitoring_config.athlete_gps_visible` eingeschaltet ist (0147, Standard aus). Die
          Zyklus-Ampel in der Akte ist ohne Freigabe sichtbar (`getStaffCycleFlag`, ARCHITEKTUR
          „Zwei Orte, zwei Regeln"). Prüfbar: Für jede neue Zeile in `staff_teams`, `teams`,
          `monitoring_config` sind die Standardwerte die engsten.
Scope:    Privacy by Default. Ob die Ampel ohne Freigabe zu viel ist, ist Frage 08 und wird hier nicht
          entschieden.
Flips-on: n/a

### DSGVO-A25-03
Class:    binding
Demands:  Ohne Anmeldung, nur mit dem öffentlichen Schlüssel der App (Rolle `anon`), ist keine Zeile mit
          personenbezogenen Daten lesbar; die öffentlichen Token-Seiten (`/einwilligung/[token]`,
          `/widerruf/[token]`, `/einwilligung/[token]/beleg`) zeigen nur die Daten der einen
          Einwilligung, zu der der Token gehört. Freundschaften (`friendships`, `are_friends`) öffnen
          Daten nur gegenüber bestätigten Personen, nie einer unbestimmten Zahl. Prüfbar: Probe als
          `anon` über alle Tabellen und Funktionen.
Scope:    Der öffentliche Schlüssel steckt in jedem Browser; er ist kein Geheimnis. Befund C4 (Token in
          der URL) betrifft dieselbe Grenze.
Flips-on: n/a

### DSGVO-A26-01
Class:    undetermined
Demands:  Bestimmen Verein und athlenergy Zwecke und Mittel gemeinsam: Es gibt eine Vereinbarung, die
          festlegt, wer welche Pflicht erfüllt, insbesondere die Rechte der Person (Art. 15–22) und die
          Information (Art. 13, 14).
Scope:    `/consent` §4 lässt den „Betreiber" eigene Zwecke verfolgen (Statistik, Benchmarks), der Verein
          bestimmt die Trainingssteuerung; das spricht für eine Prüfung. Entschieden wird es mit Frage 01.
Flips-on: n/a
Settled-by: Frage 01 (ledger.md)

### DSGVO-A26-02
Class:    undetermined
Demands:  Gibt es gemeinsame Verantwortung: Die Vereinbarung bildet die tatsächlichen Rollen ab (wer
          Daten eingibt, wer die App betreibt, wer exportiert).
Scope:    Wie DSGVO-A26-01.
Flips-on: n/a
Settled-by: Frage 01 (ledger.md)

### DSGVO-A26-03
Class:    undetermined
Demands:  Gibt es gemeinsame Verantwortung: Das Wesentliche der Vereinbarung ist für Athleten in der App
          erreichbar, neben der Information nach Art. 13.
Scope:    Wie DSGVO-A26-01.
Flips-on: n/a
Settled-by: Frage 01 (ledger.md)

### DSGVO-A26-04
Class:    undetermined
Demands:  Gibt es gemeinsame Verantwortung: Eine Anfrage an einen der Verantwortlichen wird bearbeitet,
          gleich an wen sie geht; der Weg aus DSGVO-A12-02 führt zu beiden.
Scope:    Wie DSGVO-A26-01.
Flips-on: n/a
Settled-by: Frage 01 (ledger.md)

### DSGVO-A28-01
Class:    binding
Demands:  Der Verantwortliche setzt nur Auftragsverarbeiter mit ausreichenden Garantien ein: Für Supabase,
          Vercel und jeden weiteren Dienst mit Personendaten liegen die Garantien vor (Vertrag,
          Sicherheitsnachweise) und sind mit Datum festgehalten.
Scope:    Bei jeder Antwort auf Frage 01 gibt es mindestens einen Auftragsverarbeiter (das Hosting).
Flips-on: Antwort auf Frage 01 (athlenergy Auftragsverarbeiter): Der Verein prüft athlenergy, athlenergy
          prüft Supabase und Vercel als Unterauftragsverarbeiter.

### DSGVO-A28-02
Class:    undetermined
Demands:  Ist athlenergy Auftragsverarbeiter der Vereine: Supabase, Vercel und jeder weitere Dienst werden
          nur mit Genehmigung des Vereins eingesetzt, und der Verein erfährt vorher von jedem neuen.
Scope:    Hängt an Frage 01.
Flips-on: n/a
Settled-by: Frage 01 (ledger.md)

### DSGVO-A28-03
Class:    binding
Demands:  Mit jedem Auftragsverarbeiter besteht ein Vertrag nach Art. 28 Abs. 3: mindestens Supabase
          (Datenbank, Auth) und Vercel (Hosting, Logs), dazu jeder weitere Dienst, der personenbezogene
          Daten sieht. Die Liste der Auftragsverarbeiter steht für den VBG-Text in
          `vbg_controller_settings.processors`; dieselbe Liste muss es für die App insgesamt geben.
          Prüfbar: je Dienst ein Vertrag mit Datum.
Scope:    Dokument, nicht Code. Mindestens ein Auftragsverarbeiter (das Hosting) besteht bei jeder Antwort
          auf Frage 01.
Flips-on: Antwort auf Frage 01, dass athlenergy Auftragsverarbeiter der Vereine ist: dann braucht es
          zusätzlich je Verein einen Vertrag zwischen Verein und athlenergy.

### DSGVO-A28-04
Class:    binding
Demands:  Der Vertrag mit jedem Auftragsverarbeiter (DSGVO-A28-03) verpflichtet ihn, nur auf dokumentierte
          Weisung zu verarbeiten, auch bei Übermittlungen in Drittländer.
Scope:    Vertragsinhalt; trifft athlenergy selbst, wenn es Auftragsverarbeiter ist (Frage 01).
Flips-on: Antwort auf Frage 01 (athlenergy Auftragsverarbeiter): athlenergy verarbeitet nur auf Weisung
          des Vereins; eigene Zwecke wie die Statistik aus §4 wären dann ausgeschlossen (DSGVO-A28-16).

### DSGVO-A28-05
Class:    binding
Demands:  Der Vertrag mit jedem Auftragsverarbeiter sichert, dass die bei ihm befugten Personen zur
          Vertraulichkeit verpflichtet sind.
Scope:    Vertragsinhalt.
Flips-on: Antwort auf Frage 01 (athlenergy Auftragsverarbeiter): Auch wer bei athlenergy Zugang zur
          echten Datenbank hat, ist schriftlich verpflichtet.

### DSGVO-A28-06
Class:    binding
Demands:  Der Vertrag verpflichtet jeden Auftragsverarbeiter zu den Maßnahmen nach Art. 32.
Scope:    Vertragsinhalt; trifft die Maßnahmen von athlenergy selbst, wenn es Auftragsverarbeiter ist.
Flips-on: Antwort auf Frage 01 (athlenergy Auftragsverarbeiter).

### DSGVO-A28-07
Class:    binding
Demands:  Der Vertrag bindet den Einsatz weiterer Auftragsverarbeiter an Art. 28 Abs. 2 und 4.
Scope:    Vertragsinhalt.
Flips-on: n/a

### DSGVO-A28-08
Class:    binding
Demands:  Der Vertrag verpflichtet den Auftragsverarbeiter, bei Anfragen der Person zu helfen. Technisch:
          Die Katalogabfrage und der Export aus DSGVO-A15-11 lassen sich vom Auftragsverarbeiter für den
          Verantwortlichen ausführen.
Scope:    Für Supabase Vertragsinhalt; für athlenergy, falls Auftragsverarbeiter, ein Werkzeug.
Flips-on: Antwort auf Frage 01 (athlenergy Auftragsverarbeiter).

### DSGVO-A28-09
Class:    binding
Demands:  Der Vertrag verpflichtet den Auftragsverarbeiter, bei Art. 32 bis 36 zu helfen: Meldung von
          Pannen, Unterlagen für eine Folgenabschätzung.
Scope:    Vertragsinhalt.
Flips-on: Antwort auf Frage 01 (athlenergy Auftragsverarbeiter).

### DSGVO-A28-10
Class:    binding
Demands:  Der Vertrag regelt Löschung oder Rückgabe am Ende des Auftrags. Mit Supabase und Vercel: Löschung
          der Projektdaten bei Kündigung.
Scope:    Vertragsinhalt. `vereinLoeschen` (`lib/staff/loeschen`) löscht heute einen Verein ohne seine
          Konten („Verein löscht nie Konten", ARCHITEKTUR).
Flips-on: Antwort auf Frage 01 (athlenergy Auftragsverarbeiter): Es braucht je Verein einen Weg, alle
          Daten des Vereins zurückzugeben und zu löschen, Konten eingeschlossen.

### DSGVO-A28-11
Class:    binding
Demands:  Der Vertrag verpflichtet den Auftragsverarbeiter, alle Nachweise zu liefern und Prüfungen zu
          ermöglichen.
Scope:    Vertragsinhalt.
Flips-on: Antwort auf Frage 01 (athlenergy Auftragsverarbeiter): athlenergy liefert dem Verein Proben,
          Protokolle und diese Anwendbarkeit.

### DSGVO-A28-12
Class:    binding
Demands:  Der Auftragsverarbeiter meldet, wenn eine Weisung gegen Datenschutzrecht verstößt; der Vertrag
          sieht das vor.
Scope:    Vertragsinhalt.
Flips-on: Antwort auf Frage 01 (athlenergy Auftragsverarbeiter).

### DSGVO-A28-13
Class:    undetermined
Demands:  Ist athlenergy Auftragsverarbeiter: Die Verträge mit Supabase und Vercel als
          Unterauftragsverarbeiter enthalten dieselben Pflichten wie der Vertrag mit dem Verein.
Scope:    Hängt an Frage 01.
Flips-on: n/a
Settled-by: Frage 01 (ledger.md)

### DSGVO-A28-14
Class:    undetermined
Demands:  Ist athlenergy Auftragsverarbeiter: athlenergy haftet gegenüber dem Verein für Supabase und
          Vercel; das steht im Vertrag mit dem Verein.
Scope:    Hängt an Frage 01.
Flips-on: n/a
Settled-by: Frage 01 (ledger.md)

### DSGVO-A28-15
Class:    binding
Demands:  Jeder Vertrag nach Art. 28 liegt schriftlich oder elektronisch vor und ist auffindbar (Ablage mit
          Datum).
Scope:    Gilt für die Verträge aus DSGVO-A28-03.
Flips-on: n/a

### DSGVO-A28-16
Class:    undetermined
Demands:  Ist athlenergy Auftragsverarbeiter: athlenergy bestimmt keine eigenen Zwecke. Die Statistik und
          Benchmarks aus `/consent` §4 „durch den Betreiber" wären ein eigener Zweck und machten
          athlenergy dafür zum Verantwortlichen.
Scope:    Hängt an Frage 01 und daran, ob die Statistik stattfindet (Frage 17).
Flips-on: n/a
Settled-by: Fragen 01 und 17 (ledger.md)

### DSGVO-A29-01
Class:    binding
Demands:  Wer unter der Aufsicht des Verantwortlichen Zugang zu Daten hat, verarbeitet sie nur auf seine
          Weisung: Betreuer (`trainer`, `athletic_trainer`, `physio`) und Admins haben schriftliche
          Vorgaben, wozu sie Daten nutzen; die Rechte in der App (Rollen, `staff_teams`, `staff_clubs`)
          begrenzen den Zugang auf ihre Mannschaften.
Scope:    Die App kann Weisungen nicht erzwingen, nur den Zugang begrenzen; die Weisung ist Sache des
          Verantwortlichen (Frage 01).
Flips-on: n/a

### DSGVO-A30-01
Class:    binding
Demands:  Es gibt ein Verzeichnis der Verarbeitungstätigkeiten, das je Verarbeitung (Training, Monitoring,
          Zyklus, Verletzungsakte und Physio, VBG-Weitergabe, Berichte, anonymisierte Statistik) die
          Angaben nach Art. 30 Abs. 1 lit. a bis g enthält.
Scope:    Gesundheitsdaten werden regelmäßig verarbeitet; wer es führt (Verein oder athlenergy), hängt an
          Frage 01.
Flips-on: Antwort auf Frage 01 (athlenergy Auftragsverarbeiter): athlenergy führt das Verzeichnis nach
          Art. 30 Abs. 2 (DSGVO-A30-09), der Verein das nach Abs. 1.

### DSGVO-A30-02
Class:    binding
Demands:  Das Verzeichnis nennt Name und Kontakt des Verantwortlichen, gegebenenfalls des gemeinsam
          Verantwortlichen und der Datenschutzbeauftragten.
Scope:    Wer das ist, ist Frage 01 (Verantwortlicher) und Frage 11 (Beauftragte); dass sie genannt
          werden, nicht.
Flips-on: n/a

### DSGVO-A30-03
Class:    binding
Demands:  Das Verzeichnis nennt je Verarbeitung den Zweck (Liste aus DSGVO-A30-01).
Scope:    Deckt sich mit der Information nach Art. 13.
Flips-on: n/a

### DSGVO-A30-04
Class:    binding
Demands:  Das Verzeichnis nennt die Kategorien betroffener Personen (Athleten, darunter Minderjährige;
          Betreuer; Sorgeberechtigte im VBG-Weg mit `signer_name`, `guardian2_name`) und die
          Datenkategorien (Deklaration `gesundheitsdaten.md` als Grundlage).
Scope:    Sorgeberechtigte sind eigene Betroffene, weil ihre Namen gespeichert werden.
Flips-on: n/a

### DSGVO-A30-05
Class:    binding
Demands:  Das Verzeichnis nennt die Empfängerkategorien: VBG, Auftragsverarbeiter, Betreuer, Freunde,
          Empfänger von Berichten, wie DSGVO-A13-05.
Scope:    Gilt immer.
Flips-on: n/a

### DSGVO-A30-06
Class:    undetermined
Demands:  Gehen Daten in ein Drittland: Das Verzeichnis nennt Land und Garantien.
Scope:    Hängt an Frage 12.
Flips-on: n/a
Settled-by: Frage 12 (ledger.md)

### DSGVO-A30-07
Class:    binding
Demands:  Das Verzeichnis nennt je Datenkategorie die vorgesehene Löschfrist, gleich DSGVO-A05-05.
Scope:    Längen: Frage 13; „where possible" entbindet nicht davon, die Frage zu stellen.
Flips-on: n/a

### DSGVO-A30-08
Class:    binding
Demands:  Das Verzeichnis beschreibt die Maßnahmen nach Art. 32 allgemein: RLS je Rolle und Mannschaft,
          Freigaben für Zyklusdaten, Protokolle, Pseudonymisierung im VBG-Export, Proben vor dem großen
          Update.
Scope:    Kann auf DSGVO-A32-* verweisen.
Flips-on: n/a

### DSGVO-A30-09
Class:    undetermined
Demands:  Ist athlenergy Auftragsverarbeiter: athlenergy führt ein Verzeichnis aller Kategorien von
          Verarbeitungen im Auftrag der Vereine.
Scope:    Hängt an Frage 01.
Flips-on: n/a
Settled-by: Frage 01 (ledger.md)

### DSGVO-A30-10
Class:    undetermined
Demands:  Ist athlenergy Auftragsverarbeiter: Das Verzeichnis nennt athlenergy, jeden Verein als
          Verantwortlichen und gegebenenfalls Beauftragte.
Scope:    Hängt an Frage 01.
Flips-on: n/a
Settled-by: Frage 01 (ledger.md)

### DSGVO-A30-11
Class:    undetermined
Demands:  Ist athlenergy Auftragsverarbeiter: Das Verzeichnis nennt die Kategorien der Verarbeitung je
          Verein.
Scope:    Hängt an Frage 01.
Flips-on: n/a
Settled-by: Frage 01 (ledger.md)

### DSGVO-A30-12
Class:    undetermined
Demands:  Ist athlenergy Auftragsverarbeiter und gehen Daten in ein Drittland: Das Verzeichnis nennt Land
          und Garantien.
Scope:    Hängt an Frage 01 und an Frage 12.
Flips-on: n/a
Settled-by: Fragen 01 und 12 (ledger.md)

### DSGVO-A30-13
Class:    undetermined
Demands:  Ist athlenergy Auftragsverarbeiter: Das Verzeichnis beschreibt die Maßnahmen nach Art. 32
          allgemein, wie DSGVO-A30-08.
Scope:    Hängt an Frage 01.
Flips-on: n/a
Settled-by: Frage 01 (ledger.md)

### DSGVO-A30-14
Class:    binding
Demands:  Das Verzeichnis liegt schriftlich oder elektronisch vor, mit Datum der letzten Änderung.
Scope:    Gilt für jedes Verzeichnis aus DSGVO-A30-01 (und DSGVO-A30-09, falls es greift).
Flips-on: n/a

### DSGVO-A30-15
Class:    binding
Demands:  Das Verzeichnis lässt sich der Aufsichtsbehörde auf Anfrage vorlegen; es ist nicht nur im Kopf
          oder in diesem Records-Repo verteilt.
Scope:    Gilt immer.
Flips-on: n/a

### DSGVO-A31-01
Class:    binding
Demands:  Verantwortlicher und Auftragsverarbeiter arbeiten auf Anfrage mit der Aufsichtsbehörde zusammen:
          Es ist benannt, wer Anfragen entgegennimmt, und die Belege aus DSGVO-A24-01 sind lieferbar.
Scope:    Betrieb; wer, hängt an Frage 01.
Flips-on: n/a

### DSGVO-A32-01
Class:    binding
Demands:  Das Schutzniveau ist am Risiko ausgerichtet und die Abwägung ist festgehalten: Gesundheitsdaten
          Minderjähriger, mehrere Vereine in einer Datenbank, Zugriff vom Handy. Die Maßnahmen im Einzelnen
          sind DSGVO-A32-02 bis -07; dieser Eintrag verlangt, dass die Abwägung, warum sie genügen, an
          einer Stelle steht.
Scope:    Ohne Folgenabschätzung (DSGVO-A35-01, Frage 10) ist diese Abwägung der einzige Ort dafür.
Flips-on: n/a

### DSGVO-A32-02
Class:    binding
Demands:  Transport nur verschlüsselt (HTTPS bei Vercel, TLS bei Supabase); der VBG-Export ist
          pseudonymisiert (`lib/vbg/pseudonym`, `profiles.vbg_code`, 0125); Exporte, die die App
          verlassen (PDF, CSV, VBG-Datei), werden auf einem verschlüsselten Weg übermittelt. Ob die
          Datenbank im Ruhezustand verschlüsselt ist, ist eine Tatsache des Supabase-Tarifs und wird
          festgestellt und notiert.
Scope:    Befund B2 des VBG-Prüfberichts nennt den offenen Übermittlungsweg zur VBG
          (`vbg_controller_settings.transmission_route`).
Flips-on: n/a

### DSGVO-A32-03
Class:    binding
Demands:  Vertraulichkeit: wie DSGVO-A05-06, per Probe je Rolle belegt; dazu endet der Zugang mit der
          Zuordnung: Ein Betreuer, den ein Admin aus `staff_teams` oder `staff_clubs` entfernt, liest
          danach keine Daten dieser Mannschaft mehr, und ein Konto mit `profiles.active = false` liest
          nichts mehr (`lib/auth.ts` leitet in der App sofort um; ob ein noch gültiges Zugangstoken über
          PostgREST weiter liest, zeigt nur eine Probe). Integrität: Keine Rolle schreibt in
          Gesundheitstabellen von Athleten fremder Mannschaften, `anon` schreibt nirgends; belegt per
          Probe mit zurückgerolltem Schreibversuch (`scripts/sicherheit/angriffe.mjs`). Verfügbarkeit und
          Belastbarkeit: DSGVO-A32-04. Prüfbar per Probe auf dem lokalen Stack: Liest ein Betreuer nach
          dem Entfernen aus `staff_teams` noch Gesundheitsdaten dieser Mannschaft?
Scope:    Die Proben gegen den lokalen Stack sind der Beleg; das SQL zu lesen reicht nicht. Über die echte
          Datenbank sagen sie nur als Vermutung etwas.
Flips-on: n/a

### DSGVO-A32-04
Class:    binding
Demands:  Nach einem Ausfall sind die Daten wiederherstellbar: Es gibt Backups der echten Datenbank mit
          bekannter Frist, und eine Wiederherstellung wurde mindestens einmal ausprobiert, mit Datum.
Scope:    Backups hängen am Supabase-Tarif; ob es sie gibt, ist eine Tatsache, die HG feststellt, keine
          Rechtsfrage.
Flips-on: n/a

### DSGVO-A32-05
Class:    binding
Demands:  Die Schutzmaßnahmen werden regelmäßig geprüft: `scripts/sicherheit/angriffe.mjs` in CI (Job
          `datenbank`); `scripts/datenschutz/pruefe.mjs` und `compliance-pack verify` vor jedem großen
          Update, mit datiertem Ergebnis außerhalb des App-Repos. Jedes dieser Werkzeuge hat einen
          Selbsttest, der rot werden kann.
Scope:    Ein Prüfwerkzeug, das nicht scheitern kann, zählt nicht (Satz 4). Dass mit ath-pz7.4 keine
          Datenschutzprüfung mehr in CI läuft, nimmt HG an Gate B an oder nicht.
Flips-on: n/a

### DSGVO-A32-06
Class:    binding
Demands:  Bei der Bewertung des Schutzniveaus sind die Risiken benannt, die athlenergy konkret hat:
          unbefugtes Lesen über Mannschafts- und Vereinsgrenzen (RLS), Verlust (Backups, DSGVO-A32-04),
          Offenlegung durch Exporte (PDF, CSV, VBG-Datei), Offenlegung durch Token in URLs (Befund C4),
          Offenlegung in Protokollen und Fehlermeldungen (Vercel-Logs, `console.*` in Server-Code).
          Prüfbar: Gibt es zu jedem dieser Risiken eine benannte Maßnahme oder eine begründete Annahme?
Scope:    Die Liste ist der Ausgangspunkt, nicht abschließend. Zu den Exporten über viele Personen, laut
          Code: VBG-Datei (`admin/progress/vbg/export-actions.ts`, protokolliert als Zählung in
          `vbg_export_log`), ACWR-CSV (`admin/monitoring/export-actions.ts`), Team-Bericht
          (`admin/analyse/report-actions.ts`) und Fortschritts-Export
          (`admin/progress/export-actions.ts`) schreiben keine Protokollzeile. Ob ein Exportprotokoll
          die Maßnahme ist, entscheidet diese Zeile nicht; sie verlangt, dass das Risiko eine Antwort
          hat (aus BDSG-042-01 hierher verschoben, Durchgang 3).
Flips-on: n/a

### DSGVO-A32-07
Class:    binding
Demands:  Wer unter der Aufsicht des Verantwortlichen Zugang hat, verarbeitet nur auf Weisung, wie
          DSGVO-A29-01. Technisch: Der Service-Role-Schlüssel (`createAdminClient`) wird nur in
          Server-Aktionen benutzt, die vorher Rolle und Mannschaft prüfen; kein Agent und kein Betreuer
          sieht ihn.
Scope:    Server-Aktionen mit `createAdminClient` umgehen RLS; die Prüfung in der Aktion ist dann die
          einzige Sperre (Fehlerfamilie „Oberfläche mit Sperre verwechselt").
Flips-on: n/a

### DSGVO-A33-01
Class:    binding
Demands:  Es gibt einen schriftlichen Ablauf für Datenpannen: wer eine Panne bemerkt und an wen meldet,
          wer innerhalb von 72 Stunden die zuständige Aufsichtsbehörde benachrichtigt, und woher die
          Angaben nach Art. 33 Abs. 3 kommen (DSGVO-A33-04).
Scope:    Wer meldet, hängt an Frage 01; wie, an Frage 14.
Flips-on: Antwort auf Frage 01 (athlenergy Auftragsverarbeiter): athlenergy meldet dem Verein
          (DSGVO-A33-03), der Verein der Behörde.

### DSGVO-A33-02
Class:    binding
Demands:  Erfolgt die Meldung nach mehr als 72 Stunden, liegt die Begründung der Verzögerung bei; der Ablauf
          aus DSGVO-A33-01 sieht das vor.
Scope:    Betrieb.
Flips-on: n/a

### DSGVO-A33-03
Class:    binding
Demands:  Jeder Auftragsverarbeiter meldet dem Verantwortlichen eine Panne unverzüglich: Die Verträge mit
          Supabase und Vercel sehen das vor, und es ist bekannt, an wen deren Meldungen gehen.
Scope:    Vertragsinhalt.
Flips-on: Antwort auf Frage 01 (athlenergy Auftragsverarbeiter): athlenergy meldet dem Verein; der Ablauf
          aus DSGVO-A33-01 enthält diesen Schritt.

### DSGVO-A33-04
Class:    binding
Demands:  Bei einer Panne lassen sich Art und ungefähre Zahl der betroffenen Personen und Datensätze
          bestimmen: je Tabelle und Mannschaft zählbar, ohne Personendaten offenzulegen. Was die
          Protokolle dazu beitragen: `akte_access_log` zeigt, wer eine Akte auf einem protokollierten
          Weg geöffnet oder geändert hat (Akte-Seiten von Physio und Admin, Kurzakte,
          Schreibaktionen; nicht Startseiten, Auswertungen, Exporte, direkte Abfragen über
          PostgREST); `cycle_access_log` zeigt nur Freigaben und Entzüge, kein Lesen. Lesezugriffe auf
          Zyklusdaten protokolliert keine Tabelle; das ist eine Lücke. Für Zyklusdaten, für die Akte
          außerhalb der protokollierten Wege und für Tabellen ohne Protokoll ist der Umfang nur als
          Obergrenze bestimmbar (wer hätte lesen können), und das ist zu benennen.
Scope:    Die Zählung läuft gegen die echte Datenbank, also durch HG.
Flips-on: n/a

### DSGVO-A33-05
Class:    binding
Demands:  Die Meldung nennt die Datenschutzbeauftragte oder eine andere Anlaufstelle; diese Stelle ist
          vorab benannt.
Scope:    Eine Anlaufstelle braucht es auch ohne Beauftragte (Frage 11).
Flips-on: n/a

### DSGVO-A33-06
Class:    binding
Demands:  Die Meldung beschreibt die wahrscheinlichen Folgen; der Ablauf aus DSGVO-A33-01 nennt, welche
          Folgen bei Gesundheitsdaten Minderjähriger zu prüfen sind.
Scope:    Betrieb.
Flips-on: n/a

### DSGVO-A33-07
Class:    binding
Demands:  Die Meldung beschreibt ergriffene und geplante Maßnahmen. Technisch vorbereitet: Schlüssel
          lassen sich tauschen, betroffene Konten sperren (`profiles.active`, `toggleActive`),
          Passwörter zurücksetzen (`resetPassword`).
Scope:    Betrieb mit technischen Werkzeugen.
Flips-on: n/a

### DSGVO-A33-08
Class:    binding
Demands:  Jede Datenpanne wird dokumentiert (Fakten, Auswirkungen, Abhilfe), auch eine, die nicht gemeldet
          werden muss, an einem festen Ort außerhalb der Datenbank, die betroffen sein kann.
          `akte_access_log` hilft, den Umfang festzustellen, soweit der Weg protokolliert ist
          (DSGVO-A33-04); `cycle_access_log` hält nur Freigaben und Entzüge fest. Für Lesezugriffe auf
          Zyklusdaten und für Befinden, HRV, Reha und Diagnostik gibt es kein Zugriffsprotokoll; das ist
          eine Lücke.
Scope:    Gilt für den Verantwortlichen (Frage 01); die Dokumentation ist Betrieb, nicht Code.
Flips-on: n/a

### DSGVO-A34-01
Class:    binding
Demands:  Bei hohem Risiko werden die betroffenen Personen unverzüglich benachrichtigt: Es ist bekannt, wie
          sie erreichbar sind (für Minderjährige auch die Sorgeberechtigten), und der Ablauf aus
          DSGVO-A33-01 enthält den Schritt.
Scope:    Die App kennt nicht von jedem Athleten eine Mailadresse (Anmeldung über Benutzernamen); der Weg
          führt dann über den Verein.
Flips-on: n/a

### DSGVO-A34-02
Class:    binding
Demands:  Die Benachrichtigung beschreibt die Panne in klarer, einfacher Sprache und enthält die Angaben
          nach Art. 33 Abs. 3 lit. b bis d; eine Vorlage liegt vorab bereit.
Scope:    Betrieb.
Flips-on: n/a

### DSGVO-A34-03
Class:    binding
Demands:  Wäre die einzelne Benachrichtigung unverhältnismäßig, gibt es einen gleich wirksamen Weg: etwa
          ein Hinweis in der App beim nächsten Anmelden für alle Betroffenen.
Scope:    Betrieb mit einer möglichen technischen Stelle (Hinweis in der App).
Flips-on: n/a

### DSGVO-A35-01
Class:    undetermined
Demands:  Ist eine Datenschutz-Folgenabschätzung Pflicht, liegt sie vor dem nächsten großen Update vor und
          deckt die Verarbeitungen aus DSGVO-A30-01 ab.
Scope:    Gesundheitsdaten, Minderjährige und laufende Beobachtung (tägliches Befinden, ACWR, Zyklus)
          sprechen dafür; ob das Risiko „hoch" ist, ist Frage 10.
Flips-on: n/a
Settled-by: Frage 10 (ledger.md)

### DSGVO-A35-02
Class:    undetermined
Demands:  Ist eine Beauftragte benannt und eine Folgenabschätzung nötig: Ihr Rat ist eingeholt und in der
          Folgenabschätzung festgehalten.
Scope:    Hängt an Frage 11 und an Frage 10.
Flips-on: n/a
Settled-by: Fragen 10 und 11 (ledger.md)

### DSGVO-A35-03
Class:    undetermined
Demands:  Ob einer der Fälle in Abs. 3 vorliegt, ist festgestellt und begründet (lit. a: DSGVO-A35-04,
          lit. b: DSGVO-A35-05, lit. c: DSGVO-A35-06).
Scope:    Frage 10.
Flips-on: n/a
Settled-by: Frage 10 (ledger.md)

### DSGVO-A35-04
Class:    undetermined
Demands:  Ob die App eine systematische und umfassende Bewertung persönlicher Aspekte auf automatisierter
          Grundlage vornimmt, auf die Entscheidungen mit erheblicher Wirkung gestützt werden, ist
          festgestellt: Kandidaten sind ACWR-Zonen und Triage (`lib/heute`, `lib/analytics/triage`,
          `lib/monitoringMarkers`), Befindens-Bewertung und Zyklus-Ampel, auf die Betreuer Belastung,
          Aufstellung und Einsatz stützen.
Scope:    Anders als Art. 22 verlangt lit. a nicht, dass die Entscheidung allein automatisiert fällt; eine
          menschliche Entscheidung auf Grundlage der Bewertung reicht. Ob die Wirkung „erheblich" ist (bei
          Vertragsspielern etwa Einsatzzeiten), ist Frage 10.
Flips-on: n/a
Settled-by: Frage 10 (ledger.md)

### DSGVO-A35-05
Class:    undetermined
Demands:  Ob die Verarbeitung „umfangreich" ist, wird festgestellt und begründet: Zahl der Vereine,
          Mannschaften und Athleten, Datenarten (ohne Personendaten, als Zählung durch HG).
Scope:    „Large scale" ist im Zitat nicht beziffert; athlenergy kann mehrere Vereine in einer Datenbank
          tragen.
Flips-on: n/a
Settled-by: Frage 10 (ledger.md)

### DSGVO-A35-06
Class:    excluded
Demands:  Die App überwacht keine öffentlich zugänglichen Bereiche: keine Kamera, keine Ortung von
          Personen außerhalb ihres eigenen Trainings. GPS-Werte (`load_entries`) sind Werte je Athlet aus
          Trackern, die der Verein ausgibt, keine Überwachung eines Bereichs.
Scope:    Gilt, solange die App keine Video- oder Bereichsdaten verarbeitet.
Flips-on: Video- oder Kamerafunktionen, oder Ortung, die Personen außerhalb des eigenen Trainings erfasst.

### DSGVO-A35-07
Class:    undetermined
Demands:  Ist eine Folgenabschätzung nötig: Sie beschreibt die Verarbeitungen und Zwecke systematisch,
          gestützt auf das Verzeichnis (DSGVO-A30-01) und die Deklaration.
Scope:    Hängt an Frage 10.
Flips-on: n/a
Settled-by: Frage 10 (ledger.md)

### DSGVO-A35-08
Class:    undetermined
Demands:  Ist eine Folgenabschätzung nötig: Sie bewertet Notwendigkeit und Verhältnismäßigkeit je
          Verarbeitung, insbesondere der Zyklusdaten, der Akte für Nicht-Physios und der VBG-Weitergabe.
Scope:    Hängt an Frage 10.
Flips-on: n/a
Settled-by: Frage 10 (ledger.md)

### DSGVO-A35-09
Class:    undetermined
Demands:  Ist eine Folgenabschätzung nötig: Sie bewertet die Risiken, mindestens die aus DSGVO-A32-06.
Scope:    Hängt an Frage 10.
Flips-on: n/a
Settled-by: Frage 10 (ledger.md)

### DSGVO-A35-10
Class:    undetermined
Demands:  Ist eine Folgenabschätzung nötig: Sie nennt die Abhilfemaßnahmen und verweist auf ihre Belege
          (Proben, Protokolle, Verträge).
Scope:    Hängt an Frage 10.
Flips-on: n/a
Settled-by: Frage 10 (ledger.md)

### DSGVO-A35-11
Class:    undetermined
Demands:  Ist eine Folgenabschätzung nötig: Wo angemessen, sind Athleten oder ihre Vertreter (bei
          Minderjährigen Sorgeberechtigte, Mannschaftsrat) gehört worden, mit Datum.
Scope:    Hängt an Frage 10.
Flips-on: n/a
Settled-by: Frage 10 (ledger.md)

### DSGVO-A35-12
Class:    undetermined
Demands:  Ist eine Folgenabschätzung nötig: Ändert sich das Risiko (neue Gesundheitstabelle, neuer
          Empfänger, neue Rolle mit Zugriff), wird geprüft, ob sie noch stimmt; die Prüfung ist Teil der
          Vorbereitung des großen Updates (`docs/grosses-update.md`).
Scope:    Hängt an Frage 10.
Flips-on: n/a
Settled-by: Frage 10 (ledger.md)

### DSGVO-A36-01
Class:    conditional
Demands:  Ergibt die Folgenabschätzung ein hohes Restrisiko: Die Aufsichtsbehörde wird vor der
          Verarbeitung konsultiert, und die betroffene Verarbeitung startet nicht vorher (in der App: die
          Funktion bleibt hinter einem Schalter aus).
Scope:    Setzt eine Folgenabschätzung mit diesem Ergebnis voraus; ob sie nötig ist, ist Frage 10.
Flips-on: Eine Folgenabschätzung nach Art. 35 ergibt ein hohes Risiko, das die Maßnahmen nicht senken.

### DSGVO-A36-02
Class:    conditional
Demands:  Bei einer Konsultation erhält die Behörde die Angaben nach Abs. 3 lit. a bis f.
Scope:    Wie DSGVO-A36-01.
Flips-on: Wie DSGVO-A36-01.

### DSGVO-A36-03
Class:    conditional
Demands:  Bei einer Konsultation sind die Zuständigkeiten von Verantwortlichem, gemeinsam Verantwortlichen
          und Auftragsverarbeitern benannt (Frage 01 muss dann beantwortet sein).
Scope:    Wie DSGVO-A36-01.
Flips-on: Wie DSGVO-A36-01.

### DSGVO-A36-04
Class:    conditional
Demands:  Bei einer Konsultation sind Zwecke und Mittel der Verarbeitung beschrieben (aus DSGVO-A35-07).
Scope:    Wie DSGVO-A36-01.
Flips-on: Wie DSGVO-A36-01.

### DSGVO-A36-05
Class:    conditional
Demands:  Bei einer Konsultation sind Maßnahmen und Garantien beschrieben (aus DSGVO-A35-10).
Scope:    Wie DSGVO-A36-01.
Flips-on: Wie DSGVO-A36-01.

### DSGVO-A36-06
Class:    conditional
Demands:  Bei einer Konsultation ist gegebenenfalls der Kontakt der Beauftragten angegeben.
Scope:    Wie DSGVO-A36-01; ob es eine Beauftragte gibt, ist Frage 11.
Flips-on: Wie DSGVO-A36-01.

### DSGVO-A36-07
Class:    conditional
Demands:  Bei einer Konsultation liegt die Folgenabschätzung bei.
Scope:    Wie DSGVO-A36-01.
Flips-on: Wie DSGVO-A36-01.

### DSGVO-A36-08
Class:    conditional
Demands:  Bei einer Konsultation werden weitere verlangte Angaben geliefert; die Belege aus DSGVO-A24-01
          sind dafür abrufbar.
Scope:    Wie DSGVO-A36-01.
Flips-on: Wie DSGVO-A36-01.

### DSGVO-A37-01
Class:    excluded
Demands:  Kein Verantwortlicher oder Auftragsverarbeiter der App ist eine Behörde oder öffentliche Stelle.
          Prüfbar wie DSGVO-A06-05.
Scope:    Bei jeder Antwort auf Frage 01 ist der Verantwortliche privat.
Flips-on: Wie DSGVO-A06-05: eine öffentliche Stelle wird Verantwortlicher oder gemeinsam Verantwortlicher.

### DSGVO-A37-02
Class:    undetermined
Demands:  Ob die Kerntätigkeit des Verantwortlichen oder Auftragsverarbeiters in regelmäßiger und
          systematischer Überwachung in großem Umfang besteht, ist festgestellt: Die App beobachtet
          Athleten täglich (Befinden, RPE, GPS, Zyklus); ist sie die Kerntätigkeit von athlenergy und
          umfangreich, ist eine Beauftragte zu benennen.
Scope:    Für einen Sportverein ist Sport die Kerntätigkeit, für athlenergy die Verarbeitung selbst; wessen
          Kerntätigkeit zählt, hängt an Frage 01, der Umfang an Frage 10.
Flips-on: n/a
Settled-by: Fragen 01, 10 und 11 (ledger.md)

### DSGVO-A37-03
Class:    undetermined
Demands:  Ist eine Datenschutzbeauftragte zu benennen, ist sie benannt, und ihr Kontakt steht in der
          Information nach Art. 13 und in `vbg_controller_settings.dpo_contact`.
Scope:    Kerntätigkeit und Umfang sind die Kriterien; für einen Sportverein ist die Kerntätigkeit Sport,
          für athlenergy die Verarbeitung selbst. Wessen Kerntätigkeit zählt, hängt an Frage 01.
Flips-on: n/a
Settled-by: Fragen 01 und 11 (ledger.md)

### DSGVO-A37-04
Class:    undetermined
Demands:  Verlangt nationales Recht eine Beauftragte (BDSG-038-01, -038-02), oder wird sie freiwillig
          benannt: Sie ist benannt und ihr Kontakt veröffentlicht (DSGVO-A37-06).
Scope:    Ob eine Pflicht nach nationalem Recht besteht, hängt an Tatsachen des Vereins (Zahl der Personen,
          die regelmäßig Daten verarbeiten; Frage 11), an der Folgenabschätzung (Frage 10) und daran, ob
          anonymisierte Daten geschäftsmäßig übermittelt werden (Frage 17), wie in BDSG-038-02.
Flips-on: n/a
Settled-by: Fragen 10, 11 und 17 (ledger.md)

### DSGVO-A37-05
Class:    undetermined
Demands:  Ist eine Beauftragte benannt: Ihre Fachkunde im Datenschutz ist festgehalten.
Scope:    Ob es eine gibt, ist Frage 11; ein Verein kann schon eine haben.
Flips-on: n/a
Settled-by: Frage 11 (ledger.md)

### DSGVO-A37-06
Class:    undetermined
Demands:  Ist eine Beauftragte benannt: Ihr Kontakt ist veröffentlicht (Information nach Art. 13,
          `vbg_controller_settings.dpo_contact`) und der Aufsichtsbehörde gemeldet.
Scope:    Wie DSGVO-A37-05.
Flips-on: n/a
Settled-by: Frage 11 (ledger.md)

### DSGVO-A38-01
Class:    undetermined
Demands:  Ist eine Beauftragte benannt: Sie wird bei jeder Datenschutzfrage der App rechtzeitig
          einbezogen, etwa vor jeder neuen Gesundheitstabelle oder jedem neuen Empfänger, und das ist
          festgehalten (etwa in `ledger.md`).
Scope:    Wie DSGVO-A37-05.
Flips-on: n/a
Settled-by: Frage 11 (ledger.md)

### DSGVO-A38-02
Class:    undetermined
Demands:  Ist eine Beauftragte benannt: Sie hat Zugang zu den Unterlagen (dieser Ordner, Deklaration,
          Proben) und zu den Verarbeitungen.
Scope:    Wie DSGVO-A37-05.
Flips-on: n/a
Settled-by: Frage 11 (ledger.md)

### DSGVO-A38-03
Class:    undetermined
Demands:  Ist eine Beauftragte benannt: Sie erhält keine Weisungen zur Ausübung ihrer Aufgaben.
Scope:    Organisation des Verantwortlichen; wie DSGVO-A37-05.
Flips-on: n/a
Settled-by: Frage 11 (ledger.md)

### DSGVO-A38-04
Class:    undetermined
Demands:  Ist eine Beauftragte benannt: Sie wird wegen ihrer Aufgaben nicht abberufen oder benachteiligt.
Scope:    Organisation des Verantwortlichen; wie DSGVO-A37-05.
Flips-on: n/a
Settled-by: Frage 11 (ledger.md)

### DSGVO-A38-05
Class:    undetermined
Demands:  Ist eine Beauftragte benannt: Sie berichtet unmittelbar der höchsten Leitungsebene (Vorstand des
          Vereins bzw. Inhaber von athlenergy).
Scope:    Organisation des Verantwortlichen; wie DSGVO-A37-05.
Flips-on: n/a
Settled-by: Frage 11 (ledger.md)

### DSGVO-A38-06
Class:    undetermined
Demands:  Ist eine Beauftragte benannt: Sie ist zur Verschwiegenheit verpflichtet.
Scope:    Wie DSGVO-A37-05.
Flips-on: n/a
Settled-by: Frage 11 (ledger.md)

### DSGVO-A38-07
Class:    undetermined
Demands:  Ist eine Beauftragte benannt: Ihre anderen Aufgaben führen zu keinem Interessenkonflikt (etwa
          nicht zugleich Entwickler der App oder Athletiktrainer mit Zugriff auf die Akte).
Scope:    Wie DSGVO-A37-05.
Flips-on: n/a
Settled-by: Frage 11 (ledger.md)

### DSGVO-A39-01
Class:    undetermined
Demands:  Ist eine Beauftragte benannt: Sie unterrichtet und berät Verantwortlichen und Betreuer über ihre
          Pflichten.
Scope:    Wie DSGVO-A37-05.
Flips-on: n/a
Settled-by: Frage 11 (ledger.md)

### DSGVO-A39-02
Class:    undetermined
Demands:  Ist eine Beauftragte benannt: Sie überwacht die Einhaltung, einschließlich der Schulung der
          Betreuer, die Gesundheitsdaten sehen, und der Audits (`/team:compliance-audit`).
Scope:    Wie DSGVO-A37-05.
Flips-on: n/a
Settled-by: Frage 11 (ledger.md)

### DSGVO-A39-03
Class:    undetermined
Demands:  Ist eine Beauftragte benannt: Sie berät zur Folgenabschätzung und überwacht deren Durchführung.
Scope:    Hängt an Frage 11 und an Frage 10.
Flips-on: n/a
Settled-by: Fragen 10 und 11 (ledger.md)

### DSGVO-A39-04
Class:    undetermined
Demands:  Ist eine Beauftragte benannt: Sie arbeitet mit der Aufsichtsbehörde zusammen.
Scope:    Wie DSGVO-A37-05.
Flips-on: n/a
Settled-by: Frage 11 (ledger.md)

### DSGVO-A39-05
Class:    undetermined
Demands:  Ist eine Beauftragte benannt: Sie ist Anlaufstelle der Aufsichtsbehörde, auch bei einer
          Konsultation nach Art. 36.
Scope:    Wie DSGVO-A37-05.
Flips-on: n/a
Settled-by: Frage 11 (ledger.md)

### DSGVO-A39-06
Class:    undetermined
Demands:  Ist eine Beauftragte benannt: Sie richtet ihre Arbeit am Risiko aus, hier vor allem an
          Gesundheitsdaten Minderjähriger.
Scope:    Wie DSGVO-A37-05.
Flips-on: n/a
Settled-by: Frage 11 (ledger.md)

### DSGVO-A44-01
Class:    undetermined
Demands:  Gehen Daten in ein Drittland (Supabase oder Vercel mit Sitz, Region oder Unterauftragnehmern
          außerhalb der EU), ist jede Übermittlung durch Kapitel V gedeckt, auch Weiterübermittlungen.
          Festgestellt und notiert sind: Region des Supabase-Projekts, Region der Vercel-Funktionen und
          -Logs, die Unterauftragnehmer beider.
Scope:    Sitz, Region und Unterauftragnehmer der Anbieter stehen nirgends im Repo
          (`supabase/config.toml` gilt nur für den lokalen Stack). Das ist Frage 12.
Flips-on: n/a
Settled-by: Frage 12 (ledger.md)

### DSGVO-A44-02
Class:    undetermined
Demands:  Gibt es eine Übermittlung: Das Schutzniveau wird durch sie nicht untergraben; die Prüfung dazu ist
          festgehalten.
Scope:    Wie DSGVO-A44-01.
Flips-on: n/a
Settled-by: Frage 12 (ledger.md)

### DSGVO-A45-01
Class:    undetermined
Demands:  Stützt sich eine Übermittlung auf einen Angemessenheitsbeschluss: Der Beschluss und die
          Zertifizierung des Empfängers (soweit der Beschluss sie verlangt) sind benannt und mit Datum
          geprüft.
Scope:    Wie DSGVO-A44-01.
Flips-on: n/a
Settled-by: Frage 12 (ledger.md)

### DSGVO-A46-01
Class:    undetermined
Demands:  Gibt es keinen Angemessenheitsbeschluss: Die Übermittlung ist durch geeignete Garantien gedeckt,
          und die Person hat durchsetzbare Rechte; die Garantie ist je Anbieter benannt.
Scope:    Wie DSGVO-A44-01.
Flips-on: n/a
Settled-by: Frage 12 (ledger.md)

### DSGVO-A46-02
Class:    undetermined
Demands:  Stützt sich eine Übermittlung auf Standardvertragsklauseln: Sie sind Teil des Vertrags mit dem
          Anbieter (DSGVO-A28-03) und abgelegt.
Scope:    Wie DSGVO-A44-01.
Flips-on: n/a
Settled-by: Frage 12 (ledger.md)

### DSGVO-A48-01
Class:    conditional
Demands:  Verlangt ein Gericht oder eine Behörde eines Drittlands die Herausgabe von Daten: Sie wird nur auf
          Grundlage eines internationalen Abkommens oder eines anderen Grundes aus Kapitel V anerkannt;
          der Vertrag mit Supabase und Vercel regelt, dass der Anbieter solche Ersuchen meldet.
Scope:    Trifft athlenergy nur über Anbieter, die einem Drittlandsrecht unterliegen (Frage 12).
Flips-on: Ein Ersuchen eines Drittlandsgerichts oder einer Drittlandsbehörde geht beim Verantwortlichen
          oder einem Auftragsverarbeiter ein.

### DSGVO-A49-01
Class:    undetermined
Demands:  Stützt sich eine Übermittlung auf ausdrückliche Einwilligung nach Information über die Risiken:
          Die Einwilligung ist gespeichert wie DSGVO-A07-01 und nennt das Drittland und das Risiko.
Scope:    Ausnahmen nach Art. 49 kommen nur in Frage, wenn Art. 45 und 46 nicht tragen; das hängt an
          Frage 12.
Flips-on: n/a
Settled-by: Frage 12 (ledger.md)

### DSGVO-A49-02
Class:    undetermined
Demands:  Stützt sich eine Übermittlung auf einen Vertrag mit der Person: Die Notwendigkeit ist je
          Übermittlung begründet.
Scope:    Wie DSGVO-A49-01.
Flips-on: n/a
Settled-by: Frage 12 (ledger.md)

### DSGVO-A49-03
Class:    undetermined
Demands:  Stützt sich eine Übermittlung auf einen Vertrag im Interesse der Person mit einem Dritten: Der
          Vertrag und die Notwendigkeit sind benannt.
Scope:    Wie DSGVO-A49-01.
Flips-on: n/a
Settled-by: Frage 12 (ledger.md)

### DSGVO-A49-04
Class:    undetermined
Demands:  Stützt sich eine Übermittlung auf ein wichtiges öffentliches Interesse: Das Interesse und seine
          Rechtsgrundlage sind benannt.
Scope:    Wie DSGVO-A49-01.
Flips-on: n/a
Settled-by: Frage 12 (ledger.md)

### DSGVO-A49-05
Class:    undetermined
Demands:  Stützt sich eine Übermittlung auf Rechtsansprüche: Der Anspruch ist je Übermittlung benannt.
Scope:    Wie DSGVO-A49-01.
Flips-on: n/a
Settled-by: Frage 12 (ledger.md)

### DSGVO-A49-06
Class:    undetermined
Demands:  Stützt sich eine Übermittlung auf lebenswichtige Interessen bei Einwilligungsunfähigkeit: Der Fall
          ist dokumentiert.
Scope:    Wie DSGVO-A49-01; die App hat keine Notfallfunktion (DSGVO-A06-04).
Flips-on: n/a
Settled-by: Frage 12 (ledger.md)

### DSGVO-A49-07
Class:    excluded
Demands:  Die App übermittelt nichts aus einem öffentlichen Register; sie führt keins. Prüfbar: keine
          Tabelle, die gesetzlich der Information der Öffentlichkeit dient.
Scope:    athlenergy ist kein Register im Sinne des Zitats.
Flips-on: Die App liest oder führt ein öffentliches Register (etwa ein Spielerpass- oder Lizenzregister
          eines Verbands mit gesetzlicher Grundlage).

### DSGVO-A49-08
Class:    undetermined
Demands:  Stützt sich eine Übermittlung auf zwingende berechtigte Interessen (Abs. 1 Unterabs. 2): Sie ist
          nicht wiederholt, betrifft wenige Personen, die Abwägung und die Garantien sind dokumentiert.
          Laufendes Hosting erfüllt „nicht wiederholt" nicht.
Scope:    Wie DSGVO-A49-01.
Flips-on: n/a
Settled-by: Frage 12 (ledger.md)

### DSGVO-A49-09
Class:    undetermined
Demands:  Gilt DSGVO-A49-08: Die Aufsichtsbehörde ist über die Übermittlung informiert, mit Datum.
Scope:    Wie DSGVO-A49-08.
Flips-on: n/a
Settled-by: Frage 12 (ledger.md)

### DSGVO-A49-10
Class:    undetermined
Demands:  Gilt DSGVO-A49-08: Die Person ist über Übermittlung und Interessen informiert, zusätzlich zu
          Art. 13 und 14.
Scope:    Wie DSGVO-A49-08.
Flips-on: n/a
Settled-by: Frage 12 (ledger.md)

### DSGVO-A49-11
Class:    excluded
Demands:  Wie DSGVO-A49-07: keine Übermittlung aus einem Register.
Scope:    Hängt an DSGVO-A49-07.
Flips-on: Wie DSGVO-A49-07.

### DSGVO-A49-12
Class:    undetermined
Demands:  Gilt DSGVO-A49-08: Abwägung und Garantien stehen im Verzeichnis nach Art. 30.
Scope:    Wie DSGVO-A49-08.
Flips-on: n/a
Settled-by: Frage 12 (ledger.md)
