// UV0 spans the entire pool. U follows the long side of a trough.
shader_type spatial;
render_mode unshaded, fog_disabled;
#include "res://shaders/ink/ink_lib.gdshaderinc"

uniform bool deep = false;
uniform float decay : hint_range(0., 1.) = 0.;
uniform float plague : hint_range(0., 1.) = 0.;
uniform float pose_rate = 12.;
uniform vec4 blue : source_color = vec4(.396,.44,.505,1.);
uniform vec4 shaft : source_color = vec4(.083,.077,.085,1.);
uniform vec4 pale : source_color = vec4(.87,.87,.80,1.);
uniform vec4 silt : source_color = vec4(.24,.245,.15,1.);

void fragment() {
	float t = floor(TIME * pose_rate) / pose_rate;
	vec2 p = UV - .5;
	float r = length(p);
	float edge = deep ? (.5-r)*2. : min(.5-abs(p.x), (.5-abs(p.y))*.25)*4.;
	vec2 flow = UV - vec2(t*.032,0.);
	float row;
	float breaks;
	float pressure;
	if (deep) {
		float a = t*.055;
		vec2 swirl = mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a))) * p;
		row = length(swirl + vec2(.021,-.034))*19. + .68*ink_noise(swirl*12.);
		breaks = ink_noise(swirl*vec2(35.,41.) + floor(row)*3.7);
		pressure = .17 + .24*ink_noise(swirl*9.);
	} else {
		row = UV.y*10. + .41*sin(flow.x*17.+UV.y*9.) + .8*ink_noise(flow*vec2(10.,6.));
		breaks = ink_noise(vec2(flow.x*27.,floor(row)*3.4));
		pressure = .65;
	}
	float wash = ink_noise(flow*vec2(12.,7.));
	vec3 body = mix(deep ? shaft.rgb : blue.rgb, silt.rgb*(deep ? .085 : .94), decay);
	body *= mix(.30,1.,smoothstep(.0,.14,edge))*(.80+.35*wash);
	float stroke = ink_lines(row,1.,clamp(fwidth(row)*.83,.055,.23));
	float dash = smoothstep(.45+decay*.19,.58+decay*.18,breaks);
	vec3 nib = mix(pale.rgb,silt.rgb*1.6,decay*.85);
	if (!deep && breaks < .4) {
		body *= 1.-.46*stroke*smoothstep(.4,.56,1.-breaks);
	}
	body = mix(body,nib,stroke*dash*pressure*smoothstep(.005,.08,edge));
	float scum = smoothstep(.86-plague*.37,.93-plague*.37,ink_fbm(flow*12.));
	ALBEDO = mix(body,silt.rgb*.33,scum*plague*.8);
	ROUGHNESS = 1.;
}
