# Protomolecule

![Protomolecule watchface on a Garmin watch](https://services.garmin.com/appsLibraryBusinessServices_v0/rest/apps/0688f00f-64ce-4661-9ef3-464f02d56399/screenshots/bdcd8b9e-0350-495f-9980-f41778322826?raw=true)

A Garmin smartwatch watchface with date, time, and numbers inspired by the "broken" lettering in _The Expanse_.

[Get Protomolecule from the Garmin Connect IQ Store](https://apps.garmin.com/en-US/apps/d9f524cc-b8e3-41df-b0d3-967b1743d165).

## Watchface Features

### Layouts

- **Orbit** has three progress indicators and three configurable readouts (six data fields total).
- **Circles** has one outer progress ring and four smaller icon rings, plus three configurable readouts (eight data fields total).
- **Void** has a reduced date-and-time display with one readout next to the date, plus three configurable readouts (four data fields total).
- **Sleep layout** is optional. When enabled, it replaces the main layout during the sleep and wake times configured in the Garmin user profile. It looks like Void, but has its own four data fields.

### Data Fields

Depending on the layout and field position, data fields can show steps, battery, calories, heart rate, active minutes, floors climbed or descended, notifications, alarms, Bluetooth connection status, Body Battery, or stress level. Available choices vary by position; not every field can be assigned to every indicator or readout.

Orbit indicators can show an icon and value or an icon only. Configure the layout, its data fields, the color theme, and other options in the watchface settings.

### Appearance and Time

- Choose the Expanse, UN (Earth), MCR (Mars), or Belt color theme, or create a Custom theme by picking the primary color and the two secondary colors from a palette of 17 colors. On the watch, choosing the Custom theme opens the color selection.
- On devices with API 4.0.0 or later, show a dimmed background image for the theme (off by default). The Custom theme can use the image of any built-in theme. Low-power, always-on and sleep screens stay black.
- The time follows the watch's 12- or 24-hour setting. Seconds are optional; AM/PM can be shown with 12-hour time.
- Choose the custom date font or the watch's system font.
- Set the daily calorie goal, the battery warning threshold, and the Body Battery icon behavior and threshold.
- On compatible memory-in-pixel (MIP) displays, heart-rate refresh can be changed from once per minute to every 10 seconds.
- The watchface adjusts its display in low-power modes; some display and interaction features are unavailable while the watch is asleep or in low-power mode.

### Press Actions (Touch devices with API Level 4.2.0 and above)

On touch-enabled devices with Connect IQ API 4.2.0 or later, long-press a data field with a compatible Garmin complication to open its associated glance. Not every field has a matching complication. In the watchface settings, assign complications to four additional press zones:

- Date (long-press on the date line)
- Time (long-press on the time)
- Left (long-press at the left side of the screen, next to the time)
- Right (long-press at the right side of the screen, next to the time).

NOTE: Press actions work in all three layouts (Orbit, Circles and Void). They are unavailable in the sleep layout and low-power mode.

## Source Project

The watchface is written in Monkey C and built with the Garmin Connect IQ SDK. Device products are listed in `manifest.xml`; `monkey.jungle` contains device-specific resource and feature settings.

### Device Configuration

After changing the products in `manifest.xml`, synchronize the generated device settings in `monkey.jungle` using the latest Garmin device specs release:

```sh
python _tools/sync_jungle.py
```

The script downloads [`garmin_devices.json`](https://github.com/blotspot/garmin-device-specs/releases/latest) by default. For offline use, pass `--specs-file path/to/garmin_devices.json`. To check for drift without changing files, run:

```sh
python _tools/sync_jungle.py --check
```

Do not edit the generated device configuration block by hand; regenerate it with the script.

### Background Images

The theme background images in `resources-bgimage/images` are generated from the source art in `_assets` (not part of the repository). The script fits each emblem into the screen and dims it to a single color of the 64 color MIP palette:

```sh
python _tools/make_backgrounds.py
```

Requires ImageMagick 7. When you change a dim color, also change the matching palette in `resources-bgimage-mip/drawables/drawables.xml`. MIP devices store the images with that two color palette, AMOLED devices as compressed PNG (`resources-bgimage-amoled`).

### Monkey C Unit-Test Device Coverage

Run the Monkey C unit tests against these Connect IQ Simulator targets to cover the device-specific `:onPressComplication`, `:mipDisplay` and `:backgroundImage` annotations:

- `fenix7` (fēnix 7): both annotations enabled (touch, API 5.2, 64 display colors).
- `epix2pro42mm` (epix Pro Gen 2 42mm): `:onPressComplication` enabled and `:mipDisplay` excluded (touch, API 5.2, 65,536 display colors).
- `fr255` (Forerunner 255): `:onPressComplication` excluded for no touch and `:mipDisplay` enabled (API 5.2, 64 display colors).
- `vivoactive3` (vívoactive 3): `:onPressComplication` and `:backgroundImage` excluded for API 3.1 and `:mipDisplay` enabled (touch, 64 display colors).
- `d2air` (D2 Air): all three annotations excluded (`:onPressComplication` and `:backgroundImage` for API 3.2 and `:mipDisplay` for 65,536 display colors).

`:backgroundImage` is enabled on every device with API 4.0.0 or later.

### Attributions

- The date font is a modified version of [DINish](https://github.com/playbeing/dinish).
