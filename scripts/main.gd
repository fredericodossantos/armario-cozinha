extends Node3D

const DATA_PATH := "res://dados/cozinha.json"
const MM := 0.001

var dados: Dictionary = {}
var modulos: Array[Dictionary] = []
var indice_selecionado := 0
var camera: Camera3D
var seletor: OptionButton
var yaw := 0.58
var inclinacao := 0.38
var distancia := 5.8
var arrastando := false
var ponto_toque := Vector2.ZERO


func _ready() -> void:
	carregar_dados()
	criar_ambiente()
	criar_modulos()
	criar_interface()
	criar_camera()


func carregar_dados() -> void:
	var arquivo := FileAccess.open(DATA_PATH, FileAccess.READ)
	if arquivo == null:
		push_error("Não foi possível abrir " + DATA_PATH)
		return
	var resultado = JSON.parse_string(arquivo.get_as_text())
	if resultado is Dictionary:
		dados = resultado
	else:
		push_error("cozinha.json precisa conter um objeto JSON")


func criar_ambiente() -> void:
	var cozinha: Dictionary = dados.get("cozinha", {})
	var largura := float(cozinha.get("largura", 3200)) * MM
	var profundidade := float(cozinha.get("profundidade", 2800)) * MM
	var altura := float(cozinha.get("altura", 2500)) * MM
	_criar_caixa("Piso", Vector3(largura, 0.08, profundidade), Vector3(0, -0.04, 0), Color("d9d1c3"))
	_criar_caixa("Parede de fundo", Vector3(largura, altura, 0.10), Vector3(0, altura * 0.5, -profundidade * 0.5), Color("eee9df"))
	_criar_caixa("Parede lateral", Vector3(0.10, altura, profundidade), Vector3(-largura * 0.5, altura * 0.5, 0), Color("e5e1d8"))

	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-48, -28, 0)
	luz.light_energy = 1.15
	add_child(luz)

	var mundo := WorldEnvironment.new()
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_SKY
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color("dce6ef")
	ambiente.ambient_light_energy = 0.7
	mundo.environment = ambiente
	add_child(mundo)


func criar_modulos() -> void:
	var lista: Array = dados.get("modulos", [])
	for item in lista:
		if not item is Dictionary:
			continue
		var dimensoes: Dictionary = item.get("dimensoes", {})
		var posicao: Dictionary = item.get("posicao", {})
		var largura := float(dimensoes.get("largura", 600)) * MM
		var altura := float(dimensoes.get("altura", 720)) * MM
		var profundidade := float(dimensoes.get("profundidade", 400)) * MM
		var origem := Vector3(float(posicao.get("x", 0)) * MM, float(posicao.get("y", 0)) * MM, float(posicao.get("z", 0)) * MM)
		var raiz := Node3D.new()
		raiz.name = String(item.get("id", "modulo"))
		raiz.position = origem
		add_child(raiz)

		var cor_corpo := Color("b9a98f") if String(item.get("tipo", "")) == "inferior" else Color("d5d0c5")
		_adicionar_caixa(raiz, "Caixa", Vector3(largura, altura, profundidade), Vector3(0, altura * 0.5, 0), cor_corpo)

		var quantidade_portas := maxi(1, int(item.get("portas", 1)))
		var largura_porta := largura / quantidade_portas
		var portas: Array[Node3D] = []
		for i in quantidade_portas:
			var pivo := Node3D.new()
			pivo.name = "Dobradiça_%d" % (i + 1)
			pivo.position = Vector3(-largura * 0.5 + largura_porta * i, 0.04, profundidade * 0.5 + 0.018)
			raiz.add_child(pivo)
			_adicionar_caixa(pivo, "Porta", Vector3(largura_porta - 0.012, altura - 0.08, 0.028), Vector3(largura_porta * 0.5, altura * 0.5, 0), Color("e7e1d5"))
			var puxador_x := largura_porta * 0.82 if i % 2 == 0 else largura_porta * 0.18
			_adicionar_caixa(pivo, "Puxador", Vector3(0.018, minf(altura * 0.28, 0.22), 0.025), Vector3(puxador_x, altura * 0.5, 0.023), Color("727b80"))
			portas.append(pivo)

		var rotulo := Label3D.new()
		rotulo.text = String(item.get("nome", item.get("id", "Módulo")))
		rotulo.font_size = 32
		rotulo.pixel_size = 0.0018
		rotulo.position = Vector3(0, altura + 0.14, 0)
		rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		raiz.add_child(rotulo)

		modulos.append({"dados": item, "raiz": raiz, "portas": portas, "abertas": false})


