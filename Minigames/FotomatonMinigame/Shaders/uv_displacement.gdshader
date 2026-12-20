shader_type canvas_item;

uniform vec2 direction = vec2(1.0, 0.0);
uniform float speed = 0.1;

uniform vec4 background_color: source_color = vec4(0.1, 0.1, 0.3, 1.0);
uniform vec4 pattern_color: source_color = vec4(1.0, 0.8, 0.2, 1.0);

void fragment() {
	vec2 offset = direction * speed * TIME;
    vec2 uv = fract(UV + offset);

	float mask = texture(TEXTURE, uv).r;
	
	COLOR = mix(background_color, pattern_color, mask) * COLOR;
}
