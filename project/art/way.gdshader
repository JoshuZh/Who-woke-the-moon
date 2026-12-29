shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// What you see through a gate: the place behind it, deeper than the gate is, inside a slow whirl. Shut: only dark, and somebody snoring.
#include "res://art/air.gdshaderinc"
uniform sampler2D view : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D dream : filter_linear_mipmap, repeat_enable;
uniform vec3 glow : source_color = vec3(1.0);
uniform vec3 deep : source_color = vec3(0.1, 0.05, 0.25);
uniform bool arch = false;           // a doorway, or a round hole
uniform float open = 1.0;            // 0 shut, 1 open
varying vec3 at;
varying vec3 world;

void vertex() { at = VERTEX; world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

float hole(vec2 p) {                 // how far inside the way through, in metres
	float r = length(p);
	if (!arch) return 2.32 - r;
	return p.y > 0.6 ? 2.50 - length(vec2(p.x, p.y - 0.6) * vec2(1.0, 1.06)) : min(2.50 - abs(p.x), p.y + 2.85);
}

void fragment() {
	vec2 p = at.xy;
	float turn = atan(p.y, p.x), wob = texture(dream, vec2(cos(turn), sin(turn)) * 0.12 + game_time * 0.02).r;
	float in_ = hole(p) - 0.10 * wob;
	if (in_ < 0.0) discard;
	vec3 d = normalize((inverse(MODEL_MATRIX) * vec4(world - CAMERA_POSITION_WORLD, 0.0)).xyz);
	vec2 far = p * 0.80 + d.xy / max(abs(d.z), 0.25) * 1.15;                                       // it lies a good way behind the gate
	float whirl = smoothstep(0.75, 0.0, in_);
	float a = whirl * (0.55 + 0.25 * sin(game_time * 0.8));
	far = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * far;
	far += (texture(dream, p * 0.03 + game_time * 0.02).rg - 0.5) * 0.10;
	vec2 uv = clamp(vec2(0.5 + far.x * (FRONT_FACING ? 1.0 : -1.0) / 6.4, 0.5 - far.y / 6.4), 0.01, 0.99);
	vec3 c = texture(view, uv).rgb * 1.06;
	float ring = smoothstep(0.62, 0.0, in_), line = texture(dream, vec2(cos(turn + in_ * 1.4 - game_time * 0.5), sin(turn + in_ * 1.4 - game_time * 0.5)) * 0.16 + in_ * 0.06).r;
	c = mix(c, glow, ring * (0.35 + 0.65 * smoothstep(0.45, 0.62, line)));
	c += glow * smoothstep(0.10, 0.0, in_) * 0.6;
	float s = texture(dream, p * 0.045 + vec2(sin(turn + length(p) * 1.6 - game_time * 0.4), cos(turn + length(p) * 1.6 - game_time * 0.4)) * 0.05).r;
	vec3 night = mix(deep * 0.22, mix(deep, vec3(0.16, 0.10, 0.36), 0.7) * 0.8, smoothstep(0.40, 0.75, s)) + glow * 0.10 * ring;
	ALBEDO = mix(night, c, open);
	FOG = air(world, CAMERA_POSITION_WORLD) * vec4(1.0, 1.0, 1.0, 0.6);
}
