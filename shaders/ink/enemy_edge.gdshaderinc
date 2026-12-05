// The enemy's edge (scripts/style/enemy_edge.gd): a thin cut line in the enemy's ink
// round a black enemy, printed over the finished page so that the page's own contour,
// drawn inside the silhouette, never fills it. The figure's hull, both sides of it,
// pushed out by whole page pixels at every view height (the drawings are open shells
// as often as closed ones); the stencil keeps it off the figure itself, so it never runs
// round a part inside the silhouette. It stands outside the figure's own rim
// (ink_titan's RIM pass, the same metres and least pixels).

uniform vec4 edge_ink : source_color = vec4(0.16, 0.66, 0.60, 1.0);
// Pixels on a 1080-line page, as many more on a taller one.
uniform float width = 2.0;
// The figure's outermost rim, as its RIM pass has it.
uniform float rim_width = 0.0;
uniform float rim_pixels = 0.0;
// Metres the drawing is brought towards the page, as its body is (ink_titan's lift).
uniform float lift = 0.0;
// Where a figure opens round the Lead Rat (ink_titan), its edge is not printed.
global uniform vec3 endless_lead_at;
uniform float window_radius = 2.4;
// 0 on a figure that lies dead: it no longer fights.
// Fixed indices: the figure's own ink (ink_titan.gdshaderinc) shares lift_scale, and an instance
// takes one index per name across its materials.
instance uniform float edged : instance_index(0) = 1.0;
instance uniform float lift_scale : instance_index(1) = 1.0;

void vertex() {
	float size = length(MODEL_MATRIX[1].xyz);
	vec3 axes = vec3(length(MODEL_MATRIX[0].xyz), size, length(MODEL_MATRIX[2].xyz));
	float rim = max(rim_width, rim_pixels * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * 1080.0));
	VERTEX += NORMAL * rim * (0.55 + 0.45 * min(size, axes.z)) / axes;
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	view.z += lift * lift_scale;
	vec4 at = PROJECTION_MATRIX * view;
	// Outwards on the screen, found by projecting a step along the normal, so that the
	// projection's own flips need not be known.
	vec4 tip = PROJECTION_MATRIX * vec4(view.xyz + normalize(MODELVIEW_NORMAL_MATRIX * NORMAL) * 0.05, 1.0);
	vec2 outwards = (tip.xy / tip.w - at.xy / at.w) * VIEWPORT_SIZE * 0.5;
	float across = length(outwards);
	outwards = across > 0.00001 ? outwards / across : vec2(0.0);
	at.xy += outwards * width * VIEWPORT_SIZE.y / 1080.0 * 2.0 / VIEWPORT_SIZE * at.w;
	POSITION = at;
}

void fragment() {
	if (edged < 0.5) {
		discard;
	}
	vec3 eye = (VIEW_MATRIX * vec4(endless_lead_at, 1.0)).xyz;
	if (VERTEX.z > eye.z + 0.35 && length(VERTEX.xy - eye.xy) < window_radius) {
		discard;
	}
	ALBEDO = edge_ink.rgb;
	ALPHA = 1.0;
}
