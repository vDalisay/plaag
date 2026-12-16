// Page pass for the concept-sheet look (docs/adr/0002). It runs on a full-screen quad under the
// camera and adds what materials cannot draw:
//   * a bold ink contour inside every silhouette (depth Laplacian, which suits the orthographic
//     camera because flat ground and walls give exactly zero) plus thinner crease lines from
//     normals, both with a slight hand-drawn wobble and pressure
//   * the paper: grain, fibres and faint mottling over everything, and burnt page edges
//   * Decay, the page ageing: browning, foxing and stains, ink bleed, colours fading toward sepia
//   * gorging: the night closes on the meal from the page's edge, cut in the page's hatching
// Flat colour, hatching and cast shadows come from shaders/ink/ink_surface.gdshader.

shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never, depth_test_disabled, cull_disabled;

#include "res://shaders/ink/ink_lib.gdshaderinc"

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D normal_roughness_texture : hint_normal_roughness_texture, repeat_disable, filter_nearest;

group_uniforms Ink;
uniform vec4 ink_color : source_color = vec4(0.165, 0.129, 0.106, 1.0);
// Widths in pixels at 1080p; scaled with the viewport height.
uniform float contour_width : hint_range(0.5, 6.0) = 2.5;
uniform float crease_width : hint_range(0.3, 4.0) = 1.3;
// Depth jump (metres, second difference) that reads as a contour.
uniform float contour_threshold = 0.06;
uniform float crease_sensitivity : hint_range(0.0, 4.0) = 1.0;
uniform float line_strength : hint_range(0.0, 1.0) = 1.0;
uniform float wobble_amount : hint_range(0.0, 4.0) = 0.9;
uniform float wobble_scale = 38.0;
// Animated line boil in steps per second (0 = still).
uniform float boil_rate = 0.0;

group_uniforms Paper;
uniform sampler2D paper_texture : repeat_enable, filter_linear_mipmap;
uniform float paper_grain : hint_range(0.0, 1.0) = 0.65;
uniform float paper_mottle : hint_range(0.0, 1.0) = 0.5;
uniform float paper_scale = 2.4;
uniform float edge_burn : hint_range(0.0, 1.0) = 0.56;
uniform float effect_mix : hint_range(0.0, 1.0) = 1.0;

group_uniforms Decay;
// How far the page has aged during the Round (0 = fresh, 1 = fully rotted).
uniform float decay : hint_range(0.0, 1.0) = 0.0;
uniform vec4 decay_brown : source_color = vec4(0.62, 0.47, 0.30, 1.0);
// Outcry stain creeping in from the page edges (set by ambient.gd).
uniform float plague_stain : hint_range(0.0, 1.0) = 0.0;

