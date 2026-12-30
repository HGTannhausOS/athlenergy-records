# Report — ath-pz7.6

## Dispatched
- critical: Plan Runde 1 · dispatch ctx_4d94b44c74b0 · worktree ath-pz7-6-startseite → concerns, 9 a, 2 h, alle im Plan
- backend: Durchgang 1 · dispatch ctx_1382c837397f · worktree ath-pz7-6-backend → fertig, 2994181
- frontend: Durchgang 1, Port 3121 · dispatch ctx_548032886be7 · worktree ath-pz7-6-startseite → läuft
- critical: Diff Runde 1, Teil A (Lader) · dispatch ctx_9f7600331e24 · worktree ath-pz7-7-diff-r2 → läuft

## Findings routed
- backend 1: Aufrufer von loadActivePlan (a) → ath-rvze; Reha-Ansicht (a) → ath-hsda; alte Exporte → frontend 2; Physio-Schalter und ferner Plan (h) beim Abschluss

## Berichte

## Critical review — ath-pz7.6 (mit ath-1aam)
Reviewing: plan at 807fa07 (entwicklung), depth standard, round 1
Verdict: concerns
Findings:
  - src/lib/monitoringConfig.ts:99 / src/app/training/page.tsx:120-126 — Problem: Der Plan (Context, Backend 4) sagt nur „`ladeMonitoringConfig` gibt es“. Ruft frontend es mit dem Client der Seite (`createClient`), liest ein Athlet unter RLS nichts: `monitoring_config_select` (0059:27-36) lässt nur `coaches_team` und die Rolle `trainer` lesen, keinen `player`. PostgREST antwortet dann ohne Fehler mit `null`, `werteMonitoringConfigAus` macht daraus `OHNE_ZEILE` = alles aus. Aus dem Fehler bei einem Lesefehler (ath-1aam) wird einer bei **jedem** Aufruf: Wellness und HRV verschwinden für alle Athleten, ohne Satz. · Trigger: jeder Seitenaufruf eines Athleten. · Fix: Im Plan festhalten: `ladeMonitoringConfig(createAdminClient(), profile.team_id)`, wie heute `page.tsx:122` und `wellness/daten.ts:76-80`. Gegenprobe im Testskript: Eine Attrappe des Clients, die wie RLS `{data:null,error:null}` liefert, darf auf dieser Seite nicht erreichbar sein (die Seite übergibt den Admin-Client). Das prüft ein Quelltext-Test oder der Lader in lib bekommt den Client nicht von außen. · Owner: backend/frontend · Class: a — jeder Athlet mit Wellness/HRV verlöre die Morgenaufgabe still · In diff: yes (geplant)
  - src/lib/plans/loadActivePlan.ts:29-34 und page.tsx:52-76 — Problem: Das Abnahmekriterium „Ein Lesefehler sieht nie aus wie Ruhetag, ‚kein Plan‘ oder ‚nichts offen‘“ hat keine Aufgabe für mehrere Quellen. (1) `loadActivePlan` verwirft `error`, also wird ein Lesefehler zu `plan = null` → „Noch kein Plan“. Die Datei steht nicht im Plan. (2) `match_days`, `training_absences`, `physio_appointments`: Der Plan nennt sie im Context (Zeile 11), aber keine Agentenaufgabe liest ihren Fehler. Folgen heute und neu: kein Spiel → Countdown-Kachel fehlt, und der Spieltag wird nach Backend 2 zum „Ruhetag“, wenn der Fehler nicht ankommt. Absage nicht lesbar → „Du bist dabei“ und „Absagen“, obwohl abgesagt wurde. Physio-Termin nicht lesbar → „Kein Termin“. (3) Zeichen (`ladeZeichenDesPlans.fehler`): Der Plan sagt nicht, was dann steht. design-system 4 verlangt: kein Zeichen, ein Satz, nie Neutral. (4) `wellness_entries`/`hrv_entries`: Ein Fehler zeigt sich heute als „offen“ (`!w`). Backend 4 deckt das nur ab, wenn „nicht lesbar“ auch den Eintrag meint und nicht nur die Einstellung. · Trigger: eine scheiternde Lesung je Quelle. · Fix: In den Plan eine Tabelle „Quelle → was steht“ für training_plans, training_days, Zeichen, group_members, match_days, training_absences, physio_appointments, physioSichtbar, monitoring_config, wellness/hrv_entries, Belastung. Vorschlag: Plan nicht lesbar → „Training nicht geladen“ und kein Tag „Ruhetag“; Spiele nicht lesbar → keine Kachel, aber ein Satz, und kein Ruhetag; Absage nicht lesbar → kein „Absagen“, dafür ein Satz; Physio-Termin nicht lesbar → „Termin nicht geladen“ statt „Kein Termin“. `loadActivePlan` additiv um `fehler` erweitern (backend, lib/plans), alle Aufrufer mit grep prüfen. · Owner: backend (lib/plans, Regel), frontend (page) · Class: a — Athleten erreichen jede dieser Anzeigen, sobald eine Lesung scheitert · In diff: yes (geplant)
  - lib/training/startseite (Backend 1-2) — Problem: Ein Einheiten-Plan (`mode = "unit"`, fortlaufend oder nicht) hat keine Wochentage. Nach Backend 2 („Plan, Gruppen und Spiele gelesen, nichts davon auf dem Tag“ → Ruhetag) zeigt der Streifen an **jedem** Tag ohne Gruppe oder Spiel einen Ruhetag mit Batterie, obwohl der Athlet die Einheiten der Woche an einem beliebigen Tag machen soll. · Trigger: Athlet mit Einheiten-Plan. · Fix: In die Regel aufnehmen: Bei `mode = "unit"` ist kein Tag Ruhetag. Tage ohne Gruppe oder Spiel bleiben neutral (kein Zeichen, kein Name). Erledigte Einheiten dürfen über `logged_date` auf ihren Tag (Haken). Gegenprobe im Testskript: Einheiten-Plan, Woche ohne Gruppe → 0 Ruhetage. · Owner: backend · Class: a — Athleten mit Einheiten-Plan sähen eine falsche Aussage · In diff: yes (geplant)
  - lib/plans/activePlan.ts:136-163, page.tsx:55 — Problem: Die Seite lädt **einen** Plan (`pickActivePlan`: läuft heute, sonst zuletzt gelaufen, sonst nächster). Zwei Fälle: Plan A endet Mittwoch und Plan B beginnt Donnerstag; oder der Plan beginnt erst am Mittwoch dieser Woche. Dann liegen Tage der Woche außerhalb des geladenen Plans. Backend 2 nennt sie „Ruhetag“, auch wenn B dort Training hat. „Nächstes: …“ sieht B ebenfalls nicht. · Trigger: Planwechsel oder Planbeginn mitten in der Kalenderwoche. · Fix: Ruhetag nur für Tage in [`plan.start_date`, `planEndDate(plan)`] (fortlaufend: kein Ende). Für Tage außerhalb gibt es zwei Möglichkeiten: (a) Die Tage der Pläne aus `picked.others` laden, die die Woche berühren, mit `.in("plan_id", …)` in derselben Abfrage `training_days` (keine neue Runde, `loadActivePlan` liefert `others` schon). (b) Kein Urteil zeigen, nur das Datum. Gegenprobe: Plan endet Mi, nächster beginnt Do. · Owner: backend · Class: a — falscher „Ruhetag“ an einem Trainingstag · In diff: yes (geplant)
  - Plan mit Start am Mittwoch (Look-at) — Problem: Der Plan nennt den Fall, aber nicht die Regel. `training_days.weekday` ist der Platz in der Planwoche, nicht der Kalender-Wochentag (Start Mi: Woche 1, Wochentag 1 = Mittwoch; `lib/week.dateForDay`, 0177:13-20). `ladeZeichenDesPlans` braucht die **Planwochen** der Kalenderwoche: Bei Start Mi überdeckt eine Kalenderwoche zwei Planwochen. Wer `rawCurrentWeek` oder eine einzelne Woche übergibt, verliert die Zeichen an Mo/Di oder Do-So. · Trigger: Plan mit Start an einem anderen Tag als Montag. · Fix: In Backend 1 festhalten: Datum nur über `lib/training/einheitDatum.datumDerEinheit` bzw. `dateForDay`, nie über `weekday` als Kalendertag und nicht über `training_days.date` (0177 eingespielt? Vermutung, ungeprüft). Wochen für die Zeichen über `lib/week.planwochenZwischen(start, montag, sonntag)`. Die Abfrage steht im selben `Promise.all` wie `training_days` (dafür ist sie gebaut, zeichenServer.ts:120-127). Gegenprobe: Start Mi, Einheit (1,1) und (2,6) → Mi und Mo der nächsten Kalenderwoche. · Owner: backend/frontend · Class: a — falsche Tage und Zeichen im Streifen · In diff: yes (geplant)
  - Backend 4 / Aussehen „Hauptknopf“ — Problem: Für „nicht lesbar“ (ath-1aam) sagt der Plan „ein Satz, der Weg zum Fragebogen bleibt offen“. Offen bleibt, was der **Hauptknopf** dann zeigt: Kommt der Check vor dem Training? Pulsiert der Punkt mit „Noch offen“? Pulsiert er, behauptet er „offen“ für etwas Ungelesenes (Satz 2). Steht das Training vorn, hat der Fragebogen keinen Weg mehr, denn die Kacheln von Wellness und HRV gibt es nur noch in der Reha-Ansicht. Dasselbe gilt für Belastung: `offen.rpe = ladefehler != null || …` (page.tsx:176) würde mit dem neuen Knopf pulsieren. · Trigger: monitoring_config, ein Eintrag oder `ladeBelastung` nicht lesbar. · Fix: Im Plan festlegen. Vorschlag: „nicht lesbar“ hat in `startAufgabe` denselben Rang wie „offen“. Der Knopf heißt „Morgen-Check“ bzw. „Belastung eintragen“, aber ohne Punkt und ohne „Noch offen“; die kleine Zeile trägt den Satz (`VERFAHREN_NICHT_LESBAR` bzw. „Belastung nicht geladen“). Gegenprobe: nicht lesbar → `art` ≠ „erledigt“/„frei“, Punkt aus. Entscheidung Lead/HG. · Owner: backend (startAufgabe), frontend · Class: a — Satz 2, Athlet erreicht es beim Lesefehler · In diff: yes (geplant)
  - Aussehen „Hauptknopf“ vs. Entwurf start.js:25 — Problem: Der Entwurf benennt den festen Knopf um, sobald ein anderer Tag gewählt ist: „Heutiges Training starten“ (`V==="d"&&wahl!==heute`). Der Plan übernimmt das nicht. Steht Donnerstag groß im Feld, liest sich „Athletiktraining starten“ unten wie der Start von Donnerstag. · Trigger: anderen Tag antippen, heute Training offen. · Fix: In „Aussehen“ ergänzen: anderer Tag gewählt → Knopf „Heutiges Training starten“, Ziel unverändert die Einheit von heute. · Owner: frontend · Class: a — falsche Erwartung beim Tippen, sichtbar für jeden Athleten mit Training heute · In diff: yes (geplant)
  - components/training/start/AbsageZeile.tsx:42-60 — Problem: Die Absage hält ihren optimistischen Stand und die Fehlermeldung in `useState`. Wechselt der neue Client-Teil den Tag und hängt das Tagesfeld von heute dabei aus, gehen beide verloren. Scheitert das Speichern, während ein anderer Tag gewählt ist, kommt man zurück zu „heute“ und sieht weder Zurückspringen noch Meldung. Das ist das stille Zurückspringen aus design-system 1d. · Trigger: „Absagen“ tippen, sofort einen anderen Tag wählen, Aktion scheitert (Netz, `ANDERES_KONTO_SATZ`). · Fix: Im Plan festhalten: `AbsageZeile` bleibt beim Tageswechsel eingehängt (nur verborgen), oder ihr Stand wandert in den Client-Teil der Tageswahl. `kontoId` und `datum = heute` bleiben wie heute. · Owner: frontend · Class: a — geteiltes Gerät und Absage sind Look-at-Punkte, der Fall ist mit einem Tipp erreichbar · In diff: yes (geplant)
  - Controls per layer — Problem: „Anzeige: Blick des frontend mit erzwungenen Lesefehlern“ ist kein Werkzeug, denn kein Weg im Plan erzwingt einen Lesefehler. Device kann es nicht, und das Testskript prüft nur die reine Regel. Ob `page.tsx` den Fehler jeder Quelle liest und als „nicht gelesen“ weitergibt, prüft niemand: Ein getesteter Helfer beweist nicht, dass sein Aufrufer verdrahtet ist (conventions C). Genau dort lag ath-1aam. · Fix: Lesen und Umsetzen der Fehler in einen Lader in `lib/training/` legen, der den Client als Argument bekommt. Das Testskript gibt eine Attrappe, die genau **eine** Tabelle scheitern lässt, je Quelle einmal. Erwartet wird jeweils „nicht gelesen“ und kein Ruhetag, kein „kein Plan“, kein „nichts offen“. Kaputte Fassung: Fehler einer Quelle ignorieren → rot. `page.tsx` ruft nur den Lader. Runden: Der Lader behält die Struktur der `Promise.all`, Budget `/training` 7. · Owner: backend · Class: a — ohne das bleibt das Abnahmekriterium „Lesefehler“ ungeprüft · In diff: yes (geplant)
  - Aussehen „Spiel: … Uhrzeit (falls vorhanden)“ — Problem: `match_days` hat keine Uhrzeit (0103:23-38: date, opponent, home, kind, note). Das „15:30“ des Entwurfs gibt es in den Daten nicht. Storage ist „not needed“. · Fix: Im Plan streichen: Am Spieltag steht keine Uhrzeit, nur Gegner und Heim/Auswärts (`spielOrt`). Keine erfundene Zeit. · Owner: lead (Plan) · Class: h — Wortlaut des Plans; ohne Korrektur sucht frontend eine Spalte, die es nicht gibt · In diff: yes
  - Client-Teil (Frontend 1) — Problem: Der Plan sagt nicht, was in den Client-Teil geht. `ladeZeichenDesPlans` lädt Übungen mit `category`/`body_region`, und die Seite hat Zugriff auf Reha- und Monitoringdaten. · Fix: Im Plan festhalten: Der Client-Teil bekommt nur `heute` (vom Server, `jetztBerlin`; im Browser kein `new Date()`, auch nicht für „Morgen“) und sieben fertige Tagesobjekte (Datum, Kürzel, Zeichen-Schlüssel, Name, Zeiten, `dayId`, erledigt, Spiel-Gegner/Ort). Keine Zeilen, keine Übungen, keine Werte. · Owner: frontend · Class: h — heute fließt kein Gesundheitswert, die Regel verhindert, dass einer hineinrutscht · In diff: yes
