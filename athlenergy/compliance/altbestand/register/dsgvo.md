# Register – DSGVO (Verordnung (EU) 2016/679), Auswahl fuer athlenergy

Korpus: `korpus/dsgvo-en.html`
SHA-256: `104fd129e7bb6c89c3a4d48de2da7305bc3a63b17234fb4555abb09be1866545`
Uebernommen: 2026-11-08 aus dem physync-Register (Zitate zeichengenau, sonst neu fuer athlenergy)

Zitate in der Sprache des Korpus; nie uebersetzt. Format und Klassen: `../README.md`.

### DSGVO-A05-03
Quelle:   DSGVO, Art. 5(1)(c)
Klasse:   gilt
Ebene:    schema
Zitat:    > "(c) adequate, relevant and limited to what is necessary in relation to the purposes for which they are processed ('data minimisation');"
Verlangt: Jede Spalte mit Gesundheitsdaten steht in `docs/datenschutz/gesundheitsdaten.md` mit dem
          Zweck, fuer den sie erhoben wird. Pruefbar: `scripts/datenschutz/pruefe.mjs` (Q2)
          meldet jede Tabelle/Spalte mit Gesundheitsbezug ausserhalb der Deklaration; eine Spalte
          ohne Zweck in der Deklaration ist ein Befund.
Reichweite: Datensparsamkeit betrifft auch Kopien: Berichts-Schnappschuesse (`report_snapshots`), PDF-
          und CSV-Exporte. Sie zaehlen als eigener Zweck.

### DSGVO-A05-05
Quelle:   DSGVO, Art. 5(1)(e)
Klasse:   gilt
Ebene:    schema
Zitat:    > "(e) kept in a form which permits identification of data subjects for no longer than is necessary for the purposes for which the personal data are processed"
Verlangt: Fuer jede Tabelle in `docs/datenschutz/gesundheitsdaten.md` gibt es eine Loeschfrist und
          einen Mechanismus, der sie umsetzt. Pruefbar: Gibt es fuer die Tabelle eine Loeschregel
          (Funktion, Zeitplan) – ja oder nein.
Reichweite: Die Laenge der Frist ist eine Rechtsfrage (Frage 13); dass es eine geben muss, nicht.

### DSGVO-A05-06
Quelle:   DSGVO, Art. 5(1)(f)
Klasse:   gilt
Ebene:    rls
Zitat:    > "(f) processed in a manner that ensures appropriate security of the personal data, including protection against unauthorised or unlawful processing and against accidental loss, destruction or damage, using appropriate technical or organisational measures ('integrity and confidentiality')."
Verlangt: RLS ist in jeder Tabelle mit Gesundheitsdaten an; die Rolle `anon` liest keine Zeile davon;
          Staff liest nur Athleten der eigenen Mannschaft(en). Pruefbar per Pruefabfrage gegen die
          laufende Datenbank, je Rolle.
Reichweite: Mehrere Vereine liegen in einer Datenbank – die Mannschaftsgrenze ist hier die wichtigste
          Grenze (Fehlerfamilie „Oberflaeche mit Sperre verwechselt“).

### DSGVO-A07-01
Quelle:   DSGVO, Art. 7(1)
Klasse:   unklar
Ebene:    schema
Zitat:    > "Where processing is based on consent, the controller shall be able to demonstrate that the data subject has consented to processing of his or her personal data."
Verlangt: Beruht die Verarbeitung auf Einwilligung: Je Person und Zweck ist nachweisbar, WELCHER Text
          in WELCHER Fassung WANN angenommen wurde. `profiles.consent_accepted_at` allein (nur ein
          Zeitpunkt) erfuellt das nicht; `consent_records` (Version, Zeitpunkt) im Physio-Bereich
          schon eher.
Reichweite: Gilt nur, wenn Einwilligung die Rechtsgrundlage ist.
Geklaert-durch: Frage 02 und 05 im Fragenkatalog (docs/datenschutz/README.md, Abschnitt Fragen)

