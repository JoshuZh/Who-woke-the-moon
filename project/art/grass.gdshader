shader_type spatial;
render_mode cull_disabled, specular_disabled, shadows_disabled;
#include "res://art/air.gdshaderinc"
uniform vec3 low : source_color;
uniform vec3 tip : source_color;
varying vec3 world;
varying float up;

void vertex() {
	up = UV.y;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 root = MODEL_MATRIX[3].xyz;
	float sway = sin(TIME * 1.6 + root.x * 0.35 + root.z * 0.22) * 0.10 + sin(TIME * 3.1 + root.x) * 0.03;
	vec2 away = root.xz - hero_at.xz;
	float near = smoothstep(1.7, 0.3, length(away)) * step(abs(root.y - hero_at.y), 1.5);
	vec2 push = (length(away) > 0.01 ? normalize(away) : vec2(0.0)) * near * 0.55;
	float gone = smoothstep(62.0, 48.0, length(root - CAMERA_POSITION_WORLD));
	w = root + (w - root) * gone;
	w.xz += (vec2(sway, sway * 0.6) + push) * up * up;
	w.y -= near * 0.25 * up;
	world = w;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
	NORMAL = vec3(0, 1, 0);
}

void fragment() {
	ALBEDO = mix(low, tip, floor(up * 3.0) / 2.5) * (0.92 + 0.16 * COLOR.r);
	NORMAL = normalize((VIEW_MATRIX * vec4(0, 1, 0, 0)).xyz);
	ROUGHNESS = 1.0;
	FOG = air(world, CAMERA_POSITION_WORLD);
}
void light() {
	float k = mix(0.18, 1.0, step(0.5, ATTENUATION));
	DIFFUSE_LIGHT += shade_tint.rgb * 0.24 * (1.0 - k) + LIGHT_COLOR * k * 0.135;
}
