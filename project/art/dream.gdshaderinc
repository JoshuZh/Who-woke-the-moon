// The land of dreams: a thin meadow full of curling swirls and star flowers, over earth with the night sky inside.
uniform sampler2D dream : filter_linear_mipmap_anisotropic, repeat_enable;     // r swirls, g flowers, b patches, one picture for 16 m
uniform sampler2D soft : filter_linear_mipmap, repeat_enable;                  // painted noise for the wide shapes
uniform vec3 grass_a : source_color;
uniform vec3 grass_b : source_color;
uniform vec3 bloom : source_color;            // the second colour the meadow drifts into
uniform vec3 flower : source_color;
uniform vec3 soil_a : source_color;           // earth near the light
uniform vec3 soil_b : source_color;           // earth like a night sky
uniform vec3 path : source_color;
uniform float blooms = 1.0;                   // indoors nothing grows
uniform float floor_ = 0.0;                   // 0 a meadow, 1 floorboards, 2 tiles, 3 a quilt: indoors is indoors
uniform float glowing = 0.0;                  // flowers and swirls that shine in the dark

global uniform float busy;                    // how much of yours is in the air, 0 to 1

varying vec2 broad;                           // the widest shapes change so slowly that every corner of the land is enough: r, drift

vec2 broad_at(vec2 at) { return vec2(textureLod(soft, at * 0.0075 + 0.3, 1.0).r, textureLod(soft, at * 0.0052 + vec2(0.61, 0.13), 1.0).r); }

