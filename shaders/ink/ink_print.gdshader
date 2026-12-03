// Cut marks laid over the finished page, as the printed areas are (shaders/
// vfx_area.gdshader): warnings the calamities cut for themselves.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shaders/ink/ink_lib.gdshaderinc"

void vertex() {
	COLOR.rgb = ink_srgb_to_linear(COLOR.rgb);
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ALPHA = 1.0;
}
