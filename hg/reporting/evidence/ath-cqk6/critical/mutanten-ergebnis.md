## 0 unveraendert
exit 0
OK – 410 Pruefungen gruen (davon 8 Gegenproben)

rote Pruefungen (0):



## 1 harmlos (Kommentar)
exit 0
OK – 410 Pruefungen gruen (davon 8 Gegenproben)

rote Pruefungen (0):



## 2 Freigaben nicht mit Liste geschnitten
exit 1

echte Fassung rot: A1 Ampeln aus allen Tagen (X rot); A3 Tage: jede Zeile genau einmal geliefert; F1 keine Ampel ohne Freigabe (N) oder ausserhalb (O)
ROT – 3 von 410 Pruefungen
rote Pruefungen (3):
  - A1 Ampeln aus allen Tagen (X rot)
  - A3 Tage: jede Zeile genau einmal geliefert
  - F1 keine Ampel ohne Freigabe (N) oder ausserhalb (O)


## 3 Kategorie ignoriert
exit 1

echte Fassung rot: A1 Ampeln aus allen Tagen (X rot); A3 Tage: jede Zeile genau einmal geliefert; F1 keine Ampel ohne Freigabe (N) oder ausserhalb (O); F2 ohne Freigabe: readable und leer, kein Dienstzugang
ROT – 4 von 410 Pruefungen
rote Pruefungen (4):
  - A1 Ampeln aus allen Tagen (X rot)
  - A3 Tage: jede Zeile genau einmal geliefert
  - F1 keine Ampel ohne Freigabe (N) oder ausserhalb (O)
  - F2 ohne Freigabe: readable und leer, kein Dienstzugang


## 4 Freigabe-Fehler wird leere Liste (Stille)
exit 1

echte Fassung rot: C1 cycle_access_grants/fehler: Ergebnis unreadable ohne Teil-Ampeln; C1 cycle_access_grants/wurf: Ergebnis unreadable ohne Teil-Ampeln; G3 Zyklus nicht lesbar: nie unauffaellig, bekanntes Flag bleibt
ROT – 4 von 410 Pruefungen
rote Pruefungen (4):
  - C1 cycle_access_grants/fehler: Ergebnis unreadable ohne Teil-Ampeln
  - C1 cycle_access_grants/wurf: Ergebnis unreadable ohne Teil-Ampeln
  - G3 Zyklus nicht lesbar: nie unauffaellig, bekanntes Flag bleibt
  - H. Fehler der Freigaben gibt alle frei: Ersetzung greift nicht – Quelltext umgebaut, Gegenprobe anpassen


## 5 Profile-Fehler toleriert
exit 1

echte Fassung rot: C1 profiles/fehler: Ergebnis unreadable ohne Teil-Ampeln; C1 profiles/wurf: Ergebnis unreadable ohne Teil-Ampeln
ROT – 3 von 410 Pruefungen
rote Pruefungen (3):
  - C1 profiles/fehler: Ergebnis unreadable ohne Teil-Ampeln
  - C1 profiles/wurf: Ergebnis unreadable ohne Teil-Ampeln
  - H. Fehler der Verhuetung verschluckt: Ersetzung greift nicht – Quelltext umgebaut, Gegenprobe anpassen


## 6 Tage-Fehler toleriert
exit 1

echte Fassung rot: C1 cycle_checkins/fehler: Ergebnis unreadable ohne Teil-Ampeln; C1 cycle_checkins/wurf: Ergebnis unreadable ohne Teil-Ampeln; C4 Seite 2 der Tage scheitert: unreadable; G5 Tage werfen: Zyklus fehlt, kein Wurf
ROT – 5 von 410 Pruefungen
rote Pruefungen (5):
  - C1 cycle_checkins/fehler: Ergebnis unreadable ohne Teil-Ampeln
  - C1 cycle_checkins/wurf: Ergebnis unreadable ohne Teil-Ampeln
  - C4 Seite 2 der Tage scheitert: unreadable
  - G5 Tage werfen: Zyklus fehlt, kein Wurf
  - H. Fehler der Verhuetung verschluckt: Ersetzung greift nicht – Quelltext umgebaut, Gegenprobe anpassen


## 7 Verhuetungs-Fehler: alle als nicht hormonell, ohne Dienstzugangs-Wurf
exit 1