group_uniforms Palette;
// Four-ink mode (Endless): every pixel becomes black, cream, red or one fourth ink.
// 0 = off (the default, so other modes are untouched).
uniform float palette_mix : hint_range(0.0, 1.0) = 0.0;
// 1: our red and the enemy ink print in their inks at any palette_mix (Endless drains
// its colour over a run; these stay as they are).
uniform float pal_keys : hint_range(0.0, 1.0) = 0.0;
// The street's colour before the drain is printed faded: this share of its chroma,
// the rest given to the paper's own hue at the same tone (Ink.EARLY_CHROMA). Our red
// and the enemy ink are keys and keep their strength. 1 = off (other pages).
uniform float early_chroma : hint_range(0.0, 1.0) = 1.0;
uniform vec4 pal_black : source_color = vec4(0.071, 0.055, 0.051, 1.0);
// The paper tier sits high on the black-to-bone line (0.92 of the way), so the drained
// street prints near the bone, whitish, never white.
uniform vec4 pal_cream : source_color = vec4(0.929, 0.875, 0.753, 1.0);
uniform vec4 pal_red : source_color = vec4(0.561, 0.106, 0.082, 1.0);
uniform vec4 pal_fourth : source_color = vec4(0.282, 0.251, 0.224, 1.0);
// Lantern's middle step of night, between the black and the fourth ink, beyond the pool.
uniform vec4 pal_shade : source_color = vec4(0.153, 0.133, 0.118, 1.0);
// The enemy's ink. World meshes are cut in EnemyInk.KEY, whatever the player chose.
uniform vec4 pal_enemy : source_color = vec4(0.09, 0.47, 0.39, 1.0);
// Tone thresholds on a darkened value: black | fourth | cream, with hatched seams.
// The page works in linear light; 1/2.2 puts the thresholds on display brightness.
uniform float pal_gamma = 0.4545;
uniform float pal_dark = 0.24;
uniform float pal_light = 0.70;
uniform float pal_seam = 0.20;
uniform float pal_red_cut = 0.30;
uniform float pal_edge = 0.22;
// A warm light in the world (the Shire's candle): its foot (x, z), its reach (metres)
// and strength (0: none). Within it the paper and the fourth ink print warm, the
// change hatched in like the tiers, and lantern's night does not fall there.
uniform vec2 scroll_edges = vec2(0.0);
uniform vec4 warm_at = vec4(0.0);
// The Lead Rat's own light on the Shire (the user's ask of 2026-12-10), the same way:
// its foot (x, z), reach and strength. It also lifts the shade round it a tier, and
// its falloff is hatched in our red on the paper, as a flame's light goes warm at its
// edge; the hatch thins to nothing at its reach.
uniform vec4 glow_at = vec4(0.0);
// The fires burning in the Shire's ruins, the same way (the first fires_n): their
// light hatched in our red on the paper and the pale walls round each, thickest by
// the fire and thinning to nothing at its reach. On the black it is cut along the
// edges that face the fire instead (shire_print.gdshader).
uniform vec4 fires_at[12];
uniform int fires_n = 0;
uniform vec4 warm_cream : source_color = vec4(0.957, 0.890, 0.741, 1.0);
uniform vec4 warm_fourth : source_color = vec4(0.471, 0.373, 0.275, 1.0);
// The street's standing torches and braziers (fire_props.gd POOL_GROUP), the nearest
// first (parchment_overlay.gd, the first torches_n): their foot (x, z), reach (metres)
// and strength. Within a pool the print lets torch_share of the street's own colour
// through, at the print's tone, warmed by torch_warm; its edge is hatched in the
// page's own seams. The night does not fall there. Torchlight is the one orange.
uniform vec4 torches_at[8];
uniform int torches_n = 0;
uniform float torch_share : hint_range(0.0, 1.0) = 0.6;
uniform vec4 torch_warm : source_color = vec4(1.0, 0.9, 0.76, 1.0);

group_uniforms Frenzy;
// Camera travel along its right/up axes in view heights, summed frame by frame by
// scripts/parchment_overlay.gd, so zooming never slides the page patterns.
uniform vec2 page_scroll = vec2(0.0);
// Kept for scripts that still set them; unused by this pass.
uniform vec3 light_dir_view = vec3(0.3, 0.8, 0.5);
uniform float glow_lift = 0.0;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

float lin_depth(vec2 suv, mat4 inv_proj) {
	float d = texture(depth_texture, suv).x;
	vec4 v = inv_proj * vec4(suv * 2.0 - 1.0, d, 1.0);
	return -v.z / v.w;
}

vec3 nrm(vec2 suv) {
	return normalize(texture(normal_roughness_texture, suv).xyz * 2.0 - 1.0);
}

// Contour (x) and crease (y) at offset `o` (uv units).
vec3 ink_edges(vec2 uv, vec2 oc, vec2 on, mat4 inv_proj) {
	float dc = lin_depth(uv, inv_proj);
	float dl = lin_depth(uv - vec2(oc.x, 0.0), inv_proj);
	float dr = lin_depth(uv + vec2(oc.x, 0.0), inv_proj);
	float du = lin_depth(uv - vec2(0.0, oc.y), inv_proj);
	float dd = lin_depth(uv + vec2(0.0, oc.y), inv_proj);
	// Positive second difference: this pixel is in front of its neighbours' average,
	// so the line lands inside the nearer silhouette, as a pen would draw it.
	float lap = max(dl + dr - 2.0 * dc, 0.0) + max(du + dd - 2.0 * dc, 0.0);
	float threshold = max(0.018, contour_threshold * dc / 105.0);
	float contour = smoothstep(threshold, threshold * 2.2, lap) * mix(0.48, 1.0, smoothstep(0.12, 0.45, lap));

	vec3 nl = nrm(uv - vec2(on.x, 0.0));
	vec3 nr = nrm(uv + vec2(on.x, 0.0));
	vec3 nu = nrm(uv - vec2(0.0, on.y));
	vec3 nd = nrm(uv + vec2(0.0, on.y));
	float nd_sum = (1.0 - dot(nl, nr)) + (1.0 - dot(nu, nd));
	float crease = smoothstep(0.12, 0.52, nd_sum * crease_sensitivity);
	return vec3(contour, crease, max(max(dl,dr),max(du,dd)) - dc);
}

