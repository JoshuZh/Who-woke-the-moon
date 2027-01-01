// Heroes, foes, props and shots. CUSTOM0: the hinge (xyz), and how the part moves (whole number) with how much (fraction x 2).
#include "res://art/air.gdshaderinc"
#include "res://art/warp.gdshaderinc"
uniform sampler2D skin : source_color, filter_nearest_mipmap;
uniform bool one = false;            // a single model: use pose instead of the instance's numbers
uniform vec4 pose = vec4(0.0);       // step phase, flash, state, elite
uniform vec4 tint : source_color = vec4(1.0);
uniform float swing = 0.75;          // how far legs go
uniform float bounce = 0.06;
uniform float lean = 0.0;
uniform bool rolls = false;          // goes over and over when it charges
uniform float air_pose = 0.0;        // 1 while jumping
uniform float dissolve = 0.0;
uniform float hum = 0.0;             // props that breathe
uniform vec4 ink : source_color = vec4(0.13, 0.07, 0.24, 1.0);
uniform bool lively = false;         // a hero: runs, jumps, slides and rides with the numbers below
uniform vec4 gait = vec4(0.0);       // running, going up (1) or down (-1), sliding, riding
uniform vec4 flex = vec4(0.0);       // stretched, turning, throwing, waiting about
// how this one moves: every hero has a walk of its own (game/puppet.gd)
uniform vec4 walk = vec4(1.0, 1.0, 0.0, 1.0);        // length of a step, how high the knees, both feet at once, how much it bounces
uniform vec4 arms = vec4(1.0, 0.0, 0.0, 0.0);        // how far they swing, held out, held in front, the head goes to and fro
uniform float walk_side = 0.09;                      // waddles
uniform int habit = 0;                               // what it does while it waits
uniform float tuck = 0.0;                            // curled up in the middle of a somersault
uniform float line = 1.0;            // how thick the dark outline is
uniform float foe_rim = 1.0;         // foes only: the dark edge and pale lip (0 off, 1 on, more for bosses)
varying flat vec4 st;
varying flat float shell;
varying vec3 world;
varying vec4 col;
global uniform float busy;           // how much of yours is in the air, 0 to 1
// what a hero looks like when it is going badly (game/wounds.gd): 1 cracks, 2 patches, 3 rising from the feet, 4 threads, 5 plasters, 6 coming down from the top
uniform int wound = 0;
uniform float hurt = 0.0;
uniform vec4 wound_a : source_color = vec4(0.5, 0.2, 0.3, 1.0);          // what comes out from under
uniform vec4 wound_b : source_color = vec4(0.2, 0.1, 0.2, 1.0);          // and its edge
uniform float wound_glow = 0.0;
varying vec3 rest;
#ifdef SHOT
global uniform float solid;          // how solid the player wants their shots
varying flat float hollow;
varying vec3 smooth_n;
#endif

float beat_swim(float ph, float run, float turn) { return game_time * 1.7 + run * sin(ph) * 0.25 + turn * 0.4; }
mat3 rx(float a) { float s = sin(a), c = cos(a); return mat3(vec3(1, 0, 0), vec3(0, c, s), vec3(0, -s, c)); }
mat3 rz(float a) { float s = sin(a), c = cos(a); return mat3(vec3(c, s, 0), vec3(-s, c, 0), vec3(0, 0, 1)); }
mat3 ry(float a) { float s = sin(a), c = cos(a); return mat3(vec3(c, 0, -s), vec3(0, 1, 0), vec3(s, 0, c)); }

#if defined(THROUGH) && !defined(HALO) && !defined(MASK)
uniform sampler2D before : hint_depth_texture, filter_nearest;
#endif