Class closed: n/a
Evidence: Gelesen: Plan ath-pz7.6.md; `bd show ath-pz7.6 ath-1aam`; `src/app/training/page.tsx` (ganz); `components/training/start/StartAnsicht.tsx`, `AbsageZeile.tsx`; `lib/training/startseite.ts`; `lib/plans/zeichenServer.ts:55-200`; `lib/plans/loadActivePlan.ts`; `lib/plans/activePlan.ts`; `lib/week.ts` (dateForDay, planwochenZwischen); `lib/rollingPlan.ts:24-125`; `lib/training/einheitDatum.ts:40-150`; `lib/monitoringConfig.ts:30-113`; `lib/physio/sichtbar.ts`; `app/training/actions.ts:1110-1138` (setAbsage, revalidatePath); Migrationen 0059:25-38 (monitoring_config_select, kein player), 0103 (match_days ohne Uhrzeit), 0046/0102 (unique slot), 0177:1-40, 0030; `scripts/ladezeit/budget.json` (`/training`: runden 7, abfragen 29, ohneRiegel 8); Entwurf `start.js` (BAU.d, knopf, unten). grep: Aufrufer `ladeMonitoringConfig` (monitoringTeam, briefing), Leser `monitoring_config` in wellness/acwr (Admin-Client). Keine Tests, keine Mutation, keine Datenbank, keine App.
Not checked: `scripts/ladezeit/zaehle.mjs` gab ohne Argument nichts aus (wohl ein Modul für `test-ladezeit.mjs`); Runden nur aus dem Quelltext gelesen. Ob 0177 in der echten Datenbank steht: Vermutung, ungeprüft. `sym.js`/`start.css` (Maße), `bewegung`-Ausnahme, Leistenhöhen: Sache von device. RLS von match_days/training_absences/physio_appointments für Athleten nicht nachgelesen (Lesen geht heute, die Seite zeigt Daten). Reha-Zweig nur auf Verluste gelesen: Er bleibt laut Plan unverändert.
Blocked tool calls: Ein `grep -o` mit Längenbereich in ARCHITEKTUR.md → ugrep „exceeds complexity limits“ (Exit 2) → mit `grep -c` und gezielten Dateien weitergemacht. Sonst keine.

