// Water seen from straight above, cut like a woodcut: ripple lines that run with
// the current and break as they go, a foam line along the bank over a dark lip,
// a torn band of reflected sky, a darker middle, bits adrift, and rings round
// whoever walks beside it (`life`). Twelve poses a second.
// UV0 spans the whole surface; U follows the long side (the current).
// A canal (scripts/town/canal.gd) reads its current in the town's own metres,
// so two streets' canals meet without a seam, and carries its ends in its
// vertex colour: COLOR.r is the metres to the nearest stone over 4 (white, the
// default, where there is none), 1 - COLOR.g how far it is into a culvert's
// black mouth. The bank's lip and foam then run round each end.
shader_type spatial;
render_mode unshaded, fog_disabled;
#include "res://shaders/ink/ink_lib.gdshaderinc"

uniform bool deep = false;
uniform float decay : hint_range(0., 1.) = 0.;
uniform float plague : hint_range(0., 1.) = 0.;
uniform float pose_rate = 12.;
uniform vec4 blue : source_color = vec4(.396,.44,.505,1.);
uniform vec4 shaft : source_color = vec4(.083,.077,.085,1.);
uniform vec4 pale : source_color = vec4(.93,.92,.85,1.);
uniform vec4 ink : source_color = vec4(.075,.062,.055,1.);
uniform vec4 silt : source_color = vec4(.24,.245,.15,1.);
// Who stands near water: xz, and how strongly they stir it.
uniform vec4 life[16];
uniform int life_count = 0;
// Endless: the page keeps four inks only.
uniform bool four = false;

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
}

// 1 on a line of half width w at d = 0.
float pen(float d, float w) {
	float aa = max(fwidth(d), 1e-4);
	return 1. - smoothstep(w - aa*.5, w + aa*.5, abs(d));
}

