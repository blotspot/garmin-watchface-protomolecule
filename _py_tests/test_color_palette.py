"""Keeps the custom color lists in settings.xml in sync with ColorPalette.mc."""

import re
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PALETTE_SOURCE = ROOT / "source" / "settingsMenu" / "ColorPalette.mc"
SETTINGS = ROOT / "resources" / "settings" / "settings.xml"
PROPERTIES = ROOT / "resources" / "settings" / "properties.xml"
CUSTOM_COLOR_PROPERTIES = ["customPrimaryColor", "customSecondary1Color", "customSecondary2Color"]
MIP_LEVELS = {0x00, 0x55, 0xAA, 0xFF}


def palette_colors():
    source = PALETTE_SOURCE.read_text(encoding="utf-8")
    body = re.search(r"function colors\(\).*?\[(.*?)\]", source, re.S).group(1)
    return [int(value, 16) for value in re.findall(r"0x([0-9a-fA-F]{6})", body)]


def setting_entries(property_id):
    root = ET.parse(SETTINGS).getroot()
    for setting in root.iter("setting"):
        if setting.get("propertyKey") == f"@Properties.{property_id}":
            return [
                (int(entry.get("value")), entry.text.strip())
                for entry in setting.iter("listEntry")
            ]
    raise AssertionError(f"no setting for {property_id}")


class ColorPaletteTest(unittest.TestCase):
    def test_settings_lists_match_palette(self):
        colors = palette_colors()
        self.assertTrue(colors)
        for property_id in CUSTOM_COLOR_PROPERTIES:
            with self.subTest(property_id):
                self.assertEqual([value for value, _ in setting_entries(property_id)], colors)

    def test_settings_lists_use_same_labels(self):
        labels = [label for _, label in setting_entries(CUSTOM_COLOR_PROPERTIES[0])]
        for property_id in CUSTOM_COLOR_PROPERTIES[1:]:
            with self.subTest(property_id):
                self.assertEqual([label for _, label in setting_entries(property_id)], labels)

    def test_palette_uses_mip_colors(self):
        for color in palette_colors():
            channels = {(color >> shift) & 0xFF for shift in (16, 8, 0)}
            self.assertTrue(channels <= MIP_LEVELS, f"{color:06X} is not a 64 color MIP palette color")

    def test_property_defaults_are_palette_colors(self):
        colors = palette_colors()
        root = ET.parse(PROPERTIES).getroot()
        defaults = {prop.get("id"): prop.text for prop in root.iter("property")}
        for property_id in CUSTOM_COLOR_PROPERTIES:
            with self.subTest(property_id):
                self.assertIn(int(defaults[property_id]), colors)


if __name__ == "__main__":
    unittest.main()
