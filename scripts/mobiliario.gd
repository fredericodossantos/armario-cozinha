extends Node3D

const FormaSuave = preload("res://scripts/forma_suave.gd")
const Acabamento = preload("res://scripts/acabamento.gd")
const MM := 0.001
const MDF := Color("f5f4ee")
const INTERIOR := Color("e5e4dd")
const ALUMINIO := Color("a6adb1")
const ACO := Color("c6cbcc")
const FERRO := Color("333839")
const CARVALHO := Color("b89774")
const CHAPA := 18.0

var adicionar_caixa: Callable


func montar(tipo: String, tamanho: Vector3) -> void:
	var largura := tamanho.x
	var altura := tamanho.y
	var profundidade := tamanho.z
	if tipo == "cama":
		_montar_cama(tamanho)
		return
	if tipo == "guarda_roupa_correr":
		_montar_guarda_roupa(tamanho)
		return
	if tipo == "geladeira":
		_montar_geladeira(tamanho)
		return

	if tipo in ["aereo_portas", "aereo_nichos"]:
		_montar_aereo(tipo, tamanho)
		return

	var topo_rodape := 80.0
	_caixa(self, "Rodapé recuado", Vector3(largura, topo_rodape, profundidade - 60),
		Vector3(0, topo_rodape * 0.5, -22), INTERIOR)
	_carcarca(largura, topo_rodape, altura, profundidade)

	var frente := profundidade * 0.5 + 9
	match tipo:
		"pia":
			var base_portas := topo_rodape + 11.0
			var topo_portas := altura - 4.0
			var centro_portas := (base_portas + topo_portas) * 0.5
			var altura_portas := topo_portas - base_portas
			var meia_porta := largura * 0.5 - 5.0
			_porta("Porta esquerda da pia", -largura * 0.5 + 3, centro_portas, meia_porta, altura_portas, frente, 1)
			_porta("Porta direita da pia", largura * 0.5 - 3, centro_portas, meia_porta, altura_portas, frente, -1)
			var largura_lateral := minf(320.0, largura * 0.41)
			var eixo_divisoria := largura * 0.5 - largura_lateral
			var largura_prateleira := largura_lateral - CHAPA * 1.5
			var piso_interno := topo_rodape + CHAPA
			_caixa(self, "Divisão para panelas", Vector3(CHAPA, altura - piso_interno, profundidade),
				Vector3(eixo_divisoria, (altura + piso_interno) * 0.5, 0), INTERIOR)
			_caixa(self, "Prateleira para panelas", Vector3(largura_prateleira, CHAPA, profundidade),
				Vector3(eixo_divisoria + (largura_prateleira + CHAPA) * 0.5, 391, 0), INTERIOR)
		"nichos":
			_prateleira(largura, 495, profundidade)
			_prateleira(largura, altura - CHAPA * 0.5, profundidade)
			_identificar_nicho("Forno compacto", 295, frente)
			_identificar_nicho("Micro-ondas", 645, frente)
		"gaveteiro":
			var altura_frente := (altura - topo_rodape - 24) / 3
			for nivel in 3:
				var centro := topo_rodape + 8 + altura_frente * 0.5 + nivel * (altura_frente + 4)
				_gaveta(largura - 8, altura_frente, centro, frente, "Gaveta %d" % (nivel + 1))
		"cooktop", "panelas":
			_prateleira(largura, 391, profundidade)
			var topo_porta := altura - (79.0 if tipo == "cooktop" else 4.0)
			var base_porta := topo_rodape + 11.0
			_porta("Porta de panelas", largura * 0.5 - 3, (topo_porta + base_porta) * 0.5,
				largura - 6, topo_porta - base_porta, frente, -1)
			if tipo == "cooktop":
				_montar_cooktop(altura)


