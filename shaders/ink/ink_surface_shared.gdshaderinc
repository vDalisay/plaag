#include "res://shaders/ink/ink_lib.gdshaderinc"

uniform sampler2D wash_texture : repeat_enable, filter_linear_mipmap;

group_uniforms Colour;
uniform vec4 albedo_color : source_color = vec4(0.937, 0.890, 0.784, 1.0);
uniform sampler2D albedo_texture : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float drawing_bias = 0.0;
uniform bool street_dust = true;
uniform bool uv_edge_ink = false;
uniform bool use_vertex_color = false;
uniform bool vertex_color_is_srgb = true;
// Watercolour unevenness of the flat fill.
uniform float mottle : hint_range(0.0, 0.5) = 0.09;
uniform float glow : hint_range(0.0, 8.0) = 0.0;
// Line-art textures (white paper, grey strokes): how far their strokes are drawn
// in true ink instead of a grey multiply. Off for ordinary colour textures.
uniform float line_ink : hint_range(0.0, 1.0) = 0.0;

group_uniforms World_Lines;
// Tileable line art laid in world space (triplanar), for ground and kit pieces without UVs.
uniform bool world_lines = false;
uniform sampler2D world_line_texture : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float world_line_scale = 1.0;
uniform float world_line_strength : hint_range(0.0, 1.0) = 1.0;

group_uniforms Shading;
uniform vec4 ink_color : source_color = vec4(0.165, 0.129, 0.106, 1.0);
// Brightness of the shaded side before hatching (1 = no tone change, only lines).
uniform float shade_tone : hint_range(0.3, 1.0) = 0.84;
uniform float hatch_strength : hint_range(0.0, 1.0) = 0.9;
// Line spacing and width in metres (about 42 px per metre at 1080p).
uniform float hatch_spacing = 0.094;
uniform bool ink_hole = false;
uniform bool roof_hatch = false;
uniform float roof_front_wash = 1.18;
uniform float roof_shadow_wash = 0.455;
// Direction of the hatch strokes on the ground plane (radians).
uniform float hatch_angle = 0.785;
// Characters hatch in object space so the strokes travel with them.
uniform bool hatch_local = false;
// How far round the form the light reaches before the shade side starts.
uniform float form_offset : hint_range(-0.5, 0.5) = 0.0;
uniform float point_light_gain : hint_range(0.0, 4.0) = 1.0;
// Sparse single hatching on faces turning from the sun (the sheets' mid-tones).
uniform float mid_hatch : hint_range(0.0, 1.0) = 0.55;

group_uniforms Ground_Marks;
// Short scattered pen strokes and specks on bare ground (world space), as the
// sheets draw dirt: the share of 1 m cells that carry one.
uniform float ground_marks : hint_range(0.0, 1.0) = 0.0;

group_uniforms Plague;
// Infection: dark ink blotches spreading over the surface (0 = clean, 1 = covered).
uniform float plague : hint_range(0.0, 1.0) = 0.0;
uniform float plague_scale = 2.6;
uniform float plague_seed = 0.0;

// The street's value ladder (scripts/style/look.gd): 0 today, 1 quiet, 2 night, 3 dusk.
global uniform float ink_look;
// 1 in quiet2 and night2 (look.gd): the street's and the foes' cuts kept.
global uniform float ink_look_detail;

// A trial look's street: no colour of its own (red and the enemy's ink are meanings,
// never an awning's or a roof's), its tone squeezed into the look's range of display
// values. kind 0 a house or a prop, 1 the ground, 2 a townsperson.
vec3 look_street(vec3 col, int kind) {
	float v = pow(clamp(dot(col, vec3(0.2126, 0.7152, 0.0722)), 0.0, 1.0), 0.4545);
	vec2 r;
	if (ink_look < 1.5) {
		r = kind == 1 ? vec2(0.80, 0.97) : kind == 2 ? vec2(0.40, 0.96) : vec2(0.74, 0.98);
		if (kind == 0 && ink_look_detail > 0.5) {
			// quiet2: a house or prop keeps its cuts. What is dark in it (planks,
			// timbers, windows) falls to the pale grey or black; the rest stays near white.
			r = vec2(0.15, 0.98);
			v = smoothstep(0.10, 0.45, v);
		}
	} else if (ink_look < 2.5) {
		r = kind == 1 ? vec2(0.19, 0.23) : kind == 2 ? vec2(0.30, 0.62) : vec2(0.20, 0.42);
		if (kind == 0 && ink_look_detail > 0.5) {
			// night2: cut the other way, as on a white-line block. The house or prop
			// sits in the street's near-black ink; what is dark in it is cut in a low grey.
			r = vec2(0.50, 0.22);
			v = smoothstep(0.10, 0.45, v);
		}
	} else {
		r = kind == 1 ? vec2(0.49, 0.55) : kind == 2 ? vec2(0.30, 0.74) : vec2(0.36, 0.62);
	}
	return ink_srgb_to_linear(vec3(mix(r.x, r.y, v))) * vec3(1.02, 1.0, 0.97);
}

