import Toybox.WatchUi;
import Toybox.Lang;

class StartDelegate extends WatchUi.BehaviorDelegate {

    private var _model as GameModel;

    function initialize(model as GameModel) {
        BehaviorDelegate.initialize();
        _model = model;
    }

    // UP (onNextPage auf FR245) → Oben beginnt
    function onNextPage() as Boolean {
        _startGame(GameModel.SIDE_TOP);
        return true;
    }

    // DOWN (onPreviousPage auf FR245) → Unten beginnt
    function onPreviousPage() as Boolean {
        _startGame(GameModel.SIDE_BOTTOM);
        return true;
    }

    // START → Oben beginnt (Standard)
    function onSelect() as Boolean {
        _startGame(GameModel.SIDE_TOP);
        return true;
    }

    private function _startGame(startSide as Number) as Void {
        _model.reset(startSide);
        WatchUi.pushView(new GameView(_model), new GameDelegate(_model), WatchUi.SLIDE_UP);
    }
}
