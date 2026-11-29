# Plaag character assets

Open `res://scenes/dev/model_gallery.tscn` to see all 54 skeletal clips and the 300-instance swarm. Tab toggles the district's parchment effect. The gallery uses the district's 62° pitch with orthographic framing so the back and front rows can be compared at the same scale.

![Gallery under the district parchment shader](../../docs/work/models/gallery.png)

## Model inventory

Dimensions are rest-pose bounding boxes in metres, ordered width × height × depth. They include fixed equipment and tails. The multiplier from each gameplay builder is already baked into the vertices and skeleton. Place each scene at unit scale with its origin on the ground. Godot up is +Y and the nose faces −Z. The existing actors turn toward local +Z, and the gameplay visual child applies the half-turn.

| Model | Baked multiplier | Dimensions (m) | Triangles | Exported material slots | Attachment and rig landmarks |
|---|---:|---|---:|---|---|
| peasant_man | 1.10 | 1.36 × 2.68 × 0.81 | 2,684 | Skin, Cloth, Accent, Leather, Ink, Brass | Grip1, Grip-1, Head |
| peasant_woman | 1.10 | 1.24 × 2.73 × 0.89 | 2,480 | Skin, Cloth, Accent, Leather, Ink, Brass | Grip1, Grip-1, Head |
| guard | 1.10 | 1.26 × 2.83 × 0.99 | 2,990 | Skin, Cloth, Accent, Leather, Ink, Iron, Brass | Grip1, Grip-1, Head |
| rat_catcher | 1.25 | 2.50 × 3.75 × 1.58 | 2,748 | Skin, Cloth, Accent, Leather, Ink, Brass | Staff follows Grip1 during actions and releases to the street on death. Cage moves independently during the slam. |
| plague_doctor | 1.20 | 1.41 × 2.96 × 1.93 | 2,776 | Skin, Cloth, Accent, Leather, Ink, Brass | Grip1 holds the cane. Censer and ChainTip articulate the two chain segments below Grip-1. Head carries the mask. |
| terrier | 1.80 | 0.76 × 1.42 × 2.45 | 1,478 | Fur, Accent, Ink | Head, Jaw, Tail0 |
| cat | 1.30 | 0.57 × 1.57 × 2.11 | 1,402 | Fur, Accent, Ink | Head, Jaw, Tail0 |
| lead_rat | 1.54 | 0.73 × 0.90 × 3.18 | 1,384 | Fur, Skin, Accent, Grizzle | Head, Jaw, Tail0 |
| swarm_rat | 1.00 | 0.46 × 0.45 × 2.03 | 244 | Fur | Static single-surface mesh with UV2-addressed VAT |

The human `Cloth` surface carries the main garment colour. Townspeople use private Cloth and Accent surface overrides for infection. Hit flashes use a temporary material overlay. The shared GLB materials have roughness 1, metallic 0, plain albedo, and no emission. `Accent` on the Lead Rat is reserved for its two red eyes. The playable model also carries the charge-driven glow and ready flare on its Head bone.

## Reading the roster from above

The Blender character palettes use display-space sRGB swatches and export linear-light glTF base colours. The man wears a dark olive tunic and broad chaperon with a rolled brow and hanging liripipe. The woman wears a close-fitting pale linen veil (sRGB 0.62, 0.605, 0.565) above a dark umber dress and apron. The guard has a cool iron kettle hat (sRGB 0.325, 0.34, 0.35) and a slate gambeson with vertical quilting. Garment normals smooth folds up to a 35-degree crease.

The rat-catcher carries a cord loop on an upright, outward-angled staff. His small leather brim droops around a dented crown. The doctor wears charcoal grey-green cloth, a curved pale beak with inset dark lenses, and a pierced censer suspended from two articulated links.

The terrier has folded fur-coloured ears, shaggy brows, a whiskered chin and a thick tail that sweeps back from the rump. Its bent legs extend and gather in the gallop. The tabby has short ears, a fuller neck and a continuously skinned S-shaped tail. The Lead Rat has a raised back with a grizzled stripe running through its dorsal tufts, a torn ear, longer legs and a round tail tapering to one fifth of its base radius. Its art and eye attachments use the 1.54 visual multiplier. The player collision sphere has a 0.35 m radius.

## Clips

All skeletal tracks are authored at 24 fps. Bold clips loop. One-shots return to a ready pose except for death, which holds a fallen pose at its last key. The accompanying Godot import files store loop flags because glTF has no standard playback-loop field.

