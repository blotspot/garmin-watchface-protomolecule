import tempfile
import unittest
from pathlib import Path

from _tools.sync_jungle import (
    BEGIN_MARKER,
    END_MARKER,
    SyncError,
    generated_lines,
    manifest_device_ids,
    synchronize_text,
)


def device(device_id, *, touch, api, colors):
    return {
        "Id": device_id,
        "Touch": touch,
        "APILevel": api,
        "DisplayColors": str(colors),
    }


class JungleSyncTests(unittest.TestCase):
    def test_device_capability_thresholds(self):
        ids = ["old_touch", "at_420", "above_420", "no_touch"]
        specs = [
            device("old_touch", touch=True, api="4.1", colors=65536),
            device("at_420", touch=True, api="4.2.0", colors=64),
            device("above_420", touch=True, api="4.2.1", colors=65536),
            device("no_touch", touch=False, api="5.0", colors=64),
        ]

        output = generated_lines(ids, specs)

        self.assertIn(
            "old_touch.excludeAnnotations = onPressComplication;mipDisplay", output
        )
        self.assertFalse(
            any(line.startswith("at_420.excludeAnnotations =") for line in output)
        )
        self.assertNotIn(
            "above_420.excludeAnnotations = onPressComplication;mipDisplay", output
        )
        self.assertIn("above_420.excludeAnnotations = mipDisplay", output)
        self.assertIn("no_touch.excludeAnnotations = onPressComplication", output)
        self.assertIn(
            "at_420.resourcePath = $(at_420.resourcePath);"
            "resources-complication;resources-bgimage;resources-bgimage-mip",
            output,
        )
        self.assertIn(
            "above_420.resourcePath = $(above_420.resourcePath);"
            "resources-complication;resources-bgimage;resources-bgimage-amoled",
            output,
        )
        for device_id in ("at_420", "above_420"):
            self.assertIn(
                f"{device_id}.lang.deu = $({device_id}.lang.deu);"
                "resources-complication-deu;resources-bgimage-deu",
                output,
            )
        self.assertIn(
            "old_touch.resourcePath = $(old_touch.resourcePath);"
            "resources-bgimage;resources-bgimage-amoled",
            output,
        )
        self.assertIn(
            "no_touch.resourcePath = $(no_touch.resourcePath);"
            "resources-bgimage;resources-bgimage-mip",
            output,
        )
        for device_id in ("old_touch", "no_touch"):
            self.assertIn(
                f"{device_id}.lang.fre = $({device_id}.lang.fre);resources-bgimage-fre",
                output,
            )

    def test_background_image_needs_api_4(self):
        ids = ["api_3", "api_4"]
        specs = [
            device("api_3", touch=False, api="3.4.0", colors=64),
            device("api_4", touch=False, api="4.0.0", colors=64),
        ]

        output = generated_lines(ids, specs)

        self.assertIn(
            "api_3.excludeAnnotations = onPressComplication;backgroundImage", output
        )
        self.assertFalse(any(line.startswith("api_3.resourcePath =") for line in output))
        self.assertFalse(any(line.startswith("api_3.lang.") for line in output))
        self.assertIn("api_4.excludeAnnotations = onPressComplication", output)
        self.assertIn(
            "api_4.resourcePath = $(api_4.resourcePath);"
            "resources-bgimage;resources-bgimage-mip",
            output,
        )
        self.assertIn(
            "api_4.lang.deu = $(api_4.lang.deu);resources-bgimage-deu", output
        )

    def test_legacy_jungle_is_migrated_and_unrelated_content_preserved(self):
        legacy = (
            "project.manifest = manifest.xml\r\n"
            "custom.setting = enabled\r\n"
            "at_420.excludeAnnotations = mipDisplay\r\n"
            "at_420.resourcePath = $(at_420.resourcePath);resources-complication\r\n"
            "unrelated.excludeAnnotations = customAnnotation\r\n"
        )
        specs = [device("at_420", touch=True, api="4.2", colors=64)]

        result = synchronize_text(legacy, ["at_420"], specs)

        self.assertIn("custom.setting = enabled\r\n", result)
        self.assertIn("unrelated.excludeAnnotations = customAnnotation\r\n", result)
        self.assertIn(BEGIN_MARKER, result)
        self.assertIn(END_MARKER, result)
        self.assertNotIn("at_420.excludeAnnotations =", result)
        self.assertEqual(result.count("at_420.resourcePath ="), 1)
        self.assertNotIn("\n", result.replace("\r\n", ""))

    def test_synchronization_is_idempotent(self):
        specs = [device("touch", touch=True, api="5.1", colors=65536)]
        first = synchronize_text(
            "project.manifest = manifest.xml\n"
            "base.excludeAnnotations = onPressComplication;mipDisplay;backgroundImage;custom\n",
            ["touch"],
            specs,
        )

        self.assertEqual(first, synchronize_text(first, ["touch"], specs))
        self.assertIn("base.excludeAnnotations = custom\n", first)
        self.assertNotIn("base.excludeAnnotations = onPressComplication", first)

    def test_manifest_product_ids_are_parsed_and_duplicates_rejected(self):
        with tempfile.TemporaryDirectory() as temporary_directory:
            manifest = Path(temporary_directory) / "manifest.xml"
            manifest.write_text(
                '<iq:manifest xmlns:iq="urn:test"><iq:products>'
                '<iq:product id="one"/><iq:product id="two"/>'
                "</iq:products></iq:manifest>",
                encoding="utf-8",
            )
            self.assertEqual(manifest_device_ids(manifest), ["one", "two"])

            manifest.write_text(
                '<iq:manifest xmlns:iq="urn:test"><iq:products>'
                '<iq:product id="one"/><iq:product id="one"/>'
                "</iq:products></iq:manifest>",
                encoding="utf-8",
            )
            with self.assertRaisesRegex(SyncError, "duplicate product IDs"):
                manifest_device_ids(manifest)

    def test_missing_specs_fail_before_generation(self):
        with self.assertRaisesRegex(SyncError, "No device specs found"):
            generated_lines(
                ["missing"], [device("other", touch=True, api="5.1", colors=64)]
            )


if __name__ == "__main__":
    unittest.main()
