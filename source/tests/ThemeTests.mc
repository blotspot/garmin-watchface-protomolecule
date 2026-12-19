import Toybox.Lang;
import Toybox.Test;

(:test)
function testBuiltInThemeColorsUnchanged(logger as Test.Logger) as Boolean {
  logger.debug("Built-in theme colors");
  return (
    resolveThemeColor(Config.THEME_EXPANSE, Config.COLOR_PRIMARY, null) == 0xffaa00 &&
    resolveThemeColor(Config.THEME_EXPANSE, Config.COLOR_SECONDARY_2, null) == 0xff0000 &&
    resolveThemeColor(Config.THEME_EARTH, Config.COLOR_SECONDARY_1, null) == 0x00ffff &&
    resolveThemeColor(Config.THEME_MARS, Config.COLOR_PRIMARY, null) == 0xff0000 &&
    resolveThemeColor(Config.THEME_BELT, Config.COLOR_SECONDARY_2, null) == 0xffff00
  );
}

(:test)
function testBuiltInThemesIgnoreCustomColor(logger as Test.Logger) as Boolean {
  logger.debug("Custom color only applies to the custom theme");
  return resolveThemeColor(Config.THEME_MARS, Config.COLOR_PRIMARY, 0x00ff00) == 0xff0000;
}

(:test)
function testCustomThemeUsesCustomColor(logger as Test.Logger) as Boolean {
  logger.debug("Custom theme colors");
  return (
    resolveThemeColor(Config.THEME_CUSTOM, Config.COLOR_PRIMARY, 0xaa00ff) == 0xaa00ff &&
    resolveThemeColor(Config.THEME_CUSTOM, Config.COLOR_SECONDARY_1, 0x55ffaa) == 0x55ffaa &&
    resolveThemeColor(Config.THEME_CUSTOM, Config.COLOR_SECONDARY_2, 0x000000) == 0x000000
  );
}

(:test)
function testCustomThemeFallsBackToExpanse(logger as Test.Logger) as Boolean {
  logger.debug("Missing custom color falls back to Expanse");
  return (
    resolveThemeColor(Config.THEME_CUSTOM, Config.COLOR_PRIMARY, null) == 0xffaa00 &&
    resolveThemeColor(Config.THEME_CUSTOM, Config.COLOR_SECONDARY_1, null) == 0x00aaff &&
    resolveThemeColor(Config.THEME_CUSTOM, Config.COLOR_SECONDARY_2, null) == 0xff0000
  );
}

(:test)
function testUnknownThemeFallsBackToExpanse(logger as Test.Logger) as Boolean {
  logger.debug("Unknown theme falls back to Expanse");
  return resolveThemeColor(99 as Config.Theme, Config.COLOR_SECONDARY_1, null) == 0x00aaff;
}

(:test)
function testColorPaletteLabelsMatchColors(logger as Test.Logger) as Boolean {
  logger.debug("Every palette color has a label");
  return ColorPalette.colors().size() == ColorPalette.labels().size();
}

(:test)
function testCustomColorDefaultsAreInPalette(logger as Test.Logger) as Boolean {
  logger.debug("Expanse defaults are palette colors");
  var colors = ColorPalette.colors();
  return (
    colors.indexOf(0xffaa00) >= 0 &&
    colors.indexOf(0x00aaff) >= 0 &&
    colors.indexOf(0xff0000) >= 0 &&
    CUSTOM_COLOR_PROPERTIES.size() == 3
  );
}

(:test)
function testBuiltInThemeColorsAreInPalette(logger as Test.Logger) as Boolean {
  logger.debug("Built-in theme colors can be shown as custom colors");
  var colors = ColorPalette.colors();
  for (var theme = Config.THEME_EXPANSE; theme < Config.THEME_CUSTOM; theme++) {
    for (var section = Config.COLOR_PRIMARY; section <= Config.COLOR_SECONDARY_2; section++) {
      if (colors.indexOf(resolveThemeColor(theme as Config.Theme, section as Config.Color, null)) < 0) {
        return false;
      }
    }
  }
  return true;
}

(:test)
function testColorStringForColorOutsidePalette(logger as Test.Logger) as Boolean {
  logger.debug("Unknown color shows hex code");
  return ColorPalette.getColorString(0x123456).equals("#123456") && ColorPalette.getColorString(null).equals("");
}

(:test)
function testBackgroundImageFollowsBuiltInTheme(logger as Test.Logger) as Boolean {
  logger.debug("Built-in themes show their own background image");
  return (
    resolveBackgroundImage(Config.THEME_EXPANSE, null) == Config.THEME_EXPANSE &&
    resolveBackgroundImage(Config.THEME_EARTH, null) == Config.THEME_EARTH &&
    resolveBackgroundImage(Config.THEME_MARS, Config.THEME_BELT) == Config.THEME_MARS &&
    resolveBackgroundImage(Config.THEME_BELT, Config.THEME_EARTH) == Config.THEME_BELT
  );
}

(:test)
function testCustomThemeUsesCustomBackgroundImage(logger as Test.Logger) as Boolean {
  logger.debug("Custom theme shows the picked background image");
  return (
    resolveBackgroundImage(Config.THEME_CUSTOM, Config.THEME_EARTH) == Config.THEME_EARTH &&
    resolveBackgroundImage(Config.THEME_CUSTOM, Config.THEME_BELT) == Config.THEME_BELT
  );
}

(:test)
function testBackgroundImageFallsBackToExpanse(logger as Test.Logger) as Boolean {
  logger.debug("Missing or unknown background image falls back to Expanse");
  return (
    resolveBackgroundImage(Config.THEME_CUSTOM, null) == Config.THEME_EXPANSE &&
    resolveBackgroundImage(Config.THEME_CUSTOM, Config.THEME_CUSTOM) == Config.THEME_EXPANSE &&
    resolveBackgroundImage(Config.THEME_CUSTOM, -1) == Config.THEME_EXPANSE &&
    resolveBackgroundImage(99 as Config.Theme, null) == Config.THEME_EXPANSE
  );
}
