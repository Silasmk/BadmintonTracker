import Toybox.WatchUi;
import Toybox.Lang;

class GameDelegate extends WatchUi.BehaviorDelegate {

    private var _model as GameModel;

    function initialize(model as GameModel) {
        BehaviorDelegate.initialize();
        _model = model;
    }

    // UP (kurz) → +1 Punkt für Spieler A
    function onNextPage() as Boolean {
        _model.addPoint(GameModel.PLAYER_A);
        WatchUi.requestUpdate();
        return true;
    }

    // DOWN (kurz) → +1 Punkt für Spieler B
    function onPreviousPage() as Boolean {
        _model.addPoint(GameModel.PLAYER_B);
        WatchUi.requestUpdate();
        return true;
    }

    // BACK/LAP → Undo letzten Punkt
    function onBack() as Boolean {
        _model.undo();
        WatchUi.requestUpdate();
        return true;
    }

    // UP lang → Optionsmenü
    function onMenu() as Boolean {
        var menu = new WatchUi.Menu2({:title => "Optionen"});
        menu.addItem(new WatchUi.MenuItem("Neu starten", null, "reset", null));
        menu.addItem(new WatchUi.MenuItem("Startseite",  null, "home",  null));
        WatchUi.pushView(menu, new OptionsDelegate(_model), WatchUi.SLIDE_UP);
        return true;
    }
}

class OptionsDelegate extends WatchUi.Menu2InputDelegate {

    private var _model as GameModel;

    function initialize(model as GameModel) {
        Menu2InputDelegate.initialize();
        _model = model;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId() as String;
        if (id.equals("reset")) {
            _model.reset();
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
            WatchUi.requestUpdate();
        } else if (id.equals("home")) {
            // Menü schließen, dann zur Startseite zurück
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        }
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }
}
