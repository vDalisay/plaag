"""Measure both delivered PNGs. Optional argument: JSON {label: [left,top,right,bottom]}.

Boxes come from the labelled SVG groups (aria-label); each group's ink is
compared with the ring of background 1.5-2.5 px (round) outside its antialiased
silhouette (about 2-3 px from the outline), which is where
a solid halo (#e0c49a, up to 3 px) or the torn note sits.
"""
import argparse
import json
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

sys.dont_write_bytecode = True
from design_3_render import inline_svg, rasterize, root


def semantic_mask():
    """Identify strokes from the labelled SVG paths, independently of screenshot colour."""
    svg = ET.fromstring(inline_svg())
    names = []
    def visit(node, code=0):
        tag = node.tag.split('}')[-1]
        if tag in ('defs', 'title'):
            return False
        if tag == 'g' and 'aria-label' in node.attrib:
            names.append(node.get('aria-label'))
            code = len(names)*5
        node.attrib.pop('filter', None)
        if tag == 'path' and code:
            for prop, default in [('fill', 'black'), ('stroke', 'none')]:
                value = node.get(prop, default)
                if value in ('none','#e0c49a'):
                    node.set(prop,'none')
                else:
                    node.set(prop,f'rgb({code},0,0)')
            return True
        for child in list(node):
            if not visit(child, code):
                node.remove(child)
        return len(node) > 0
    visit(svg)
    mask = np.array(rasterize(ET.tostring(svg,encoding='unicode')))
    return names, mask


def disk(mask, radius):
    """Dilate by a round pen (Euclidean), so a 3 px halo covers the whole ring."""
    grown = mask.copy()
    r = int(radius)
    padded = np.pad(mask, r)
    h, w = mask.shape
    for dy in range(-r, r+1):
        for dx in range(-r, r+1):
            if dx*dx+dy*dy <= radius*radius:
                grown |= padded[r+dy:r+dy+h, r+dx:r+dx+w]
    return grown


def luminance(image):
    srgb = np.array(image.convert('RGB'), dtype=float)/255
    linear = np.where(srgb <= .04045,srgb/12.92,((srgb+.055)/1.055)**2.4)
    return linear @ [.2126,.7152,.0722]


def measure(boxes, names, mask, images):
    failed = False
    for i,name in enumerate(names,1):
        left,top,right,bottom = boxes[name]
        area = np.s_[top:bottom,left:right]
        local = mask[area]
        core = (local[:,:,0] == 5*i) & (local[:,:,3] >= 248)
        silhouette = Image.fromarray((local[:,:,3] > 28).astype('uint8')*255)
        near = disk(np.array(silhouette) > 0, 2.5)
        edge = np.array(silhouette.filter(ImageFilter.MaxFilter(3))) > 0
        ring = near & ~edge
        target = 3 if name.endswith(('gauge','strokes','tallies')) else 4.5
        readings = []
        for image in images:
            crop = image[area]
            # Use lighter core ink and darker local paper, excluding antialiased edges.
            ink = np.percentile(crop[core],90)
            paper = np.percentile(crop[ring],10)
            ratio = (paper+.05)/(ink+.05)
            failed |= ratio < target
            readings.append(f'{ink:.3f}/{paper:.3f} {ratio:.2f}')
        print(f'{name:20}  {readings[0]:21} {readings[1]:21} {target:.1f}')
    return failed


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('boxes',type=Path,nargs='?')
    parser.add_argument('--normal',type=Path,default=root/'design_3.png')
    parser.add_argument('--stress',type=Path,default=root/'design_3_stress.png')
    args = parser.parse_args()
    names,mask = semantic_mask()
    boxes = {}
    for i,name in enumerate(names,1):
        y,x = np.where((mask[:,:,0] == i*5) & (mask[:,:,3] >= 248))
        boxes[name] = (max(0,x.min()-5), max(0,y.min()-5), x.max()+6,y.max()+6)
    if args.boxes:
        boxes.update(json.loads(args.boxes.read_text()))
    images = [luminance(Image.open(name)) for name in (args.normal,args.stress)]
    print(f'{len(names)} labelled groups')
    print('Box                   Normal L(ink)/L(bg) R  Stress L(ink)/L(bg) R  Target')
    sys.exit(int(measure(boxes,names,mask,images)))
