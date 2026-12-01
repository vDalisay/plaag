shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://shaders/ink/wind.gdshaderinc"
uniform vec4 paper : source_color = vec4(.77,.64,.44,1.);
uniform vec4 ink : source_color = vec4(.29,.22,.15,1.);
void vertex() {
    vec2 anchor = MODEL_MATRIX[3].xz;
    float t = wind_pose(anchor);
    float start = floor((t+float(INSTANCE_ID)*2.1)/8.)*8.-float(INSTANCE_ID)*2.1;
    float age = t-start;
    float gust = wind_field(anchor,start);
    float lift = sin(clamp(age/3.5,0.,1.)*PI);
    VERTEX *= step(.95,gust)*step(age,3.5)*smoothstep(0.,.15,lift);
    VERTEX.y *= mix(1.,cos(age*6.),wind_motion);
    VERTEX.z += VERTEX.y*.8;
    VERTEX.xz += wind_direction*age*gust*1.6*wind_motion;
    VERTEX.y += lift*(.45+.15*sin(age*5.))*wind_motion;
}
void fragment() {
    float edge = abs(UV.y-.5)+abs(UV.x-.5)*.60;
    if(edge>.49) discard;
    ALBEDO = mix(paper.rgb,ink.rgb,smoothstep(.28,.42,edge));
}