void vertex() {
	st = one ? pose : INSTANCE_CUSTOM;
	col = one ? vec4(1.0) : COLOR;
	float ph = st.x, wind = mod(st.z, 4.0);
	bool held = st.z >= 4.0, dead = !one && st.z >= 7.5;
	int m = int(CUSTOM0.w);
	rest = VERTEX;
	float amp = fract(CUSTOM0.w) * 2.0;
	vec3 h = CUSTOM0.xyz, v = VERTEX - h, n = NORMAL;
	mat3 r = mat3(1.0);
	if (lively) {          // drawn in held poses, like an old game: twelve a second at most
		float beat = floor(game_time * 12.0) / 12.0, wait = flex.w, now = smoothstep(0.0, 0.12, fract(beat / 4.6)) * smoothstep(0.34, 0.22, fract(beat / 4.6));
		float side = h.x >= 0.0 ? 1.0 : -1.0, run = gait.x, fly = air_pose * (1.0 - gait.z), up = max(gait.y, 0.0) * fly, down = max(-gait.y, 0.0) * fly;
		float other = m == 1 ? 0.0 : PI * (1.0 - walk.z), go = sin(ph + other), rise = max(cos(ph + other), 0.0) * run;
		bool leg = (m == 1 || m == 2) && h.y < 0.35, arm = (m == 1 || m == 2) && !leg;
		if (leg) {          // a real step: forward with a bent knee, back with a straight leg
			float a = go * 1.05 * run * walk.x, knee = rise * 1.25 * walk.y;
			if (habit == 4 && m == 1) a += 0.55 * max(sin(beat * 13.0), 0.0) * now * wait;          // an angry foot
			a = mix(a, m == 1 ? 0.95 : -0.55, up); knee = mix(knee, m == 1 ? 1.1 : 1.3, up);
			a = mix(a, 0.25 + 0.45 * sin(beat * 17.0 + other), down); knee = mix(knee, 0.5, down);
			a = mix(a, m == 1 ? 0.30 : -0.10, gait.z); knee = mix(knee, m == 1 ? 0.0 : 0.7, gait.z);
			a = mix(a, 0.75, gait.w); knee = mix(knee, 0.9, gait.w);
			a = mix(a, 1.5, tuck); knee = mix(knee, 2.1, tuck);
			float deep = clamp(-v.y / 0.20, 0.0, 1.0);
			v.y *= 1.0 + 0.30 * run * abs(go) * walk.x + 0.7 * gait.w;          // short legs reach further when it matters
			r = rz(side * gait.w * 1.15) * rx(-a + knee * deep);
			v.y += rise * 0.09 * walk.y;
		} else if (arm) {
			float a = (0.35 + arms.z) * run + go * 1.15 * run * arms.x, out_ = (0.12 + arms.y) * run + 0.10 * flex.w * (0.5 + 0.5 * sin(beat * 5.2));
			a = mix(a, -0.75, up); out_ = mix(out_, 0.45, up);
			a = mix(a, 0.0, down); out_ = mix(out_, 1.55 + 0.40 * sin(beat * 23.0 + other), down);
			a = mix(a, m == 1 ? -0.9 : 0.7, gait.z); out_ = mix(out_, 0.75, gait.z);
			a = mix(a, 1.15, gait.w); out_ = mix(out_, -0.05, gait.w);
			a = mix(a, 1.9, flex.z * (m == 1 ? 1.0 : 0.35));
			if (habit == 5) { a += (1.05 + 0.22 * sin(beat * 24.0 + other)) * now * wait; out_ -= 0.25 * now * wait; }          // rubs its paws
			if (habit == 4) { a += (0.9 + 0.35 * sin(beat * 15.0)) * now * wait * (m == 1 ? 1.0 : 0.2); }                       // shakes a needle at the moon
			if (habit == 6) { a += 0.3 * sin(beat * 1.6 + other) * wait; out_ += (0.35 + 0.2 * sin(beat * 1.3)) * wait; }      // no weight at all
			if (habit == 7) { a += 2.1 * now * wait * (m == 1 ? 1.0 : 0.55); out_ += 0.5 * now * wait; }                       // stretches
			if (habit == 8) { a += (0.7 + 0.7 * sin(beat * 15.0 + other)) * now * wait; }                                      // digs a bit of air
			if (habit == 9) { a += (0.35 + 0.45 * sin(beat * 10.4 + other)) * wait; }                                          // drums
			if (habit == 3) { a += 0.55 * abs(sin(beat * 6.6)) * wait; }                                                       // air guitar
			if (habit == 10) { a += 1.45 * now * wait * (m == 1 ? 1.0 : 0.0); out_ -= 0.2 * now * wait; }                      // draws, and puts it away
			if (habit == 11) { a += (0.8 + 0.6 * max(sin(beat * 11.0 + other), 0.0)) * wait; }                                 // shadow boxing
			if (habit == 12) { a += 0.9 * sin(beat * 7.0 + other) * wait; }                                                    // rods that never rest
			if (habit == 13) { a += 0.9 * now * wait * (m == 1 ? 1.0 : 0.0); out_ += 0.35 * wait; }                            // lifts his hat, more or less
			a = mix(a, 1.7, tuck); out_ = mix(out_, -0.15, tuck);
			r = rz(side * out_) * rx(-a);
		} else if (m == 3) {
			float beat_ = mix(0.06 + 0.05 * sin(beat * 5.2) + run * (0.35 + 0.30 * sin(ph * 2.0)), 0.95 + 0.65 * sin(beat * 26.0), fly);
			beat_ = mix(mix(beat_, 0.9, gait.z), 0.35 + 0.15 * sin(beat * 11.0), gait.w) + flex.z * 0.8;
			beat_ = mix(beat_ + arms.y * run + now * wait * 0.5 * abs(sin(beat * 20.0)), 1.45, tuck);
			r = rz(side * beat_ * amp);
		} else if (m == 4 || m >= 8) {          // the head keeps looking ahead, a little late
			r = rx(sin(ph * 2.0 + 0.9) * 0.10 * run + flex.x * 0.7 - lean * 0.55 + sin(beat * 5.2 - 0.6) * 0.035 * flex.w) * ry(flex.y * 0.5 - sin(ph) * 0.16 * run + sin(beat * 0.9) * sin(beat * 0.37) * 0.55 * flex.w) * rz(-sin(ph) * 0.09 * run);
			v.y += flex.x * 0.12;
			v.z += sin(ph * 2.0) * arms.w * run;                                     // birds walk with their heads
			if (habit == 1) { v.y += 0.10 * now * wait; r = r * rx(-0.35 * now * wait * abs(sin(beat * 9.0))); }          // a honk for nobody
			if (habit == 2) { float up_ = now * wait; v.y += up_ * 0.10; r = r * ry(sin(beat * 7.0) * 0.5 * up_); }        // the bucket never sits right
			if (habit == 7) r = r * rx((0.42 - 1.05 * now) * wait) * rz(0.12 * sin(beat * 0.8) * wait);                    // nods off, and yawns
			if (habit == 9) r = r * rx(0.16 * abs(sin(beat * 5.2)) * wait);
			if (habit == 5) r = r * ry(sin(beat * 2.7) * 0.6 * wait * step(0.5, fract(beat * 0.31)));
			if (habit == 10) r = r * ry(0.7 * now * wait * sin(beat * 3.0)) * rx(-0.12 * wait);                            // who's there
			if (habit == 11) r = r * rz(0.14 * sin(beat * 5.5) * wait);
			if (habit == 14) { v.y -= 0.20 * now * wait; v.z -= 0.16 * now * wait; r = r * ry(0.35 * sin(beat * 1.1) * (1.0 - now) * wait); }          // looks about, then pulls it in
			if (m == 9) {          // whoever lives in the bowl: round and round, or bubbles
				float w = beat_swim(ph, run, flex.y);
				if (amp < 0.5) { v.y += fract(game_time * 0.55 + h.x * 40.0) * 0.36; v.x += sin(game_time * 3.0 + h.x * 90.0) * 0.015; v *= vec3(1.0); }
				else { v.x += sin(v.z * 9.0 - game_time * 11.0) * 0.05 * smoothstep(0.02, -0.16, v.z); mat3 q = ry(sin(w) * 0.85 + flex.y * 0.6) * rx(cos(w * 2.0) * 0.12); v = q * v + vec3(sin(w) * 0.085, sin(w * 2.0) * 0.045 - flex.x * 0.25, cos(w) * 0.035); n = q * n; }
			}
		} else if (m == 5) r = ry(beat * 3.0 * amp);
		else if (m == 7) {
			float w = clamp(length(v), 0.0, 1.5) * amp, fast = run + fly + gait.z + gait.w;
			v.x += (sin(ph + v.y * 2.0 + v.z) * 0.08 + sin(beat * 14.0 + v.y * 6.0) * 0.05 * fast) * w - flex.y * 0.25 * w;
			v.z -= (0.10 * run + 0.22 * gait.z + 0.26 * gait.w + 0.05 * sin(ph * 2.0 + v.y * 3.0) * run) * w;
			v.y += (down * 0.45 - up * 0.12 + 0.05 * sin(beat * 17.0 + v.z * 4.0) * fast) * w;
		}
		v = r * v + h;
		n = r * n;
		if (!leg) { mat3 z = ry((sin(ph) * 0.20 * run + flex.y * 0.35) * smoothstep(0.2, 0.8, v.y)); v = z * v; n = z * n; }
		// airborne with the legs apart, squashed when a foot comes down
		float apart = abs(sin(ph)), sq = (apart - 0.45) * 0.17 * run * walk.w + flex.x + (habit == 3 || habit == 11 || habit == 12 ? 0.05 * abs(sin(beat * 6.6)) * wait : 0.0) + sin(beat * 5.2) * 0.022 * flex.w;
		mat3 z = rz(sin(ph) * walk_side * run); v = z * v; n = z * n;
		v *= vec3(1.0 - sq * 0.55, 1.0 + sq, 1.0 - sq * 0.55);
		v.y += apart * 0.19 * run * walk.w;
	} else {
		float sw = mix(sin(ph), 0.9, air_pose * 0.8);
		if (m == 1 || m == 2) {
			float turn = m == 1 ? -sw * swing * amp : mix(sin(ph), -0.5, air_pose * 0.8) * swing * amp;
			float knee = h.y < 0.45 && hum == 0.0 ? max(m == 1 ? cos(ph) : -cos(ph), 0.0) * swing * amp * clamp(-v.y / 0.30, 0.0, 1.0) : 0.0;
			r = rx(turn + knee);
		}
		else if (m == 3) { float side = h.x >= 0.0 ? 1.0 : -1.0; float beat = one ? mix(0.05 + 0.05 * sin(ph), 0.7 + 0.7 * sin(game_time * 26.0), air_pose) : 0.25 + 0.75 * sin(game_time * 17.0 + col.a * 40.0); r = rz(side * beat * amp); }
		else if (m == 4) r = rx(sin(ph * 2.0 + 0.6) * 0.11 * amp - wind * 0.12) * ry(sin(ph) * 0.09);
		else if (m == 5) r = ry(game_time * 3.0 * amp);
		else if (m == 6) r = rx(-(0.10 + 0.32 * abs(sin(ph * 1.5)) + wind * 0.35) * amp);
		else if (m == 7) { float w = clamp(length(v), 0.0, 1.5); v.x += sin(ph + v.y * 2.0 + v.z) * 0.09 * w * amp; v.z += (cos(ph * 2.0 + v.y * 2.0) * 0.06 - air_pose * 0.12) * w * amp; }
		v = r * v + h;
		n = r * n;
		// the whole body: a waddle, a stretch in each hop and a squash where it lands, a wobble when hit, a shake before an attack
		if (hum == 0.0 && air_pose < 0.5) {
			float hop = abs(sin(ph)), jelly = (hop - 0.5) * min(bounce * 1.3, 0.12);
			mat3 z = rz(sin(ph) * min(bounce * 0.9, 0.09)); v = z * v; n = z * n;
			v *= vec3(1.0 - jelly * 0.5, 1.0 + jelly, 1.0 - jelly * 0.5);
			v.y += hop * bounce * 1.2;
		}
		float sq = dead ? 0.0 : st.y * (one ? 0.16 : 0.12 * cos(st.y * 4.0) * (1.0 - 0.7 * busy));
		v *= vec3(1.0 + sq, 1.0 - sq, 1.0 + sq);
		if (dead) {          // out of the dream: over and over, and gone
			float t = st.y; vec3 mid = vec3(0.0, 0.55, 0.0);
			mat3 z = ry(col.a * 6.0) * rx(-t * 9.0); v = z * (v - mid) * (1.0 - t * t) + mid; n = z * n;
		} else if (wind > 0.5 && wind < 1.5 && !held) { v.x += sin(game_time * 34.0) * 0.018 * max(v.y, 0.3); v.xz *= 1.06; v.y *= 0.93; }
		if (wind >= 1.5 && !held && !dead) {
			if (rolls) { vec3 mid = vec3(0.0, 0.48, 0.0); mat3 z = rx(game_time * 13.0); v = z * (v - mid) + mid; n = z * n; }
			else { mat3 z = rx(0.35); v = z * v; n = z * n; }
		}
	}
	if (lean != 0.0) { mat3 z = rx(lean); v = z * v; n = z * n; }
	if (warp > 0.0) v = warped(v, game_time + MODEL_MATRIX[3].x);
	world = (MODEL_MATRIX * vec4(v, 1.0)).xyz;
	shell = UV2.x;
	if (shell > 0.5) {          // the outline: the same shape inside out, about a pixel bigger, in a dark shade of its own colour
		float big = max(length(MODEL_MATRIX[1].xyz), 0.001), away = length(world - CAMERA_POSITION_WORLD);
		float line_ = line;
#ifndef SHOT
		if (!one && hum == 0.0) line_ *= 2.1;          // foes stand out from the land with a strong dark edge
#endif
#ifdef HALO
	#ifdef DARK
	line_ *= 2.4 + 3.4 * smoothstep(0.35, 0.8, busy);
#else
	line_ *= 2.0 + 1.6 * smoothstep(0.35, 0.8, busy);
#endif
#endif
		v += normalize(n) * line_ * clamp(away * 0.0016, 0.009, 0.07) / big;
		world = (MODEL_MATRIX * vec4(v, 1.0)).xyz;
	}
	VERTEX = v;
	NORMAL = n;
#ifdef THROUGH          // squeezed flat right before the camera: nothing covers it, but it still covers itself
	{
		vec4 eye = MODELVIEW_MATRIX * vec4(v, 1.0), near = PROJECTION_MATRIX * vec4(eye.xyz * 0.02, 1.0);
		POSITION = PROJECTION_MATRIX * eye;
		POSITION.z = near.z / near.w * POSITION.w;
	}
#endif
#ifdef SHOT
	float size = length(MODEL_MATRIX[1].xyz), off = length(MODEL_MATRIX[3].xyz - CAMERA_POSITION_WORLD);
	hollow = smoothstep(0.14, 0.30, size / max(off, 1.0) + busy * 0.05);
	smooth_n = (MODELVIEW_MATRIX * vec4(n, 0.0)).xyz;
#endif
}

