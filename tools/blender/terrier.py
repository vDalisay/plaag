"""Build the terrier asset and studio previews."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from character import animal, generate


def anatomy(c,profile,body,head):
    profile([(-.38,.42,.108,.13),(-.28,.42,.174,.161),(-.11,.43,.182,.17),
        (.13,.432,.153,.156),(.29,.442,.168,.182),(.39,.54,.122,.151)],'Fur',body)
    profile([(.315,.62,.10,.117),(.42,.639,.156,.154),(.536,.621,.141,.14),
             (.60,.589,.115,.087),(.72,.582,.091,.07)],'Fur',head)
    c.rod((0,.31,.50),(0,.34,.548),.144,'Ink',body,n=12)
    c.oval((0,.462,.477),(.042,.024,.051),'Accent',body)
    for side in [-1,1]:
        # Strands rake sideways into the whisker pad, leaving a serrated outline.
        for strand in range(3):
            x=side*(.046+.027*strand)
            c.rod((x,.675,.555),(x+side*.044,.643,.49+.009*strand),
                  .025,'Accent',head,.007,n=3)
            c.rod((x,.546,.687),(x+side*.045,.567,.67-.005*strand),
                  .017,'Fur',head,.006,n=3)
    # The beard is a broad scalloped bib. Its tips turn back into the jaw.
    for side in [-1,1]:
        c.rings([(side*.060,.628,.49,.034,.054),(side*.068,.641,.529,.059,.081),
                 (side*.069,.619,.586,.064,.086)],'Accent',head,7)
        c.rings([(side*.119,.536,.658,.046,.034),(side*.106,.542,.684,.066,.042),
                 (side*.084,.516,.702,.055,.032)],'Fur',head,7)


generate(animal('terrier',anatomy))

