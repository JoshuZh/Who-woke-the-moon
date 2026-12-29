shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Puffs and sparks: small squares that always face you.
uniform int kind = 0;
global uniform float solid;
global uniform float busy;           // how much of yours is in the air, 0 to 1
varying vec4 c;
varying float k;
void vertex() {
	c = COLOR; k = INSTANCE_CUSTOM.y;
	float s = length(MODEL_MATRIX[1].xyz);
	float a = kind == 2 ? 0.785 : INSTANCE_CUSTOM.x;
	vec2 v = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * VERTEX.xy * s;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	VERTEX = vec3(v, 0.0);
}
void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	q = (floor(q * 6.0) + 0.5) / 6.0;
	float r = length(q);
	if (kind == 0 && r > 0.35 + 0.65 * k) discard;
	if (kind == 2 && abs(q.x) + abs(q.y) * 0.4 > 0.9 * k) discard;
	ALBEDO = kind == 0 ? c.rgb * (q.y > 0.0 ? 1.0 : 0.86) : mix(c.rgb, vec3(1.0), smoothstep(0.5, 0.0, r));
	ALPHA = kind == 0 ? c.a * (1.0 - 0.68 * busy) * mix(0.25, 1.0, solid) : 1.0;
	FOG = vec4(0.0);
}
