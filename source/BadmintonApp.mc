import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class BadmintonApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        var model    = new GameModel();
        var view     = new StartView(model);
        var delegate = new StartDelegate(model);
        return [view, delegate];
    }
}

function getApp() as BadmintonApp {
    return Application.getApp() as BadmintonApp;
}