float edge(float at, float v) { float w = fwidth(v) * 0.7 + 0.002; return smoothstep(at - w, at + w, v); }
float dh(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float seam(float x, float wide) { float w = fwidth(x) + 0.0001, d = 0.5 - abs(fract(x) - 0.5); return (1.0 - smoothstep(wide, wide + w * 1.2, d)) * clamp(wide * 3.0 / w, 0.0, 1.0); }          // a line on every whole number, gone where it would only flicker

/// Floors somebody laid by hand: nothing in them is quite straight, and the swirls still run through.
vec3 laid(vec2 at, vec3 c, vec2 bend) {
	vec2 p = at + (bend - 0.5) * 0.5;
	if (floor_ < 1.5) {
		p = mat2(vec2(0.94, 0.34), vec2(-0.34, 0.94)) * p;
		float row = floor(p.x / 2.6), along = p.y / 13.0 + dh(vec2(row, 4.0));
		vec2 id = vec2(row, floor(along));
		float grain = sin((p.x + bend.x * 3.0) * 7.0 + sin(p.y * 0.5 + dh(id) * 9.0) * 2.2);
		c *= 0.86 + 0.26 * dh(id) + 0.035 * smoothstep(0.2, 0.9, grain);
		c = mix(c, soil_b, 0.62 * max(seam(p.x / 2.6, 0.028), seam(along, 0.006)));
	} else if (floor_ < 2.5) {
		p /= 3.4;
		vec2 id = floor(p);
		float odd = mod(id.x + id.y, 2.0);
		c = mix(c, mix(grass_b, bloom, 0.35), odd * 0.46) * (0.94 + 0.10 * dh(id));
		vec2 q = abs(fract(p) - 0.5);
		c = mix(c, flower, 0.30 * (1.0 - smoothstep(0.10, 0.13, length(q - 0.5))));          // a small round one where four meet
		c = mix(c, mix(grass_a, vec3(1.0), 0.45), 0.55 * max(seam(p.x, 0.020), seam(p.y, 0.020)));
	} else if (floor_ > 4.5) {          // rivers of milk, with cream along the banks
		float w = abs(sin(at.x * 0.055 + sin(at.y * 0.047) * 1.9 + sin(at.y * 0.021 + 1.3) * 1.4)) + (bend.x - 0.5) * 0.10;
		vec3 milk = mix(flower, vec3(0.93, 0.94, 1.0), 0.7) * (0.93 + 0.07 * sin(at.x * 0.8 + at.y * 0.5 + bend.y * 14.0));
		c = mix(c, bloom, 0.35 * (1.0 - smoothstep(0.26, 0.34, w)));
		c = mix(c, milk, 1.0 - smoothstep(0.17, 0.19, w));
	} else if (floor_ > 3.5) {          // a board to play on, inlaid
		p = at / 9.0;
		vec2 id = floor(p), q = abs(fract(p) - 0.5);
		float near = max(q.x, q.y), dark = mod(id.x + id.y, 2.0);
		float grain = sin((dark > 0.5 ? at.x : at.y) * 3.1 + bend.x * 16.0);
		c = mix(c, mix(grass_b, path, 0.35), 0.72) * (0.95 + 0.08 * dh(id));
		c = mix(c, mix(grass_a, soil_b, 0.22) * (0.95 + 0.10 * dh(id)), dark * 0.90);
		c *= 0.97 + 0.05 * smoothstep(0.1, 0.8, grain);
		c = mix(c, flower, 0.75 * smoothstep(0.405, 0.41, near) * (1.0 - smoothstep(0.42, 0.425, near)));          // a thin line of gold inside every square
		c = mix(c, soil_b, 0.55 * smoothstep(0.482, 0.492, near));
	} else {
		p = vec2(p.x + p.y, p.x - p.y) / 5.4;
		vec2 id = floor(p);
		float k = dh(id);
		c = mix(c, k < 0.33 ? bloom : k < 0.66 ? grass_b : path, 0.34);
		vec2 q = fract(p) - 0.5;
		c *= 1.06 - 0.36 * dot(q, q);          // padded
		float near = max(abs(q.x), abs(q.y)), run_ = abs(q.x) > abs(q.y) ? p.y : p.x;
		c = mix(c, flower, 0.6 * smoothstep(0.425, 0.435, near) * (1.0 - smoothstep(0.445, 0.455, near)) * step(0.45, fract(run_ * 9.0)));          // stitches
		c = mix(c, c * 0.62, max(seam(p.x, 0.012), seam(p.y, 0.012)));
	}
	return c;
}

vec3 meadow(vec2 at, float worn, out vec3 shine) {
	vec4 near = texture(soft, at * 0.031);
	vec4 d = texture(dream, at * 0.0625);
	float t = broad.x * 0.75 + near.r * 0.25 + (d.r - 0.5) * 0.03;
	vec3 c = mix(grass_a, grass_b, 0.34 * edge(0.30, t) + 0.33 * edge(0.47, t) + 0.33 * edge(0.64, t));
	float drift = broad.y * 0.8 + near.g * 0.2 + (d.r - 0.5) * 0.09;
	c = mix(c, mix(bloom, grass_b, 0.15), 0.20 * edge(0.58, drift) + 0.16 * edge(0.70, drift));
	c *= 0.975 + 0.05 * edge(0.62, d.r);                   // the swirls themselves
	c = mix(c, c * 0.88, edge(0.80, d.b) * 0.6);
	if (floor_ > 0.5) c = laid(at, c, near.rg);
	float w = worn + (d.b - 0.5) * 0.30 + (d.r - 0.5) * 0.10;
	float bare = edge(0.5, w);
	c = mix(c, c * 0.84, edge(0.40, w));
	c = mix(c, mix(path, c * 1.14, 0.76) * (0.94 + 0.06 * edge(0.55, d.r)), bare);
	c = mix(c, vec3(dot(c, vec3(0.3, 0.55, 0.15))), 0.14 + 0.22 * busy) * (0.90 - 0.14 * busy);          // the floor is a stage: quieter and darker than whoever stands on it
	float f = d.g * (1.0 - bare) * blooms;
	f *= 1.0 - 0.35 * smoothstep(0.5, 0.9, busy);          // fewer flowers while it is loud
	c = mix(c, flower * 0.86, edge(0.66, f));
	c = mix(c, vec3(1.0, 0.86, 0.45), edge(0.32, f) * (1.0 - edge(0.62, f)));
	shine = (flower * edge(0.55, f) * 0.8 + bloom * edge(0.86, d.r) * 0.22 * (1.0 - bare)) * glowing;
	return c;
}

vec3 night_earth(vec3 at, vec3 n, float clock, out vec3 shine) {
	vec2 p = vec2(abs(n.x) > abs(n.z) ? at.z : at.x, at.y);
	float wave = texture(soft, vec2(p.x * 0.012, p.y * 0.02)).r * 3.2 + texture(dream, p * vec2(0.022, 0.045)).r * 0.55;
	float y = at.y * 0.42 + wave;
	float k = abs(fract(y * 0.34) * 2.0 - 1.0);             // light and dark layers, like a sunset seen again and again
	vec3 c = mix(soil_b, soil_a, 0.14 + 0.22 * edge(0.24, k) + 0.24 * edge(0.48, k) + 0.24 * edge(0.74, k));
	c = mix(c, mix(soil_a, vec3(1.0), 0.20), edge(0.93, k));
	shine = vec3(0.0);
	vec2 g = p * 1.5, id = floor(g), q = fract(g) - 0.5;
	float r = dh(id);
	if (r > 0.70 && k < 0.46) {                             // stars in the dark layers
		q -= (vec2(dh(id + 3.1), dh(id + 7.7)) - 0.5) * 0.6;
		q = abs(q);
		float size = 0.05 + 0.10 * dh(id + 1.7);
		float s = step(sqrt(q.x) + sqrt(q.y), sqrt(size) * 1.15);
		shine = vec3(1.0, 0.93, 0.78) * s * (0.55 + 0.45 * sin(clock * 1.7 + r * 90.0));
	}
	return c;
}

vec3 land(vec3 at, vec3 n, float worn, float clock, out vec3 shine) {
	vec4 e = texture(soft, at.xz * 0.05);
	float side = abs(n.x) > abs(n.z) ? at.z : at.x;
	float f = n.y + (e.r - 0.5) * 0.05 + 0.03 * abs(sin(side * 1.5 + e.g * 3.0));       // the meadow hangs over in scallops
	if (f > 0.73) {          // only what is really steep is bare earth
		vec3 c = meadow(at.xz, worn, shine);
		return f < 0.755 ? mix(grass_b, vec3(1.0), 0.15) : c;
	}
	vec3 c = night_earth(at, n, clock, shine);
	if (f > 0.695) { shine = vec3(0.0); return c * 0.6; }
	return c;
}
