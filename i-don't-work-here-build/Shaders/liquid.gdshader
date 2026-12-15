shader_type spatial;

uniform float wave_amplitude : hint_range(0.01, 1,0) = 0.2;
uniform float wave_frequency : hint_range(0.05, 2.0) = 0.15;
uniform float wave_speed : hint_range(0.1, 5.0) = 1.0;

// Time 0, 0.016, 0.032...

void vertex() {
	float wave = sin(VERTEX.x * wave_frequency + TIME * wave_speed)
	VERTEX.y = wave.amplitude
}

void fragment() {
	ALBEDO = vec3(0.1, 0.4, 0.6);
	METALLIC = 0.0;
	ROUGHNESS = 1.0;
}
