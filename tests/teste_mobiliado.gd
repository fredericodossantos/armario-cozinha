extends SceneTree

func _initialize() -> void:
	call_deferred("executar")

func executar() -> void:
	var cena = load("res://scenes/main.tscn").instantiate()
	root.add_child(cena)
	await physics_frame
	var decor = cena.decoracao
	var botao = cena.find_child("AlternarMobiliado", true, false)
	assert(decor.visible and botao.button_pressed and botao.text == "Mobiliado: sim")
	var cozinha = cena.get_node("balcao-pia")
	var guarda_roupa = cena.find_child("Guarda-roupa da suíte", true, false)
	var quantidade = decor.get_child_count()
	var pos = cena.avatar.position
	var olhar = cena.rotacao_caminhada
	var luz = cena.luminarias["quarto_fundo"]["luz"]
	var luz_antes = luz.visible
	var porta = cena.portas_moveis[2]
	var alvo = porta.alvo
	for i in 4:
		botao.button_pressed = not botao.button_pressed
		await physics_frame
		assert(cena.avatar.position.distance_to(pos) < 0.001 and cena.rotacao_caminhada == olhar)
		assert(luz.visible == luz_antes and porta.alvo == alvo)
		assert(decor.visible == botao.button_pressed)
		assert(cozinha.is_visible_in_tree() and guarda_roupa.is_visible_in_tree())
		assert(decor.get_child_count() == quantidade)
	assert(decor.visible)
	var item = decor.obstaculos[0]
	cena.avatar.position = item.corpo.global_position
	decor.alternar(false)
	decor.alternar(true)
	assert(item.corpo.collision_layer == 0, "Móvel não deve prender avatar")
	cena.avatar.position += Vector3(3, 0, 0)
	decor._atualizar_colisoes()
	assert(item.corpo.collision_layer == 1, "Colisão deve voltar após saída")
	decor.alternar(false)
	assert(item.corpo.collision_layer == 0)
	# A interação existente com interruptor e porta continua em ambos os estados.
	for ligado in [false, true]:
		decor.alternar(ligado)
		var anterior = luz.visible
		cena._alternar_luz("quarto_fundo")
		assert(luz.visible != anterior)
		cena._alternar_luz("quarto_fundo")
		var anterior_porta = porta.valor
		porta.alvo = 0.0 if absf(porta.valor) > 0.1 else porta.aberto
		cena.avatar.position = cena._ponto_planta(341, 710, 0)
		for i in 90:
			cena._animar_portas(1.0 / 60.0)
		assert(not is_equal_approx(porta.valor, anterior_porta))
	print("Modo mobiliado, estados, colisão e mecanismos de portas e luzes: OK")
	quit()
