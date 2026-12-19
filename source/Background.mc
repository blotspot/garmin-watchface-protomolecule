import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Application.Properties;

class Background extends WatchUi.Drawable {
  //! only layouts that set this param can show the background image,
  //! the low power, burn-in protection and sleep layouts stay black
  private var _showImage as Boolean = false;

  function initialize(
    params as
      {
        :identifier as Object,
        :locX as Numeric,
        :locY as Numeric,
        :width as Numeric,
        :height as Numeric,
        :visible as Boolean,
        :showImage as Boolean,
      }
  ) {
    Drawable.initialize(params);
    if (params[:showImage] != null) {
      _showImage = params[:showImage] as Boolean;
    }
  }

  function draw(dc) {
    dc.setColor(Graphics.COLOR_TRANSPARENT, Graphics.COLOR_BLACK);
    dc.clear();
    if (_showImage && self has :drawImage) {
      drawImage(dc);
    }
  }

  (:backgroundImage)
  protected function drawImage(dc) as Void {
    $.drawBackgroundImage(dc);
  }
}

//! draw the pre-dimmed background image of the current theme, if the user enabled it.
//! Respects the clip of the dc, so a partial update can restore the background behind a data field.
(:backgroundImage)
function drawBackgroundImage(dc as Graphics.Dc) as Void {
  // the always-on display of AMOLEDs stays black: burn-in and lit pixel limits
  if (Settings.burnInProtectionMode || Properties.getValue("showBackgroundImage") != true) {
    return;
  }
  var images = [Rez.Drawables.BgExpanse, Rez.Drawables.BgEarth, Rez.Drawables.BgMars, Rez.Drawables.BgBelt];
  var theme = $.resolveBackgroundImage(
    Properties.getValue("theme") as Config.Theme,
    Properties.getValue("customBackgroundImage") as Number?
  );
  var image = Settings.resource(images[theme]) as Graphics.BitmapType;
  dc.drawBitmap((dc.getWidth() - image.getWidth()) / 2, (dc.getHeight() - image.getHeight()) / 2, image);
}
