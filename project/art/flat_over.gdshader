shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, blend_mix;
stencil_mode read, compare_equal, 1;
global uniform float game_time;      // stands still while a menu is open
// The second pass of warnings: seen through your own shots.
// Things that lie on the ground and follow it: warnings, rings, honks, steam, shadows. The mesh is a unit disc of many rings.
uniform sampler2D heights : filter_linear, repeat_disable;
uniform vec3 field = vec3(1.0, 0.0, 0.0);       // 1 / size, origin, lift
uniform int kind = 0;                            // 0 from the instance, 1 ring, 2 cone, 3 blob, 4 steam, 5 marker
uniform vec4 tint : source_color = vec4(1.0);
uniform float t = 0.0;
uniform float cosine = 0.5;
uniform bool one = true;
uniform float conform = 1.0;
global uniform vec4 warn;
uniform vec4 safe = vec4(0.25, 0.95, 0.80, 1.0);          // the safe colour: set from the colour-blind help (main.apply_options)
uniform float calm = 0.0;            // Softer lights: slower flicker
varying flat vec4 st;
varying vec2 q;

void vertex() {
	st = one ? vec4(t) : INSTANCE_CUSTOM;
	q = VERTEX.xz;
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
		float f = clamp(st.x / max(st.y, 0.01), 0.0, 1.0), after = st.x - st.y;
		vec3 col = st.w < 0.5 ? vec3(1.0, 0.25, 0.12) : st.w < 1.5 ? vec3(1.0, 0.30, 0.12) : st.w < 2.5 ? vec3(1.0, 0.16, 0.34) : st.w < 3.5 ? vec3(0.94, 0.12, 0.30) : safe.rgb;          // danger is hot, safe is cool, and their shapes differ too
		if (st.w < 3.5) col = mix(col, warn.rgb, warn.a);          // the green one is a safe place
		float edge = smoothstep(0.875, 0.89, r) * step(r, 0.955), ink = step(0.955, r) * step(r, 1.0);          // a pale line and a dark one: it shows on every ground
		float fill = step(rp, f) * 0.44;
		float dash = step(0.0, sin(a * 14.0 + game_time * 3.0)) * smoothstep(0.80, 0.82, r) * step(r, 0.86) * 0.6;
		c = vec4(mix(mix(col, vec3(1.0, 0.95, 0.88), edge * (st.w > 3.5 ? 0.70 : 0.08)), col * 0.14, ink), max(max(max(edge, fill), dash), ink * 0.82) + 0.14);          // a pale rim round a safe place, a strong one round danger: they differ in lightness too
		float good = step(3.5, st.w);
		float inward = good * smoothstep(0.035, 0.0, abs(fract(r * 2.5 + game_time * 0.8) - 0.5) - 0.44) * step(r, 0.80) * 0.55;          // safe: rings that flow inward, "come here"
		float hatch = (1.0 - good) * step(0.5, fract((px.x + px.y) * 5.0)) * step(rp, f) * 0.16;          // danger: diagonal hatching in the fill
		float inside = step(rp, f) * (1.0 - step(0.875, r));          // the filled part: pale and fuller where it is safe, darker where it is not, so lightness tells them apart too
		c.rgb = mix(c.rgb, good > 0.5 ? mix(c.rgb, vec3(1.0), 0.35) : c.rgb * 0.7, inside);
		c.a = max(c.a, inside * (good > 0.5 ? 0.54 : 0.0));
		c.rgb = mix(c.rgb, c.rgb * 0.55, hatch); c.a = max(c.a, inward + hatch);
		if (after > 0.0) { float k = 1.0 - clamp(after / 0.25, 0.0, 1.0); c = st.z > 0.0 ? vec4(mix(col, vec3(1.0, 0.95, 0.6), n2(px * 20.0 + floor(game_time * mix(3.0, 1.5, calm)))), 0.62 * step(0.35, n2(px * 13.0 + floor(game_time * mix(2.5, 1.2, calm))) + (1.0 - rp) * 0.4) * clamp((st.y + st.z - st.x) * 4.0, 0.0, 1.0)) : vec4(1.0, 0.96, 0.8, k); }
	} else if (kind == 1) {
		float w = 0.20 * (1.0 - t) + 0.02, d = abs(rp - t * (1.0 - w));
		c.a *= smoothstep(w, w * 0.55, d) * (1.0 - t * t);
		c.rgb = mix(c.rgb, vec3(1.0), smoothstep(w * 0.4, 0.0, d) * 0.7);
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
	} else {
		float e = step(0.86, r) * step(r, 1.0) * step(0.2, abs(sin(a * 3.0 + game_time * 1.5)));
		c.a *= max(e, (1.0 - r) * 0.25);
	}
	if (r > 1.0 || c.a < 0.01) discard;
	ALBEDO = c.rgb;
	ALPHA = clamp(c.a, 0.0, 1.0);
	FOG = vec4(0.0);
}
