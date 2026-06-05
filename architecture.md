# Architektur – Badminton Counter (Garmin Forerunner 245)

> Status: Entwurf v1 · Zielgerät: **Garmin Forerunner 245** (Basisvariante, *nicht* die Music-Version) · Plattform: **Connect IQ / Monkey C**

## 1. Überblick

Eine eigenständige Connect-IQ-**Watch-App**, die als Badminton-Zähler für **Einzel** (Spieler **A** gegen Spieler **B**) dient. Der gesamte Bildschirm stellt das Spielfeld als längliches **2×2-Raster** dar (oben Hälfte A, unten Hälfte B, das Netz als waagerechte Mittellinie). Der Punktestand steht oben bzw. unten, das aktuelle **Aufschlagfeld** wird hervorgehoben und mit dem Buchstaben des aufschlagenden Spielers (**A**/**B**) beschriftet. Punkte werden über die **Hoch-/Runter-Taste** vergeben.

Getroffene Annahmen (bei Bedarf anpassen):
- **Einzel**, nicht Doppel. Doppel ist als Erweiterung in Abschnitt 9 skizziert.
- *"Startseite wählen"* wird als **Startaufstellung** interpretiert: vor dem Spiel wählt man, **welcher Spieler zuerst aufschlägt** (und damit faktisch die Startseite). Dafür gibt es eine eigene Startansicht.
- Rally-Point-Zählung bis 21, Sieg mit 2 Punkten Vorsprung, Deckel bei 30 — als **optionale** Regel im Modell vorgesehen, standardmäßig nur reines Zählen ohne Spielende-Logik.

## 2. Zielplattform & Rahmenbedingungen

| Eigenschaft | Wert | Konsequenz für die App |
|---|---|---|
| Gerät | Forerunner 245 (Part: `fr245`) | nur diese eine Produkt-ID im Manifest nötig |
| Display | 240 × 240 px, **rund**, MIP-Farbdisplay | Inhalte in den eingeschriebenen Bereich legen; Ecken meiden |
| Eingabe | **5 physische Tasten, kein Touch** | gesamte Bedienung über Tasten-Events |
| Sprache/SDK | Monkey C, Connect IQ | App-Typ `watchapp` |
| `minApiLevel` | **3.0.0** (sicher; FR245 unterstützt ~3.x) | keine System-4/5-Features verwenden |

Hinweis zur Farbe: Das MIP-Display ist farbfähig, aber transflektiv — kräftige Vollflächen-Farben für die Aufschlag-Hervorhebung funktionieren gut, feine Farbverläufe weniger.

## 3. Technologie & Architekturmuster

Die App folgt dem in Connect IQ üblichen **View/Delegate/Model**-Muster (eine schlanke MVC-Variante):

- **`AppBase`** – Einstiegspunkt, liefert die erste `View` + zugehöriges `Delegate`.
- **`WatchUi.View`** – zeichnet in `onUpdate(dc)`; rein darstellend, hält keine Spiellogik.
- **`WatchUi.BehaviorDelegate`** (erbt von `InputDelegate`) – verarbeitet Tasten und ruft Methoden im Modell auf, danach `WatchUi.requestUpdate()`.
- **`GameModel`** – einziger Ort für Zustand und **Badminton-Regeln**. Views/Delegates greifen nur lesend bzw. über klar definierte Methoden zu.

Trennung der Verantwortlichkeiten: Die Regel-Logik (wer schlägt auf, welches Feld) lebt **ausschließlich** im `GameModel` und ist damit ohne Display testbar.

## 4. Komponenten

```
BadmintonCounter/
├── manifest.xml              # App-Typ, Produkt fr245, minApiLevel, Berechtigungen
├── monkey.jungle             # Build-Konfiguration
├── resources/
│   ├── drawables/
│   │   └── launcher_icon.png
│   ├── strings/
│   │   └── strings.xml       # Beschriftungen (A, B, Titel, Menüpunkte)
│   └── settings/
│       └── settings.xml      # optional: Voreinstellungen via Garmin Connect
└── source/
    ├── BadmintonApp.mc       # AppBase, getInitialView()
    ├── GameModel.mc          # Zustand + Regeln (Aufschlag, Punkte, Undo)
    ├── StartView.mc          # Startseite: Erstaufschläger/Seite wählen
    ├── StartDelegate.mc      # Tasten der Startseite
    ├── GameView.mc           # Spielfeld zeichnen (Raster, Punkte, A/B)
    └── GameDelegate.mc       # Tasten im Spiel: +Punkt, Undo, Menü
```

### 4.1 `GameModel`
Hält den gesamten Zustand und kapselt die Regeln:

- `scoreA`, `scoreB` : Number
- `server` : `A` oder `B` — der aktuell aufschlagende Spieler
- `firstServer` : auf der Startseite gewählter Erstaufschläger
- `history` : Stack der letzten Aktionen für **Undo**
- optional: `targetScore = 21`, `cap = 30`, `gameOver` : Boolean

Kernmethoden:
- `addPoint(player)` – erhöht den Punktestand des Spielers; in Rally-Zählung wird der **Gewinner des Ballwechsels zum Aufschläger** (`server = player`); legt Eintrag auf `history`.
- `undo()` – macht den letzten Punkt rückgängig.
- `serveSide()` – leitet das Aufschlagfeld aus `server` + dessen Punktestand ab (siehe Abschnitt 6).
- `reset()` – setzt auf 0:0 zurück, behält die Startaufstellung.

## 5. Bildschirm-Layout & Ablauf

### 5.1 Ansichtsfluss
```
StartView ──[START bestätigt]──▶ GameView ──[lang UP]──▶ Menü (Reset / Startseite)
   ▲                                                          │
   └──────────────────[„Startseite wählen"]──────────────────┘
```

### 5.2 GameView (240×240, rund)
- Das Spielfeld füllt mittig den Bildschirm: senkrechtes Rechteck, durch eine waagerechte **Netzlinie** in zwei Hälften geteilt, jede Hälfte zusätzlich senkrecht halbiert → **2×2-Zellen**.
- **Oben** der Punktestand von A, **unten** der von B (große Zahl-Font, z. B. `FONT_NUMBER_HOT`).
- Die **Aufschlagzelle** wird farbig gefüllt; darin der Buchstabe **A** oder **B**.
- Empfohlene Zeichenreihenfolge in `onUpdate(dc)`: Hintergrund löschen → Feldrahmen → Netzlinie → Rasterlinien → Aufschlagzelle füllen → Buchstabe in Zelle → Punktestände oben/unten.
- Sicherheitsbereich des runden Displays beachten (Zahlen nicht zu weit an den oberen/unteren Rand).

## 6. Badminton-Aufschlaglogik (Einzel)

Regel (BWF, Einzel): Der **Punktestand des Aufschlägers** bestimmt das Aufschlagfeld — bei **gerader** Zahl von **rechts**, bei **ungerader** von **links** (aus Sicht des Aufschlägers, Blick zum Netz). Der Aufschläger ist in der Rally-Zählung stets der Gewinner des letzten Ballwechsels.

Daraus ergibt sich diese Standard-Zuordnung auf das Display (Konvention: A = obere Hälfte mit Blick nach unten, B = untere Hälfte mit Blick nach oben):

| Aufschläger | Punktestand des Aufschlägers | Feld (Spielersicht) | Zelle auf dem Display |
|---|---|---|---|
| A (oben) | gerade (0, 2, 4 …) | rechts | **oben-links** |
| A (oben) | ungerade (1, 3, 5 …) | links | **oben-rechts** |
| B (unten) | gerade (0, 2, 4 …) | rechts | **unten-rechts** |
| B (unten) | ungerade (1, 3, 5 …) | links | **unten-links** |

Wichtig: Die Abbildung „rechts/links → Display-Zelle" hängt von der gewählten Blickrichtungs-**Konvention** ab. Die Tabelle oben ist ein konkreter, sinnvoller Standard; bitte einmal am echten Spiel gegenprüfen und die Zuordnung in `serveSide()` an einer Stelle zentral anpassen, falls eure Sicht anders ist. Unveränderlich ist nur: bei jedem eigenen Punkt **wechselt** das Aufschlagfeld die Seite (Parität kippt), und der Rückschläger steht **diagonal gegenüber**.

Bei 0:0 schlägt der auf der Startseite gewählte `firstServer` aus seinem **rechten** Feld auf.

## 7. Tastenbelegung (FR245)

Empfehlung: Im `GameDelegate` die rohen Key-Events über `onKey(evt)` mit den `WatchUi.KEY_*`-Konstanten auswerten — das ist für einen Zähler präziser als die semantischen Callbacks.

| Taste am FR245 | Event / Key | Aktion in der App |
|---|---|---|
| UP (Mitte links, kurz) | `KEY_UP` / `onNextPage` | **+1 Punkt für oben (A)** |
| DOWN (unten links, kurz) | `KEY_DOWN` / `onPreviousPage` | **+1 Punkt für unten (B)** |
| START/STOP (oben rechts) | `KEY_ENTER` / `onSelect` | Bestätigen · Spiel starten · Menüpunkt wählen |
| BACK/LAP (unten rechts) | `KEY_ESC` / `onBack` | Zurück · **Undo** (letzten Punkt zurück) |
| UP lang halten | `KEY_MENU` / `onMenu` | Optionsmenü (Reset, Startseite wählen) |
| LIGHT (oben links) | — | Beleuchtung, vom System belegt |

## 8. Zustand & Persistenz

- **Laufender Spielstand** lebt im `GameModel` im Arbeitsspeicher. Optional in `Application.Storage` (`Storage.setValue`/`getValue`) sichern, damit ein Spiel nach dem Schließen der App fortgesetzt werden kann.
- **Voreinstellungen** (z. B. Standard-Erstaufschläger, Zielpunktzahl) optional über `resources/settings/settings.xml` + `Application.Properties`, editierbar in der Garmin-Connect-App.
- Die **Startaufstellung** wird in der `StartView` gewählt und beim Wechsel in die `GameView` ins Modell geschrieben.

## 9. Erweiterungsideen (nicht für v1 nötig)

- **Spielende-Erkennung**: 21 Punkte, 2 Vorsprung, Deckel 30 → Sieger-Anzeige.
- **Satz-/Spielzählung** (Best of 3) mit Seitenwechsel.
- **Doppel**: zwei Spieler pro Seite; die Gerade/Ungerade-Regel gilt für den Punktestand der **aufschlagenden Seite**, plus Spielerrotation beim Aufschlagrecht-Gewinn.
- **Vibration** beim Erreichen von 20/Spielball.
- **Verlauf/Historie** des Spiels nach dem Match.

## 10. Build & Test

- Build-Ziel im `monkey.jungle` auf `fr245` setzen; im **Connect IQ Simulator** (Gerät „Forerunner 245") testen, dort lassen sich die fünf Tasten emulieren.
- Die Regel-Funktionen (`addPoint`, `serveSide`, `undo`) sollten ohne UI testbar sein — Schwerpunkt der Tests: Aufschlagfeld bei jeder Punkt-Parität, korrekter Aufschläger-Wechsel, Undo über mehrere Schritte.
