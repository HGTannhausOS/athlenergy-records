## Critical review — ath-4ul4
Reviewing: diff `entwicklung...task/ath-4ul4-zyklus-karte` an a4d85a1 (Basis a7ac00d), depth standard (Gesundheitsdaten), round 1
Verdict: pass

Kurz: An allen fünf Punkten der Liste hält der Diff. Betreuer ohne sichtbare Verhütungsangabe bekommen bei „hormonell“ und bei „keine Zyklen“ in beiden Akten dasselbe Objekt, dieselben Karten in derselben Reihenfolge, denselben Fehlerzustand und dasselbe HTML. Für den Browser sind beide Fälle nicht zu unterscheiden. `not_applicable` hängt nur an `getStaffCycleDetail(...).contraceptive`, also an der Zeilenregel, nie an der Freigabezeile. Die Seite der Athletin ist Zeichen für Zeichen unverändert. Das habe ich gegen a7ac00d nachgeprüft, unabhängig von den Konstanten im Test. Gefunden habe ich nur zwei Befunde der Klasse h. Der eine liegt im Diff: Die Übergabe von `detail` in den Akten sichert nur das Lesen, kein Test. Der andere ist älter und liegt außerhalb der Liste: ein ASCII-Anführungszeichen im Symptom-Hinweis.

### Punkt 1: beide Akten, „hormonell“ gegen „keine Zyklen“ (Betreuer ohne sichtbare Angabe)

| Kanal | hormonell, Angabe nicht sichtbar | nicht hormonell / ohne Einstellung / Kupferspirale, 0 Zyklen | gleich? |
|---|---|---|---|
| Insights, Objekt | `insightsFuerBetreuer`, frisch gebaut: `{applicable:true, active:false, cycleCount:0, insights:[]}` (`auswertungBetreuer.ts:99-102`) | Lader-Zweig `cycleCount < MIN_CYCLES` (`cyclePhaseInsights.ts:123-124`) → dieselben vier Felder, über `insightsFuerBetreuer:103-115` einzeln übernommen, `insights: []` | ja |
| Wellness, Objekt | frisch: `cycleCount:0`, `overall` alle `null`, `phases:[]` (`:139-142`) | Zweig `cycleCount < MIN_CYCLES \|\| well.length === 0` (`cycleWellness.ts:199-206`) → `emptyOverall`, `phases:[]`. Wellness-Einträge ohne Zyklen ändern daran nichts (V1b prüft genau das: Die Attrappe „keine Zyklen“ trägt Wellness und RPE) | ja |
| Text | beide Objekte laufen durch denselben Code: `BetreuerInsightsKarte` → `CycleInsightsCard ansicht="betreuer"`, also `insightsZuWenigDaten("betreuer", 0)` und `wellnessZuWenigDaten(0)`. Es gibt keinen zweiten Wortlaut | | ja |
| Zahl | „aktuell 0“ / „aktuell 0 Zyklen“ (HG Gate A) | dasselbe | ja |
| Reihenfolge | Detailkarte, Insights, Wellness (`admin/akte/.../page.tsx:127-129`, `physio/akte/.../page.tsx` ebenso) | dieselbe | ja |
| Fehlerzustand | `cycle_settings` scheitert → `unreadable` → `ZyklusNichtGeladenKarte`, in beiden Fällen gleich (V6) | gleich | ja; spätere Lesefehler: ath-o6kn, bekannt |
| Protokoll | keine Zeile (V1 prüft `zeilen: []`) | keine Zeile | ja |
| Browser | `ZyklusKartenBetreuer`, `CycleInsightsCard`, `CycleWellnessMatrix` und `ZyklusNichtGeladenKarte` sind Server-Komponenten: kein `"use client"`; die Treffer in `zyklusKartenTexte.ts:8` und `zyklusNichtGeladen.ts:9` sind Kommentare. Ihre Props stehen also nicht im RSC-Payload, nur das HTML. Das HTML ist gleich, weil die Objekte gleich sind | | ja |
| Zeit | eine Abfrage gegen 2 bis 5 | | bekannt, ath-o6kn, nicht gemeldet |

