// The health mark's second print: ink and red change places, bone stays.
shader_type canvas_item;

uniform bool swapped = false;

uniform vec3 ink : source_color = vec3(0.098, 0.082, 0.071);
uniform vec3 bone : source_color = vec3(1.0, 0.945, 0.812);
uniform vec3 red : source_color = vec3(0.596, 0.161, 0.122);

void fragment() {
	if (swapped) {
		// How much bone and how much red there is in the ink, the nearest there can be.
		vec3 u = bone - ink;
		vec3 v = red - ink;
		vec3 w = COLOR.rgb - ink;
		float uu = dot(u, u);
		float uv = dot(u, v);
		float vv = dot(v, v);
		float det = uu * vv - uv * uv;
		float b = clamp((dot(w, u) * vv - dot(w, v) * uv) / det, 0.0, 1.0);
		float r = clamp((dot(w, v) * uu - dot(w, u) * uv) / det, 0.0, 1.0 - b);
		COLOR.rgb = red + b * (bone - red) + r * (ink - red);
	}
}