## Backend report — ath-pz7.6 (mit ath-1aam), Durchgang 1

Did:
- `src/lib/training/startTag.ts` (neu): Vertrag wörtlich aus dem Plan. `diff` gegen den Block im Plan und gegen die Kopie von frontend (`ath-pz7-6-startseite/src/lib/training/startTag.ts`): beide leer.
- `src/lib/training/startseiteLaden.ts` (neu): `ladeStartseite`, der eine Lader der Seite (Festlegung 1). Clients kommen als Argument, `monitoring_config` über den **Admin-Client** (`ladeMonitoringConfig(admin, teamId)`). Jede Quelle liest ihren Fehler, Würfe werden zu „nicht lesbar“ (`lies`; `loadActivePlan(...).catch`; `ladeBelastung(...).catch`). Runden: 1 (alles am Profil, auch Monitoring und Verletzung) → nur mit Verletzung: Reha-Inhalte → nur in der Reha: Plan archivieren; sonst nur bei fortlaufendem Einheiten-Plan `ensureRollingWeeks`, dann Tage + Tage anderer Pläne + Zeichen in **einem** `Promise.all`. Andere offene Pläne, die Mo bis So der Folgewoche berühren, kommen mit (Festlegung 4). Datum nur über `datumDerEinheit`, beim Einheiten-Plan `logged_date`. Zeichen-Wochen über `planwochenZwischen(start, Montag, Montag+13)` (Festlegung 5).
- `src/lib/training/startseite.ts` (erweitert, rein): `startWoche` (sieben `StartTag`, Ruhetag-Regel nach Festlegung 4), `startEinheit`, `fragebogen` und `belastungsBogen` (aus / offen / erledigt / unlesbar), `startKnopf` (unlesbar hat den Rang von offen, aber ohne Punkt und mit Satz; bei zwei Einheiten die erste offene mit Namen), `naechsteEinheit` (über `naechstesTraining`), `feldKnopf` (Knopf im Feld, rein, für den Browser), `naechsterPhysioTermin` (aus page.tsx umgezogen). Dazu die Sätze `TRAINING_NICHT_GELADEN`, `SPIELE_NICHT_GELADEN`, `TERMIN_NICHT_GELADEN`, `ABSAGE_NICHT_GELADEN`, `WELLNESS_NICHT_GELADEN`, `HRV_NICHT_GELADEN`, `BELASTUNG_NICHT_GELADEN`, `NAME_OHNE_ZEICHEN`. `absageZeile` nimmt jetzt additiv `abgesagt: boolean | null` an (null: kein „Absagen“ und kein „doch dabei“, Satz).
- `src/lib/plans/loadActivePlan.ts`: additiv `fehler: string | null` bei einer Fehlerantwort. Ein Wurf geht weiter wie bisher, damit sich die anderen Aufrufer nicht ändern.
- `scripts/test-startseite-laden.mjs` (neu).
- Nicht angefasst: `src/app/training/page.tsx`, Komponenten. Die alten Exporte (`wochenStreifen`, `startAufgabe`, `heutigesTraining`, `Aufgabe`, `StreifenTag`) bleiben, bis frontend umverdrahtet hat. Danach haben sie keinen Aufrufer mehr und sollten gelöscht werden.

