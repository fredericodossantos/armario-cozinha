extends Node3D

# Peças e arte criadas com geometria original, independentes da arquitetura.
var obstaculos: Array[Dictionary] = []
var ativo := false
var avatar: CharacterBody3D
var materiais: Dictionary = {}
const FormaSuave = preload("res://scripts/forma_suave.gd")
const Acabamento = preload("res://scripts/acabamento.gd")

func montar(ponto: Callable, personagem: CharacterBody3D) -> void:
	avatar = personagem
	# Coordenadas na mesma planta usada pela arquitetura.
	_sofa(ponto.call(301, 709, 0))
	_mesa(ponto.call(389, 695, 0), Vector3(1.05, 0.74, 0.72), "Mesa de jantar")
	for p in [[389, 665], [389, 725]]:
		_cadeira(ponto.call(p[0], p[1], 0))
	_mesa(ponto.call(358, 598, 0), Vector3(0.65, 0.38, 0.48), "Mesa de centro")
	_cama(ponto.call(235, 511, 0), "Cama do quarto")
	_cama(ponto.call(218, 779, 0), "Cama da suíte", PI / 2)
	_mesa(ponto.call(85, 490, 0), Vector3(0.38, 0.50, 0.38), "Mesa de cabeceira do quarto do fundo")
	_abajur(ponto.call(85, 490, 0.50))
	_mesa(ponto.call(335, 527, 0), Vector3(0.38, 0.45, 0.38), "Mesa da varanda")
	_quadro(ponto.call(286, 769, 1.55), PI)
	_quadro(ponto.call(265, 811, 1.55), PI / 2)
	_quadro(ponto.call(195, 541, 1.55), -PI / 2)
	visible = false

func _peca(pai: Node3D, nome: String, tamanho: Vector3, pos: Vector3, cor: String) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.name = nome
	var caixa := BoxMesh.new()
	caixa.size = tamanho
	m.mesh = caixa
	m.position = pos
	if not materiais.has(cor):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(cor)
		mat.roughness = 0.85
		materiais[cor] = mat
	m.material_override = materiais[cor]
	if nome in ["Assento", "Encosto", "Braço", "Almofada", "Colcha", "Travesseiro"]:
		m.mesh = FormaSuave.caixa(tamanho, minf(0.08, tamanho.y * 0.35))
		m.material_override = Acabamento.criar("tecido", Color(cor))
	elif nome in ["Tampo", "Cabeceira"]:
		m.material_override = Acabamento.criar("madeira", Color("e7d4bf"))
	pai.add_child(m)
	return m

func _objeto(nome: String, pos: Vector3, dimensoes: Vector3) -> Node3D:
	var n := Node3D.new()
	n.name = nome
	n.position = pos
	add_child(n)
	var corpo := StaticBody3D.new()
	corpo.collision_layer = 0
	n.add_child(corpo)
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = dimensoes
	forma.shape = caixa
	forma.position.y = dimensoes.y * 0.5
	corpo.add_child(forma)
	obstaculos.append({"corpo": corpo, "tamanho": dimensoes})
	return n

func _sofa(pos: Vector3) -> void:
	var n := _objeto("Sofá", pos, Vector3(0.75, 0.85, 1.8))
	_peca(n, "Assento", Vector3(0.75, 0.36, 1.8), Vector3(0, 0.25, 0), "c9b9a3")
	_peca(n, "Encosto", Vector3(0.18, 0.65, 1.8), Vector3(0.29, 0.52, 0), "b4a58e")
	for z in [-0.77, 0.77]:
		_peca(n, "Braço", Vector3(0.75, 0.48, 0.18), Vector3(0, 0.32, z), "b4a58e")
	for z in [-0.42, 0.25]:
		_peca(n, "Almofada", Vector3(0.16, 0.30, 0.48), Vector3(0.15, 0.57, z), "79846d" if z < 0 else "b76e54")
	for z in [-0.62, 0.0, 0.62]:
		_peca(n, "Almofada", Vector3(0.53, 0.12, 0.56), Vector3(-0.04, 0.46, z), "d7c9b4")

