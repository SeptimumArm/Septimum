shader_type spatial;
render_mode cull_disabled;
// Pale stone for the Throne Room, drawn procedurally in world space and snapped to the pixel grid
// (32 px per block) so it reads as pixel art without a repeating per-block tile.
// Tops: soft marble in 4 posterized tones with thin veins. Sides: a lit lip, then rock that sinks
// into the void colour. Element veins (stepping stones) can glow in the final fight.

uniform vec3 stone_light : source_color = vec3(0.88, 0.87, 0.84);
uniform vec3 stone_mid : source_color = vec3(0.72, 0.72, 0.74);
uniform vec3 stone_dark : source_color = vec3(0.40, 0.40, 0.50);
uniform vec3 void_color : source_color = vec3(0.07, 0.07, 0.16);
uniform vec3 vein_color : source_color = vec3(1.0, 0.3, 0.2);
uniform float vein_amount = 0.0;     // 0 = none (dais), 1 = element veins
uniform float vein_glow = 0.0;       // emission strength of the veins
uniform float rings = 0.0;           // carved rings and script band (dais only)
uniform vec2 ring_center = vec2(10.5, 10.5);
uniform float ring_radius = 5.6;
instance uniform float top_y = 0.5;  // height of this piece's top surface
instance uniform float seed = 0.0;

varying vec3 wpos;
varying vec3 wnorm;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}
float fbm(vec2 p) {
	float v = 0.0; float a = 0.5;
	for (int i = 0; i < 4; i++) { v += a * noise(p); p *= 2.07; a *= 0.5; }
	return v;
}
float tone4(float t) { return floor(clamp(t, 0.0, 0.999) * 4.0) / 3.0; }

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnorm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 p = (floor(wpos * 32.0) + 0.5) / 32.0;
	vec3 col;
	float vein = 0.0;
	if (wnorm.y > 0.6) {
		vec2 q = p.xz + seed * 13.7;
		float broad = fbm(q * 0.45);
		float warp = fbm(q * 1.1 + broad * 2.5);
		float marble = 1.0 - smoothstep(0.0, 0.03, abs(warp - 0.5));
		float t = 0.62 + (broad - 0.5) * 0.7 - marble * 0.3;
		col = mix(stone_mid, stone_light, tone4(t));
		if (hash(floor(p.xz * 32.0)) > 0.992) col *= 0.93;   // a few pores
		if (vein_amount > 0.0) {
			float v = fbm(q * 0.8 + 5.3);
			vein = 1.0 - step(0.013, abs(v - 0.5));
		}
		if (rings > 0.0) {
			vec2 d2 = p.xz - ring_center;
			float d = length(d2);
			float ang = atan(d2.y, d2.x);
			// worn concentric rings
			float k = round(d / 1.1);
			float on_ring = 1.0 - step(0.7 / 32.0, abs(d - k * 1.1));
			float worn = step(0.3, hash(vec2(floor(ang * 7.0), k)));
			float carve = on_ring * worn * step(0.8, k) * step(k, 4.0);
			// a band of the ancient script near the edge: little 1-px strokes in cells
			float band_in = ring_radius - 0.75;
			if (d > band_in && d < band_in + 0.28) {
				float circ = ang * band_in * 32.0;          // pixels along the circle
				vec2 cell = vec2(floor(circ / 5.0), 0.0);
				float lx = mod(circ, 5.0);
				float ly = (d - band_in) * 32.0;            // 0..9 pixels across the band
				float g = hash(cell + 2.0);
				float stroke = 0.0;
				if (g > 0.15 && lx > 1.5 && lx < 2.5 && ly > 1.5 && ly < 7.5) stroke = 1.0;
				if (hash(cell + 5.0) > 0.5 && ly > 1.5 && ly < 2.5 && lx > 0.5 && lx < 3.5) stroke = 1.0;
				if (hash(cell + 9.0) > 0.6 && ly > 6.5 && ly < 7.5 && lx > 0.5 && lx < 3.5) stroke = 1.0;
				if (hash(cell + 13.0) > 0.7 && ly > 4.0 && ly < 5.0 && lx > 2.5 && lx < 4.5) stroke = 1.0;
				carve = max(carve, stroke * step(0.25, hash(cell + 21.0)));
			}
			col *= 1.0 - rings * carve;
			// a polished lighter rim where the stone ends in nothing
			if (d > ring_radius - 2.0 / 32.0) col = stone_light * 1.04;
		}
	} else {
		float below = clamp((top_y - p.y) / 1.6, 0.0, 1.0);
		vec2 sq = vec2(p.x * 0.7 + p.z * 0.7, p.y * 5.0) + seed * 7.1;
		float strata = fbm(sq * 1.3);
		float t = (1.0 - below) * 0.95 + (strata - 0.5) * 0.45;
		float tt = tone4(t);
		col = mix(void_color, stone_dark, smoothstep(0.0, 0.34, tt));
		col = mix(col, stone_mid, smoothstep(0.34, 1.0, tt));
		if (top_y - p.y < 1.5 / 32.0) col = stone_light;           // lit lip
		else if (top_y - p.y < 2.5 / 32.0) col = stone_dark;        // its shadow line
		if (vein_amount > 0.0) {
			float v = fbm(vec2(p.x + p.z, p.y * 1.5) * 1.2 + seed * 3.0);
			vein = (1.0 - step(0.015, abs(v - 0.5))) * (1.0 - below * 0.6);
		}
	}
	col = mix(col, mix(col, vein_color, 0.3 + 0.4 * clamp(vein_glow, 0.0, 1.0)), vein * vein_amount);
	ALBEDO = col;
	EMISSION = vein_color * vein * vein_amount * vein_glow;
	ROUGHNESS = 0.85;
	SPECULAR = 0.3;
}