// The street's value ladder (look.gd, docs/adr/0008): 0 today, 1 lantern.
global uniform float ink_look;
// Where the Lead Rat is (ink_style.gd): the centre of lantern's pool of light.
global uniform vec3 endless_lantern_at;
// The Archangel's seal (church/archangel.gd): x, z of its middle, its radius, and how
// far the pool has closed on it (0 not at all, 1 the pool is the ring).
global uniform vec4 endless_ring;
// Gorging (gorge_mouth.gd): x how far the night has closed on the meal, 0..1; y the
// drawing its torn edge is in (stepped, held under reduced motion).
global uniform vec2 endless_gorge;

// Lantern's dark: the page's tiers in other inks. Below `dark` k0, to `light` k1,
// above k2, joined by the page's hatched seams.
vec3 look_tiers(float tone, float hatch, vec3 k0, vec3 k1, vec3 k2, float dark, float light, float seam) {
	float a = step(hatch, (tone - (dark - seam * 0.5)) / seam);
	float b = step(hatch, (tone - (light - seam * 0.5)) / seam);
	return mix(mix(k0, k1, a), k2, b);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = 1.0 / VIEWPORT_SIZE;
	float res = VIEWPORT_SIZE.y / 1080.0;
	float aspect = VIEWPORT_SIZE.x / VIEWPORT_SIZE.y;
	vec2 auv = uv * vec2(aspect, 1.0);
	float t = boil_rate > 0.0 ? floor(TIME * boil_rate) * 1.37 : 0.0;
	float raw = texture(depth_texture, uv).x;
	bool is_sky = raw < 0.000001;
	vec4 view = INV_PROJECTION_MATRIX * vec4(uv * 2.0 - 1.0, raw, 1.0);

	// Page noise is pinned to the world, not the screen: the camera's travel along its own
	// right/up axes (page_scroll) scrolls every procedural pattern with the town.
	// A screen-fixed pattern that the town slides under reads as motion sickness.
	// Summed travel, not the camera's absolute position: that anchored the patterns at the
	// world origin, so every swarm zoom slid them across the street, hundreds of pixels
	// once Endless has walked far from the origin.
	vec2 scroll = page_scroll / vec2(aspect, 1.0);
	vec2 suv = uv + scroll;
	vec2 asuv = suv * vec2(aspect, 1.0);

	// Hand-drawn wobble on the line lookup, and pen pressure varying along strokes.
	vec2 pen = vec2(texture(paper_texture, asuv * 0.18 + t).r,
	                texture(paper_texture, asuv * 0.18 + t + 0.37).r);
	vec2 wuv = uv + (pen - 0.55) * wobble_amount * px * res;
	float pressure = 0.82 + 0.33 * pen.x;
	float bleed = 1.0 + decay * 0.6;

	vec3 scene = texture(screen_texture, uv).rgb;

	vec3 e = ink_edges(wuv, px * contour_width * res * pressure * bleed,
			px * 0.52 * crease_width * res * bleed, INV_PROJECTION_MATRIX);
	float breaks = ink_noise((wuv + scroll) * VIEWPORT_SIZE * 0.15 / res);
	float grain_line = mix(0.24, 1.0, smoothstep(0.15, 0.28, breaks));
	float ink = clamp(max(e.x, e.y * 0.90) * grain_line, 0.0, 1.0) * line_strength;
	if (is_sky) {
		ink = 0.0;
	}

	float pool = smoothstep(0.13, 0.42, e.z);
	vec3 color = scene * (1.0 - pool * (0.17 + 0.10 * pressure));

	// ---- paper over everything
	vec2 pp = asuv * paper_scale;
	vec3 world = (INV_VIEW_MATRIX * vec4(view.xyz / view.w, 1.0)).xyz;
	vec2 paper_uv = is_sky ? auv : world.xz / 4.9;
	float tooth = texture(paper_texture, paper_uv).r - 0.55;
	float stain = texture(paper_texture, paper_uv * 0.24 + 0.37).r - 0.55;
	float v = max(scene.r, max(scene.g, scene.b));
	float chroma = v - min(scene.r, min(scene.g, scene.b));
	float pigment = (1.0 - v + chroma) * min(tooth, 0.0);
	// The paper tooth is subordinate to the metre-scale wash.
	color *= exp2(tooth * 0.32 * paper_grain + pigment * 0.05 + stain * paper_mottle * 0.24);
	// Warm high-value, low-chroma stone and plaster with a thin ochre wash.
	float limestone = smoothstep(0.65, 0.90, v) * (1.0 - smoothstep(0.20, 0.43, chroma));
	color *= mix(vec3(1.0), vec3(0.95, 0.78, 0.61), limestone);
	color = mix(ink_color.rgb, color * vec3(1.01, 1.012, 1.005), smoothstep(0.0, 0.095, v));

	vec3 pre_decay = color;
	// ---- Decay: the page ages
	if (decay > 0.001) {
		float l = dot(color, vec3(0.299, 0.587, 0.114));
		vec3 sepia = decay_brown.rgb * (l * 1.6);
		color = mix(color, sepia, decay * 0.38);
		color *= mix(vec3(1.0), decay_brown.rgb * 1.35, decay * 0.28);
		float fox = smoothstep(0.66 - decay * 0.12, 0.72 - decay * 0.12, ink_fbm(pp * 3.1 + vec2(17.0, 2.0)));
		float stain = smoothstep(0.55 - decay * 0.15, 0.75, ink_fbm(pp * 0.9 + vec2(3.0, 7.0)));
		color *= 1.0 - fox * decay * 0.25;
		color = mix(color, color * decay_brown.rgb * 1.2, stain * decay * 0.3);
	}
	if (plague_stain > 0.001) {
		vec2 c = abs(uv - 0.5) * 2.0;
		float edge = max(c.x, c.y) + (ink_fbm(asuv * 2.3 + vec2(31.0, 17.0)) - 0.5) * 0.3;
		float wash = smoothstep(1.0 - plague_stain * 0.35, 1.08 - plague_stain * 0.35, edge);
		color = mix(color, color * decay_brown.rgb * 1.1, wash * 0.6);
	}

	// ---- ink
	// Preserve fine brown strokes in shaded fills, reserve dense ink for a drop to ground.
	float density = max(color.r, max(color.g, color.b));
	color += vec3(0.075, 0.050, 0.034) * (1.0 - smoothstep(0.0, 0.24, density));
	vec3 nib = mix(vec3(0.089, 0.056, 0.035), ink_color.rgb, smoothstep(2.0, 4.0, e.z) * smoothstep(1.09, 1.18, pressure));


	// Burnt, darker page edges like the concept sheets.
	vec2 cuv = (uv - 0.5) * vec2(1.0, 1.0);
	float edge_d = max(abs(cuv.x), abs(cuv.y)) * 2.0;
	float burn = smoothstep(0.44, 0.97, edge_d + (stain) * 0.12);
	color = mix(color, color * decay_brown.rgb, burn * (edge_burn + decay * 0.4));

	// Keep nib pressure independent of the tinted page margins.
	// Dry pigment remains warm even where the paper margin is scorched.
	color = max(color, vec3(0.079, 0.043, 0.025) * (1.0 - decay));
	color = mix(color, nib, ink);
	color = mix(ink_color.rgb, color, smoothstep(0.006, 0.014, v));

	// ---- four inks: tone tiers joined by world-pinned diagonal hatching
	if (palette_mix > 0.001 || pal_keys > 0.5) {
		// Tone from the page before Decay and its burnt margin (a screen-fixed edge cutting the
		// paper's mottling into tiers would crawl), then a smooth vignette and the ink.
		// Decay's browning would sink every tier at once, so it only deepens the shade a little.
		float lum = dot(pre_decay, vec3(0.299, 0.587, 0.114));
		float tone = pow(clamp(lum, 0.0, 1.0), pal_gamma);
		tone = tone * (1.0 - ink) - burn * pal_edge - decay * 0.10;
		// The hatch steps in whole pixels: a hard 1-px stroke at a fractional offset blinks
		// on and off across whole fields as the camera moves by sub-pixel amounts. The
		// quarter pixel keeps samples off the stroke edge, so the dither holds its tone.
		vec2 hp = (FRAGCOORD.xy + 0.25 + round(scroll * VIEWPORT_SIZE)) / res;
		float hatch = fract((hp.x + hp.y) / 5.0);
		float warm_lit = 0.0;
		float warm_on = 0.0;
		if (warm_at.w > 0.001 && !is_sky) {
			float wd = length(world.xz - warm_at.xy) + (ink_noise(world.xz * 0.27) - 0.5) * 3.0 + (ink_noise(world.xz * 1.1) - 0.5) * 0.8;
			warm_lit = warm_at.w * (1.0 - smoothstep(warm_at.z * 0.55, warm_at.z, wd));
		}
		float glow = 0.0;
		if (glow_at.w > 0.001 && !is_sky) {
			// Light that lifts what it falls on: shade a tier toward the paper, never the
			// lines, which are darker than any shade.
			// Carry the irregular edge with the lamp. Moving over new paper
			// must not generate a different shape at every step.
			vec2 local = world.xz - glow_at.xy;
			float gd = length(local) + (ink_noise(local * 0.55) - 0.5) * 0.85;
			glow = glow_at.w * (1.0 - smoothstep(glow_at.z * 0.35, glow_at.z, gd));
			warm_lit = max(warm_lit, glow);
			tone += glow * 0.32 * smoothstep(0.12, 0.3, tone);
		}
		if (warm_lit > 0.0) {
			warm_on = step(hatch, (warm_lit - 0.5) / 0.3 + 0.5);
		}
		// The Shire map stays cold. Print the wooden table and its objects in
		// the same bone and dark umber as the game, outside the playable sheet.
		if (scroll_edges.x > 0.0 && !is_sky && any(greaterThan(abs(world.xz), scroll_edges))) {
			warm_on = 1.0;
		}
		// The torches' pools: whole inside, hatched out at the edge, fading up the walls.
		float torch_on = 0.0;
		if (torches_n > 0 && !is_sky) {
			float tk = 0.0;
			// A cut edge, not a drawn circle; up a wall the pool thins out.
			float wob = (ink_noise(world.xz * 0.9) - 0.5) * 1.1 + max(world.y - 2.2, 0.0) * 0.55;
			for (int i = 0; i < min(torches_n, 8); i++) {
				vec4 f = torches_at[i];
				float d = length(world.xz - f.xy) + wob;
				tk = max(tk, f.w * clamp((f.z - d) / (f.z * 0.3), 0.0, 1.0));
			}
			// Whole, then two rings of the page's hatching, a third and two thirds cut.
			torch_on = floor(tk * 3.0) / 3.0 > hatch ? 1.0 : 0.0;
		}
		float to_fourth = step(hatch, (tone - (pal_dark - pal_seam * 0.5)) / pal_seam);
		float to_cream = step(hatch, (tone - (pal_light - pal_seam * 0.5)) / pal_seam);
		vec3 inked = mix(pal_black.rgb, mix(pal_fourth.rgb, warm_fourth.rgb, warm_on), to_fourth);
		inked = mix(inked, mix(pal_cream.rgb, warm_cream.rgb, warm_on), to_cream);
		// Gorging: the night closes on the meal from the page's edge, in the page's own
		// hatching that thickens to solid black. Its edge is torn and is cut again a few
		// times a second; the lantern's pool draws in with it. Nothing near the middle.
		float gorge = clamp(endless_gorge.x, 0.0, 1.2);
		float shut = 0.0;
		if (gorge > 0.001) {
			// Ordinary meals hold one grain and pull in only the margins.
			float frame = max(0.0, endless_gorge.y);
			vec2 seed = vec2(frame * 3.71, frame * 1.37);
			float torn = (ink_fbm(auv * 2.2 + seed) - 0.5) * 0.34 + (ink_noise(auv * 11.0 + seed * 1.9) - 0.5) * 0.08;
			float deep = smoothstep(1.48 - 0.78 * gorge, 1.80 - 0.72 * gorge, length((uv - 0.5) * 2.0) + torn);
			if (endless_gorge.y < 0.0) {
				// A rounded iris with a fine lip at all four edges. Hold the
				// hatch still, leaving the central play area untouched.
				vec2 rim = abs(uv * 2.0 - 1.0);
				float iris = mix(length(rim), max(rim.x, rim.y), 0.50);
				deep = 0.76 * smoothstep(1.0 - gorge * 0.42, 1.075, iris + torn * 0.64)
					* smoothstep(0.0, 0.31, gorge);
			}
			shut = step(hatch + 0.001, deep * 1.06);
		}
		if (ink_look > 0.5) {
			// Lantern: today's page in a pool of light round the Lead Rat, the night
			// beyond it, where the lines are cut in grey so shapes still read. The pool
			// is measured on the screen, so it keeps its share at every zoom. Red and
			// the enemy's ink are laid on after it and never dim.
			vec2 lead_uv = vec2(0.5);
			if (endless_lantern_at.x < 1.0e5) {
				vec4 lead = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(endless_lantern_at, 1.0));
				lead_uv = lead.w > 0.0 ? lead.xy / lead.w * 0.5 + 0.5 : vec2(0.5);
			}
			float lit = 1.0 - smoothstep(0.30 - 0.06 * gorge, 0.70 - 0.16 * gorge, length((uv - lead_uv) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0)));
			if (endless_ring.w > 0.001) {
				// Sealed: the light is the ring on the ground and all that stands in it
				// (what stands high is let off by its height, so the Archangel over it is lit).
				float out_m = length(world.xz - endless_ring.xy) - endless_ring.z - max(world.y, 0.0) * 0.9;
				// Torn, never a true circle.
				out_m += (ink_noise(world.xz * 0.31) - 0.5) * 2.2 + (ink_noise(world.xz * 1.3) - 0.5) * 0.5;
				float ring_lit = 1.0 - smoothstep(-0.5, 0.35, out_m);
				lit = mix(lit, is_sky ? lit : ring_lit, endless_ring.w);
			}
			vec3 dark = look_tiers(tone * 0.55, hatch, pal_black.rgb,
					pal_shade.rgb, pal_fourth.rgb, 0.10, 0.42, 0.10);
			dark = mix(dark, pal_fourth.rgb, step(0.4, ink));
			inked = mix(dark, inked, is_sky ? 1.0 : max(max(lit, warm_lit), torch_on));
		}
		if (torch_on > 0.0) {
			// The street's own hue at the print's tone (so the black stays black and the
			// tiers stay where they are), a share of it over the print, warmed orange.
			vec3 lw = vec3(0.2126, 0.7152, 0.0722);
			vec3 own = min(scene / max(dot(scene, lw), 0.025) * dot(inked, lw), vec3(1.0));
			inked = mix(inked, mix(inked, own, torch_share) * torch_warm.rgb, torch_on);
		}
		float redness = color.r - max(color.g, color.b);
		float is_red = step(pal_red_cut, redness) * step(0.22, color.r) * step(max(color.g, color.b), color.r * 0.42);
		// The Lead Rat's light going warm at its edge: our red hatched on the paper,
		// thickest partway out, none at the rat nor at its reach.
		float fringe = 0.24 * sin(3.14159 * clamp((0.85 - glow) / 0.75, 0.0, 1.0)) * step(0.02, glow);
		if (!is_sky) {
			for (int i = 0; i < min(fires_n, 12); i++) {
				vec4 f = fires_at[i];
				// It pools on the ground in front of the fire, hardly up into its flames.
				vec2 fo = world.xz - f.xy;
				fo.y *= fo.y < 0.0 ? 5.0 : 1.0;
				float fd = length(fo) + (ink_noise(world.xz * 0.9 + f.xy) - 0.5) * 1.2;
				float fk = f.w * (1.0 - smoothstep(0.0, f.z, fd));
				fringe = max(fringe, 0.34 * fk);
			}
		}
		is_red = max(is_red, step(hatch, fringe) * to_cream * step(ink, 0.3));
		inked = mix(inked, pal_red.rgb, is_red);
		// The key has next to no red in it, which nothing else in the street has. Read from the
		// street itself: paper and Decay would warm it. Contours still cut through.
		float cool = max(scene.g, scene.b);
		float is_enemy = step(0.035, cool) * step(scene.r, cool * 0.13) * step(scene.b * 0.8, scene.g) * step(ink, 0.5);
		inked = mix(inked, pal_enemy.rgb, is_enemy);
		if (early_chroma < 0.999) {
			// Same luminance, toward the paper's hue: the tone tiers the drain cuts are unmoved.
			vec3 lum_w = vec3(0.2126, 0.7152, 0.0722);
			vec3 paper_hue = pal_cream.rgb / max(dot(pal_cream.rgb, lum_w), 0.001);
			vec3 faded = min(paper_hue * dot(color, lum_w), vec3(1.0));
			color = mix(faded, color, early_chroma);
		}
		// Lantern prints every pixel in its inks from the first second; today's page drains
		// into its inks over the run.
		color = mix(color, inked, max(ink_look > 0.5 ? 1.0 : palette_mix, max(is_red, is_enemy) * pal_keys));
		// The keys print over the closing night as over lantern's.
		color = mix(color, pal_black.rgb, shut * (1.0 - max(is_red, is_enemy)));
	}

	ALBEDO = mix(scene, color, effect_mix);
}
