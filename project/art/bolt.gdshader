shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_add;
global uniform float game_time;      // stands still while a menu is open
// Beams and lightning: a stretched ribbon that turns to face the camera. The mesh runs 0 to 1 along z.
uniform vec3 tint : source_color = vec3(1.0);
uniform float t = 0.0;
uniform float width = 0.3;
uniform bool jag = false;
uniform bool theirs = false;         // a beam that hurts you never fades
global uniform float solid;
global uniform float busy;           // how much of yours is in the air, 0 to 1
varying vec3 world;
void vertex() {
	vec3 a = (MODEL_MATRIX * vec4(0, 0, 0, 1)).xyz, b = (MODEL_MATRIX * vec4(0, 0, 1, 1)).xyz;
	vec3 p = mix(a, b, VERTEX.z), d = normalize(b - a + vec3(0.0001));
	vec3 s = normalize(cross(d, CAMERA_POSITION_WORLD - p));
	if (jag) { float h = fract(sin(VERTEX.z * 91.7 + floor(game_time * 9.0) * 3.1) * 4375.5) - 0.5; p += (s * h + vec3(0, h * 0.6, 0)) * 1.1 * step(0.01, VERTEX.z) * step(VERTEX.z, 0.99); }
	p += s * VERTEX.x * width * (1.0 - t);
	world = p;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(p, 1.0)).xyz;
}
void fragment() {
	float k = 1.0 - abs(UV.x * 2.0 - 1.0);
	k = floor(k * 4.0 + 0.5) / 4.0;
	ALBEDO = mix(tint, vec3(1.0), smoothstep(0.5, 0.9, k)) * k * (1.0 - t);
	if (!theirs) ALBEDO *= 0.72 * mix(0.22, 1.0, smoothstep(3.0, 13.0, length(world - CAMERA_POSITION_WORLD))) * (1.0 - 0.74 * busy) * mix(0.12, 1.0, solid);
	FOG = vec4(0.0);
}
