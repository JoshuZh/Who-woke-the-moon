shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_mix;
global uniform float game_time;
// The look of the moon: a slanted shaft from its face down to the ground. Thin and clear, so that you see everybody in it.
uniform vec4 tint : source_color = vec4(1.0, 0.92, 0.62, 1.0);
uniform float on = 0.0;
varying float along;
varying vec3 v0;

void vertex() { along = UV.y; v0 = VERTEX; }

void fragment() {
	float edge = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	float a = 0.20 + 0.46 * smoothstep(0.55, 0.95, edge);
	float dust = step(0.985, fract(sin(dot(floor(vec2(atan(v0.x, v0.z) * 9.0, v0.y * 160.0 + game_time * 1.5)), vec2(12.98, 78.23))) * 43758.5));
	a += dust * 0.35;
	a *= smoothstep(0.0, 0.30, along) * on * smoothstep(1.0, 6.0, length(VERTEX));
	ALBEDO = mix(tint.rgb, vec3(1.0), 0.20 + 0.6 * dust);
	ALPHA = a;
	FOG = vec4(0.0);
}