### DSGVO-A07-03
Quelle:   DSGVO, Art. 7(3)
Klasse:   unklar
Ebene:    schema
Zitat:    > "The data subject shall have the right to withdraw his or her consent at any time. The withdrawal of consent shall not affect the lawfulness of processing based on consent before its withdrawal."
Verlangt: Ein Widerruf ist moeglich und wird gespeichert (Zeitpunkt), und nach dem Widerruf nimmt die
          App keine neuen Eintraege fuer diesen Zweck mehr an. Heute: kein Widerrufsfeld in
          `consent_records`, keins am Profil.
Reichweite: Gilt nur bei Einwilligung.
Geklaert-durch: Frage 02 und 05 im Fragenkatalog (docs/datenschutz/README.md, Abschnitt Fragen)

### DSGVO-A07-05
Quelle:   DSGVO, Art. 7(3)
Klasse:   unklar
Ebene:    client
Zitat:    > "It shall be as easy to withdraw as to give consent."
Verlangt: Der Widerruf ist in der App so leicht wie die Einwilligung: ein Weg in den Einstellungen,
          ohne Umweg ueber Mail oder Trainer.
Reichweite: Gilt nur bei Einwilligung.
Geklaert-durch: Frage 02 und 05 im Fragenkatalog (docs/datenschutz/README.md, Abschnitt Fragen)

### DSGVO-A07-06
Quelle:   DSGVO, Art. 7(4)
Klasse:   unklar
Ebene:    client
Zitat:    > "When assessing whether consent is freely given, utmost account shall be taken of whether, inter alia , the performance of a contract, including the provision of a service, is conditional on consent to the processing of personal data that is not necessary for the performance of that contract."
Verlangt: Wer bei Profis nicht einwilligt, kann die App ohne Gesundheitsdaten weiter nutzen (z. B.
          Trainingsplan). Pruefbar: Ist ein Profil ohne Gesundheits-Einwilligung von einer Funktion
          ausgesperrt, die keine Gesundheitsdaten braucht?
Reichweite: Betrifft angestellte Spieler; im Arbeitsverhaeltnis ist Freiwilligkeit fraglich.
Geklaert-durch: Frage 03 im Fragenkatalog (docs/datenschutz/README.md, Abschnitt Fragen)

### DSGVO-A08-01
Quelle:   DSGVO, Art. 8(1)
Klasse:   unklar
Ebene:    client
Zitat:    > "Where point (a) of Article 6(1) applies, in relation to the offer of information society services directly to a child, the processing of the personal data of a child shall be lawful where the child is at least 16 years old. Where the child is below the age of 16 years, such processing shall be lawful only if and to the extent that consent is given or authorised by the holder of parental responsibility over the child."
Verlangt: Beruht die Verarbeitung auf Einwilligung: Fuer Athleten unter 16 Jahren (Alter aus
          `profiles.birthdate` am Tag der Einwilligung) liegt die Zustimmung der
          Erziehungsberechtigten vor, BEVOR die App Gesundheitsdaten annimmt. Heute fragt der
          Erststart niemanden nach den Eltern; der VBG-Export (`vbg_consents`) tut es bereits.
Reichweite: Athleten nutzen die App selbst – bei physync war genau das der Ausschlussgrund, hier trifft
          er zu. Das BDSG senkt die Altersgrenze 16 nicht (laut physync-Register, BDSG-Volltext).
Geklaert-durch: Frage 02 und 04 im Fragenkatalog (docs/datenschutz/README.md, Abschnitt Fragen)

### DSGVO-A08-02
Quelle:   DSGVO, Art. 8(2)
Klasse:   unklar
Ebene:    client
Zitat:    > "The controller shall make reasonable efforts to verify in such cases that consent is given or authorised by the holder of parental responsibility over the child, taking into consideration available technology."
Verlangt: Die App unternimmt „angemessene Anstrengungen“ zu pruefen, dass die Zustimmung wirklich von
          den Eltern kommt – mindestens Name, Beziehung, Zeitpunkt, wie im VBG-Ablauf.
Reichweite: Wie weit die Pruefung gehen muss, ist Frage 04.
Geklaert-durch: Frage 04 im Fragenkatalog (docs/datenschutz/README.md, Abschnitt Fragen)

