shader_type spatial;
// The enemy's edge round a Prey that fights back (a cat, a dog, a rival rat), whose
// place enemy_mask.gdshader keeps in stencil 4 just before.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
stencil_mode read, compare_not_equal, 4;
#include "res://shaders/ink/enemy_edge.gdshaderinc"