func _montar_cama(tamanho: Vector3) -> void:
	var largura := tamanho.x
	var altura := tamanho.y
	var comprimento := tamanho.z
	_caixa(self, "Base recuada da cama", Vector3(largura - 100, 140, comprimento - 140),
		Vector3(0, 70, 0), Color("82745f"))
	_caixa(self, "Estrado", Vector3(largura, altura - 340, comprimento),
		Vector3(0, 140 + (altura - 340) * 0.5, 0), CARVALHO)
	_caixa(self, "Cabeceira", Vector3(largura, 980, 45),
		Vector3(0, 490, -comprimento * 0.5 + 22.5), CARVALHO)
	_caixa(self, "Colchão", Vector3(largura - 35, 190, comprimento - 65),
		Vector3(0, altura - 105, 20), Color("eee9df"))
	_caixa(self, "Colcha", Vector3(largura - 22, 24, comprimento * 0.72),
		Vector3(0, altura, comprimento * 0.12), Color("869b98"))
	_caixa(self, "Dobra da colcha", Vector3(largura - 22, 29, 175),
		Vector3(0, altura + 17, -comprimento * 0.19), Color("a4b4ae"))
	for lado in [-1.0, 1.0]:
		var travesseiro := MeshInstance3D.new()
		travesseiro.name = "Travesseiro"
		travesseiro.mesh = FormaSuave.caixa(Vector3(largura * 0.37, 95, 360) * MM, 0.04)
		travesseiro.position = Vector3(lado * largura * 0.24, altura + 44, -comprimento * 0.33) * MM
		travesseiro.material_override = Acabamento.criar("tecido", Color("faf6ec"))
		add_child(travesseiro)


func _montar_guarda_roupa(tamanho: Vector3) -> void:
	var largura := tamanho.x
	var altura := tamanho.y
	var profundidade := tamanho.z
	var base := 65.0
	var fundo := profundidade - 63
	_carcarca(largura, base, altura, profundidade)
	_caixa(self, "Rodapé", Vector3(largura - 30, base, fundo),
		Vector3(0, base * 0.5, -27), CARVALHO)
	_caixa(self, "Painel de fundo", Vector3(largura - 2 * CHAPA, altura - base, CHAPA),
		Vector3(0, (base + altura) * 0.5, -(profundidade - CHAPA) * 0.5), INTERIOR)
	_caixa(self, "Divisão interna", Vector3(CHAPA, altura - base, fundo),
		Vector3(0, (base + altura) * 0.5, -32), INTERIOR)
	_prateleira(largura, altura - CHAPA * 0.5, profundidade)
	_caixa(self, "Maleiro", Vector3(largura - 2 * CHAPA, CHAPA, fundo),
		Vector3(0, altura - 345, -32), INTERIOR)
	for nivel in [0.23, 0.43, 0.63]:
		_caixa(self, "Prateleira lateral", Vector3(largura * 0.5 - 1.5 * CHAPA, CHAPA, fundo),
			Vector3(largura * 0.25 - CHAPA * 0.25, altura * nivel, -32), INTERIOR)
	_caixa(self, "Cabideiro", Vector3(largura * 0.5 - 1.5 * CHAPA, 24, 22),
		Vector3(-largura * 0.25 + CHAPA * 0.25, altura - 445, -24), ALUMINIO)
	for y in [base + 10, altura - 25]:
		_caixa(self, "Trilho duplo", Vector3(largura - 2 * CHAPA, 14, 66),
			Vector3(0, y, profundidade * 0.5 - 36), ALUMINIO)

	var folhas: Array[Node3D] = []
	var largura_folha := largura * 0.5 - 10
	var altura_folha := altura - base - 47
	for lado in [-1.0, 1.0]:
		var x: float = lado * (largura * 0.25 - 14)
		var folha := Node3D.new()
		folha.name = "Porta de correr " + ("esquerda" if lado < 0 else "direita")
		folha.position = Vector3(x, base + 20 + altura_folha * 0.5,
			profundidade * 0.5 - 34 + lado * 16) * MM
		add_child(folha)
		folha.set_meta("movimento", "position:x")
		folha.set_meta("curso", -x * MM)
		_caixa(folha, "Painel da porta", Vector3(largura_folha, altura_folha, CHAPA), Vector3.ZERO,
			CARVALHO if lado < 0 else Color("e6ded0"))
		_caixa(folha, "Puxador vertical", Vector3(14, 395, 13),
			Vector3(lado * (largura_folha * 0.5 - 59), -75, 12), FERRO)
		folhas.append(folha)
	folhas[0].set_meta("outra_folha", folhas[1])
	folhas[1].set_meta("outra_folha", folhas[0])


