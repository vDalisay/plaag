"""Build the peasant man asset and studio previews."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from character import human, generate


def build():
    c=human('peasant_man')
    body='Spine'
    head='Head'
    # A rolled bourrelet covers the seam where hood and liripipe meet.
    c.rings([(0,-.025,2.184,.233,.210),(0,-.036,2.225,.257,.234),
             (0,-.043,2.274,.244,.224),(0,-.049,2.296,.219,.205)],
            'Leather',head,16,warp=.017)
    # The hood's cord passes through two brass toggles and a forked beard.
    c.rings([(0,.172,1.83,.035,.045),(0,.158,1.94,.145,.079),
             (0,.144,2.025,.176,.092)],'Leather',head,10)
    for side in [-1,1]:
        c.rod((side*.108,.161,1.89),(side*.048,.254,1.63),.014,'Accent',body,.012)
        c.oval((side*.048,.254,1.63),(.022,.024,.033),'Brass',body,6)
    return c


generate(build())
