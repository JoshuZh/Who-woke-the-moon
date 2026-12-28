global uniform float game_time;      // stands still while a menu is open
// What a jump does not save you from. INSTANCE_CUSTOM: age, delay, life, colour. Two shapes:
// a column of moonlight that comes down from the sky, or (ball) a bubble in the air that fills up and bursts.
uniform bool ball = false;
global uniform vec4 warn;            // one colour for every attack, if the player wants that (a = 1)
varying flat vec4 st;
varying vec3 v0;
varying float high;

float h2(vec2 p) { return fract(sin(dot(floor(p), vec2(12.98, 78.23))) * 43758.5); }

void vertex() {
	st = INSTANCE_CUSTOM;
	float f = clamp(st.x / max(st.y, 0.01), 0.0, 1.0), after = st.x - st.y, end = clamp((after - st.z) / 0.25, 0.0, 1.0);
	if (!ball) VERTEX.y += 0.5;          // it stands on its foot
	v0 = VERTEX;
	high = (MODEL_MATRIX * vec4(VERTEX, 0.0)).y;
	float w = after < 0.0 ? (ball ? 1.0 : 0.10 + 0.16 * f * f) : ball ? 1.0 + after * 0.9 : (1.0 + 0.30 * exp(-after * 16.0)) * (1.0 - end * end);
	if (ball) VERTEX *= w * (after < 0.0 ? smoothstep(0.0, 0.12, f) * (1.0 + 0.03 * sin(game_time * 30.0) * f) : 1.0);
	else { VERTEX.xz *= w; if (after < 0.0) VERTEX.y = mix(1.0, VERTEX.y, clamp(f * 3.0, 0.0, 1.0)); }          // it reaches down first
}

vec3 colour(float k) {
	vec3 c = k < 0.5 ? vec3(1.0, 0.30, 0.36) : k < 1.5 ? vec3(1.0, 0.48, 0.28) : k < 2.5 ? vec3(1.0, 0.34, 0.58) : k < 3.5 ? vec3(0.92, 0.28, 0.62) : k < 4.5 ? vec3(1.0, 0.52, 0.36) : vec3(0.98, 0.42, 0.66);          // all of them reds: green is safe
	return mix(c, warn.rgb, warn.a);
}

void fragment() {
	float k = clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0), rho = sqrt(1.0 - k * k);
	float f = clamp(st.x / max(st.y, 0.01), 0.0, 1.0), after = st.x - st.y, end = clamp((after - st.z) / 0.25, 0.0, 1.0);
	vec3 c = colour(st.w);
	if (ball) c = mix(c, mix(vec3(1.0, 0.10, 0.16), warn.rgb, warn.a), 0.75);          // like every shot of theirs
	float a;
	if (ball) {
		float turn = atan(v0.x, v0.z);
		if (after < 0.0) {          // a dashed shell as big as it will be, and a heart that grows into it
			float shell = step(0.90, rho) * step(-0.25, sin(turn * 12.0 + v0.y * 7.0 + game_time * 4.0));
			float heart = step(rho, f * 0.92);
			a = max(shell * 0.95, heart * mix(0.16, 0.50, step(f * 0.92 - 0.10, rho)) + 0.06);
			c = mix(c, vec3(1.0), shell * 0.55 + step(0.82, f) * step(0.5, fract(game_time * 9.0)) * 0.45);
		} else {
			float t = clamp(after / 0.25, 0.0, 1.0);
			a = (1.0 - t) * mix(0.35, 0.9, smoothstep(0.4, 0.9, rho)) * step(t * 0.9, rho + 0.15 * h2(vec2(turn * 6.0, v0.y * 6.0)));
			c = mix(vec3(1.0, 0.98, 0.90), c, t);
		}
	} else {
		float edge = 1.0 - floor(k * 4.0 + 0.5) / 4.0, fade = smoothstep(46.0, 24.0, high);
		if (after < 0.0) {          // a thread of light with bright beads running down it, faster and faster
			float bead = step(0.72, fract(high * 0.16 + game_time * (1.2 + 3.0 * f)));
			a = (0.22 + 0.38 * f + bead * 0.35) * (1.0 - edge * 0.7);
			c = mix(c, vec3(1.0), 0.35 + 0.5 * bead);
		} else {
			vec2 q = vec2(atan(v0.x, v0.z) * 2.6, high * 0.55 + game_time * 11.0);
			float curl = sin(q.x * 2.0 + sin(q.y * 1.3) * 1.6 + q.y), fleck = step(0.90, h2(vec2(q.x * 3.0, q.y * 2.0)));
			a = mix(0.50, 0.80, step(0.45, edge)) + step(0.55, curl) * 0.10;
			c = mix(vec3(1.0, 0.99, 0.94), c, smoothstep(0.10, 0.75, edge + step(0.55, curl) * 0.16));
			c = mix(c, vec3(1.0), fleck * 0.8);
			a = min(a, 1.0) * (1.0 - end);
		}
		a *= fade;
	}
	a *= mix(0.12, 1.0, smoothstep(1.5, 7.0, length(VERTEX)));          // never a wall of light in your face
	ALBEDO = c;
	ALPHA = a;
	FOG = vec4(0.0);
}
