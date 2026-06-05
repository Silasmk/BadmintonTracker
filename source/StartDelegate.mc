import Toybox.WatchUi;
import Toybox.Lang;

class StartDelegate extends WatchUi.BehaviorDelegate {

    private var _model as GameModel;

    function initialize(model as GameModel) {
        BehaviorDelegate.initialize();
        _model = model;
    }

    // START/STOP → Spiel starten (a1 schlägt immer zuerst auf)
    function onSelect() as Boolean {
        _startGame();
        return true;
    }

    // UP oder DOWN → ebenfalls Spiel starten
    function onNextPage() as Boolean {
        _startGame();
        return true;
    }

    function onPreviousPage() as Boolean {
        _startGame();
        return true;
    }

    private function _startGame() as Void {
        _model.reset();
        WatchUi.pushView(new GameView(_model), new GameDelegate(_model), WatchUi.SLIDE_UP);
    }
}
