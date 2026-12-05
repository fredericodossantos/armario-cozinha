shader_type sky;

uniform sampler2D panorama : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D vista_campos : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D vista_piscina : source_color, filter_linear_mipmap, repeat_disable;
uniform bool noite = false;

// As fotos cobrem as aberturas da fachada; o entorno completa os ângulos sem foto.
vec3 inserir_vista(vec3 fundo, sampler2D imagem, vec2 uv, float frente) {
	vec2 borda = min(uv, 1.0 - uv);
	float peso = smoothstep(0.0, 0.095, min(borda.x, borda.y)) * step(0.0, frente);
	return mix(fundo, texture(imagem, uv).rgb, peso);
}

void sky() {
	vec2 fundo_uv = SKY_COORDS + vec2(78.0 / 360.0, 0.0);
	vec3 foto = texture(panorama, fundo_uv).rgb;
	float elevacao = asin(clamp(EYEDIR.y, -1.0, 1.0));
	// Varanda e quartos comuns olham para -Z; a suíte olha para +X.
	vec2 campos = vec2(0.49 + atan(EYEDIR.x, max(-EYEDIR.z, 0.0001)) / 2.75, 0.49 - elevacao / 1.60);
	vec2 piscina = vec2(0.50 + atan(EYEDIR.z, max(EYEDIR.x, 0.0001)) / 2.25, 0.48 - elevacao / 1.52);
	foto = inserir_vista(foto, vista_campos, campos, -EYEDIR.z);
	foto = inserir_vista(foto, vista_piscina, piscina, EYEDIR.x);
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
