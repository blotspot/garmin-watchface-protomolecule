import Toybox.Application.Properties;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;
import Config;
import Toybox.Math;

class ValueHolder {
  protected var mPrefix as String;
  protected var mSuffix as String;

  protected var mSettingsId as String;
  protected var mSelectionIndex as Number?;

  function initialize(
    settingsId as String,
    options as
      {
        :prefix as String,
        :suffix as String,
      }?
  ) {
    mSettingsId = settingsId;
    mPrefix = options.hasKey(:prefix) ? options[:prefix] : "";
    mSuffix = options.hasKey(:suffix) ? options[:suffix] : "";
    if (mSelectionIndex == null) {
      mSelectionIndex = 0;
    }
  }

  function getLabel(index) as String {
    return mPrefix + getTextValue(index) + mSuffix;
  }

  function getIndexOfCurrentSelection() as Number {
    return mSelectionIndex;
  }

  function save(index) as Void {
    Properties.setValue(mSettingsId, getSettingsValue(index));
  }

  //! get the settings value of the element at this index.
  function getSettingsValue(index as Number) as Number {
    return self.getSettingsValue(index);
  }

  function getIconDrawable(index as Number) as Drawable? {
    return self.getIconDrawable(index);
  }

  //! get the amount of elements in this Holder object
  function getSize() as Number {
    return self.getSize();
  }

  //! gets the raw text value at the requested index
  protected function getTextValue(index as Number) as String {
    return self.getTextValue(index);
  }

  //! get the index based on the value
  protected function getIndex(value) as Number {
    return self.getIndex(value);
  }
}

class FixedValuesFactory extends ValueHolder {
  private var _values as Array<String>;

  function initialize(
    values as Array<String>,
    settingsId as String,
    options as
      {
        :prefix as String,
        :suffix as String,
        :initialIndex as Number,
      }?
  ) {
    _values = values;
    if (options != null && options.hasKey(:initialIndex)) {
      mSelectionIndex = options[:initialIndex] as Number;
    } else {
      mSelectionIndex = Properties.getValue(settingsId) as Number;
    }

    if (options == null) {
      options = {};
    }
    ValueHolder.initialize(settingsId, options);
  }

  protected function getTextValue(index as Number) as String {
    return _values[index].toString();
  }

  function getSettingsValue(index as Number) as Number {
    return index;
  }

  function getIconDrawable(index as Number) as Drawable? {
    return null;
  }

  function getIndex(value as String) as Number {
    return _values.indexOf(value);
  }

  function getSize() as Number {
    return _values.size();
  }
}

class DataFieldFactory extends ValueHolder {
  private var _values as Array<FieldType>;

  function initialize(
    values as Array<FieldType>,
    settingsId as String,
    options as
      {
        :prefix as String,
        :suffix as String,
      }?
  ) {
    _values = values;
    mSelectionIndex = getIndex(Properties.getValue(settingsId) as FieldType);

    if (options == null) {
      options = {};
    }
    ValueHolder.initialize(settingsId, options);
  }

  protected function getTextValue(index as Number) as String {
    var DataFieldRez = [
      /*  0 */ Rez.Strings.NoDataField,
      /*  1 */ Rez.Strings.DataFieldSteps,
      /*  2 */ Rez.Strings.DataFieldBattery,
      /*  3 */ Rez.Strings.DataFieldCalories,
      /*  4 */ Rez.Strings.DataFieldActiveMinutes,
      /*  5 */ Rez.Strings.DataFieldHeartRate,
      /*  6 */ Rez.Strings.DataFieldMessages,
      /*  7 */ Rez.Strings.DataFieldFloorsUp,
      /*  8 */ Rez.Strings.DataFieldFloorsDown,
      /*  9 */ Rez.Strings.DataFieldBluetooth,
      /* 10 */ Rez.Strings.DataFieldAlarms,
      /* 11 */ Rez.Strings.DataFieldBodyBattery,
      /* 12 */ Rez.Strings.DataFieldSeconds,
      /* 13 */ Rez.Strings.DataFieldStressLevel,
    ];
    return Settings.resource(DataFieldRez[_values[index]]).toString();
  }

  function getSettingsValue(index as Number) as Number {
    return _values[index];
  }

  function getIconDrawable(index as Number) as Drawable? {
    return DataFieldInfo.getIconDrawableForType(_values[index], null);
  }

  function getIndex(value as FieldType) as Number {
    return _values.indexOf(value);
  }

  function getSize() as Number {
    return _values.size();
  }
}

class ColorFactory extends ValueHolder {
  private var _colors as Array<Number>;

  function initialize(settingsId as String) {
    _colors = ColorPalette.colors();
    mSelectionIndex = getIndex(Properties.getValue(settingsId) as Number);
    ValueHolder.initialize(settingsId, {});
  }

  protected function getTextValue(index as Number) as String {
    return Settings.resource(ColorPalette.labels()[index]).toString();
  }

  function getSettingsValue(index as Number) as Number {
    return _colors[index];
  }

  function getIconDrawable(index as Number) as Drawable? {
    return new ColorSwatchDrawable(_colors[index]);
  }

  //! colors outside the palette focus the first entry
  function getIndex(value as Number) as Number {
    var index = _colors.indexOf(value);
    return index < 0 ? 0 : index;
  }

  function getSize() as Number {
    return _colors.size();
  }
}

class NumberFactory extends ValueHolder {
  private var _start as Number;
  private var _stop as Number;
  private var _increment as Number;
  private var _formatString as String;

  function initialize(
    start as Number,
    stop as Number,
    increment as Number,
    settingsId as String,
    options as
      {
        :prefix as String,
        :suffix as String,
        :format as String,
        :initialIndex as Number,
      }?
  ) {
    _start = start;
    _stop = stop;
    _increment = increment;
    if (options != null && options.hasKey(:initialIndex)) {
      mSelectionIndex = options[:initialIndex] as Number;
    } else {
      mSelectionIndex = getIndex(Properties.getValue(settingsId) as Number);
    }

    if (options == null) {
      options = {};
    }
    _formatString = options.hasKey(:format) ? options[:format] : "%d";
    ValueHolder.initialize(settingsId, options);
  }

  protected function getTextValue(index as Number) as String {
    return getSettingsValue(index).format(_formatString);
  }

  function getSettingsValue(index as Number) as Number {
    return _start + index * _increment;
  }

  function getIconDrawable(index as Number) as Drawable? {
    return null;
  }

  function getIndex(value as Number) as Number {
    var rawIndex = (value - _start) / _increment;
    var alignedIndex = Math.round(rawIndex).toNumber();
    return clamp(alignedIndex, 0, getSize() - 1).toNumber();
  }

  function getSize() as Number {
    return (_stop - _start) / _increment + 1;
  }
}
