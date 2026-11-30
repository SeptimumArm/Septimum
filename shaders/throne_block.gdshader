shader_type spatial;
// Pixel block: top texture on upward faces, side texture elsewhere, both mapped in world space
// (32 px = 1 block). Saturated pixels (the element veins) can glow. Optional faint carved rings.

uniform sampler2D top_tex : source_color, filter_nearest, repeat_enable;
uniform sampler2D side_tex : source_color, filter_nearest, repeat_enable;
uniform float vein_glow = 0.0;
uniform float tint = 1.0;
uniform float rings = 0.0;          // strength of the carved rings (dais only)
uniform vec2 ring_center = vec2(10.5, 10.5);

varying vec3 wpos;
varying vec3 wnorm;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnorm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 c;
	bool top = wnorm.y > 0.6;
	if (top) {
		// flip each cell's tile at random so the repeat doesn't read as stripes
		vec2 cell = floor(wpos.xz);
		vec2 f = fract(wpos.xz);
		float hsh = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
		if (hsh > 0.5) f.x = 1.0 - f.x;
		if (fract(hsh * 7.31) > 0.5) f.y = 1.0 - f.y;
		if (fract(hsh * 3.17) > 0.5) f = f.yx;
		c = texture(top_tex, f).rgb;
	} else {
		vec2 uv = abs(wnorm.x) > abs(wnorm.z) ? vec2(wpos.z, -wpos.y) : vec2(wpos.x, -wpos.y);
		c = texture(side_tex, uv).rgb;
		if (wnorm.y < -0.2) c *= 0.75;
	}
	float mx = max(c.r, max(c.g, c.b));
	float mn = min(c.r, min(c.g, c.b));
	float sat = mx > 0.0 ? (mx - mn) / mx : 0.0;
	float vein = step(0.30, sat);
	if (top && rings > 0.0) {
		vec2 p = floor(wpos.xz * 32.0) / 32.0 + 1.0 / 64.0;
		float d = length(p - ring_center);
		float band = abs(fract(d / 1.25) - 0.5);
		float line = 1.0 - step(0.5 / 32.0 / 1.25 * 1.6, 0.5 - band);
		// broken, worn rings: skip some segments by angle
		float ang = atan(p.y - ring_center.y, p.x - ring_center.x);
		float worn = step(0.35, fract(sin(floor(ang * 9.0) * 91.7 + floor(d / 1.25) * 13.1) * 43758.5));
		c *= 1.0 - rings * line * worn * step(d, 5.2) * step(0.8, d);
	}
	ALBEDO = c * tint;
	EMISSION = c * vein * vein_glow;
	ROUGHNESS = 0.9;
	SPECULAR = 0.25;
}