### DSGVO-A09-01
Quelle:   DSGVO, Art. 9(1)
Klasse:   gilt
Ebene:    schema
Zitat:    > "Processing of personal data revealing racial or ethnic origin, political opinions, religious or philosophical beliefs, or trade union membership, and the processing of genetic data, biometric data for the purpose of uniquely identifying a natural person, data concerning health or data concerning a natural person's sex life or sexual orientation shall be prohibited."
Verlangt: Welche Tabellen und Spalten Gesundheitsdaten tragen, steht als Deklaration in
          `docs/datenschutz/gesundheitsdaten.md`. Pruefbar: Die Pruefabfrage meldet jede neue
          Tabelle/Spalte, die nach Gesundheit klingt und nicht deklariert ist, und jede deklarierte,
          die es nicht mehr gibt.
Reichweite: Gesundheitsdaten in athlenergy: Befinden, HRV, Verletzungen, Reha, Schmerzberichte,
          Anamnese, Zyklus. Ob Leistungstests und Koerpergewicht dazugehoeren, entscheidet die
          Deklaration (offen).

### DSGVO-A09-02
Quelle:   DSGVO, Art. 9(2)(a)
Klasse:   unklar
Ebene:    schema
Zitat:    > "(a) the data subject has given explicit consent to the processing of those personal data for one or more specified purposes, except where Union or Member State law provide that the prohibition referred to in paragraph 1 may not be lifted by the data subject;"
Verlangt: Ist ausdrueckliche Einwilligung die Grundlage: Sie benennt die Zwecke einzeln (allgemein,
          Gesundheit, Zyklus, Weitergabe) und ist je Zweck gespeichert.
Reichweite: Eine von mehreren moeglichen Grundlagen; welche gilt, ist die Kernfrage.
Geklaert-durch: Frage 02 im Fragenkatalog (docs/datenschutz/README.md, Abschnitt Fragen)

### DSGVO-A09-09
Quelle:   DSGVO, Art. 9(2)(h)
Klasse:   unklar
Ebene:    rls
Zitat:    > "(h) processing is necessary for the purposes of preventive or occupational medicine, for the assessment of the working capacity of the employee, medical diagnosis, the provision of health or social care or treatment or the management of health or social care systems and services on the basis of Union or Member State law or pursuant to contract with a health professional and subject to the conditions and safeguards referred to in paragraph 3;"
Verlangt: Stuetzt sich die Physio-Behandlung auf Art. 9 Abs. 2 lit. h: Akte, Anamnese, Reha und
          Physio-Sitzungen liest nur, wer unter Schweigepflicht steht (Art. 9 Abs. 3) – heute lesen
          Athletiktrainer die Akte vollstaendig („Physio + AT voll“, Migration 0077).
Reichweite: Betrifft nur den Physio-Bereich.
Geklaert-durch: Frage 02 und 07 im Fragenkatalog (docs/datenschutz/README.md, Abschnitt Fragen)

### DSGVO-A12-03
Quelle:   DSGVO, Art. 12(3)
Klasse:   gilt
Ebene:    betrieb
Zitat:    > "The controller shall provide information on action taken on a request under Articles 15 to 22 to the data subject without undue delay and in any event within one month of receipt of the request."
Verlangt: Eine Anfrage auf Auskunft, Kopie oder Loeschung ist innerhalb eines Monats beantwortbar: Es
          gibt einen Weg, alle Daten einer Person zu finden (eine Abfrage ueber alle Tabellen mit
          Bezug auf das Profil – gibt es noch nicht) und zu exportieren.
Reichweite: Ohne einen solchen Weg ist die Frist nur mit Handarbeit an der Datenbank zu halten.

### DSGVO-A13-03
Quelle:   DSGVO, Art. 13(1)(c)
Klasse:   gilt
Ebene:    recht
Zitat:    > "(c) the purposes of the processing for which the personal data are intended as well as the legal basis for the processing;"
Verlangt: Die Datenschutzerklaerung nennt Zwecke und Rechtsgrundlage je Datenart. Liegt heute nicht
          vor (nicht im Repo).
