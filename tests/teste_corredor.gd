extends SceneTree

func _initialize() -> void:
	call_deferred("executar")

func executar() -> void:
	var cena = load("res://scenes/main.tscn").instantiate()
	root.add_child(cena)
	await physics_frame
	var espaco = cena.get_world_3d().direct_space_state
	for mobiliado in [false, true]:
		cena.decoracao.alternar(mobiliado)
		await physics_frame
		var centro = cena._ponto_planta(205, 650, 1.35)
		var p1 = PhysicsRayQueryParameters3D.create(centro, centro + Vector3(0, 0, -1))
		var p2 = PhysicsRayQueryParameters3D.create(centro, centro + Vector3(0, 0, 1))
		var norte = espaco.intersect_ray(p1)
		var sul = espaco.intersect_ray(p2)
		assert(not norte.is_empty() and not sul.is_empty(), "Paredes do corredor não encontradas")
		var largura = norte.position.distance_to(sul.position)
		print("Largura física do corredor, mobiliado=", mobiliado, ": ", largura, " m")
		assert(absf(largura - 0.88) < 0.002, "Corredor deve medir 88 cm entre faces acabadas")
		cena.avatar.position = cena._ponto_planta(155, 650, 0)
		await physics_frame
		var destino = cena._ponto_planta(250, 650, 0)
		var colisao = cena.avatar.move_and_collide(destino - cena.avatar.position, true)
		assert(colisao == null, "Percurso pelo centro do corredor obstruído")
		for trajeto in [[160, 650, 160, 600], [240, 650, 240, 600], [230, 650, 230, 700]]:
			cena.avatar.position = cena._ponto_planta(trajeto[0], trajeto[1], 0)
			await physics_frame
			var fim = cena._ponto_planta(trajeto[2], trajeto[3], 0)
			assert(cena.avatar.move_and_collide(fim - cena.avatar.position, true) == null, "Vão de porta obstruído: %s" % str(trajeto))
	print("Corredor de 88 cm e percurso livre: OK")
	quit()
