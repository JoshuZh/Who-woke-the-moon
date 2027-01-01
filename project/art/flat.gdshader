shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_mix;
global uniform float game_time;      // stands still while a menu is open
// Things that lie on the ground and follow it: warnings, rings, honks, steam, shadows. The mesh is a unit disc of many rings.
uniform sampler2D heights : filter_linear, repeat_disable;
uniform vec3 field = vec3(1.0, 0.0, 0.0);       // 1 / size, origin, lift
uniform int kind = 0;                            // 0 from the instance, 1 ring, 2 cone, 3 blob, 4 steam, 5 marker, 6 jam (cosine is which splat), 7 torchlight
uniform vec4 tint : source_color = vec4(1.0);
uniform float t = 0.0;
uniform float cosine = 0.5;
uniform bool one = true;
uniform float conform = 1.0;
global uniform vec4 warn;            // one colour for every attack, if the player wants that (a = 1)
uniform vec4 safe = vec4(0.25, 0.95, 0.80, 1.0);          // the safe colour: set from the colour-blind help (main.apply_options)
uniform float calm = 0.0;            // Softer lights: slower flicker
global uniform float solid;
global uniform float busy;           // how much of yours is in the air, 0 to 1
varying flat vec4 st;
varying vec2 q;

void vertex() {
	st = one ? vec4(t) : INSTANCE_CUSTOM;
	q = VERTEX.xz;
	if (kind == 8) { q *= length(q) / max(max(abs(q.x), abs(q.y)), 0.0001); VERTEX.xz = q; }          // a lane has corners
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float g = texture(heights, (w.xz - field.y) * field.x).r;
	w.y = mix(w.y, max(g, w.y - 6.0), conform) + field.z;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
}

float n2(vec2 p) { return fract(sin(dot(floor(p), vec2(12.98, 78.23))) * 43758.5); }

