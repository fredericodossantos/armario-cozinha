extends SceneTree


func _initialize() -> void:
	call_deferred("_executar")


func _executar() -> void:
	var cena = load("res://scenes/main.tscn").instantiate()
	root.add_child(cena)
	await physics_frame
	await physics_frame
	var tetos := 0
	for no in cena.find_children("*", "MeshInstance3D", true, false):
		if no.get_meta("nome_original", "") in ["Teto do apartamento", "Forro"]:
			tetos += 1
			assert(no.get_child_count() > 0, "Teto sem colisão: " + str(no.get_path()))
	assert(tetos > 1, "Os tetos não foram encontrados")
	var espaco = cena.get_world_3d().direct_space_state
	for z in [1.15, 1.85, 2.45, 2.85]:
		var acima = PhysicsRayQueryParameters3D.create(Vector3(0.78, 2.85, z), Vector3(1.20, 2.85, z), 1)
		var encontro = espaco.intersect_ray(acima)
		assert(not encontro.is_empty(), "Fresta acima do forro da sala em z=%s" % z)
		assert(encontro.collider.get_parent().get_meta("nome_original") == "Fechamento entre os tetos da cozinha e da sala")
		var abaixo = PhysicsRayQueryParameters3D.create(Vector3(0.78, 2.40, z), Vector3(1.20, 2.40, z), 1)
		assert(espaco.intersect_ray(abaixo).is_empty(), "Junção bloqueou a abertura em z=%s" % z)
	# Exercita o mesmo controle de toque de Subir usado pela interface.
	var pontos: Array[Vector3] = [
		cena._ponto_planta(341, 710, 0),
		cena._ponto_planta(251, 548, 0),
		cena._ponto_planta(385, 534, 0),
		Vector3(0, 0, -1.0),
	]
	for indice in pontos.size():
		var ponto := pontos[indice]
		var limite: float = 1.80 if indice == 3 else 0.88
		cena.avatar.position = ponto
		cena.toques_caminhada[123] = cena.Movimento.SUBIR
		for quadro in 200:
			await physics_frame
		cena.toques_caminhada.clear()
		var altura: float = cena.avatar.position.y
		print("Subida em ", ponto, ": ", altura)
		assert(altura > 0.3 and altura <= limite, "Avatar atravessou ou não alcançou o teto")
		cena.toques_caminhada[123] = cena.Movimento.DESCER
		for quadro in 180:
			await physics_frame
		cena.toques_caminhada.clear()
		print("Descida: ", cena.avatar.position.y)
		assert(cena.avatar.position.y < 0.03, "Avatar não voltou ao piso")
	var partes := 0
	for filho in cena.avatar.get_children():
		if filho is MeshInstance3D:
			partes += 1
			assert(filho.layers == 2)
	assert(partes >= 8 and not cena.camera.get_cull_mask_value(2))
	print("Tetos, subida, descida e corpo do avatar: OK")
	quit()
