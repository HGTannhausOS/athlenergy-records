# Datenschutz – Register, Korpus, Prüfungen

Was das Gesetz von athlenergy verlangt, wie es geprüft wird und was offen
ist. Übernommen und verkleinert aus dem Compliance-Register des
Schwesterprojekts physync (08.11.2026); Methode dort: `AUDIT.md`,
`README.md` unter `physync_agent_team/physync/compliance/`.

**Keine Rechtsberatung.** Das Register übersetzt Gesetzestext in prüfbare
Anforderungen an die App. Ob eine Pflicht greift, entscheidet die Beratung –
dafür gibt es den Fragenkatalog (unten).

```
docs/datenschutz/
  README.md            dieses Dokument
  korpus/              Gesetzestexte, wie übernommen, mit SHA256SUMS
  register/            je Gesetz eine Datei: die Pflichten, je eine pro Eintrag
  gesundheitsdaten.md  welche Tabellen/Spalten Gesundheitsdaten tragen (Deklaration)
  pruefungen/          datierte Läufe der Prüfabfragen – nie nachträglich geändert
```

## Register und Prüfung sind getrennt

| Datei | ändert sich, wenn | ein Diff heißt |
|---|---|---|
| `register/<gesetz>.md` | das Gesetz sich ändert oder die Übertragung korrigiert wird | **die Pflichten haben sich geändert** |
| `pruefungen/<datum>.md` | bei jedem Prüflauf | **athlenergy hat sich geändert** |

Ein Prüflauf ändert nie das Register. Zeigt er, dass ein Eintrag falsch
ist, wird das gemeldet und in einem eigenen Schritt korrigiert.

## Ein Eintrag

```
### DSGVO-A32-03
Quelle:   DSGVO, Art. 32(1)(b)
Klasse:   gilt
Ebene:    rls
Zitat:    > "the ability to ensure the ongoing confidentiality, …"
Verlangt: <was das KONKRET von athlenergy verlangt – eine Tabelle, eine
          Policy, ein Ablauf. Muss mit ja/nein prüfbar sein.>
Reichweite: <warum es athlenergy betrifft, und wo die Grenze ist>
Kippt-bei: <Pflicht bei bedingt/ausgeschlossen: was die Klasse ändern würde>
Geklaert-durch: <Pflicht bei unklar: was die Frage klärt>
```

- **`Zitat:` wörtlich, in der Sprache des Korpus, nie übersetzt.** Ein
  übersetztes Zitat ist keins mehr. DSGVO liegt hier englisch vor (EUR-Lex,
  wie in physync), BDSG deutsch.
- **`Verlangt:` muss prüfbar sein.** „Angemessene Sicherheit gewährleisten“
  ist eine Wiederholung des Gesetzes. „Die Rolle `anon` liest keine Zeile
  einer Gesundheitstabelle“ ist prüfbar.
- **Eine Pflicht je Eintrag.** Art. 32 Abs. 1 hat vier Buchstaben, also
  vier Einträge.
- **IDs werden nie neu vergeben**; sie sind die von physync, damit beide
  Register vergleichbar bleiben.

### Klassen

| Klasse | heißt | Prüflauf |
|---|---|---|
| `gilt` | betrifft athlenergy heute, Code existiert | wird bewertet |
| `gilt-ohne-funktion` | gilt, sobald eine Funktion gebaut ist | Vorgabe für den Bau, nicht bewertet |
| `bedingt` | gilt erst, wenn eine benannte Bedingung eintritt (`Kippt-bei:`) | übersprungen |
| `unklar` | gilt **vielleicht schon jetzt** – niemand hat es festgestellt (`Geklaert-durch:`) | als offene Frage gemeldet, **nie** als bestanden |
| `beobachten` | nur verfolgt | nicht bewertet |
| `ausgeschlossen` | gilt nicht, mit Grund und Auslöser (`Kippt-bei:`) | nicht bewertet |

**`unklar` ist kein weicheres `bedingt`.** `bedingt` sagt: der Auslöser
liegt in der Zukunft. `unklar` sagt: der Auslöser kann jetzt schon erfüllt
sein. Eine Prüfung, die `unklar` wie `bedingt` überspringt, meldet still
„bestanden“ (physync, README „undetermined“).

### Ebenen

