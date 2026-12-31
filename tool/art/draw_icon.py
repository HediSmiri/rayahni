#!/usr/bin/env python3
"""Draw the app icon for Android and iOS. Needs Pillow."""
import json
import pathlib

from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parents[2]
N = 1024


def draw():
    image = Image.new("RGB", (N, N), "#2F7F79")
    d = ImageDraw.Draw(image)

    def limb(points, width, color="#F7F4EE"):
        d.line(points, fill=color, width=width, joint="curve")
        r = width / 2
        for x, y in points:
            d.ellipse([x - r, y - r, x + r, y + r], fill=color)

    # Someone stretching, arms up, with a warm spot on the lower back.
    d.ellipse([432, 190, 592, 350], fill="#F7F4EE")
    limb([(512, 440), (512, 620)], 130)
    limb([(490, 430), (350, 360), (300, 220)], 62)
    limb([(534, 430), (674, 360), (724, 220)], 62)
    limb([(480, 640), (410, 830)], 74)
    limb([(544, 640), (614, 830)], 74)
    d.ellipse([462, 545, 562, 645], fill="#E9795D")
    return image


def main():
    icon = draw()
    res = ROOT / "android/app/src/main/res"
    for name, size in dict(mdpi=48, hdpi=72, xhdpi=96, xxhdpi=144, xxxhdpi=192).items():
        icon.resize((size, size), Image.LANCZOS).save(res / f"mipmap-{name}/ic_launcher.png")
    ios = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    for item in json.loads((ios / "Contents.json").read_text())["images"]:
        size = round(float(item["size"].split("x")[0]) * int(item["scale"][0]))
        icon.resize((size, size), Image.LANCZOS).save(ios / item["filename"])


if __name__ == "__main__":
    main()