Reichweite: Nicht Sache des Codes; die App muss sie nur anzeigen.

### DSGVO-A13-09
Quelle:   DSGVO, Art. 13(2)(c)
Klasse:   unklar
Ebene:    client
Zitat:    > "(c) where the processing is based on point (a) of Article 6(1) or point (a) of Article 9(2), the existence of the right to withdraw consent at any time, without affecting the lawfulness of processing based on consent before its withdrawal;"
Verlangt: Bei Einwilligung nennt der Einwilligungstext das Recht auf Widerruf.
Reichweite: Gilt nur bei Einwilligung.
Geklaert-durch: Frage 02 im Fragenkatalog (docs/datenschutz/README.md, Abschnitt Fragen)

### DSGVO-A15-11
Quelle:   DSGVO, Art. 15(3)
Klasse:   gilt
Ebene:    client
Zitat:    > "The controller shall provide a copy of the personal data undergoing processing."
Verlangt: Ein Athlet (oder Admin fuer ihn) erhaelt eine Kopie ALLER eigenen Zeilen. Pruefbar: Der
          Export deckt jede Tabelle mit Bezug auf das Profil ab (Liste aus dem Katalog, nicht von
          Hand).
Reichweite: Heute gibt es Exporte fuer Trainer, keinen vollstaendigen fuer die Person selbst (Vermutung
          aus dem Code, nicht abschliessend gesucht).

### DSGVO-A17-01
Quelle:   DSGVO, Art. 17(1)(a)
Klasse:   gilt
Ebene:    schema
Zitat:    > "(a) the personal data are no longer necessary in relation to the purposes for which they were collected or otherwise processed;"
Verlangt: Wird ein Athlet geloescht, verschwinden seine Zeilen aus allen Tabellen. Pruefbar: Jeder
          Fremdschluessel auf `profiles` hat `on delete cascade` oder eine begruendete Ausnahme
          (Pruefabfrage).
Reichweite: Was bei Aufbewahrungspflichten bleiben darf, ist Frage 13.

### DSGVO-A17-02
Quelle:   DSGVO, Art. 17(1)(b)
Klasse:   unklar
Ebene:    schema
Zitat:    > "(b) the data subject withdraws consent on which the processing is based according to point (a) of Article 6(1), or point (a) of Article 9(2), and where there is no other legal ground for the processing;"
Verlangt: Nach Widerruf einer Einwilligung werden die darauf gestuetzten Daten geloescht – oder es ist
          begruendet, warum sie bleiben.
Reichweite: Gilt nur bei Einwilligung.
Geklaert-durch: Frage 05 im Fragenkatalog (docs/datenschutz/README.md, Abschnitt Fragen)

### DSGVO-A20-01
Quelle:   DSGVO, Art. 20(1)
Klasse:   unklar
Ebene:    client
Zitat:    > "The data subject shall have the right to receive the personal data concerning him or her, which he or she has provided to a controller, in a structured, commonly used and machine-readable format and have the right to transmit those data to another controller without hindrance from the controller to which the personal data have been provided"
Verlangt: Die Kopie aus A15-11 ist maschinenlesbar (CSV oder JSON).
Reichweite: Datenuebertragbarkeit gilt bei Einwilligung oder Vertrag als Grundlage.
Geklaert-durch: Frage 02 und 16 im Fragenkatalog (docs/datenschutz/README.md, Abschnitt Fragen)

### DSGVO-A25-02
Quelle:   DSGVO, Art. 25(2)
Klasse:   gilt
Ebene:    rls
Zitat:    > "The controller shall implement appropriate technical and organisational measures for ensuring that, by default, only personal data which are necessary for each specific purpose of the processing are processed. That obligation applies to the amount of personal data collected, the extent of their processing, the period of their storage and their accessibility."
Verlangt: Voreinstellung = so wenig wie noetig: Ein neues Staff-Mitglied sieht ohne Freigabe keine
          Zyklus-Rohdaten (heute so: `cycle_access_grants`). Offen: Die Zyklus-Ampel ist ohne Freigabe
          sichtbar (Migration 0086) – ob das zu viel ist, ist Frage 08.