vec3 cell3(vec3 p) { return fract(sin(vec3(dot(p, vec3(127.1, 311.7, 74.7)), dot(p, vec3(269.5, 183.3, 246.1)), dot(p, vec3(113.5, 271.9, 124.6)))) * 43758.5453); }

// xyz: from the middle of the nearest cell, w: how far the border is. id: which cell
vec4 cells(vec3 p, out vec3 id) {
	vec3 g = floor(p), f = fract(p), best = vec3(0.0);
	float d = 9.0, e = 9.0;
	for (int k = -1; k <= 1; k++) for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
		vec3 o = vec3(float(i), float(j), float(k)), v = f - o - cell3(g + o) * 0.8 - 0.1;
		float l = dot(v, v);
		if (l < d) { e = d; d = l; best = v; id = g + o; } else if (l < e) e = l;
	}
	return vec4(best, sqrt(e) - sqrt(d));
}

vec3 wounded(vec3 c, inout float glow) {
	vec3 id;
	if (wound == 1) {          // cracks: they start at the top and run down, and get wide enough to look inside
		vec4 q = cells(rest * 3.1 + 4.0, id);
		float reach = smoothstep(0.0, 0.35, hurt * 2.3 - (1.7 - rest.y) - 0.35 * cell3(id).x), wide = (0.05 + 0.09 * hurt) * reach;
		if (q.w < wide) { bool in_ = q.w < wide * 0.55 && hurt > 0.45; glow = max(glow, in_ ? wound_glow : 0.0); return in_ ? wound_a.rgb : wound_b.rgb; }
		return mix(c, c * vec3(0.86, 0.82, 0.80), reach * step(0.72, cell3(id).y));
	}
	if (wound == 2) {          // patches that grow
		vec4 q = cells(rest * 2.6 + 9.0, id);
		float size = clamp(hurt * 1.7 - cell3(id).x * 1.5, 0.0, 1.0) * 0.50, l = length(q.xyz) + 0.06 * sin(atan(q.x, q.y) * 5.0 + id.x);
		if (l < size - 0.09) return wound_a.rgb * (0.86 + 0.14 * step(0.5, fract(q.y * 5.0 + q.x * 2.0)));
		if (l < size) { glow = max(glow, wound_glow * (0.7 + 0.3 * sin(game_time * 9.0 + id.x * 3.0))); return wound_b.rgb; }
		return c;
	}
	if (wound == 3 || wound == 6) {          // up from the feet, or down from the top
		float line_ = (wound == 3 ? rest.y : 1.75 - rest.y) + 0.10 * sin(rest.x * 9.0 + rest.z * 4.0) + 0.06 * sin(rest.z * 13.0 - rest.x * 5.0), top = hurt * (wound == 3 ? 1.05 : 0.72);
		if (line_ < top - 0.07) { glow = max(glow, wound_glow * hurt); return wound_a.rgb * (0.9 + 0.1 * step(0.5, fract(line_ * 4.0))); }
		if (line_ < top) { glow = max(glow, wound_glow * 0.6); return wound_b.rgb; }
		return c;
	}
	if (wound == 4) {          // it comes undone, row by row
		float row = floor(rest.y * 13.0), part = cell3(vec3(row, 3.0, 7.0)).x;
		if (part < hurt * 0.48) { float a = atan(rest.x, rest.z) * 7.0; return mix(wound_b.rgb, wound_a.rgb, step(0.25, sin(a + rest.y * 60.0) * 0.5 + 0.5) * step(0.3, fract(rest.y * 13.0))); }
		return c;
	}
	if (wound == 5) {          // one plaster after the other, crosswise
		vec4 q = cells(rest * 2.1 + 2.0, id);
		if (cell3(id).x < hurt * 1.05) {
			float t = cell3(id).y * 3.1; vec2 v = mat2(vec2(cos(t), -sin(t)), vec2(sin(t), cos(t))) * vec2(q.x + q.z, q.y);
			if (abs(v.x) < 0.50 && abs(v.y) < 0.17) return abs(v.x) < 0.17 ? wound_b.rgb : wound_a.rgb;
			if (hurt > 0.6 && abs(v.y) < 0.50 && abs(v.x) < 0.17) return wound_a.rgb;
		}
	}
	return c;
}