// How much of the hatching a trial look keeps. A stroke that only half darkens lands
// on a seam of the page's tiers and breaks into specks, so quiet keeps 0.6: whole
// strokes in its pale grey.
float look_lines() {
	return (ink_look < 0.5 || ink_look > 3.5) ? 1.0 : ink_look < 1.5 ? (ink_look_detail > 0.5 ? 1.0 : 0.6) : ink_look < 2.5 ? 1.0 : 0.6;
}

// night2's strokes on a house or prop: a low grey on its near-black, not black on black.
vec3 look_line_ink(vec3 ink, bool ground) {
#ifdef CROWD_SURFACE
	return ink;
#else
	return ink_look > 1.5 && ink_look < 2.5 && ink_look_detail > 0.5 && !ground ? ink_srgb_to_linear(vec3(0.50, 0.47, 0.43)) : ink;
#endif
}

varying vec3 v_world;
varying vec3 v_local;
varying vec3 local_normal;
varying float roof_back;
varying float pigment_value;
varying float sparse;
varying float v_hatch1;
varying float v_hatch2;
#ifdef CROWD_SURFACE
varying float crowd_plague;
varying float crowd_seed;
varying float crowd_textured;
// INSTANCE_CUSTOM.w: 1 for the two drawings after a hit lands, printed in paper (crowd.gd).
varying flat float crowd_flash;
#endif

void vertex() {
#ifdef WIND_SURFACE
    wind_deform(VERTEX, NORMAL, MODEL_MATRIX, UV, UV2);
#endif
#ifdef CROWD_SURFACE
	crowd_pose(VERTEX, NORMAL, VERTEX_ID, INSTANCE_CUSTOM);
	crowd_plague = INSTANCE_CUSTOM.y;
	crowd_seed = INSTANCE_CUSTOM.z;
	crowd_flash = INSTANCE_CUSTOM.w;
	crowd_textured = COLOR.a;
#endif
	local_normal = NORMAL;
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// Object space in metres (rigs and kit props carry scaled transforms), so
	// local hatching and plague blotches keep one size on every model.
	v_local = VERTEX * length(MODEL_MATRIX[1].xyz);
	if (use_vertex_color && vertex_color_is_srgb && !OUTPUT_IS_SRGB) {
		COLOR.rgb = ink_srgb_to_linear(COLOR.rgb);
	}
}

vec3 triplanar_lines(vec3 p, vec3 n) {
	vec3 w = pow(abs(n), vec3(4.0));
	w /= max(w.x + w.y + w.z, 1e-4);
	vec3 x = texture(world_line_texture, p.zy / world_line_scale).rgb;
	vec3 y = texture(world_line_texture, p.xz / world_line_scale).rgb;
	vec3 z = texture(world_line_texture, p.xy / world_line_scale).rgb;
	return x * w.x + y * w.y + z * w.z;
}

