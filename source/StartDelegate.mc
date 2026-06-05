import Toybox.WatchUi;
import Toybox.Lang;

class StartDelegate extends WatchUi.BehaviorDelegate {

    private var _model as GameModel;

    function initialize(model as GameModel) {
        BehaviorDelegate.initialize();
        _model = model;
    }

    // UP → Spieler A schlägt zuerst auf
    function onNextPage() as Boolean {
        _startGame(GameModel.PLAYER_A);
        return true;
    }

    // DOWN → Spieler B schlägt zuerst auf
    function onPreviousPage() as Boolean {
        _startGame(GameModel.PLAYER_B);
        return true;
    }

    // START/STOP → A als Standard-Erstaufschläger
    function onSelect() as Boolean {
        _startGame(GameModel.PLAYER_A);
        return true;
    }

    private function _startGame(player as Number) as Void {
        _model.setFirstServer(player);
        WatchUi.pushView(new GameView(_model), new GameDelegate(_model), WatchUi.SLIDE_UP);
    }
}
