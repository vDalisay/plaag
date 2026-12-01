shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
#include "res://shaders/ink/wind.gdshaderinc"
uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_disable;
varying float opacity;
void vertex() {
    vec4 origin = MODEL_MATRIX[3];
    float t = wind_pose(origin.xz);
    float age = clamp(t-INSTANCE_CUSTOM.x,0.,3.6);
    float life = clamp(age/3.6,0.,1.);
    // Integrate the wind over the puff's life so an easing gust leaves it downwind.
    float travel = 0.;
    for (int i=0; i<4; i++) {
        float sample_age = age*(float(i)+.5)/4.;
        travel += wind_field(origin.xz,INSTANCE_CUSTOM.x+sample_age)*sample_age;
    }
    float power = wind_field(origin.xz,t);
    float size = mix(.10,.32,1.-pow(1.-min(life*1.6,1.),2.))*INSTANCE_CUSTOM.y;
    vec2 drift = wind_direction * wind_motion * (travel*.12*age + VERTEX.y*.09*power*life);
    origin.xz += drift;
    origin.y += .85*min(age,3.6)*(1.-.225*life);
    MODELVIEW_MATRIX = mat4(vec4(size,0,0,0),vec4(0,size*.82,0,0),vec4(0,0,1,0),VIEW_MATRIX*origin);
    opacity = 1.-smoothstep(.46,1.,life);
    UV.x = (UV.x + float(INSTANCE_ID%3))/3.;
}
void fragment() {
    vec4 wisp = texture(atlas,UV);
    ALBEDO = wisp.rgb;
    ALPHA = wisp.a*opacity;
}