void fragment() {
#ifdef THROUGH
#ifdef HALO          // only the rim: the hull that is a little bigger than you
	if (shell < 0.5) discard;
#ifdef DARK
	ALBEDO = vec3(0.07, 0.03, 0.14);
	ALPHA = 0.9 * smoothstep(0.35, 0.7, busy);
#else
	ALBEDO = mix(vec3(1.0, 1.0, 0.92), vec3(1.0, 0.93, 0.55), smoothstep(0.4, 0.8, busy));
	ALPHA = smoothstep(0.2, 0.6, busy);
#endif
#else
	if (shell > 0.5) discard;
#ifdef MASK
	ALBEDO = vec3(0.0);
	ALPHA = 0.0;
#else
	{
		float l = dot(normalize(NORMAL), normalize(VIEW));
		ALBEDO = texture(skin, UV).rgb * tint.rgb * (0.62 + 0.42 * step(0.45, l));
		vec4 there = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, texture(before, SCREEN_UV).r) * 2.0 - 1.0, 1.0);
		if (-there.z / there.w > -VERTEX.z - 0.38) discard;          // nothing stands in front here: you are in plain sight already
		ALPHA = 0.92;
	}
#endif
#endif
	FOG = vec4(0.0);
#else
#ifdef SHOT
	const float around = 2.7;
