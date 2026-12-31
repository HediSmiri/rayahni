#!/usr/bin/env python3
"""Download the RepDB drawings used by the app into assets/ex/.

RepDB (https://repdb.co) allows free use inside an app with a visible credit,
but not republishing the files, so they are not stored in this repository.
Needs Pillow: pip install pillow
"""
import io
import pathlib
import tarfile
import urllib.request

from PIL import Image

URL = "https://codeload.github.com/RepDB/exercise-dataset/tar.gz/refs/heads/main"
OUT = pathlib.Path(__file__).resolve().parent.parent / "assets" / "ex"
IMAGES = {
    "cat_cow": ["cat-stretch-main", "cat-cow-main"],
    "childs_pose": ["childs-pose-main"],
    "knee_to_chest": ["knee-to-chest-stretch-main"],
    "bird_dog": ["bird-dog-start", "bird-dog-peak"],
    "bridge": ["glute-bridge-start", "glute-bridge-peak"],
    "sphinx": ["sphinx-pose-main"],
    "press_up": ["cobra-stretch-main"],
    "clamshell": ["clamshells-start", "clamshells-peak"],
    "hip_abduction": ["side-lying-hip-abduction-start", "side-lying-hip-abduction-peak"],
    "hip_adduction": ["side-lying-hip-adduction-start", "side-lying-hip-adduction-peak"],
    "hip_flexor": ["kneeling-hip-flexor-stretch-main"],
    "single_leg": ["supported-single-leg-stand-main"],
}


def main():
    wanted = {
        f"images/flat/{name}.webp": f"{key}_{i}.webp"
        for key, names in IMAGES.items()
        for i, name in enumerate(names)
    }
    with urllib.request.urlopen(URL) as response:
        with tarfile.open(fileobj=response, mode="r|gz") as tar:
            for member in tar:
                target = wanted.pop(member.name.partition("/")[2], None)
                if target is None:
                    continue
                image = Image.open(io.BytesIO(tar.extractfile(member).read()))
                image = image.convert("RGB").resize((480, 480), Image.LANCZOS)
                image.save(OUT / target, quality=85)
                # The last picture shows the exercise at its fullest.
                key, _, number = target.removesuffix(".webp").rpartition("_")
                if int(number) == len(IMAGES[key]) - 1:
                    thumb = image.resize((168, 168), Image.LANCZOS)
                    thumb.save(OUT / "thumb" / f"{key}.webp", quality=85)
    if wanted:
        raise SystemExit(f"Missing in RepDB: {sorted(wanted)}")
    print("RepDB drawings ready in", OUT)


if __name__ == "__main__":
    main()