Die Rollenbedingung lädt `detail` immer, wenn `auswertung` geladen wird (`freigabe.ts:110-115`: `detail: rolleDarf`, `auswertung: rolleDarf && insights`). Es gibt also keinen Betreuer, der die Angabe sehen dürfte, die Detailkarte aber nicht bekäme.

### Punkt 2: `not_applicable` nur, wenn die Angabe selbst sichtbar ist

- `siehtHormonelleVerhuetung` (`auswertungBetreuer.ts:79-83`) verlangt `detail.contraceptive.status === "visible"` und `isHormonalContraception(use, type)`. Eine Freigabezeile kommt in der Signatur gar nicht vor.
- `visible` entsteht in `getStaffCycleDetail` (`cycleFlagsServer.ts:238-265`) nur, wenn die **Sitzung** des Betreuers die Zeile aus `cycle_settings` bekommt. Auf `cycle_settings` gibt es genau zwei Policies: `cycle_settings_own` (0085) und `cycle_settings_staff_read` mit `cycle_can_see(…, 'contraceptive')` (0086:86-88), also Freigabe UND zuständig. Gesucht mit `grep "on public.cycle_settings" supabase/migrations`.
- Beide Akten geben `detail: cycleDetail` weiter, unverändert aus der ersten Runde (`admin:83,86`, `physio:81,84`). Gebaut wird nichts.
- Ist die Angabe nicht lesbar, nicht sichtbar oder „ohne Wert“, oder zeigt sie eine andere Verhütung als der Lader (Wettlauf), kommt immer 0, nie der Satz (V1 Sichten, V4). Die umgekehrte Lage gibt nur preis, was der Betrachter ohnehin sieht: Die Detailkarte zeigt „Pille“, der Lader liest inzwischen „nein“, und die Karte zeigt die gewöhnliche Auswertung.

### Punkt 3: Seite der Athletin

- `training/zyklus/page.tsx` steht nicht im Diff. Sie ruft weiter `getCycleInsights` und `getCycleWellnessCorrelation` und zeichnet die Karten ohne `ansicht`, also als `"athletin"`. Bei `applicable:false` kommt weiter `null` (`CycleInsightsCard.tsx:29`, `CycleWellnessMatrix.tsx:46`).
- Wortlaut: Ich habe ein eigenes Skript gegen das JSX von a7ac00d laufen lassen (`git show`, Zeilenumbrüche wie im Browser zu einem Leerzeichen), Codepunkt für Codepunkt, ohne die Konstanten des Tests. Alle fünf Kartentexte sind gleich (siehe Evidence). Den RPE-Satz der Athletin habe ich aus dem Diff gelesen: `${kern} deinem Zyklusmittel.` ergibt denselben Text wie die alte Vorlage.
- Erreicht `textBetreuer` ihren Browser? Nein. `CycleInsightsCard` ist eine Server-Komponente und wird nur von `training/zyklus/page.tsx` und `ZyklusKartenBetreuer` eingebunden, beide auf dem Server. Dass die Karte als Kind von `<ZyklusAktionen>` (Client) steht, ändert daran nichts: Server-Kinder kommen gerendert an, ohne ihre Props. Und wenn es doch so wäre, spielte es keine Rolle. `textBetreuer` ist ihr eigener Hinweis in dritter Person, aus denselben Werten, und trägt keine Angabe, die sie nicht schon in `text` hat.
- Sichtbar neu für sie ist nur der Satz `FREIGABE_AMPEL_HINWEIS` in `CycleAccessManager`, wie geplant (Gate A Frage 1). Der Wortlaut ist Sache von HG an Gate B.

### Punkt 4: weitere Leser, selbst gesucht