echte Fassung rot: C1 cycle_settings/fehler: Ergebnis unreadable ohne Teil-Ampeln; C1 cycle_settings/wurf: Ergebnis unreadable ohne Teil-Ampeln; D2 nur cycle_settings scheitert: keine Ampel fuer H
ROT – 4 von 410 Pruefungen
rote Pruefungen (4):
  - C1 cycle_settings/fehler: Ergebnis unreadable ohne Teil-Ampeln
  - C1 cycle_settings/wurf: Ergebnis unreadable ohne Teil-Ampeln
  - D2 nur cycle_settings scheitert: keine Ampel fuer H
  - H. Fehler der Verhuetung verschluckt: Ersetzung greift nicht – Quelltext umgebaut, Gegenprobe anpassen


## 8 hormonell-Pruefung entfernt
exit 1

echte Fassung rot: A1 Ampeln aus allen Tagen (X rot); D1 hormonell: ohne Fehler keine Ampel
ROT – 2 von 410 Pruefungen
rote Pruefungen (2):
  - A1 Ampeln aus allen Tagen (X rot)
  - D1 hormonell: ohne Fehler keine Ampel


## 9 weiblich-Pruefung entfernt
exit 0
OK – 410 Pruefungen gruen (davon 8 Gegenproben)

rote Pruefungen (0):



## 10 createAdminClient ohne try
exit 1

echte Fassung rot: C6 ohne Dienstzugang: unreadable, kein Wurf
ROT – 1 von 410 Pruefungen
rote Pruefungen (1):
  - C6 ohne Dienstzugang: unreadable, kein Wurf


## 11 Kachel: Luecke heisst unauffaellig
exit 1

echte Fassung rot: G3 Zyklus nicht lesbar: nie unauffaellig, bekanntes Flag bleibt; G9 Plaene nicht lesbar: nie „ohne Plan“, Zyklus-Flag bleibt
ROT – 24 von 410 Pruefungen
rote Pruefungen (24):
  - F KP- [zyklus]: Markierung
  - F KP- [zyklus]: unauffaellig nur, wenn nichts fehlt
  - F KP- [ruhig]: Markierung
  - F KP- [ruhig]: unauffaellig nur, wenn nichts fehlt
  - F KP- [ruhig,ruhig]: Markierung
  - F KP- [ruhig,ruhig]: unauffaellig nur, wenn nichts fehlt
  - F K-Z [ohnePlan]: Markierung
  - F K-Z [ohnePlan]: unauffaellig nur, wenn nichts fehlt
  - F K-Z [ruhig]: Markierung
  - F K-Z [ruhig]: unauffaellig nur, wenn nichts fehlt
  - F K-Z [ruhig,ruhig]: Markierung
  - F K-Z [ruhig,ruhig]: unauffaellig nur, wenn nichts fehlt
  - F K-- [ohnePlan]: Markierung
  - F K-- [ohnePlan]: unauffaellig nur, wenn nichts fehlt
  - F K-- [zyklus]: Markierung
  - F K-- [zyklus]: unauffaellig nur, wenn nichts fehlt
  - F K-- [ruhig]: Markierung
  - F K-- [ruhig]: unauffaellig nur, wenn nichts fehlt
  - F K-- [ruhig,ruhig]: Markierung
  - F K-- [ruhig,ruhig]: unauffaellig nur, wenn nichts fehlt
  - F K-- [ohnePlan,zyklus]: Markierung
  - F K-- [ohnePlan,zyklus]: unauffaellig nur, wenn nichts fehlt
  - G3 Zyklus nicht lesbar: nie unauffaellig, bekanntes Flag bleibt
  - G9 Plaene nicht lesbar: nie „ohne Plan“, Zyklus-Flag bleibt


## 12 Kachel: unbekannt gleichrangig mit unauffaellig
exit 0
OK – 410 Pruefungen gruen (davon 8 Gegenproben)

rote Pruefungen (0):



## 13 Kachel: unbekannt nach unauffaellig
exit 1

echte Fassung rot: G3 Zyklus nicht lesbar: nie unauffaellig, bekanntes Flag bleibt; G5 Tage werfen: Zyklus fehlt, kein Wurf; G9 Plaene nicht lesbar: nie „ohne Plan“, Zyklus-Flag bleibt
ROT – 3 von 410 Pruefungen
rote Pruefungen (3):
  - G3 Zyklus nicht lesbar: nie unauffaellig, bekanntes Flag bleibt
  - G5 Tage werfen: Zyklus fehlt, kein Wurf
  - G9 Plaene nicht lesbar: nie „ohne Plan“, Zyklus-Flag bleibt


