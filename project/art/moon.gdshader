shader_type spatial;
render_mode specular_disabled;
// The moon when it comes down in person.
#include "res://art/air.gdshaderinc"
#include "res://art/moonface.gdshaderinc"
uniform float open = 1.0;
uniform float flash = 0.0;
uniform float ghost = 0.0;          // 0 solid, 1 not there: every other dot is left out
uniform float far_side = 0.0;       // the other face: night blue, cracked, with light inside
uniform vec2 look = vec2(0.0, -0.4);
varying vec3 o;
varying vec3 world;
void vertex() { o = NORMAL; world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (ghost > 0.0 && fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))) < ghost) discard;
	vec3 n = normalize(o);
	vec3 c = n.z > 0.0 ? moonface(vec2(-n.x, n.y) * vec2(-1.0, 1.0) * 1.04, open, look, TIME).rgb : moonface(vec2(3.0, 3.0) + n.xy * 0.2, 0.0, vec2(0.0), 0.0).rgb * (0.7 + 0.3 * mn(n.xy * 9.0));
	if (far_side > 0.5) {
		float l = dot(c, vec3(0.35, 0.45, 0.2));
		vec3 night = mix(vec3(0.07, 0.04, 0.20), vec3(0.50, 0.40, 0.92), l * l);
		vec3 q = n * 3.1;
		float crack = abs(mn(q.xy * 1.7 + q.z) - 0.5) + abs(mn(q.zx * 1.9 + 7.0) - 0.5) * 0.6;
		night = mix(night, vec3(1.0, 0.55, 0.95) * (1.1 + 0.4 * sin(TIME * 4.0 + n.y * 6.0)), 1.0 - smoothstep(0.035, 0.075, crack));
		if (c.r > 0.9 && c.b < 0.4) night = vec3(0.75, 1.0, 0.45);          // its eyes
		c = night * 1.25;
	}
	ALBEDO = c * 0.7;
	float rim = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 2.5);
	EMISSION = c * 0.42 + rim * vec3(1.0, 0.75, 0.5) * 0.5 + vec3(1.0) * flash * 0.6;
	ROUGHNESS = 1.0;
	vec4 a = air(world, CAMERA_POSITION_WORLD); a.a *= 0.4; FOG = a;
}
