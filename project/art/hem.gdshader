shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_mix;
// The end of the place: a curtain of night with stars and slow swirls. Faint from afar, plain to see when you are near.
global uniform vec3 hero_at;
global uniform float game_time;
uniform sampler2D dream : filter_linear_mipmap, repeat_enable;
uniform vec3 color : source_color = vec3(1.0, 0.85, 0.5);
uniform float radius = 130.0;
varying vec3 world;

float dh(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	float up = UV.y, along = UV.x * radius * 6.2832;
	float near = smoothstep(46.0, 6.0, length(world.xz - hero_at.xz));
	float swirl = texture(dream, vec2(along * 0.045 + game_time * 0.006, world.y * 0.07 - game_time * 0.012)).r;
	float fold = 0.5 + 0.5 * sin(along * 0.55 + sin(along * 0.13) * 2.0 + game_time * 0.4);
	vec2 g = vec2(along, world.y - game_time * 0.25) * 0.9, id = floor(g), q = abs(fract(g) - 0.5);
	float star = step(0.80, dh(id)) * step(sqrt(q.x) + sqrt(q.y), 0.50) * (0.5 + 0.5 * sin(game_time * 2.0 + dh(id) * 60.0));
	float foot = smoothstep(0.30, 0.0, up);
	float a = (0.05 + 0.40 * near) * pow(1.0 - up, 1.4) * (0.55 + 0.45 * fold) + foot * (0.10 + 0.30 * near);
	vec3 c = mix(vec3(0.10, 0.08, 0.26), color, clamp(foot * 0.9 + smoothstep(0.55, 0.9, swirl) * 0.45 * near, 0.0, 1.0));
	c = mix(c, vec3(1.0, 0.96, 0.85), star);
	ALBEDO = c;
	ALPHA = clamp(max(a, star * near * (1.0 - up) * 0.9), 0.0, 0.92);
	FOG = vec4(0.0);
}
