extends SceneTree


func _initialize() -> void:
	call_deferred("_executar")


func _executar() -> void:
	var cena = load("res://scenes/main.tscn").instantiate()
	root.add_child(cena)
	await process_frame

	var assistente: AcceptDialog = cena.assistente_luzes
	var abrir := cena.find_child("AbrirAssistenteLuzes", true, false) as Button
	abrir.pressed.emit()
	await process_frame
	assert(assistente.visible)
	var campo := assistente.find_child("Comando", true, false) as LineEdit
	var retorno := assistente.find_child("Resultado", true, false) as Label
	var enviar := assistente.find_child("Enviar", true, false) as Button

	for id in cena.luminarias:
		assert(_estados_coincidem(cena, id), "Bulbo inconsistente ao iniciar: " + id)
	var inicial := _estados(cena)

	campo.text = "Alexa, apague a luz da sala."
	enviar.pressed.emit()
	assert(retorno.text == "Luzes da sala apagadas.")
	_verificar_alvos(cena, inicial, ["sala_varanda", "sala_passa_pratos"], false)
	campo.text = "ALEXA ACENDA A LUZ DA SALA!"
	campo.text_submitted.emit(campo.text)
	_verificar_alvos(cena, inicial, ["sala_varanda", "sala_passa_pratos"], true)

	var casos := {
		"da cozinha": ["meio", "janela"],
		"da entrada": ["entrada"],
		"da varanda": ["varanda"],
		"do corredor": ["corredor"],
		"do quarto do fundo": ["quarto_fundo"],
		"do quarto em frente à suíte": ["quarto_frente_suite"],
		"da suíte": ["quarto_suite"],
		"do quarto da suíte": ["quarto_suite"],
		"dos quartos": ["quarto_fundo", "quarto_frente_suite", "quarto_suite"],
	}
	for comodo in casos:
		var antes := _estados(cena)
		assert(assistente.executar("Alexa, desligue as luzes " + comodo).ends_with("apagadas."))
		_verificar_alvos(cena, antes, casos[comodo], false)
		assert(assistente.executar("Ligue a luz " + comodo).ends_with("acesas."))
		_verificar_alvos(cena, antes, casos[comodo], true)

	var antes_invalidos := _estados(cena)
	for banheiro in ["do banheiro social", "do banheiro da suíte", "dos banheiros"]:
		assert(assistente.executar("Alexa, apague a luz " + banheiro).begins_with("Os banheiros"))
	assert(assistente.executar("Alexa, apague a luz da garagem.").begins_with("Cômodo"))
	assert(assistente.executar("Alexa, apague a luz").begins_with("Use um comando"))
	assert(_estados(cena) == antes_invalidos)

	assistente.get_ok_button().pressed.emit()
	await process_frame
	assert(not assistente.visible)
	var antes_interruptor := _estados(cena)
	cena._alternar_luz("corredor")
	_verificar_alvos(cena, antes_interruptor, ["corredor"], false)
	assert(assistente.executar("Alexa, acenda a luz do corredor").ends_with("acesas."))
	_verificar_alvos(cena, antes_interruptor, ["corredor"], true)
	print("Assistente de luzes, grupos, banheiros, estados dos bulbos e interruptor: OK")
	quit()


func _estados(cena: Node3D) -> Dictionary:
	var estados := {}
	for id in cena.luminarias:
		estados[id] = cena.luminarias[id]["luz"].visible
	return estados


func _estados_coincidem(cena: Node3D, id: String) -> bool:
	var item: Dictionary = cena.luminarias[id]
	return item["luz"].visible == item["bulbo"].emission_enabled


func _verificar_alvos(cena: Node3D, antes: Dictionary, ids: Array, acesa: bool) -> void:
	for id in cena.luminarias:
		var esperado: bool = acesa if id in ids else antes[id]
		assert(cena.luminarias[id]["luz"].visible == esperado, "Estado inesperado: " + id)
		assert(_estados_coincidem(cena, id), "Bulbo inconsistente: " + id)