**Für frontend: Aufruf und Rückgabe**
```ts
import { ladeStartseite, type Startseite } from "@/lib/training/startseiteLaden";
import { feldKnopf, absageZeile, spielAbstand, spielOrt } from "@/lib/training/startseite";

const profile = await requireUser();
const daten: Startseite = await ladeStartseite(
  { supabase: createClient(), admin: createAdminClient() },
  profile,                 // { id, team_id, role }
  jetztBerlin()            // { datum, uhrzeit }, ein Zeitpunkt
);
if (daten.ansicht === "reha") { /* RehaHome */ } else { /* StartAnsicht */ }
```
```ts
type Startseite = StartseiteDaten | RehaDaten;

interface StartseiteDaten {
  ansicht: "start";
  heute: string;                       // vom Server, im Browser kein new Date()
  kw: number;
  tage: StartTag[];                    // immer 7, Mo–So
  knopf: StartKnopf | null;            // Hauptknopf; null = nichts offen
  naechstes: { datum: string; dayId: string; name: string; zeichen: Zeichen | null } | null;
  plan: "wochentage" | "einheiten" | "keiner" | "unbekannt";   // „Noch kein Plan“ nur bei "keiner"
  trainingSatz: string | null;         // TRAINING_NICHT_GELADEN statt „kein Plan“
  einheitenPlan: StartEinheit[] | null; // Einheiten-Plan: Liste im Feld von heute
  spiel: { naechstes: NaechstesSpiel | null; satz: string | null };  // satz = SPIELE_NICHT_GELADEN
  physio: { termin: { datum: string; zeit: string } | null; satz: string | null } | null; // null = keine Kachel; satz = TERMIN_NICHT_GELADEN statt „Kein Termin“, Link bleibt
  absage: { abgesagt: boolean | null; gruppenGelesen: boolean };     // abgesagt null = nicht lesbar
  fragen: { wellness: Fragebogen; hrv: Fragebogen; belastung: Fragebogen };
}
interface Fragebogen { stand: "aus" | "offen" | "erledigt" | "unlesbar"; satz: string | null }

interface RehaDaten {
  ansicht: "reha"; heute: string;
  injury; recommendations: string[]; planItems; painReportedToday: boolean; planCheckedToday: boolean; // wie bisher an RehaHome
  fragen: { wellness: Fragebogen; hrv: Fragebogen };  // Karte, wenn stand !== "aus"; done = "erledigt"; bei "unlesbar" Karte mit satz
  physio: (wie oben) | null;
  archiviert: { planId: string; fehler: string | null } | null;  // der Plan, den die Reha eben archiviert hat (der Lader schreibt, wie vorher die Seite)
}
```
- Knopf im Feld je gewähltem Tag, im Browser: `feldKnopf({ tag, heute: daten.heute, knopf: daten.knopf, naechstes: daten.naechstes, plan: daten.plan })` → `{art:"ansehen",text,href} | {art:"zurueck",text} | {art:"naechstes",text:"Nächstes: Fr, 18.12.",zusatz:name,href} | {art:"leistung",text,href} | null`.
- Absage: `AbsageZeile` mit `datum = daten.heute`, `abgesagt = daten.absage.abgesagt` (jetzt `boolean | null`, `absageZeile` kann das), `gruppenGelesen = daten.absage.gruppenGelesen`, Termin = `tage[heute].mannschaft[0] ?? null`.
- Ladezeit, gezählt mit `analysiereSeite` aus `scripts/ladezeit/zaehle.mjs` an einer Probeseite nur im Speicher (Seite ruft nur `requireUser` und `ladeStartseite`): `runden 2, abfragen 31, ohneRiegel 8`, heute `7 / 29 / 8`. Das Budget von `/training` braucht `abfragen 31`. Begründung für die +2: Tage anderer Pläne (Festlegung 4) und `ladeZeichenDesPlans` (Zeichen). Die 29 enthielten noch keine Zeichen.

