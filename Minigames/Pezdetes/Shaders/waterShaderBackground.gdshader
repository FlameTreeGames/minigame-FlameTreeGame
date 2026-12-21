shader_type canvas_item;

uniform vec4 color: source_color;

uniform sampler2D fast_noise: repeat_enable;
uniform sampler2D screen_content: hint_screen_texture;

uniform vec2 speed = vec2(0.03, 0.07);
uniform float intensidad = 1;
uniform float opacidad = 0.5;
uniform float wave_strength = 2;

void fragment() {
	vec2 uv = UV + speed * TIME;
	vec2 noise = texture(fast_noise, uv).rg;
	
	vec2 centered_noise = noise - vec2(0.0, 0.5);
	vec2 warped_uv = SCREEN_UV + centered_noise * (wave_strength / 100.0);
	vec4 bg = texture(screen_content, warped_uv);
	
	//COLOR = vec4(color.r, color.g, color.b, 1) + vec4(noise.x, noise.y, 1, 1) * vec4(intensidad, intensidad, intensidad, intensidad);
	//COLOR *= texture(screen_content, SCREEN_UV + noise * (wave_strength / 100.0));
	//vec4 effect = vec4(color.r, color.g, color.b, 1) + vec4(noise.x, noise.y, 1, 1) * vec4(intensidad, intensidad, intensidad, intensidad);
	//effect *= texture(screen_content, SCREEN_UV + noise * (wave_strength / 100.0));
	vec4 effect = vec4(color.rgb, 1.0) + vec4(noise.x, noise.y, 1.0, 1.0) * intensidad;
	effect *= bg;
	COLOR = mix(bg, effect, opacidad);
}
