shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_mix;
global uniform float solid;
// Torchlight: Fx.ribbon turned to the camera, narrow at the torch and wide at the end.
uniform vec3 tint : source_color = vec3(1.0, 0.86, 0.5);
uniform float wide = 3.0;
varying vec3 world;
varying float along;
void vertex() {
	vec3 a = (MODEL_MATRIX * vec4(0, 0, 0, 1)).xyz, b = (MODEL_MATRIX * vec4(0, 0, 1, 1)).xyz;
	vec3 p = mix(a, b, VERTEX.z), d = normalize(b - a + vec3(0.0001));
	p += normalize(cross(d, CAMERA_POSITION_WORLD - p)) * VERTEX.x * mix(0.35, wide, VERTEX.z);
	along = VERTEX.z;
	world = p;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(p, 1.0)).xyz;
}
void fragment() {          // the air in the beam: soft and still, brightest at the glass
	float x = abs(UV.x * 2.0 - 1.0);
	float k = (1.0 - smoothstep(0.62, 1.0, x)) * mix(0.62, 0.10, smoothstep(0.0, 0.85, along)) * (1.0 - smoothstep(0.80, 1.0, along)) * smoothstep(0.0, 0.03, along);
	ALBEDO = mix(tint, vec3(1.0, 0.97, 0.82), 1.0 - smoothstep(0.0, 0.5, along));
	ALPHA = k * mix(0.35, 1.0, smoothstep(2.0, 9.0, length(world - CAMERA_POSITION_WORLD))) * mix(0.5, 1.0, solid);
	FOG = vec4(0.0);
}
