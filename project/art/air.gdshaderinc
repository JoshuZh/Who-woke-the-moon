// Shared look: soft banded light, coloured shade, a rim of sky, and thick two-colour air.
global uniform vec4 fog_near : source_color;
global uniform vec4 fog_far : source_color;
global uniform vec4 fog_range;       // starts at, full at, strongest, how much it pools low down
global uniform vec3 sun_dir;
global uniform vec4 shade_tint : source_color;
global uniform vec4 rim_tint : source_color;
global uniform vec3 hero_at;
global uniform float game_time;      // the clock of the game: it stands still while a menu is open

vec4 air(vec3 world, vec3 cam) {
	vec3 d = world - cam;
	float l = length(d);
	float k = clamp((l - fog_range.x) / (fog_range.y - fog_range.x), 0.0, 1.0);
	float low = clamp((2.0 - world.y) * fog_range.w, 0.0, 0.5) * smoothstep(12.0, 60.0, l);
	float a = clamp(floor((k * fog_range.z + low) * 14.0 + 0.5) / 14.0, 0.0, 1.0);
	float sun = pow(max(dot(d / max(l, 0.01), sun_dir), 0.0), 5.0);
	vec3 c = mix(fog_near.rgb, fog_far.rgb, clamp(k * 0.9 + sun * 0.5, 0.0, 1.0));
	return vec4(c, a);
}

float bands(float x) {          // three flat steps, like a sprite with three shades
	return 0.42 * step(0.30, x) + 0.33 * step(0.52, x) + 0.25 * step(0.80, x);
}

vec3 facet(vec3 at, vec3 view, vec3 smooth_n, float most) {          // every triangle its own flat side; far away they melt together
	vec3 n = cross(dFdx(at), dFdy(at));
	if (dot(n, n) < 1e-14) return smooth_n;
	n = normalize(n);
	n = dot(n, view) < 0.0 ? -n : n;
	return normalize(mix(smooth_n, n, most * smoothstep(60.0, 18.0, length(at))));
}

float sieve(vec2 px) {               // an even screen of 16 steps: calmer to look through than noise
	ivec2 q = ivec2(px) & ivec2(3);
	int o = q.x ^ q.y;
	return (float(((o & 1) << 3) | ((q.y & 1) << 2) | (o & 2) | ((q.y & 2) >> 1)) + 0.5) / 16.0;
}

// A small round window through whatever stands between you and your hero. True: leave this pixel out.
bool window(vec3 w, vec3 eye, vec2 px, float wide) {
	vec3 to = hero_at + vec3(0.0, 0.95, 0.0) - eye;
	float far = max(length(to), 0.01);
	vec3 d = to / far;
	float t = dot(w - eye, d);
	if (t > far - 0.75 || w.y < hero_at.y + 0.45) return false;
	if (eye.y + (w.y - eye.y) * far / max(t, 0.01) < hero_at.y + 0.1) return false;          // below the feet there is nobody to see, only a hole in the slope
	float off = length(w - eye - d * t), r = 0.2 + wide * clamp(t / far, 0.0, 1.0);
	return off / r < 0.80 + 0.26 * sieve(px);
}

// Props only: a wider window that reaches down to the feet, and nothing big right in front of the lens.
bool prop_window(vec3 w, vec3 eye, vec2 px, float wide) {
	float s = sieve(px);
	float near = length(w - eye);
	if (near < 5.0 && s > smoothstep(2.0, 5.0, near)) return true;          // within 5 m of the lens it thins out by the same sieve, gone at 2 m (foreground bears and mounds)
	vec3 to = hero_at + vec3(0.0, 0.7, 0.0) - eye;
	float far = max(length(to), 0.01);
	vec3 d = to / far;
	float t = dot(w - eye, d);
	if (t > far - 0.6 || w.y < hero_at.y - 0.3) return false;          // behind the hero, or under its feet: keep
	float off = length(w - eye - d * t), r = 0.45 + wide * clamp(t / far, 0.0, 1.0);
	return off / r < 0.85 + 0.30 * s;          // a soft screen of dots at the edge, so you still see where the prop is
}