void fragment() {
#ifdef WIND_SURFACE
    vec3 face_normal = cross(dFdx(v_world), dFdy(v_world));
    vec3 folded = mat3(VIEW_MATRIX)*face_normal;
    // Cut foliage (5) keeps the light of its clump: no crease round every leaf.
    if (wind_kind != 3 && wind_kind != 5 && dot(folded,folded)>1e-12) {
        NORMAL = normalize(folded)*sign(dot(folded,NORMAL));
    }
#endif
	vec3 tex = texture(albedo_texture, UV, drawing_bias).rgb;
#ifdef CROWD_SURFACE
	tex = mix(vec3(1.0), tex, crowd_textured);
#endif
	// Lift the pigment before drawing texture strokes. Holes retain ink.
	vec3 fill = albedo_color.rgb;
	float value = max(fill.r, max(fill.g, fill.b));
	fill += vec3(0.082, 0.064, 0.052) * (1.0 - smoothstep(0.13, 0.42, value)) * smoothstep(0.024, 0.08, value);
	// Cream stone slabs take up ochre dust where they meet the street.
	float dust = (1.0 - smoothstep(0.06, 0.16, abs(v_world.y))) * smoothstep(0.81, 0.85, value);
	if (street_dust) fill *= mix(vec3(1.0), vec3(0.96, 0.79, 0.60), dust);
	roof_back = 0.0;
	if (roof_hatch) {
		// Wash the shadow-facing slope more heavily, including when both normals see sun.
		roof_back = 1.0 - smoothstep(-0.4, 0.4, (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).z);
		fill *= mix(roof_front_wash, roof_shadow_wash, roof_back);
	}
	vec3 col = fill * tex;
	if (line_ink > 0.001) {
		// Strokes drawn in the texture become pen ink over the flat swatch.
		float stroke = smoothstep(0.17, 0.63, 1.0 - min(tex.r, min(tex.g, tex.b)));
		col = mix(fill * mix(vec3(1.0), tex, 0.7), ink_color.rgb * 1.15, stroke * line_ink);
	}
	if (uv_edge_ink) {
		vec2 edge = min(UV, 1.0 - UV) / max(fwidth(UV), vec2(0.0001));
		float joint = 1.0 - smoothstep(0.15, 1.05, min(edge.x, edge.y));
		col = mix(fill, ink_color.rgb, joint * 0.88);
	}
	if (use_vertex_color) {
		col *= COLOR.rgb;
	}
	vec3 p = hatch_local ? v_local : v_world;
	if (world_lines) {
		vec3 wn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
		col *= mix(vec3(1.0), triplanar_lines(v_world, wn), world_line_strength);
	}
	// Watercolour unevenness: low-frequency, slight.
	vec3 marks = texture(wash_texture, (p.xz + vec2(p.y * 0.7, 0.0)) / 8.0).rgb;
	float m = marks.r;
	float face = dot(normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz), vec3(0.21, 0.47, 0.32));
	float object_wash = hatch_local ? ink_hash21(MODEL_MATRIX[3].xz) - 0.5 : 0.0;
	col *= 1.0 + ((m - 0.47) * 4.5 + object_wash + face - 0.47) * mottle;

	// Infection: ink blotches growing out of noise peaks as `plague` rises.
#ifdef CROWD_SURFACE
	float sick = crowd_plague;
	float sick_seed = crowd_seed;
#else
	float sick = plague;
	float sick_seed = plague_seed;
#endif
	if (sick > 0.001) {
		float n = ink_fbm(p.xz * plague_scale + vec2(p.y * plague_scale * 0.8, sick_seed * 17.0));
		float speck = ink_noise(p.xz * plague_scale * 6.0 + p.y * 9.0);
		float front = 1.0 - sick * 0.72;
		float blot = smoothstep(front, front + 0.05, n + speck * 0.08);
		float rim = smoothstep(front - 0.07, front, n) - blot;
		vec3 inkc = ink_color.rgb;
		col = mix(col, inkc * 1.25, blot * 0.92);
		col = mix(col, col * 0.62, clamp(rim, 0.0, 1.0) * 0.8);
	}
	if (ground_marks > 0.001) {
		float rim = 1.0 - smoothstep(0.0, 0.065, abs(m - 0.39));
		col *= 0.977 - 0.03 * rim;
		col = mix(col, ink_color.rgb * 1.3, marks.b * ground_marks * ((ink_look > 0.5 && ink_look < 3.5) && ink_look < 1.5 ? 0.35 : 1.0));
	}
	if ((ink_look > 0.5 && ink_look < 3.5)) {
#ifdef CROWD_SURFACE
		col = look_street(col, 2);
		if (COLOR.g > 0.1 && COLOR.r < 0.2 * max(COLOR.g, COLOR.b)) {
			// The Watch's cloth, cut in the enemy's key: grey, at the value a foe has
			// in this look (ink_titan's look_foe_ink), so it still reads as one.
			float foe_v = ink_look < 1.5 ? 0.30 : ink_look < 2.5 ? 0.56 : 0.92;
			col = ink_srgb_to_linear(vec3(foe_v)) * vec3(1.02, 1.0, 0.97);
		}
#else
		// What is cut in the enemy's ink here is a warning (a danger ring), and keeps it.
		vec3 key = albedo_color.rgb;
		if (!(key.g > 0.1 && key.r < 0.2 * max(key.g, key.b))) {
			col = look_street(col, ground_marks > 0.001 ? 1 : 0);
		}
#endif
	}
	if ((ink_look > 5.5 && ink_look < 9.5) || (ink_look > 10.5 && ink_look < 15.5)) {
		// Looks 6-9 keep today's values and lose only colour, as every trial look does:
		// red and the enemy's ink are meanings, never a roof's or a coat's. A danger
		// ring, cut in the key, keeps it.
		vec3 key6 = albedo_color.rgb;
		if (!(key6.g > 0.1 && key6.r < 0.2 * max(key6.g, key6.b))) {
			float y6 = dot(col, vec3(0.2126, 0.7152, 0.0722));
			col = vec3(y6);
#ifndef CROWD_SURFACE
			if (abs(ink_look - 7.0) < 0.5 && ground_marks <= 0.001) {
				// cold2: a house or prop lifted toward the paper, its dark cuts kept in
				// the grey ink; the darkest stops at that grey, so a dark tree crown
				// does not print as a black blot.
				float v7 = pow(clamp(y6, 0.0, 1.0), 0.4545);
				col = ink_srgb_to_linear(vec3(mix(0.34, 0.97, smoothstep(0.08, 0.50, v7))));
			}
#endif
		}
	}
	ALBEDO = ink_hole ? ink_color.rgb * 0.2 : col;
	// In the trial looks the street marks itself for the page (page.gdshader's `street`).
	ROUGHNESS = (ink_look > 0.5 && ink_look < 3.5) ? 0.5 : 1.0;
	SPECULAR = 0.0;
	EMISSION = col * glow;