func criar_interface() -> void:
	var camada := CanvasLayer.new()
	add_child(camada)
	var painel := PanelContainer.new()
	painel.position = Vector2(16, 16)
	painel.custom_minimum_size = Vector2(300, 0)
	camada.add_child(painel)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 8)
	painel.add_child(coluna)

	var titulo := Label.new()
	titulo.text = "Armário da Cozinha — protótipo"
	titulo.add_theme_font_size_override("font_size", 18)
	coluna.add_child(titulo)

	var aviso := Label.new()
	aviso.text = "MEDIDAS DE DEMONSTRAÇÃO — não usar para fabricação"
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso.add_theme_color_override("font_color", Color("a64b2a"))
	coluna.add_child(aviso)

	seletor = OptionButton.new()
	for i in modulos.size():
		seletor.add_item(String(modulos[i]["dados"].get("nome", "Módulo %d" % (i + 1))), i)
	seletor.item_selected.connect(_ao_selecionar_modulo)
	coluna.add_child(seletor)

	var botao := Button.new()
	botao.text = "Abrir/fechar portas"
	botao.pressed.connect(_alternar_portas)
	coluna.add_child(botao)

	var ajuda := Label.new()
	ajuda.text = "Arraste para girar • roda do mouse para zoom • no celular, arraste com um dedo"
	ajuda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	coluna.add_child(ajuda)

	if modulos.is_empty():
		seletor.disabled = true
		botao.disabled = true


func criar_camera() -> void:
	camera = Camera3D.new()
	camera.current = true
	add_child(camera)
	_atualizar_camera()


func _atualizar_camera() -> void:
	if camera == null:
		return
	var altura_cozinha := float(dados.get("cozinha", {}).get("altura", 2500)) * MM
	var alvo := Vector3(0, altura_cozinha * 0.43, 0)
	var plano := cos(inclinacao) * distancia
	var deslocamento := Vector3(sin(yaw) * plano, sin(inclinacao) * distancia, cos(yaw) * plano)
	camera.position = alvo + deslocamento
	camera.look_at(alvo, Vector3.UP)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			arrastando = event.pressed
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			distancia = maxf(2.0, distancia - 0.35)
			_atualizar_camera()
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			distancia = minf(12.0, distancia + 0.35)
			_atualizar_camera()
	elif event is InputEventMouseMotion and arrastando:
		_rotacionar_camera(event.relative)
	elif event is InputEventScreenTouch:
		arrastando = event.pressed
		ponto_toque = event.position
	elif event is InputEventScreenDrag:
		_rotacionar_camera(event.relative)


func _rotacionar_camera(delta: Vector2) -> void:
	yaw -= delta.x * 0.006
	inclinacao = clampf(inclinacao + delta.y * 0.004, 0.12, 1.18)
	_atualizar_camera()


func _ao_selecionar_modulo(indice: int) -> void:
	indice_selecionado = indice


func _alternar_portas() -> void:
	if indice_selecionado < 0 or indice_selecionado >= modulos.size():
		return
	var modulo: Dictionary = modulos[indice_selecionado]
	var abrir := not bool(modulo["abertas"])
	var tween := create_tween().set_parallel(true)
	for i in (modulo["portas"] as Array).size():
		var pivo: Node3D = modulo["portas"][i]
		var angulo := -1.05 if i % 2 == 0 else 1.05
		tween.tween_property(pivo, "rotation:y", angulo if abrir else 0.0, 0.35)
	modulo["abertas"] = abrir
	modulos[indice_selecionado] = modulo


func _criar_caixa(nome: String, tamanho: Vector3, posicao: Vector3, cor: Color) -> void:
	var mesh := MeshInstance3D.new()
	mesh.name = nome
	var caixa := BoxMesh.new()
	caixa.size = tamanho
	mesh.mesh = caixa
	mesh.position = posicao
	mesh.material_override = _material(cor)
	add_child(mesh)


func _adicionar_caixa(pai: Node3D, nome: String, tamanho: Vector3, posicao: Vector3, cor: Color) -> void:
	var mesh := MeshInstance3D.new()
	mesh.name = nome
	var caixa := BoxMesh.new()
	caixa.size = tamanho
	mesh.mesh = caixa
	mesh.position = posicao
	mesh.material_override = _material(cor)
	pai.add_child(mesh)


func _material(cor: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = cor
	material.roughness = 0.78
	return material
