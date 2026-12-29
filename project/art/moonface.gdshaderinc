// The moon's face on a disc, -1 to 1. open: 0 asleep, 1 wide awake and furious. Returns colour, alpha is how much it glows.
float mh(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.55); }
float mn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(mh(i), mh(i + vec2(1, 0)), f.x), mix(mh(i + vec2(0, 1)), mh(i + vec2(1, 1)), f.x), f.y); }

vec4 moonface(vec2 q, float open, vec2 look, float t) {
	q = (floor(q * 190.0) + 0.5) / 190.0;
	float r = length(q);
	vec3 c = mix(vec3(0.98, 0.90, 0.66), vec3(1.0, 0.72, 0.46), open * 0.65);
	float n = mn(q * 3.0 + 4.0) * 0.6 + mn(q * 7.0) * 0.4;
	c *= 0.86 + 0.24 * floor(n * 5.0) / 4.0;
	vec3 dark = c * vec3(0.74, 0.62, 0.72);
	vec4 cr[7] = vec4[7](vec4(-0.62, 0.42, 0.17, 0.0), vec4(0.55, 0.60, 0.12, 0.0), vec4(0.74, -0.08, 0.13, 0.0), vec4(-0.75, -0.22, 0.10, 0.0), vec4(0.40, -0.70, 0.16, 0.0), vec4(-0.38, -0.76, 0.11, 0.0), vec4(-0.08, 0.78, 0.10, 0.0));
	for (int i = 0; i < 7; i++) {
		float d = length(q - cr[i].xy) / cr[i].z;
		if (d < 1.0) c = mix(dark, c, smoothstep(0.75, 1.0, d) * 0.6);
		else if (d < 1.22 && q.y < cr[i].y) c *= 1.10;
	}
	float shade = smoothstep(0.55, 1.05, length(q - vec2(-0.22, 0.24)));
	c = mix(c, c * vec3(0.62, 0.50, 0.78), floor(shade * 4.0) / 4.0);
	vec2 e = vec2(abs(q.x), q.y);
	// cheeks
	if (length((e - vec2(0.50, -0.20)) / vec2(0.15, 0.10)) < 1.0) c = mix(c, vec3(1.0, 0.45, 0.45), 0.45);
	// eyes: sleepy arcs that turn into wide, veiny eyeballs
	vec2 w = (e - vec2(0.33, 0.10)) / vec2(0.21, 0.19);
	float blink = smoothstep(0.0, 0.06, abs(fract(t * 0.13) - 0.5) * 2.0 - 0.02);
	float lid = mix(-1.0, 1.05, clamp(open * 1.15, 0.0, 1.0)) * blink - (1.0 - blink);
	float slant = open * 0.55 * (0.4 - w.x * 0.6);
	if (length(w) < 1.0) {
		if (w.y < lid - slant && open > 0.03) {
			c = vec3(1.0, 0.98, 0.92);
			float vein = abs(sin(atan(w.y, w.x) * 9.0 + sin(length(w) * 9.0)));
			if (open > 0.5 && length(w) > 0.62 && vein > 0.90) c = vec3(0.95, 0.35, 0.35);
			vec2 l = vec2(q.x > 0.0 ? look.x : -look.x, look.y) * 0.28;
			float p = length((w - l) * vec2(1.0, 0.92));
			if (p < 0.50) c = mix(vec3(0.35, 0.75, 0.95), vec3(1.0, 0.25, 0.25), smoothstep(0.55, 0.85, open));
			if (p < 0.28) c = vec3(0.10, 0.05, 0.18);
			if (length(w - l - vec2(0.12, 0.16)) < 0.10) c = vec3(1.0);
		} else c = dark * 1.12;
		if (abs(w.y - (lid - slant)) < 0.10 || (open <= 0.03 && abs(w.y + 0.45 - w.x * w.x * 0.5 + 0.2) < 0.11)) c = vec3(0.30, 0.18, 0.36);
	} else if (length(w) < 1.14 && open > 0.03) c = vec3(0.30, 0.18, 0.36);
	// brows
	float by = 0.37 + (e.x - 0.33) * mix(-0.15, 0.75, open) + open * -0.02;
	if (abs(e.x - 0.33) < 0.19 && abs(e.y - by) < 0.034) c = vec3(0.42, 0.28, 0.44);
	// nose and mouth
	if (length((q - vec2(0.02, -0.12)) / vec2(0.09, 0.075)) < 1.0) c = mix(c * 1.12, vec3(1.0, 0.7, 0.55), 0.3);
	vec2 m = q - vec2(0.0, -0.44);
	float mw = mix(0.09, 0.32, open), mh2 = mix(0.05 + 0.025 * sin(t * 1.2), 0.15 + 0.015 * sin(t * 13.0) * open, open);
	float md = length(m / vec2(mw, mh2));
	if (md < 1.0) { c = vec3(0.24, 0.10, 0.28); if (open > 0.45 && abs(fract(m.x * 7.0) - 0.5) < 0.42 && abs(m.y) > 0.018) c = vec3(1.0, 0.97, 0.88); }
	else if (md < 1.22) c = mix(c, vec3(0.42, 0.28, 0.44), 0.8);
	return vec4(c, 1.0);
}
