shader_type spatial;
// The Colony's line round its crows (scripts/style/colony_line.gd), cut as the Lead
// Rat's is (lead_outline.gdshader): the drawing pushed a few page pixels one way, six
// times round, and printed only outside the place colony_mask.gdshader kept. Unlike
// the Lead Rat's it is depth-tested, so a roof or a body in front of the bird hides it.
render_mode unshaded, fog_disabled, depth_draw_never, cull_disabled, shadows_disabled;
stencil_mode read, compare_not_equal, 8;

uniform vec4 tint : source_color = vec4(0.6, 0.16, 0.12, 1.0);
uniform vec2 way = vec2(1.0, 0.0);
// Pixels on a 1080-line page, as many more on a taller one.
uniform float width = 2.2;
// Where the bird opens round the Lead Rat (ink_titan), its line is not printed either.
global uniform vec3 endless_lead_at;
uniform float window_radius = 2.4;
global uniform float wind_motion;

void vertex() {
	float beat = wind_motion < 0.5 ? 0.0 : floor(TIME * 4.0);
	float cut = sin(dot(VERTEX.xz, vec2(15.7, 18.1)) + beat);
	vec4 at = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	at.xy += way * width * (1.0 + 0.12 * cut)
			* 2.0 / 1080.0 * vec2(VIEWPORT_SIZE.y / VIEWPORT_SIZE.x, 1.0) * at.w;
	POSITION = at;
}

void fragment() {
	vec3 eye = (VIEW_MATRIX * vec4(endless_lead_at, 1.0)).xyz;
	if (VERTEX.z > eye.z + 0.35 && length(VERTEX.xy - eye.xy) < window_radius) {
		discard;
	}
	ALBEDO = tint.rgb;
	ALPHA = 1.0;
}
