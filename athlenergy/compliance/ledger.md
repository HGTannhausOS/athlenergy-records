# Compliance-Ledger — athlenergy

Korrekturen an Register und Anwendbarkeit, die noch nicht eingearbeitet sind, und offene Fragen.
Lücken, die Code-Arbeit brauchen, stehen nicht hier, sondern in Beads (`source:compliance-audit`).

| Datum | Register-ID / Datei | Eintrag | Stand |
|---|---|---|---|
| 2026-12-23 | — | Ordner angelegt mit dem Team-Setup (ath-3ch). DSGVO und BDSG bewertet am 27.12.2026 (ath-pz7.4). | erledigt |

## Offene Fragen an die Beratung

Übernommen am 27.12.2026 aus dem alten `docs/datenschutz/README.md` (ath-pz7.4), Nummern unverändert. Gründe und Folgen für die App: https://claude.ai/artifact/4JHTW7SdrPaSmeMfmnV2up (privat, HG). `Settled-by:` nennt diese Nummern; 17 bis 19 kamen am 27.12.2026 dazu, 03 wurde um die Tatsachenfrage ergänzt; neue Fragen beginnen bei 20. Bis zur Antwort wird nichts gebaut, das eine Antwort vorwegnimmt.

| Nr. | Frage | Stand |
|---|---|---|
| 01 | Wer ist verantwortlich (Verein, athlenergy, gemeinsam)? | offen |
| 02 | Rechtsgrundlage für Gesundheitsdaten? | offen |
| 03 | **Tatsache (HG/Verein):** Gibt es in den Vereinen angestellte Spieler? (aus dem alten Eintrag BDSG-026-03) **Rechtsfrage:** Wenn ja, ist ihre Einwilligung freiwillig? | offen |
| 04 | Minderjährige, Eltern? | offen |
| 05 | Form der Einwilligung, Widerruf? | offen |
| 06 | Wer sieht was? | offen |
| 07 | Schweigepflicht für Trainer und Athletiktrainer? | offen |
| 08 | Zyklus-Ampel ohne Freigabe? | offen |
| 09 | Medizinprodukt? | offen |
| 10 | Folgenabschätzung? | offen |
| 11 | Datenschutzbeauftragte? | offen |
| 12 | Hosting, Drittland? | offen |
| 13 | Löschfristen? | offen |
| 14 | Datenpannen? | offen |
| 15 | Weitergabe? | offen |
| 16 | Auskunft, Kopie? | offen |
| 17 | **Tatsache (HG):** Findet die in `/consent` (Abschnitt 4, Wortlaut unten) angekündigte Nutzung anonymisierter Daten statt, und wer sind die beauftragten Dritten? **Rechtsfrage:** Worauf stützt sich die Anonymisierung, die selbst eine Verarbeitung ist, und trägt der Text als Einwilligung? (aus der DSGVO-Bewertung, 27.12.2026) | offen |
| 18 | **Tatsache (HG, je Verein):** Sind Trainer, Athletiktrainer, Physios und Admins beim Verein oder bei athlenergy angestellt, ehrenamtlich oder selbstständig tätig? Regelt eine Kollektivvereinbarung (Tarifvertrag, Betriebs- oder Dienstvereinbarung) die Nutzung der App, für Betreuer oder für angestellte Spieler? **Rechtsfrage:** Gelten Übungsleiter mit Aufwandsentschädigung als arbeitnehmerähnlich (§ 26 Abs. 8 BDSG)? Ist § 26 Abs. 1 BDSG nach dem EuGH-Urteil C-34/21 noch anwendbar (Hinweis aus der Prüfung, hier nicht nachgelesen)? (aus der BDSG-Bewertung, 27.12.2026) | offen |
| 19 | **Rechtsfrage:** Gehören Leistungstests (CMJ, Sprint), RPE und Trainingslast, GPS-Werte und Körpergewicht zu den Gesundheitsdaten nach Art. 9 DSGVO? Zum Zweck: Aus RPE und Minuten berechnet die App die Belastung und ihr Verhältnis zu den Vorwochen (ACWR), an dem Betreuer die Trainingslast steuern. (bisher unter Frage 02 mitgeführt; aus der Prüfung am 27.12.2026) | offen |
| 20 | **Rechtsfrage:** Reicht die Zusage an Physios „Das Öffnen und das Exportieren einer Verletzungsakte werden protokolliert.“ (Fassung `physio-v2`, ath-3uw) zusammen mit dem, was die App tut? Protokolliert wird das Öffnen von Akte, Verletzung und Kurzakte in der App und jede schreibende Aktion an der Akte; die Kurzakte schon beim Vorladen (Überfahren mit der Maus). **Lesen direkt über die Schnittstelle wird nicht protokolliert.** Scheitert der Eintrag, öffnet die Akte trotzdem, mit Hinweis. Einen Export einer einzelnen Verletzungsakte gibt es nicht; der VBG-Export der Mannschaft hat ein eigenes Protokoll | offen |

