# Register – BDSG, Auswahl fuer athlenergy

Korpus: `korpus/bdsg.txt`
SHA-256: `eeb8faa37ce326c59673050ba26781d154bc9f672aedb2c04e016968e653cc12`
Uebernommen: 2026-11-08 aus dem physync-Register (Zitate zeichengenau, sonst neu fuer athlenergy)

Zitate in der Sprache des Korpus; nie uebersetzt. Format und Klassen: `../README.md`.

### BDSG-022-02
Quelle:   Bundesdatenschutzgesetz, § 22 Abs. 1 Nr. 1 Buchst. b
Klasse:   unklar
Ebene:    rls
Zitat:    > "zum Zweck der Gesundheitsvorsorge, für die Beurteilung der Arbeitsfähigkeit des Beschäftigten, für die medizinische Diagnostik, die Versorgung oder Behandlung im Gesundheits- oder Sozialbereich oder für die Verwaltung von Systemen und Diensten im Gesundheits- und Sozialbereich oder aufgrund eines Vertrags der betroffenen Person mit einem Angehörigen eines Gesundheitsberufs erforderlich ist und diese Daten von ärztlichem Personal oder durch sonstige Personen, die einer entsprechenden Geheimhaltungspflicht unterliegen, oder unter deren Verantwortung verarbeitet werden,"
Verlangt: Stuetzt sich die Physio-Behandlung auf § 22: Gesundheitsdaten der Behandlung lesen nur
          Personen unter Schweigepflicht oder mit Verschwiegenheitsverpflichtung.
Reichweite: Physio-Bereich; ob Physiotherapie hier traegt, ist offen (physync: StGB § 203, MPhG).
Geklaert-durch: Frage 02 und 07 im Fragenkatalog (docs/datenschutz/README.md, Abschnitt Fragen)

### BDSG-022-05
Quelle:   Bundesdatenschutzgesetz, § 22 Abs. 2 Satz 1
Klasse:   unklar
Ebene:    betrieb
Zitat:    > "In den Fällen des Absatzes 1 sind angemessene und spezifische Maßnahmen zur Wahrung der Interessen der betroffenen Person vorzusehen."
Verlangt: Gelten die §-22-Massnahmen: Sie sind schriftlich benannt (Liste unten, Nr. 1–10) und je
          Massnahme ist gesagt, wo sie in der App steckt.
Reichweite: Gilt in den Faellen des § 22 Abs. 1 – haengt an der Rechtsgrundlage.
Geklaert-durch: Frage 02 im Fragenkatalog (docs/datenschutz/README.md, Abschnitt Fragen)

### BDSG-022-07
Quelle:   Bundesdatenschutzgesetz, § 22 Abs. 2 Satz 2 Nr. 2
Klasse:   unklar
Ebene:    schema
Zitat:    > "Maßnahmen, die gewährleisten, dass nachträglich überprüft und festgestellt werden kann, ob und von wem personenbezogene Daten eingegeben, verändert oder entfernt worden sind,"
Verlangt: Nachtraeglich feststellbar, wer Gesundheitsdaten eingegeben, geaendert oder geloescht hat:
          heute fuer die Verletzungsakte (`akte_access_log`) und Zyklus-Zugriffe (`cycle_access_log`);
          fuer Befinden, HRV, Reha nicht (Vermutung, per Pruefabfrage zu bestaetigen).
Reichweite: Gilt in den Faellen des § 22 Abs. 1.
Geklaert-durch: Frage 02 im Fragenkatalog (docs/datenschutz/README.md, Abschnitt Fragen)

### BDSG-022-10
Quelle:   Bundesdatenschutzgesetz, § 22 Abs. 2 Satz 2 Nr. 5
Klasse:   unklar
Ebene:    rls
Zitat:    > "Beschränkung des Zugangs zu den personenbezogenen Daten innerhalb der verantwortlichen Stelle und von Auftragsverarbeitern,"
Verlangt: Gelten die §-22-Massnahmen: Der Zugang zu Gesundheitsdaten ist je Rolle und Mannschaft
          beschraenkt (Messung unter DSGVO-A05-06).
Reichweite: Gilt in den Faellen des § 22 Abs. 1; dieselbe Grenze verlangt unabhaengig davon DSGVO
          Art. 5 und 32 (A05-06, A32-03).
Geklaert-durch: Frage 02 im Fragenkatalog (docs/datenschutz/README.md, Abschnitt Fragen)

### BDSG-026-03
Quelle:   Bundesdatenschutzgesetz, § 26 Abs. 2 Satz 1
Klasse:   unklar
Ebene:    client
Zitat:    > "Erfolgt die Verarbeitung personenbezogener Daten von Beschäftigten auf der Grundlage einer Einwilligung, so sind für die Beurteilung der Freiwilligkeit der Einwilligung insbesondere die im Beschäftigungsverhältnis bestehende Abhängigkeit der beschäftigten Person sowie die Umstände, unter denen die Einwilligung erteilt worden ist, zu berücksichtigen."
Verlangt: Je Verein ist schriftlich festgehalten, warum die Einwilligung angestellter Spieler
          freiwillig ist; die App sperrt bei einem Nein keine Funktion ohne Gesundheitsbezug (DSGVO-A07-06).
Reichweite: Betrifft Profi- und Vertragsspieler.
Geklaert-durch: Frage 03 im Fragenkatalog (docs/datenschutz/README.md, Abschnitt Fragen) und: Gibt es in den
          Vereinen angestellte Spieler?

### BDSG-026-07
Quelle:   Bundesdatenschutzgesetz, § 26 Abs. 3 Satz 2
Klasse:   unklar
Ebene:    client
Zitat:    > "Absatz 2 gilt auch für die Einwilligung in die Verarbeitung besonderer Kategorien personenbezogener Daten; die Einwilligung muss sich dabei ausdrücklich auf diese Daten beziehen."
Verlangt: Die Einwilligung angestellter Spieler nennt die Gesundheitsdaten ausdruecklich und erfolgt
          schriftlich oder elektronisch.
Reichweite: Betrifft Profi- und Vertragsspieler.
Geklaert-durch: Frage 03 im Fragenkatalog (docs/datenschutz/README.md, Abschnitt Fragen)

### BDSG-038-02
Quelle:   Bundesdatenschutzgesetz, § 38 Abs. 1 Satz 2
Klasse:   unklar
Ebene:    recht
Zitat:    > "Nehmen der Verantwortliche oder der Auftragsverarbeiter Verarbeitungen vor, die einer Datenschutz-Folgenabschätzung nach Artikel 35 der Verordnung (EU) 2016/679 unterliegen, oder verarbeiten sie personenbezogene Daten geschäftsmäßig zum Zweck der Übermittlung, der anonymisierten Übermittlung oder für Zwecke der Markt- oder Meinungsforschung, haben sie unabhängig von der Anzahl der mit der Verarbeitung beschäftigten Personen eine Datenschutzbeauftragte oder einen Datenschutzbeauftragten zu benennen."
Verlangt: Ist eine Folgenabschaetzung Pflicht, ist eine Datenschutzbeauftragte zu benennen –
          unabhaengig von der Personenzahl.
Reichweite: Folgt aus DSGVO-A35-01.
Geklaert-durch: Frage 10 und 11 im Fragenkatalog (docs/datenschutz/README.md, Abschnitt Fragen)
