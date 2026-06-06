import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

class GameView extends WatchUi.View {

    private var _model as GameModel;

    private const FIELD_W  as Number = 108;
    private const FIELD_H  as Number = 130;
    private const CORNER_R as Number = 8;

    private const COLOR_COURT as Number = 0x00BFA5;
    private const COLOR_SERVE as Number = 0xFFD600;

    function initialize(model as GameModel) {
        View.initialize();
        _model = model;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w  = dc.getWidth();
        var h  = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;
        var hw = FIELD_W / 2;
        var hh = FIELD_H / 2;

        var fx = cx - hw;
        var fy = cy - hh;

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        // Gesamtes Feld aqua-grün mit abgerundeten Ecken
        dc.setColor(COLOR_COURT, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(fx, fy, FIELD_W, FIELD_H, CORNER_R);

        // Aufschlagzelle gelb: Clip auf Quadrant + volles Rundrechteck zeichnen
        // → die Außenecke wird automatisch korrekt abgerundet
        var cell = _model.serveSide();
        var cellX = (cell == GameModel.TOP_LEFT || cell == GameModel.BOTTOM_LEFT) ? fx : fx + hw;
        var cellY = (cell == GameModel.TOP_LEFT || cell == GameModel.TOP_RIGHT)   ? fy : fy + hh;
        dc.setClip(cellX, cellY, hw, hh);
        dc.setColor(COLOR_SERVE, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(fx, fy, FIELD_W, FIELD_H, CORNER_R);
        dc.setClip(0, 0, w, h);

        // Feldlinien weiß
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawRoundedRectangle(fx, fy, FIELD_W, FIELD_H, CORNER_R);
        dc.drawLine(fx, cy, fx + FIELD_W, cy);
        dc.drawLine(cx, fy, cx, cy);
        dc.drawLine(cx, cy, cx, fy + FIELD_H);
        dc.setPenWidth(1);

        // Spieler-Kürzel in nicht-aktiven Zellen (weiß auf aqua)
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        _drawSmallLabelIfNotServe(dc, GameModel.TOP_LEFT,     fx, fy, cell);
        _drawSmallLabelIfNotServe(dc, GameModel.TOP_RIGHT,    fx, fy, cell);
        _drawSmallLabelIfNotServe(dc, GameModel.BOTTOM_LEFT,  fx, fy, cell);
        _drawSmallLabelIfNotServe(dc, GameModel.BOTTOM_RIGHT, fx, fy, cell);

        // Aufschlag-Kürzel (schwarz auf gelb, groß)
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_cellCenterX(cell, fx), _cellCenterY(cell, fy),
                    Graphics.FONT_LARGE, _model.serverLabel(),
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Punktestände ober- und unterhalb des Felds
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, fy / 2,
                    Graphics.FONT_NUMBER_MEDIUM, _model.scoreTop.toString(),
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        var fieldBottom = fy + FIELD_H;
        dc.drawText(cx, fieldBottom + (h - fieldBottom) / 2,
                    Graphics.FONT_NUMBER_MEDIUM, _model.scoreBottom.toString(),
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function _drawSmallLabelIfNotServe(dc as Graphics.Dc, c as Number, fx as Number, fy as Number, serveCell as Number) as Void {
        if (c == serveCell) { return; }
        dc.drawText(_cellCenterX(c, fx), _cellCenterY(c, fy),
                    Graphics.FONT_SMALL, _model.labelForCell(c),
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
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
