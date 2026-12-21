import Toybox.Complications;
import Toybox.Lang;
import Toybox.Test;

(:test)
function testHitboxInsideAndBoundary(logger as Test.Logger) as Boolean {
  var hitbox = { :x => 10, :y => 20, :width => 30, :height => 40 };
  var inside = isPointInHitbox(hitbox, 25, 30);
  var leftTop = isPointInHitbox(hitbox, 10, 20);
  var rightBottom = isPointInHitbox(hitbox, 40, 60);
  var outside = isPointInHitbox(hitbox, 41, 30);
  var nullHitbox = isPointInHitbox(null, 10, 10);
  logger.debug("Hitbox geometry checks");
  return inside && leftTop && rightBottom && !outside && !nullHitbox;
}

(:test)
function testLayoutPriorityPrecedence(logger as Test.Logger) as Boolean {
  var legacyBip = getLayoutPriority(true, false, true, Config.LAYOUT_CIRCLES);
  var sleepMode = getLayoutPriority(true, true, true, Config.LAYOUT_CIRCLES);
  var lowPower = getLayoutPriority(true, true, false, Config.LAYOUT_CIRCLES);
  var defaultLayout = getLayoutPriority(false, true, false, Config.LAYOUT_ORBIT);
  var voidLayout = getLayoutPriority(false, true, false, Config.LAYOUT_VOID);
  var voidLowPower = getLayoutPriority(true, true, false, Config.LAYOUT_VOID);
  var voidLegacyBip = getLayoutPriority(true, false, false, Config.LAYOUT_VOID);
  logger.debug("Layout priority checks");
  return (
    legacyBip == Config.LAYOUT_BIP &&
    sleepMode == Config.LAYOUT_SLEEP &&
    lowPower == Config.LAYOUT_LPM &&
    defaultLayout == Config.LAYOUT_ORBIT &&
    voidLayout == Config.LAYOUT_VOID &&
    voidLowPower == Config.LAYOUT_LPM &&
    voidLegacyBip == Config.LAYOUT_BIP
  );
}

(:test)
function testSelectableLayoutValuesMatchSettings(logger as Test.Logger) as Boolean {
  // the "layout" property stores the list index of the menu and settings.xml entries (0, 1, 2),
  // so the selectable layouts must keep these values
  logger.debug("Selectable layout values");
  return Config.LAYOUT_ORBIT == 0 && Config.LAYOUT_CIRCLES == 1 && Config.LAYOUT_VOID == 2;
}

(:test)
function testNumberFactoryConversionRoundTrip(logger as Test.Logger) as Boolean {
  var factory = new NumberFactory(50, 90, 10, "testNumberFactory", { :initialIndex => 0 });
  var first = factory.getSettingsValue(0);
  var middle = factory.getSettingsValue(2);
  var last = factory.getSettingsValue(4);
  var roundTrip = factory.getIndex(first) == 0 && factory.getIndex(middle) == 2 && factory.getIndex(last) == 4;
  logger.debug("Number factory conversion checks");
  return factory.getSize() == 5 && first == 50 && middle == 70 && last == 90 && roundTrip;
}

(:test)
function testFixedValuesFactoryConversion(logger as Test.Logger) as Boolean {
  var factory = new FixedValuesFactory(["one", "two", "three"], "testFixedValuesFactory", { :initialIndex => 0 });
  logger.debug("Fixed values factory conversion checks");
  return (
    factory.getSize() == 3 &&
    factory.getIndex("two") == 1 &&
    factory.getSettingsValue(2) == 2 &&
    factory.getLabel(1).equals("two")
  );
}

(:test,:onPressComplication)
function testDataFieldComplicationMappings(logger as Test.Logger) as Boolean {
  var steps = DataFieldInfo.getComplicationsTypeForField(Config.DATA_STEPS);
  var calories = DataFieldInfo.getComplicationsTypeForField(Config.DATA_ACTIVE_CALORIES);
  var bluetooth = DataFieldInfo.getComplicationsTypeForField(Config.DATA_BLUETOOTH);
  var alarms = DataFieldInfo.getComplicationsTypeForField(Config.DATA_ALARMS);
  var unknown = DataFieldInfo.getComplicationsTypeForField(Config.DATA_SECONDS);
  logger.debug("Data field complication mapping checks");
  return (
    steps == Complications.COMPLICATION_TYPE_STEPS &&
    calories == Complications.COMPLICATION_TYPE_CALORIES &&
    bluetooth == Complications.COMPLICATION_TYPE_INVALID &&
    alarms == Complications.COMPLICATION_TYPE_INVALID &&
    unknown == null
  );
}

