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
        dc.drawText(cx, cy - 55, Graphics.FONT_MEDIUM,  "Badminton",        Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx, cy - 10, Graphics.FONT_SMALL,   "Wer beginnt?",     Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx, cy + 25, Graphics.FONT_TINY,    "HOCH  = Oben",     Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx, cy + 50, Graphics.FONT_TINY,    "RUNTER = Unten",   Graphics.TEXT_JUSTIFY_CENTER);
    }
}
