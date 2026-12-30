# docs/grosses-update.md – Einfügungen für 0175 (storage ath-pz7.12)

Stand des Fahrplans im Worktree `task/ath-pz7.12-gruppen` (Basis f13932e).
0173/0174 (ath-pz7.7) stehen hier noch nicht; ihre Zeilen kommen beim Merge
dazu, darum die Zählungen unten als „+1“ formuliert.

Nachweis, dass 1 und 3 `test-migrations` genügen: Kopie des Fahrplans mit
genau diesen beiden Einfügungen (`fahrplan-probe.mjs` → `fahrplan-mit-0175.md`),
`FAHRPLAN=<kopie> node scripts/test-migrations.mjs` → „OK – 540 Pruefungen
gruen (173 Migrationen)“. Ohne sie: rot, 1 von 540 („0175_… steht weder in
der Marke „auf main“ noch in der Übersicht“).

## 1. Übersicht 2.1 – Zeile direkt nach `| 0158 |`

Datei: `fahrplan-zeile-0175.txt` (eine Zeile, wörtlich übernehmen).

## 2. Absatz „Die 32 kommen nicht in Nummernfolge an“ (Abschnitt 2)

Nach „0158 nach 0155,“ einfügen: „0175 direkt nach 0158,“. Die Zählung
„Seit v2.0.0 sind **33 Migrationen**“ und „Die 32 kommen …“ steigen je um
eins (dazu 0173/0174 von ath-pz7.7, falls schon gemergt); die Zählung selbst
gehört dem docs-Durchgang (die Zahlen im Text sind heute schon nicht gleich:
33 und 32).

## 3. Schritt 4 (2.5) – Haken direkt nach dem Haken 0158

Datei: `fahrplan-haken-0175.txt` (wörtlich). Dazu:
- Überschrift `### 2.5 Schritt 4 – … 0155, 0158, 0175, 0160, …` und die
  fett gesetzte Reihenfolge darunter: „0158, **0175**, 0160“; Zusatz „0175
  direkt nach 0158“.
- Im Absatz darunter nach „Läuft 0151 später noch einmal, danach 0158 noch
  einmal (2.1).“: „**Ist 0175 eingespielt, bricht 0158 dann ab: erst
  Rückweg 0175, dann 0158, dann 0175** (Abschnitt „0175“).“

## 4. Strukturabfrage Schritt 1 – neue letzte Zeile nach der Zeile 0172

```sql
  ('0175', to_regprocedure('public.gruppen_tage_setzen(uuid, integer[], jsonb, jsonb, integer)') is not null and exists (select 1 from pg_policies where schemaname = 'public' and tablename = 'group_members' and policyname = 'gm_write' and position('pl.active' in coalesce(with_check, '')) > 0))
```

(Die Zeile davor, heute die letzte mit `0172`, braucht dann ein Komma; die neue
Zeile steht nach ihr und ist die letzte: dann ohne Komma am Ende. Lokal: true
nach 0175, false nach Rückweg 0175.) Erwartung darunter: eine Zeile mehr,
0175 **false** vor dem Update.

## 5. Abschnitt „## 0175 – …“ – nach dem Abschnitt „0172“ (Ende der Datei)

Datei: `fahrplan-abschnitt-0175.md` (wörtlich, mit Zählabfrage 0175-A und
Prüfabfrage 0175-C).

## 6. Rückwege 2.6

- Absatz „brauchen keinen bestimmten Code“: 0175 gehört **nicht** dazu
  (Rückweg 0175 braucht den alten Code).
- „Dreizehn Paare“ → „Vierzehn Paare“; im ersten Spiegelstrich („bricht schon
  die zu früh eingespielte Datei ab“, „acht Paaren“ → „neun Paaren“) ergänzen:
  „Rückweg 0158 (vor dem von 0175)“.
- Paarliste, neuer Punkt: „erst `0175_rueckweg.sql`, dann `0158_rueckweg.sql`
  (der Rückweg 0158 erwartet `gm_write` im Wortlaut von 0158 und bricht sonst
  ohne Änderung ab; lokal zurückgerollt geprobt);“
- Rückweg-Tabelle, Zeile nach `| 0158 |`:

```
| 0175 | alter Code (Abschnitt „0175“); **vor Rückweg 0158** | nichts, keine Daten: Gruppen und Mitglieder bleiben, wie die Funktion sie geschrieben hat. Wieder offen: Ein Athletiktrainer kann über die Schnittstelle einen fremden, inaktiven oder Nicht-Spieler in eine Gruppe seiner Mannschaft schreiben; „eine Gruppe je Spieler und Tag“ hält wieder nur der Code (lokal belegt, zurückgerollt; zweiter Lauf ändert nichts; 0175 danach erneut einspielbar) |
```

- In der Zeile `| 0158 |` der Rückweg-Tabelle ergänzen: „ist 0175
  eingespielt, **erst Rückweg 0175**, sonst bricht die Datei ohne Änderung ab“.
- Absatz unter der Tabelle („Rückweg 0158 und ein erneutes 0158 auch nicht“):
  0175 braucht kein erneutes 0155, Rückweg 0175 auch nicht (lokal
  zurückgerollt: 0155, Rückweg 0155 und beide hintereinander lassen 0175
  unberührt, `anon` ohne Ausführrecht).
