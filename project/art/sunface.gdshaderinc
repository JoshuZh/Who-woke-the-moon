// The sun's face on a disc, -1 to 1. angry: 0 behind its sunglasses, 1 looking over them.
vec3 sunface(vec2 q, float angry, float t) {
	q = (floor(q * 190.0) + 0.5) / 190.0;
	float r = length(q), a = atan(q.x, q.y);
	vec3 c = mix(vec3(1.0, 0.86, 0.32), vec3(1.0, 0.55, 0.24), angry * 0.7);
	float lick = sin(a * 9.0 + sin(r * 12.0 - t * 1.4) * 1.3 + t * 0.5);
	c = mix(c, vec3(1.0, 0.66, 0.20), smoothstep(0.66, 0.70, r + lick * 0.09));
	c = mix(c, vec3(1.0, 0.48, 0.18), smoothstep(0.86, 0.89, r + lick * 0.07));
	c = mix(c, vec3(1.0, 0.97, 0.72), step(length(q - vec2(-0.30, 0.52)), 0.13));
	vec2 e = vec2(abs(q.x), q.y);
	if (length((e - vec2(0.56, -0.20)) / vec2(0.15, 0.10)) < 1.0) c = mix(c, vec3(1.0, 0.36, 0.34), 0.55);
	// eyes, seen when the glasses slide down
	if (angry > 0.1) {
		vec2 w = (e - vec2(0.31, 0.27)) / vec2(0.19, 0.17);
		if (length(w) < 1.0 && w.y < 0.55 - w.x * -0.5) { c = vec3(1.0, 0.98, 0.90); if (length(w - vec2(0.0, -0.1)) < 0.42) c = vec3(0.90, 0.20, 0.16); if (length(w - vec2(0.0, -0.1)) < 0.20) c = vec3(0.12, 0.04, 0.10); }
		else if (length(w) < 1.15) c = vec3(0.45, 0.14, 0.16);
		if (e.x > 0.10 && e.x < 0.54 && abs(e.y - 0.40 - (e.x - 0.3) * 0.55) < 0.045) c = vec3(0.55, 0.16, 0.12);
	}
	// the sunglasses
	float gy = 0.18 - angry * 0.20;
	vec2 g = (e - vec2(0.33, gy)) / vec2(0.27, 0.19);
	float lens = pow(abs(g.x), 3.0) + pow(abs(g.y), 3.0) * (g.y > 0.0 ? 1.0 : 0.75);
	if (lens < 1.0) { c = mix(vec3(0.10, 0.07, 0.22), vec3(0.55, 0.20, 0.42), smoothstep(0.5, -0.9, g.y)); float s = q.x * 0.8 + q.y; if (abs(fract(s * 1.6 - t * 0.08) - 0.5) < 0.06) c = vec3(1.0, 0.92, 0.95); }
	else if (lens < 1.45 || (e.x < 0.10 && abs(q.y - gy - 0.09) < 0.035) || (e.x > 0.55 && r < 0.985 && abs(q.y - gy - 0.10) < 0.035)) c = vec3(0.09, 0.05, 0.15);
	// far too many teeth
	vec2 m = q - vec2(0.0, -0.40);
	float curve = m.y - m.x * m.x * 0.62;
	float hw = 0.44, hh = mix(0.10, 0.17, angry) * (1.0 - pow(abs(m.x) / hw, 2.4));
	if (abs(m.x) < hw && abs(curve) < hh) { c = vec3(1.0, 0.99, 0.92); if (abs(fract(m.x * 7.5) - 0.5) > 0.44 || abs(curve) < 0.013) c = vec3(0.45, 0.16, 0.20); }
	else if (abs(m.x) < hw + 0.035 && abs(curve) < hh + 0.035) c = vec3(0.45, 0.16, 0.20);
	return c;
}
