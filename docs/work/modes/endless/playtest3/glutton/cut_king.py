"""Cut the Maw King atlas. Rows are growth stages, columns are locked poses."""
from pathlib import Path
from math import sin, cos, radians
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[6]
W, H, SS = 208, 160, 2
INK, BONE, RED, GREY, GOLD = '#211b19', '#f4e6c3', '#ae3026', '#655c53', '#f3bd38'
CELL_W, CELL_H = 312, 240
POSES = ['rest', 'stride', 'coil', 'leap', 'sweep', 'roar', 'retch', 'chew']

def cut(stage, pose):
    art = Image.new('RGBA', (W*SS, H*SS))
    draw = ImageDraw.Draw(art)
    def poly(points, ink, transform=None):
        pts = [tuple(map(float,p.split(','))) for p in points.split()]
        if transform:
            pts = [transform(x,y) for x,y in pts]
        draw.polygon([(round(x*SS),round(y*SS)) for x,y in pts], fill=ink)

    # The gut grows around the haunches. Feet stay on the cobbles.
    fat = stage / 5
    crouch = 10 if pose == 'coil' else 0
    lift = -6 if pose == 'leap' else 0
    def belly(x,y):
        if pose == 'retch':
            x,y = 96+(x-96)*1.13, 118+(y-118)*.81
        elif pose == 'roar':
            x,y = 93+(x-93)*.94, 122+(y-122)*1.13
        elif pose == 'coil':
            x,y = 99+(x-99)*1.08, 126+(y-126)*.81
        return 104+(x-104)*(.81+.19*fat), 124+(y-124)*(.72+.28*fat)+crouch*.4+lift
    def paw(x,y):
        reach = {'leap':18, 'coil':-11, 'stride':9, 'sweep':-7}.get(pose,0)
        return x+reach*(y-101)/27, y+lift-(6 if pose=='leap' else 0)
    def head(x,y):
        angle = radians({'roar':-19,'retch':8,'leap':-11,'chew':-10}.get(pose,0))
        dx,dy = x-131,y-72
        return 131+cos(angle)*dx-sin(angle)*dy,72+sin(angle)*dx+cos(angle)*dy+crouch+lift+(1-fat)*8
    stride = 10 if pose in ('stride','leap') else 0
    def tail(x,y):
        if pose == 'sweep':
            return 65+(x-65)*.65-(108-y)*.62, 105+(x-65)*.98
        return x,y
    poly('74,106 56,118 30,121 17,115 9,102 10,85 19,73 26,74 20,79 15,88 16,99 24,107 36,110 52,105 65,92', INK,
         tail)
    poly('16,101 26,112 45,113 31,116 22,112', RED,tail)
    for x,k in [(70,stride),(127,-stride)]:
        poly('0,0 13,-3 17,11 30,16 21,16 26,20 12,17 14,21 0,17 -5,12', INK,
             lambda a,b:(x+a+k,117+b+lift))
    poly('39,103 42,83 50,68 48,63 59,59 62,49 69,51 78,40 87,43 101,37 101,41 116,38 128,47 139,61 146,79 151,95 147,113 139,124 121,132 102,134 92,133 72,129 59,123 48,124 51,118 42,119', INK, belly)
    poly('52,98 55,80 68,63 61,80 75,64 69,80 82,70 72,87 58,98', GREY, belly)
    poly('69,61 83,48 79,56 93,46 86,55 99,49 88,59 74,63', BONE, belly)
    poly('65,93 81,86 104,84 122,87 137,98 131,109 115,118 92,117 77,110',GREY,belly)
    poly('72,97 88,89 105,89 90,92 78,100',BONE,belly)
    poly('105,109 117,106 126,99 123,107 115,113',INK,belly)
    poly('73,104 85,114 105,119 123,116 138,104 135,115 121,125 103,129 88,125 81,120', GREY, belly)
    poly('81,108 96,115 111,117 126,112 116,120 100,121 90,117', BONE, belly)
    for i in range(stage+1):
        poly('0,0 3,-4 2,1 -2,5',BONE,lambda x,y:belly(84+i*6+x,124+sin(i)*2+y))
    poly('65,105 77,113 74,125 83,132 90,137 82,135 85,140 74,136 74,140 59,133 57,125', INK,
         lambda x,y:(x-stride*(y-105)/35,y+lift))
    poly('118,101 132,95 144,104 148,119 159,122 164,128 156,126 158,131 148,126 148,130 134,124 130,113', INK, paw)
    poly('149,119 158,122 162,126 152,122', BONE,paw)
    # Jowl hangs from a separate hinge. The palate and tongue stay visible from above.
    gape = {'roar':24,'retch':21,'chew':17,'leap':9,'coil':-3}.get(pose,1)
    def jaw(x,y):
        return head(x,y+gape*max(0,(x-132)/57))
    poly('124,79 140,77 159,82 188,77 184,89 171,97 150,101 133,96 125,89',INK,jaw)
    poly('134,81 149,81 160,85 183,79 174,89 156,94 145,92',RED,jaw)
    poly('166,88 169,79 174,77 172,87',BONE,jaw)
    poly('114,64 101,54 99,43 105,37 115,39 124,51',INK,head)
    poly('104,43 111,43 118,54 108,51',GREY,head)
    poly('117,83 111,71 109,52 114,40 121,36 128,41 133,53 142,49 151,53 161,64 178,67 192,61 195,68 188,76 173,79 159,78 148,83 138,91 134,88 128,93',INK,head)
    poly('115,52 117,43 121,42 126,49 128,58 122,53 118,60',RED,head)
    poly('132,68 140,58 154,59 146,63',GREY,head)
    poly('139,66 154,62 150,68 144,70',BONE,head)
    poly('146,65 149,64 148,68 146,69',INK,head)
    poly('155,70 171,72 164,74',BONE,head)
    poly('177,76 185,73 183,82 177,88',BONE,head)
    poly('169,78 174,77 173,83 170,85',BONE,head)
    poly('180,66 190,63 189,67',RED,head)
    poly('134,76 142,73 139,77 130,82',BONE,head)
    # Three knife-cut whiskers break the muzzle silhouette at street scale.
    whiskers = [('163,72 196,56 171,69',GREY),('164,74 203,64 182,71',BONE),
                ('166,76 201,82 177,77',GREY)]
    # Print whiskers after rimming the mass so they stay hairline cuts.
    for x,y in [(157,73),(162,75),(156,76)]:
        poly('0,0 2,-1 1,1',BONE,lambda a,b:head(x+a,y+b))
    poly('128,50 121,34 131,39 132,27 139,38 146,30 145,45',INK,head)
    poly('130,47 125,37 133,42 133,32 139,41 144,35 142,44',GOLD,head)
    poly('132,48 143,45 142,48 134,50',GOLD,head)
    # Red keyline inside a thinner bone rim, cut around the joined silhouette.
    mask = art.getchannel('A')
    skin = Image.new('RGBA',art.size,BONE)
    skin.putalpha(mask.filter(ImageFilter.MaxFilter(11)))
    edge = Image.new('RGBA',art.size,RED)
    edge.putalpha(mask.filter(ImageFilter.MaxFilter(7)))
    skin.alpha_composite(edge)
    skin.alpha_composite(art)
    draw = ImageDraw.Draw(skin)
    for path,ink in whiskers:
        poly(path,ink,head)
    if pose == 'chew':
        # The last thing down is a pair of flailing feet and a knotted tail.
        poly('159,84 164,78 173,78 178,81 182,78 186,80 182,85 176,87 167,87',GREY,jaw)
        poly('177,82 184,85 191,85 197,82 195,79 194,82 189,83 181,80',BONE,jaw)
        poly('170,83 174,89 181,90 174,92 166,87',RED,jaw)
    return skin.resize((CELL_W,CELL_H),Image.Resampling.LANCZOS)

