import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

class GameView extends WatchUi.View {

    private var _model as GameModel;

    // Spielfeld: hochformat wie ein echtes Badmintonfeld (~1.5:1)
    private const FIELD_W as Number = 108;
    private const FIELD_H as Number = 158;

    // Aqua-grüner Untergrund, gelbe Aufschlagzelle
    private const COLOR_COURT as Number = 0x00BFA5;
    private const COLOR_SERVE as Number = 0xFFD600;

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

        // Schwarzer Hintergrund
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        // Gesamtes Spielfeld aqua-grün füllen
        dc.setColor(COLOR_COURT, COLOR_COURT);
        dc.fillRectangle(fx, fy, FIELD_W, FIELD_H);

        // Aufschlagzelle gelb übermalen
        var cell = _model.serveSide();
        dc.setColor(COLOR_SERVE, COLOR_SERVE);
        _fillCell(dc, cell, fx, fy);

        // Feldlinien in weiß
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawRectangle(fx, fy, FIELD_W, FIELD_H);
        // Netzlinie (Mitte)
        dc.drawLine(fx, cy, fx + FIELD_W, cy);
        // Mittelsenkrechte oben
        dc.drawLine(cx, fy, cx, cy);
        // Mittelsenkrechte unten
        dc.drawLine(cx, cy, cx, fy + FIELD_H);
        dc.setPenWidth(1);

        // Spieler-Kürzel in nicht-aufschlagenden Zellen (weiß auf aqua)
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        _drawSmallLabelIfNotServe(dc, GameModel.TOP_LEFT,     fx, fy, cell);
        _drawSmallLabelIfNotServe(dc, GameModel.TOP_RIGHT,    fx, fy, cell);
        _drawSmallLabelIfNotServe(dc, GameModel.BOTTOM_LEFT,  fx, fy, cell);
        _drawSmallLabelIfNotServe(dc, GameModel.BOTTOM_RIGHT, fx, fy, cell);

        // Aufschlag-Kürzel in aktiver Zelle (schwarz auf gelb, groß)
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_cellCenterX(cell, fx), _cellCenterY(cell, fy),
                    Graphics.FONT_LARGE, _model.serverLabel(),
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Punktestände (weiß, mittig über/unter dem Feld)
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, fy / 2,
                    Graphics.FONT_NUMBER_HOT, _model.scoreTop.toString(),
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        var fieldBottom = fy + FIELD_H;
        dc.drawText(cx, fieldBottom + (h - fieldBottom) / 2,
                    Graphics.FONT_NUMBER_HOT, _model.scoreBottom.toString(),
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function _drawSmallLabelIfNotServe(dc as Graphics.Dc, c as Number, fx as Number, fy as Number, serveCell as Number) as Void {
        if (c == serveCell) { return; }
        dc.drawText(_cellCenterX(c, fx), _cellCenterY(c, fy),
                    Graphics.FONT_SMALL, _model.labelForCell(c),
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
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