Reichweite: Privacy by Default.

### DSGVO-A25-03
Quelle:   DSGVO, Art. 25(2)
Klasse:   gilt
Ebene:    rls
Zitat:    > "In particular, such measures shall ensure that by default personal data are not made accessible without the individual's intervention to an indefinite number of natural persons."
Verlangt: Ohne Anmeldung, nur mit dem oeffentlichen Schluessel der App, ist keine Zeile mit
          personenbezogenen Daten lesbar. Pruefbar: Pruefabfrage als `anon` ueber alle Tabellen.
Reichweite: Der oeffentliche Schluessel steckt in jedem Browser; er ist kein Geheimnis.

### DSGVO-A28-03
Quelle:   DSGVO, Art. 28(3)
Klasse:   gilt
Ebene:    recht
Zitat:    > "Processing by a processor shall be governed by a contract or other legal act under Union or Member State law, that is binding on the processor with regard to the controller and that sets out the subject-matter and duration of the processing, the nature and purpose of the processing, the type of personal data and categories of data subjects and the obligations and rights of the controller."
Verlangt: Mit Supabase und Vercel besteht ein Vertrag zur Auftragsverarbeitung; mit jedem Verein,
          falls athlenergy dessen Auftragsverarbeiter ist (Frage 01).
Reichweite: Dokument, nicht Code.

### DSGVO-A30-01
Quelle:   DSGVO, Art. 30(1)
Klasse:   gilt
Ebene:    recht
Zitat:    > "Each controller and, where applicable, the controller's representative, shall maintain a record of processing activities under its responsibility. That record shall contain all of the following information:"
Verlangt: Es gibt ein Verzeichnis der Verarbeitungstaetigkeiten, das je Verarbeitung Zweck,
          Datenarten, Betroffene, Empfaenger, Loeschfristen und Schutzmassnahmen nennt.
Reichweite: Wer es fuehrt (Verein oder athlenergy), haengt an Frage 01.

### DSGVO-A32-02
Quelle:   DSGVO, Art. 32(1)(a)
Klasse:   gilt
Ebene:    betrieb
Zitat:    > "the pseudonymisation and encryption of personal data;"
Verlangt: Transport nur verschluesselt (HTTPS, Supabase-Verbindungen mit TLS); der VBG-Export ist
          pseudonymisiert (`lib/vbg/pseudonym`). Ob die Datenbank im Ruhezustand verschluesselt ist,
          haengt am Supabase-Tarif – ungeprueft.
Reichweite: Verschluesselung im Ruhezustand: Selbstcheck im Fragenkatalog.

### DSGVO-A32-03
Quelle:   DSGVO, Art. 32(1)(b)
Klasse:   gilt
Ebene:    rls
Zitat:    > "the ability to ensure the ongoing confidentiality, integrity, availability and resilience of processing systems and services;"
Verlangt: Vertraulichkeit: siehe A05-06 – RLS je Rolle und Mannschaft, per Pruefabfrage belegt.
          Integritaet: Keine Rolle kann in Gesundheitstabellen von Athleten fremder Mannschaften
          schreiben, `anon` schreibt nirgends – per Pruefabfrage mit zurueckgerolltem Schreibversuch
          (noch nicht gebaut).
Reichweite: Die Pruefabfragen unter `scripts/datenschutz/` sind der Beleg; Lesen des SQL reicht nicht.

### DSGVO-A32-04
Quelle:   DSGVO, Art. 32(1)(c)
Klasse:   gilt
Ebene:    betrieb
Zitat:    > "the ability to restore the availability and access to personal data in a timely manner in the event of a physical or technical incident;"
Verlangt: Nach einem Ausfall sind die Daten wiederherstellbar: Es gibt Backups, und eine
          Wiederherstellung wurde mindestens einmal ausprobiert.
Reichweite: Backups haengen am Supabase-Tarif – Selbstcheck.

