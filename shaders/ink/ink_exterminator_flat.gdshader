shader_type spatial;
// An Exterminator's cuts: a titan's that keeps its place, so that warnings and marks are
// printed under it (vfx_area, church/light); the rim is no thinner from far off.
render_mode unshaded, cull_disabled, shadows_disabled;
stencil_mode write, 2;
#define FOE
#include "res://shaders/ink/ink_titan.gdshaderinc"