#else
	const float around = 1.3;
#endif
#ifdef SHOT
	if ((hum > 0.0 || !one) && !IN_SHADOW_PASS && window(shell > 0.5 ? world + normalize(CAMERA_POSITION_WORLD - world) * 1.6 : world, CAMERA_POSITION_WORLD, FRAGCOORD.xy, hum > 0.0 ? 2.5 + 2.5 * busy : around + 0.5 * busy)) discard;          // foes step aside too when they stand between you and yourself
#else
	if (!IN_SHADOW_PASS && hum > 0.0 && prop_window(shell > 0.5 ? world + normalize(CAMERA_POSITION_WORLD - world) * 1.6 : world, CAMERA_POSITION_WORLD, FRAGCOORD.xy, 3.2 + 1.8 * busy)) discard;          // props fade down to your feet, so the ground round you shows
	if (!IN_SHADOW_PASS && hum <= 0.0 && !one && window(shell > 0.5 ? world + normalize(CAMERA_POSITION_WORLD - world) * 1.6 : world, CAMERA_POSITION_WORLD, FRAGCOORD.xy, around + 0.5 * busy)) discard;          // foes step aside too when they stand between you and yourself
#endif
#ifdef SHOT          // a big one close by turns to glass: still huge, with a solid rim, but you see the fight through it
	{
		float face = abs(dot(normalize(smooth_n), normalize(VIEW))), close = smoothstep(5.0, 2.0, length(VERTEX));
		if (shell > 0.5 && face > mix(1.02, 0.40, max(hollow, max(busy * 0.8, 1.0 - solid)))) discard;
		float most = mix(1.0, mix(mix(0.20, 1.0, smoothstep(0.50, 0.22, face)), 0.08, close), hollow) * mix(0.12, 1.0, solid) * (1.0 - 0.35 * busy * smoothstep(0.15, 0.40, face));
		most *= 1.0 - 0.62 * hollow * smoothstep(0.55, 1.0, busy);          // several big ones on top of each other must not add up to a wall
		float full = smoothstep(0.45, 0.75, busy) * hollow;          // late at night a big one of yours is a thin ring and nothing else: no dots all over the picture
		if (full > 0.5 && (face > 0.24 || close > 0.3)) discard;
		if (sieve(FRAGCOORD.xy) > most) discard;
	}
