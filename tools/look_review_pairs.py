"""Build the Look v2 review pairs from native 3440 x 1440 captures."""
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
FRAMES = ROOT / "docs/work/look"
CONCEPT = ROOT / "docs/concept"


def fit_width(image, width):
    height = round(image.height * width / image.width)
    return image.resize((width, height), Image.Resampling.LANCZOS)


def paired(game, reference, name):
    panels = [fit_width(panel, 768) for panel in (game, reference)]
    image = Image.new("RGB", (1536, max(p.height for p in panels)), "#e4c49c")
    for index, panel in enumerate(panels):
        image.paste(panel, (index * 768, (image.height - panel.height) // 2))
    image.save(FRAMES / name)


def main():
    look = Image.open(FRAMES / "G_look.png")
    district = Image.open(FRAMES / "G_district.png")
    if look.size != (3440, 1440) or district.size != look.size:
        raise ValueError("The review crop coordinates require 3440 x 1440 frames.")
    buildings = Image.open(CONCEPT / "E05_building_variations.webp")
    props = Image.open(CONCEPT / "E06b_street_details_topdown.webp")
    square = Image.open(CONCEPT / "E02_market_square.webp")
    paired(look.crop((150, 235, 1160, 587)), buildings.crop((66, 172, 962, 447)), "G_look_pair.png")
    paired(look.crop((376, 725, 627, 931)), props.crop((52, 183, 505, 518)), "props_pair.png")
    paired(district.crop((170, 80, 3255, 1340)), square.crop((32, 68, 1500, 963)), "district_pair.png")

    # Preserve the District pixels. Only the reference drawings are size matched.
    roofs = Image.new("RGB", (668, 488), "#e4c49c")
    bounds = [
        ((2199, 130, 2533, 374), (65, 186, 467, 415)),
        ((2648, 130, 2982, 374), (539, 168, 960, 397)),
    ]
    for index, (game_box, concept_box) in enumerate(bounds):
        roofs.paste(district.crop(game_box), (index * 334, 0))
        drawing = fit_width(buildings.crop(concept_box), 334)
        roofs.paste(drawing, (index * 334, 244 + (244 - drawing.height) // 2))
    roofs.save(FRAMES / "roofs_1x_pair.png")
    roofs.resize((1336, 976), Image.Resampling.NEAREST).save(FRAMES / "roofs_2x_pair.png")


if __name__ == "__main__":
    main()