Why:
- Festlegung 8 verlangt, dass ein Test den Aufrufer der Regeln prüft, nicht nur die Regeln (bei ath-1aam fehlte genau das). Deshalb liest der Lader alles, und das Testskript lässt je Quelle eine Abfrage scheitern.
- `loadActivePlan` wirft weiter: Sonst hätten die drei anderen Aufrufer bei einem Wurf still „kein Plan“ statt eines Fehlers bekommen (Familie „halb umgestellt“).
- Monitoring und Verletzung liegen jetzt in Runde 1, denn sie hängen nur am Profil. Darum zählt die Seite 2 Runden statt 7.
- Name einer Einheit: der Zeichen-Name, bei `null` oder „neutral“ „Athletiktraining“ („Neutral“ versteht kein Athlet). Beim Einheiten-Plan bleiben die Namen von heute („Woche n · Einheit II“, Plan: „es bleibt beim heutigen Inhalt“).

Evidence:
- `node scripts/test-startseite-laden.mjs` → `OK – 180 Pruefungen gruen (davon 21 kaputte Fassungen rot an der benannten Pruefung)`. Die kaputten Fassungen und die Prüfung, die jeweils rot werden muss (das prüft das Skript selbst, K1–K21):
  - Gruppenfehler verworfen → „F-group_members-fehler kein Ruhetag; Di, Do, So unbekannt“
  - `ladeMonitoringConfig(supabase, …)` → „R1 monitoring_config ueber den Admin-Client: Wellness und HRV offen“ (RLS-Attrappe: keine Zeile, kein Fehler)
  - Planfehler verworfen → „F-training_plans-fehler nie „kein Plan““
  - Spielfehler verworfen → „F-match_days-fehler Kachel mit Satz, kein Ruhetag, Sa unbekannt“
  - Absagefehler verworfen → „F-training_absences-fehler Absage unbekannt“
  - Physiofehler verworfen → „F-physio_appointments-fehler „Termin nicht geladen“ statt „Kein Termin““
  - Wellness- bzw. HRV-Eintrag: Fehler verworfen → „F-wellness_entries-fehler …“ / „F-hrv_entries-fehler …“
  - Tagefehler verworfen → „F-training_days-fehler Plan bekannt, Tage unbekannt: …“
  - Wurf in `ladeBelastung` nicht gefangen → „F-belastung-wurf kein Wurf“
  - andere Pläne nicht geladen → „W1 Do und Fr: Training aus Plan B, mit Zeichen“
  - Wochentag als Kalendertag → „S1 Woche 1 Tag 1 ist Mittwoch; vor dem Start „leer““
  - Zeichen nur Planwoche 1 → „S2 Naechstes (2,6) = Mo 28.12. mit Zeichen“
  - Ruhetag ohne Planbereich → „U1 Einheiten-Plan: 0 Ruhetage …“ und (außerhalb) „S1 …“
  - unlesbar zählt nicht als offen → „F2 monitoring_config, heute ohne Training: Knopf nicht „nichts offen““
  - Punkt auch bei unlesbar → „F-monitoring_config-fehler Knopf fuehrt hin, ohne Punkt, mit Satz“
  - zwei Einheiten: die erste statt der ersten offenen → „T3 erste erledigt: die zweite“
  - Eintrag nicht lesbar als offen → „P1 Fragebogen: alle neun Faelle“
  - Absage nicht lesbar zeigt „Absagen“ → „F-training_absences-fehler Zeile ohne „Absagen“, mit Satz“
  - Gruppen-Lesefehler übersehen in `startWoche` → „F-group_members-wurf kein Ruhetag; …“
  - Jede Quelle (group_members, training_plans, match_days, training_absences, physio_appointments, wellness_entries, hrv_entries, monitoring_config, Belastung, training_days, Zeichen) scheitert einzeln, als Fehlerantwort und als Wurf. Jedes Mal geprüft: kein Wurf, nie „keiner“, Knopf nie null, keine Datenbankmeldung im Ergebnis.
