shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float angle_deg : hint_range(0.0, 90.0) = 45.0;
uniform vec4 line_color : source_color = vec4(1.0);
uniform float line_width : hint_range(1.0, 200.0) = 10.0;

void fragment() {
	vec2 size = 1.0 / vec2(dFdx(UV.x), dFdy(UV.y));
	vec2 p = UV * size;
	
	float a = radians(angle_deg);
	vec2 dir = vec2(cos(a), sin(a));
	
	float proj = dot(p, dir);
	float total = dot(size, dir);
	
	float half_w = line_width * 0.5;
	float pos = mix(-half_w, total + half_w, progress);
	
	float line = step(abs(proj - pos), half_w);
	COLOR = vec4(line_color.rgb, line_color.a * line);
}