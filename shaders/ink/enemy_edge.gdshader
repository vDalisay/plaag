shader_type spatial;
// The enemy's edge round a figure cut in the Exterminators' inks (Elites, Exterminators,
// their hounds), which keep their place in stencil 2.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
stencil_mode read, compare_not_equal, 2;
#include "res://shaders/ink/enemy_edge.gdshaderinc"
