shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// A page of a pop-up book, 42 metres high, with windows cut out of it. Dithered away while it comes down, so you still see yourself.
uniform vec4 holes[4];
uniform float near = 0.0;
varying vec2 at;

void vertex() { at = VERTEX.xz; }

float bayer(vec2 p) { p = floor(mod(p, 4.0)); vec2 q = mod(p, 2.0), r = floor(p * 0.5); return (mod(3.0 * q.x + 2.0 * q.y, 4.0) * 4.0 + mod(3.0 * r.x + 2.0 * r.y, 4.0) + 0.5) / 16.0; }

void fragment() {
	float edge = 1e3;
	for (int k = 0; k < 4; k++) edge = min(edge, length(at - holes[k].xy) - holes[k].z);
	vec2 rim = vec2(21.0 - abs(at.x), min(at.y, 42.0 - at.y));
	float side = min(rim.x, rim.y) + 0.35 * sin(at.y * 2.3) * sin(at.x * 1.9);
	if (edge < 0.0 || side < 0.0) discard;
	if (bayer(FRAGCOORD.xy) > mix(0.92, 0.46, smoothstep(0.55, 0.9, near))) discard;
	vec3 c = mix(vec3(0.98, 0.93, 0.82), vec3(0.93, 0.84, 0.72), step(0.5, fract(at.y * 0.16)) * 0.35);
	// what is printed on it: big soft hills, a sun and lines of writing nobody can read
	float hill = at.y - 27.0 - 3.0 * sin(at.x * 0.28) - 1.4 * sin(at.x * 0.61 + 1.0);
	c = mix(c, vec3(0.98, 0.62, 0.42), smoothstep(0.0, 0.2, hill) * step(at.y, 39.0) * 0.8);
	c = mix(c, vec3(0.52, 0.42, 0.78), smoothstep(0.0, 0.2, hill - 5.0 - 2.0 * cos(at.x * 0.4)) * step(at.y, 39.0) * 0.8);
	float line = step(0.62, fract(at.y * 0.5)) * step(6.0, at.y) * step(at.y, 20.0) * step(abs(at.x), 15.0 - 3.0 * fract(sin(floor(at.y * 0.5) * 7.1) * 43.0)) * step(0.22, fract(at.x * 0.31 + floor(at.y * 0.5) * 0.37));
	c = mix(c, vec3(0.45, 0.33, 0.42), line * 0.55);
	c = mix(vec3(0.95, 0.35, 0.28), c, smoothstep(0.28, 0.38, edge));
	c = mix(vec3(0.42, 0.30, 0.44), c, smoothstep(0.35, 0.55, side));
	ALBEDO = pow(c * (FRONT_FACING ? 1.0 : 0.82), vec3(2.2));
}
