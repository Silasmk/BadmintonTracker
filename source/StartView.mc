import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

class StartView extends WatchUi.View {

    private var _model as GameModel;

    function initialize(model as GameModel) {
        View.initialize();
        _model = model;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        var cx = dc.getWidth()  / 2;
        var cy = dc.getHeight() / 2;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy - 50, Graphics.FONT_MEDIUM, "Erstaufschläger", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx, cy,      Graphics.FONT_NUMBER_HOT, "A   B",        Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx, cy + 55, Graphics.FONT_SMALL, "UP = A  ·  DOWN = B", Graphics.TEXT_JUSTIFY_CENTER);
    }
}
