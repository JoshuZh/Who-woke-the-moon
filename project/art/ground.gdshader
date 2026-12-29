shader_type spatial;
render_mode specular_disabled;
#include "res://art/air.gdshaderinc"
#include "res://art/dream.gdshaderinc"
uniform vec4 spots[8];          // places with a trodden patch: x, z, radius
uniform sampler2D slopes : filter_linear, repeat_disable;          // how steep, along x and z
uniform float rim_at = 1e6;       // where the place ends: a satin hem with stitches, and night behind it
uniform vec3 rim_color : source_color = vec3(1.0, 0.85, 0.5);
uniform vec3 grid;               // where it starts, how wide a square is, how many
varying vec3 world;

varying float patchy;             // trodden and bare places by chance
varying float close;              // above 0: near one of the spots

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	broad = broad_at(world.xz);
	patchy = textureLod(soft, world.xz * 0.011 + 0.7, 1.0).b;
	close = 0.0;
	for (int i = 0; i < 8; i++) if (spots[i].z > 0.0) close = max(close, step(length(world.xz - spots[i].xy), spots[i].z + 6.0));
}

void fragment() {
	if (!IN_SHADOW_PASS && window(world, CAMERA_POSITION_WORLD, FRAGCOORD.xy, 0.75)) discard;          // small: behind the ground there is only sky
	float worn = 0.0;
	if (close > 0.0) for (int i = 0; i < 8; i++) if (spots[i].z > 0.0) worn = max(worn, 1.0 - smoothstep(spots[i].z * 0.55, spots[i].z, length(world.xz - spots[i].xy)));
	worn = max(worn, smoothstep(0.66, 0.76, patchy) * 0.75);
	vec3 shine;
	vec2 way = texture(slopes, ((world.xz - grid.x) / grid.y + 0.5) / grid.z).rg;          // smoother than the triangles, so the meadow ends in soft curves
	vec3 n = normalize(vec3(way.x, 1.0, way.y));
	ALBEDO = land(world, n, worn, TIME, shine);
	float out_ = length(world.xz) - rim_at;
	if (out_ > -0.4) {
		float along = atan(world.z, world.x) * rim_at, wide = 2.6;
		vec3 satin = rim_color * (0.80 + 0.16 * step(0.5, fract(along / 5.2 + out_ * 0.10)) + 0.12 * smoothstep(0.9, 0.0, abs(out_ - 0.8)));
		float stitch = step(abs(abs(out_ - wide * 0.5) - wide * 0.34), 0.09) * step(0.35, fract(along * 0.85));
		satin = mix(satin, vec3(1.0, 0.98, 0.92), stitch);
		vec3 dark = mix(vec3(0.055, 0.045, 0.14), soil_b * 0.35, 0.25);
		vec2 g = world.xz * 0.8, q = abs(fract(g) - 0.5 - (vec2(dh(floor(g) + 3.1), dh(floor(g) + 7.7)) - 0.5) * 0.6);
		float star = step(0.72, dh(floor(g))) * step(sqrt(q.x) + sqrt(q.y), 0.42);
		float hem = smoothstep(0.0, 0.08, out_) * (1.0 - smoothstep(wide, wide + 0.08, out_)), past = smoothstep(wide, wide + 0.08, out_);
		ALBEDO = mix(mix(ALBEDO * (1.0 - 0.45 * smoothstep(-0.4, 0.0, out_)), satin, hem), dark, past);
		shine = shine * (1.0 - max(hem, past)) + satin * hem * 0.22 + vec3(1.0, 0.93, 0.78) * star * past * (0.55 + 0.45 * sin(TIME * 1.7 + dh(floor(g)) * 90.0));
	}
	EMISSION = shine;
	ROUGHNESS = 1.0;
	NORMAL = facet(VERTEX, normalize(VIEW), normalize(NORMAL), 0.35);
	FOG = air(world, CAMERA_POSITION_WORLD);
}

void light() {
	float k = bands(clamp(dot(NORMAL, LIGHT) * 0.62 + 0.40, 0.0, 1.0)) * mix(0.30, 1.0, smoothstep(0.35, 0.65, ATTENUATION));
	DIFFUSE_LIGHT += shade_tint.rgb * 0.24 * (1.0 - k) + LIGHT_COLOR * k * 0.135;
}