#endif
	vec4 t = texture(skin, UV);
	float glow = clamp((1.0 - t.a) * 1.12, 0.0, 1.0);
	vec3 c = t.rgb * tint.rgb * (one ? vec3(1.0) : col.rgb);
	if (lively && hurt > 0.0 && shell < 0.5) c = wounded(c, glow);
#ifdef SHOT          // when much is in the air yours all turn the same quiet moonlight, so that hot colours are always theirs
	c = mix(c, vec3(0.74, 0.66, 0.84) * (0.30 + dot(c, vec3(0.35, 0.5, 0.15)) * 0.85), max(0.62 * busy, 0.70 * clamp((c.r - max(c.g, c.b)) * 2.2, 0.0, 1.0)));          // and red is never yours
	glow *= 1.0 - 0.7 * busy;
#endif
#ifndef SHOT
	bool foe = !one && hum == 0.0;
	if (foe) c = clamp(mix(vec3(dot(c, vec3(0.35, 0.5, 0.15))), c, 1.25), 0.0, 1.0);
#else
	const bool foe = false;
#endif
	float elite = mod(st.w, 8.0);
	float soon = foe && mod(st.z, 4.0) > 0.5 && mod(st.z, 4.0) < 1.5 && st.z < 4.0 ? 0.55 + 0.3 * sin(game_time * 9.0) : 0.0;          // about to do something: it glows red, and swells a little slower than it used to
	vec3 aura = vec3(0.0);
	float lit = !one && st.z >= 7.5 ? (1.0 - st.y) * 0.5 : st.y * st.y * 0.5 * (1.0 - 0.85 * busy);          // under constant fire a white flash would never end
	if (elite > 0.5) {
		vec3 e = elite < 1.5 ? vec3(1.0, 0.72, 0.15) : elite < 2.5 ? vec3(1.0, 0.30, 0.10) : elite < 3.5 ? vec3(0.35, 0.80, 1.0) : elite < 4.5 ? vec3(0.45, 1.0, 0.45) : vec3(0.80, 0.40, 1.0);
		float g = dot(c, vec3(0.35, 0.5, 0.15));
		c = mix(c, e * (0.35 + g * 1.1), 0.62);
		aura = e;
	}
	if (st.w >= 7.5) c = mix(c, vec3(0.5, 0.75, 1.0), 0.5 + 0.2 * sin(game_time * 5.0));
	if (dissolve > 0.0 && fract(sin(dot(floor(UV * 64.0), vec2(12.98, 78.23))) * 43758.5) < dissolve) discard;