func _montar_aereo(tipo: String, tamanho: Vector3) -> void:
	var largura := tamanho.x
	var altura := tamanho.y
	var profundidade := tamanho.z
	var frente := profundidade * 0.5 + 9
	_carcarca(largura, 0, altura, profundidade)
	_prateleira(largura, altura - CHAPA * 0.5, profundidade)
	if tipo == "aereo_nichos":
		var divisao := roundf(altura * 0.55)
		_prateleira(largura, divisao, profundidade)
		_identificar_nicho("Forno compacto", divisao * 0.5, frente)
		_identificar_nicho("Micro-ondas", (divisao + altura) * 0.5, frente)
	else:
		_caixa(self, "Painel de fundo", Vector3(largura - 2 * CHAPA, altura - 2 * CHAPA, CHAPA),
			Vector3(0, altura * 0.5, -(profundidade - CHAPA) * 0.5), INTERIOR)
		_prateleira(largura, altura * 0.5, profundidade)
		var meia_porta := largura * 0.5 - 5
		_porta("Porta esquerda do aéreo", -largura * 0.5 + 3, altura * 0.5, meia_porta, altura - 6, frente, 1)
		_porta("Porta direita do aéreo", largura * 0.5 - 3, altura * 0.5, meia_porta, altura - 6, frente, -1)


func _carcarca(largura: float, base: float, topo: float, profundidade: float) -> void:
	var altura := topo - base
	for lado in [-1, 1]:
		_caixa(self, "Lateral", Vector3(CHAPA, altura, profundidade),
			Vector3(lado * (largura - CHAPA) * 0.5, base + altura * 0.5, 0), MDF)
	_prateleira(largura, base + CHAPA * 0.5, profundidade)


func _prateleira(largura: float, altura: float, profundidade: float) -> void:
	_caixa(self, "Prateleira ou divisão", Vector3(largura - 2 * CHAPA, CHAPA, profundidade),
		Vector3(0, altura, 0), INTERIOR)


func _porta(nome_porta: String, eixo: float, altura: float, largura: float, medida_vertical: float,
		frente: float, sentido: int, cor: Color = MDF) -> void:
	var folha := Node3D.new()
	folha.name = nome_porta
	folha.position = Vector3(eixo, altura, frente) * MM
	add_child(folha)
	folha.set_meta("movimento", "rotation:y")
	folha.set_meta("curso", -sentido * 1.44)
	_caixa(folha, "Frente da porta", Vector3(largura, medida_vertical, CHAPA),
		Vector3(sentido * largura * 0.5, 0, 0), cor)
	_caixa(folha, "Puxador de alumínio", Vector3(14, 124, 28),
		Vector3(sentido * (largura - 34), medida_vertical * 0.23, 16), ALUMINIO)


func _gaveta(largura: float, altura: float, centro: float, frente: float, nome_gaveta: String) -> void:
	var gaveta := Node3D.new()
	gaveta.name = nome_gaveta
	gaveta.position = Vector3(0, centro, frente) * MM
	add_child(gaveta)
	gaveta.set_meta("movimento", "position:z")
	gaveta.set_meta("curso", gaveta.position.z + 0.295)
	_caixa(gaveta, "Frente da gaveta", Vector3(largura, altura, CHAPA), Vector3.ZERO, MDF)
	_caixa(gaveta, "Perfil superior de alumínio", Vector3(largura, 18, 27),
		Vector3(0, altura * 0.5 - 9, 7), ALUMINIO)
	var caixa_interna := largura - 42
	_caixa(gaveta, "Fundo da gaveta", Vector3(caixa_interna, 12, 375),
		Vector3(0, -56, -198), INTERIOR)
	_caixa(gaveta, "Traseira da gaveta", Vector3(caixa_interna, 88, 12),
		Vector3(0, -8, -380), INTERIOR)
	for lado in [-1, 1]:
		_caixa(gaveta, "Divisória lateral da gaveta", Vector3(12, 88, 375),
			Vector3(lado * caixa_interna * 0.5, -8, -198), INTERIOR)


