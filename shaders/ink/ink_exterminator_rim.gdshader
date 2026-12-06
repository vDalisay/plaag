shader_type spatial;
// An Exterminator's rim: a titan's that keeps its place, so that warnings and marks are
// printed under it (vfx_area, church/light); the rim is no thinner from far off.
render_mode unshaded, cull_front, shadows_disabled;
stencil_mode write, 2;
#define RIM
#define RIM_PIXELS
#define FOE
#include "res://shaders/ink/ink_titan.gdshaderinc"
