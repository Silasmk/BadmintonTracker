import Toybox.Graphics;
import Toybox.Lang;

// Gemeinsamer Hintergrund: dunkelgrün mit weißem Raster
module Background {

    const COLOR_BG   as Number = 0x005500;
    const GRID_STEP  as Number = 24;

    function draw(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();

        dc.setColor(COLOR_BG, COLOR_BG);
        dc.clear();

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        for (var x = 0; x <= w; x += GRID_STEP) {
            dc.drawLine(x, 0, x, h);
        }
        for (var y = 0; y <= h; y += GRID_STEP) {
            dc.drawLine(0, y, w, y);
        }
    }
}