if __name__ == '__main__':
    atlas = Image.new('RGBA',(CELL_W*len(POSES),CELL_H*6))
    for stage in range(6):
        for i,pose in enumerate(POSES):
            atlas.paste(cut(stage,pose),(i*CELL_W,stage*CELL_H))
    # The vomited haunch still has its feet, a loose tail and one exposed bone.
    chunk = Image.new('RGBA',(W,H))
    d = ImageDraw.Draw(chunk)
    d.polygon([(43,88),(25,88),(12,76),(8,54),(13,42),(14,64),(21,74),(37,77),(54,62),(73,54),(87,58),(103,53),(116,61),(130,61),(121,72),(134,80),(120,83),(125,94),(109,89),(98,100),(84,102),(78,111),(66,107),(56,113),(58,101),(44,98)],fill=INK,outline=BONE,width=3)
    d.polygon([(117,62),(107,76),(115,77),(108,87),(119,90),(127,97),(124,83),(138,78),(124,74),(128,66)],fill=RED)
    d.polygon([(118,75),(150,68),(153,63),(160,64),(162,71),(156,76),(151,74),(117,82)],fill=BONE)
    d.polygon([(55,72),(74,60),(68,69),(85,61),(71,76)],fill=BONE)
    chunk.save(ROOT/'data/endless/glutton_haunch.png')
    atlas.save(ROOT/'data/endless/glutton_king.png')