(:test)
function testCompleteProfileValidation(logger as Test.Logger) as Boolean {
  var complete = hasCompleteActiveCalorieProfile(1985, 180, 80000);
  var missingBirthYear = hasCompleteActiveCalorieProfile(null, 180, 80000);
  var missingHeight = hasCompleteActiveCalorieProfile(1985, null, 80000);
  var missingWeight = hasCompleteActiveCalorieProfile(1985, 180, null);
  logger.debug("Profile completeness checks");
  return complete && !missingBirthYear && !missingHeight && !missingWeight;
}

(:test)
function testSafeProgressNeverDividesByZero(logger as Test.Logger) as Boolean {
  var nullGoal = safeProgress(50, null);
  var zeroGoal = safeProgress(50, 0);
  var negativeGoal = safeProgress(50, -10);
  var normalGoal = safeProgress(50, 100);
  logger.debug(
    "Safe progress values: null=" +
      nullGoal +
      " zero=" +
      zeroGoal +
      " negative=" +
      negativeGoal +
      " normal=" +
      normalGoal
  );
  return nullGoal == 0 && zeroGoal == 0 && negativeGoal == 0 && normalGoal == 0.5;
}

(:test)
function testValueOrZeroReplacesNull(logger as Test.Logger) as Boolean {
  var nullValue = valueOrZero(null);
  var zero = valueOrZero(0);
  var number = valueOrZero(42);
  var float = valueOrZero(1.5);
  logger.debug("Value or zero: null=" + nullValue + " zero=" + zero + " number=" + number + " float=" + float);
  return nullValue == 0 && zero == 0 && number == 42 && float == 1.5;
}

(:test)
function testProgressWithMissingDeviceValues(logger as Test.Logger) as Boolean {
  // ERA (v1.0.22): steps / floors goals of 0 crashed with "Invalid Value"
  var zeroStepGoal = safeProgress(valueOrZero(1234).toDouble(), 0);
  var nullCountZeroGoal = safeProgress(valueOrZero(null).toDouble(), 0);
  var nullCountNullGoal = safeProgress(valueOrZero(null).toDouble(), null);
  var nullCountValidGoal = safeProgress(valueOrZero(null).toDouble(), 10);
  logger.debug(
    "Progress with missing values: zeroGoal=" +
      zeroStepGoal +
      " nullCountZeroGoal=" +
      nullCountZeroGoal +
      " nullCountNullGoal=" +
      nullCountNullGoal +
      " nullCountValidGoal=" +
      nullCountValidGoal
  );
  return zeroStepGoal == 0 && nullCountZeroGoal == 0 && nullCountNullGoal == 0 && nullCountValidGoal == 0;
}

(:test)
function testNumberFactoryBoundsAndAlignment(logger as Test.Logger) as Boolean {
  var factory = new NumberFactory(50, 90, 10, "testNumberFactoryBounds", { :initialIndex => 0 });
  var below = factory.getIndex(10);
  var above = factory.getIndex(200);
  var between = factory.getIndex(65);
  var exact = factory.getIndex(80);
  logger.debug("Number factory bounds and alignment checks");
  return below == 0 && above == 4 && between == 1 && exact == 3;
}

(:test)
function testDataFieldPropertiesReverseEquality(logger as Test.Logger) as Boolean {
  var forward = new DataFieldInfo.DataFieldProperties(Config.DATA_STEPS, "100", 0.5, false);
  var reverse = new DataFieldInfo.DataFieldProperties(Config.DATA_STEPS, "100", 0.5, true);
  var identical = new DataFieldInfo.DataFieldProperties(Config.DATA_STEPS, "100", 0.5, false);
  logger.debug("Data field reverse equality checks");
  logger.debug("Reverse equality: identical=" + forward.equals(identical) + " reverse=" + forward.equals(reverse));
  return forward.equals(identical) && !forward.equals(reverse);
}
