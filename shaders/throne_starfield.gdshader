shader_type sky;
// Engine-side starfield for the Throne Room: pixel stars in three depths, soft violet and blue
// nebula, very slow drift. star_level 1 = all stars, 0 = none (they go out one by one).

uniform float star_level : hint_range(0.0, 1.0) = 1.0;
uniform float drift = 0.004;
uniform float pixel_grid = 640.0;
uniform vec3 deep_color : source_color = vec3(0.012, 0.016, 0.045);
uniform vec3 neb_a : source_color = vec3(0.20, 0.10, 0.32);
uniform vec3 neb_b : source_color = vec3(0.07, 0.14, 0.32);
uniform float nebula_strength = 0.32;
uniform vec3 dawn_color : source_color = vec3(0.0);

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}
float fbm(vec2 p) {
	float v = 0.0; float a = 0.5;
	for (int i = 0; i < 5; i++) { v += a * noise(p); p *= 2.03; a *= 0.5; }
	return v;
}

void sky() {
	vec3 d = EYEDIR;
	float t = TIME * drift;
	float cs = cos(t); float sn = sin(t);
	d = vec3(cs * d.x - sn * d.z, d.y, sn * d.x + cs * d.z);
	// equal-ish area mapping, then snap to a pixel grid
	vec2 uv = vec2(atan(d.z, d.x) / 6.2831853 + 0.5, d.y * 0.5 + 0.5);
	vec2 cell = floor(uv * vec2(pixel_grid * 2.0, pixel_grid));
	vec2 suv = (cell + 0.5) / vec2(pixel_grid * 2.0, pixel_grid);

	float n = fbm(suv * vec2(9.0, 5.0));
	float n2 = fbm(suv * vec2(14.0, 8.0) + 7.3);
	float neb = smoothstep(0.45, 0.85, n);
	neb = floor(neb * 4.0) / 4.0;  // posterize: pixel-art bands
	vec3 col = deep_color + (neb_a * neb + neb_b * smoothstep(0.5, 0.8, n2) * 0.7) * nebula_strength;

	// stars: one per cell at most, three brightness tiers, gentle twinkle
	float h = hash(cell);
	float keep = step(hash(cell + 3.7), star_level);
	float twinkle = 0.75 + 0.25 * sin(TIME * (0.6 + h * 2.0) + h * 40.0);
	float s = 0.0;
	if (h > 0.9985) s = 2.2; else if (h > 0.995) s = 0.9; else if (h > 0.986) s = 0.3;
	col += vec3(0.85, 0.9, 1.0) * s * twinkle * keep;
	col += dawn_color * smoothstep(-0.3, 0.4, -d.y + 0.3);
	COLOR = col;
}
