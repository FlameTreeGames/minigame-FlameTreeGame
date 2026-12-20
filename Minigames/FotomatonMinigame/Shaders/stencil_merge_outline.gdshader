shader_type spatial;
render_mode cull_front, unshaded, blend_mix, depth_draw_opaque, shadows_disabled;
stencil_mode read, compare_not_equal, 1;

uniform vec3  outline_color : source_color = vec3(1.0, 0.95, 1.0);
uniform float thickness : hint_range(0.0, 0.3) = 0.04;
uniform float outline_energy : hint_range(0.0, 4.0) = 1.0;
uniform float outline_transparency : hint_range(0.0, 1.0) = 1.0;

group_uniforms Direction;
uniform bool  use_normals = true;
uniform vec3  radial_center = vec3(0.0, 0.05, 0.0);

void vertex() {
	vec3 dir;
	if (use_normals) {
		dir = NORMAL;
	} else {
		vec3 d = VERTEX - radial_center;
		dir = length(d) > 0.001 ? normalize(d) : vec3(0.0, -1.0, 0.0);
	}
	vec3 view_n = normalize((MODELVIEW_MATRIX * vec4(dir, 0.0)).xyz);
	vec4 view_pos = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	view_pos.xyz += view_n * thickness;
	POSITION = PROJECTION_MATRIX * view_pos;
}

void fragment() {
	ALBEDO = outline_color * outline_energy;
	ALPHA = outline_transparency;
}
