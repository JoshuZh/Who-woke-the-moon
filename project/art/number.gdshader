shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_test_disabled, depth_draw_never;
// Damage numbers. INSTANCE_CUSTOM: hundreds, the last two digits, age, style (+8 for k, +16 for m). digits: 0-9, k, m, shield in a strip.
uniform sampler2D digits : filter_nearest;
uniform float grow = 1.0;            // the player's number size
uniform bool few = false;            // only the big hits
// where the ink of each glyph starts in the strip, and how wide it is: digits sit side by side, with no gaps
const float L[13] = float[13](5., 50., 84., 124., 165., 205., 244., 285., 324., 364., 407., 441., 484.);
const float W[13] = float[13](28., 19., 31., 31., 28., 28., 31., 28., 31., 31., 26., 38., 33.);
varying flat ivec4 g;
varying flat int cells;
varying flat float age;
varying flat int style;
varying flat float tot;              // the whole width, in strip pixels
global uniform float busy;           // how much of yours is in the air, 0 to 1
void vertex() {
	int hi = int(INSTANCE_CUSTOM.x + 0.5), lo = int(INSTANCE_CUSTOM.y + 0.5), s = int(INSTANCE_CUSTOM.w + 0.5);
	age = INSTANCE_CUSTOM.z; style = s % 8; int suf = s / 8;
	int v = hi * 100 + lo;
	int d[5] = int[5](0, 0, 0, 0, 0); int n = 0;
	if (style == 4) { d[0] = 12; n = 1; }
	else {
		int div = 1000; bool on = false;
		for (int i = 0; i < 4; i++) { int x = (v / div) % 10; if (x > 0 || on || i == 3) { d[n] = x; n++; on = true; } div /= 10; }
		if (suf > 0 && n < 5) { d[n] = 9 + suf; n++; }
	}
	g = ivec4(d[0], d[1], d[2], d[3]); cells = n * 100 + d[4];
	float x = 0.0;
	for (int i = 0; i < 5; i++) { if (i < n) x += W[d[i]] - 2.0; }
	tot = x + 2.0;
	bool small = style == 0 || style == 3;
	float size = length(MODEL_MATRIX[1].xyz) * (style >= 1 && style <= 2 ? 1.0 + 0.8 * exp(-age * 14.0) : 1.0) * (style == 3 ? 0.62 : style == 1 || style == 2 ? 1.19 : 0.85) * (small ? 1.0 - 0.35 * busy : 1.0 - 0.15 * busy);          // in a crowd the big hits stand out
	float dist = length(MODEL_MATRIX[3].xyz - CAMERA_POSITION_WORLD);
	size *= clamp(dist / 14.0, 0.25, 1.8) * 0.52 * grow;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	VERTEX = vec3(VERTEX.x * size * tot / 56.0, VERTEX.y * size, 0.0);
	// when it is very busy half the small numbers stay away (picked by the number and where it is, so each keeps its choice); big hits always show
	float pick = fract(sin(float(v) * 12.9898 + floor(MODEL_MATRIX[3].x * 0.5) * 78.233 + floor(MODEL_MATRIX[3].z * 0.5) * 37.719) * 43758.5453);
	if (small && (few || pick < 0.5 * smoothstep(0.85, 0.95, busy))) VERTEX = vec3(0.0);
}
void fragment() {
	int n = cells / 100; float px = UV.x * tot;
	float v = 0.0, start = 0.0;
	for (int i = 0; i < 5; i++) {
		if (i >= n) break;
		int d = i == 0 ? g.x : i == 1 ? g.y : i == 2 ? g.z : i == 3 ? g.w : cells % 100;
		float o = px - start;
		if (o >= 0.0 && o < W[d]) v = max(v, texture(digits, vec2((L[d] + o) / 520.0, UV.y)).r);          // glyphs share 2 px, so their outlines touch
		start += W[d] - 2.0;
	}
	if (v < 0.25) discard;
	vec3 c = style == 0 ? vec3(1.0) : style == 1 ? vec3(1.0, 0.82, 0.22) : style == 2 ? vec3(1.0, 0.42, 0.30) : style == 3 ? vec3(1.0, 0.62, 0.30) : vec3(0.6, 0.85, 1.0);
	ALBEDO = v > 0.75 ? c * (1.0 - 0.12 * UV.y) : vec3(0.13, 0.07, 0.22);
	ALPHA = (1.0 - smoothstep(0.5, 0.75, age)) * (style == 0 || style == 3 ? 1.0 - 0.45 * busy : 1.0);
	FOG = vec4(0.0);
}
