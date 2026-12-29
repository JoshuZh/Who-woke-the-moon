shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_mix;
global uniform float game_time;
// Where to go: a soft shaft of light that is strongest at the ground, with slow bands going up. You see right through it.
uniform vec4 tint : source_color = vec4(0.36, 1.0, 0.6, 1.0);
varying float high;

void vertex() { high = VERTEX.y + 0.5; }

void fragment() {
	float edge = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	float a = (0.10 + 0.40 * smoothstep(0.45, 0.95, edge)) * pow(1.0 - high, 1.3);
	a += 0.75 * smoothstep(0.045, 0.02, high);
	a += 0.12 * smoothstep(0.80, 1.0, fract(high * 3.0 - game_time * 0.6)) * (1.0 - high);
	ALBEDO = mix(tint.rgb, vec3(1.0), 0.15);
	ALPHA = clamp(a, 0.0, 0.85);
	FOG = vec4(0.0);
}
