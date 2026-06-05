import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

class StartView extends WatchUi.View {

    function initialize() {
        View.initialize();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        var cx = dc.getWidth()  / 2;
        var cy = dc.getHeight() / 2;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy - 55, Graphics.FONT_MEDIUM,  "Badminton",          Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx, cy - 10, Graphics.FONT_SMALL,   "4-Spieler-Rotation", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx, cy + 30, Graphics.FONT_SMALL,   "a1 schlaegt auf",    Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx, cy + 65, Graphics.FONT_TINY,    "START druecken",     Graphics.TEXT_JUSTIFY_CENTER);
    }
}
