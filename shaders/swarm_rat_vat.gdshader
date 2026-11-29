shader_type spatial;
render_mode specular_disabled;

uniform sampler2D run_offsets : filter_nearest, repeat_disable;
uniform float cycles_per_second = 2.25;

void vertex() {
    // The packed MultiMesh buffer carries display-space ink, sepia and wound colours.
    // Forward+ shades in linear space. Decode once per vertex before interpolation.
    if (!OUTPUT_IS_SRGB) {
        COLOR.rgb = mix(COLOR.rgb / 12.92, pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)),
                        greaterThan(COLOR.rgb, vec3(0.04045)));
    }
    float phase = fract(float(INSTANCE_ID) * 0.618033989);
    float frame = fract(TIME * cycles_per_second + phase) * 16.0;
    vec2 lookup = vec2(UV2.x, (floor(frame) + 0.5) / 16.0);
    vec2 next = vec2(UV2.x, (mod(floor(frame) + 1.0, 16.0) + 0.5) / 16.0);
    vec3 encoded = mix(textureLod(run_offsets, lookup, 0.0).rgb,
                       textureLod(run_offsets, next, 0.0).rgb, fract(frame));
    VERTEX += (encoded - 0.5) * 0.56;
}

void fragment() {
    ALBEDO = COLOR.rgb;
    ROUGHNESS = 1.0;
    SPECULAR = 0.0;
}