`grep -rn` über `src` und `scripts` nach `getCycleInsights|getCycleWellnessCorrelation|isHormonalContraception|getStaffCycleInsights|getStaffCycleWellnessCorrelation|CycleInsightsCard|CycleWellnessMatrix|textBetreuer` sowie nach `applicable`:
- `getCycleInsights` und `getCycleWellnessCorrelation` stehen in `src` nur noch an drei Stellen: in ihren Definitionen, in `training/zyklus/page.tsx` (Athletin) und in `lib/cycle/auswertungBetreuerServer.ts`. Keine Akte, kein Briefing, kein Hub nennt sie.
- `isHormonalContraception` steht in `cycle.ts` (Definition), in den beiden Ladern der Athletin, in `auswertungBetreuer.ts`, in `freigabeServer.ts` (die Ampel schweigt), in `export-actions.ts` (VBG) und auf der Seite der Athletin. Ampel und VBG-Export ändert der Diff nicht.
- Briefing (`lib/briefing/load.ts`, `PlayerBriefingModal`) und Start- bzw. Mannschaftsseiten (`lib/hub.ts`, `hub/mannschaft/[teamId]/page.tsx`) lesen nur die Ampel (`getStaffCycleFlag`/`freigegebeneAmpeln`) und keine Auswertung.
- PDF: Keine der sieben jsPDF-Dateien (`components/progress/*`, `components/analytics/ReportPdfButton.tsx`, `lib/analytics/*`) enthält „cycle“ oder „zyklus“.
- `applicable` in `cycleFlags.ts` und `CycleInsight.tsx:6` gehört zum Ampel-Status der Athletin, einem anderen Typ, und ist unberührt.
- Einbauorte: `BetreuerInsightsKarte` und `BetreuerWellnessKarte` stehen nur in den zwei Akten. `CycleInsightsCard` und `CycleWellnessMatrix` stehen nur in `ZyklusKartenBetreuer` und auf der Seite der Athletin.

### Punkt 5: Werden V und W aus dem genannten Grund rot?

- **V1/V1b** vergleichen das ganze Objekt kanonisch (`kanon`, sortierte Schlüssel) mit dem Wert von Hand und mit dem, was der Lader für „keine Zyklen“ in drei Fassungen wirklich liefert. Geprüft wird in drei Sichten ohne sichtbare Angabe, das Protokoll eingeschlossen. Die Attrappe für „hormonell“ trägt 3 Zyklen, Wellness, RPE und Symptome. V0 stellt sicher, dass dieselben Daten ohne Verhütung eine volle Auswertung ergeben; ohne V0 wäre V1 zahnlos. Die Gegenprobe „Durchreichen“ macht `return roh` und muss an V1 rot werden. Das passt: Das rohe Objekt unterscheidet sich vom erwarteten genau in `applicable:false`.
- **V5** prüft die reine Abbildung mit einem rohen Objekt, das Zahlen trägt. Nur so können die Gegenproben „echte Zykluszahl“, „echte Phasen“ und „echte Hinweise“ rot werden, denn der Lader der Athletin liefert bei „hormonell“ ohnehin Nullen. Das ist richtig gebaut und so begründet.
- **V3/V3b/V4**: Die Gegenproben „ehrlicher Satz nie“ (→ V3) und „ehrlicher Satz für jeden mit Detailkarte“ (→ V1, Sicht „Zeile da, Regel nein“) treffen die Regel von beiden Seiten.
- Der Mechanismus der Gegenproben verlangt, dass genau die genannte Prüfung rot wird (`rot.has(g.muss)`), nicht nur irgendein Exitcode. Eine Ersetzung, die nicht greift, ist selbst rot (`:1246-1249`). Danach läuft die echte Fassung noch einmal.
- **W**: W0 verlangt alle drei Hinweisarten aus dem echten Betreuer-Lader, W0b, dass die Suche nach der Anrede jeden Satz der Athletin findet. Damit kann W1 nicht leer laufen. W1b prüft das ganze Ergebnis als JSON und fängt so auch ein zweites Feld. W3 und W3b halten den Wortlaut der Athletin fest; dass die Konstanten im Test richtig aus a7ac00d stammen, habe ich unabhängig bestätigt (siehe oben). Grenze, im Bericht schon benannt: Die Suche kennt nur „du/dich/dir/dein…/trag weiter“.
- Was V und W **nicht** sehen: welches `detail` eine Akte übergibt (Befund 1), und ob die Wellness-Karte in der Akte mit `ansicht="betreuer"` gezeichnet wird. `BetreuerWellness` passt auch in die Ansicht der Athletin; für die Insights-Karte lehnt tsc das ab. Das hat backend 2 selbst benannt. Heute hält beides: `ZyklusKartenBetreuer.tsx:57` setzt `ansicht="betreuer"`, und es gibt keinen weiteren Einbauort. Es ginge nur um den Wortlaut, nicht um Daten, deshalb kein eigener Befund.

