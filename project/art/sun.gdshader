shader_type spatial;
render_mode specular_disabled;
// The sun when it comes down in person.
#include "res://art/air.gdshaderinc"
#include "res://art/sunface.gdshaderinc"
uniform float open = 0.0;
uniform float flash = 0.0;
uniform float ghost = 0.0;          // 0 solid, 1 not there: every other dot is left out
varying vec3 o;
varying vec3 world;
void vertex() { o = NORMAL; world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (ghost > 0.0 && fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))) < ghost) discard;
	vec3 n = normalize(o);
	vec3 c = n.z > 0.0 ? sunface(vec2(n.x, n.y) * 1.02, open, TIME) : mix(vec3(1.0, 0.72, 0.24), vec3(1.0, 0.50, 0.18), step(0.0, sin(n.x * 14.0 + sin(n.y * 9.0) * 2.0)));
	ALBEDO = c * 0.4;
	float rim = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 2.5);
	EMISSION = c * 0.72 + rim * vec3(1.0, 0.8, 0.4) * 0.5 + vec3(1.0) * flash * 0.5;
	ROUGHNESS = 1.0;
	vec4 a = air(world, CAMERA_POSITION_WORLD); a.a *= 0.3; FOG = a;
}
