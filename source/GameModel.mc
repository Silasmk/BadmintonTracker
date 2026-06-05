import Toybox.Lang;

class GameModel {

    // Spieler
    static const PLAYER_A as Number = 0;
    static const PLAYER_B as Number = 1;

    // Aufschlagzellen auf dem Display
    static const TOP_LEFT     as Number = 0;
    static const TOP_RIGHT    as Number = 1;
    static const BOTTOM_LEFT  as Number = 2;
    static const BOTTOM_RIGHT as Number = 3;

    var scoreA      as Number;
    var scoreB      as Number;
    var server      as Number;
    var firstServer as Number;

    // Undo-Stack: Array von Dictionaries {scoreA, scoreB, server}
    private var _history as Array<Dictionary>;

    function initialize() {
        scoreA      = 0;
        scoreB      = 0;
        server      = PLAYER_A;
        firstServer = PLAYER_A;
        _history    = [] as Array<Dictionary>;
    }

    // Vor Spielstart: Erstaufschläger wählen und alles zurücksetzen
    function setFirstServer(player as Number) as Void {
        firstServer = player;
        server      = player;
        scoreA      = 0;
        scoreB      = 0;
        _history    = [] as Array<Dictionary>;
    }

    // Punkt vergeben – Gewinner wird automatisch Aufschläger (Rally-Point)
    function addPoint(player as Number) as Void {
        _history.add({
            "scoreA" => scoreA,
            "scoreB" => scoreB,
            "server" => server
        });
        if (player == PLAYER_A) {
            scoreA += 1;
        } else {
            scoreB += 1;
        }
        server = player;
    }

    // Letzten Punkt rückgängig machen
    function undo() as Void {
        if (_history.size() == 0) {
            return;
        }
        var last = _history[_history.size() - 1] as Dictionary;
        _history = _history.slice(0, _history.size() - 1);
        scoreA = last["scoreA"] as Number;
        scoreB = last["scoreB"] as Number;
        server = last["server"] as Number;
    }

    // Spielstand zurücksetzen, Erstaufschläger bleibt
    function reset() as Void {
        setFirstServer(firstServer);
    }

    // BWF-Einzel-Aufschlagregel:
    // gerader Punktestand des Aufschlägers → rechtes Feld (Spielersicht)
    // ungerader Punktestand               → linkes Feld
    // Display-Mapping: A schaut nach unten, B nach oben.
    function serveSide() as Number {
        var score = (server == PLAYER_A) ? scoreA : scoreB;
        var even  = (score % 2 == 0);
        if (server == PLAYER_A) {
            // gerade → rechts aus A-Sicht → Display oben-links
            return even ? TOP_LEFT : TOP_RIGHT;
        } else {
            // gerade → rechts aus B-Sicht → Display unten-rechts
            return even ? BOTTOM_RIGHT : BOTTOM_LEFT;
        }
    }

    function hasHistory() as Boolean {
        return _history.size() > 0;
    }
}