Findings:
  - `scripts/test-zyklus-ampel-akte.mjs:852-867` (L5/L6) gegen `src/app/admin/akte/[playerId]/page.tsx:83,86` und `src/app/physio/akte/[playerId]/page.tsx:81,84` — Problem: Dass `not_applicable` nur an der Zeilenregel hängt, sichert V für die Funktion in `lib/`. In der Akte ist die Regel an `detail: cycleDetail` gebunden. Dass dieses Argument das unveränderte Ergebnis von `getStaffCycleDetail` ist, prüft kein Test: L5 prüft nur Namen, und tsc nimmt jedes von Hand gebaute `CycleDetail` an. Heute stimmt beides, gelesen. · Trigger: Eine spätere Änderung baut `detail` in einer Akte aus der Freigabezeile `contraceptive` (etwa `{ days: …, contraceptive: { status: "visible", … } }` nach einem Grant-Select). Das wäre genau Befund 5 der Planprüfung, und `check.mjs` bliebe grün. · Fix: In L6 je Akte zusätzlich prüfen (Text ohne Kommentare), dass beide Betreuer-Lader mit `detail: cycleDetail` gerufen werden, dass `cycleDetail` nur aus dem Destrukturieren der ersten Runde mit `getStaffCycleDetail(` stammt und dass die Akte `"contraceptive"` nicht nennt. Dazu eine Gegenprobe, die in einer Akte `detail: cycleDetail` durch ein gebautes Objekt ersetzt (Größe S). Eine Textprüfung belegt die Verdrahtung nicht ganz, fängt aber genau diesen Rückfall. · Owner: backend (Testskript) · Class: h — heute nicht erreichbar, kein geplantes Feature ändert diese Übergabe; es geht um eine fehlende Verdrahtungskontrolle · In diff: yes (das Testskript ist Teil des Diffs; ob es in dieser Aufgabe mitkommt, entscheidet der Lead)
  - `src/lib/cyclePhaseInsights.ts:229` (outside the list, älter als der Diff) — Problem: Der Symptom-Hinweis öffnet mit dem deutschen „, schließt aber mit dem ASCII-Zeichen `"`: `„${label}" tritt gehäuft …`. Das gehört zur Fehlerfamilie „Flüchtigkeit“ (ASCII-`"` in deutschen Anführungen). Der Diff hat die Zeile nur in `fuerBeide(…)` eingepackt. Neu ist, dass W3 (`scripts/test-zyklus-ampel-akte.mjs:622`) und W1d den falschen Schluss jetzt Wort für Wort festhalten. Wer ihn behebt, muss also auch den Test ändern. · Trigger: Jede Athletin oder jeder Betreuer mit einem wiederkehrenden Symptom sieht `„Unterleibskrämpfe" tritt …`. · Fix: `“` statt `"` in der Vorlage, dazu W3 `ATHLETIN_HINWEISE.symptom` angleichen (Größe S). · Owner: backend · Class: h — Wortlaut, kein Datenfehler · In diff: no (die Zeile steht im Diff nur als Kontext, ihr Text ist unverändert)

Class closed: n/a

