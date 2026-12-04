// The health mark's second print: ink and red change places, bone stays.
shader_type canvas_item;

uniform bool swapped = false;

// source_color: the page is drawn in linear light.
uniform vec3 ink : source_color = vec3(0.098, 0.082, 0.071);
uniform vec3 bone : source_color = vec3(1.0, 0.945, 0.812);
uniform vec3 red : source_color = vec3(0.596, 0.161, 0.122);

void fragment() {
	if (swapped) {
		vec3 k = inverse(mat3(ink, bone, red)) * COLOR.rgb;
		COLOR.rgb = clamp(mat3(red, bone, ink) * k, 0.0, 1.0);
	}
}