#!/usr/bin/env python3
"""Render the pre-dimmed theme background images from the source art in _assets.

Every image is a single-color emblem on black. The colors use the channel levels
00/55/AA/FF of the 64 color MIP palette, so MIP devices show them without dithering
and AMOLED devices show the same color. Dimming happens here, not at runtime.

The output is a square PNG at the largest supported screen size; the resource
compiler scales it to each device (see resources-bgimage-mip and resources-bgimage-amoled).
Keep the colors in sync with the palettes in resources-bgimage-mip/drawables/drawables.xml.

Requires ImageMagick 7 (`magick`) on the PATH.
"""

from __future__ import annotations

import argparse
import shutil
import subprocess
import sys
import tempfile
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "_assets"
OUTPUT = ROOT / "resources-bgimage" / "images"
SIZE = 466  # largest supported round screen


@dataclass(frozen=True)
class Background:
    name: str
    source: str
    #: "alpha": opaque pixels of a transparent vector are the emblem
    #: "white": bright pixels of a raster image are the emblem
    mask: str
    #: maximum emblem size as fraction of the screen
    width: float
    height: float
    color: str
    #: vertical center of the emblem as fraction of the screen
    center_y: float = 0.5
    #: part of the trimmed source to use: (left, top, right, bottom) as fractions
    crop: tuple[float, float, float, float] | None = None
    #: draw only the inner outline of the shape, line width as fraction of the screen
    outline: float | None = None


BACKGROUNDS = [
    # the "A" of the wordmark
    Background(
        "bg_expanse",
        "the-expanse-logo.svg",
        "alpha",
        0.70,
        0.70,
        "#555555",
        crop=(0.41, 0.30, 0.555, 1.0),
        outline=0.02,
    ),
    # the emblem without the "UNITED NATIONS" text below it
    Background("bg_earth", "un.png", "white", 0.70, 0.70, "#555555", crop=(0.0, 0.0, 1.0, 0.915)),
    # the "C" with the dot of the wordmark
    Background(
        "bg_mars",
        "MCRN_Standard.svg",
        "alpha",
        0.70,
        0.70,
        "#555555",
        crop=(0.245, 0.0, 0.505, 1.0),
    ),
    Background("bg_belt", "opa_navy.svg", "alpha", 0.70, 0.70, "#555555"),
]


def magick(*args: str | Path) -> None:
    subprocess.run(["magick", *map(str, args)], check=True, stderr=subprocess.DEVNULL)


def render_mask(bg: Background, target: Path) -> None:
    source = ASSETS / bg.source
    if not source.exists():
        raise SystemExit(f"missing source image {source}")
    if bg.mask == "alpha":
        # high density so the vector is sharp before it is scaled down
        magick(
            "-background",
            "none",
            "-density",
            "600",
            source,
            "-alpha",
            "extract",
            target,
        )
    elif bg.mask == "white":
        magick(source, "-colorspace", "gray", "-level", "75%,95%", target)
    else:
        raise SystemExit(f"unknown mask type {bg.mask}")


def crop_mask(bg: Background, mask: Path) -> None:
    if bg.crop is None:
        return
    left, top, right, bottom = bg.crop
    size = subprocess.run(
        ["magick", mask, "-trim", "-format", "%w %h", "info:"],
        check=True,
        capture_output=True,
        text=True,
    )
    width, height = map(int, size.stdout.split())
    geometry = (
        f"{round(width * (right - left))}x{round(height * (bottom - top))}"
        f"+{round(width * left)}+{round(height * top)}"
    )
    magick(mask, "-trim", "+repage", "-crop", geometry, "+repage", mask)


def render(bg: Background, workdir: Path, size: int) -> Path:
    mask = workdir / f"{bg.name}_mask.png"
    render_mask(bg, mask)
    crop_mask(bg, mask)
    box = f"{round(size * bg.width)}x{round(size * bg.height)}"
    offset = round(size * (bg.center_y - 0.5))
    fitted = workdir / f"{bg.name}_fitted.png"
    # trim to the emblem, fit it into its box and center it on a black square
    magick(
        mask,
        "-trim",
        "+repage",
        "-filter",
        "Lanczos",
        "-resize",
        box,
        "-background",
        "black",
        "-gravity",
        "center",
        "-extent",
        f"{size}x{size}{offset:+d}" if offset else f"{size}x{size}",
        fitted,
    )
    if bg.outline is not None:
        # inner edge of the shape: the shape minus its eroded version
        magick(
            fitted,
            "-morphology",
            "EdgeIn",
            f"Disk:{max(1, round(size * bg.outline))}",
            fitted,
        )
    output = workdir / f"{bg.name}.png"
    # 8 shades from black to the exact dim color are enough for the anti-aliased edges
    # and keep the PNG (and the PRG) small
    shades = workdir / f"{bg.name}_shades.png"
    magick("-size", "1x8", f"gradient:{bg.color}-black", shades)
    # tint: white emblem pixels become the dim color, black stays black
    magick(
        fitted,
        "-colorspace",
        "sRGB",
        "-type",
        "TrueColor",
        "+level-colors",
        f"black,{bg.color}",
        "+dither",
        "-remap",
        shades,
        "-strip",
        output,
    )
    return output


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    parser.add_argument("--size", type=int, default=SIZE)
    args = parser.parse_args(argv)

    if shutil.which("magick") is None:
        print("ImageMagick 7 (magick) is required", file=sys.stderr)
        return 1
    args.output.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        for bg in BACKGROUNDS:
            image = render(bg, Path(tmp), args.size)
            shutil.copyfile(image, args.output / image.name)
            print(f"wrote {args.output / image.name}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
