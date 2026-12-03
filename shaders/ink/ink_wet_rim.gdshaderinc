// The bone rim of whoever stands in the black water. Nobody else has one: what is
// not in a pool is folded up into one point.
uniform vec4 bone : source_color = vec4(0.957, 0.902, 0.765, 1.0);
uniform vec4 pools[28];
uniform int pool_count = 0;
uniform vec3 dry[2];
uniform float width = 0.15;

bool wet_at(vec2 p) {
	if (distance(p, dry[0].xy) < dry[0].z || distance(p, dry[1].xy) < dry[1].z) {
		return false;
	}
	for (int i = 0; i < pool_count; i++) {
		if (distance(p, pools[i].xy) < pools[i].z + 0.4) {
			return true;
		}
	}
	return false;
}

vec4 wet_hull(vec4 view, vec3 n) {
	view.xy += normalize(n.xy + vec2(1e-4)) * width;
	view.z -= 0.10;
	return view;
}

void fragment() {
	ALBEDO = bone.rgb;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
