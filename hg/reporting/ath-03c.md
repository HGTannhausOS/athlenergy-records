# Report — ath-03c

## Task: ath-03c
Bead: ath-03c · Branch: task/ath-03c-meldungen
Plan: hg/implementation_plan/ath-03c.md — mit ath-eik, ath-aap (1, 3), ath-6aw. Freigabe: HG 30.12., Nachtdialog (bauen und prüfen). Review depth: normal.

### Dispatched
- backend 1 · ctx_444831c03a8a → a6adf83
- frontend 1 · ctx_3e90c4184e67 → a1585e9
- critical 1 · ctx_6b1f7af52234 → concerns, 1 a, 6 h
- backend 2 · ctx_90756f1366f5 → 4d5e1f8
- docs 1 · ctx_2636c35f3230 → 875be1f
- critical 2 · ctx_ab45833c664d → pass, 3 h
- backend 3 · ctx_f07a40e926c9 → 1007061 (samt Doku-Nachtrag des Leads)

### Cross-agent adjustments
- N1 (critical 2) vom Lead entschieden: Der Widerruf prüft nur die Länge des Links, nie die Form (Art. 7 Abs. 3 DSGVO).
- Geräteprüfung durch den Lead mit eigenem Browserskript statt eines device-Durchgangs: Sie braucht besondere Demo-Daten (Verein mit Alter 12, 13-Jährige, echte Links) und Schreibrechte auf dem lokalen Stack. Handy und iPad quer, nur Chromium. Alles zurückgesetzt (gezählt: 0 Einwilligungen, 0 Einstellungen).
- Erster Lauf brach ab (Demo-Verein ohne Pflichtangaben, Seite zeigt zu Recht kein Formular); zweiter Lauf 2 rot: Übergabe stand im Reiter „Doku“ (Fehler im Skript, danach grün), Bestätigung nach dem Widerruf verdeckt (ath-5fem, vorher schon so; die Erwartung im Skript nimmt seitdem beide Sätze an, den Status prüft es in der Datenbank).
- Nach backend 3 keine dritte Prüfrunde: Die Änderung ist die von critical vorgeschlagene; Gegenproben und Browsermessung mit einem Link anderer Form grün.

### Blocked tool calls
- docs 1: `sed -i` auf ARCHITEKTUR.md und docs/fehlerarchiv.md vom Worker-Guard abgelehnt → Der Worker änderte dieselben Stellen danach mit Edit. Eigene Pfade, Inhalt harmlos; genannt, weil es dasselbe auf anderem Weg war.
- backend 1, 2, 3, frontend 1, critical 1, 2: keine laut Bericht → Audit-Log gelesen: keine Ablehnung

### Review
Diff r1: concerns, 1 a (Lesefehler überging die Mitzeichnung), 6 h → geschlossen (r2). r2: pass, 3 h → N1 bis N3 behoben.

### Findings routed
- ath-6oil, ath-cwae, ath-ck23, ath-ksuk, ath-5fem (h).

### Autopilot decisions
not under autopilot

### CI
- GitHub gesperrt (ath-ruq). Lokal an 1007061: tsc, 157 von 157 Testskripten; `next build` exit 0. Belege: evidence/ath-03c/lead.
- Gate B: offen, wartet auf HG (Kleinigkeiten: kein Merge ohne Ja).

### Documentation
- docs 1; Nachtrag zu N1 und Geräteergebnis vom Lead.

### Specialist reports

## Backend report — ath-03c (mit ath-eik, ath-aap 1, ath-6aw), Pass 1

Did:
1. **ath-03c** `src/app/admin/progress/vbg/consent-actions.ts`: `grantConsent` und `revokeByToken` laufen jetzt über `guard` (lib/actionGuard). Keine Datenbankmeldung mehr an Personen ohne Anmeldung, nur feste Sätze nach Zustand (Konstanten `GRANT_NICHT`, `GRANT_UNBEKANNT`, `WIDERRUF_NICHT`, `WIDERRUF_UNBEKANNT`; Regel `offenNach(e, schreibenBegonnen)`). Ins Server-Protokoll schreibt `guard` nur Vorgang und Code (`Server-Action fehlgeschlagen: grantConsent 42501`), keinen Link, keinen Namen, keine Meldung. Dazu, weil sonst ein falscher Satz entsteht: Das Lesen des Links geht über `s.lies`. Vorher hieß ein Lesefehler „Dieser Link ist nicht gültig.“, jetzt „Nicht gespeichert/Nicht widerrufen …“. Ein Wurf beim Widerrufsnachweis wird abgefangen (`nachweisCode`), damit ein gültiger Widerruf nicht als „Ergebnis unbekannt“ gemeldet wird. Die Meldung „Ergebnis unbekannt“ kommt nur, wenn das Schreiben schon begonnen hatte.
   Über den Wortlaut des Plans hinaus (mitgemacht, weil sonst eine falsche Einwilligung entsteht): In `grantConsent` gehen das Lesen von `birthdate` und das Lesen der aktiven Fassung über `s.lies`. Vorher galt ein Lesefehler als „kein Geburtsdatum“, und dann war keine Mitzeichnung der Minderjährigen nötig. Eine Einwilligung konnte so ohne diese Mitzeichnung als `granted` gespeichert werden, oder ohne `text_id`. Das Lesen gehört zum Umbau in `guard`. HG oder der Lead kann es mit einer Zeile zurücknehmen.
2. **ath-eik** `src/app/akte/actions.ts` `markUebergabeRead`: läuft über `schreibAktion` mit dem neuen Schritt `s.geaendert(…, "Übergabe", "als gelesen markiert")`. Das Ändern geht mit `{ count: "exact" }`. Bei 0 Zeilen gibt es eine Absage mit Satz. `revalidate` läuft auch nach einem Fehler (`danach`). Neu in `src/lib/actionGuard.ts`: `Schritte.geaendert(antwort, x, verb = "geändert")`, gebaut wie `geloescht`: 0 Zeilen sind ein `SchrittFehler` mit fertigem Satz, fehlende Anzahl heißt „Ergebnis unbekannt“. `count` statt `.select()`, weil `.select()` dazu das Leserecht auf die geänderte Zeile bräuchte.
3. **ath-aap (1)** Neu: `src/lib/vbg/consentTextServer.ts` mit `getSupersededAfter()`, ohne "use server". Der Lader liest mit dem Zugang des Nutzers statt mit dem Dienstschlüssel; 0092 erlaubt jeder angemeldeten Person das Lesen. Ein Lesefehler wirft jetzt, nur mit dem Code, statt still `null` zu liefern. Aus `text-actions.ts` ist die Funktion entfernt. Einziger Aufrufer: `src/app/admin/progress/vbg/page.tsx`. Dort habe ich den Import geändert, weil das Verschieben es erzwingt: ein Importblock wird zu zwei Zeilen (eine Datei von frontend, genannt wie im Brief verlangt).
4. **ath-6aw** `src/lib/auth.ts`: `"keine-zeile"` führt auf `/expired` statt auf `/login`. Die Typ-Absicherung `if (!row)` führt ebenfalls auf `/expired`. Die Doku-Kommentare in `src/lib/auth/zugangGesperrt.ts` sind nachgezogen (nur Kommentar, keine Logik). Vorher geprüft: `/expired` ergibt für ein Konto ohne Profilzeile keine Schleife. Die Middleware lässt ein gültiges Token auf `/expired` durch. Die Seite und ihr Lader (`lib/cycle/zuruecknehmenServer`) rufen keinen Wächter und kein `redirect`, und sie lesen kein Profil, sondern nur `auth.getUser()` und dann Freigaben nach Kennung. Ohne Profil kommt „gelesen“ ohne Freigaben, „keine-sitzung“ oder „nicht-lesbar“, nie eine Weiterleitung. „Abmelden“ (`SignOutForm` → `/auth/signout`) löscht die Cookies auch dann, wenn `signOut()` scheitert. Das ist Lesen des Quelltexts, kein Lauf im Browser; den Lauf liefert der Device check.

Tests (jeweils mit Gegenproben, die an der genannten Prüfung rot werden müssen):
- `scripts/test-vbg-consent-aktionen.mjs`: neuer Teil D mit der echten Datei gegen die Attrappe. Die Attrappe kann jetzt `update().eq()`, und es gibt Lesefehler je Tabelle (`aendern`, `zeile`, `profilFehler`, `textFehler`). Dazu 10 neue Gegenproben M9–M18.
- `scripts/test-uebergabe-gelesen.mjs` (neu): die echte `markUebergabeRead` mit dem echten `actionGuard` gegen eine Attrappe. Gegenproben: G1 alter Stand, G2 ohne `count`, G3/G4 kaputtes `geaendert` in lib/actionGuard.
- `scripts/test-actionguard.mjs`: Fälle für `geaendert` (1, 2, 0 Zeilen, ohne Anzahl, Fehler, ohne Antwort, nach einem Schritt). Die Textprüfung `...hinweisWenn(!!nachweisErr)` heißt jetzt `nachweisCode`.
- `scripts/test-vbg-fassung.mjs` (neu): Kein "use server"-Endpunkt exportiert `getSupersededAfter`, auch nicht als Weiterreichung. Der Lader hat kein "use server", und jeder Aufrufer importiert aus dem Lader. Dazu ein Laufzeittest des Laders (Wert, null, Wurf mit Code ohne Meldung, Zugang des Nutzers) und 7 Gegenproben.
- `scripts/test-zugang-gesperrt.mjs`: Die Weiche nach dem eigenen Profil ist jetzt die Funktion `weiche(t)`: „keine-zeile → /expired“, und nach dem Lesen führt kein `redirect("/login")` mehr. Gegenproben am Stand vor ath-6aw und an `if (!row) → /login`. Abschnitt 3b ist auf `/expired` nachgezogen.
- `scripts/test-schreibpruefung.mjs`: `geaendert` steht unter den prüfenden Schritten, in der Menge und in der Textregel, dazu im heilen Beispiel „schrittprotokoll“.

Why: Plan „### Backend“ 1–4. In `grantConsent` muss ich den Zustand (nicht geschrieben / offen) kennen, um einen festen Satz statt der Meldung zu geben; `guard` liefert genau das und schreibt nur den Code ins Protokoll. Ein neuer Satzbaustein für 0 geänderte Zeilen gehört nach lib/actionGuard neben `geloescht` (Satz 1: dort steht schon „schon weg oder keine Berechtigung …“), nicht als dritte Fassung in die Aktion. In `markUebergabeRead` habe ich bewusst kein `darfAthlet(me, playerId)` ergänzt: `playerId` kommt vom Aufrufer und ist nicht an `noteId` gebunden. Die Prüfung sähe aus wie eine Sperre, ohne eine zu sein. Die Sperre ist die Zeilenregel auf `injury_notes`, weil die Aktion mit dem Zugang des Nutzers schreibt. Genau deshalb zählt jetzt die Anzahl.

