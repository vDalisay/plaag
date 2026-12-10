// The light on the Shire's desk (scripts/modes/endless/shire/shire.gd): day comes in
// through a window to the north-west and falls slanting across the desk and the
// scroll in panes, the mullions' shadows between them; round the panes the room
// is in shade; clouds drift over the sun. Ground metres: x east, z south.
//
// It returns how bright a print is to be laid (1 in the sun). A darker print is
// cut by the page pass in its own hatching (the tone gate's seams), so the shade
// is hatched, never a wash. Clouds move in poses (`fps` a second) and stand still
// when `motion` is 0 (reduced motion).

#include "res://shaders/ink/ink_lib.gdshaderinc"

// The panes on the ground, sheared by the slant of the light (u east-west, z).
const float SHIRE_SHEAR = 0.42;
// The scroll's north-east and south-west corners lie out of them, in the room's shade.
const vec2 SHIRE_PANES_U = vec2(-56.0, 52.0);
const vec2 SHIRE_PANES_Z = vec2(-46.0, 36.0);
// The mullions' shadows: two upright (along the light), one transom across it, laid
// between the landmarks so that none is barred.
const vec2 SHIRE_MULLIONS = vec2(-15.0, 17.0);
const float SHIRE_TRANSOM = -4.5;
// How bright the room's shade, a mullion's shadow and a cloud's are against the
// sun. On the paper, as the page pass prints them (filmed 2026-12-10): the room a
// grey hatch with a little paper left in it, a mullion half and half, a cloud a
// light hatch.
const float SHIRE_ROOM = 0.42;
const float SHIRE_BAR = 0.6;
const float SHIRE_CLOUD = 0.64;

// 1 inside the window's light, 0 out of it; the edge ragged (a knife's, not a ruler's).
float shire_panes(vec2 p) {
	vec2 q = vec2(p.x - SHIRE_SHEAR * p.y, p.y);
	float rag = (ink_noise(p * 0.23) - 0.5) * 1.8 + (ink_noise(p * 1.1) - 0.5) * 0.5;
	float u = q.x + rag;
	float z = q.y + rag;
	return smoothstep(SHIRE_PANES_U.x, SHIRE_PANES_U.x + 2.2, u) * (1.0 - smoothstep(SHIRE_PANES_U.y - 2.2, SHIRE_PANES_U.y, u))
			* smoothstep(SHIRE_PANES_Z.x, SHIRE_PANES_Z.x + 2.2, z) * (1.0 - smoothstep(SHIRE_PANES_Z.y - 2.2, SHIRE_PANES_Z.y, z));
}

// 1 under a mullion's shadow.
float shire_bars(vec2 p) {
	vec2 q = vec2(p.x - SHIRE_SHEAR * p.y, p.y);
	float rag = (ink_noise(p * 0.5) - 0.5) * 0.5;
	float b = 1.0 - smoothstep(0.55, 1.05, abs(q.x - SHIRE_MULLIONS.x + rag));
	b = max(b, 1.0 - smoothstep(0.55, 1.05, abs(q.x - SHIRE_MULLIONS.y + rag)));
	b = max(b, 1.0 - smoothstep(0.5, 0.95, abs(q.y - SHIRE_TRANSOM + rag)));
	return b;
}

// 1 under a cloud's shadow; `t` is the clouds' clock in seconds.
float shire_cloud(vec2 p, float t) {
	vec2 drift = vec2(0.016, 0.006) * t;
	float n = ink_fbm(p * 0.03 + drift + vec2(3.7, 1.9));
	return smoothstep(0.56, 0.66, n);
}

// How bright a print lies at `p` at `time` (seconds since start).
float shire_light(vec2 p, float time, float motion, float fps) {
	float t = floor(time * fps) / fps * motion;
	float pane = shire_panes(p);
	float k = mix(SHIRE_ROOM, 1.0, pane);
	k *= mix(1.0, SHIRE_BAR, shire_bars(p) * pane);
	k *= mix(1.0, SHIRE_CLOUD, shire_cloud(p, t) * pane);
	return k;
}

// Our red and the enemy's teal are keys: the light never dims them.
float shire_is_key(vec3 c) {
	float red = step(0.25, c.r) * step(max(c.g, c.b), c.r * 0.4);
	float cool = max(c.g, c.b);
	float teal = step(0.06, cool) * step(c.r, cool * 0.2);
	return max(red, teal);
}
