"""A contact sheet of film frames, in order, each labelled with its file's name.

    python -B sheet.py out.jpg COLS CELL_W frame.jpg [frame.jpg ...]
"""
import os
import sys
from PIL import Image, ImageDraw


def main(out, cols, cell_w, frames):
    ims = [Image.open(f).convert('RGB') for f in frames]
    w0, h0 = ims[0].size
    cell_h = int(cell_w * h0 / w0)
    rows = (len(ims) + cols - 1) // cols
    pad = 6
    sheet = Image.new('RGB', (cols * (cell_w + pad) + pad, rows * (cell_h + pad + 16) + pad), (60, 54, 46))
    d = ImageDraw.Draw(sheet)
    for i, (f, im) in enumerate(zip(frames, ims)):
        x = pad + (i % cols) * (cell_w + pad)
        y = pad + (i // cols) * (cell_h + pad + 16)
        sheet.paste(im.resize((cell_w, cell_h), Image.LANCZOS), (x, y + 16))
        d.text((x + 2, y + 2), os.path.splitext(os.path.basename(f))[0], fill=(255, 241, 207))
    sheet.save(out, quality=88)
    print(out, sheet.size)


if __name__ == '__main__':
    main(sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4:])