### DSGVO-A32-05
Quelle:   DSGVO, Art. 32(1)(d)
Klasse:   gilt
Ebene:    betrieb
Zitat:    > "a process for regularly testing, assessing and evaluating the effectiveness of technical and organisational measures for ensuring the security of the processing."
Verlangt: Die Schutzmassnahmen werden regelmaessig geprueft: `check.mjs` (Hooks, Zitate) bei jedem
          Commit; die Pruefabfragen unter `scripts/datenschutz/` vor jedem grossen Update, Ergebnis
          datiert in `docs/datenschutz/pruefungen/`.
Reichweite: Ein Pruefwerkzeug, das nicht scheitern kann, zaehlt nicht (Satz 4).

### DSGVO-A33-01
Quelle:   DSGVO, Art. 33(1)
Klasse:   gilt
Ebene:    betrieb
Zitat:    > "In the case of a personal data breach, the controller shall without undue delay and, where feasible, not later than 72 hours after having become aware of it, notify the personal data breach to the supervisory authority competent in accordance with Article 55, unless the personal data breach is unlikely to result in a risk to the rights and freedoms of natural persons."
Verlangt: Es gibt einen schriftlichen Ablauf fuer Datenpannen: wer bemerkt, wer meldet innerhalb von
          72 Stunden, wer benachrichtigt die Betroffenen.
Reichweite: Wer meldet, haengt an Frage 01 und 14.

### DSGVO-A33-08
Quelle:   DSGVO, Art. 33(5)
Klasse:   gilt
Ebene:    betrieb
Zitat:    > "The controller shall document any personal data breaches, comprising the facts relating to the personal data breach, its effects and the remedial action taken. That documentation shall enable the supervisory authority to verify compliance with this Article."
Verlangt: Jede Datenpanne wird dokumentiert: Fakten, Folgen, Abhilfe – auch solche, die nicht
          gemeldet werden muessen.
Reichweite: Zugriffsprotokolle (`akte_access_log`, `cycle_access_log`) helfen, den Umfang
          festzustellen; fuer Befinden, HRV, Reha gibt es keine.

### DSGVO-A35-01
Quelle:   DSGVO, Art. 35(1)
Klasse:   unklar
Ebene:    recht
Zitat:    > "Where a type of processing in particular using new technologies, and taking into account the nature, scope, context and purposes of the processing, is likely to result in a high risk to the rights and freedoms of natural persons, the controller shall, prior to the processing, carry out an assessment of the impact of the envisaged processing operations on the protection of personal data."
Verlangt: Ist eine Datenschutz-Folgenabschaetzung Pflicht, liegt sie vor dem grossen Update vor.
Reichweite: Gesundheitsdaten, Minderjaehrige, laufende Beobachtung sprechen dafuer.
Geklaert-durch: Frage 10 im Fragenkatalog (docs/datenschutz/README.md, Abschnitt Fragen)

### DSGVO-A35-05
Quelle:   DSGVO, Art. 35(3)(b)
Klasse:   unklar
Ebene:    recht
Zitat:    > "processing on a large scale of special categories of data referred to in Article 9(1), or of personal data relating to criminal convictions and offences referred to in Article 10; or"
Verlangt: Ob die Verarbeitung „umfangreich“ ist, wird festgestellt und begruendet (Anzahl Vereine,
          Athleten, Datenarten).
Reichweite: „Large scale“ ist im Gesetz nicht beziffert.
Geklaert-durch: Frage 10 im Fragenkatalog (docs/datenschutz/README.md, Abschnitt Fragen)

### DSGVO-A37-03
Quelle:   DSGVO, Art. 37(1)(c)
Klasse:   unklar
Ebene:    recht
Zitat:    > "the core activities of the controller or the processor consist of processing on a large scale of special categories of data pursuant to Article 9 and personal data relating to criminal convictions and offences referred to in Article 10."
Verlangt: Ist eine Datenschutzbeauftragte zu benennen, steht der Kontakt in der Datenschutzerklaerung.
Reichweite: Kerntaetigkeit und Umfang sind die Kriterien.
Geklaert-durch: Frage 11 im Fragenkatalog (docs/datenschutz/README.md, Abschnitt Fragen)
