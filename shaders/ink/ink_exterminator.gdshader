shader_type spatial;
// An Exterminator's body: a titan's that keeps its place, so that warnings and marks are
// printed under it (vfx_area, church/light); the rim is no thinner from far off.
render_mode ambient_light_disabled, cull_disabled, diffuse_lambert, specular_schlick_ggx;
stencil_mode write, 2;
#define FOE
#include "res://shaders/ink/ink_titan.gdshaderinc"
