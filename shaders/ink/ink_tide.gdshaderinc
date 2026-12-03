// The same section is used by the block, the scurrying rats and the spray.
// xy are the carver's coordinates (the bottom of the print is at y = 1).
uniform vec4 crest[3]; // distance to the foot, breadth, gathered fraction, height
uniform vec3 fold[3]; // rise, overhang, fall
uniform vec3 origin;
uniform vec2 heading;
uniform vec3 lead_at;
uniform float beat;
uniform float lift;
uniform bool calm;
uniform sampler2D block : source_color, filter_linear_mipmap, repeat_disable;

vec3 section(vec2 xy, int k, mat4 view) {
	vec4 c = crest[k];
	vec3 fold_k = fold[k];
	vec3 foot = origin + vec3(heading.x, 0.0, heading.y) * c.x;
	vec3 p = (view * vec4(foot, 1.0)).xyz;
	float flip = heading.x < -0.02 ? -1.0 : 1.0;
	float y = 1.0 - xy.y;
	float rise = fold_k.x * (1.0 - fold_k.z);
	float breadth = 1.4 + 0.72 * c.y + 0.48 * c.w;
	float height = (1.45 * c.w + 0.18 * c.y) * (0.13 + 0.87 * rise);
	float x = (xy.x - 0.52) * breadth;
	// The foot bears the weight. The shoulder goes first and the lip folds last.
	x += y * c.w * (fold_k.y - 0.50) * 0.72;
	x += y * y * c.w * (calm ? 0.0 : 0.052 * sin(beat * 5.2 + xy.y * 5.0 + float(k)));
	float bank = -heading.y * 0.22;
	p.xy += vec2(flip * x, height * (y - 0.24 * rise) + x * bank + 0.23 * c.w * sin(xy.x * 3.14159));
	p.z += mix(4.2, lift, smoothstep(0.0, 0.6, y)) + y * 0.19;
	return p;
}

bool tide_window(vec3 p, mat4 view) {
	vec2 gap = p.xy - (view * vec4(lead_at, 1.0)).xy;
	return dot(gap, gap) < 1.5;
}