func _identificar_nicho(texto: String, altura: float, frente: float) -> void:
	var rotulo := Label3D.new()
	rotulo.text = texto
	rotulo.font_size = 36
	rotulo.pixel_size = 0.0011
	rotulo.outline_size = 0
	rotulo.modulate = Color("4c5253")
	rotulo.position = Vector3(0, altura, frente - 100) * MM
	add_child(rotulo)


func _montar_cooktop(altura_armario: float) -> void:
	var superficie := altura_armario + 74
	_caixa(self, "Mesa metálica do cooktop", Vector3(295, 8, 490),
		Vector3(0, superficie, 1), ACO)
	for z in [-118, 31]:
		var queimador := MeshInstance3D.new()
		var disco := CylinderMesh.new()
		disco.top_radius = 0.047 if z < 0 else 0.035
		disco.bottom_radius = disco.top_radius
		disco.height = 0.016
		queimador.mesh = disco
		var material := StandardMaterial3D.new()
		material.albedo_color = FERRO
		queimador.material_override = material
		queimador.position = Vector3(0, superficie + 11, z) * MM
		add_child(queimador)
		_caixa(self, "Grelha", Vector3(156, 8, 12), Vector3(0, superficie + 23, z), FERRO)
		_caixa(self, "Grelha", Vector3(12, 8, 148), Vector3(0, superficie + 23, z), FERRO)
	for x in [-54, 54]:
		_caixa(self, "Manípulo do cooktop", Vector3(31, 13, 30), Vector3(x, superficie + 9, 176), FERRO)


func _montar_geladeira(tamanho: Vector3) -> void:
	var largura := tamanho.x
	var altura := tamanho.y
	var profundidade := tamanho.z
	_carcarca(largura, 35, altura, profundidade)
	_caixa(self, "Fundo da geladeira", Vector3(largura - 2 * CHAPA, altura - 35, CHAPA),
		Vector3(0, (altura + 35) * 0.5, -(profundidade - CHAPA) * 0.5), INTERIOR)
	for nivel in [405, 715, 1030, 1240, altura - 9]:
		_prateleira(largura, nivel, profundidade)
	var frente := profundidade * 0.5 + 17
	_porta("Porta da geladeira", largura * 0.5 - 3, 627, largura - 6, 1208, frente, -1, ACO)
	_porta("Porta do congelador", largura * 0.5 - 3, (altura + 1249) * 0.5,
		largura - 6, altura - 1255, frente, -1, ACO)


func _caixa(pai: Node3D, nome_caixa: String, tamanho: Vector3, centro: Vector3, cor: Color) -> void:
	var peca: MeshInstance3D = adicionar_caixa.call(pai, nome_caixa, tamanho * MM, centro * MM, cor)
	if cor == CARVALHO:
		peca.material_override = Acabamento.criar("madeira", Color("eee1ce"))
	elif nome_caixa in ["Colchão", "Colcha", "Dobra da colcha"]:
		peca.material_override = Acabamento.criar("tecido", cor)


static func alternar_frente(peca: Node3D) -> void:
	if peca.has_meta("outra_folha") and not peca.get_meta("aberto", false):
		var outra: Node3D = peca.get_meta("outra_folha")
		if outra.get_meta("aberto", false):
			peca = outra
	var movimento: String = peca.get_meta("movimento")
	var aberto: bool = peca.get_meta("aberto", false)
	var fechado: float = peca.get_meta("fechado", peca.get_indexed(movimento))
	peca.set_meta("fechado", fechado)
	var anterior: Tween = peca.get_meta("animacao", null) if peca.has_meta("animacao") else null
	if anterior != null and anterior.is_valid():
		anterior.kill()
	var animacao := peca.create_tween()
	peca.set_meta("animacao", animacao)
	peca.set_meta("aberto", not aberto)
	var destino: float = fechado if aberto else peca.get_meta("curso")
	animacao.tween_property(peca, movimento, destino, 0.26).set_trans(Tween.TRANS_SINE)