Evidence:
- Gelesen an a4d85a1: der ganze Diff unter `src/` (`git diff entwicklung...task/ath-4ul4-zyklus-karte -- src/`) und `--stat` (12 Dateien); `admin/akte/[playerId]/page.tsx` ganz; `physio/akte/[playerId]/page.tsx:25-104`; `lib/cyclePhaseInsights.ts:40-239`; `lib/cycleWellness.ts:30-220`; `lib/cycleFlagsServer.ts:130-299`; `lib/cycle/freigabe.ts:60-116`; `training/zyklus/page.tsx:120-254`; `scripts/test-zyklus-ampel-akte.mjs:130-239, 385-724, 795-1284`. Dazu Plan, Report (backend 1 und 2, frontend 1) und meine Planprüfung `critical-plan-1.md`.
- Suchen: die Lesersuche oben; `grep -rln "use client"` über `components/cycle`, `components/akte` und die drei Seitenordner; `grep "on public.cycle_settings" supabase/migrations` → nur 0085 `cycle_settings_own` und 0086 `cycle_settings_staff_read`; die jsPDF-Dateien nach `cycle|zyklus` → kein Treffer; `bd search "tritt gehäuft"` und `bd search "Anführung"` → kein vorhandener Befund.
- Wortlaut der Athletin, unabhängig vom Test: `node /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-4ul4-diff-r1/critical/wortlaut-vergleich.mjs <worktree>` (liest das alte JSX mit `git show a7ac00d:…`, die neuen Konstanten aus `zyklusKartenTexte.ts`) → `gleich` für insightsUntertitel, insightsKeineMuster, wellnessUntertitel, insightsZuWenig (n=0), wellnessZuWenig (n=0); Exit 0. Das Skript endet mit 1, sobald ein Paar abweicht oder ein Muster nichts findet (dann `null` ≠ Text). Eine verdorbene Fassung habe ich nicht laufen lassen.
- Keine Prüfskripte gelaufen: Es gab keinen Verdacht auf einen roten Test, und der Gesamtlauf an diesem Stand war laut Auftrag grün (160 Testskripte). Keine Mutation, keine Kopie des Projekts.
- Repo unberührt: `git status --untracked-files=all --short` → leer.

Not checked:
- `scripts/ladezeit/zaehle.mjs` / `check.mjs ladezeit`: nicht gelaufen. Ohne Argumente gibt `zaehle.mjs` nichts aus, es ist eine Bibliothek für `test-ladezeit.mjs`. Gelesen: Die Betreuer-Lader rufen die vorhandenen Lader in derselben zweiten Runde, ohne neue Abfrage. Der Zähler verfolgt Importe über mehrere Stufen (`zaehle.mjs:12`). Ladezeit stand nicht in der Liste.
- Aussehen (die „nicht anwendbar“-Karte, der längere Hinweissatz in `text-xs` auf dem Handy, der RPE-Satz in der Akte): Das sieht nur device (Schritte 1 bis 6).
- `AkteView`/`buildAkte` (Client-Komponente der Akte): außerhalb des Diffs und der Liste. Ob dort etwas Zyklusbezogenes in den Payload geht, habe ich nicht geprüft.
- Zeitkanal und spätere Lesefehler (ath-o6kn), die Ampel (Gate A), ath-272s: laut Auftrag nicht erneut betrachtet.
- `scripts/datenschutz/pruefe.mjs`: Die lokale Datenbank ist belegt. Am Schema, an RLS und an Rechten ändert der Diff nichts.

Blocked tool calls: `git rev-parse HEAD task/ath-4ul4-zyklus-karte entwicklung` (wollte prüfen, ob der Worktree auf der Aufgabenspitze steht) → abgelehnt durch die Regel, die jeden git-Befehl auf den Namen des Sammelbranches HG vorlegt. HG war nicht da, der Lead antwortete: HEAD = Spitze = a4d85a1, Basis a7ac00d. → Nicht wiederholt; ich bin mit der Angabe des Leads weitergegangen. Sonst none.

Liegen gelassen (Scratch, für den Lead): `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-4ul4-diff-r1/critical/wortlaut-vergleich.mjs`. Im Worktree nichts.
