shader_type canvas_item;
 
uniform sampler2D noise_texture : repeat_enable, filter_linear;
uniform float density : hint_range(0.0, 1.0) = 0.45;
uniform vec2 speed = vec2(0.02, 0.01);
uniform float change_seconds : hint_range(8.0, 90.0) = 36.0;

void fragment() {
	float turn = TAU * TIME / change_seconds;
	float blend = sin(turn) * 0.5 + 0.5;

	vec2 drift = speed * TIME;
	float noise_a = texture(noise_texture, UV + drift).r;
	float noise_b = texture(noise_texture, UV + vec2(-drift.y, drift.x) * 0.65 + vec2(0.37, 0.18)).r;
	float noise = mix(noise_a, noise_b, blend);

	float fog = smoothstep(0.68, 0.82, noise);
	float lived = density * (0.9 + 0.1 * (sin(turn * 0.5) * 0.5 + 0.5));
	COLOR.a *= fog * lived;
}
