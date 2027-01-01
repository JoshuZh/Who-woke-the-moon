shader_type spatial;
render_mode specular_disabled;
// Rocks, arches and islands: made of the same dream as the ground they stand on.
#include "res://art/air.gdshaderinc"
#include "res://art/dream.gdshaderinc"
#include "res://art/warp.gdshaderinc"
varying vec3 world;
varying vec3 wn;
varying flat float size;

void vertex() {
	if (warp > 0.0) VERTEX = warped(VERTEX, game_time + MODEL_MATRIX[3].x);
	size = max(1.0, length(MODEL_MATRIX[1].xyz) * 0.55);
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	broad = broad_at(world.xz / size);
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	if (!IN_SHADOW_PASS && prop_window(world, CAMERA_POSITION_WORLD, FRAGCOORD.xy, 2.8)) discard;          // rocks and arches fade down to your feet too
	if (length(VERTEX) < 2.6 && sieve(FRAGCOORD.xy) > (length(VERTEX) - 0.9) / 1.7) discard;      // never a wall in your face
	vec3 V = normalize(VIEW), shine;
	NORMAL = facet(VERTEX, V, normalize(NORMAL), 0.8);
	vec3 up = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	ALBEDO = land(world / size, normalize(mix(normalize(wn), up, 0.5) + vec3(0.0, 0.12, 0.0)), 0.0, TIME, shine);
	EMISSION = shine;
	ROUGHNESS = 1.0;
	vec4 far = air(world, CAMERA_POSITION_WORLD);
	far.a *= 1.0 - 0.30 * min(warp, 1.0);
	FOG = far;
}

void light() {
	float k = bands(clamp(dot(NORMAL, LIGHT) * 0.55 + 0.45, 0.0, 1.0)) * mix(0.35, 1.0, smoothstep(0.35, 0.65, ATTENUATION));
	DIFFUSE_LIGHT += shade_tint.rgb * 0.32 * (1.0 - k) + LIGHT_COLOR * k * 0.135;
}
