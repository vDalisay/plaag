"""Build the guard asset and studio previews."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from character import human, generate, weapon


def build():
    c=human('guard')
    body='Spine'
    # Fluted sleeves continue the vertical stitched channels of the padded jack.
    for side in [-1,1]:
        c.rings([(side*.437,.034,1.38,.10,.101),(side*.418,.022,1.54,.12,.119),
                 (side*.384,0,1.69,.128,.122)],'Cloth','Arm'+str(side),18,.053)
    return c


generate(build())
for item in ["broom","club","torch"]:
    weapon(item)
