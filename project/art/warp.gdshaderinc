// Things in the sky that are not quite as they were: twisted, bent, and slowly on the move.
uniform float warp = 0.0;
vec3 warped(vec3 v, float t) {
	float a = warp * (v.y * 0.085 + 0.30 * sin(t * 0.21) * sin(v.y * 0.35 + t * 0.13)), s = sin(a), c = cos(a);
	v.xz = vec2(c * v.x + s * v.z, c * v.z - s * v.x) * (1.0 + warp * 0.22 * sin(v.y * 0.75 + t * 0.31));
	v.x += warp * (0.055 * v.y * v.y * 0.35 + 0.55 * sin(v.y * 0.55 - t * 0.27));
	v.y *= 1.0 + warp * 0.10 * sin(v.x * 0.5 + t * 0.19);
	return v;
}
