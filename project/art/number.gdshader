shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_test_disabled, depth_draw_never;
// Damage numbers. INSTANCE_CUSTOM: hundreds, the last two digits, age, style (+8 for k, +16 for m). digits: 0-9, k, m, shield in a strip.
uniform sampler2D digits : filter_nearest;
varying flat ivec4 g;
varying flat int cells;
varying flat float age;
varying flat int style;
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
	float size = length(MODEL_MATRIX[1].xyz) * (style >= 1 && style <= 2 ? 1.0 + 0.8 * exp(-age * 14.0) : 1.0) * (style == 3 ? 0.62 : 0.85) * (style == 0 || style == 3 ? 1.0 - 0.35 * busy : 1.0 - 0.15 * busy);          // in a crowd the big hits stand out
	float dist = length(MODEL_MATRIX[3].xyz - CAMERA_POSITION_WORLD);
	size *= clamp(dist / 14.0, 0.25, 1.8) * 0.52;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	VERTEX = vec3(VERTEX.x * size * 0.72 * float(n), VERTEX.y * size, 0.0);
}
void fragment() {
	int n = cells / 100; float x = UV.x * float(n); int i = int(x);
	int d = i == 0 ? g.x : i == 1 ? g.y : i == 2 ? g.z : i == 3 ? g.w : cells % 100;
	float v = texture(digits, vec2((float(d) + fract(x)) / 13.0, UV.y)).r;
	if (v < 0.25) discard;
	vec3 c = style == 0 ? vec3(1.0) : style == 1 ? vec3(1.0, 0.82, 0.22) : style == 2 ? vec3(1.0, 0.42, 0.30) : style == 3 ? vec3(1.0, 0.62, 0.30) : vec3(0.6, 0.85, 1.0);
	ALBEDO = v > 0.75 ? c * (1.0 - 0.25 * UV.y) : vec3(0.13, 0.07, 0.22);
	ALPHA = (1.0 - smoothstep(0.5, 0.75, age)) * (style == 0 || style == 3 ? 1.0 - 0.45 * busy : 1.0);
	FOG = vec4(0.0);
}