## 14 Kachel: Plaene-Luecke nicht genannt
exit 1

echte Fassung rot: G9 Plaene nicht lesbar: nie „ohne Plan“, Zyklus-Flag bleibt
ROT – 16 von 410 Pruefungen
rote Pruefungen (16):
  - F K-Z [ohnePlan]: was fehlt
  - F K-Z [ohnePlan]: Markierung
  - F K-Z [acwr]: was fehlt
  - F K-Z [zyklus]: was fehlt
  - F K-Z [ruhig]: was fehlt
  - F K-Z [ruhig]: Markierung
  - F K-Z [ruhig,ruhig]: was fehlt
  - F K-Z [ruhig,ruhig]: Markierung
  - F K-Z [ohnePlan,zyklus]: was fehlt
  - F K-- [ohnePlan]: was fehlt
  - F K-- [acwr]: was fehlt
  - F K-- [zyklus]: was fehlt
  - F K-- [ruhig]: was fehlt
  - F K-- [ruhig,ruhig]: was fehlt
  - F K-- [ohnePlan,zyklus]: was fehlt
  - G9 Plaene nicht lesbar: nie „ohne Plan“, Zyklus-Flag bleibt


## 15 Kachel: Kader-Fehler zeigt 0
exit 1

echte Fassung rot: G6 Kader nicht lesbar: keine Zahl, nie 0, nie unauffaellig
ROT – 57 von 410 Pruefungen
rote Pruefungen (57):
  - F -PZ []: Zahl
  - F -PZ []: nie 0 ohne Kader
  - F -PZ [ohnePlan]: Zahl
  - F -PZ [ohnePlan]: nie 0 ohne Kader
  - F -PZ [acwr]: Zahl
  - F -PZ [acwr]: nie 0 ohne Kader
  - F -PZ [zyklus]: Zahl
  - F -PZ [zyklus]: nie 0 ohne Kader
  - F -PZ [ruhig]: Zahl
  - F -PZ [ruhig]: nie 0 ohne Kader
  - F -PZ [ruhig,ruhig]: Zahl
  - F -PZ [ruhig,ruhig]: nie 0 ohne Kader
  - F -PZ [ohnePlan,zyklus]: Zahl
  - F -PZ [ohnePlan,zyklus]: nie 0 ohne Kader
  - F -P- []: Zahl
  - F -P- []: nie 0 ohne Kader
  - F -P- [ohnePlan]: Zahl
  - F -P- [ohnePlan]: nie 0 ohne Kader
  - F -P- [acwr]: Zahl
  - F -P- [acwr]: nie 0 ohne Kader
  - F -P- [zyklus]: Zahl
  - F -P- [zyklus]: nie 0 ohne Kader
  - F -P- [ruhig]: Zahl
  - F -P- [ruhig]: nie 0 ohne Kader
  - F -P- [ruhig,ruhig]: Zahl
  … 32 weitere


## 16 Hub: Plaene-Fehler wirft (Startseite reisst)
exit 1

echte Fassung rot: G9 Plaene nicht lesbar: nie „ohne Plan“, Zyklus-Flag bleibt; G10 Plaene nicht lesbar: Protokoll fest, ohne Meldung
ROT – 3 von 410 Pruefungen
rote Pruefungen (3):
  - G9 Plaene nicht lesbar: nie „ohne Plan“, Zyklus-Flag bleibt
  - G10 Plaene nicht lesbar: Protokoll fest, ohne Meldung
  - H. Plaene-Fehler als „ohne Plan“: Ersetzung greift nicht – Quelltext umgebaut, Gegenprobe anpassen


## 17 Hub: Zyklus-Ergebnis ignoriert Status (Map leer)
exit 1

echte Fassung rot: G3 Zyklus nicht lesbar: nie unauffaellig, bekanntes Flag bleibt; G5 Tage werfen: Zyklus fehlt, kein Wurf
ROT – 3 von 410 Pruefungen
rote Pruefungen (3):
  - G3 Zyklus nicht lesbar: nie unauffaellig, bekanntes Flag bleibt
  - G5 Tage werfen: Zyklus fehlt, kein Wurf
  - H. Fehler im Hub zaehlt als unauffaellig: Ersetzung greift nicht – Quelltext umgebaut, Gegenprobe anpassen

