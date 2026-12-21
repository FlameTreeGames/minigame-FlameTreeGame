shader_type canvas_item;

// ---------- Peel ----------
uniform float progress : hint_range(0.0, 1.0) = 0.0;
// Direction the fold line moves, in degrees. 0 = left to right, 90 = top to bottom.
uniform float angle : hint_range(0.0, 360.0, 0.1) = 0.0;

// ---------- Look ----------
uniform float flap_shading : hint_range(0.0, 1.0) = 0.12;   // darkens the flap slightly

// ---------- Front shine ----------
group_uniforms front_shine;
uniform float front_glint : hint_range(0.0, 1.0) = 0.3;     // brightness of the front highlight
uniform float front_glint_width = 28.0;                     // pixels
uniform float front_glint_tilt : hint_range(-1.0, 1.0) = 0.3; // slant of the band
group_uniforms;

// ---------- Foil ----------
group_uniforms foil;
uniform float foil_strength : hint_range(0.0, 1.0) = 0.5;   // overall amount
uniform float foil_scale = 90.0;                            // pixels per rainbow cycle
uniform float foil_speed : hint_range(0.0, 5.0) = 1.5;      // how fast it shifts while peeling
uniform float foil_glint : hint_range(0.0, 1.0) = 0.6;      // bright shine band
group_uniforms;

// ---------- Backface ----------
group_uniforms backface;
uniform vec4 back_color : source_color = vec4(0.94, 0.93, 0.9, 1.0);
uniform bool use_back_texture = false;
uniform sampler2D back_texture : source_color, filter_linear;
uniform float back_show_through : hint_range(0.0, 1.0) = 0.12;
group_uniforms;

varying vec4 modulate;

void vertex() {
	modulate = COLOR;
}

// s = distance along the peel direction, y = distance across it (pixels from center)
vec2 src_uv(float s, float y, vec2 d, vec2 n, vec2 size) {
	return (d * s + n * y) / size + 0.5;
}

bool inside(vec2 uv) {
	return uv.x >= 0.0 && uv.x <= 1.0 && uv.y >= 0.0 && uv.y <= 1.0;
}

vec3 rainbow(float t) {
	return 0.5 + 0.5 * cos(6.28318 * (t + vec3(0.0, 0.33, 0.67)));
}

void fragment() {
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	float ang = radians(angle);
	vec2 d = vec2(cos(ang), sin(ang));  // line normal = peel direction
	vec2 n = vec2(-d.y, d.x);           // along the line

	vec2 p = (UV - 0.5) * size;
	float x = dot(p, d);                // position along the normal
	float y = dot(p, n);                // position along the line

	float L = abs(d.x) * size.x + abs(d.y) * size.y;  // sticker length along d
	float s_min = -0.5 * L;
	float s_max = 0.5 * L;

	// The line position
	float f = mix(s_min, s_max, progress);

	// Behind the line: peeled away
	if (x < f) {
		COLOR = vec4(0.0);
	} else {
		// Stuck sprite (ahead of the line)
		vec2 uva = src_uv(x, y, d, n, size);
		vec4 base = inside(uva) ? textureLod(TEXTURE, uva, 0.0) : vec4(0.0);
		vec3 rgb = base.rgb;
		float alpha = base.a;

		// ---- Front shine: soft band sweeping across the sticker with the peel ----
		float gw = max(front_glint_width, 1.0);
		float gc = mix(s_min - gw * 2.0, s_max + gw * 2.0, progress);
		float gd = (x + y * front_glint_tilt - gc) / gw;
		float fglint = exp(-gd * gd) * front_glint;
		rgb += fglint * base.a;

		// Reflect the position across the line: x -> 2f - x
		float sc = 2.0 * f - x;
		vec2 uvc = src_uv(sc, y, d, n, size);

		if (sc >= s_min && inside(uvc)) {
			// Flap on top, showing the backface of the reflected image
			vec4 front = textureLod(TEXTURE, uvc, 0.0);

			vec4 back = back_color;
			if (use_back_texture) {
				vec4 bt = textureLod(back_texture, uvc, 0.0);
				back.rgb = mix(back.rgb, bt.rgb, bt.a);
			}
			back.rgb *= mix(vec3(1.0), front.rgb, back_show_through * front.a);
			back.rgb *= 1.0 - flap_shading;

			// ---- Foil ----
			float dist = x - f;
			float t = (dist + y * 0.35) / foil_scale + progress * foil_speed;
			vec3 foil = rainbow(t);

			back.rgb = mix(back.rgb, back.rgb * (foil * 1.6), foil_strength);

			float band = sin((dist - y * 0.25) / (foil_scale * 0.6) - progress * foil_speed * 6.0);
			float glint = pow(clamp(band, 0.0, 1.0), 10.0) * foil_glint * foil_strength;
			back.rgb += glint;

			back.rgb = clamp(back.rgb, 0.0, 1.0);

			float fa = front.a * back.a;
			rgb = mix(rgb, back.rgb, fa);
			alpha = fa + alpha * (1.0 - fa);
		}

		COLOR = vec4(clamp(rgb, 0.0, 1.0), alpha) * modulate;
	}
}