"""Audit the delivered GLBs and assemble the review sheets with host Python."""
import sys
import json
import math
import struct
import re
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT=Path(__file__).resolve().parents[2]
QA=ROOT/'docs/work/kit'
ART=ROOT/'Assets/kit'
ORDER={'buildings':'gabled_house_1 gabled_house_2 cottage inn warehouse workshop',
       'props':'well trough stall_striped stall_plain handcart barrel crate crate_slatted grain_sack basket_grain grain_spill notice_post tree_a tree_b fence_wattle fence_palisade gate drain_grate sign_bread sign_tankard bench log_pile bucket awning_linen awning_madder awning_indigo sign_fish shrub flowering_weeds wares_counter smith_anvil wash_tub plank_trestle hay_sheaf hen pig herb_bed votive_shrine stocks cloth_bolts cooper_frame river_punt shrouds market_pennon fish_board bee_skeps forge_hearth plague_door fish_rack pot_shelf dovecote'}

def inventory(audit_only=False):
    rows=[]
    palette=dict(re.findall(r'\| (\w+) \| `#([0-9A-F]{6})`',(ROOT/'docs/dev/ink_model_contract.md').read_text(encoding='utf-8')))
    tiles=ROOT/'Assets/ink/textures'
    for tile in 'shingle tile slate thatch planks stone_blocks cobbles plaster wicker cloth leaf rope water fur'.split():
        with Image.open(tiles/(tile+'.png')) as im:
            roof = tile in ("shingle", "tile", "slate", "thatch")
            if roof:
                split_slopes = tile in ("tile", "slate")
                assert im.size == (1536, 1024 if split_slopes else 512), tile
                minimum = 54 if split_slopes else 78
                levels = range(minimum, 256)
            else:
                assert im.size == (512, 512), tile
                levels = set(range(64, 149)) | set(range(220, 256))
            assert all(r == g == b and r in levels for _, (r,g,b) in im.getcolors()), tile
    for kind,names in ORDER.items():
        files=[]
        for name in names.split():
            path=ART/kind/(name+'.glb')
            data=path.read_bytes()
            end=20+struct.unpack_from('<I',data,12)[0]
            g=json.loads(data[20:end])
            assert struct.unpack_from('<4sII',data)==(b'glTF',2,len(data))
            for im in g.get('images',[]):
                view=g['bufferViews'][im['bufferView']]
                start=end+8+view.get('byteOffset',0)
                assert data[start:start+view['byteLength']]==(tiles/(im['name']+'.png')).read_bytes()
            for mat in g['materials']:
                pbr=mat['pbrMetallicRoughness']
                assert pbr['metallicFactor']==0 and pbr.get('roughnessFactor',1)==1
                if name in ('awning_linen','awning_madder') and mat['name']=='Cloth_LINEN':
                    swatch='E6D6B4'
                else:
                    swatch=palette[mat['name'].split('_',1)[1]]
                for i,c in enumerate(pbr['baseColorFactor'][:3]):
                    srgb=c*12.92 if c<.0031308 else 1.055*c**(1/2.4)-.055
                    assert round(srgb*255)==int(swatch[2*i:2*i+2],16)
            nodes={}
            for node in g['nodes']:
                tri=0
                if 'mesh' in node:
                    for p in g['meshes'][node['mesh']]['primitives']:
                        assert 'TEXCOORD_0' in p['attributes'] or 'baseColorTexture' not in g['materials'][p['material']]['pbrMetallicRoughness']
                        tri+=g['accessors'][p['indices']]['count']//3
                nodes[node['name']]=tri
            total=sum(nodes.values())
            building=kind=='buildings'
            if building:
                assert {'Door','Chimney','Roof_Y0','Roof_Y1','Roof_Y2'}<=nodes.keys()
                base=sum(n for key,n in nodes.items() if not key.startswith('Roof_Y'))
                active=[base+nodes[f'Roof_Y{i}'] for i in range(3)]
                files.extend(name+f'_Y{i}' for i in range(3))
            else:
                active=[total]
                files.append(name)
            assert max(active)<=(4000 if building else 800), (name,active)
            mats=', '.join(m['name'] for m in g['materials'])
            rows.append(f"| {kind}/{path.name} | {total} | {' / '.join(map(str,active))} | {mats} | {', '.join(nodes)} |")
            print(name,total,active)
        if audit_only: continue
        cols=3 if kind=='buildings' else 5
        tw,th=250,218
        sheet=Image.new('RGB',(cols*tw,math.ceil(len(files)/cols)*th),'#EFE3C8')
        draw=ImageDraw.Draw(sheet)
        try: font=ImageFont.truetype('C:/Windows/Fonts/georgia.ttf',15)
        except OSError: font=ImageFont.load_default()
        for i,stem in enumerate(files):
            x,y=i%cols*tw,i//cols*th
            im=Image.open(QA/kind/(stem+'.png')).convert('RGB')
            im.thumbnail((tw,th-25),Image.Resampling.LANCZOS)
            sheet.paste(im,(x+(tw-im.width)//2,y))
            draw.text((x+tw/2,y+th-19),stem.replace('_',' '),font=font,fill='#2A211B',anchor='mt')
        sheet.save(QA/(kind+'.png'))
    if audit_only: return
    (QA/'README.md').write_text("""# Market Square kit

Rebuild from the repository root with Blender 4.4, Python 3 and Pillow.

```powershell
python tools/blender/kit_textures.py
& 'C:/Program Files/Blender Foundation/Blender 4.4/blender.exe' --background --python-exit-code 1 --python tools/blender/kit_generate.py
python tools/blender/kit_review.py
```

Append `-- cottage well` to the Blender command for a partial rebuild. The 13 shared PNG drawings are in `Assets/ink/textures/`. GLBs embed the required tiles. Units are metres. Building anchors and year meshes are direct children of the asset root. Enable one roof at a time. The inn sign has its own mesh.

[Building variants](buildings.png) · [Street props](props.png)

The individual EEVEE previews use an orthographic camera 65 degrees above the southern horizon. Each asset fills its own frame. The concept sheets' paper grain, cast ground shadows and outer ink contours belong to the game rendering pass. The grain-spill basket is flattened to fit the 5 cm height limit. The thatch tile supplies fibre clumps and the cottage ridge carries raised ropes.

Counts come from indexed triangles in the exported GLBs. The active column lists the visible count with Y0, Y1 and Y2 respectively. File paths below are relative to `Assets/kit/`.

| File | All triangles | Active triangles | Materials | Nodes |
| --- | ---: | --- | --- | --- |
"""+'\n'.join(rows)+'\n',encoding='utf-8')

if __name__=='__main__': inventory('--audit-only' in sys.argv)
