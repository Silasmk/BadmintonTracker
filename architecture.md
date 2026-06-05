# Architektur – Badminton Counter (Garmin Forerunner 245)

> Status: Entwurf v1 · Zielgerät: **Garmin Forerunner 245** (Basisvariante, *nicht* die Music-Version) · Plattform: **Connect IQ / Monkey C**

## 1. Überblick

Eine eigenständige Connect-IQ-**Watch-App**, die als Badminton-Zähler für ein **4-Spieler-Rotationsspiel** dient. Pro Netzseite (oben / unten) stehen je ein Spieler **a** und ein Spieler **b** — insgesamt also **a1** (oben), **b1** (oben), **a2** (unten), **b2** (unten).

Das Display zeigt das Spielfeld als **2×2-Raster** (Netz = waagerechte Mittellinie). Jede Zelle gehört einem Spieler; die aktuell aufschlagende Zelle wird hervorgehoben und mit dem Kürzel des Aufschlägers beschriftet. Punkte werden über die **Hoch-/Runter-Taste** vergeben.

**Aufschlag-Reihenfolge** (fest, zyklisch):  
`a1 → a2 → b1 → b2 → a1 → …`  
Der erste Aufschlag geht immer an **a1** (a startet stets).

Zell-Layout auf dem Display:

```
┌──────┬──────┐
│  a1  │  b1  │  ← obere Feldhälfte
├──────┼──────┤   (Netz)
│  a2  │  b2  │  ← untere Feldhälfte
└──────┴──────┘
```

Getroffene Annahmen:
- Rally-Point-Zählung bis 21, Sieg mit 2 Punkten Vorsprung, Deckel bei 30 — als **optionale** Regel im Modell vorgesehen, standardmäßig nur reines Zählen ohne Spielende-Logik.
- Die Punktestände werden **pro Seite** (oben / unten) geführt, also als Teamwertung a-Seite vs. b-Seite.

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

- `scoreTop`, `scoreBottom` : Number — Punkte der oberen (a1/b1) bzw. unteren (a2/b2) Seite
- `serveIndex` : 0..3 — Index in der festen Reihenfolge `[a1, a2, b1, b2]`; bestimmt den aktuellen Aufschläger und dessen Zelle
- `history` : Stack der letzten Aktionen für **Undo**
- optional: `targetScore = 21`, `cap = 30`, `gameOver` : Boolean

Hilfskonstanten:
```
SERVE_ORDER = [a1, a2, b1, b2]   // feste Rotation
```

Kernmethoden:
- `addPoint(side)` – erhöht `scoreTop` oder `scoreBottom`; in Rally-Zählung wechselt **immer** der Aufschlag zur nächsten Station (`serveIndex = (serveIndex + 1) % 4`), **außer** die gerade aufschlagende Seite hat den Punkt gewonnen — dann **bleibt** der Aufschlag bei ihr (Standard-Badminton); legt Eintrag auf `history`.
- `currentServer()` – gibt `SERVE_ORDER[serveIndex]` zurück (a1/a2/b1/b2).
- `serverCell()` – gibt die Display-Zelle (TOP_LEFT / TOP_RIGHT / BOTTOM_LEFT / BOTTOM_RIGHT) des aktuellen Aufschlägers zurück.
- `undo()` – macht den letzten Punkt rückgängig.
- `reset()` – setzt auf 0:0 zurück, `serveIndex = 0` (a1 startet).

## 5. Bildschirm-Layout & Ablauf

### 5.1 Ansichtsfluss
```
StartView ──[START bestätigt]──▶ GameView ──[lang UP]──▶ Menü (Reset)
                                    ▲                         │
                                    └─────────[Reset]─────────┘
```
Die `StartView` dient nur noch als Willkommensbildschirm / Bestätigung — eine Spielerauswahl entfällt, da **a1 immer als Erster aufschlägt**.

### 5.2 GameView (240×240, rund)
- Das Spielfeld füllt mittig den Bildschirm: senkrechtes Rechteck, durch eine waagerechte **Netzlinie** in zwei Hälften geteilt, jede Hälfte zusätzlich senkrecht halbiert → **2×2-Zellen**.
- Feste Spieler-Zellen: oben-links = **a1**, oben-rechts = **b1**, unten-links = **a2**, unten-rechts = **b2**.
- **Oben** der Punktestand der oberen Seite, **unten** der der unteren Seite (`FONT_NUMBER_HOT`).
- Die **Aufschlagzelle** wird farbig gefüllt; darin das Kürzel des Aufschlägers (**a1** / **a2** / **b1** / **b2**) in einem lesbaren Text-Font (kein `FONT_NUMBER_*`, da dieser nur Ziffern enthält).
- Empfohlene Zeichenreihenfolge in `onUpdate(dc)`: Hintergrund löschen → Feldrahmen → Netzlinie → Rasterlinien → Aufschlagzelle füllen → Kürzel in Zelle → Punktestände oben/unten.
- Sicherheitsbereich des runden Displays beachten (Zahlen nicht zu weit an den oberen/unteren Rand).

## 6. Aufschlaglogik (4-Spieler-Rotation)

Die Aufschlagreihenfolge ist **fest vorgegeben** und zyklisch:

```
a1 → a2 → b1 → b2 → a1 → …
```

Zuordnung Spieler ↔ Display-Zelle (unveränderlich):

| Spieler | Display-Zelle |
|---|---|
| a1 | oben-links |
| b1 | oben-rechts |
| a2 | unten-links |
| b2 | unten-rechts |

**Aufschlagwechsel-Regel** (Rally-Point):
- Gewinnt die **aufschlagende** Seite den Ballwechsel → Punkt für sie, Aufschlag **bleibt** bei ihr (aber der Aufschläger bleibt derselbe Spieler, kein Weiterschalten).
- Gewinnt die **rückschlagende** Seite → Punkt für sie, Aufschlag wechselt zum **nächsten** Spieler in der Rotation.

Startzustand: `serveIndex = 0` → **a1** schlägt auf (Zelle oben-links). Kein Auswahlbildschirm nötig, da a immer startet.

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
- **Vibration** beim Erreichen von 20/Spielball.
- **Verlauf/Historie** des Spiels nach dem Match.
- **Namenseingabe** für die vier Spieler (a1/a2/b1/b2) über Garmin Connect.

## 10. Build & Test

- Build-Ziel im `monkey.jungle` auf `fr245` setzen; im **Connect IQ Simulator** (Gerät „Forerunner 245") testen, dort lassen sich die fünf Tasten emulieren.
- Die Regel-Funktionen (`addPoint`, `serveSide`, `undo`) sollten ohne UI testbar sein — Schwerpunkt der Tests: Aufschlagfeld bei jeder Punkt-Parität, korrekter Aufschläger-Wechsel, Undo über mehrere Schritte.
