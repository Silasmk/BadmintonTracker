import Toybox.Lang;

class GameModel {

    // Aufschlagzellen auf dem Display
    static const TOP_LEFT     as Number = 0;
    static const TOP_RIGHT    as Number = 1;
    static const BOTTOM_LEFT  as Number = 2;
    static const BOTTOM_RIGHT as Number = 3;

    // Seiten für addPoint
    static const SIDE_TOP    as Number = 0;
    static const SIDE_BOTTOM as Number = 1;

    // Aufschlag-Rotation: serveIndex 0..3
    //   0 = a1, Seite TOP
    //   1 = a2, Seite BOTTOM
    //   2 = b1, Seite TOP
    //   3 = b2, Seite BOTTOM
    //
    // topSwapped:    a1 und b1 haben ihre Hälften getauscht
    // bottomSwapped: a2 und b2 haben ihre Hälften getauscht
    //
    // Seitenwechsel-Regel (Standard-Doppel):
    //   Gewinnt das aufschlagende Team einen weiteren Punkt,
    //   tauschen Aufschläger und Partner die Hälften ihrer Seite.

    var scoreTop      as Number;
    var scoreBottom   as Number;
    var serveIndex    as Number;
    var topSwapped    as Boolean;
    var bottomSwapped as Boolean;

    private var _history as Array<Dictionary>;

    function initialize() {
        scoreTop      = 0;
        scoreBottom   = 0;
        serveIndex    = 0;
        topSwapped    = false;
        bottomSwapped = false;
        _history      = [] as Array<Dictionary>;
    }

    // Punkt vergeben; side = SIDE_TOP oder SIDE_BOTTOM
    function addPoint(side as Number) as Void {
        _history.add({
            "scoreTop"      => scoreTop,
            "scoreBottom"   => scoreBottom,
            "serveIndex"    => serveIndex,
            "topSwapped"    => topSwapped,
            "bottomSwapped" => bottomSwapped
        });
        if (side == SIDE_TOP) {
            scoreTop += 1;
        } else {
            scoreBottom += 1;
        }
        if (side == _servingSide()) {
            // Aufschlagendes Team gewinnt → Seitenwechsel innerhalb der Feldhälfte
            if (serveIndex % 2 == 0) {
                topSwapped = !topSwapped;
            } else {
                bottomSwapped = !bottomSwapped;
            }
            // serveIndex bleibt (gleicher Spieler schlägt auf)
        } else {
            // Rückschlagendes Team gewinnt → nächster Spieler in der Rotation
            serveIndex = (serveIndex + 1) % 4;
        }
    }

    // Letzten Punkt rückgängig machen
    function undo() as Void {
        if (_history.size() == 0) {
            return;
        }
        var last = _history[_history.size() - 1] as Dictionary;
        _history      = _history.slice(0, _history.size() - 1);
        scoreTop      = last["scoreTop"]      as Number;
        scoreBottom   = last["scoreBottom"]   as Number;
        serveIndex    = last["serveIndex"]    as Number;
        topSwapped    = last["topSwapped"]    as Boolean;
        bottomSwapped = last["bottomSwapped"] as Boolean;
    }

    // Spielstand zurücksetzen; a1 schlägt wieder auf, alle Positionen zurück
    function reset() as Void {
        scoreTop      = 0;
        scoreBottom   = 0;
        serveIndex    = 0;
        topSwapped    = false;
        bottomSwapped = false;
        _history      = [] as Array<Dictionary>;
    }

    // Display-Zelle des aktuellen Aufschlägers (berücksichtigt Seitenwechsel)
    function serveSide() as Number {
        if (serveIndex == 0) { return topSwapped    ? TOP_RIGHT    : TOP_LEFT;    }
        if (serveIndex == 1) { return bottomSwapped ? BOTTOM_RIGHT : BOTTOM_LEFT; }
        if (serveIndex == 2) { return topSwapped    ? TOP_LEFT     : TOP_RIGHT;   }
                               return bottomSwapped ? BOTTOM_LEFT  : BOTTOM_RIGHT;
    }

    // Kürzel des aktuellen Aufschlägers: "a1", "a2", "b1" oder "b2"
    function serverLabel() as String {
        if (serveIndex == 0) { return "a1"; }
        if (serveIndex == 1) { return "a2"; }
        if (serveIndex == 2) { return "b1"; }
        return "b2";
    }

    // Spieler-Kürzel für jede Zelle (berücksichtigt Seitenwechsel)
    function labelForCell(cell as Number) as String {
        if (cell == TOP_LEFT)     { return topSwapped    ? "b1" : "a1"; }
        if (cell == TOP_RIGHT)    { return topSwapped    ? "a1" : "b1"; }
        if (cell == BOTTOM_LEFT)  { return bottomSwapped ? "b2" : "a2"; }
                                    return bottomSwapped ? "a2" : "b2";
    }

    function hasHistory() as Boolean {
        return _history.size() > 0;
    }

    // Seite des aktuellen Aufschlägers (gerade Indizes = TOP, ungerade = BOTTOM)
    private function _servingSide() as Number {
        return (serveIndex % 2 == 0) ? SIDE_TOP : SIDE_BOTTOM;
    }
}
