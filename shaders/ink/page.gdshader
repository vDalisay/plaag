// Page pass for the concept-sheet look (docs/adr/0002). It runs on a full-screen quad under the
// camera and adds what materials cannot draw:
//   * a bold ink contour inside every silhouette (depth Laplacian, which suits the orthographic
//     camera because flat ground and walls give exactly zero) plus thinner crease lines from
//     normals, both with a slight hand-drawn wobble and pressure
//   * the paper: grain, fibres and faint mottling over everything, and burnt page edges
//   * Decay, the page ageing: browning, foxing and stains, ink bleed, colours fading toward sepia
//   * the gorge frenzy (an inked tunnel vignette)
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
// The street's value ladder (scripts/style/look.gd): 0 today, 1 quiet, 2 night, 3 dusk.
// The trial looks print the whole street in four tone tiers of their own, with no
// colour but our red and the enemy's ink.
global uniform float ink_look;
// 1 in quiet2 and night2 (look.gd): the street's and the foes' cuts kept.
global uniform float ink_look_detail;
// Where the Lead Rat is (ink_style.gd): lantern's pool of light.
global uniform vec3 endless_lead_at;

group_uniforms Frenzy;
uniform float gorge_vignette : hint_range(0.0, 1.0) = 0.0;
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

// Looks 6-9: today's tiers in other inks. Below `dark` k0, to `light` k1, above k2,
// joined by the page's hatched seams.
vec3 look_tiers(float tone, float hatch, vec3 k0, vec3 k1, vec3 k2, float dark, float light, float seam) {
	float a = step(hatch, (tone - (dark - seam * 0.5)) / seam);
	float b = step(hatch, (tone - (light - seam * 0.5)) / seam);
	return mix(mix(k0, k1, a), k2, b);
}