- `node scripts/check.mjs start` → `GRUEN – tsc und 3 Testskripte (15.4 s)` (test-startseite, test-startseite-laden, test-startseiten-rollen).
- `node scripts/check.mjs ladezeit` → `GRUEN – tsc und 1 Testskripte (14.5 s)` (Seite unverändert, Budget 7/29/8 gehalten).
- `npx tsc --noEmit` → keine Ausgabe, Exit 0.
- grep der Aufrufer: `loadActivePlan` in `app/training/page.tsx:55`, `app/admin/templates/actions.ts:1456`, `app/admin/live/page.tsx:232`, `lib/briefing/load.ts:209`; alle kompilieren mit dem additiven Feld unverändert. `absageZeile` in `components/training/start/AbsageZeile.tsx` (übergibt `boolean`, weiter gültig).
- Nicht gelaufen: volle Suite, `next build`, `next lint` (Lead bzw. frontend). Kein Lauf gegen den lokalen Stack. Die Attrappe ist nicht RLS.

ARCHITEKTUR.md, vorgeschlagene Zeilen (docs-Durchgang):
- Zeile 69 ersetzen: „Was zeigt die Startseite des Athleten (Woche als Reiter, Tagesfeld, Hauptknopf, Knopf im Feld, Kacheln)? (ath-pz7.6) | `lib/training/startseite` — `startWoche` (sieben `StartTag`; Ruhetag nur in einem gelesenen Wochentags-Plan bei gelesenen Plänen, Tagen, Gruppen, Spielen; Einheiten-Plan nie Ruhetag; nicht lesbar → `unbekannt` mit Satz), `startKnopf`, `feldKnopf`, `fragebogen`/`belastungsBogen` (aus/offen/erledigt/unlesbar; unlesbar hat den Rang von offen, ohne Punkt), `naechsteEinheit`, `naechstesSpiel`, `tagesTermine`, `absageZeile`. Vertrag mit der Ansicht: `lib/training/startTag`. Lader: `lib/training/startseiteLaden.ladeStartseite` (einziger Leser der Seite; `monitoring_config` über den Admin-Client). Test `test-startseite`, `test-startseite-laden`“
- Zeile 96, „Grenze“: der Satz über `app/training/page` entfällt; die Startseite liest über `ladeStartseite` → `ladeMonitoringConfig(admin, …)`.
- Zeile 165: `ladeZeichenDesPlans` hat jetzt einen Aufrufer (`ladeStartseite`).

