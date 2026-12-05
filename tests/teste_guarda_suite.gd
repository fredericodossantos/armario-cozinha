extends SceneTree
func _initialize(): call_deferred("executar")
func executar():
	var cena = load("res://scenes/main.tscn").instantiate()
	root.add_child(cena)
	await physics_frame
	cena.set_physics_process(false)
	var armario = cena.find_child("Guarda-roupa da suíte", true, false)
	assert(armario and armario.is_visible_in_tree())
	for nome in ["Porta de correr esquerda", "Porta de correr direita"]:
		var folha = armario.find_child(nome, true, false)
		var frente = folha.find_child("Painel da porta", true, false)
		var alvo = frente.global_position + armario.global_basis.z * 0.012
		cena.camera.global_position = alvo + armario.global_basis.z * 0.65
		cena.camera.look_at(alvo)
		await process_frame
		cena._interagir_na_cena(cena.camera.unproject_position(alvo))
		assert(folha.get_meta("aberto", false), nome + " não abriu")
		await create_timer(0.35).timeout
		var outro_alvo = frente.global_position + armario.global_basis.z * 0.012
		cena.camera.look_at(outro_alvo)
		cena._interagir_na_cena(cena.camera.unproject_position(outro_alvo))
		assert(not folha.get_meta("aberto", true), nome + " não fechou")
		await create_timer(0.35).timeout
	print("Duas folhas abrem e fecham pela interação projetada: OK")
	quit()