#ifdef CROWD_SURFACE
	if (crowd_flash > 0.5) {
		ALBEDO = vec3(1.0);
		EMISSION = vec3(1.0);
	}
#endif

	// Hatch strokes, computed here (derivatives are valid) and read in light().
	vec2 dir = vec2(cos(hatch_angle), sin(hatch_angle));
	if (roof_hatch && length(local_normal.xz) > 0.1) {
		dir = normalize(vec2(-local_normal.z, local_normal.x) + local_normal.xz * 0.68);
	}
	float wob = (marks.g - 0.5) * hatch_spacing * 0.55;
	float d1 = dot(p.xz, dir) + p.y * (roof_hatch ? 0.07 : 0.62) + wob;
	float d2 = dot(p.xz, vec2(-dir.y, dir.x)) - p.y * (roof_hatch ? 0.07 : 0.62) + wob;
	float breakup = smoothstep(0.18, 0.62, marks.g);
	vec2 grad = vec2(dFdx(d1), dFdy(d1));
	float width = length(grad) * VIEWPORT_SIZE.y / 1080.0;
	pigment_value = max(fill.r, max(fill.g, fill.b));
	sparse = ink_lines(d1, hatch_spacing * 1.5, width);
	v_hatch1 = ink_lines(d1, hatch_spacing, width) * mix(0.55, 1.0, breakup);
	v_hatch2 = ink_lines(d2, hatch_spacing * 1.15, length(vec2(dFdx(d2), dFdy(d2))) * VIEWPORT_SIZE.y / 1080.0) * mix(0.4, 1.0, breakup);
}

void light() {
	vec3 lc = LIGHT_COLOR / PI;
	float ndl = dot(NORMAL, LIGHT);
	if (LIGHT_IS_DIRECTIONAL) {
		float form = smoothstep(-0.03 + form_offset, 0.10 + form_offset, ndl);
		float cast = smoothstep(0.35, 0.65, ATTENUATION);
		float lit = form * cast;
		float shade = 1.0 - lit;
		float tone_key = clamp(ndl, 0.0, 1.0) * cast * sqrt(pigment_value);
		float mid = (1.0 - smoothstep(0.24, 0.49, tone_key)) * mid_hatch;
		float deep = shade * (1.0 - smoothstep(0.12, 0.28, pigment_value));
		float lines = clamp(mix(sparse * mid, v_hatch1, shade) + v_hatch2 * deep, 0.0, 1.0) * hatch_strength;
		lines = max(lines, v_hatch1 * roof_back * 0.33) * look_lines();
	if (abs(ink_look - 7.0) < 0.5) {
		// cold2: whole strokes, not a stipple of half-strength ones.
		lines = smoothstep(0.30, 0.50, lines);
	}
		float tone = mix(shade_tone, 1.0, lit);
		DIFFUSE_LIGHT += lc * tone * (1.0 - lines);
		SPECULAR_LIGHT += lc * look_line_ink(ink_color.rgb, ground_marks > 0.001) * lines;
	} else {
		// Firelight in woodcut steps: a bright inner ring and a dim outer one,
		// the outer edge broken by the hatch strokes instead of a soft fade.
		float a = ATTENUATION * clamp(ndl * 0.6 + 0.4, 0.0, 1.0);
		float outer = step(0.07 + v_hatch1 * 0.08, a);
		float inner = step(0.36, a);
		DIFFUSE_LIGHT += lc * (outer * 0.4 + inner * 0.6) * point_light_gain;
	}
}
