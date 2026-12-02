"""Tile of verge pen marks (red) and scuffed earth (green), over eight metres."""
import math
import random
from pathlib import Path

from PIL import Image, ImageDraw


def draw_tile():
    rng = random.Random(1347)
    size = 768
    verge, lane = (Image.new("L", (size, size), 255) for _ in range(2))

    def stroke(layer, points, tone):
        x, y = points[0]
        wrap_x = (0, size) if x < 60 else (0, -size) if x > size-60 else (0,)
        wrap_y = (0, size) if y < 60 else (0, -size) if y > size-60 else (0,)
        draw = ImageDraw.Draw(layer)
        for dx in wrap_x:
            for dy in wrap_y:
                draw.polygon([(px+dx, py+dy) for px, py in points], fill=tone)

    for _ in range(115):
        x, y = rng.randrange(size), rng.randrange(size)
        for _ in range(rng.randint(2, 6)):
            px, py = x+rng.uniform(-18, 18), y+rng.uniform(-12, 12)
            angle = rng.uniform(-2.8, -.3)
            ex, ey = math.cos(angle)*rng.uniform(7, 23), math.sin(angle)*rng.uniform(6, 18)
            stroke(verge, [(px, py), (px+.30*ex-2, py+.62*ey),
                           (px+ex, py+ey), (px+.45*ex+2, py+.52*ey)], rng.randrange(106, 180))
    for _ in range(150):
        x, y = rng.randrange(size), rng.randrange(size)
        span, bend = rng.uniform(5, 25), rng.uniform(-5, 5)
        stroke(lane, [(x, y), (x+.4*span, y+bend-1.6), (x+span, y+bend),
                      (x+.48*span, y+bend+1.5)], rng.randrange(138, 195))
    output = Path(__file__).resolve().parents[1] / "Assets/ink/textures/town_ground.png"
    Image.merge("RGB", (verge, lane, lane)).resize((512, 512), Image.Resampling.LANCZOS).save(output)


if __name__ == "__main__":
    draw_tile()