**Wortlaut zu Frage 17** (`src/app/consent/page.tsx`, Abschnitt 4 „Datenverarbeitung & anonymisierte Statistik“, Stand a58282d):

> Du willigst ein, dass deine in der App erfassten Daten (u. a. Stamm-, Trainings-, Leistungs- und Diagnostikdaten) zum Zweck der Bereitstellung der App verarbeitet werden. Darüber hinaus willigst du ausdrücklich ein, dass diese Daten in anonymisierter bzw. aggregierter Form – ohne Personenbezug – dauerhaft und zeitlich unbegrenzt zu statistischen, wissenschaftlichen, produktverbessernden und sonstigen analytischen Zwecken durch den Betreiber und von ihm beauftragte Dritte genutzt, ausgewertet und weitergegeben werden dürfen. Diese Einwilligung umfasst die Erstellung von Vergleichs-, Benchmark- und Normwerten. Anonymisierte Daten gelten nicht als personenbezogen; eine Rücknahme bezüglich bereits anonymisierter Daten ist technisch ausgeschlossen und nicht möglich.

Dieselbe Seite sagt in Abschnitt 1, im Widerspruch dazu:

> Diese Bedingungen sind rein vertraglicher Natur; sie ersetzen keine datenschutzrechtliche Einwilligung. Soweit für einzelne Verarbeitungen eine Einwilligung erforderlich ist, wird diese gesondert eingeholt und kann jederzeit widerrufen werden.

Abschnitt 6: „… die fortgesetzte Nutzung gilt als Zustimmung zur jeweils aktuellen Fassung“

Kleingedrucktes vor dem Haken:

> Mit der Bestätigung versicherst du, volljährig und uneingeschränkt geschäftsfähig zu sein oder – sofern du minderjährig bist – die erforderliche Einwilligung deiner/deines Erziehungsberechtigten eingeholt zu haben und in deren Namen mit zu bestätigen. Du sicherst zu, alle Angaben wahrheitsgemäß zu machen, gesundheitlich uneingeschränkt trainingsfähig zu sein und keine entgegenstehenden ärztlichen Bedenken zu haben. Du erklärst dein Einverständnis mit sämtlichen oben genannten Punkten, insbesondere dem Haftungsausschluss und der zeitlich und sachlich unbegrenzten Nutzung anonymisierter Daten.

Text am Haken, den die Person ankreuzt:

> Ich habe die Nutzungs- & Datenschutzbedingungen gelesen und stimme ihnen zu. Ich bestätige die Volljährigkeit bzw. die Einwilligung meiner Erziehungsberechtigten und die anonymisierte statistische Weiterverarbeitung meiner Daten.

Ohne diesen einen Haken ist die App gesperrt, für jede Rolle außer Physio (die bekommt eine eigene Seite).
