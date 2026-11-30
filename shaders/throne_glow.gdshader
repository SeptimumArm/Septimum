shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// The shapeless glow (and, with dark = true, The Primordial's formless mirror of it).
// Y-billboard, pixel-snapped shimmer; bright values feed the engine's bloom.

uniform sampler2D tex : source_color, filter_nearest;
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float brightness = 1.35;
uniform bool dark = false;
uniform vec2 tex_size = vec2(48.0, 64.0);

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		vec4(normalize(cross(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[2].xyz)), 0.0),
		vec4(0.0, 1.0, 0.0, 0.0),
		vec4(normalize(cross(INV_VIEW_MATRIX[0].xyz, vec3(0.0, 1.0, 0.0))), 0.0),
		MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(
		vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
		vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
		vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0),
		vec4(0.0, 0.0, 0.0, 1.0));
}

void fragment() {
	vec2 px = floor(UV * tex_size);
	vec2 puv = (px + 0.5) / tex_size;
	float a = texture(tex, puv).a;
	// edge = a pixel next to transparency
	float e = 0.0;
	e += 1.0 - texture(tex, puv + vec2(1.0, 0.0) / tex_size).a;
	e += 1.0 - texture(tex, puv - vec2(1.0, 0.0) / tex_size).a;
	e += 1.0 - texture(tex, puv + vec2(0.0, 1.0) / tex_size).a;
	e += 1.0 - texture(tex, puv - vec2(0.0, 1.0) / tex_size).a;
	e = clamp(e, 0.0, 1.0);
	float wave = 0.5 + 0.5 * sin(TIME * 1.4 - px.y * 0.35 + sin(px.x * 0.4 + TIME) * 1.5);
	float step_t = floor(TIME * 6.0);
	float spark = step(0.985, hash(px + step_t));
	vec3 c;
	if (dark) {
		// cold, deep body; the starfield seems to show through; a calm pale rim
		c = mix(vec3(0.03, 0.04, 0.10), vec3(0.08, 0.10, 0.24), wave * 0.6);
		c += vec3(0.75, 0.82, 1.0) * spark * 2.0;
		c += vec3(0.35, 0.40, 0.85) * e * 1.2;
		ALPHA = a * 0.95;
	} else {
		c = tint.rgb * brightness * (0.80 + 0.30 * wave) + vec3(1.2) * spark;
		c += vec3(0.4, 0.45, 0.6) * e;
		ALPHA = a * (0.45 + 0.2 * wave);
	}
	ALBEDO = c;
}
