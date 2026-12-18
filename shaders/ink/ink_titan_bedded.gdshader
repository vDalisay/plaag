shader_type spatial;
// The siege stone's body (trebuchet_meshes.gd boulder): a titan's, its sunk half brought up
// under the face of its pit in depth (BEDDED), with its rim (ink_titan_bedded_rim).
render_mode ambient_light_disabled, cull_disabled, diffuse_lambert, specular_schlick_ggx;
#define BEDDED
#include "res://shaders/ink/ink_titan.gdshaderinc"
