shader_type sky;

uniform sampler2D panorama : source_color, filter_linear_mipmap, repeat_enable;
uniform bool noite = false;

void sky() {
	vec3 foto = texture(panorama, SKY_COORDS).rgb;
	if (!noite) {
		COLOR = foto;
	} else {
		float altura = EYEDIR.y;
		float acima = smoothstep(0.0, 0.65, altura);
		vec3 azul = vec3(0.008, 0.014, 0.030);
		vec3 terreno = foto * vec3(0.12, 0.20, 0.34);
		vec3 horizonte = vec3(0.040, 0.026, 0.017) * exp(-abs(altura) * 23.0);
		vec2 grade = SKY_COORDS * vec2(480.0, 240.0);
		vec2 celula = floor(grade);
		float amostra = fract(sin(dot(celula, vec2(12.9898, 78.233))) * 43758.5453);
		float estrela = step(0.992, amostra)
			* (1.0 - smoothstep(0.08, 0.32, length(fract(grade) - 0.5)))
			* smoothstep(0.14, 0.35, altura);
		COLOR = mix(terreno, azul, acima) + horizonte + vec3(0.22, 0.30, 0.45) * estrela;
	}
}
