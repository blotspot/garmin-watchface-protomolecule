import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.Application.Properties;

class OptionsMenu2 extends WatchUi.Menu2 {
  function initialize(valueHolder as ValueHolder, title as String) {
    Menu2.initialize({ :title => title, :focus => valueHolder.getIndexOfCurrentSelection() });

    for (var i = 0; i < valueHolder.getSize(); i++) {
      var icon = valueHolder.getIconDrawable(i);
      if (icon != null) {
        Menu2.addItem(new WatchUi.IconMenuItem(valueHolder.getLabel(i), null, i, icon, null));
      } else {
        Menu2.addItem(new WatchUi.MenuItem(valueHolder.getLabel(i), null, i, null));
      }
    }
  }
}

class OptionsMenu2Delegate extends WatchUi.Menu2InputDelegate {
  var holder as ValueHolder?;
  protected var _parent as MenuItem;

  function initialize(parent as MenuItem) {
    Menu2InputDelegate.initialize();
    _parent = parent;
  }

  function onSelect(item as WatchUi.MenuItem) {
    holder.save(item.getId());
    _parent.setSubLabel(holder.getLabel(item.getId()));
    WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
  }

  function onBack() {
    WatchUi.popView(WatchUi.SLIDE_RIGHT);
  }
}

//! picking the custom theme opens the custom colors menu
class ThemeOptionsMenu2Delegate extends OptionsMenu2Delegate {
  var _settingsDelegate as ProtomoleculeSettingsDelegate;
  function initialize(parent as MenuItem, settingsDelegate as ProtomoleculeSettingsDelegate) {
    OptionsMenu2Delegate.initialize(parent);
    _settingsDelegate = settingsDelegate;
  }

  function onSelect(item as WatchUi.MenuItem) {
    OptionsMenu2Delegate.onSelect(item);
    if (holder.getSettingsValue(item.getId() as Number) == Config.THEME_CUSTOM) {
      var menu = _settingsDelegate.getCustomColorsMenu();
      WatchUi.pushView(menu, _settingsDelegate, WatchUi.SLIDE_LEFT);
    }
  }
}

//! updates the color swatch of the parent item after picking a color
class ColorOptionsMenu2Delegate extends OptionsMenu2Delegate {
  function initialize(parent as MenuItem) {
    OptionsMenu2Delegate.initialize(parent);
  }

  function onSelect(item as WatchUi.MenuItem) {
    var color = holder.getSettingsValue(item.getId() as Number);
    if (_parent instanceof WatchUi.IconMenuItem) {
      (_parent as WatchUi.IconMenuItem).setIcon(new ColorSwatchDrawable(color));
    }
    OptionsMenu2Delegate.onSelect(item);
  }
}

import Toybox.Complications;

(:onPressComplication)
class ComplicationsSettingsMenu extends WatchUi.Menu2 {
  function initialize(currentValue) {
    var iter = Complications.getComplications();
    var compl = iter.next();
    var selection = 0;
    var items = [];
    while (compl != null) {
      // labels can be null, but a MenuItem requires one (ERA: fenix 7 Pro)
      var label = Settings.getComplicationLabel(compl);
      if (
        label != null &&
        compl.getType() != Complications.COMPLICATION_TYPE_INVALID &&
        compl.getType() != Complications.COMPLICATION_TYPE_BATTERY
      ) {
        if (compl.getType() == currentValue) {
          selection = items.size();
        }
        items.add(new WatchUi.MenuItem(label, null, compl.getType(), null));
      }
      compl = iter.next();
    }
    Menu2.initialize({ :title => "Complication", :focus => selection });
    for (var i = 0; i < items.size(); i++) {
      addItem(items[i]);
    }
  }
}

(:onPressComplication)
class ComplicationsMenuDelegate extends WatchUi.Menu2InputDelegate {
  private var _parent as MenuItem;

  function initialize(parent as MenuItem) {
    Menu2InputDelegate.initialize();
    _parent = parent;
  }

  function onSelect(item as WatchUi.MenuItem) {
    try {
      var compType = item.getId() as Complications.Type;
      var compl = Complications.getComplication(new Complications.Id(compType));
      Properties.setValue(_parent.getId() as String, compType);
      _parent.setSubLabel(Settings.getComplicationLabel(compl));
      WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    } catch (error) {
      if (Log has :debug) {
        Log.debug("Error at '" + _parent.getId() + "'. Couldn't save selected item " + item.getId());
      }
      onBack();
    }
  }

  function onBack() {
    WatchUi.popView(WatchUi.SLIDE_RIGHT);
  }
}
