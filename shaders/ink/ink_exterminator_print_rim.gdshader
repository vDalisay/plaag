shader_type spatial;
// An Exterminator from far off, printed once more over the finished page.
render_mode unshaded, cull_front, shadows_disabled, depth_draw_never, fog_disabled;
#define PRINTED
#define RIM
#define RIM_PIXELS
#define FOE
#include "res://shaders/ink/ink_titan.gdshaderinc"
