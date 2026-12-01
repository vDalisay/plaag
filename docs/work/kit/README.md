# Market Square kit

Rebuild from the repository root with Blender 4.4, Python 3 and Pillow.

```powershell
python tools/blender/kit_textures.py
& 'C:/Program Files/Blender Foundation/Blender 4.4/blender.exe' --background --python-exit-code 1 --python tools/blender/kit_generate.py
python tools/blender/kit_review.py
```

Append `-- cottage well` to the Blender command for a partial rebuild. The 13 shared 512 px PNG tiles are in `Assets/ink/textures/`. GLBs embed the required tiles. Units are metres. Building anchors and year meshes are direct children of the asset root. Enable one roof at a time. The inn sign has its own mesh.

[Building variants](buildings.png) · [Street props](props.png)

The individual EEVEE previews use an orthographic camera 65 degrees above the southern horizon. Each asset fills its own frame. The concept sheets' paper grain, cast ground shadows and outer ink contours belong to the game rendering pass. The grain-spill basket is flattened to fit the 5 cm height limit. The horizontal binding drawn into the shared thatch tile repeats once per metre, with separate raised ropes on the cottage ridge.

Counts come from indexed triangles in the exported GLBs. The active column lists the visible count with Y0, Y1 and Y2 respectively. File paths below are relative to `Assets/kit/`.

