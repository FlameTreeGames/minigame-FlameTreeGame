shader_type spatial;
render_mode unshaded;

uniform sampler2D atlas : source_color, filter_linear_mipmap;
uniform int columns = 4;

instance uniform int expression = 0;

void fragment() {
	vec2 cell = vec2(float(expression % columns), float(expression / columns));

	vec2 uv = UV + cell / float(columns);

	vec4 color = texture(atlas, uv);
	ALBEDO = color.rgb;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ALPHA = color.a;
}
