# Fortschritt – Badminton Counter (Garmin Forerunner 245)

> Letzte Aktualisierung: 2026-06-06

## Status: Grundgerüst erstellt

---

## Erledigt

### Projektstruktur & Build-Konfiguration
- [x] `manifest.xml` – App-Typ `watchapp`, Produkt `fr245`, `minApiLevel 3.0.0`
- [x] `monkey.jungle` – Build-Konfiguration für fr245

### Ressourcen
- [x] `resources/strings/strings.xml` – alle Textbausteine (A, B, Menüpunkte, Titel)
- [x] `resources/settings/settings.xml` – optionale Einstellung Erstaufschläger via Garmin Connect
- [ ] `resources/drawables/launcher_icon.png` – **fehlt noch** (Platzhaltergrafik nötig)

### Source-Dateien
- [x] `source/BadmintonApp.mc` – `AppBase`, `getInitialView()` liefert `StartView` + `StartDelegate`
- [x] `source/GameModel.mc` – vollständige Spiellogik
  - Zustand: `scoreA`, `scoreB`, `server`, `firstServer`, `_history`
  - `addPoint(player)` – Rally-Point-Logik, Undo-Stack befüllen
  - `undo()` – letzten Punkt zurücknehmen
  - `reset()` – auf 0:0, Erstaufschläger bleibt
  - `serveSide()` – BWF-Einzel-Aufschlagregel (gerade/ungerade → Zelle)
- [x] `source/StartView.mc` – Erstaufschläger-Auswahl-Ansicht
- [x] `source/StartDelegate.mc` – UP/DOWN/SELECT navigieren zu `GameView`
- [x] `source/GameView.mc` – Spielfeld-Rendering (2×2-Raster, Aufschlagzelle, Punkte)
- [x] `source/GameDelegate.mc` – Tastenbelegung im Spiel + `OptionsDelegate` für Menü

---

## Offen / Nächste Schritte

### Pflicht (v1)
- [ ] **Launcher-Icon** erstellen (`resources/drawables/launcher_icon.png`, mind. 70×70 px)
- [ ] **Im Simulator testen** (Connect IQ Simulator, Gerät „Forerunner 245")
  - Aufschlagfeld-Logik bei 0:0, 1:0, 0:1, 2:0 … prüfen
  - Undo über mehrere Schritte
  - Menü-Navigation (Reset / Startseite)
- [ ] **App-ID anpassen** – `manifest.xml` UUID durch echte Garmin-Developer-ID ersetzen (bei Bedarf)
- [ ] **Sicherheitsbereich prüfen** – Punktestand-Zahlen nicht hinter Displayrand des runden Screens

### Optional (nach v1)
- [ ] Spielende-Erkennung (21 Punkte, 2 Vorsprung, Deckel 30)
- [ ] Satz-/Spielzählung (Best of 3) mit Seitenwechsel nach Satz
- [ ] Vibration bei 20/Spielball
- [ ] `Application.Storage` – Spielstand über App-Neustart hinweg sichern
- [ ] Doppel-Modus

---

## Bekannte Offene Fragen

| Frage | Kontext |
|---|---|
| Display-Mapping Aufschlagrichtung | Tabelle in `architecture.md` §6 am realen Spiel gegenprüfen; Anpassung nur in `GameModel.serveSide()` |
| `FONT_NUMBER_HOT` Verfügbarkeit | Auf FR245 vorhanden (API 3.x), im Simulator bestätigen |
| Menü-Icon | `launcherIcon` in manifest.xml referenziert `launcher_icon` – muss im Drawables-Ordner liegen |
