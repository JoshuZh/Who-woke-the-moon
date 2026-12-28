shader_type sky;
#include "res://art/moonface.gdshaderinc"
#include "res://art/sunface.gdshaderinc"
uniform bool sunny = false;           // by day the sun is up instead
uniform vec3 top : source_color;
uniform vec3 low : source_color;
uniform vec3 haze : source_color;
uniform vec3 sun : source_color;
uniform vec3 cloud : source_color = vec3(0.9, 0.94, 1.0);
uniform float cloudy = 0.94;
uniform vec3 dust : source_color = vec3(0.6, 0.5, 0.9);
uniform sampler2D heaven : filter_linear, repeat_enable;
uniform float stars = 0.3;
uniform vec3 moon_dir = vec3(0.0, 0.42, -0.9);
uniform float moon_size = 0.30;
uniform float hide_moon = 0.0;
uniform float still = 0.0;            // for pictures: never caught mid-blink
global uniform float moon_open;
global uniform vec3 sun_dir;

void sky() {
	vec3 d = EYEDIR;
	float h = clamp(d.y, 0.0, 1.0);
	vec3 c = mix(low, top, pow(smoothstep(0.0, 0.75, h), 0.8));
	c = mix(haze, c, smoothstep(-0.02, 0.24, d.y));
	float s = max(dot(d, sun_dir), 0.0);
	c += sun * (pow(s, 6.0) * 0.22 + pow(s, 90.0) * 0.35);
	// the painted sky (tools/heaven.py): currents of night air, then a far and a near bank of clouds in six shades
	vec2 at = vec2(atan(d.x, d.z) / 6.2831853, 1.0 - asin(clamp(d.y, 0.0, 1.0)) / 1.3090);
	float over = smoothstep(0.0, 0.16, at.y), up_ = smoothstep(0.04, 0.35, d.y);          // the picture ends before the top does
	float flow = textureLod(heaven, at + vec2(TIME * 0.0011, 0.0), 0.0).b, big = textureLod(heaven, vec2(at.x - TIME * 0.0006 + 0.31, at.y * 0.45 + 0.2), 0.0).b;
	float band = floor(clamp(flow * 0.65 + big * 0.5 - 0.08, 0.0, 1.0) * 6.0) / 6.0;
	c = mix(c, mix(c * 0.80, mix(c, dust, 0.42) * 1.16, band), over * up_ * 0.85);
	vec2 sway = vec2(flow - 0.5, big - 0.5) * vec2(0.0035, 0.007);          // they never keep quite still
	for (float i = 0.0; i < 2.0; i++) {
		vec2 q = i < 0.5 ? vec2(at.x * 1.0 + 0.43 + TIME * 0.0005, (at.y - 0.12) * 1.0) : vec2(at.x + TIME * 0.0012, at.y + 0.01);
		if (q.y <= 0.0) continue;
		vec3 t = textureLod(heaven, vec2(i < 0.5 ? -q.x : q.x, min(q.y, 0.999)) + sway, 0.0).rgb;
		float k = floor(clamp(t.r + (flow - 0.5) * 0.10, 0.0, 0.999) * 6.0) / 5.0;
		vec3 deep = mix(mix(low, top, 0.55), dust, 0.18) * 0.92, lit = mix(cloud, mix(sun, vec3(1.0), 0.4), 0.45);
		vec3 puff = k < 0.5 ? mix(deep, mix(cloud, low, 0.35), k * 2.0) : mix(mix(cloud, low, 0.35), lit, k * 2.0 - 1.0);
		if (i < 0.5) puff = mix(puff, c, 0.55);
		puff = mix(haze, puff, smoothstep(-0.03, 0.22, d.y));
		c = mix(c, puff, cloudy * smoothstep(0.35, 0.65, t.g) * over);
	}
	vec2 g = floor(vec2(atan(d.x, d.z) * 170.0, d.y * 200.0));
	vec3 g3 = fract(vec3(g.xyx) * 0.1031); g3 += dot(g3, g3.yzx + 33.33); float st = fract((g3.x + g3.y) * g3.z);
	if (st > 0.994) c += vec3(1.0, 0.95, 0.85) * stars * smoothstep(0.1, 0.5, d.y) * (0.6 + 0.4 * sin(TIME * 2.0 + st * 900.0));
	vec3 f = normalize(moon_dir), r = normalize(cross(f, vec3(0, 1, 0))), up = cross(r, f);
	float a = dot(d, f);
	if (a > 0.0 && hide_moon < 0.5) {
		vec2 q = vec2(dot(d, r), dot(d, up)) / a / moon_size;
		float l = length(q);
		vec3 halo = mix(vec3(1.0, 0.92, 0.7), vec3(1.0, 0.45, 0.35), moon_open);
		c += halo * exp(-max(l - 1.0, 0.0) * 2.6) * 0.42;
		c += halo * smoothstep(0.05, 0.0, abs(l - 1.42 - sin(TIME * 0.4) * 0.04)) * 0.10;
		if (sunny) {
			float an = atan(q.x, q.y) + TIME * 0.10, ray = 1.12 + 0.42 * abs(fract(an * 14.0 / 6.2831853) - 0.5) * 2.0 * (0.75 + 0.25 * step(0.5, fract(an * 7.0 / 6.2831853)));
			if (l < ray) c = mix(vec3(1.0, 0.62, 0.20), vec3(1.0, 0.85, 0.35), step(l, ray - 0.10));
			if (l < 1.0) c = sunface(q, 0.0, still > 0.5 ? 0.5 : TIME);
		} else if (l < 1.0) { vec4 m = moonface(q, moon_open, vec2(sin(TIME * 0.3) * 0.5, -0.6), still > 0.5 ? 0.5 : TIME); c = mix(m.rgb, haze, 0.10 + 0.22 * smoothstep(0.35, 0.05, d.y)); }
	}
	COLOR = c;
}