void fragment() {
	float r = length(q), a = atan(q.x, q.y);
	vec2 px = floor(q * max(26.0, length(MODEL_MATRIX[0].xyz) * 3.4)) / max(26.0, length(MODEL_MATRIX[0].xyz) * 3.4);
	float rp = length(px);
	vec4 c = tint;
	if (kind == 0) {                  // a warning that fills up, then goes off. st: age, delay, life, kind
		float f = clamp(st.x / max(st.y, 0.01), 0.0, 1.0), after = st.x - st.y, later = step(8.0, st.w), what = st.w - later * 8.0;          // later: another one on this spot goes off first
		vec3 col = what < 0.5 ? vec3(1.0, 0.25, 0.12) : what < 1.5 ? vec3(1.0, 0.30, 0.12) : what < 2.5 ? vec3(1.0, 0.16, 0.34) : what < 3.5 ? vec3(0.94, 0.12, 0.30) : safe.rgb;          // danger is hot, safe is cool, and their shapes differ too
		if (what < 3.5) col = mix(col, warn.rgb, warn.a);          // the green one is a safe place
		float edge = smoothstep(0.875, 0.89, r) * step(r, 0.955), ink = step(0.955, r) * step(r, 1.0);          // a pale line and a dark one: it shows on every ground
		float fill = step(rp, f) * 0.30;
		float dash = step(0.0, sin(a * 14.0 + game_time * 3.0)) * smoothstep(0.80, 0.82, r) * step(r, 0.86) * 0.6;
		c = vec4(mix(mix(col, vec3(1.0, 0.95, 0.88), edge * (what > 3.5 ? 0.70 : 0.08)), col * 0.14, ink), max(max(max(edge, fill), dash), ink * 0.82) + 0.14);          // a pale rim round a safe place, a strong one round danger: they differ in lightness too
		float good = step(3.5, what);
		float inward = good * smoothstep(0.035, 0.0, abs(fract(r * 2.5 + game_time * 0.8) - 0.5) - 0.44) * step(r, 0.80) * 0.55;          // safe: rings that flow inward, "come here"
		float hatch = (1.0 - good) * step(0.5, fract((px.x + px.y) * 5.0)) * step(rp, f) * 0.16;          // danger: diagonal hatching in the fill
		float inside = step(rp, f) * (1.0 - step(0.875, r));          // the filled part: pale and fuller where it is safe, darker where it is not, so lightness tells them apart too
		c.rgb = mix(c.rgb, good > 0.5 ? mix(c.rgb, vec3(1.0), 0.35) : c.rgb * 0.7, inside);
		c.a = max(c.a, inside * (good > 0.5 ? 0.54 : 0.0));
		c.rgb = mix(c.rgb, c.rgb * 0.55, hatch); c.a = max(c.a, inward + hatch);
		if (later > 0.5) c = vec4(col * 0.8, 0.30 * max(edge, ink) + 0.05);
		if (after > 0.0) { float k = 1.0 - clamp(after / 0.25, 0.0, 1.0); c = st.z > 0.0 ? vec4(mix(col, vec3(1.0, 0.95, 0.6), n2(px * 20.0 + floor(game_time * mix(3.0, 1.5, calm)))), 0.62 * step(0.35, n2(px * 13.0 + floor(game_time * mix(2.5, 1.2, calm))) + (1.0 - rp) * 0.4) * clamp((st.y + st.z - st.x) * 4.0, 0.0, 1.0)) : vec4(mix(col, vec3(1.0, 0.96, 0.8), 0.45), k * 0.55); }          // it goes off: a warm glow, not a white flash
	} else if (kind == 1) {
		float w = 0.13 * (1.0 - t) + 0.02, d = abs(rp - t * (1.0 - w));
		c.a *= smoothstep(w, w * 0.55, d) * (1.0 - t * t) * smoothstep(0.0, 0.15, t);
		c.rgb = mix(c.rgb, vec3(1.0), smoothstep(w * 0.4, 0.0, d) * 0.35);
	} else if (kind == 2) {
		if (cosine > -0.99 && q.y / max(r, 0.001) < cosine) discard;
		float k = 0.0;
		for (int i = 0; i < 3; i++) { float at = t * 1.25 - float(i) * 0.17; if (at > 0.0 && at < 1.0) k = max(k, smoothstep(0.075, 0.045, abs(rp - at)) * (1.0 - at * 0.6)); }
		c.a *= k * (1.0 - smoothstep(0.75, 1.0, t)) ;
	} else if (kind == 3) {
		c.a *= smoothstep(1.0, 0.4, r);
	} else if (kind == 4) {
		float puff = n2(px * 9.0 + floor(game_time * mix(3.0, 1.5, calm))) * 0.5 + 0.5 * sin(rp * 9.0 - st.x * 7.0 + a * 3.0);
		c.a *= step(0.22, puff + 0.5 * (1.0 - rp)) * step(r, 0.97) * st.y * 0.52;
		c.rgb = mix(c.rgb, vec3(1.0), smoothstep(0.84, 0.90, r));
		if (r > 0.90) c.a = st.y * 0.85 * step(r, 0.97);
	} else if (kind == 6) {
		float edge = 0.66 + 0.13 * sin(a * 3.0 + cosine * 7.0) + 0.10 * sin(a * 5.0 - cosine * 11.0) + 0.06 * sin(a * 9.0 + cosine * 5.0);
		vec2 h1 = q - vec2(sin(cosine * 9.0), cos(cosine * 9.0)) * 0.88;
		float d = min(r - edge, length(h1) - 0.09);
		c.a *= step(d, 0.0) * 0.92;
		c.rgb = mix(c.rgb, c.rgb * 0.45, step(-0.05, d));
		c.rgb = mix(c.rgb, vec3(1.0, 0.62, 0.72), step(d, -0.14) * step(-0.21, d) * step(0.1, sin(a + 0.6)));
		c.rgb = mix(c.rgb, vec3(1.0, 0.86, 0.55), step(length(fract(q * 6.0) - 0.5), 0.16) * step(0.62, n2(q * 6.0 + cosine * 40.0)) * step(d, -0.16));
	} else if (kind == 7) {
		float side = (q.y / max(r, 0.001) - cosine) / (1.0 - cosine);
		// a clear, still pool of light: the same all over, a pale rim where it ends, and no edge anywhere that crawls
		float reach = smoothstep(0.0, 0.04, side) * (1.0 - smoothstep(0.955, 1.0, r)), rim = max(1.0 - smoothstep(0.03, 0.13, side), smoothstep(0.90, 0.955, r));
		c.rgb = mix(c.rgb, vec3(1.0, 0.98, 0.84), rim * 0.8);
		c.a *= reach * smoothstep(0.05, 0.16, r) * mix(0.34, 0.80, rim) * mix(0.72, 1.0, solid);
	} else if (kind == 8) {          // where something is about to rush along: fat arrows that run the way it will go. cosine: how many rows side by side, and after the point which of them stays empty
		vec3 col = mix(vec3(0.86, 0.10, 0.16), warn.rgb * 0.8, warn.a), dark = col * 0.22;
		float rows = max(1.0, floor(cosine)), hole = floor(fract(cosine) * 100.0 + 0.5) - 1.0, at = (q.x * 0.5 + 0.5) * rows, me = min(floor(at), rows - 1.0);
		float wide = length(MODEL_MATRIX[0].xyz) / rows, along = q.y * length(MODEL_MATRIX[2].xyz), x = abs(at - me - 0.5) * 2.0 * wide;
		float gap = max(1.9, wide * 1.35) * (rows > 1.5 ? 1.8 : 1.0), ph = fract((along + x * 0.95) / gap - t * (rows > 1.5 ? 2.5 : 3.0)) * gap, thick = gap * (rows > 1.5 ? 0.32 : 0.46), rim = min(0.20, wide * 0.16);
		float side = wide - x, end = (1.0 - abs(q.y)) * length(MODEL_MATRIX[2].xyz), head = wide * 0.80 - x;
		float arrow = step(rim, ph) * step(ph, thick - rim) * step(rim, head), shade = step(ph, thick) * step(0.0, head);
		float line = step(min(side, end), rim * 1.3), come = step(q.y * 0.5 + 0.5, t * 1.15);
		c = vec4(mix(col, dark, shade), mix(0.42 + 0.20 * come, 0.80, shade));
		c = mix(c, vec4(mix(col, vec3(1.0, 0.90, 0.62), 0.55), 0.92), line);
		c = mix(c, vec4(mix(vec3(1.0, 0.93, 0.62), warn.rgb, warn.a * 0.35), 0.98), arrow);
		if (me == hole) c = vec4(mix(safe.rgb, vec3(1.0), 0.15), 0.10 + 0.55 * line);          // the safe colour, here too
		c.a *= smoothstep(0.0, 0.10, t) * (1.0 - smoothstep(0.90, 1.0, t));
	} else if (kind == 9) {          // where the moon looks. t: how long it has had you
		float edge = smoothstep(0.88, 0.91, r) * step(r, 0.99), inner = smoothstep(0.78, 0.80, r) * step(r, 0.82) * step(0.0, sin(a * 18.0 + game_time * 2.0));
		c = vec4(mix(c.rgb, vec3(1.0), 0.3), 0.26 + edge * 0.7 + inner * 0.45);
		c.rgb = mix(c.rgb, vec3(1.0, 0.3, 0.25), t * step(rp, t));
	} else {
		float e = step(0.86, r) * step(r, 1.0) * step(0.2, abs(sin(a * 3.0 + game_time * 1.5)));
		c.a *= max(e, (1.0 - r) * 0.25);
	}
	if (kind == 1 || kind == 2 || kind == 4) c.rgb = mix(c.rgb, vec3(0.90, 0.82, 0.96), 0.6 * busy);
	if (kind == 1 || kind == 2 || kind == 4) c.a *= (1.0 - 0.72 * busy) * mix(0.12, 1.0, solid);          // yours make room for theirs
	if (r > 1.0 && kind != 8 || c.a < 0.01) discard;
	ALBEDO = c.rgb;
	ALPHA = clamp(c.a, 0.0, 1.0);
	FOG = vec4(0.0);
}
