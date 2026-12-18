shader_type spatial;
// The siege stone's rim (trebuchet_meshes.gd boulder): a titan's, no thinner on the page from
// far off (RIM_PIXELS), and bedded with the stone in its pit (BEDDED), so that its bone shows
// all round and parts the black stone from the black pit.
render_mode unshaded, cull_front, shadows_disabled;
#define RIM
#define RIM_PIXELS
#define BEDDED
#include "res://shaders/ink/ink_titan.gdshaderinc"
