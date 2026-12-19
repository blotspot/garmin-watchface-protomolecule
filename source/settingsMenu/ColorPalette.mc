import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.WatchUi;

//! Colors users can pick for the custom theme.
//! All entries are part of the 64 color MIP palette (channel levels 00/55/AA/FF),
//! so they look the same on MIP and AMOLED displays.
//! The values must match the list entries of the custom color settings in settings.xml.
module ColorPalette {
  function colors() as Array<Number> {
    return [
      0xffffff, // White
      0xaaaaaa, // Light Gray
      0xff0000, // Red
      0xaa0000, // Dark Red
      0xff5500, // Orange
      0xffaa00, // Amber
      0xffff00, // Yellow
      0xaaff00, // Lime
      0x00ff00, // Green
      0x00aa00, // Dark Green
      0x55ffaa, // Mint
      0x00ffff, // Cyan
      0x00aaff, // Sky Blue
      0x0055ff, // Blue
      0xaa00ff, // Purple
      0xff00ff, // Magenta
      0xff55aa, // Pink
    ];
  }

  //! labels in the same order as colors()
  function labels() as Array<ResourceId> {
    return [
      Rez.Strings.ColorWhite,
      Rez.Strings.ColorLightGray,
      Rez.Strings.ColorRed,
      Rez.Strings.ColorDarkRed,
      Rez.Strings.ColorOrange,
      Rez.Strings.ColorAmber,
      Rez.Strings.ColorYellow,
      Rez.Strings.ColorLime,
      Rez.Strings.ColorGreen,
      Rez.Strings.ColorDarkGreen,
      Rez.Strings.ColorMint,
      Rez.Strings.ColorCyan,
      Rez.Strings.ColorSkyBlue,
      Rez.Strings.ColorBlue,
      Rez.Strings.ColorPurple,
      Rez.Strings.ColorMagenta,
      Rez.Strings.ColorPink,
    ];
  }

  //! name of a palette color, or its hex code for a color outside the palette
  function getColorString(color as Number?) as String {
    if (color == null) {
      return "";
    }
    var index = colors().indexOf(color);
    if (index < 0) {
      return "#" + color.format("%06X");
    }
    return Settings.resource(labels()[index]).toString();
  }
}

//! filled circle used as menu icon to preview a color
class ColorSwatchDrawable extends WatchUi.Drawable {
  private var _color as ColorType;

  function initialize(color as ColorType) {
    _color = color;
    Drawable.initialize({});
  }

  function draw(dc) {
    var width = dc.getWidth();
    var height = dc.getHeight();
    var radius = Settings.ICON_SIZE;
    var maxRadius = (width < height ? width : height) / 2;
    if (radius > maxRadius) {
      radius = maxRadius;
    }
    $.saveSetAntiAlias(dc, true);
    dc.setColor(_color, Graphics.COLOR_TRANSPARENT);
    dc.fillCircle(width / 2, height / 2, Math.floor(radius) - 1);
    $.saveSetAntiAlias(dc, false);
  }
}
