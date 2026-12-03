shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, diffuse_lambert, specular_schlick_ggx;

#define WIND_SURFACE
#include "res://shaders/ink/wind.gdshaderinc"
uniform int wind_kind = 0;
uniform bool free_hanging = false;
// Deform in the rest frame so stripes, their ink and the shadow agree.
void wind_deform(inout vec3 point, inout vec3 normal, mat4 model, vec2 uv, vec2 pins) {
    vec2 anchor = model[3].xz;
    float t = wind_pose(anchor);
    if (wind_kind == 4) {
        // A hen dips twice and holds to look up. Only neck vertices have
        // weight; rotate them about the breast, towards the bill (+Z).
        float cycle = fract(t*.38 + dot(anchor,vec2(.17,.31)));
        float dip = max(0., 1.-abs(cycle-.18)*8.) + max(0.,1.-abs(cycle-.44)*10.);
        float angle = pins.x * smoothstep(0.,1.,dip) * 1.24 * wind_motion;
        mat2 turn = mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)));
        vec2 shoulder = vec2(.37,.12);
        point.yz = shoulder + turn*(point.yz-shoulder);
        normal.yz = turn*normal.yz;
        return;
    }
    float power = wind_field(anchor,t) * wind_motion;
    vec3 local_dir = transpose(mat3(normalize(model[0].xyz),normalize(model[1].xyz),normalize(model[2].xyz))) * vec3(wind_direction.x,0.,wind_direction.y);
    float phase = dot(anchor,vec2(.72,.41));
    if (wind_kind == 1 || wind_kind == 5) {
        // A slow lean of the whole crown, and single leaves turning over.
        float weight = max(0., point.y);
        float lean = weight*weight/(weight + 2.4) * (.016 + .010*sin(.62*t + phase));
        point += local_dir * power * lean;
        float leaf = fract(dot(floor(point*2.6), vec3(.371,.577,.219)));
        float shimmer = sin((1.5 + 1.3*leaf)*t + leaf*40.);
        point += normal * shimmer * .020 * (.35 + power) * smoothstep(.2,.9,weight) * step(.45,leaf);
    } else if (wind_kind == 2) {
        float arm = free_hanging ? max(0.,-point.y) : pins.x;
        float angle = local_dir.z * power * (.10 + .07*sin(1.3*t+phase));
        point.yz += arm * vec2(1.-cos(angle),sin(angle));
    } else if (wind_kind == 3) {
        // A single broad travelling fold between the two fixed rails.
        float wave = PI*pins.y + .9*point.x - 1.5*t + phase;
        float height = power*(.12 + .07*sin(wave) + .03*sin(.8*t + phase));
        vec3 direction = vec3(0.,1.,0.) + .35*local_dir;
        if (point.y > 1.85 && point.z <= .431) {
            // Gradient of the exported canopy pin envelope in the local XZ plane.
            float x = point.x/1.3;
            float side = max(0., 1.-x*x*x*x);
            vec2 grad_pin = vec2(-4.*x*x*x/1.3*sin(PI*pins.y), side*PI*cos(PI*pins.y)/1.23);
            vec2 slope = height*grad_pin + pins.x*power*.10*cos(wave)*vec2(.9, PI/1.23);
            vec3 gradient = vec3(slope.x,0.,slope.y);
            normal = normalize(normal - gradient*dot(direction,normal)/(1.+dot(direction,gradient)));
        }
        point += direction * (pins.x*height);
    } else {
        float travel = free_hanging ? uv.y : pins.y;
        float weight = free_hanging ? travel : pins.x;
        float ripple = sin(travel*8. - t*2.2 + point.x*1.7 + phase);
        float hem = smoothstep(.65,1.,travel)*sin(travel*12. + point.x*4. - t*3.6 + phase);
        float fold = weight*power*(.13 + .07*sin(.8*t+phase) + .058*ripple + .03*hem);
        if (free_hanging) {
            float fullness = sin(PI*uv.x)*sin(PI*travel);
            float crosswind = local_dir.z >= 0. ? 1. : -1.;
            point += local_dir*fold;
            point.z += crosswind * power * fullness * (.075 + .04*ripple);
            point.y += weight*abs(fold)*.28;
        } else {
            point += vec3(0.,fold-.06*weight*wind_motion,0.) + local_dir*fold*.35;
        }
    }
}
#include "res://shaders/ink/ink_surface_shared.gdshaderinc"
