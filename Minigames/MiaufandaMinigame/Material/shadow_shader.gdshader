shader_type canvas_item;

uniform vec4 shadow_color : source_color = vec4(0.0, 0.0, 0.0, 0.4);

uniform float shadow_spread : hint_range(0.0, 10.0) = 2.0;
uniform float shadow_blur : hint_range(0.1, 10.0) = 3.0;

uniform vec2 shadow_offset = vec2(0.0, 2.0);

void fragment() {
    vec4 original = texture(TEXTURE, UV);

    float alpha = 0.0;
    float total = 0.0;

    float radius = shadow_spread + shadow_blur;

    for (float x = -5.0; x <= 5.0; x += 1.0) {
        for (float y = -5.0; y <= 5.0; y += 1.0) {
            vec2 sample_offset = vec2(x, y) * radius * TEXTURE_PIXEL_SIZE / 5.0;

            float weight = exp(-(x*x + y*y) / 8.0);

            float sample_alpha = texture(
                TEXTURE,
                UV - sample_offset - shadow_offset * TEXTURE_PIXEL_SIZE
            ).a;

            alpha += sample_alpha * weight;
            total += weight;
        }
    }

    alpha /= total;

    vec4 shadow = vec4(shadow_color.rgb, alpha * shadow_color.a);

    COLOR = mix(shadow, original, original.a);
}
