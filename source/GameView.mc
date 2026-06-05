import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

class GameView extends WatchUi.View {

    private var _model as GameModel;

    // Spielfeld-Dimensionen (innerhalb des 240×240 runden Displays)
    private const FIELD_W as Number = 160;
    private const FIELD_H as Number = 200;

    function initialize(model as GameModel) {
        View.initialize();
        _model = model;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w  = dc.getWidth();   // 240
        var h  = dc.getHeight();  // 240
        var cx = w / 2;
        var cy = h / 2;

        var fx = cx - FIELD_W / 2;  // linke Feldkante
        var fy = cy - FIELD_H / 2;  // obere Feldkante

        // Hintergrund
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        // Aufschlagzelle farbig hinterlegen
        var cell = _model.serveSide();
        dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_YELLOW);
        _fillCell(dc, cell, fx, fy);

        // Feldrahmen
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawRectangle(fx, fy, FIELD_W, FIELD_H);

        // Netzlinie (horizontale Mittellinie)
        dc.drawLine(fx, cy, fx + FIELD_W, cy);

        // Mittelsenkrechte obere Hälfte
        dc.drawLine(cx, fy, cx, cy);
        // Mittelsenkrechte untere Hälfte
        dc.drawLine(cx, cy, cx, fy + FIELD_H);

        dc.setPenWidth(1);

        // Aufschlag-Buchstabe in der aktiven Zelle
        var serverLabel = (_model.server == GameModel.PLAYER_A) ? "A" : "B";
        var lx = _cellCenterX(cell, fx);
        var ly = _cellCenterY(cell, fy);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.drawText(lx, ly, Graphics.FONT_NUMBER_MEDIUM, serverLabel,
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Punktestand A (oben, außerhalb des Feldes)
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, fy - 35, Graphics.FONT_NUMBER_HOT, _model.scoreA.toString(),
                    Graphics.TEXT_JUSTIFY_CENTER);

        // Punktestand B (unten, außerhalb des Feldes)
        dc.drawText(cx, fy + FIELD_H + 5, Graphics.FONT_NUMBER_HOT, _model.scoreB.toString(),
                    Graphics.TEXT_JUSTIFY_CENTER);
    }

    private function _fillCell(dc as Graphics.Dc, cell as Number, fx as Number, fy as Number) as Void {
        var hw = FIELD_W / 2;
        var hh = FIELD_H / 2;
        if (cell == GameModel.TOP_LEFT) {
            dc.fillRectangle(fx,      fy,      hw, hh);
        } else if (cell == GameModel.TOP_RIGHT) {
            dc.fillRectangle(fx + hw, fy,      hw, hh);
        } else if (cell == GameModel.BOTTOM_LEFT) {
            dc.fillRectangle(fx,      fy + hh, hw, hh);
        } else {
            dc.fillRectangle(fx + hw, fy + hh, hw, hh);
        }
    }

    private function _cellCenterX(cell as Number, fx as Number) as Number {
        var hw = FIELD_W / 2;
        return (cell == GameModel.TOP_LEFT || cell == GameModel.BOTTOM_LEFT)
            ? fx + hw / 2
            : fx + hw + hw / 2;
    }

    private function _cellCenterY(cell as Number, fy as Number) as Number {
        var hh = FIELD_H / 2;
        return (cell == GameModel.TOP_LEFT || cell == GameModel.TOP_RIGHT)
            ? fy + hh / 2
            : fy + hh + hh / 2;
    }
}