// A trial look's inks (ink_look 1-3) for a pixel of linear tone `lum` under the page's
// lines `ink`: four tiers joined by the same hatched seams as today's three.
vec3 look_inks(float lum, float ink, float burn, float hatch, float street, float built) {
	float base = pow(clamp(lum, 0.0, 1.0), pal_gamma) - burn * pal_edge - decay * 0.10;
	float tone = base * (1.0 - ink);
	vec3 i1;
	vec3 i2;
	vec3 i3;
	vec3 th;
	float seam;
	if (ink_look < 1.5) {
		// Quiet: the parchment calmed to near white; the grey, lighter than today's
		// fourth ink, is left to what fights.
		i1 = ink_srgb_to_linear(vec3(0.541, 0.506, 0.459));
		i2 = i1;
		i3 = ink_srgb_to_linear(vec3(0.945, 0.906, 0.808));
		th = vec3(0.24, 0.50, 0.62);
		seam = 0.12;
	} else if (ink_look < 2.5) {
		// Night: a street near black; grey and bone for what moves on it.
		i1 = ink_srgb_to_linear(vec3(0.153, 0.133, 0.118));
		i2 = pal_fourth.rgb;
		i3 = pal_cream.rgb;
		th = vec3(0.13, 0.36, 0.68);
		seam = 0.10;
	} else {
		// Dusk: a mid-grey street, black under it and bone over it.
		i1 = ink_srgb_to_linear(vec3(0.290, 0.263, 0.231));
		i2 = ink_srgb_to_linear(vec3(0.522, 0.486, 0.439));
		i3 = pal_cream.rgb;
		th = vec3(0.22, 0.40, 0.74);
		seam = 0.10;
	}
	float a = step(hatch, (tone - (th.x - seam * 0.5)) / seam);
	float b = step(hatch, (tone - (th.y - seam * 0.5)) / seam);
	float c = step(hatch, (tone - (th.z - seam * 0.5)) / seam);
	vec3 o = mix(mix(mix(pal_black.rgb, i1, a), i2, b), i3, c);
	if (ink_look > 1.5 && ink_look < 2.5) {
		// At night a line through a black figure is cut in bone, so the swarm and what
		// moves keep their edge on the black street; through anything paler, and
		// through the street itself (houses, props, townsfolk), it stays black.
		o = mix(o, i3, step(0.25, ink) * step(base, th.x + 0.05) * (1.0 - street));
		if (ink_look_detail > 0.5) {
			// night2: the street's own edges (eaves, walls, a prop's outline) cut in the
			// low grey, so a house reads as a building and not as a hole. Only on what is built:
			// the ground marks itself apart (town_ground.gdshader), so a figure's outline
			// over it stays black.
			o = mix(o, i2, step(0.4, ink) * built);
		}
	}
	return o;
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
	// Gorge frenzy: an inked tunnel closing in.
	if (gorge_vignette > 0.005) {
		float dist_c = length((uv - 0.5) * vec2(1.15, 1.0)) * 1.45;
		float gn = (ink_fbm(auv * 3.8 + vec2(TIME * 0.35, -TIME * 0.25)) - 0.5) * 0.22;
		float gm = smoothstep(0.56 - gorge_vignette * 0.30, 0.98 - gorge_vignette * 0.16, dist_c + gn);
		color = mix(color, ink_color.rgb, gm * clamp(gorge_vignette * 0.8, 0.0, 0.8));
	}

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
		float to_fourth = step(hatch, (tone - (pal_dark - pal_seam * 0.5)) / pal_seam);
		float to_cream = step(hatch, (tone - (pal_light - pal_seam * 0.5)) / pal_seam);
		vec3 inked = mix(pal_black.rgb, pal_fourth.rgb, to_fourth);
		inked = mix(inked, pal_cream.rgb, to_cream);
		if ((ink_look > 0.5 && ink_look < 3.5)) {
			// The street's surfaces mark themselves with a roughness of 0.5 in the trial
			// looks (ink_surface_shared, town_ground); figures keep 1.
			float rough = texture(normal_roughness_texture, uv).w;
			rough = (rough > 0.5 ? 1.0 - rough : rough) / (127.0 / 255.0);
			inked = look_inks(lum, ink, burn, hatch, is_sky ? 1.0 : step(rough, 0.75), is_sky ? 0.0 : step(0.375, rough) * step(rough, 0.75));
		}
		if (abs(ink_look - 6.0) < 0.5 || abs(ink_look - 7.0) < 0.5) {
			// cold, cold2: today's three inks moved to slate, so the paper is grey-blue and
			// not white; the black deeper, and its split from the paper cleaner (a higher
			// dark cut, a narrower seam).
			inked = look_tiers(tone, hatch, ink_srgb_to_linear(vec3(0.030, 0.036, 0.048)),
					ink_srgb_to_linear(vec3(0.41, 0.43, 0.46)), ink_srgb_to_linear(vec3(0.75, 0.77, 0.79)),
					pal_dark + 0.04, pal_light, pal_seam * 0.6);
		}
		if (abs(ink_look - 8.0) < 0.5) {
			// lantern: today's page in a pool of light round the Lead Rat, night beyond
			// it, where the lines are cut in grey so shapes still read.
			float pool = 1.0 - smoothstep(6.0, 15.0, distance(world.xz, endless_lead_at.xz));
			vec3 night8 = look_tiers(tone * 0.55, hatch, pal_black.rgb,
					ink_srgb_to_linear(vec3(0.153, 0.133, 0.118)), pal_fourth.rgb, 0.10, 0.42, 0.10);
			night8 = mix(night8, pal_fourth.rgb, step(0.4, ink));
			inked = mix(night8, inked, is_sky ? 1.0 : pool);
		}
		if (ink_look > 10.5 && ink_look < 15.5) {
			// lantern1-5: today's page on a ladder of papers in a slight yellow, their inks
			// set against the final palette pass's blue lift so the printed paper keeps
			// R >= G >= B (docs/work/look/page_rgb.py measures it). Lit like a vignette:
			// the play area round the swarm in full, falling off softly to the screen's
			// edges. A plain darkening, so every cut, mark and line keeps its contrast;
			// red and the enemy's ink are laid on after it and never dim.
			vec3 p11;
			vec3 g11;
			float s11;
			if (ink_look < 11.5) {
				p11 = vec3(0.996, 0.909, 0.729); g11 = vec3(0.502, 0.447, 0.337); s11 = 0.30;
			} else if (ink_look < 12.5) {
				p11 = vec3(0.983, 0.889, 0.679); g11 = vec3(0.494, 0.435, 0.313); s11 = 0.45;
			} else if (ink_look < 13.5) {
				p11 = vec3(0.945, 0.854, 0.658); g11 = vec3(0.477, 0.423, 0.312); s11 = 0.55;
			} else if (ink_look < 14.5) {
				p11 = vec3(0.911, 0.810, 0.593); g11 = vec3(0.460, 0.399, 0.278); s11 = 0.40;
			} else {
				p11 = vec3(0.834, 0.735, 0.524); g11 = vec3(0.421, 0.364, 0.252); s11 = 0.65;
			}
			inked = look_tiers(tone, hatch, ink_srgb_to_linear(vec3(0.050, 0.035, 0.012)),
					ink_srgb_to_linear(g11), ink_srgb_to_linear(p11), pal_dark, pal_light, pal_seam);
			float d11 = length((uv - 0.5) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0));
			inked *= 1.0 - s11 * smoothstep(0.55, 1.3, d11);
		}
		if (abs(ink_look - 9.0) < 0.5) {
			// hardsun: white paper and solid black, nothing between.
			inked = look_tiers(tone, hatch, pal_black.rgb, pal_black.rgb,
					ink_srgb_to_linear(vec3(0.95, 0.94, 0.91)), 0.0, 0.46, 0.06);
		}
		float redness = color.r - max(color.g, color.b);
		float is_red = step(pal_red_cut, redness) * step(0.22, color.r) * step(max(color.g, color.b), color.r * 0.42);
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
		// Every look but today (0) prints every pixel in its inks from the first second;
		// today's page drains into its inks over the run.
		float drained = ink_look > 0.5 ? 1.0 : palette_mix;
		color = mix(color, inked, max(drained, max(is_red, is_enemy) * pal_keys));
	}

	ALBEDO = mix(scene, color, effect_mix);
}