func _mesa(pos: Vector3, dim: Vector3, nome: String) -> void:
	var n := _objeto(nome, pos, dim)
	_peca(n, "Tampo", Vector3(dim.x, 0.06, dim.z), Vector3(0, dim.y - 0.03, 0), "9b7353")
	for x in [-0.4, 0.4]:
		for z in [-0.4, 0.4]:
			_peca(n, "Pé", Vector3(0.05, dim.y - 0.06, 0.05), Vector3(x * dim.x, (dim.y - 0.06) / 2, z * dim.z), "70513d")

func _cadeira(pos: Vector3) -> void:
	var n := _objeto("Cadeira", pos, Vector3(0.40, 0.83, 0.42))
	_peca(n, "Assento", Vector3(0.40, 0.08, 0.42), Vector3(0, 0.46, 0), "c5ae93")
	_peca(n, "Encosto", Vector3(0.40, 0.40, 0.07), Vector3(0, 0.65, 0.18), "9b7353")
	for x in [-0.16, 0.16]:
		for z in [-0.16, 0.16]:
			_peca(n, "Pé", Vector3(0.04, 0.44, 0.04), Vector3(x, 0.22, z), "70513d")

func _cama(pos: Vector3, nome: String, rotacao: float = 0.0) -> void:
	var n := _objeto(nome, pos, Vector3(1.45, 0.65, 1.85))
	n.rotation.y = rotacao
	_peca(n, "Base", Vector3(1.45, 0.26, 1.85), Vector3(0, 0.16, 0), "94735d")
	_peca(n, "Colcha", Vector3(1.40, 0.22, 1.78), Vector3(0, 0.40, 0), "d7c9b5")
	_peca(n, "Cabeceira", Vector3(1.45, 0.65, 0.10), Vector3(0, 0.34, -0.88), "aa8c74")
	for x in [-0.35, 0.35]:
		_peca(n, "Travesseiro", Vector3(0.55, 0.10, 0.35), Vector3(x, 0.56, -0.55), "f4eee3")

func _abajur(pos: Vector3) -> void:
	var n := Node3D.new()
	n.name = "Abajur"
	n.position = pos
	add_child(n)
	_peca(n, "Base", Vector3(0.12, 0.25, 0.12), Vector3(0, 0.125, 0), "ad8a61")
	_peca(n, "Cúpula", Vector3(0.27, 0.22, 0.27), Vector3(0, 0.34, 0), "f4e3bf")
	var luz := OmniLight3D.new()
	luz.position.y = 0.35
	luz.light_color = Color("ffdb9c")
	luz.light_energy = 0.3
	luz.omni_range = 1.8
	n.add_child(luz)

func _quadro(pos: Vector3, rotacao: float) -> void:
	var n := Node3D.new()
	n.name = "Quadro abstrato original"
	n.position = pos
	n.rotation.y = rotacao
	add_child(n)
	_peca(n, "Moldura", Vector3(0.70, 0.58, 0.035), Vector3.ZERO, "684d3b")
	_peca(n, "Tela", Vector3(0.64, 0.52, 0.02), Vector3(0, 0, 0.025), "e6dac5")
	var circulo := CylinderMesh.new()
	circulo.top_radius = 0.13
	circulo.bottom_radius = 0.13
	circulo.height = 0.006
	circulo.radial_segments = 32
	for indice in 2:
		var forma := _peca(n, "Forma abstrata", Vector3.ONE, Vector3(-0.11 + indice * 0.24, 0.04 - indice * 0.10, 0.04), "b8795f" if indice == 0 else "708069")
		forma.mesh = circulo
		forma.rotation.x = PI / 2
		forma.scale = Vector3(0.92, 1.0, 1.38 - indice * 0.23)

func alternar(ligado: bool) -> void:
	ativo = ligado
	visible = ligado
	_atualizar_colisoes()

func _physics_process(_delta: float) -> void:
	if ativo:
		_atualizar_colisoes()

func _atualizar_colisoes() -> void:
	for item in obstaculos:
		var corpo: StaticBody3D = item.corpo
		var tamanho: Vector3 = item.tamanho
		var local := corpo.to_local(avatar.global_position)
		# Não habilitar uma peça sobre o avatar; ela volta a ser sólida ao sair.
		var sobreposto := absf(local.x) < tamanho.x / 2 + 0.19 and absf(local.z) < tamanho.z / 2 + 0.19 and local.y < tamanho.y and local.y + 1.8 > 0
		corpo.collision_layer = 1 if ativo and not sobreposto else 0
