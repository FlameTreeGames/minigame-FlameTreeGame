shader_type canvas_item;

// CRT Lite (free) by Dimension Almios, MIT licence.
// Modificado: modo imagen/pantalla e interferencia.
// use_screen = false: afecta a la textura del nodo (TextureRect).
// use_screen = true: afecta a la pantalla (ColorRect a pantalla completa).

uniform bool use_screen = false;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;

uniform float curvature : hint_range(0.0, 0.3) = 0.1;
uniform float corner_radius : hint_range(0.0, 0.3) = 0.06;
uniform vec4 border_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
group_uniforms Scanlines;
uniform float scanlines : hint_range(0.0, 1.0) = 0.35;
uniform float scanline_size : hint_range(2.0, 8.0) = 3.0;
group_uniforms Look;
uniform float vignette : hint_range(0.0, 1.0) = 0.35;
uniform float brightness : hint_range(0.5, 2.0) = 1.1;
uniform bool rgb_mask = false;
uniform float mask_strength : hint_range(0.0, 1.0) = 0.3;
group_uniforms Interference;
uniform float interference : hint_range(0.0, 1.0) = 0.0;

varying vec4 node_tint;

float hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1030));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x);
}

void vertex() {
	node_tint = COLOR;
}

void fragment() {
	vec2 size_px = use_screen ? 1.0 / SCREEN_PIXEL_SIZE : 1.0 / fwidth(UV);
	float aspect = size_px.x / size_px.y;

	// curvatura
	vec2 cc = (use_screen ? SCREEN_UV : UV) * 2.0 - 1.0;
	vec2 bent = cc + cc * cc.yx * cc.yx * curvature;
	bent *= 1.0 + curvature * 0.25;
	vec2 uv = bent * 0.5 + 0.5;

	// esquinas redondeadas
	vec2 half_size = vec2(aspect, 1.0);
	vec2 q = abs(bent * half_size) - (half_size - corner_radius);
	float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - corner_radius;
	float inside = clamp(0.5 - d / max(fwidth(d), 1e-5), 0.0, 1.0);

	// desplazamiento de bandas por la interferencia
	float t = mod(floor(TIME * 24.0), 100.0);
	float interference_scanline = floor(uv.y * 30.0);
	vec2 uv_signal = uv;
	uv_signal.x += (hash(vec2(interference_scanline, t)) - 0.5) * 0.15 * interference;
	uv_signal = clamp(uv_signal, 0.0, 1.0);

	vec4 tex;
	if (use_screen) {
		tex = vec4(textureLod(screen_tex, uv_signal, 0.0).rgb, 1.0);
	} else {
		tex = textureLod(TEXTURE, uv_signal, 0.0);
	}
	vec3 col = tex.rgb;

	// ruido gris
	float noise = hash(floor(FRAGCOORD.xy / 2.0) + t * 17.0);
	col = mix(col, vec3(noise * 0.8 + 0.1), interference);

	// scanlines
	float s = 0.5 + 0.5 * cos(FRAGCOORD.y / scanline_size * 6.2832);
	float lum = dot(col, vec3(0.3, 0.59, 0.11));
	col *= mix(1.0, mix(1.0 - scanlines, 1.0, s), 1.0 - lum * 0.4);

	if (rgb_mask) {
		float k = mod(floor(FRAGCOORD.x), 3.0);
		vec3 m = k < 1.0 ? vec3(1.0, 0.7, 0.7) : (k < 2.0 ? vec3(0.7, 1.0, 0.7) : vec3(0.7, 0.7, 1.0));
		col *= mix(vec3(1.0), m * 1.18, mask_strength);
	}

	// viñeta, brillo y dither
	vec2 v = clamp(uv * (1.0 - uv), 0.0, 1.0);
	col *= mix(1.0, pow(clamp(v.x * v.y * 16.0, 0.0, 1.0), 0.3), vignette);
	col *= brightness;
	col += (hash(FRAGCOORD.xy) - 0.5) / 255.0;

	COLOR = mix(border_color, vec4(col, tex.a), inside) * node_tint;
}