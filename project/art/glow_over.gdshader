shader_type spatial;
render_mode unshaded, shadows_disabled, depth_test_disabled, depth_draw_never, blend_mix;
stencil_mode read, compare_equal, 1;
global uniform float game_time;      // stands still while a menu is open
global uniform vec4 warn;            // one colour for every attack, if the player wants that (a = 1)
// The second pass of glow: foes' shots, seen through your own.
uniform float long = 1.0;
varying flat vec3 mid;
varying flat float size;
varying flat float hull;
varying vec3 world;
void vertex() {
	float s = 1.0 + 0.10 * sin(game_time * 7.0 + INSTANCE_CUSTOM.x * 9.0), away = length(MODEL_MATRIX[3].xyz - CAMERA_POSITION_WORLD);
	s *= clamp(away / 7.0, 0.22, 1.0);          // one that already flew past you must not fill the screen
	size = length(MODEL_MATRIX[0].xyz);
	hull = UV2.x;
	float t = game_time * 5.0 + INSTANCE_CUSTOM.x * 2.0, a = sin(t), b = cos(t);          // it rolls
	vec3 v = vec3(VERTEX.x * b - VERTEX.y * a, VERTEX.x * a + VERTEX.y * b, VERTEX.z) * (1.0 + hull * clamp(away * 0.0035 / max(size, 0.01), 0.10, 0.45));
	VERTEX = v * vec3(s, s, s * long);
	size *= s;
	mid = MODEL_MATRIX[3].xyz;
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float rho = length(cross(normalize(world - CAMERA_POSITION_WORLD), mid - CAMERA_POSITION_WORLD)) / max(size, 0.001);
	vec3 hot = mix(vec3(1.0, 0.07, 0.13), warn.rgb, warn.a);
	ALBEDO = hull > 0.5 ? vec3(0.09, 0.01, 0.07) : rho < 0.33 ? vec3(0.10, 0.01, 0.08) : rho < 0.51 ? vec3(1.0, 0.95, 0.86) : hot * (rho > 0.84 ? 0.62 : 1.0);
	ALPHA = 1.0;
	FOG = vec4(0.0);
}