#ifndef SHOT
	{          // never a wall in your face. The outline goes first, or it shows through the holes as black dots
		float close = length(VERTEX);
		if (close < 5.0 && (shell > 0.5 ? close < 3.6 : sieve(FRAGCOORD.xy) > (close - 1.2) / 2.2)) discard;
	}
#endif
	vec3 V = normalize(VIEW);
	float fr = foe ? 1.0 - clamp(dot(normalize(NORMAL), V), 0.0, 1.0) : 0.0;          // foes get a dark edge and a pale lip on top, so they stand out from any ground
	float edge_k = foe_rim * 1.25 * (elite > 0.5 ? 1.4 : 1.0);          // r4: a quarter stronger, so foes read against the Dunes sand
	vec3 up_s = (INV_VIEW_MATRIX * vec4(normalize(NORMAL), 0.0)).xyz;
	NORMAL = facet(VERTEX, V, normalize(NORMAL), 0.85);
	float rim = pow(1.0 - clamp(dot(normalize(NORMAL), V), 0.0, 1.0), 3.0);
	vec3 up = (INV_VIEW_MATRIX * vec4(normalize(NORMAL), 0.0)).xyz;
	ALBEDO = c * (1.0 - glow * 0.7);
	EMISSION = c * (glow * 1.25 + (foe ? 0.13 : 0.0)) + step(0.45, rim) * rim_tint.rgb * 0.16 * (0.4 + 0.6 * clamp(up.y + 0.4, 0.0, 1.0)) + aura * (rim * 1.4 + 0.10) + vec3(1.0, 0.95, 0.9) * lit * 0.75 + mix(vec3(0.75, 0.05, 0.05), vec3(0.75, 0.6, 0.4), soon) * soon * 0.8;
	if (foe && edge_k > 0.0) {
		ALBEDO = mix(ALBEDO, ALBEDO * 0.35, smoothstep(0.55, 0.85, fr) * min(edge_k, 1.0));
		EMISSION += vec3(0.95, 0.92, 1.0) * smoothstep(0.80, 0.97, fr) * 0.22 * edge_k * clamp(up_s.y + 0.3, 0.0, 1.0);
	}
	ROUGHNESS = 1.0;
	if (shell > 0.5) { ALBEDO = vec3(0.0); EMISSION = mix(mix(ink.rgb, c * shade_tint.rgb, foe ? 0.10 : 0.35), aura, step(0.5, elite) * 0.8) + vec3(1.0) * lit * 0.6 + vec3(1.0, 0.12, 0.10) * step(0.001, soon); glow = 0.0;
#ifdef SHOT          // yours have a light blue line round them, everything else a dark one
		EMISSION = vec3(0.42, 0.86, 1.0);
#endif
	}
	vec4 a = air(world, CAMERA_POSITION_WORLD);
	a.a *= (1.0 - glow * 0.35) * (1.0 - 0.30 * min(warp, 1.0));
	FOG = a;
#endif
}

#ifndef THROUGH
void light() {
	float l = clamp(dot(NORMAL, LIGHT) * 0.5 + 0.5, 0.0, 1.0);
	float k = bands(smoothstep(0.25, 0.95, l) * mix(0.62, 1.0, step(0.5, ATTENUATION)));
	DIFFUSE_LIGHT += (shell > 0.5 ? vec3(0.0) : shade_tint.rgb * 0.34 * (1.0 - k) + LIGHT_COLOR * k * 0.36);
}
#endif