`schema` · `rls` · `client` · `betrieb` · `recht`. `recht` heißt: kein Code
kann das erfüllen (Vertrag, Verzeichnis, Datenschutzerklärung) – der Eintrag
existiert, damit der Prüflauf „nicht Sache des Codes“ sagen kann statt
still eine Lücke zu werten.

## Prüfungen und ihre Stärke

1. **Laufende Kontrolle** – `node scripts/test-datenschutz-zitate.mjs` (in
   `check.mjs`): Zitate wörtlich im Korpus, Prüfsummen, Pflichtfelder.
2. **Prüfabfrage gegen die lokale Datenbank** – `scripts/datenschutz/`.
   Für alles mit Laufzeit-Eigenschaft (RLS, Rechte, Rollen) ist das der
   einzige gültige Beleg. Das SQL zu lesen reicht nicht.
3. **Code oder Dokument lesen** – nur für Einträge ohne Laufzeit-Eigenschaft
   (`Ebene: recht`, Abläufe).

Ein Prüflauf nennt **keine Gesamtquote**: Eine Prozentzahl über ein
Register mit `unklar`-Einträgen ist eine Zahl, die lügt. „Nicht geprüft“ ist
ein Urteil und wird hingeschrieben.

## Versionsprüfung des Korpus

`korpus/SHA256SUMS` hält die Bytes fest, aus denen das Register gebaut ist.
`test-datenschutz-zitate.mjs` prüft sie. **Weicht eine ab, entscheidet HG,
ob die Quelle neu übertragen wird – kein Agent, und je Quelle, nie alles.**
Andere Bytes heißen nicht „anderes Gesetz“ (ein neu geladenes PDF kann
anders aussehen bei gleichem Text); Gesetzesänderungen erkennt man am
Änderungsvermerk der Quelle.

| Datei | Herkunft |
|---|---|
| `dsgvo-en.html` | EUR-Lex CELEX:32016R0679 (EN), Kopie aus physync |
| `bdsg.pdf` | gesetze-im-internet.de, Stand laut physync: zuletzt geänd. 03.07.2026 |
| `bdsg.txt` | Text aus `bdsg.pdf` per pdfminer (08.11.2026) – gegen ihn wird zitiert |

Die Prüfsummen stehen **nur** in `korpus/SHA256SUMS` und im Kopf jedes
Registers; der Test prüft, dass beide übereinstimmen.

Gesetzestexte sind amtliche Werke (§ 5 UrhG) und dürfen ins Repo – anders
als die Fachliteratur unter `literatur4Agents/`.

## Fragen an die Beratung

Der ausführliche Katalog mit Gründen und App-Folgen liegt als Seite vor:
https://claude.ai/artifact/4JHTW7SdrPaSmeMfmnV2up (privat, HG). Die
Nummern dort sind die Nummern in `Geklaert-durch:`.

01 Wer ist verantwortlich (Verein, athlenergy, gemeinsam)? ·
02 Rechtsgrundlage für Gesundheitsdaten? · 03 Freiwilligkeit bei
angestellten Spielern? · 04 Minderjährige, Eltern? · 05 Form der
Einwilligung, Widerruf? · 06 Wer sieht was? · 07 Schweigepflicht für
Trainer/AT? · 08 Zyklus-Ampel ohne Freigabe? · 09 Medizinprodukt? ·
10 Folgenabschätzung? · 11 Datenschutzbeauftragte? · 12 Hosting,
Drittland? · 13 Löschfristen? · 14 Datenpannen? · 15 Weitergabe? ·
16 Auskunft, Kopie?

## Was nicht hineinkommt

- Ein Status („erfüllt“, „Lücke“) – der gehört in `pruefungen/`.
- Eine Empfehlung oder ein Plan.
- Eine Pflicht, deren Text nicht im Korpus liegt. Fehlt der Text, wird
  das hier vermerkt und kein Eintrag geschrieben.

## Noch nicht übernommen

- StGB § 203 und MPhG (Schweigepflicht der Physios) – in physync
  vorhanden, für Frage 07 der nächste Kandidat.
- DSGVO Art. 13 vollständig, Art. 21, 22, 34, 44–49 (Drittland).
- MDR (Medizinprodukte) – nicht im Korpus; Frage 09.