void fragment() {
	float t = floor(TIME * pose_rate) / pose_rate;
	// Metres along each UV axis, from how the surface lies on the screen.
	vec2 wx = dFdx(world.xz);
	vec2 wy = dFdy(world.xz);
	vec2 ux = dFdx(UV);
	vec2 uy = dFdy(UV);
	float det = ux.x*uy.y - ux.y*uy.x;
	det = abs(det) < 1e-12 ? 1e-12 : det;
	vec2 span = vec2(length(wx*uy.y - wy*ux.y), length(wy*ux.x - wx*uy.x)) / abs(det);
	span = clamp(span, vec2(.1), vec2(60.));
	vec2 m = UV * span;
	vec2 p = UV - .5;
	float r = length(p);
	bool canal = span.x > 12.;
	float edge = deep ? (.5-r)*span.x : min(.5-abs(p.y), canal ? 1. : .5-abs(p.x)) * span.y;
	if (!deep && !canal) {
		edge = min((.5-abs(p.x))*span.x, (.5-abs(p.y))*span.y);
	}
	// Along a bank or round an end, for whatever wavers as it goes.
	float along = m.x;
	float mouth = 0.;
	if (!deep && canal) {
		m.x = world.x;
		along = m.x + m.y;
		edge = min(edge, COLOR.r * 4.);
		mouth = 1. - COLOR.g;
	}
	float wide = deep ? span.x : min(span.x, span.y);
	vec3 col;
	float light = 0.;
	float dark = 0.;
	float second = 0.;
	if (deep) {
		// A shaft: black, with two rings of light going round it.
		float a = t*.22;
		vec2 swirl = mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a))) * (p*span.x);
		float ring = length(swirl + vec2(.04,-.06))*4.2 - t*.35 + .5*ink_noise(swirl*2.4);
		light = pen(fract(ring)-.5, .11) * step(.42, ink_noise(swirl*vec2(3.1,3.7) + floor(ring)*3.7));
		// The sky, broken.
		vec2 sky = p*span.x - vec2(-.16,-.14)*wide;
		light = max(light, step(length(sky*vec2(1.,1.9)) + .16*(ink_noise(sky*9. + t*.8)-.5), .16*wide));
		col = mix(shaft.rgb, silt.rgb*.12, decay);
		light *= step(.05, edge);
	} else if (canal && COLOR.b < .5) {
		// A Harbour basin (scripts/town/harbour_kit.gd says so in COLOR.b): black
		// water under a slow tide, cut with a few long slivers that swell and
		// taper to nothing, one row in three grey; a broken lap of bone a hand
		// out from every wall and hull, a finer one further out, and the slivers
		// dying away as they come near a hull.
		float flow = .16;
		vec2 q = vec2(m.x - t*flow, m.y);
		col = mix(ink.rgb, silt.rgb*.4, decay);
		float bend = .34*ink_noise(q*vec2(.21, .6)) + .12*sin(q.x*.7 + m.y*1.1);
		float row = (m.y + bend)*1.25;
		float id = floor(row);
		float offset = ink_hash21(vec2(id, 3.7));
		float run = q.x*(.24 + .14*offset) - t*(offset - .5)*.05;
		float body = smoothstep(.55, .80, ink_noise(vec2(run*1.6, id*5.3)));
		float stroke = pen(fract(row) - .5, .17*body*smoothstep(.7, 1.4, edge)) * step(.02, body);
		float grey = step(.66, offset);
		light = stroke*(1. - grey);
		second = stroke*grey;
		float drift = along - t*flow;
		float lap = edge - .17 - .05*sin(along*1.7 + t*1.3) - .06*ink_noise(vec2(drift*2.2, t*.4));
		float lip = pen(lap, .045 + .035*ink_noise(vec2(drift*1.3, 3.))) * step(.30, ink_noise(vec2(drift*2.4, 8.)));
		float far = edge - .62 - .08*sin(along*1.1 - t*.9) - .10*ink_noise(vec2(drift*1.4, 2.));
		float rim = pen(far, .032) * step(.52, ink_noise(vec2(drift*1.7, 13.)));
		light = max(light, max(lip, rim)) * step(.05, edge);
	} else {
		float flow = canal ? .55 : .12;
		vec2 q = vec2(m.x - t*flow, m.y);
		// The bottom shows near the banks; the middle is cut darker.
		float depth = smoothstep(.10, .5, edge / max(wide, .2));
		col = mix(blue.rgb, silt.rgb*.94, decay);
		col *= mix(1.05, .92, depth);
		// Ripple lines along the current, bending round each other.
		float bend = .55*ink_noise(q*vec2(.55,.9)) + .16*sin(q.x*1.9 + m.y*1.3);
		float scale = canal ? 2.5 : 5.2;
		float row = (m.y + bend*(canal ? 1. : .4))*scale;
		float id = floor(row);
		float offset = ink_hash21(vec2(id, 3.7));
		float run = q.x*(canal ? .62 : 1.6)*(.75+.5*offset) - t*(offset-.5)*.22;
		float breaks = ink_noise(vec2(run*2.1, id*5.3)) ;
		float swell = .5 + .5*sin(run*TAU + offset*9.);
		float nib = mix(.05, .17, swell);
		float stroke = pen(fract(row)-.5, nib);
		light = stroke * step(.50, breaks);
		// The deep middle is cut black, its edge torn along the ripples: no plank
		// or roof in the street has that.
		float torn = .42*ink_noise(vec2(q.x*.9, floor(row)*3.1)) + .10*sin(q.x*2.3 + id*1.7);
		float middle = step(wide*.19 + torn*wide*.22, edge) * step(.5, wide);
		col = mix(col, four ? ink.rgb : col*.60, middle);
		// Over the dark every other stroke is the water's own tone.
		second = stroke * step(breaks, .50) * step(.34, breaks) * middle;
		// A cut shadow under every crest.
		float under = pen(fract(row)-.5-.22, nib*.9);
		dark = under * step(.56, breaks);
		dark = max(dark, stroke * step(breaks, .24));
		// Reflected sky: one torn band, its edges sawn by the ripples.
		float band = abs(m.y - span.y*.40 - .28*sin(m.x*.35) ) ;
		float saw = .30*ink_noise(vec2(q.x*1.2, floor(row*1.6)*2.7)) + .10*sin(q.x*7. + id);
		light = max(light, step(band + saw, wide*.095) * (1.-dark));
		// Bits adrift.
		vec2 cell = vec2(q.x*(canal ? .8 : 1.4), m.y*1.1);
		vec2 home = floor(cell);
		float here = ink_hash21(home + 4.1);
		vec2 bit = (fract(cell) - .25 - .5*vec2(here, ink_hash21(home+9.3))) / vec2(canal ? .8 : 1.4, 1.1);
		bit.y += .03*sin(t*2. + here*20.);
		float turn = here*TAU + t*.3;
		bit = mat2(vec2(cos(turn),sin(turn)),vec2(-sin(turn),cos(turn))) * bit;
		float leaf = max(abs(bit.x)/.16 + abs(bit.y)/.055, 0.);
		float adrift = step(.70 - .18*decay, here) * step(.3, edge);
		light = mix(light, 0., step(leaf, 1.9)*adrift);
		light = max(light, step(leaf, 1.6)*step(1.05, leaf)*adrift);
		dark = max(dark*(1.-step(leaf,1.6)*adrift), step(leaf, 1.)*adrift);
		// The bank: a black lip in its shade, then foam that comes and goes.
		float drift = along - t*flow;
		float lap = edge - .10 - .045*sin(along*2.3 + t*1.7) - .07*ink_noise(vec2(drift*2.6, t*.5));
		float foam = pen(lap - (canal ? .16 : .06), canal ? .055 : .028);
		light = max(light, foam * step(.27, ink_noise(vec2(drift*3.4, 8.)))) * step(0., lap);
		if (canal) {
			// Where the stream comes out from under the bridge.
			float bridge = abs(abs(p.x)*span.x - 2.45 - .16*ink_noise(vec2(m.y*3., t*1.4)));
			light = max(light, pen(bridge, .05)*step(.35, ink_noise(vec2(m.y*4., t*2.))));
		}
		dark = max(dark*step(0., lap), step(lap, 0.));
		// A culvert's mouth: the water is drawn into the black under its lintel
		// in tongues along the ripples' rows, each pointed, boiling slowly.
		float tongue = abs(fract(row) - .5) * 2.;
		float hole = step(.12 + .48*ink_noise(vec2(id*1.7, floor(t*4.)*.37)) + .32*tongue, mouth);
		dark = max(dark, hole);
		light *= 1. - hole;
		second *= 1. - hole;
	}
	// Rings round whoever is at the water.
	for (int i = 0; i < life_count; i++) {
		float d = distance(world.xz, life[i].xy);
		float reach = 1.35*life[i].z;
		if (d < reach) {
			float ring = fract(d*2.6 - t*1.3 + float(i)*.37) - .5;
			float on = pen(ring, .13*(1.-d/reach) + .03) * step(.34, ink_noise(world.xz*3.1 + floor(t*4.)*.7));
			light = max(light, on);
			dark *= 1.-on;
		}
	}
	vec3 crest = mix(pale.rgb, silt.rgb*1.6, decay*.85);
	col = mix(col, ink.rgb, dark);
	col = mix(col, blue.rgb, second);
	col = mix(col, crest, light);
	float scum = smoothstep(.86-plague*.37,.93-plague*.37,ink_fbm((UV - vec2(t*.032,0.))*12.));
	ALBEDO = mix(col, silt.rgb*.33, scum*plague*.8);
	ROUGHNESS = 1.;
}
