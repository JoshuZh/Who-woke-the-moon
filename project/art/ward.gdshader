shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_mix;
global uniform float game_time;      // stands still while a menu is open
// The quilt of light round somebody who is choosing cards: stitched diamonds in that player's colour. You must see the hero through it.
uniform vec3 tint : source_color = vec3(1.0, 0.82, 0.24);
uniform float going = 0.0;           // 1 = about to go: it blinks
varying vec3 v0;

void vertex() { v0 = VERTEX; }

void fragment() {
	vec3 p = normalize(v0);
	float rim = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	vec2 g = vec2(atan(p.x, p.z) / 6.2832 * 12.0 + game_time * 0.12, asin(clamp(p.y, -1.0, 1.0)) * 3.0);
	vec2 d = vec2(g.x + g.y, g.x - g.y);
	vec2 near = abs(fract(d) - 0.5);          // 0.5 on a seam
	float pole = smoothstep(0.96, 0.80, abs(p.y));
	float seam = step(0.455, max(near.x, near.y)) * step(0.35, fract((near.x > near.y ? d.y : d.x) * 5.0));          // stitches
	float knot = step(0.80, near.x + near.y);
	float a = 0.12 + 0.50 * smoothstep(0.50, 0.90, rim) + (seam * 0.65 + knot * 0.75) * pole * (FRONT_FACING ? 1.0 : 0.35);
	a += 0.16 * step(0.88, fract(p.y * 0.5 - game_time * 0.45));          // a slow shine that climbs
	ALBEDO = mix(tint, vec3(1.0), clamp(0.15 + knot * pole * 0.6 + step(0.80, rim) * 0.7, 0.0, 1.0));
	float ink = step(0.93, rim);          // a thin line in a dark shade of its own colour, like everything here
	ALBEDO = mix(ALBEDO, tint * tint * 0.30, ink);
	ALPHA = clamp(a + ink, 0.0, 0.92) * mix(1.0, 0.45 + 0.55 * step(0.5, fract(game_time * 6.0)), going);
	FOG = vec4(0.0);
}