Questions raised:
- Sensible Daten: Der Lader liest von Wellness, HRV und Schmerz nur, ob es einen Eintrag gibt (Spalte `id`, geprüft in B13). Das Ergebnis enthält keine Werte. `RehaDaten` gibt wie bisher `injury` (body_code, Status, Daten) an die Ansicht. Das ist unverändert und gehört zu critical.
- Zweite Befunde, nicht gebaut (Vorschläge für Befund-Beads):
  1. Die übrigen Aufrufer von `loadActivePlan` lesen `fehler` nicht. Bei einer Fehlerantwort zeigen Live (`admin/live/page.tsx:232`) und die Kurzakte (`lib/briefing/load.ts:209`) „kein Plan“. `templates/actions.ts:1456` behandelt den Athleten als „ohne laufenden Plan“. Klasse a (Betreuer erreichen es bei einem Lesefehler), Size S je Stelle.
  2. Reha-Zweig: Ein Fehler bei `injuries` zeigt die normale Startseite statt der Reha. Fehler bei `pain_reports`/`rehab_plan_checks` sehen aus wie „heute nicht gemeldet/abgehakt“. Ein Fehler beim Archivieren wird jetzt zurückgegeben (`archiviert.fehler`), aber nicht angezeigt. Klasse a (Satz 2), der Plan schloss die Reha bis auf den Fragebogen aus.
  3. `physioSichtbar`: Ein Lesefehler sieht aus wie „Buchung nicht nutzbar“ (keine Kachel). Klasse h.
  4. „Nächstes“ sieht nur Pläne, die bis Ende der Folgewoche beginnen. `pickActivePlan` zieht einen abgelaufenen Plan einem kommenden vor. Ein Plan, der in drei Wochen beginnt, erscheint deshalb nicht. Klasse h, unverändert gegenüber vorher.
  5. Nach der Verdrahtung durch frontend: `wochenStreifen`, `startAufgabe`, `heutigesTraining`, `Aufgabe`, `StreifenTag` ohne Aufrufer → löschen (neue-regel §4). Ebenso die Tests dazu in `test-startseite.mjs`.

Blockers: none

Blocked tool calls: `git worktree list` → Hook `git_lead_only.py` (team-Plugin): „git is reserved for the team lead“ → nicht wiederholt. Ich wollte nur den Ort des frontend-Worktrees wissen und habe ihn mit `ls` des Workspace-Ordners gefunden (nur lesend, für den diff der Vertragsdatei).

Leftovers: `/private/tmp/claude-501/s/185168139383/scratchpad/zaehle-probe.mjs` und `vertrag.ts` (Scratchpad, nur gelesen/gezählt). Das Testskript legt bei jedem Lauf einen Ordner `startseite-laden-*` im System-Temp an (wie `test-lesefehler-b1qr`). Nichts committet.