Evidence:
- `npx tsc --noEmit`: keine Ausgabe, Exit 0. In jedem Lauf von check.mjs außerdem „Typen … ok“.
- `node scripts/test-vbg-consent-aktionen.mjs` mit ZEIGE=1: `OK – 213 Pruefungen gruen`. Jede der 18 Gegenproben wird an ihrer Pflichtprüfung rot (Ausgabe je Gegenprobe gelesen), z. B. M14 „grantConsent Link lesen scheitert: Nicht gespeichert“, M18 „revokeByToken Nachweis wurf: Erfolg mit Hinweis“.
- `node scripts/test-uebergabe-gelesen.mjs` mit ZEIGE=1: `OK – 43 Pruefungen gruen (4 Gegenproben)`. G1 rot u. a. an „0 Zeilen: Absage mit Satz“, G2 an „Athletiktrainer 1 Zeile: Erfolg“, G3 an „0 Zeilen: Absage mit Satz“, G4 an „ohne Anzahl: Ergebnis unbekannt, kein Erfolg“. G4 war im ersten Lauf grün, weil die Attrappe den Fall „Antwort ohne Anzahl“ nicht kannte. Den Fall habe ich ergänzt, danach wurde G4 rot (Satz 4).
- `node scripts/test-actionguard.mjs`: `OK – 117 Pruefungen gruen`. Vorher war sie rot an „revokeByToken setzt hinweis“: alte Textprüfung `nachweisErr`, nachgezogen.
- `node scripts/test-vbg-fassung.mjs`: `OK – 12 Pruefungen gruen (7 Gegenproben)`.
- `node scripts/test-schreibpruefung.mjs`: `OK – 49 Pruefungen gruen (627 Dateien, 1941 Funktionen; 49 Aktionsdateien, 0 Ausnahmen)`. Vor dem Eintrag von `geaendert` war sie rot mit „src/app/akte/actions.ts:389 markUebergabeRead – an s.geaendert uebergeben“. Das ist zugleich die Gegenprobe für den Eintrag.
- `node scripts/check.mjs vbg` GRUEN (5 Skripte), `akte` GRUEN (4), `actionguard` GRUEN (1), `uebergabe` GRUEN (1), `aktions` GRUEN (1), `ladezeit` GRUEN (1), `belege` GRUEN (1), `heute` GRUEN (2).
- `node scripts/check.mjs zugang`: **ROT, 1 von 6**. Genau eine Prüfung: `FAIL src/app/page.tsx: Weiche nach dem eigenen Profil: "keine-zeile → /expired, danach | nach dem Lesen kein Ausgang nach /login" != ""`. Das ist gewollt: `app/page.tsx` gehört frontend (Plan „### Frontend“: ath-6aw nachziehen). Die Zeile wird grün, sobald dort Zeile 31 und Zeile 33 auf `/expired` stehen. lib/auth.ts besteht dieselbe Prüfung. Die Gegenproben an lib/auth.ts sind grün, sie werden also an ihren Regeln rot.
- Nicht gelaufen: der volle `node scripts/check.mjs` (laut Brief nicht), `next build`, `next lint`, alles gegen den lokalen Stack (`angriffe.mjs`, `datenschutz/pruefe.mjs`), der Browser.
- Mechanische Suche aller Aufrufer (Halb umgestellt): `markUebergabeRead` → nur `components/akte/InjuryDetailView.tsx:776` (frontend, liest `r.ok`/`r.message` über `melde`). `getSupersededAfter` → nur `admin/progress/vbg/page.tsx` (umgestellt). `grantConsent` → `components/vbg/ConsentForm.tsx`, `revokeByToken` → `components/vbg/RevokeForm.tsx` (beide lesen `ok`, `message`, bei RevokeForm auch `hinweis`). `"keine-zeile"` → lib/auth (umgestellt), `app/page.tsx` (frontend, offen), `nickname/actions.ts` (gibt einen Satz zurück, keine Weiterleitung, unverändert richtig). `redirect("/login")` in src nach dem Lesen eines Profils gibt es nur noch in `app/page.tsx:31` und `:33`.

### Vertrag für frontend

**grantConsent(input)** → `ConsentResult`, wirft nie.
- Erfolg: `{ ok: true, message: "Unterschrift erfasst. Es fehlt noch mindestens eine weitere.", complete: false, missing: […] }` oder `{ ok: true, message: "Vielen Dank – die Einwilligung ist vollständig erfasst.", complete: true, missing: [] }`. Unverändert.
- Eingabe und Zustand des Links, unverändert: „Bitte die Einwilligung bestätigen.“, „Bitte den vollständigen Namen angeben.“, „Dieser Link ist nicht gültig.“ (nur noch, wenn es den Link wirklich nicht gibt), „Diese Einwilligung wurde widerrufen.“, „Diese Einwilligung ist bereits vollständig.“, „Dieser Link ist abgelaufen.“, „Bitte das Verhältnis angeben.“, „Für minderjährige Spieler:innen wird die Einwilligung einer erziehungsberechtigten Person benötigt.“
- NEU, nichts geschrieben (Datenbank hat geantwortet, oder ein Lesefehler vor dem Schreiben): `{ ok: false, message: "Nicht gespeichert. Bitte später erneut versuchen." }`. Gehört an die Stelle der Fehlermeldung im Formular. Erneut absenden ist sicher.
- NEU, offen, ob geschrieben (keine Antwort auf das Schreiben, oder ein Wurf ab dem Schreiben): `{ ok: false, message: "Ergebnis unbekannt: Ob die Unterschrift gespeichert wurde, ist offen. Bitte den Link erneut öffnen – er zeigt den Stand." }`. Die Meldung beginnt immer mit „Ergebnis unbekannt:“. Sie darf nicht wie „gescheitert“ aussehen (sie ist kein Fehler mit „nochmal“), und sie ist kein Erfolg. Dieselbe Darstellung wie bei einer verlorenen Antwort im Browser (`lib/aktionsAntwort`). Ob die Seite dafür den Präfix liest oder den Satz durchreicht, entscheidet frontend. Ein eigenes Feld gibt es nicht.
- Kommt im Browser gar keine Antwort an (Promise verworfen, `undefined`), ist das frontends Fall über `lib/aktionsAntwort` (Plan „### Frontend“). Der Server kann das nicht melden.

**revokeByToken(token, note)** → `ConsentResult` mit `hinweis?`, wirft nie.
- `{ ok: true, message: "Die Einwilligung ist widerrufen." }` (ohne `hinweis`)
- `{ ok: true, message: "Die Einwilligung ist widerrufen. Der zusätzliche Nachweis konnte nicht gespeichert werden; der Widerruf gilt trotzdem.", hinweis: true }`. Jetzt auch bei einem Wurf beim Nachweis. Anzeige wie bisher als Erfolg mit Hinweis.
- `{ ok: true, message: "Die Einwilligung war bereits widerrufen." }`, unverändert.
- `{ ok: false, message: "Ungültiger Link." }` / `"Dieser Link ist nicht gültig."`, unverändert.
- NEU: `{ ok: false, message: "Nicht widerrufen. Bitte später erneut versuchen." }`. Ersetzt „Nicht widerrufen: <Datenbankmeldung>. …“ und den früheren „Link ungültig“ bei einem Lesefehler.
- `{ ok: false, message: "Ergebnis unbekannt: Ob der Widerruf angekommen ist, ist offen. Bitte den Link erneut öffnen – er zeigt den Stand." }`. Der Wortlaut ist unverändert, er kommt jetzt auch bei einem Wurf ab dem Schreiben.

**markUebergabeRead(noteId, playerId)** → `AkteResult`, wirft nie (außer der Weiterleitung von `requireUser`).
- `{ ok: true, message: "Als gelesen markiert." }`
- `{ ok: false, message: "Keine Berechtigung." }` (Rolle)
- NEU bei 0 Zeilen: `{ ok: false, message: "Übergabe wurde nicht als gelesen markiert: schon weg oder keine Berechtigung. Bitte die Seite neu laden und prüfen." }`. Gehört an die Übergabe in `InjuryDetailView`, als Absage, nicht als Erfolg.
- Fehler mit Antwort: `"Nicht gespeichert. Übergabe ändern fehlgeschlagen: <Meldung>."`. Für angemeldete Betreuer bleibt die technische Meldung dabei, das ist die Hauskonvention von `meldungNachFehler`.
- Ohne Antwort oder ein Wurf: `"Ergebnis unbekannt. Bitte die Seite neu laden und prüfen. Meldung: …"`.
- Akte und `/hub` werden in jedem Fall neu geladen (`danach`), auch nach einer Absage.

**requireUser (lib/auth)**: Ein Konto mit gültiger Sitzung und ohne Profilzeile landet auf `/expired` („Kein Zugang“, „Abmelden“). **app/page.tsx (frontend):** Zeile 31 `if (lesen === "keine-zeile") redirect("/login")` und Zeile 33 `if (!profile) redirect("/login")` müssen auf `/expired`. Bis dahin ist `test-zugang-gesperrt.mjs` an genau dieser Prüfung rot (siehe Evidence).

**getSupersededAfter**: Import jetzt `import { getSupersededAfter } from "@/lib/vbg/consentTextServer";`, schon in `admin/progress/vbg/page.tsx` gesetzt. Sichtbar ändert sich nur der Fehlerfall: Ein Lesefehler zeigt die Fehlerseite der Route (wie beim Lesen von `vbg_consents` auf derselben Seite), statt alle Einwilligungen still als „nicht überholt“ zu zeigen.

Questions raised:
- (Datenschutz, an critical) `grantConsent`: Bis jetzt konnte ein Lesefehler beim Geburtsdatum eine Einwilligung für eine Minderjährige ab 14 **ohne deren Mitzeichnung** als `granted` speichern, und ein Lesefehler bei der Fassung ohne `text_id`. Ich habe beides im Diff geschlossen (s. o.). Offen und Vermutung: ob es in der echten Datenbank solche Zeilen gibt. Ich kann das nicht prüfen. Diese Abfrage bestätigt oder widerlegt es, ohne jede Änderung: `select count(*) filter (where status = 'granted' and text_id is null) as ohne_fassung, count(*) filter (where status = 'granted' and scope = 'guardian' and minor_cosign_name is null) as ohne_mitzeichnung from public.vbg_consents;`. Die zweite Zahl umfasst auch Erteilungen, bei denen die Mitzeichnung nicht nötig war (unter 14, andere Einstellung). Sie ist eine Obergrenze, kein Befund.
- (an den Lead) Ob PostgREST für ein `PATCH` mit `Prefer: count=exact` eine Anzahl liefert, habe ich nicht gemessen, weil ich nichts gegen den lokalen Stack tun darf. Die Löschwege der App nutzen dasselbe für `DELETE`. Fehlt die Zahl, sagt `markUebergabeRead` immer „Ergebnis unbekannt …“ statt „Als gelesen markiert.“. Das ist kein falscher Erfolg, aber falsch. Der Device check „Übergabe als gelesen markieren“ zeigt es; eine Probe von storage gegen den lokalen Stack würde es vorher klären.

Blockers: keine.

Blocked tool calls: keine.

Befunde (nicht gebaut; Vorschläge für Beads, der Lead entscheidet):
- F1 (h, Files: `src/app/admin/progress/vbg/consent-actions.ts`): `getConsentByToken` und `getRevokeInfo` (Lader der öffentlichen Seiten) verwerfen Lesefehler. Bei einem Ausfall sehen Eltern „Dieser Link ist nicht gültig.“, obwohl der Link gültig ist. Das ist derselbe falsche Satz wie der in ath-03c behobene, nur beim Öffnen statt beim Absenden. Size S. Klasse h, weil es nur bei einem Ausfall auftritt und keinen Zugriff über eine Grenze öffnet.
- F2 (h, Zweite Antwort, Files: `src/app/admin/progress/vbg/export-actions.ts`): Der Export liest den Zeitpunkt `material_change` selbst (Zeile 184), ohne Fehlerprüfung. Ein Lesefehler heißt dort „nie geändert“, und überholte Einwilligungen gelten im Export als gültig. Die Datei war für diesen Pass gesperrt. Fix: `getSupersededAfter` aus `lib/vbg/consentTextServer` rufen. Size S. Klasse h nach heutigem Stand. Ob ein Export mit überholter Einwilligung Klasse a wäre, entscheidet critical oder HG.
- F3 (h, Files: `src/app/page.tsx`, frontend): `if (!user) redirect("/login")` nach `auth.getUser()` (Netz), während die Middleware mit `getClaims()` (lokal bei asymmetrischen Schlüsseln) prüft. Wird das Konto im Anmeldedienst gelöscht, solange die Sitzung offen ist, sagt die Middleware „angemeldet“ und die Seite „nicht angemeldet“: wieder die Schleife `/` ↔ `/login`, über einen anderen Zweig als ath-6aw. Vermutung, ungeprüft, welche Schlüsselart das echte Projekt nutzt (so steht es schon im Bead ath-6aw). lib/auth nutzt `getClaims()` und hat das Problem nicht.
- F4 (h, Files: `consent-actions.ts`): `loadSettings`/`clubOfPlayer` verwerfen Lesefehler auch in `grantConsent`. Die Ersatzwerte sind die strengen: zweite Unterschrift nötig, Mitzeichnung ab 14. Ein Ausfall verlangt also eher eine Unterschrift zu viel als eine zu wenig. Genannt, nicht geändert, weil die Helfer auch `requestConsent` und `getConsentByToken` bedienen.

Für den docs-Pass (ARCHITEKTUR.md, nicht meine Pfade):
- Zeile 25 (`lib/auth/zugangGesperrt`): `"keine-zeile"` → `/expired` statt `/login`, seit ath-6aw. Gerufen von `lib/auth`, `app/page.tsx` (nach frontend).
- Neue Zeile: **Seit wann decken erteilte VBG-Einwilligungen den Text nicht mehr ab?** → `lib/vbg/consentTextServer` — `getSupersededAfter()`. Lader ohne "use server", Zugang des Nutzers, wirft bei einem Lesefehler. Gerufen von `/admin/progress/vbg`. Zweite Stelle: `export-actions.ts` (F2).
- `lib/actionGuard`: neuer Schritt `geaendert` (Ändern einer Zeile; 0 Zeilen sind kein Erfolg, `{ count: "exact" }`), neben `geloescht`.
- `docs/grosses-update.md`: nur Code, keine Migration, keine Reihenfolge.

Geänderte Dateien: `src/app/admin/progress/vbg/consent-actions.ts`, `src/app/admin/progress/vbg/text-actions.ts`, `src/app/admin/progress/vbg/page.tsx` (nur Import, frontends Datei, erzwungen), `src/app/akte/actions.ts`, `src/lib/actionGuard.ts`, `src/lib/auth.ts`, `src/lib/auth/zugangGesperrt.ts` (nur Kommentar), neu `src/lib/vbg/consentTextServer.ts`; `scripts/test-actionguard.mjs`, `scripts/test-schreibpruefung.mjs`, `scripts/test-vbg-consent-aktionen.mjs`, `scripts/test-zugang-gesperrt.mjs`, neu `scripts/test-uebergabe-gelesen.mjs`, `scripts/test-vbg-fassung.mjs`. Nichts committet, nichts gelöscht. Die Testskripte schreiben nur in `os.tmpdir()`, wie die vorhandenen. Nichts angefasst unter `src/lib/zugang/**`, `src/app/change-password/**`, `src/app/consent/**`, `src/lib/hub.ts`, `src/lib/data/teams.ts`, `src/lib/cockpit.ts`, `src/lib/acwrModel.ts`, `export-actions.ts`.

## Backend report — ath-03c, Pass 2 (Befunde aus critical Runde 1)

Did:
1. **(a) `grantConsent` liest Verein und Einstellungen geprüft.** `src/app/admin/progress/vbg/consent-actions.ts`: `clubOfPlayer(admin, playerId, s?)` und `loadSettings(admin, clubId, s?)` bekommen das Schrittprotokoll als optionalen dritten Wert. Ist es da, geht jedes Lesen über `s.lies` („Mannschaft lesen“ = `profiles.team_id`, „Verein lesen“ = `teams.club_id`, „Einstellungen lesen“ = `vbg_controller_settings`). `grantConsent` gibt `s` an beide weiter. `requestConsent` und `getConsentByToken` rufen die Helfer ohne `s`, sie verhalten sich wie vorher (siehe Befunde).
   **Jedes Lesen in `grantConsent` und was bei einem Fehler geschieht** (Stand nach Pass 2, Zeilen in consent-actions.ts):
   | # | Lesen | Zeile | bei Fehler mit Antwort (Code) | ohne Antwort (`code: ""`) | Wurf |
   |---|---|---|---|---|---|
   | – | Formprüfung des Links (kein Lesen) | 452 | – | – | – |
   | 1 | Link prüfen (`vbg_consents` nach `token`, `*`) | 459 | „Nicht gespeichert …“, kein Schreiben | dasselbe | dasselbe |
   | 2 | Mannschaft lesen (`profiles.team_id`) | 76, über 519 | dasselbe | dasselbe | dasselbe |
   | 3 | Verein lesen (`teams.club_id`) | 84, über 519 | dasselbe | dasselbe | dasselbe |
   | 4 | Einstellungen lesen (`vbg_controller_settings`) | 100, über 517 | dasselbe | dasselbe | dasselbe |
   | 5 | Alter lesen (`profiles.birthdate`) | 525 | dasselbe | dasselbe | dasselbe |
   | 6 | Fassung lesen (`vbg_consent_texts`, nur bei Vollständigkeit) | 551 | dasselbe | dasselbe | dasselbe |
   | 7 | Stand lesen (`vbg_consents.status` nach `id`, nur nach einem Ändern mit 0 Zeilen) | 592 | „Nicht gespeichert …“ (0 Zeilen heißt: nichts geschrieben) | dasselbe | dasselbe |
   `headers()` liest nichts aus der Datenbank. Kein Lesen liefert mehr einen Ersatzwert, auf dem die Antwort aufbaut. Ersatzwerte gibt es nur noch für einen fehlenden Wert, der kein Fehler ist: Athlet ohne Mannschaft, Mannschaft ohne Verein, Verein ohne Einstellungen. Dann gelten 14 und „zweite Unterschrift nötig“ wie vorher. Ein Link kann nur entstehen, wenn die Einstellungen vollständig sind (`requestConsent` → `checkControllerCompleteness`). Ob ein Verein sie danach löschen kann, habe ich nicht geprüft.
2. **(h) `Schritte.pruefen` sieht den HTTP-Status der Antwort.** `src/lib/actionGuard.ts`: `ohneAntwort(error, antwortStatus?)`. Der Status der Antwort zählt nur, wenn der Fehler **keinen** Code trägt (Gatewayseite, JSON eines Gateways). Mit Code (SQLSTATE, PGRST…) hat PostgREST oder Postgres selbst geantwortet. Das gilt auch bei 503/504 (PGRST002/003), und dann bleibt es „nicht gespeichert“. `pruefen` reicht `antwort.status` weiter; `alle` und `stueckweise` gehen durch `pruefen` und bekommen das mit. Kopfkommentar und Doku an `ohneAntwort` nennen den Anlass.
3. **(h) Teil D: Jedes Lesen scheitert auch ohne Antwort.** Siehe Tests.
4. **(h) Kommentar in `src/lib/vbg/consentTextServer.ts` richtiggestellt:** `export-actions.ts` prüft `matErr` und wirft (seit 293d809). Übrig bleibt nur, dass die Frage dort ein zweites Mal beantwortet wird.
5. **(h) `grantConsent` schreibt nur, solange die Einwilligung offen ist, und zählt.** Das Ändern lautet jetzt `.update(patch, { count: "exact" }).eq("id", row.id).eq("status", "pending")` und läuft über `s.geaendert` (lib/actionGuard, Pass 1). Die Zustände stehen in 0091:26-27: `pending`, `granted`, `revoked`. Kein Code und keine Migration setzt eine Zeile auf `pending` zurück (grep: `status: "pending"` nur beim Anlegen in `requestConsent`; die Migrationen ändern nur `proof_ip`/`proof_user_agent`, 0093:116-117, 0159:198-199). Eine Teilunterschrift setzt keinen Status, die Zeile bleibt `pending` und wird getroffen. Bei 0 Zeilen fängt `grantConsent` genau den `SchrittFehler` mit Code `0-zeilen` ab, liest den Stand nach `id` neu und gibt den festen Satz, der passt. Die Sätze kommen aus einer neuen Funktion `absageNachStand`, die auch die Prüfung vor dem Schreiben nutzt, damit es dieselben Sätze bleiben: widerrufen → „Diese Einwilligung wurde widerrufen.“, erteilt → „Diese Einwilligung ist bereits vollständig.“, gelöscht → „Dieser Link ist nicht gültig.“, noch offen → „Nicht gespeichert. Bitte später erneut versuchen.“. Fehlt die Anzahl, kommt „Ergebnis unbekannt …“. `revokeByToken` bleibt beim Ändern nach `id` allein, ohne Bedingung: Ein Widerruf gewinnt immer.
6. **(h) Formprüfung des Links ohne Lesen.** Neu ist `istLinkForm(t)` = `/^[A-Za-z0-9_-]{43}$/`, direkt neben `newToken` (32 Byte base64url = 43 Zeichen ohne `=`). Sie steht in `grantConsent` vor `guard` und in `revokeByToken` nach der unveränderten Prüfung auf weniger als 20 Zeichen. Bei falscher Form kommt „Dieser Link ist nicht gültig.“, und gelesen wird nichts.
   **Herleitung und Beleg, dass ältere Links keine andere Form haben:** Tabelle, Migrationen 0091–0093 und `newToken` kamen im selben Commit (ba43649, v1.24.0), mit genau diesem Körper (`randomBytes(32).toString("base64url")`, gelesen in `git show ba43649:src/app/admin/monitoring/vbg/consent-actions.ts`). Die Suche `git log --all -G "randomBytes|base64url|token:|revoke_token:"` über beide Pfade der Datei findet nur ba43649, 39da5a7 (ath-04b, nur eingerückt, gelesen) und a6adf83 (Pass 1). `token` einer offenen Einwilligung und `revoke_token` kamen also immer aus `newToken`. Der Widerruf durch den Verein und der Nachweis tragen `token = "revoked:<newToken>"` und keinen `revoke_token`; das ist kein einlösbarer Link. Keine Migration schreibt `token` oder `revoke_token` (grep über `supabase/`: nur die beiden Löschläufe für die Nachweisdaten). `scripts/sicherheit/angriffe.mjs` legt Zeilen mit `probe-token-…` an, nur am lokalen Stack.
   **Was ich nicht beweisen kann:** Vor 0160 durfte jeder Betreuer der Mannschaft über die Schnittstelle Zeilen mit beliebigem `token` schreiben (Policy `vbg_consents_write`, 0091). Auch HG kann im SQL-Editor Zeilen angelegt haben. Solche Zeilen kämen weder aus dem Code noch aus einer Migration. Dass es sie in der echten Datenbank gibt, ist eine Vermutung, ich kann sie nicht prüfen. Diese Abfrage bestätigt oder widerlegt sie: `select count(*) filter (where token !~ '^[A-Za-z0-9_-]{43}$' and token not like 'revoked:%') as token_andere_form, count(*) filter (where revoke_token is not null and revoke_token !~ '^[A-Za-z0-9_-]{43}$') as widerruf_andere_form from public.vbg_consents;`. Ist eine der beiden Zahlen größer als 0, bekäme der Link einer solchen Zeile jetzt „nicht gültig“. Der Code ist im Rahmen des Briefs (Migrationen und Code) belegt, darum habe ich die Prüfung gebaut. Wenn der Lead die Abfrage abwarten will, nimmt er die beiden Zeilen 452 und 671 heraus; die Gegenproben M29/M30 werden dann rot und müssen mit heraus.

Tests:
- `scripts/test-vbg-consent-aktionen.mjs`:
  - Die Attrappe kann jetzt mehr:
    - jedes Lesen einzeln scheitern lassen (`lesen: { "<tabelle>(<spalten>)": art }`), mit Code, ohne Antwort oder mit Wurf;
    - das Ändern zählen wie PostgREST, mit `count: "exact"` nur die Zeilen, auf die alle `.eq` passen;
    - einen Stand beim Ändern setzen, der vom gelesenen abweicht (`danach`): Widerruf, Abschluss, Löschung dazwischen;
    - antworten wie postgrest-js, mit `status` auf der Antwort, Gatewayseite ohne `code`, Netzfehler mit `code: ""` und `status: 0`.
  - Die Links der Tests haben jetzt die echte Form (43 Zeichen).
  - Neue Fälle:
    - **jedes** Lesen (Link, Mannschaft, Verein, Einstellungen, Alter, Fassung, Stand, Widerrufslink) mit „fehler“ und „ohneAntwort“;
    - Verein mit `minor_cosign_age: 12` und eine Athletin, die heute 13 ist. Das Geburtsdatum wird aus dem Berliner Tag berechnet, der 13. Geburtstag liegt 60 Tage zurück. Das Alter wird als Vorbedingung gegen `lib/alter.alterAm` geprüft. Normalfall: „es fehlt ihre Mitzeichnung“, nicht erteilt. Scheitern Mannschaft, Verein oder Einstellungen (fehler, ohneAntwort, wurf): „Nicht gespeichert“ und kein Schreibaufruf;
    - Gateway beim Schreiben für beide Aktionen: 504 HTML, 502 JSON und 522 HTML ohne Code ergeben „Ergebnis unbekannt“. Postgres 500 mit Code, PGRST002 mit 503, PGRST003 mit 504, 500 HTML und 403 mit Code bleiben „Nicht …“;
    - Widerruf, Abschluss und Löschung dazwischen, je bei erster und letzter Unterschrift: der passende Satz, genau ein Ändern mit beiden Bedingungen, der Stand wird neu gelesen; dazu 0 Zeilen bei offenem Stand und das Ändern ohne Anzahl;
    - `revokeByToken` auf einer erteilten Einwilligung: widerrufen, und das Ändern geht nur nach Kennung;
    - Links: ein echter aus `randomBytes(32)` und ein fester mit `-` und `_` werden gesucht. Ohne Lesen abgewiesen: `revoked:<…>`, 44 Zeichen, 42 Zeichen, base64 mit `+/=`, 5000 Zeichen, Leerzeichen am Ende. Unter 20 Zeichen weiter „Ungültiger Link.“
  - Neue Gegenproben M19–M31 an der Aktionsdatei:
    - M19–M21: je ein Lesen ohne Prüfung;
    - M22: `s` wird nicht an die Helfer gegeben;
    - M23: acht Mal „lies → muss“, je Lesen eine;
    - M24: ohne Bedingung `pending`;
    - M25: ohne Zählung;
    - M26: 0 Zeilen gelten als Erfolg;
    - M27: kein Neulesen;
    - M28: `revokeByToken` mit Bedingung;
    - M29/M30: ohne Formprüfung;
    - M31: Formregel ohne `-_`.
  - G1/G2 an lib/actionGuard:
    - G1: der Status der Antwort wird nicht weitergegeben;
    - G2: der Status zählt auch, wenn ein Code da ist.
  - M13 hat einen neuen Anker; der Fall „Alter lesen scheitert“ trifft jetzt nur dieses Lesen. `profilFehler` träfe seit dieser Änderung schon „Mannschaft lesen“, und M15 wäre grün geblieben (erster Lauf, rot an der Gegenprobe; ich habe es so behoben).
- `scripts/test-actionguard.mjs`: `ohneAntwort` und `schreibAktion` mit der echten Antwortform von postgrest-js. Acht Antworten (Gateway 504/502/524 ohne Code; 500 mit Code, PGRST002/503, PGRST003/504, 500 HTML, 403 mit Code), je beim Schreiben („Ergebnis unbekannt.“ oder „Nicht gespeichert.“) und beim Lesen (immer „Nicht gespeichert.“). Dazu ein Fall ohne Antwortstatus, wie vorher.

**Welche Aktionen der neue Satz trifft (Punkt 2).** Jede Aktion, deren Schreibschritt über `s.muss`, `s.angelegt`, `s.geloescht`, `s.geaendert`, `s.alle` oder `s.stueckweise` läuft. Antwortet so ein Schritt mit 502/503/504/520–524/530 **ohne Code**, heißt es jetzt „Ergebnis unbekannt. …“ statt „Nicht gespeichert. …“ („Nicht gelöscht.“ bei `art: "loeschen"`). Nach einem früheren Schritt kommt „… Ob dieser Schritt ausgeführt wurde, ist unbekannt.“ dazu, nach einem Anlegen „<X> angelegt, aber: … Ob …“. In `consent-actions.ts` kommen die Sätze nach Zustand („Ergebnis unbekannt: …“). Das deckt auch den Fall, den critical außerhalb der Liste genannt hat: Nach einem 504 beim Anlegen hieß es „Nicht gespeichert“, und ein zweites Anlegen ergab einen doppelten Eintrag. Für diese Wege ist er jetzt geschlossen.
Die Liste der Vorgänge habe ich mit einem Node-Lauf über `git ls-files src` gezählt: 110 Vorgänge in 18 Dateien, gesucht nach `schreibAktion("…")` und `vorgang: "…"`. Ob jeder davon einen Schreibschritt hat, habe ich nicht einzeln geprüft; einer ohne bleibt unberührt.
- admin/blocks: createBlock, reactivateBlockPlans, adoptPlansIntoBlock, setBlockWeeks, setBlockWeekdays, addBlockMembers, deleteBlock, vorlageAnwenden, clearCells
- admin/groups: updateGroup, deleteGroup, setMembership
- admin/live: addExerciseToDay, removeExerciseFromDay, loescheEintraegeDerUebung
- admin/monitoring/tracker: undoUpload, deleteTrackerProfile, setNameMapping, forgetNameMapping
- admin/plans: createPlan, setUnitRest, addUnit, addUnitWeek, addPlanWeek, deletePlan, updatePlanMeta, deletePlans, archivePlans, restorePlans, setDayNote, setUnitLabel, removeUnit, removeWarmupFromPlanDay, updateTrainingExercise, removeTrainingExercise, ungroupTrainingExercises, updateTrainingGroup, setExerciseKey, clearDay, clearDayForRoster, applyDayTemplateForRoster, reorderTrainingExercises, moveTrainingExercise, addAlternative, removeAlternative, copyDay, copyWeekForRoster, copyWeek, copyWeekToFollowing
- admin/players: createPlayer, toggleActive
- admin/progress: deleteReferenceDataset; vbg: requestConsent, revokeConsent, grantConsent, revokeByToken
- admin/teams: createTeam, setTeamSports, setTeamAccessUntil, setTeamReference, setClubAccessUntil, setClubPhysioBooking, renameTeam
- admin/templates: createTemplate, deleteTemplate, renameTemplate, setTemplateUnitLabel, removeTemplateDay, copyTemplateDay, removeTemplateWeek, updateTemplateExercise, ungroupTemplateExercises, updateTemplateGroup, removeTemplateExercise, changeTemplateExercise, addTemplateAlternative, removeTemplateAlternative, reorderTemplateExercises, moveTemplateExercise, insertWarmupIntoTemplateDay, savePlanAsBlockTemplate
- akte: deletePhysioSession, markUebergabeRead, deleteInjuryHistory, deleteAnamnesisTemplate, deleteTestDef, deleteTestResult, deleteRehabPlanItem, deleteInjuryTodo, deleteRehabGoal
- expired: freigabeZuruecknehmen, vbgFreigabeZuruecknehmen
- hub: createTeamAsAT, renameTeamAsAT, setMatchReference, setTopUpDistances, createPlayerAsAT, setPhysioActiveAsAT, setInjuryStatus, deletePlayerAsAT, setPlayerActiveAsAT
- physio/termine: deleteAvailabilityRule, deleteException
- training: setExerciseSelection, setExerciseSelectionForPlayer, saveDayLogs, saveDayLogsForPlayer; freunde: removeFriendship; wellness: saveTagescheckin, saveZyklusTag
**Keine sichere Antwort wird unsicher:** Die neue Regel greift nur, wenn `!error.code` gilt **und** der Status der Antwort in der vorhandenen Liste `OHNE_ANTWORT_STATUS` steht. PostgREST- und Postgres-Fehler tragen immer einen Code. Ein echter 500 mit Code bleibt „nicht gespeichert“, ebenso 503/504 mit PGRST-Code, 403 mit Code und 500 ohne Code (der Status steht nicht in der Liste). Belegt durch die Fälle `postgres500`, `pgrst503`, `pgrst504`, `html500`, `rls403` und die Gegenprobe G2. Lesen bleibt nie offen (`lesen = true`). auth-js trägt seinen Status auf `error` und hat keinen `status` auf der Antwort; dafür ändert sich nichts. Direkte Aufrufer von `ohneAntwort` ohne Antwortstatus verhalten sich wie vorher (siehe Befunde).

Why: Brief Punkt 1–6 in der vorgegebenen Reihenfolge. Zu 1: Die Helfer bekommen `s` optional, statt dass `grantConsent` eine zweite Fassung von „Verein der Spieler:in“ bekommt (Satz 1). Zu 5: Die 0-Zeilen-Regel steht schon in `s.geaendert`. `grantConsent` fängt nur deren Code `0-zeilen` ab, statt die Anzahl selbst nachzuprüfen. So bleibt „ohne Anzahl → Ergebnis unbekannt“ an einer Stelle. Nach 0 Zeilen ist sicher, dass nichts geschrieben wurde. Darum setzt `grantConsent` `schreibenBegonnen` zurück, und ein Fehler beim Neulesen heißt „Nicht gespeichert“, nicht „unbekannt“. Zu 6: Die Formregel steht neben `newToken`, damit Erzeugung und Prüfung an einer Stelle stehen; Teil B prüft die Form der erzeugten Links schon mit derselben Regel (`B64URL_32`).

Evidence:
- `npx tsc --noEmit`: keine Ausgabe, Exit 0.
- `ZEIGE=1 node scripts/test-vbg-consent-aktionen.mjs`: `OK – 377 Pruefungen gruen` (Pass 1: 213). Jede Gegenprobe wird an ihrer Pflichtprüfung rot (Ausgabe je Gegenprobe gelesen), z. B.:
  - M19: rot an „13 Jahre, Verein 12, Mannschaft lesen fehler: kein Schreibaufruf, also nie erteilt“ und „grantConsent liest Mannschaft, ohneAntwort: Nicht gespeichert“;
  - M23: rot jeweils **nur** an „grantConsent liest <X>, ohneAntwort: Nicht gespeichert“ (bei Mannschaft, Verein, Einstellungen dazu der Fall der 13-Jährigen ohne Antwort);
  - M24: rot an „… Widerruf dazwischen: Diese Einwilligung wurde widerrufen.“;
  - M28: rot an „revokeByToken erteilte Einwilligung: Ändern nur nach Kennung“;
  - G1: rot an den drei Gatewayfällen je Aktion; G2: rot an `pgrst503`/`pgrst504` je Aktion.
- Erster Lauf nach dem Umbau: rot, 2 von 377. M15 blieb grün, weil `profilFehler` jetzt schon beim Lesen der Mannschaft greift; M22 erwartete Rot an einem Wurf, den die Helfer auch ohne `s` nicht verschlucken. Den Fall „Alter lesen scheitert“ habe ich auf genau dieses Lesen gesetzt und bei M22 eine andere Pflichtprüfung genommen, danach grün.
- `node scripts/test-actionguard.mjs`: `OK – 142 Pruefungen gruen` (Pass 1: 117). Gegenprobe von Hand an `src/lib/actionGuard.ts`, danach mit Edit zurückgesetzt:
  - `ohneAntwort(err)` ohne Status: `3 von 142 Pruefungen fehlgeschlagen`, rot an „Schreiben postgrest-js gateway504 / gateway502json / cloudflare524: Ergebnis unbekannt“;
  - `return typeof antwortStatus …` ohne `!error.code`: `4 von 142`, rot an „ohneAntwort postgrest-js pgrst503/pgrst504: geantwortet“ und „Schreiben postgrest-js pgrst503/pgrst504: Nicht gespeichert“.
  Diese beiden Gegenproben sind nicht im Skript abgelegt; dieselben Mutationen stehen dauerhaft als G1/G2 in `test-vbg-consent-aktionen.mjs`.
- `node scripts/check.mjs vbg`: GRUEN – tsc und 5 Testskripte. `actionguard`: GRUEN, 1. `uebergabe`: GRUEN, 1. `loeschen`: GRUEN, 1. `schreibpruefung`: GRUEN, 1.
- Nicht gelaufen: der volle `check.mjs` (laut Brief nicht), `next build`, `next lint`, alles gegen den lokalen Stack, der Browser. Die Probe `probe-grant.mjs` von critical habe ich nicht laufen lassen: Ihr Link hat 27 Zeichen und wird seit Punkt 6 ohne Lesen abgewiesen, die Probe sähe also nichts mehr. Ihre Fälle P0–P4 stehen jetzt in Teil D (13 Jahre/Verein 12, gateway504html, gateway502json).
- Mechanische Suche aller Aufrufer (Halb umgestellt):
  - `clubOfPlayer`/`loadSettings`: `requestConsent` (Z. 162-163, ohne `s`), `getConsentByToken` (344-346, ohne `s`), `grantConsent` (517-520, mit `s`).
  - `ohneAntwort`: `Schritte.pruefen` (umgestellt); direkt und ohne Antwortstatus in `admin/monitoring/tracker/actions.ts:191`, `lib/staff/aktivSchalten.ts:50` und `lib/cycle/zuruecknehmen.ts:127` (unverändert, Befund).
  - `grantConsent`/`revokeByToken`: nur `components/vbg/ConsentForm.tsx` und `RevokeForm.tsx`. Es gibt keinen neuen Satz: Nach 0 Zeilen kommen nur die drei vorhandenen Absagen mit `ok: false`, die beiden Formulare zeigen sie schon. Der Vertrag für frontend aus Pass 1 gilt unverändert.

Questions raised:
- (an den Lead, vor dem Merge zu klären) `grantConsent` hängt jetzt wie `markUebergabeRead` daran, dass PostgREST für ein PATCH mit `Prefer: count=exact` eine Anzahl im `Content-Range` liefert. postgrest-js liest sie aus (`contentRange.split("/")`, index.cjs:401-403), supabase-js bietet `update(values, { count })` an, aber gemessen habe ich es nicht: nichts gegen den Stack. Fehlt die Anzahl, sagt **jede** Unterschrift „Ergebnis unbekannt …“, und die Einwilligung ist trotzdem geschrieben. Das ist kein falscher Erfolg, aber Eltern sähen es bei jedem Absenden. Eine Probe von storage am lokalen Stack (ein PATCH mit `count: "exact"` an `vbg_consents` mit dem Dienstzugang) oder der Device check „Einwilligung unterschreiben“ muss das bestätigen, bevor es nach `entwicklung` geht.
- (Datenschutz, an critical) Die Formprüfung weist Links anderer Form ab, ohne zu lesen. Nach Code und Migrationen kann es solche Links nicht geben, aus Zeilen, die vor 0160 über die Schnittstelle oder von Hand angelegt wurden, schon. Abfrage oben unter Did 6. Die Prüfung macht keinen Widerruf unmöglich, der heute geht: Jeder `revoke_token` aus der App hat die Form.

Blockers: keine.

Blocked tool calls: keine.

Befunde (nicht gebaut; Vorschläge für Beads, der Lead entscheidet):
- F5 (h, Files: `src/app/admin/monitoring/tracker/actions.ts`, `src/lib/staff/aktivSchalten.ts`, `src/lib/cycle/zuruecknehmen.ts`): Diese drei rufen `ohneAntwort(error)` ohne den Status der Antwort. Nach einem Gateway-504 ohne Code melden sie weiter „abgelehnt“ bzw. „nicht“, wo „offen“ stimmte. Fix: `ohneAntwort(error, antwort.status)`. Size S. group:schrittprotokoll. Klasse h, weil nur ein Satz nach einem Gatewayfehler falsch ist.
- F6 (h, Files: `consent-actions.ts`): `requestConsent` und `getConsentByToken` rufen `clubOfPlayer`/`loadSettings` ohne `s`. Folgen bei einem Lesefehler: `requestConsent` sagt „Pflichtangaben … unvollständig“, ein falscher Satz, aber sicher, weil kein Link entsteht. `getConsentByToken` zeigt die fehlenden Unterschriften nach den Ersatzwerten. Die Seite kann dann bei einem Verein mit 12 die Mitzeichnung einer 13-Jährigen nicht anfordern, `grantConsent` lässt aber nichts ohne sie durch. Size S. Gehört zu F1 aus Pass 1 (Lader der öffentlichen Seiten verwerfen Lesefehler); dort mit beheben.
- F7 (h, Files: `consent-actions.ts`): Zwei Teilunterschriften gleichzeitig auf einen offenen Link, etwa die erste Person und die Mitzeichnung, rechnen beide mit dem alten Stand. Beide Zeilen werden getroffen, `.eq("status","pending")` hilft da nicht. Die Einwilligung kann dann vollständig unterschrieben sein und trotzdem auf `pending` bleiben. Das ist die sichere Richtung: Es entsteht nie „erteilt“ ohne Unterschrift. Die öffentliche Seite zeigt dann aber „nichts fehlt“ und nicht „erteilt“. Fix nur mit einer Bedingung auf die Unterschriftsfelder oder einer SQL-Funktion (storage). Size M.
- F8 (h, Files: `consent-actions.ts`): `getConsentByToken` und `getRevokeInfo` haben die Formprüfung nicht. Ein kaputter Link liest dort weiter. Das ist harmlos, eine Antwort ohne JSON wäre dort aber derselbe falsche Satz wie in F1. Mit F1 zusammen, Size S.

Für den docs-Pass (nicht meine Pfade):
- ARCHITEKTUR.md, Zeile zu `lib/actionGuard`: `ohneAntwort(error, antwortStatus?)`. Der HTTP-Status der Antwort zählt bei Fehlern ohne Code (Gateway); `Schritte.pruefen` reicht ihn weiter.
- `docs/fehlerarchiv.md`, Vorschlag: „ath-03c · `Schritte.pruefen` las den HTTP-Status nur auf `error`; postgrest-js legt ihn auf die Antwort. 110 Vorgänge meldeten nach einem Gateway-504 ‚Nicht gespeichert‘ · Prüfwerkzeug ohne Zähne / Halb umgestellt“. Dazu: „ath-03c · `grantConsent` las Verein und Einstellungen ohne Fehlerprüfung, der Ersatzwert 14 überging das Mitzeichnungsalter 12 · Leerwert als Messwert“.
- `docs/grosses-update.md`: nur Code, keine Migration, keine Reihenfolge. Vor dem großen Update `count` beim PATCH bestätigen (Questions raised).

Geänderte Dateien (Pass 2): `src/app/admin/progress/vbg/consent-actions.ts`, `src/lib/actionGuard.ts`, `src/lib/vbg/consentTextServer.ts` (nur Kommentar), `scripts/test-vbg-consent-aktionen.mjs`, `scripts/test-actionguard.mjs`. Nichts committet, nichts gelöscht, keine neue Datei im Repo. Die Testskripte schreiben nur in `os.tmpdir()`. In meinem Scratchpad liegt `ca-ba43649.ts`, eine Kopie der Datei von 2026-07-30 aus git, zum Lesen der alten Token-Erzeugung; nicht im Repo, nicht in der Scratch-Ablage des Leads. Die beiden Gegenproben von Hand an `src/lib/actionGuard.ts` habe ich mit Edit zurückgesetzt. Der Stand danach ist der, an dem alle Läufe oben grün waren (der letzte `check.mjs actionguard` lief nach dem Zurücksetzen).

## Backend report — ath-03c, Pass 3 (N1, N2, N3 aus critical Runde 2)

Did:
1. **N1: `revokeByToken` prüft nur noch die Länge, nicht mehr die Form.** `src/app/admin/progress/vbg/consent-actions.ts`:
   - Neu ist die Konstante `WIDERRUF_LINK_MAX = 200` (Z. 65), direkt unter `istLinkForm`. Ihr Kommentar sagt: `newToken` liefert 43 Zeichen, 200 lässt einem gespeicherten Link anderer Form Platz und hält die Anfrage kurz. Wo genau ein Gateway die Grenze für 414 zieht, steht dort als ungeprüft.
   - In `revokeByToken` (Z. 681-689) ersetzt `if (revokeToken.length > WIDERRUF_LINK_MAX) return { ok: false, message: LINK_UNGUELTIG };` die Zeile `if (!istLinkForm(revokeToken)) …`. Der Kommentar gibt den Grund an. Der Widerruf muss möglich bleiben (Art. 7 Abs. 3 DSGVO), auch für einen gespeicherten `revoke_token`, der nicht aus `newToken` stammt (vor 0160 über die Schnittstelle oder im SQL-Editor angelegt). Die strenge Form hätte einen solchen Link abgewiesen, während /widerruf/[token] das Formular zeigt. Die Grenze hält nur einen überlangen Link vom Lesen ab (critical Runde 1, Befund 7).
   - Die Prüfung auf weniger als 20 Zeichen („Ungültiger Link.“) steht unverändert davor.
   - `grantConsent` behält die strenge Form (Z. 463). Der Kopf von `istLinkForm` sagt jetzt: Nur `grantConsent` prüft die Form, weil eine Abweisung dort zur sicheren Seite ausfällt. `revokeByToken` prüft nur die Länge.
2. **N1, Teil D und Gegenproben:** `scripts/test-vbg-consent-aktionen.mjs`:
   - Die Liste der Links ist geteilt in `ANDERE_FORM` und `ZU_LANG`. `ANDERE_FORM` enthält `revoked:<Token>`, 44 Zeichen, 42 Zeichen, base64 mit `+/=`, Leerzeichen am Ende und 200 Zeichen. `ZU_LANG` enthält 201 und 5000 Zeichen.
   - `grantConsent` weist alle acht ohne Lesen als „nicht gültig“ ab.
   - `revokeByToken` sucht jeden Link aus `ANDERE_FORM`: genau ein Lesen, „Die Einwilligung ist widerrufen.“, Ändern auf `revoked`. Die Attrappe findet wie die Datenbank die gespeicherte Zeile.
   - `revokeByToken` weist jeden Link aus `ZU_LANG` ohne Lesen und ohne Schreiben als „nicht gültig“ ab.
   - Gegenproben:
     - M30 ist ersetzt durch M30a, M30b und M30c.
     - M30a nimmt die Längengrenze weg. Sie muss rot werden an „201 Zeichen“ und „überlang: nicht gültig, ohne Lesen“.
     - M30b setzt die strenge Form wieder ein, also den Stand von Pass 2. Sie muss rot werden an „44 Zeichen“, „revoked:<Token>“ und „200 Zeichen: gesucht und widerrufen“.
     - M30c ersetzt `>` durch `>=`. Sie muss rot werden an „200 Zeichen: gesucht und widerrufen“.
     - M31 (Formregel ohne `-_`) erwartet Rot jetzt nur noch bei `grantConsent`, weil `revokeByToken` die Formregel nicht mehr nutzt.
3. **N2: Wurf beim Neulesen nach 0 Zeilen.**
   - Die Schleife über `JEDES_LESEN` läuft jetzt mit `fehler`, `ohneAntwort` **und** `wurf`, für alle sieben Lesevorgänge in `grantConsent`, nicht nur für den Stand. Erwartet wird jedes Mal „Nicht gespeichert. …“. Ein Ändern gibt es nur beim Stand.
   - Neue Gegenprobe M32: `schreibenBegonnen = false;` nach 0 Zeilen entfernt. Sie muss rot werden an „grantConsent liest Stand, wurf: Nicht gespeichert“.
4. **N3: Erfolgsfälle für die zweite erziehungsberechtigte Person und für die volljährige Athletin.**
   - Zweite Person: Erste Person (nicht alleinsorgeberechtigt) und die Minderjährige haben gezeichnet (`NUR_ZWEITE`). Damit hängt der Fall nicht vom Alter ab. Die Abgabe ist `role: "guardian2"`.
     - Antwort: „Vielen Dank – die Einwilligung ist vollständig erfasst.“, `complete: true`, `missing: []`.
     - Geschrieben: `status: "granted"`, `guardian2_name: "Zweite Person"`, kein `signer_name` und `text_id: "text-aktiv"`.
     - Ein Ändern mit dem Dienstzugang, `eq id` und `eq status pending`, `count: "exact"`.
   - Volljährige Athletin: neues Profil `p-volljaehrig-0004`, geboren 2000-03-01, Einwilligung mit `scope: "self"`. Die Abgabe sieht aus wie das, was `ConsentForm` schickt: Rolle `guardian1`, Verhältnis „selbst“, `soleCustody: false` (ConsentForm.tsx:100-138 gelesen).
     - Antwort: derselbe Satz, `complete: true`, `missing: []`.
     - Geschrieben: `status: "granted"`, ihr Name, `signer_relation: "selbst"`, `text_id`.
     - Ein Ändern mit beiden Bedingungen und Zählung.
   - Neue Gegenprobe M33: die zweite Person wird als `signer_name` gespeichert. Sie muss rot werden an beiden Prüfungen der zweiten Person.
   - Die Prüfung „Server-Protokoll ohne Link, Athlet oder Name“ kennt jetzt auch „Zweite Person“, „Volljaehrige Athletin“, `p-volljaehrig` und die Links aus `w`.

Why:
- N1 hat der Lead entschieden. Eine Abweisung beim Widerruf schlägt zur unsicheren Seite aus: Ein Widerruf, den das Gesetz verlangt, scheitert. Darum soll die Prüfung nie einen gespeicherten Link abweisen, nur einen, der das Lesen kaputt machen könnte.
- Die Grenzfälle 200/201 und M30c binden die Grenze auf ein Zeichen genau. Sonst bliebe eine Verschärfung auf zum Beispiel 43 unbemerkt, solange nur 5000 geprüft wird.
- N2: Ein Fehler beim Lesen, mit oder ohne Antwort, kommt als `SchrittFehler` mit `unbekannt = false` und hängt nicht am Merker. Nur ein Wurf geht über `offenNach(e, schreibenBegonnen)`. Darum prüft nur der Wurf das Zurücksetzen. Die Würfe bei den anderen Lesevorgängen kosten nichts und schließen dieselbe Achse für die Lesevorgänge vor dem Schreiben.

Evidence:
- `npx tsc --noEmit`: keine Ausgabe, Exit 0.
- `env ZEIGE=1 node scripts/test-vbg-consent-aktionen.mjs`: `OK – 411 Pruefungen gruen (TZ=System)` (Pass 2: 377). Die rote Ausgabe jeder neuen oder geänderten Gegenprobe habe ich gelesen:
  - M30a: rot an „revokeByToken Link 201 Zeichen: nicht gültig, ohne Lesen | revokeByToken Link überlang: nicht gültig, ohne Lesen“, sonst an nichts.
  - M30b: rot an „revokeByToken Link …: gesucht und widerrufen“ für alle sechs Links aus `ANDERE_FORM`, sonst an nichts.
  - M30c: rot nur an „revokeByToken Link 200 Zeichen: gesucht und widerrufen“.
  - M31: rot an den `grantConsent`-Fällen, an keinem `revokeByToken`-Fall.
  - M32: rot nur an „grantConsent liest Stand, wurf: Nicht gespeichert“. Damit hat das Zurücksetzen jetzt genau eine Prüfung, die es hält.
  - M33: rot an „grantConsent zweite Person: Antwort | grantConsent zweite Person: erteilt mit ihrem Namen und der aktiven Fassung“.
  - M24 und M25 werden jetzt auch an den neuen Erfolgsfällen rot („zweite Person / volljährige Athletin: ein Ändern, nur solange offen, gezählt“), zusätzlich zu ihren Pflichtprüfungen.
  - M29: weiter rot an allen acht `grantConsent`-Fällen.
- `node scripts/check.mjs vbg`: `GRUEN – tsc und 5 Testskripte (6.6 s)`.
- Halb umgestellt, mechanisch gesucht:
  - `istLinkForm(` hat einen Aufrufer, `grantConsent`, Z. 463.
  - `WIDERRUF_LINK_MAX` steht in der Definition (Z. 65), in Z. 689 und im Kommentar Z. 53.
  - `getRevokeInfo` und `getConsentByToken` hatten keine Formprüfung und haben weiter keine (F8 aus Pass 2). Für den Widerruf passen Seite und Aktion jetzt zusammen: Beide lesen jeden Link von 20 bis 200 Zeichen. Über 200 zeigt die Seite das Formular, die Aktion sagt „nicht gültig“. Das ist nur nach meinem Lesen des Codes so, ungeprüft im Browser.
- Nicht gelaufen: der volle `check.mjs` (laut Brief nicht), `next build`, `next lint`, nichts gegen den lokalen Stack, kein Browser.

Questions raised:
- (an den Lead, für HG) Abfrage (c) im Fahrplan sagt jetzt zu viel. Für den Widerruf zählt nur noch die Länge. Vorschlag für die Widerrufszahl: `select count(*) filter (where token !~ '^[A-Za-z0-9_-]{43}$' and token not like 'revoked:%') as token_andere_form, count(*) filter (where length(revoke_token) > 200) as widerruf_zu_lang from public.vbg_consents;`. Erwartet 0 und 0. Dass es Widerrufslinks über 200 Zeichen in der echten Datenbank gibt, ist eine Vermutung, ich kann sie nicht prüfen. Diese Abfrage bestätigt oder widerlegt sie.
- (Datenschutz) Kein neues Bedenken. Die Änderung macht den Widerruf nur leichter, nie schwerer. Ein Link von 20 bis 200 Zeichen ohne passende Zeile bekommt nach einem Lesen „Dieser Link ist nicht gültig.“ wie vor Pass 2. Er findet nur eine Zeile, deren `revoke_token` genau dieser Text ist.

Blockers: keine.

Blocked tool calls: keine.

Sätze in den Dokumenten, die nicht mehr stimmen (nicht geändert, laut Brief für den docs-Pass):
- `docs/grosses-update.md`, Abschnitt „ath-03c“, Abfrage (c), Z. 5322-5337:
  - Die Spalte `widerruf_andere_form` ist für den Code nicht mehr maßgeblich.
  - Der Satz „Ist eine der Zahlen größer als 0, wird der Link dieser Zeile nach dem Update als ‚nicht gültig‘ abgewiesen, ohne dass etwas gelesen wird, auch ein Widerrufslink.“ stimmt nur noch für `token_andere_form`, also den Link der Eltern. Ein Widerrufslink anderer Form wird gesucht und widerrufen. Abgewiesen wird er nur über 200 Zeichen.
  - Vorschlag: zweite Spalte wie oben (`widerruf_zu_lang`), Satz auf „der Link der Eltern“ einschränken, dazu der Satz „Ein Widerrufslink wird bis 200 Zeichen in jeder Form gesucht (Art. 7 Abs. 3 DSGVO).“
- `docs/aenderungen.md` Z. 106, Zeile `task/ath-03c-meldungen`: „ein Link anderer Form ist ‚nicht gültig‘“ stimmt nur noch für den Link der Eltern. Vorschlag: „ein Einwilligungslink anderer Form ist ‚nicht gültig‘; ein Widerrufslink wird in jeder Form gesucht, nur ein überlanger (über 200 Zeichen) ist ‚nicht gültig‘“.
- `ARCHITEKTUR.md` Z. 32 (VBG-Einwilligung), der Satz „Ein Link, der nicht die Form von `newToken` hat (`istLinkForm`, 43 Zeichen base64url), wird ohne Lesen als ‚nicht gültig‘ abgewiesen.“ Er gilt nur noch für `grantConsent`. Vorschlag: „`grantConsent` weist einen Link, der nicht die Form von `newToken` hat (`istLinkForm`, 43 Zeichen base64url), ohne Lesen als ‚nicht gültig‘ ab. `revokeByToken` prüft nur die Länge (`WIDERRUF_LINK_MAX`, 200), damit jeder gespeicherte Widerrufslink widerrufen kann (Art. 7 Abs. 3 DSGVO).“ In derselben Zeile steht noch „Gegenproben M1–M8“. Das Skript hat inzwischen M1–M33 und G1/G2; das war schon vor diesem Pass veraltet.
- Nebenbei, nicht durch diesen Pass verursacht, aber jetzt um weitere 18 Zeilen verschoben: Der Abschnitt „0160“ in `docs/grosses-update.md` nennt Zeilennummern der Aktionsdatei, die schon vor Pass 3 nicht mehr stimmten.
  - Z. 2545 nennt „`revokeByToken` (Zeile 571)“.
  - Z. 2551 nennt `revoke_token: newToken(),` in „Zeile 180“; auf HEAD mit diesem Pass steht es in Z. 220.
  - Z. 2570 nennt „Zeilen 569, 574, 575“; `revoked_note: … "Widerruf über Widerrufslink"` steht jetzt in Z. 740.
  - Z. 2551 nennt `return randomBytes(32)…` in „Zeile 39“; das stimmt noch.
  - Vorschlag: ein h-Befund (Zeilenangaben im Fahrplan durch Zitate ersetzen) statt Nachzählen.

Geänderte Dateien (Pass 3): `src/app/admin/progress/vbg/consent-actions.ts`, `scripts/test-vbg-consent-aktionen.mjs`. Nichts committet, nichts gelöscht, keine neue Datei im Repo. Das Testskript schreibt nur in `os.tmpdir()`. Im Scratch habe ich außer diesem Bericht nichts angelegt.

## Frontend report — ath-03c (mit ath-eik, ath-aap 3, ath-6aw), Pass 1

Did:
1. `src/app/page.tsx` (ath-6aw, ath-aap 3): Zeile 31 `keine-zeile` und Zeile 33 `!profile` führen jetzt auf `/expired` statt `/login`. Das ungelesene `active` ist aus dem `select` entfernt (nichts in der Datei liest es; `eigenesProfil` wertet nur Fehlercode und `data == null` aus, die Sperre kommt über PT403). Kommentar über der Weiche nachgezogen, mit dem Anlass.
2. `src/components/vbg/ConsentForm.tsx` und `RevokeForm.tsx`: Der Aufruf von `grantConsent` und `revokeByToken` läuft in `try/catch` über `aktionsAntwort` (lib/aktionsAntwort). Ein Wurf oder `undefined` wird zu `{ ok: false, message: "Ergebnis unbekannt. Bitte prüfen." }`, also dem vorhandenen Satz. `setBusy(false)` steht im `finally`, der Knopf ist in jedem Fall wieder frei. Der Satz des Servers („Ergebnis unbekannt: …“, „Nicht gespeichert. …“) geht unverändert durch `aktionsAntwort` (hat die Form eines Ergebnisses) und wird wie bisher angezeigt. Das Aussehen ist unverändert: der vorhandene Absatz `text-sm text-red-400` bei den Formularen. Das ist dieselbe Darstellung, die `useActionResult` für „Ergebnis unbekannt“ überall sonst nutzt (ok:false, Fehlerlook). Ein eigener Look für „unbekannt“ besteht im Projekt nicht, ich habe keinen neuen gebaut.
3. `src/components/akte/InjuryDetailView.tsx` (~Zeile 776, `markUebergabeRead`): **schon richtig, nichts geändert.** Der Aufruf läuft über `melde` (`useActionResult({ still: true })`). Eine Absage (`ok:false`, der neue Satz „Übergabe wurde nicht als gelesen markiert: schon weg oder keine Berechtigung. …“) erscheint als rote `FesteMeldung` (`role="alert"`) und liest den Stand neu (`standNeuLesen`). `router.refresh()` im Knopf läuft nur bei `r.ok`. Das Häkchen „✓ gelesen“ kommt allein aus `n.read_at` der Serverdaten, es gibt keinen lokalen Zustand, der es setzen könnte. Die Meldung steht unten fest im Bild wie bei allen anderen Karten der Akte, nicht an der Zeile der Übergabe; eine eigene Anzeige an der Zeile wäre neue Oberfläche und stand nicht im Auftrag.

Why: Plan „### Frontend“ und Vertrag des backend-Berichts (Abschnitt „Vertrag für frontend“): Der Server meldet eine verlorene Antwort nicht, das ist der Fall des Browsers. `aktionsAntwort` ist die eine Antwort darauf (Satz 1); ConsentForm und RevokeForm riefen die Aktion bisher ohne Hook und ohne Auffangen, ein verworfenes Versprechen ließ den Knopf auf „Wird gespeichert…“ stehen. Typisierung: `ReturnType<typeof aktionsAntwort<ConsentResult>>` für die Union aus Ergebnis und „unbekannt“, damit `complete`/`missing` sauber gelesen werden.

Evidence:
- `npx tsc --noEmit`: keine Ausgabe, Exit 0.
- `node scripts/check.mjs zugang`: `GRUEN – tsc und 5 Testskripte (9.1 s)`. Vorher (backend-Bericht) rot an „src/app/page.tsx: Weiche nach dem eigenen Profil …“; jetzt grün. Das ist die Gegenprobe: dieselbe Prüfung war am alten Stand rot.
- `vbg`: GRUEN, 5 Testskripte. `akte`: GRUEN, 4. `aktions`: GRUEN, 1. `uebergabe`: GRUEN, 1. `design`: GRUEN, 2.
- Nicht gelaufen (laut Brief): voller `check.mjs`, `next build`, `next lint`, Browser, Stack.
- **Kein Test deckt die beiden Formulare ab** (die Testskripte kompilieren kein JSX). Dass ein Wurf/`undefined` zu „Ergebnis unbekannt“ wird und der Knopf wieder frei ist, ist nur über den Quelltext gezeigt, nicht durch eine Gegenprobe. Der Device check („Einwilligung über den Link im Normalfall“) zeigt den Normalfall; den Fall der verlorenen Antwort kann er nur mit abgeschaltetem Netz nachstellen. Vorschlag: ein Befund, die Logik in `lib/` (backend) zu ziehen oder `aktionsAntwort` in einer kleinen Hülle `rufeAktion(fn)` zu bündeln, damit sie testbar ist. Das ist Umfang über den Auftrag hinaus, nicht gebaut.
- Mechanische Suche: `grantConsent`, `revokeByToken`, `markUebergabeRead` in `src/**/*.tsx`: nur die drei genannten Aufrufer.
- Aussehen: Layout unverändert, kein eigener Blick nötig, keinen Server gestartet, `lokal-aufsetzen.mjs` nicht gelaufen, keine Demodaten angefasst.

Questions raised: none

Blockers: none

Blocked tool calls: none

Befunde (nicht gebaut; Vorschläge für Beads, der Lead entscheidet):
- F-fe1 (h, Files: `src/components/vbg/ConsentForm.tsx`, `RevokeForm.tsx`): Beide Formulare zeigen „Ergebnis unbekannt“ im roten Fehlerabsatz, also im Look eines Fehlschlags. Der Satz selbst sagt, dass es offen ist, aber die Farbe nicht. Ein eigener Look für „unbekannt“ (der bernsteinfarbene `Feedback type="hinweis"` ist für „gespeichert mit fehlendem Nebenschritt“ reserviert) wäre eine Gestaltungsfrage für HG (Skill `varianten`), nicht Teil dieses Auftrags.
- F-fe2 (h): Der Fall „verlorene Antwort“ in den beiden Formularen hat keinen Test (siehe Evidence).
- F3 aus dem backend-Bericht (`src/app/page.tsx`, `if (!user) redirect("/login")` nach `auth.getUser()` gegen `getClaims()` in der Middleware) ist weiter offen; ich habe es nicht angefasst, es lag nicht im Auftrag.

Geänderte Dateien: `src/app/page.tsx`, `src/components/vbg/ConsentForm.tsx`, `src/components/vbg/RevokeForm.tsx`. Nichts committet, nichts gelöscht.

## Documentation report — ath-03c (mit ath-eik, ath-aap 1 und 3, ath-6aw), Pass 1

Did:
- `ARCHITEKTUR.md`: (1) Zeile `lib/auth/zugangGesperrt`: `"keine-zeile"` → `/expired` statt `/login`, mit Grund (Schleife) und Hinweis, dass `/expired` keinen Wächter ruft. (2) Zeile „Wer darf eine VBG-Einwilligung schreiben …“ um die feste Antwort ohne Anmeldung erweitert (`guard`, `s.lies`, `offenNach`, `absageNachStand`, `istLinkForm`, Änderung nur bei `status = 'pending'` mit Zählung, `ConsentForm`/`RevokeForm` über `aktionsAntwort`) und um den neuen Lader `lib/vbg/consentTextServer` — `getSupersededAfter()` samt zweiter Stelle in `export-actions`. (3) Zeile `lib/actionGuard`: Schritt `geaendert` und `ohneAntwort(error, antwortStatus?)` mit der Gatewayregel in einem Satz, ohne Liste der 110 Namen, plus die drei Aufrufer ohne Status.
- `docs/aenderungen.md`: eine Zeile am Ende, etwa 1.000 Zeichen (nicht gezählt, Schätzung). „Gerät: folgt“ steht fett markiert als Lücke für den Lead. Die offenen Beads ath-6oil, ath-cwae, ath-ck23 und ath-ksuk stehen darin.
- `docs/fehlerarchiv.md`: zwei Zeilen am Ende. (1) `Schritte.pruefen` las den Status nur auf `error`, Muster „Prüfwerkzeug ohne Zähne“. (2) `grantConsent` las Verein und Einstellungen ohne Fehlerprüfung, Ersatzwert 14 gegen eingestelltes Alter 12, Muster „Leerwert als Messwert“.
- `docs/grosses-update.md`: neuer Abschnitt „ath-03c“ vor „3. Nach dem Update“: keine Migration, die neuen Sätze (Fehlerfall), die Gatewayregel in einem Satz, die Messung des Leads zu `count: "exact"` beim PATCH, die drei Abfragen (a), (b), (c), jede mit ihrer Bedeutung und ohne Aussage über echte Daten. (b): die zweite Zahl ausdrücklich Obergrenze, kein Befund. (c): erwartet 0 und 0, sonst werden solche Links nach dem Update abgewiesen, darum **vor** dem großen Update. Dazu eine Klickprobe an einem Testkonto und die Grenzen.

Why:
- Wortlaute, Funktions- und Konstantennamen aus dem Diff und den Berichten backend-1, backend-2, frontend-1 und critical-1. Nach dem Schreiben mit `git grep` gegen `src` geprüft, dass `geaendert` (Schritt in `actionGuard`, Z. 337), `ohneAntwort`, `getSupersededAfter`, `istLinkForm`, `absageNachStand` und `offenNach` existieren.
- Zahl „110 Vorgänge“: steht im Fehlerarchiv mit dem Zusatz „Zählung backend, nicht je Vorgang auf einen Schreibschritt geprüft“. Ich habe sie nicht neu gezählt. Alle anderen Zahlen (43 Zeichen, Alter 12, 13 Jahre) stammen aus backend-2 und critical-1.
- Testzahlen (377, 43, 142, 12, 49 Prüfungen) stehen nicht in den Dokumenten, nur die Namen der Testskripte.
- Die Messung des Leads zu `count: "exact"` habe ich nicht selbst gesehen; sie steht in ARCHITEKTUR.md und grosses-update.md nach seiner Angabe im Brief. Auf der echten Datenbank ist sie als Vermutung gekennzeichnet.
- Checks: `node scripts/check.mjs migrations` GRUEN (tsc, 1 Testskript), `node scripts/check.mjs belege` GRUEN (tsc, 1 Testskript). Nicht gelaufen: voller `check.mjs`, `next build` (nicht meine Rolle).

Left for the lead:
- `docs/aenderungen.md`, Zeile `task/ath-03c-meldungen`: **„Gerät: folgt“** (fett) nach dem Device-Pass durch das Ergebnis ersetzen. Danach prüfen, ob die Zeile weiter „ja“ unter „Sichtbar?“ braucht.
- Die Zeile steht ohne Ausgang (kein „grün“, „freigegeben“, „gemergt“). Das Datum 30.12. ist das der Brief-Vorgabe.
- Nach critical-2: Stehen dort neue Befunde, die den Abschnitt „Grenzen“ oder die Sätze ändern, ziehe ich sie nach, falls der Lead mich noch einmal ruft.

Task summary (draft for HG):
- Nur im Fehlerfall sichtbar: Eltern und Athleten sehen über den Einwilligungs- und Widerrufslink nie mehr eine Datenbankmeldung, sondern feste Sätze („Nicht gespeichert …“, „Ergebnis unbekannt: …“).
- Ein Lesefehler speichert keine Einwilligung mehr ohne Mitzeichnung oder Fassung; geschrieben wird nur, solange sie offen ist; Links anderer Form gelten als „nicht gültig“.
- Die Übergabe in der Akte meldet „0 Zeilen geändert“ als Absage statt als „Als gelesen markiert“ (Betreuer, iPad und Desktop).
- Ein Gatewayfehler ohne Code heißt in allen Aktionen mit Schrittprotokoll „Ergebnis unbekannt“ statt „Nicht gespeichert“.
- Ein Konto mit gültiger Sitzung und ohne Profilzeile kommt auf „Kein Zugang“ mit „Abmelden“ statt in die Schleife `/` ↔ `/login`.
- Keine Migration. Drei Abfragen für dich, keine ändert etwas; (c) **vor** dem großen Update, erwartet 0 und 0. Offen: ath-6oil, ath-cwae, ath-ck23, ath-ksuk; Gerät folgt; kein GitHub-Lauf (ath-ruq).

Questions raised:
- `docs/befunde.md` und `docs/ideen.md`: Ich habe keine `B-…`-Zeile angefasst. Aus den Berichten geht nicht hervor, dass diese Aufgabe eine alte `B-…`-Zeile erledigt. Falls doch, nennt der Lead sie.
- ARCHITEKTUR.md Zeile 25 ist sehr lang. Ich habe sie nur in einem Satz geändert, nicht umgebaut (Architektur-Texte gehören nicht mir zum Umschreiben).
- In `docs/grosses-update.md` Abschnitt „ath-03c“ habe ich die Frage der Gatewayregel nur als „502, 503, 504, 520–524, 530“ genannt, wie backend-2 es für `OHNE_ANTWORT_STATUS` schreibt. Die Liste selbst habe ich in `src/lib/actionGuard.ts` nicht geprüft.
- Die Berichte nennen Befunde F1–F8 und F-fe1/F-fe2 (nicht gebaut). Ich weiß nicht, welcher Bead zu welcher der vier offenen Nummern gehört; darum steht in den Dokumenten nur die Liste der vier Beads, keine Zuordnung. Im Fehlerarchiv verweist die Zeile auf „Befund F5 im Bericht von backend“, nicht auf einen Bead.

Blocked tool calls:
- `sed -i` auf `docs/fehlerarchiv.md` und `ARCHITEKTUR.md` (zwei Versuche) → der Hook `worker_guard.py` (Rolle docs) und beim ersten Mal ein Syntaxfehler von BSD-`sed` → ich habe beide Stellen mit dem Edit-Werkzeug geändert.
- `git grep` mit zwei Pfaden ohne `--` → Fehler „unable to resolve revision“ (mein Fehler), danach mit `--` wiederholt.
- Das Werkzeug Grep ist in dieser Sitzung nicht vorhanden; ich habe `git grep` benutzt.

## Critical review — ath-03c (mit ath-eik, ath-aap 1 und 3, ath-6aw)
Reviewing: diff `git diff entwicklung...HEAD` at a1585e95f2df5f49ddad771186245d395831f092, depth deep, round 1
Verdict: concerns

Findings:
  - src/app/admin/progress/vbg/consent-actions.ts:43-73 (Aufruf in `grantConsent` ~Z. 470-497) — Problem: `grantConsent` prüft jetzt das Lesen von Geburtsdatum und Fassung, aber `clubOfPlayer` (zwei Lesevorgänge: profiles.team_id, teams.club_id) und `loadSettings` (vbg_controller_settings) verwerfen Lesefehler weiter. Dann ist `settings` null und es gilt der Ersatzwert `minor_cosign_age ?? 14`. Der ist nur dann der strengere Wert, wenn der Verein 14 oder mehr eingestellt hat. Erlaubt sind 0 bis 18 (0093_vbg_consent_legal.sql:46-47, einstellbar in ControllerSettingsCard). Hat ein Verein zum Beispiel 12 eingestellt, wird eine Einwilligung für eine 12- oder 13-Jährige bei einem Lesefehler ohne deren Mitzeichnung als `granted` gespeichert, und der Export (`evaluateConsent`) vertraut `granted` ohne neue Prüfung. Genau diesen Fall wollte der Diff schließen; er ist halb umgestellt. Die Aussage in backend F4 („Die Ersatzwerte sind die strengen“) stimmt für `require_second_guardian`, für das Mitzeichnungsalter nur ab 14. · Trigger: Probe P1/P2 (unten): Verein mit `minor_cosign_age: 12`, Athletin 13 (geb. 2013-06-01, Stand 30.12.2026), Erstunterschrift alleinsorgeberechtigt. Ist `vbg_controller_settings` lesbar, kommt `missing: ["minor"]` und kein `status` (P0). Scheitert das Lesen von `vbg_controller_settings` oder `teams`, kommt „Vielen Dank – die Einwilligung ist vollständig erfasst.“, und geschrieben wird `status: "granted"` (P1, P2). · Fix: In `grantConsent` die drei Lesevorgänge über `s.lies` führen, z. B. mit einer Fassung von `clubOfPlayer`/`loadSettings`, die `{ error }` zurückgibt oder `s` bekommt. `requestConsent` und `getConsentByToken` dürfen das alte Verhalten behalten, wenn der Lead das so will. Dazu Teil D um „Verein lesen scheitert“ und „Einstellungen lesen scheitert“ erweitern, mit einem Verein, der unter 14 eingestellt hat: `PFLICHT.minor_cosign_age` ist 14, damit kann der heutige Test den Fall nicht sehen. Dazu je eine Gegenprobe. · Owner: backend · Class: a — Eltern über den Link erreichen das heute, sobald ein Verein ein Mitzeichnungsalter unter 14 eingestellt hat und ein Lesefehler auftritt; die Mitzeichnung, die der Verein verlangt, fehlt dann, und der Export gibt Gesundheitsdaten einer Minderjährigen weiter. Ob ein Verein in der echten Datenbank unter 14 eingestellt hat, ist eine Vermutung, ich kann sie nicht prüfen. Diese Abfrage bestätigt oder widerlegt sie: `select count(*) as vereine_unter_14 from public.vbg_controller_settings where minor_cosign_age < 14;` · In diff: yes (die Aufrufe stehen im umgebauten `grantConsent`; die Helfer selbst nicht)
  - src/lib/actionGuard.ts:170-178 (`Schritte.pruefen`), wirkt in consent-actions.ts `grantConsent`/`revokeByToken` — Problem: „Nicht gespeichert …“ bzw. „Nicht widerrufen …“ kommt auch dann, wenn ein Gateway antwortet (504, 502, 52x) und offen ist, ob geschrieben wurde. postgrest-js legt den HTTP-Status auf die Antwort, nicht auf `error`. Bei einem Körper ohne JSON ist `error = { message: body }`, ohne `code` und ohne `status` (node_modules/@supabase/postgrest-js/dist/index.cjs:418-443). `pruefen` gibt nur `antwort.error` an `ohneAntwort`. Darum greift `OHNE_ANTWORT_STATUS` bei PostgREST nie, nur bei auth-js. Der Kopf in consent-actions.ts sagt dagegen: „Nicht gespeichert“ heißt, die Datenbank hat geantwortet. · Trigger: Probe P3/P4: Das Ändern antwortet mit `{ error: { message: "<html>504 …" }, status: 504 }` oder mit JSON ohne `code`. Antwort: „Nicht gespeichert. Bitte später erneut versuchen.“, Protokoll „grantConsent ohne-code“. Für die beiden Aktionen hier ist ein neuer Versuch harmlos: Die Erstunterschrift wird mit denselben Werten überschrieben, bei der letzten Unterschrift kommt „bereits vollständig“, beim Widerruf „bereits widerrufen“. Ein gültiger Widerruf wird also nicht schwerer, nur falsch gemeldet. · Fix: in `pruefen` `ohneAntwort({ ...err, status: err.status ?? (antwort as { status?: number }).status })` (S). Dazu ein Fall mit der echten Antwortform von postgrest-js in test-actionguard und Teil D. Die Form steht schon in test-loeschen.mjs:154. · Owner: backend · Class: h — für die beiden Aktionen hier ist die Folge nur ein falscher Satz nach einem Gatewayfehler, und der empfohlene neue Versuch schadet nicht. Außerhalb der Liste: Dieselbe Lücke betrifft jede `schreibAktion`; nach einem Anlegen mit 504 hieße es dort „Nicht gespeichert“, und ein zweites Anlegen ergäbe einen doppelten Eintrag. Das bitte als eigener Befund; HG kann ihn höher stufen. · In diff: teilweise (die Sätze und ihr Anspruch sind neu, die Ursache steht in unveränderten Zeilen einer Datei, die der Diff ändert)
  - scripts/test-vbg-consent-aktionen.mjs:146 (Teil D, `LESEFEHLER`) — Problem: Teil D lässt Lesefehler nur als Antwort mit Code (57014) auftreten, nie als Lesen ohne Antwort (`code: ""`). Eine falsche Fassung, die ein Lesen wie ein Schreiben behandelt, bleibt in Teil B und D grün. Im Betrieb sagt sie bei einem Netzfehler beim Lesen „Ergebnis unbekannt“, obwohl nichts geschrieben wurde. Genau danach fragt Punkt 1 der Liste. · Trigger: Mutation K1 auf einer Kopie: In `grantConsent` wird „Link prüfen“ von `s.lies(` zu `s.muss(`. Lauf: „1 von 212 Pruefungen fehlgeschlagen“, und zwar nur „Gegenprobe ‚M14 …‘: Stelle genau einmal im Text“. Das ist der Textanker einer Gegenprobe, keine Verhaltensprüfung. Alle Fälle in Teil B und D blieben grün. · Fix: In Teil D je Lesevorgang (Link, Alter, Fassung, Widerrufslink und nach dem ersten Befund Verein und Einstellungen) einen Fall „ohne Antwort“ (`code: ""`) ergänzen, mit der Erwartung G_NICHT bzw. W_NICHT. Dazu eine Gegenprobe „lies → muss“. · Owner: backend · Class: h — eine Kontrolle, die stärker sein könnte; der Code selbst ist an dieser Stelle richtig. · In diff: yes
  - src/lib/vbg/consentTextServer.ts:22-26 und backend-Bericht F2 / Bead ath-suya — Problem: Der Kommentar und der Bericht behaupten, `export-actions.ts` lese `material_change` „ebenfalls ohne Fehlerprüfung“. Das stimmt nicht. export-actions.ts:181-188 holt `error: matErr` und wirft (`if (matErr) throw …`), seit 293d809. Dieser Commit ist Vorfahr von entwicklung und HEAD, und ath-9i8e hat an seinem Kopf 5d4a1cd dieselben Zeilen (`git grep matErr`). · Trigger: Den Kommentar lesen und gegen die Datei halten. · Fix: Den Kommentar richtigstellen. Übrig bleibt die zweite Stelle als Hygiene: Der Export soll den Lader rufen, statt dieselbe Frage selbst zu beantworten. Zu ath-suya siehe unten. · Owner: backend · Class: h — falscher Kommentar, kein Verhalten. · In diff: yes
  - src/app/admin/progress/vbg/consent-actions.ts (`grantConsent`, `.update(patch).eq("id", row.id)`) — Problem: Zwischen Lesen und Schreiben wird nichts gesichert. Das Ändern hat keine Bedingung `status = 'pending'` und zählt keine Zeilen. Zwei gleichzeitige Abgaben über denselben Link überschreiben sich. Ein Widerruf, der zwischen Lesen und Schreiben landet, wird auf der Zeile mit `status: "granted"` überschrieben. `evaluateConsent` wertet dann trotzdem „widerrufen“, solange der Nachweisdatensatz des Widerrufs (jüngeres `created_at`) gespeichert ist. Ist der Nachweis gescheitert (der Fall mit `hinweis`), ist der Widerruf verloren. Bei 0 Zeilen (Zeile inzwischen gelöscht) kommt „Vielen Dank“. · Trigger: zwei Anfragen innerhalb von Millisekunden; für den Verlust des Widerrufs dazu ein gescheiterter Nachweis. · Fix: `.eq("status", "pending")` und `{ count: "exact" }`; bei 0 Zeilen den Stand neu lesen und den passenden festen Satz geben. · Owner: backend · Class: h — braucht ein Zusammentreffen auf die Millisekunde und dazu einen gescheiterten Nachweis. · In diff: nur verschoben (eingerückt in `guard`), die Logik ist dieselbe wie vorher. Ob der Lead das im Task behebt, entscheidet er.
  - src/app/admin/progress/vbg/text-actions.ts:144-158 (outside the list) — Problem: `granted` ohne `text_id` geht weiterhin, wenn es keine aktive Fassung gibt, also ohne Fehler und ohne Zeile. Dazu kommt es, wenn `publishConsentText` erst alle Fassungen deaktiviert und das Einfügen danach scheitert, oder in der Lücke zwischen den beiden Anweisungen. Eltern sehen dann `DEFAULT_CONSENT_MARKDOWN` („Entwurf (nicht gespeichert)“), und `grantConsent` speichert `text_id: null`. · Trigger: Das Einfügen in `publishConsentText` scheitert. · Fix: Beides in einer Funktion oder Transaktion; in `grantConsent` ohne aktive Fassung nicht auf `granted` setzen. · Owner: backend (storage, falls eine SQL-Funktion) · Class: h — braucht einen gescheiterten Admin-Schritt, und der Admin sieht dabei die Fehlermeldung. · In diff: no
  - src/app/admin/progress/vbg/consent-actions.ts `grantConsent` (Punkt 3) — Problem: Vor dem Lesen wird die Form des Tokens nicht geprüft (base64url, 43 Zeichen). Ein kaputter oder überlanger Token kann so zu einer Antwort ohne JSON führen (z. B. 414). Dann käme vermutlich „Nicht gespeichert. Bitte später erneut versuchen.“ statt „Dieser Link ist nicht gültig.“, dazu eine Protokollzeile „grantConsent ohne-code“. Vorher kam „nicht gültig“, ohne Zeile. Vermutung aus dem Quelltext, nicht gelaufen. Inhalt gelangt nicht ins Protokoll. · Fix: In `grantConsent` und `revokeByToken` vor `guard` eine Formprüfung, dann „Dieser Link ist nicht gültig.“ · Owner: backend · Class: h — nur ein falscher Satz und eine leere Protokollzeile für jemanden, der den Link verändert. · In diff: yes

Zu Punkt 8 (ath-suya, „VBG-Export lässt bei Lesefehler überholte Einwilligungen gelten“): weder a noch h. So wie beschrieben gibt es den Fehler nicht: export-actions.ts:188 wirft bei `matErr`, auf entwicklung, auf HEAD und auf ath-9i8e (5d4a1cd). Vorschlag: ath-suya als „dropped — export-actions.ts prüft matErr seit 293d809“ schließen. Wer die zweite Stelle behalten will, legt sie als h an: „Zweite Antwort: Der Export liest material_change selbst statt `getSupersededAfter`“, group:vbg, Size S.

Class closed: n/a

Evidence:
  1. `grantConsent`: alle Reihenfolgen gelesen (consent-actions.ts:392-525 auf HEAD).
     - Vor `guard`: `accepted` und Länge des Namens, unverändert.
     - In `guard`: Link (`s.lies`), dann die Zustandsprüfungen revoked, granted und abgelaufen mit wörtlich denselben Sätzen wie vorher. Dann `headers()`, `clubOfPlayer`/`loadSettings` (ungeprüft, erster Befund), Geburtsdatum (`s.lies`), bei Vollständigkeit die Fassung (`s.lies`). Danach wird `schreibenBegonnen = true` gesetzt, dann folgt `s.muss(update)`.
     - Nach dem Schreiben folgt nur noch `return`. Ein Wurf danach ist nicht möglich.
     - `offenNach`: Ein SchrittFehler aus `lies` hat `unbekannt=false` (`pruefen(…, lesen=true)`). Ein Wurf vor dem Schreiben gibt NICHT, ab dem Schreiben UNBEKANNT. Richtig, bis auf den Gatewayfall (zweiter Befund).
     - Zweimal `granted`: Die Statusprüfung schließt das sequentiell aus, gleichzeitig nicht (fünfter Befund). `granted` ohne `text_id` wegen eines Lesefehlers ist geschlossen (M16); ohne aktive Fassung ist es weiter möglich (sechster Befund). Ohne Mitzeichnung wegen eines Fehlers beim Geburtsdatum ist geschlossen (M15); wegen eines Fehlers bei Verein oder Einstellungen ist es offen (erster Befund).
     - Normalfall wörtlich: Teil D „erste Unterschrift: Antwort“ prüft Satz, `complete` und `missing` exakt. Die Erfolgssätze in consent-actions.ts sind zeichengleich mit dem alten Stand (Diff gelesen). ConsentForm setzt `result` aus `complete`/`missing` wie vorher.
  2. `revokeByToken`:
     - Die Längenprüfung (<20) ist unverändert, es gibt keine neue Vorbedingung.
     - Bei einem Lesefehler kommt jetzt „Nicht widerrufen“ statt „Link ungültig“.
     - „bereits widerrufen“ gibt weiter `ok: true`.
     - Ein Wurf beim Nachweis wird gefangen (M18), der Widerruf bleibt Erfolg mit `hinweis`.
     - RevokeForm zeigt `hinweis` wie vorher und gibt den Knopf in `finally` frei.
     - Einzige Abweichung ist der zweite Befund: falscher Satz nach einem Gateway; der neue Versuch ergibt „bereits widerrufen“.
  3. Ohne Anmeldung:
     - Die Antworten sind nur noch feste Sätze. Unterscheiden lassen sich „nicht gültig“, „abgelaufen“, „widerrufen“ und „vollständig“; das braucht einen gültigen 256-Bit-Token und war vorher auch so.
     - Ins Protokoll schreibt `guard` nur Vorgang und `codeVon(e)`. Bei einem SchrittFehler ist das SQLSTATE, PGRST oder „ohne-code“, sonst ein `name` nach `/^[A-Za-z]{1,40}$/`. Der Nachweis schreibt nur seinen Code. Teil D prüft „ohne Link, Athlet oder Name“.
     - Probe P3/P4: Protokoll „Server-Action fehlgeschlagen: grantConsent ohne-code“, sonst nichts. Siebter Befund.
  4. `getSupersededAfter` mit dem Zugang des Nutzers:
     - Die Policy `vbg_consent_texts_select … using (auth.uid() is not null)` (0092:35-37) gibt jeder angemeldeten Rolle jede Zeile.
     - Die Policy wird danach nur noch bei der Schreibregel geändert (0139:207-209). `material_change` kommt per `add column` dazu (0093:102-103), das Tabellenrecht deckt die Spalte.
     - Es gibt keine `as restrictive`-Policy in den Migrationen (grep leer) und keine Spaltenrechte auf der Tabelle. `revoke … on all tables` trifft nur `anon`/`public` (0155:417) und `cron`.
     - Die Seite erreichen mit `canExport` nur Athletiktrainer: `requireManagerReadNonAdmin` schickt Admins auf `/admin`. Auf derselben Seite liest `listConsentTexts` dieselbe Tabelle schon mit dem Zugang des Nutzers.
     - Für alle Rollen, die die Seite öffnen, kommt also derselbe Wert wie mit dem Dienstschlüssel (Quelltext und Migrationen, kein Lauf).
     - Echte Datenbank: Vermutung, ich kann sie nicht prüfen. Diese Abfrage bestätigt oder widerlegt sie: `select has_table_privilege('authenticated','public.vbg_consent_texts','select') as tabelle, has_column_privilege('authenticated','public.vbg_consent_texts','material_change','select') as spalte;`
  5. `requireUser` und `/expired`:
     - In lib/auth.ts und app/page.tsx führt „keine-zeile“ jetzt auf `/expired`.
     - Weitere Leser von `eigenesProfil` (grep): nickname/actions.ts gibt einen Satz zurück; change-password/actions.ts und page.tsx gehen bei „gesperrt“ auf `/expired`, bei „keine-zeile“ ohne Weiterleitung. Keine Schleife.
     - `/expired`: page.tsx, actions.ts und lib/cycle/zuruecknehmenServer rufen keinen Wächter und kein `redirect` (grep: nur Kommentare). `SignOutForm` ist vorhanden.
     - Middleware (lib/supabase/middleware.ts:224-245) schickt nur `/login` mit Sitzung auf `/`. `/expired` mit Sitzung geht durch, ohne Sitzung geht es auf `/login`. Keine Schleife.
     - Server-Aktionen: Nur das Ziel der Umleitung ändert sich. `guard` reicht die Umleitung über `isNextControlFlow` durch.
     - Anlegen eines Kontos: Das Profil legt der Trigger `on_auth_user_created` in derselben Einfügung an (0001_init.sql:150-151). admin/players/actions.ts:86-104 setzt danach nur die Rolle. Das neue Konto ist dabei nicht angemeldet, also gibt es kein Fenster ohne Profil für eine laufende Sitzung.
  6. `markUebergabeRead`:
     - Einziger Aufrufer ist InjuryDetailView.tsx:776 über `melde`.
     - `injury_notes_update` (0166:701-706) hat in `using` keine Bedingung auf `read_at`. Ein zweiter Klick trifft also wieder eine Zeile, ergibt Erfolg und keine Absage. Er überschreibt `read_at`/`read_by` mit dem zweiten Leser; das war vorher auch so.
     - Nicht gemessen: ob PostgREST bei PATCH mit `Prefer: count=exact` einen `Content-Range` mit Anzahl liefert. Es ist das einzige `update(…, { count: "exact" })` in src (grep). Ich erwarte es, geschätzt, ungeprüft. Fehlt die Anzahl, sagt jeder Klick „Ergebnis unbekannt“. Der Device check „Übergabe als gelesen markieren“ muss genau „Als gelesen markiert.“ zeigen, oder storage prüft es vorher am lokalen Stack.
  7. Tests:
     - `node scripts/check.mjs vbg`: GRUEN, tsc und 5 Testskripte. `zugang`: GRUEN, 5. `actionguard`: GRUEN, 1. `uebergabe`: GRUEN, 1.
     - Kopie (src, scripts, package.json per rsync, node_modules als Link) unter /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-03c-r1/critical/kopie.
     - Kontrolllauf `test-vbg-consent-aktionen.mjs` auf der Kopie: „OK – 213 Pruefungen gruen“.
     - Mutation K1 (`s.lies` → `s.muss` bei „Link prüfen“): „1 von 212 Pruefungen fehlgeschlagen“, nur der Textanker von M14. Dritter Befund.
     - Die Gegenproben M9–M18 sind gelesen; jede trifft ihre Stelle. Ein fehlendes `schreibenBegonnen = true` in `revokeByToken` fängt „revokeByToken Ändern wurf: Meldung“ (W_UNBEKANNT erwartet), aus dem Code gelesen.
     - Die Formulare (ConsentForm, RevokeForm) hat kein Test (frontend F-fe2).
  Probe P0–P4: /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-03c-r1/critical/probe-grant.mjs. Sie lädt die echte consent-actions.ts gegen eine Attrappe; Ausgabe:
    P0 ok:true „Unterschrift erfasst …“ missing ["minor"], status null
    P1 (vbg_controller_settings Lesefehler) ok:true „Vielen Dank – … vollständig erfasst.“, geschrieben status "granted"
    P2 (teams Lesefehler) dasselbe, status "granted"
    P3 (504 HTML ohne code) „Nicht gespeichert. Bitte später erneut versuchen.“, Protokoll „grantConsent ohne-code“
    P4 (504 JSON ohne code) dasselbe
  Rechnung: Die Athletin ist am 30.12.2026 13 Jahre alt (geb. 2013-06-01; 2026 − 2013 = 13, Geburtstag vorbei).
  Repo unberührt: `git diff --exit-code` ohne Ausgabe, Exit 0. `git status --untracked-files=all`: „On branch review/ath-03c-r1 / nothing to commit, working tree clean“.

Not checked:
  - Keinen Lauf gegen den lokalen Stack: Policy-Probe für `vbg_consent_texts` je Rolle; `count` bei PATCH (laut Brief verboten).
  - Kein `next build`, kein Browser. Die Formulare und „Ergebnis unbekannt“ im roten Fehlerabsatz zeigt der Device check (frontend F-fe1).
  - `getConsentByToken`/`getRevokeInfo` (backend F1) nicht vertieft.
  - Der volle `check.mjs` lief nicht.
  - Die Statistik- und Ladezeit-Checklisten passen hier nicht: keine Kennzahl, kein neuer Seitenlader außer dem verschobenen `getSupersededAfter` mit derselben Abfrage.
  - Hinterlassen in meinem Scratch: der Ordner `kopie/` (mit der Mutation K1 in seiner consent-actions.ts) und `probe-grant.mjs`. Nichts gelöscht.

Blocked tool calls: none

## Critical review — ath-03c
Reviewing: diff `git diff a1585e9 HEAD` at 4d5e1f8a3fde5fc5b5e4ad14a2b14ab388f68751, depth deep, round 2
Verdict: pass (mit drei h-Befunden; einer davon sollte vor dem Merge entschieden werden, siehe N1)

Stand der Befunde aus Runde 1:
  - Befund 1 (a, Verein und Einstellungen ungeprüft): geschlossen. `grantConsent` gibt `s` an `clubOfPlayer` und `loadSettings` (consent-actions.ts:517-521). Alle drei Lesevorgänge laufen über `s.lies` (Z. 76, 84, 100). Teil D prüft für jeden der drei Lesevorgänge die Fälle fehler, ohneAntwort und wurf. Dazu kommt ein Verein mit 12 und eine Athletin von 13 (Alter gegen `lib/alter` geprüft, nicht im Kopf). Erwartet wird jedes Mal „Nicht gespeichert“ und kein Schreibaufruf (test-vbg-consent-aktionen.mjs:590-596). Die Gegenproben M19–M22 sind vorhanden.
  - Befund 2 (h, Gateway ohne Code): geschlossen für jeden Weg über `Schritte.pruefen`. Was dabei sicher bleibt, steht unten bei Punkt „Schritte.pruefen“. Die drei direkten Aufrufer von `ohneAntwort` ohne Status hat backend als F5 festgehalten.
  - Befund 3 (h, Teil D ohne „Lesen ohne Antwort“): geschlossen. Jedes Lesen scheitert jetzt mit fehler und mit ohneAntwort (Z. 554-577), und M23 zieht je Lesen `lies → muss`. Eine Achse ist noch offen, siehe N2.
  - Befund 4 (h, falscher Kommentar): geschlossen (consentTextServer.ts:22-27).
  - Befund 5 (h, Ändern ohne Bedingung und ohne Zählung): geschlossen.
    - Das Ändern lautet jetzt `.update(patch, { count: "exact" }).eq("id").eq("status","pending")` über `s.geaendert`.
    - Bei 0 Zeilen wird der Stand neu gelesen, die Absage kommt aus `absageNachStand`, also mit denselben Sätzen wie vor dem Schreiben.
    - Die Messung des Leads am lokalen Stack (1 bei Treffer, 0 bei nicht passender zweiter Bedingung) ist genau diese Form. Damit fällt meine Sorge aus Runde 1 weg, jede Unterschrift könnte „Ergebnis unbekannt“ melden.
    - Gleichzeitige Teilunterschriften (backend F7) bleiben auf `pending`. Das ist die sichere Richtung.
  - Befund 7 (h, Formprüfung): geschlossen für `grantConsent`. Für `revokeByToken` ist die Prüfung eingebaut, sie bringt aber eine neue Frage mit, siehe N1.

Findings:
  - src/app/admin/progress/vbg/consent-actions.ts:671 (`revokeByToken`, `istLinkForm`) — N1.
    - Problem: Die Formprüfung beim Widerruf greift in der falschen Richtung. `getRevokeInfo` (Z. 620-659) und die Seite /widerruf/[token] prüfen die Form nicht. Hat eine Zeile einen `revoke_token` in anderer Form, zeigt die Seite also das Widerrufsformular. Beim Absenden kommt aber „Dieser Link ist nicht gültig.“, und der Widerruf ist unmöglich, wo er gestern ging (Art. 7 Abs. 3).
    - Beim Unterschreiben ist dieselbe Prüfung unbedenklich: Dort bleibt nur eine Einwilligung aus, die Prüfung schlägt also zur sicheren Seite aus.
    - Gewinn beim Widerruf: nur ein richtiger Satz nach einem kaputten oder überlangen Link (Befund 7 aus Runde 1, h).
    - Herkunft der Links, nachgeprüft:
      - `revoke_token` kam immer aus `newToken` (ba43649, 39da5a7, a6adf83; `git log -G`).
      - Keine Migration schreibt `token` oder `revoke_token` (grep über supabase/migrations und rueckweg: nur `add column` und Index in 0093).
      - Vor 0093 gab es die Spalte nicht, die Tabelle entstand im selben Commit.
      - Demodaten legen keine Einwilligungen an; nur angriffe.mjs tut das, und nur am lokalen Stack.
      - Die App gibt die Links ausschließlich als `/einwilligung/<token>` (ConsentManager.tsx:49) und `/widerruf/<revoke_token>` (Seite /einwilligung/[token]:25, beleg/route.ts:62) heraus. Alle Zeichen sind URL-sicher, ein Mailprogramm oder PDF verändert sie nicht.
    - Offen ist nur, ob vor 0160 jemand über die Schnittstelle (Policy `vbg_consents_write`) oder im SQL-Editor eine Zeile mit eigenem `revoke_token` angelegt hat. Das ist eine Vermutung, ich kann sie nicht prüfen. Diese Abfrage bestätigt oder widerlegt sie: `select count(*) filter (where revoke_token is not null and revoke_token !~ '^[A-Za-z0-9_-]{43}$') as widerruf_andere_form, count(*) filter (where token !~ '^[A-Za-z0-9_-]{43}$' and token not like 'revoked:%') as token_andere_form from public.vbg_consents;`
    - Trigger: eine Zeile mit `widerruf_andere_form > 0`, und die Familie öffnet den Widerrufslink aus dem Beleg.
    - Fix (S): In `revokeByToken` die Formprüfung durch eine reine Längenobergrenze ersetzen, z. B. `if (revokeToken.length > 200) return LINK_UNGUELTIG`. Das schützt weiter vor 414 und weist nie einen gespeicherten Link ab. Die Fälle in Teil D (Z. 642-656, revokeByToken-Hälfte) und die Gegenprobe M30 müssen entsprechend angepasst werden. `grantConsent` behält die strenge Form.
    - Alternative: Die Prüfung bleibt, bis HG die Abfrage mit 0 beantwortet.
    - Owner: backend · Class: h — nach Code und Migrationen erreicht diese Prüfung heute niemand. Ergibt die Abfrage mehr als 0, ist es a (ein Widerruf, den das Gesetz verlangt, scheitert). · In diff: yes
  - scripts/test-vbg-consent-aktionen.mjs:563 (Teil D, `JEDES_LESEN`, „Stand“) — N2.
    - Problem: Das Neulesen nach 0 Zeilen wird nur mit fehler und ohneAntwort geprüft, nie mit Wurf. Das Zurücksetzen `schreibenBegonnen = false` (consent-actions.ts:591) hat darum keine Prüfung.
    - Mutation K2 auf der Kopie (die Zeile entfernt): „OK – 377 Pruefungen gruen“.
    - Folge der Mutation im Betrieb: Nach 0 Zeilen und einem Wurf beim Neulesen hieße es „Ergebnis unbekannt“ statt „Nicht gespeichert“. Das ist die vorsichtige Richtung.
    - Trigger: Widerruf zwischen Lesen und Schreiben, danach Netzabbruch beim Neulesen.
    - Fix: In Z. 566 für „Stand“ auch `"wurf"` laufen lassen, mit der Erwartung G_NICHT. Dazu eine Gegenprobe „ohne Zurücksetzen“.
    - Owner: backend · Class: h — eine Kontrolle, die stärker sein könnte; der Code ist richtig. · In diff: yes
  - scripts/test-vbg-consent-aktionen.mjs:463-479 (Teil D, Normalfälle) — N3.
    - Problem: Nach der Umstellung auf das bedingte, gezählte Ändern hat Teil D je einen Erfolgsfall für die erste Unterschrift (unvollständig) und die Mitzeichnung (vollständig). Es fehlen die zweite erziehungsberechtigte Person und die volljährige Athletin (`scope: "self"`); `guardian2` kommt im Skript sonst nicht vor (grep).
    - Nach dem Code gehen beide über dasselbe Ändern, auf eine Zeile mit `pending`: Eine erteilte oder widerrufene wird vorher abgewiesen. Sie kommen also durch, aber kein Test sagt das.
    - Fix: je ein Erfolgsfall mit Satz, `complete` und `status`.
    - Owner: backend · Class: h — Abdeckung, kein Fehler. · In diff: yes

Class closed:
  - Teil D als Kontrolle von `grantConsent`/`revokeByToken`: Die Achsen aus Runde 1 sind geschlossen (Lesen ohne Antwort, Verein und Einstellungen, Gatewayform, Bedingung und Zählung, Form). Offen ist eine Achse: Wurf beim Neulesen (N2).
  - test-actionguard für `ohneAntwort`: geschlossen (G1/G2 und die acht Antwortformen).

Evidence:
  1. Führt in `grantConsent` noch ein Weg zu `granted`, ohne dass alles da ist? Gelesen auf HEAD, consent-actions.ts:437-615.
     - Vor `guard`: Bestätigung, Name, Form.
     - In `guard`: Link (`s.lies`), dann `absageNachStand` (revoked, granted, keine Zeile) und Ablauf. Danach Rolle, Verhältnis, „selbst“ bei guardian.
     - Dann `clubOfPlayer`/`loadSettings` mit `s`, Alter (`s.lies`), `missingSignatures`. Die Fassung (`s.lies`) wird nur gelesen, wenn nichts fehlt. Zuletzt das Ändern mit `eq status pending` und Zählung.
     - Jedes Lesen bricht bei einem Fehler ab, bevor geschrieben wird.
     - Ersatzwerte bleiben nur für fehlende Werte, die kein Fehler sind:
       - Athlet ohne Mannschaft, Mannschaft ohne Verein: Dann gibt es keine Vereinseinstellung, die strenger sein könnte.
       - Verein ohne Einstellungen: Das kann nur durch ein Löschen über die Schnittstelle entstehen (`vbg_ctrl_write for all`, 0139:115). Löschen kann nur das Personal genau dieses Vereins, und das könnte den Wert ohnehin selbst ändern. Die App löscht nirgends (grep).
     - `granted` ohne `text_id` bei fehlender aktiver Fassung ist unverändert (Runde 1, sechster Befund, outside the list).
     - Ein Wurf nach dem Schreiben ist nicht möglich, danach kommt nur `return`.
     - Nach 0 Zeilen ist nichts geschrieben, die Antwort ist eine Absage mit `ok: false`.
     - Der `catch` fängt nur `0-zeilen`. Ein Code `0-zeilen` entsteht nur in `geaendert`/`geloescht`, PostgREST liefert ihn nicht.
     - Mutation K3 auf der Kopie (`catch` schluckt jeden SchrittFehler): „10 von 377 Pruefungen fehlgeschlagen“, rot an „grantConsent Schreiben ohneAntwort: Meldung“, gateway504html/502json/522html, „Ändern ohne Anzahl“, M9, G2. Damit ist auch belegt, dass das Skript die Kopie lädt.
  2. Kommen Eltern mit gültigem Link im Normalfall durch wie vorher?
     - Erste Unterschrift, zweite Person, Mitzeichnung, volljährige Athletin: Alle treffen eine Zeile mit `pending` (sonst vorher abgewiesen). Das Ändern trifft also 1 Zeile, und die Erfolgssätze sind zeichengleich mit dem alten Stand.
     - Der Link aus `newToken` (32 Byte base64url, 43 Zeichen ohne `=`) besteht die Form. Teil D prüft das mit einem echten `randomBytes(32)` und einem Link mit `-` und `_` (Z. 634-641). Mutation K4 (`{43}` → `{42,44}`): „5 von 375 Pruefungen fehlgeschlagen“, rot an „Link 44/42 Zeichen“ beider Aktionen.
     - Der Pfadparameter in /einwilligung/[token] und /widerruf/[token] enthält nur URL-sichere Zeichen; Kodieren oder Dekodieren ändert ihn nicht.
     - Test für die zweite Person und die volljährige Athletin fehlt: N3.
  3. Formprüfung gegen jeden Link, den die App herausgibt: Liste und Herkunft unter N1.
     - Links in alten E-Mails oder PDFs: Die App verschickt keine E-Mails. Der Beleg (beleg/route.ts:61-62) und die Seite setzen `row.revoke_token` ungeändert ein, also dieselbe Form wie in der Datenbank.
     - Ältere Links in anderer Form kann es nur aus Zeilen geben, die nicht aus der App stammen (N1, Abfrage).
  4. Wird durch `Schritte.pruefen` eine sichere Antwort unsicher?
     - Neu ist nur der Fall: kein Code auf `error` und ein Antwortstatus aus `OHNE_ANTWORT_STATUS`.
     - Fehler von PostgREST und Postgres tragen immer einen Code, das bleibt „nicht gespeichert“, auch bei 503/504 (PGRST002/003). Geprüft durch `pgrst503`/`pgrst504`/`postgres500`/`html500` in beiden Skripten und G2.
     - Lesen bleibt nie offen (`!lesen`).
     - auth-js-Antworten (`createUser` u. a. über `s.angelegt`) haben keinen `status` auf der Antwort. grep über alle Aufrufe von `s.muss/lies/angelegt/geloescht/geaendert/alle`: keine selbstgebaute Antwort mit `status`, nur `KontoAntwort` in lib/staff/loeschen.ts:46, ohne Status auf der Antwort.
     - Übrig bleibt eine Grauzone, geschätzt, ungeprüft: Ein 503 ohne Code vom Gateway vor PostgREST („no healthy upstream“) hieß bisher richtig „nicht gespeichert“, jetzt „Ergebnis unbekannt“. Ein 503 ohne Code kann aber auch nach dem Absenden entstehen („reset before headers“). „Unbekannt“ ist dort die vorsichtige Lesart, die Folge ist nur „neu laden“ statt „nochmal“. Kein Befund.
  5. Läufe:
     - `node scripts/check.mjs vbg`: „GRUEN – tsc und 5 Testskripte (19.0 s)“.
     - `node scripts/check.mjs actionguard`: „GRUEN – tsc und 1 Testskripte (3.2 s)“.
     - `node scripts/test-vbg-consent-aktionen.mjs` im Projekt und auf der Kopie: „OK – 377 Pruefungen gruen“.
  6. Mutationen auf der Kopie /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-03c-r1/critical/kopie2 (src, scripts, package.json per rsync, node_modules als Link), je eine pro Lauf und danach mit Edit zurückgesetzt:
     - K2 ohne `schreibenBegonnen = false`: grün (N2);
     - K3 `catch` schluckt jeden SchrittFehler: 10 rot;
     - K4 Form `{42,44}`: 5 rot.
  7. Projekt unberührt:
     - `git diff --exit-code`: keine Ausgabe, Exit 0.
     - `git status --untracked-files=all`: „On branch review/ath-03c-r1 / nothing to commit, working tree clean“.

Not checked:
  - Nichts gegen den lokalen Stack (Brief); die Zählung beim PATCH hat der Lead gemessen.
  - Kein `next build`, kein Browser. Die Formulare zeigt der Device check.
  - `getConsentByToken`/`getRevokeInfo` nur so weit, wie N1 sie braucht; ihre Ersatzwerte sind backend F6/F8.
  - Die drei direkten Aufrufer von `ohneAntwort` (backend F5) nicht gelesen.
  - Den vollen `check.mjs` habe ich nicht laufen lassen.
  - Statistik- und Ladezeit-Checklisten: Sie greifen hier nicht, es gibt keine Kennzahl und keine neue Abfrage auf einer Seite.

Leftovers in meinem Scratch-Ordner (nichts gelöscht):
  - `kopie2/` (Mutationen zurückgesetzt);
  - aus Runde 1 `kopie/` (mit K1) und `probe-grant.mjs`.

Blocked tool calls: none

## Nachtrag 30.12.2026: Gate B

HG hat den Merge am 30.12.2026 freigegeben („Ja“), samt der genannten Zusätze. Gemergt nach `entwicklung` als 748643c; Endstand a7ac00d hat denselben Baum wie die gemeinsame Probe (evidence/sprint-2912/probe-zusammen.md).
