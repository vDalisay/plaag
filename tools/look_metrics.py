"""Compare display-referred screenshots. Boxes use fractional left,top,right,bottom."""
import argparse
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter


def box(value):
    coords = tuple(map(float, value.split(",")))
    if len(coords) != 4 or not (0 <= coords[0] < coords[2] <= 1 and 0 <= coords[1] < coords[3] <= 1):
        raise argparse.ArgumentTypeError("expected normalized left,top,right,bottom")
    return coords


def crop(image, coords):
    return image.crop(tuple(round(n * image.size[i % 2]) for i, n in enumerate(coords)))


def measure(image, region, district_hud=False):
    rgb = np.asarray(image, dtype=np.float32) / 255
    value = rgb.max(2)
    sat = (value - rgb.min(2)) / np.maximum(value, 1e-8)
    patch = np.asarray(crop(image, region))
    paper = np.median(patch.reshape(-1, 3), axis=0).astype(int)
    luma = patch @ [0.2126, 0.7152, 0.0722]
    # Blur the full image so the crop boundary does not introduce a false edge.
    grey = image.convert("L", (0.2126, 0.7152, 0.0722, 0))
    low = np.asarray(crop(grey.filter(ImageFilter.GaussianBlur(6)), region))
    dark_region = np.ones(value.shape, dtype=bool)
    if district_hud:
        # Frame, counters, clock, order bar and bottom ability prompt at ultrawide.
        for left, top, right, bottom in [(0,0,1,.024),(0,.976,1,1),(0,0,.013,1),
                (.986,0,1,1),(0,0,.14,.25),(.33,0,.68,.19),(.42,.84,.58,1)]:
            dark_region[round(top*image.height):round(bottom*image.height),
                        round(left*image.width):round(right*image.width)] = False
    return "#%02x%02x%02x SD %.2f HF %.2f V %.3f dark %.2f%% S %.3f" % (
        *paper, luma.std(), (luma-low).std(), value.mean(),
        100 * (value[dark_region] < 0.30).mean(), sat.mean())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("scene", type=Path)
    parser.add_argument("reference", type=Path)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--box", type=box, default=box(".26,.34,.34,.44"))
    parser.add_argument("--ref-box", type=box, default=box(".47,.45,.51,.51"))
    for key in ("scene-crop", "ref-crop"):
        parser.add_argument("--" + key, type=box, default=(0, 0, 1, 1))
    parser.add_argument("--district-hud", action="store_true", help="exclude District HUD regions from scene dark share")
    args = parser.parse_args()
    panels = []
    for path, region, frame in [(args.scene,args.box,args.scene_crop),(args.reference,args.ref_box,args.ref_crop)]:
        image = Image.open(path).convert("RGB")
        print(path.name, measure(image, region, args.district_hud and path == args.scene))
        panel = crop(image, frame)
        panels.append(panel.resize((768, round(panel.height * 768 / panel.width)), Image.Resampling.LANCZOS))
    pair = Image.new("RGB", (1536, max(p.height for p in panels)), "#e4c49c")
    for i, panel in enumerate(panels):
        pair.paste(panel, (768 * i, (pair.height - panel.height) // 2))
    pair.save(args.out)


if __name__ == "__main__":
    main()