| Model | AnimationPlayer clip names |
|---|---|
| peasant_man | **idle**, **walk**, **run**, broom_sweep, club_overhead, hurt, death |
| peasant_woman | **idle**, **walk**, **run**, broom_sweep, club_overhead, hurt, death |
| guard | **idle**, **walk**, **run**, club_overhead, torch_thrust, hurt, death |
| rat_catcher | **idle**, **walk**, **run**, pole_sweep, drop_trap, cage_slam, whistle, hurt, death |
| plague_doctor | **idle**, **walk**, **run**, incense, flask, lunge, ritual, hurt, death |
| terrier | **idle**, **walk**, **run**, bite, death |
| cat | **idle**, **walk**, **run**, bite, death |
| lead_rat | **idle**, **run**, **feed**, hurt, death |
| swarm_rat | **run** in the VAT |

Use `run` for a fleeing townsperson. The doctor's `ritual` raises the cane for the cleanse pulse. The catcher's `whistle` commands the terrier. Locomotion is in place. The terrier bite includes a 0.20 m visual lunge that returns to its origin. The gameplay controller owns navigation, hit timing, and projectile spawning.

The human fall buckles the knees and keeps a heel on the street during the first part of the roll. The woman and guard have inset hem linings weighted across both thighs. The terrier relaxes its legs and the cat lowers its tail on death. The Lead Rat uses the Haunch bone to bend the rear trunk during the gather phase of its bound.

## Hand items

The guard generator also exports three interchangeable grip-origin scenes. Instance the relevant scene under a `BoneAttachment3D` targeting `Grip1` on the human skeleton, with identity local transform. Leave the grip empty for an unarmed peasant. The gallery demonstrates this for all three attacks.

| Scene | Triangles | Material slots |
|---|---:|---|
| broom/broom.glb | 220 | Wood, Accent |
| club/club.glb | 96 | Wood |
| torch/torch.glb | 152 | Wood, Accent, Iron |

## Swarm VAT

Use the mesh from the GLB's MeshInstance3D for both adult and pup MultiMeshes. Set a ShaderMaterial using `res://shaders/swarm_rat_vat.gdshader` as the instance material override and bind `swarm_rat/swarm_rat_vat.png` to `run_offsets`. Keep the texture lossless with mipmaps disabled. The sampler reads linear data without sRGB conversion.

The 136 × 16 RGB PNG stores 16-bit offsets in Godot mesh space. Each source vertex has one column. UV2.x is its texel-centre coordinate, which survives the vertex splits introduced by flat normals and GLB import. Row zero is the first pose. Decode each channel as `(sample - 0.5) * 0.56` metres. The shader interpolates adjacent rows, wraps row 15 into row 0, and offsets playback by `fract(INSTANCE_ID * 0.618033989)`. The default speed is 2.25 cycles per second. The bake adds 8 degrees of spine flex, a 0.04 m bob amplitude, lateral tail sway and a 0.23 m paw sweep. Each leg shares its upper edge with the belly mesh.

Keep `MultiMesh.TRANSFORM_3D`, `use_colors = true`, adult scale 0.92, and pup scale 0.54. The 16-float instance stride supplies 12 transform floats and four display-space RGBA floats. The mesh has no vertex colour layer. The VAT vertex shader receives the instance tint through `COLOR` and decodes sRGB to linear for Forward+ and Mobile. Compatibility uses the display-space value directly. The material uses diffuse lighting with zero specular so the adult ink stays dark. Pup sepia and the wound-to-red blend share this path. When reusing the current +Z movement yaw, compose a local Y half-turn into the instance basis so the nose follows velocity.

## Rebuild and review

Run these PowerShell commands from the repository root. Blender handles geometry, skinning, action export and studio renders. The contact-sheet compositor uses the host `python` executable with Pillow and the Windows Georgia and Segoe UI fonts.

```powershell
$blender = 'C:/Program Files/Blender Foundation/Blender 4.4/blender.exe'
$godot = 'C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe'
$models = 'peasant_man','peasant_woman','guard','rat_catcher','plague_doctor','terrier','cat','lead_rat','swarm_rat'
foreach ($model in $models) {
    & $blender --background --python-exit-code 1 --python "tools/blender/$model.py"
    if ($LASTEXITCODE -ne 0) { throw "Blender failed for $model" }
}
& $godot --headless --path . --import
& $godot --path . --windowed --resolution 1920x1080 scenes/dev/model_gallery.tscn -- --screenshot=docs/work/models/gallery.png
```

Each model's folder under [the review directory](../../docs/work/models/) contains `front.png`, `side.png`, `three_quarter.png`, and `animation_poses.jpg`. The pose sheets frame each pose separately so faces, equipment, and tail motion stay visible. Use the gallery for relative scale across models.


The peasant man, terrier, and Lead Rat folders also contain `run_strip.png` and `death_strip.png`. Each strip uses one locked camera across six labeled frames. The run samples span one cycle without repeating its first frame. The death samples include the terminal corpse pose.
