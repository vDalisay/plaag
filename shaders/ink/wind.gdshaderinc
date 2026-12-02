global uniform vec2 wind_direction;
global uniform float wind_base;
global uniform float wind_time;
global uniform float wind_motion;

float wind_pose(vec2 anchor) {
    float offset = fract(dot(anchor,vec2(.131,.297)));
    return (floor(wind_time*12.+offset)-offset)/12.;
}

// Advect a smooth one-dimensional value-noise field through the square.
float wind_field(vec2 anchor, float t) {
    // Slow air: a gust takes several seconds to cross a street.
    float x = dot(anchor,wind_direction)/16. - t*.24;
    float i = floor(x);
    float u = smoothstep(0.,1.,fract(x));
    float k = mod(i,251.);
    float j = mod(i+1.,251.);
    float a = mod(k*k*17.+k*73.+219.,251.)/250.;
    float b = mod(j*j*17.+j*73.+219.,251.)/250.;
    return wind_base + .82*smoothstep(.18,.86,mix(a,b,u));
}