| File | All triangles | Active triangles | Materials | Nodes |
| --- | ---: | --- | --- | --- |
| buildings/gabled_house_1.glb | 3374 | 2124 / 2118 / 2116 | Shingle_BROWN_DARK, Wood_BROWN, Shingle_BROWN_LIGHT, Shingle_BROWN, Tile_BLUE, Stone_STONE, Plaster_CREAM_SHADE, Wood_BROWN_DARK, Wood_BROWN_LIGHT, Metal_METAL, Leaf_SAGE_DARK, Leaf_SAGE, Ink_INK | Chimney, Door, Roof_Y0, Roof_Y1, Roof_Y2, Timberwork, gabled_house_1 |
| buildings/gabled_house_2.glb | 3144 | 1894 / 1888 / 1886 | Shingle_BROWN_DARK, Wood_BROWN, Shingle_BROWN_LIGHT, Shingle_BROWN, Tile_BLUE, Stone_STONE, Plaster_CREAM_SHADE, Wood_BROWN_DARK, Wood_BROWN_LIGHT, Metal_METAL, Leaf_SAGE_DARK, Leaf_SAGE, Ink_INK | Chimney, Door, Roof_Y0, Roof_Y1, Roof_Y2, Timberwork, gabled_house_2 |
| buildings/cottage.glb | 3790 | 1862 / 1854 / 2142 | Thatch_OCHRE, Rope_OCHRE, Wood_BROWN_DARK, Cloth_RED, Cloth_CREAM, Thatch_OCHRE_LIGHT, Stone_STONE, Plaster_CREAM_SHADE, Wood_BROWN, Wood_BROWN_LIGHT, Metal_METAL, Leaf_SAGE_DARK, Leaf_SAGE, Ink_INK | Chimney, Door, Roof_Y0, Roof_Y1, Roof_Y2, Timberwork, cottage |
| buildings/inn.glb | 3687 | 2307 / 2301 / 2299 | Shingle_BROWN, Wood_BROWN, Shingle_BROWN_LIGHT, Tile_RED, Tile_RED_DARK, Metal_METAL, Wood_RED, Ink_CREAM, Stone_STONE, Plaster_CREAM_SHADE, Wood_BROWN_DARK, Wood_BROWN_LIGHT, Leaf_SAGE_DARK, Leaf_SAGE, Ink_INK | Chimney, Door, Roof_Y0, Roof_Y1, Roof_Y2, Sign, Timberwork, inn |
| buildings/warehouse.glb | 3540 | 1872 / 1864 / 1972 | Shingle_BROWN_DARK, Wood_BROWN, Shingle_BROWN_LIGHT, Shingle_BROWN, Ink_INK, Wood_BROWN_LIGHT, Stone_STONE, Plaster_CREAM_SHADE, Wood_BROWN_DARK, Metal_METAL, Leaf_SAGE_DARK, Leaf_SAGE | Chimney, Door, Roof_Y0, Roof_Y1, Roof_Y2, Timberwork, warehouse |
| buildings/workshop.glb | 3486 | 2238 / 2230 / 2230 | Shingle_SAGE, Wood_BROWN, Shingle_BROWN_LIGHT, Shingle_BROWN, Stone_STONE, Plaster_CREAM_SHADE, Wood_BROWN_DARK, Wood_BROWN_LIGHT, Metal_METAL, Leaf_SAGE_DARK, Leaf_SAGE, Stone_RED_DARK, Ink_INK | Chimney, Door, Roof_Y0, Roof_Y1, Roof_Y2, Timberwork, workshop |
| props/well.glb | 692 | 692 | Stone_STONE, Ink_INK, Water_BLUE, Wood_BROWN, Wood_BROWN_LIGHT, Rope_OCHRE, Metal_METAL | Body, well |
| props/trough.glb | 60 | 60 | Wood_BROWN, Wood_BROWN_LIGHT, Water_BLUE | Body, trough |
| props/stall_striped.glb | 696 | 696 | Wood_BROWN, Wood_BROWN_LIGHT, Cloth_RED, Cloth_CREAM, Cloth_BLUE, Wicker_OCHRE, Leaf_RED, Leaf_SAGE_DARK, Cloth_OCHRE, Ink_CREAM_SHADE, Leaf_SAGE | Body, stall_striped |
| props/stall_plain.glb | 680 | 680 | Wood_BROWN, Wood_BROWN_LIGHT, Cloth_BLUE, Leaf_RED, Leaf_SAGE_DARK, Cloth_OCHRE, Ink_CREAM_SHADE, Leaf_SAGE | Body, stall_plain |
| props/handcart.glb | 720 | 720 | Wood_BROWN_LIGHT, Wood_BROWN, Wood_BROWN_DARK | Body, handcart |
| props/barrel.glb | 200 | 200 | Wood_BROWN, Metal_METAL, Wood_BROWN_LIGHT | Body, barrel |
| props/crate.glb | 252 | 252 | Wood_BROWN_DARK, Wood_BROWN_LIGHT, Wood_BROWN | Body, crate |
| props/crate_slatted.glb | 204 | 204 | Wood_BROWN_DARK, Wood_BROWN_LIGHT, Wood_BROWN | Body, crate_slatted |
| props/grain_sack.glb | 636 | 636 | Cloth_CREAM_SHADE, Cloth_OCHRE_LIGHT | Body, grain_sack |
| props/basket_grain.glb | 636 | 636 | Wicker_OCHRE, Cloth_OCHRE_LIGHT | Body, basket_grain |
| props/grain_spill.glb | 732 | 732 | Cloth_OCHRE_LIGHT, Wicker_BROWN, Wicker_OCHRE | Body, grain_spill |
| props/notice_post.glb | 64 | 64 | Wood_BROWN, Wood_BROWN_LIGHT, Cloth_CREAM, Cloth_RED | Body, notice_post |
| props/tree_a.glb | 792 | 792 | Wood_BROWN, Leaf_SAGE_DARK, Leaf_SAGE | Body, tree_a |
| props/tree_b.glb | 792 | 792 | Wood_BROWN, Leaf_SAGE_DARK, Leaf_SAGE | Body, tree_b |
| props/fence_wattle.glb | 652 | 652 | Wood_BROWN, Wood_BROWN_LIGHT, Leaf_SAGE | Body, fence_wattle |
| props/fence_palisade.glb | 416 | 416 | Wood_BROWN_LIGHT, Wood_BROWN, Rope_OCHRE | Body, fence_palisade |
| props/gate.glb | 284 | 284 | Wood_BROWN, Wood_BROWN_LIGHT, Metal_METAL | Body, gate |
| props/drain_grate.glb | 84 | 84 | Stone_STONE, Ink_INK, Metal_METAL | Body, drain_grate |
| props/sign_bread.glb | 476 | 476 | Metal_METAL, Wood_RED, Ink_CREAM | Body, sign_bread |
| props/sign_tankard.glb | 476 | 476 | Metal_METAL, Wood_RED, Ink_CREAM | Body, sign_tankard |
| props/bench.glb | 60 | 60 | Wood_BROWN_LIGHT, Wood_BROWN | Body, bench |
| props/log_pile.glb | 456 | 456 | Wood_BROWN_DARK, Wood_BROWN_LIGHT, Wood_BROWN | Body, log_pile |
| props/bucket.glb | 160 | 160 | Wood_BROWN, Metal_METAL, Ink_INK | Body, bucket |
