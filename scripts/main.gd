extends Node3D

const DATA_PATH := "res://dados/cozinha.json"
const MM := 0.001
const Pia := preload("res://scripts/pia.gd")
const Mobiliario := preload("res://scripts/mobiliario.gd")
const LIMIAR_TOQUE := 9.0
const CORES := {
	"parede": Color("f5f3ef"),
	"rodape": Color("c6beb0"),
	"granito": Color("ffffff"),
	"metal": Color("929a9c"),
	"aluminio": Color("c8c6bd"),
	"louca": Color("f4f2eb"),
	"vidro": Color("435463"),
	"madeira": Color("805235"),
	"escuro": Color("26272a"),
}

var dados: Dictionary = {}
var modulos: Array[Dictionary] = []
var indice_selecionado := 0
var camera: Camera3D
var seletor: OptionButton
var yaw := 0.58
var inclinacao := 0.38
var distancia := 5.8
var arrastando := false
var toques: Dictionary = {}
var toque_para_abrir := -1
var inicio_toque := Vector2.ZERO
var clique_para_abrir := false
var inicio_clique := Vector2.ZERO
var zoom_interno := 1.0
var paredes: Array[Node3D] = []
var teto: Node3D
var luminarias: Dictionary = {}
var apartamento: Node3D
var folha_porta_varanda: Node3D
var yaw_interno := -0.12
var inclinacao_interna := -0.10
enum Vista { GERAL, INTERIOR, SALA, CAMINHAR, APARTAMENTO }
enum Movimento { FRENTE, TRAS, SUBIR, DESCER, ESQUERDA, DIREITA }

var vista := Vista.GERAL
var extensao_hall := 0.0
var rotacao_sala := Vector2.ZERO
var zoom_sala := 1.0
var tamanho_cozinha := Vector3(3.2, 2.5, 2.8)
var materiais: Dictionary = {}
var seletor_vistas: OptionButton
var botoes_caminhada: Array[Button] = []
var toques_caminhada: Dictionary = {}
var posicao_caminhada := Vector3.ZERO
var rotacao_caminhada := Vector2(-0.12, -0.10)
var zoom_caminhada := 1.0


func _ready() -> void:
	carregar_dados()
	criar_ambiente()
	criar_modulos()
	criar_apartamento()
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
	tamanho_cozinha = Vector3(
		float(cozinha.get("largura", 3200)),
		float(cozinha.get("altura", 2500)),
		float(cozinha.get("profundidade", 2800))
	) * MM
	var largura := tamanho_cozinha.x
	var altura := tamanho_cozinha.y
	var profundidade := tamanho_cozinha.z
	extensao_hall = maxf(float(dados.get("hall", {}).get("extensao", 0)), 0.0) * MM
	_criar_caixa("Base do piso", Vector3(largura, 0.08, profundidade + extensao_hall),
		Vector3(0, -0.045 if dados.has("elementos") else -0.04, extensao_hall * 0.5), Color("bcb4a7"))
	if dados.has("elementos"):
		criar_elementos()
		criar_pia()
		criar_revestimentos()
		criar_luminarias()
		vista = Vista.INTERIOR
		yaw = 0.72
		inclinacao = 0.67
	else:
		_criar_caixa("Parede de fundo", Vector3(largura, altura, 0.10), Vector3(0, altura * 0.5, -profundidade * 0.5), Color("eee9df"))
		_criar_caixa("Parede lateral", Vector3(0.10, altura, profundidade), Vector3(-largura * 0.5, altura * 0.5, 0), Color("e5e1d8"))

	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-48, -28, 0)
	luz.light_energy = 0.175 if not luminarias.is_empty() else 1.15
	add_child(luz)

	var mundo := WorldEnvironment.new()
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_COLOR
	ambiente.background_color = Color("afb9bf")
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color("fffdf8")
	ambiente.ambient_light_energy = 0.425 if not luminarias.is_empty() else 0.7
	mundo.environment = ambiente
	add_child(mundo)


func criar_apartamento() -> void:
	var dados_planta = JSON.parse_string(FileAccess.get_file_as_string("res://dados/apartamento.json"))
	if not dados_planta is Dictionary:
		return
	apartamento = Node3D.new()
	apartamento.name = "Apartamento"
	add_child(apartamento)
	apartamento.hide()
	for piso in dados_planta["pisos"]:
		var limites: Array = piso.slice(0, 4)
		_bloco_planta("Piso do apartamento", limites, -0.10, -0.012, Color(String(piso[4])))
		_bloco_planta("Teto do apartamento", limites, 2.65, 2.71, CORES["parede"])
		if piso.size() > 5:
			var primeiro := _ponto_planta(limites[0], limites[1], 0)
			var ultimo := _ponto_planta(limites[2], limites[3], 0)
			var area := Rect2(primeiro.x, primeiro.z, ultimo.x - primeiro.x, ultimo.z - primeiro.z).abs()
			_criar_placas_piso(apartamento, area, Vector2(0.45, 0.45), Color(String(piso[5])), 0.002)
	for parede in dados_planta["paredes"]:
		var limites := [minf(parede[0], parede[2]) - 3, minf(parede[1], parede[3]) - 3,
			maxf(parede[0], parede[2]) + 3, maxf(parede[1], parede[3]) + 3]
		_bloco_planta("Parede do apartamento", limites, 0, 2.65, Color("f5f3ef"))
	for caixa in dados_planta.get("caixas", []):
		_bloco_planta(caixa[0], caixa[1], caixa[2], caixa[3], Color(caixa[4]))
	if dados_planta.has("guarda_corpo"):
		_criar_guarda_corpo(dados_planta["guarda_corpo"])
	for ambiente in dados_planta["ambientes"]:
		var rotulo := Label3D.new()
		rotulo.text = ambiente[0]
		rotulo.font_size = 44
		rotulo.pixel_size = 0.004
		rotulo.modulate = Color("223746")
		rotulo.outline_modulate = Color("ffffff")
		rotulo.outline_size = 8
		rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		rotulo.position = _ponto_planta(ambiente[1], ambiente[2], 1.58)
		apartamento.add_child(rotulo)


func _ponto_planta(x: float, z: float, altura: float) -> Vector3:
	# A largura livre da cozinha e a medida B calibram os dois eixos da imagem.
	return Vector3((548.0 - x) * (1.78 / 94.0) - 0.89, altura,
		(z - 522.0) * (4.03 / 204.0) - 1.955)


func _bloco_planta(nome: String, limites: Array, base: float, topo: float, cor: Color) -> void:
	var primeiro := _ponto_planta(limites[0], limites[1], base)
	var ultimo := _ponto_planta(limites[2], limites[3], topo)
	_adicionar_caixa(apartamento, nome, (ultimo - primeiro).abs(), (primeiro + ultimo) * 0.5, cor)


func _criar_guarda_corpo(detalhes: Dictionary) -> void:
	var trecho: Array = detalhes["trecho"]
	var base := float(detalhes["base"])
	var topo := float(detalhes["topo"])
	var primeiro := _ponto_planta(trecho[2], trecho[1], base)
	var ultimo := _ponto_planta(trecho[0], trecho[1], topo)
	var largura := ultimo.x - primeiro.x
	var cor := Color("868c8f")
	var grade := Node3D.new()
	grade.name = "Guarda-corpo da varanda"
	apartamento.add_child(grade)
	for altura in [base + 0.025, topo - 0.025]:
		_adicionar_caixa(grade, "Travessa", Vector3(largura, 0.05, 0.05),
			Vector3((primeiro.x + ultimo.x) * 0.5, altura, primeiro.z), cor)
	var intervalos := ceili(largura / 0.11)
	for indice in range(1, intervalos):
		var x := lerpf(primeiro.x, ultimo.x, float(indice) / intervalos)
		_adicionar_caixa(grade, "Barra vertical", Vector3(0.026, topo - base, 0.028),
			Vector3(x, (base + topo) * 0.5, primeiro.z), cor)

	var altura_rede := float(detalhes["topo_rede"]) - base
	var malha := ImmediateMesh.new()
	var material := _material(Color("c8c2b5"))
	malha.surface_begin(Mesh.PRIMITIVE_LINES, material)
	# Cada diagonal é recortada nas bordas do retângulo da rede.
	for indice in range(-ceili(altura_rede / 0.12), ceili(largura / 0.12)):
		var x := indice * 0.12
		var inicio := maxf(0, -x)
		var fim := minf(altura_rede, largura - x)
		if inicio >= fim:
			continue
		for borda in [0.0, largura]:
			var sentido := 1.0 if borda == 0.0 else -1.0
			malha.surface_add_vertex(primeiro + Vector3(borda + sentido * (x + inicio), inicio, -0.04))
			malha.surface_add_vertex(primeiro + Vector3(borda + sentido * (x + fim), fim, -0.04))
	malha.surface_end()
	var rede := MeshInstance3D.new()
	rede.name = "Rede de proteção da varanda"
	rede.mesh = malha
	grade.add_child(rede)


func criar_luminarias() -> void:
	var pontos: Array = dados.get("luminarias", [])
	if pontos.is_empty():
		return

	teto = Node3D.new()
	teto.name = "Teto"
	add_child(teto)
	paredes.append(teto)
	_adicionar_caixa(teto, "Forro", Vector3(tamanho_cozinha.x, 0.06, tamanho_cozinha.z + extensao_hall),
		Vector3(0, tamanho_cozinha.y + 0.03, extensao_hall * 0.5), CORES["parede"])

	var material_base := _material(Color("e4e0d7"))
	for ponto in pontos:
		var id := String(ponto["id"])
		var conjunto := Node3D.new()
		conjunto.name = String(ponto["nome"])
		conjunto.position = Vector3(float(ponto["x"]) * MM, tamanho_cozinha.y, float(ponto["z"]) * MM)
		add_child(conjunto)

		var descida := float(ponto["pendente"]) * MM
		var suporte := CylinderMesh.new()
		suporte.top_radius = 0.063
		suporte.bottom_radius = 0.050
		suporte.height = 0.025
		_malha_luminaria(conjunto, "Base no teto", suporte, material_base, -0.0125)
		var haste := CylinderMesh.new()
		haste.top_radius = 0.013
		haste.bottom_radius = 0.019
		haste.height = descida - 0.035
		_malha_luminaria(conjunto, "Haste e soquete", haste, material_base, -(descida + 0.015) * 0.5)

		var cor := Color(String(ponto["cor"]))
		var material_bulbo := _material(Color("e6e3dd"))
		material_bulbo.emission_enabled = true
		material_bulbo.emission = cor
		material_bulbo.emission_energy_multiplier = 0.9
		var bulbo := SphereMesh.new()
		bulbo.radius = 0.032
		bulbo.height = 0.071
		_malha_luminaria(conjunto, "Bulbo", bulbo, material_bulbo, -descida)

		var luz := OmniLight3D.new()
		luz.name = "Luz"
		luz.position.y = -descida - 0.075
		luz.light_color = cor
		luz.light_energy = float(ponto["intensidade"])
		luz.omni_range = 4.65
		luz.omni_attenuation = 1.35
		conjunto.add_child(luz)
		luminarias[id] = {"luz": luz, "bulbo": material_bulbo}


func _malha_luminaria(pai: Node3D, nome: String, malha: Mesh, material: Material, y: float) -> void:
	var instancia := MeshInstance3D.new()
	instancia.name = nome
	instancia.mesh = malha
	instancia.position.y = y
	instancia.material_override = material
	pai.add_child(instancia)


func _alternar_luz(id: String) -> void:
	if not luminarias.has(id):
		return
	var luz: OmniLight3D = luminarias[id]["luz"]
	var bulbo: StandardMaterial3D = luminarias[id]["bulbo"]
	luz.visible = not luz.visible
	bulbo.emission_enabled = luz.visible


func criar_revestimentos() -> void:
	var revestimentos: Dictionary = dados.get("revestimentos", {})
	var piso: Dictionary = revestimentos.get("piso", {})
	var passo_x := float(piso.get("largura_peca", 450)) * MM
	var passo_z := float(piso.get("profundidade_peca", 450)) * MM
	var placas := Node3D.new()
	placas.name = "Revestimentos"
	add_child(placas)
	var metade := tamanho_cozinha * 0.5
	var area := Rect2(-metade.x, -metade.z, tamanho_cozinha.x, tamanho_cozinha.z + extensao_hall)
	_criar_placas_piso(placas, area, Vector2(passo_x, passo_z), Color("dcd5c8"))

	var trechos: Array = revestimentos.get("trechos_parede_pia", [revestimentos.get("parede_pia", {})])
	var parede: Node3D = get_node_or_null("Parede da pia")
	if parede == null:
		parede = placas
	for trecho in trechos:
		criar_azulejos(parede, trecho)


func _criar_placas_piso(pai: Node3D, area: Rect2, passo: Vector2, cor: Color, nivel := 0.0) -> void:
	if passo.x <= 0.005 or passo.y <= 0.005:
		return
	var material := _material(cor)
	for coluna in ceili(area.size.x / passo.x):
		var x := area.position.x + coluna * passo.x
		var largura := minf(passo.x, area.end.x - x)
		for linha in ceili(area.size.y / passo.y):
			var z := area.position.y + linha * passo.y
			var profundidade := minf(passo.y, area.end.y - z)
			_adicionar_caixa(pai, "Piso", Vector3(maxf(largura - 0.004, 0.001), 0.008, maxf(profundidade - 0.004, 0.001)),
				Vector3(x + largura * 0.5, nivel - 0.004, z + profundidade * 0.5), cor, material)


func criar_azulejos(parede: Node3D, azulejos: Dictionary) -> void:
	var limites := ler_limites(azulejos.get("limites", []))
	if not limites.has_volume():
		return
	var inicio := limites.position
	var fim := limites.end
	var passo_z := float(azulejos.get("largura_peca", 445)) * MM
	var passo_y := float(azulejos.get("altura_peca", 300)) * MM
	if passo_z <= 0.005 or passo_y <= 0.005:
		return
	_adicionar_caixa(parede, "Rejunte", limites.size, limites.get_center(), Color("c5beb0"))
	for linha in ceili(limites.size.y / passo_y):
		var y := inicio.y + linha * passo_y
		var altura := minf(passo_y, fim.y - y)
		for coluna in ceili(limites.size.z / passo_z):
			var z := inicio.z + coluna * passo_z
			var largura := minf(passo_z, fim.z - z)
			_adicionar_caixa(parede, "Azulejo", Vector3(0.002, maxf(altura - 0.003, 0.001), maxf(largura - 0.003, 0.001)),
				Vector3(fim.x, y + altura * 0.5, z + largura * 0.5), Color("e2ddd1"))


func criar_elementos() -> void:
	var grupos_de_parede: Array = dados.get("paredes", ["Parede direita"])
	var porta: Dictionary = dados.get("porta_varanda", {})
	for grupo in dados["elementos"]:
		var raiz := Node3D.new()
		raiz.name = grupo
		add_child(raiz)
		if grupo in grupos_de_parede:
			paredes.append(raiz)
		if grupo == "Parede da porta de alumínio" and not porta.is_empty():
			var dobradica: Array = porta["dobradica"]
			folha_porta_varanda = Node3D.new()
			folha_porta_varanda.name = "Folha da porta da varanda"
			folha_porta_varanda.position = Vector3(dobradica[0], dobradica[1], dobradica[2]) * MM
			raiz.add_child(folha_porta_varanda)
		for elemento in dados["elementos"][grupo]:
			var limites := ler_limites(elemento.get("limites", []))
			if not limites.has_volume():
				push_warning("Limites inválidos: " + String(elemento.get("nome", grupo)))
				continue
			var tipo := String(elemento.get("material", "parede"))
			if not materiais.has(tipo):
				materiais[tipo] = criar_material_elemento(tipo)
			var pai := raiz
			if elemento.get("folha", false) and folha_porta_varanda != null:
				pai = folha_porta_varanda
			var caixa := _adicionar_caixa(pai, elemento.get("nome", "Elemento"), limites.size,
				limites.get_center() - pai.position, Color.WHITE, materiais[tipo])
			if elemento.has("luz"):
				caixa.set_meta("luz", String(elemento["luz"]))


func criar_pia() -> void:
	if not dados.has("pia"):
		return
	var modelo: Dictionary = dados["pia"]
	var tampo := ler_limites(modelo.get("tampo", []))
	var cuba := ler_limites(modelo.get("cuba", []))
	if not tampo.has_volume() or not cuba.has_volume() or not is_equal_approx(tampo.end.y, cuba.end.y):
		push_warning("Limites inválidos para o tampo ou a cuba")
		return
	if cuba.position.x < tampo.position.x or cuba.end.x > tampo.end.x or cuba.position.z < tampo.position.z or cuba.end.z > tampo.end.z:
		push_warning("A cuba precisa ficar dentro do tampo")
		return
	var pia := Pia.new()
	pia.name = "Pia"
	add_child(pia)
	var inox := criar_material_elemento("metal")
	inox.metallic = 0.55
	inox.albedo_color = Color("aab4ba")
	inox.cull_mode = BaseMaterial3D.CULL_DISABLED
	var pedra: StandardMaterial3D = materiais.get("granito")
	if pedra == null:
		pedra = criar_material_elemento("granito")
	pia.montar(tampo, cuba, float(modelo.get("raio_cantos", 50)) * MM, pedra, inox)


func ler_limites(valores: Variant) -> AABB:
	if not valores is Array or valores.size() != 2:
		return AABB()
	var pontos: Array[Vector3] = []
	for ponto in valores:
		if not ponto is Array or ponto.size() != 3:
			return AABB()
		for coordenada in ponto:
			if not (coordenada is float or coordenada is int):
				return AABB()
		pontos.append(Vector3(ponto[0], ponto[1], ponto[2]) * MM)
	var inicio := pontos[0]
	var fim := pontos[1]
	var metade := tamanho_cozinha * 0.5
	if not inicio.is_finite() or not fim.is_finite() or inicio.x >= fim.x or inicio.y >= fim.y or inicio.z >= fim.z:
		return AABB()
	if inicio.x < -metade.x or fim.x > metade.x or inicio.y < 0 or fim.y > tamanho_cozinha.y or inicio.z < -metade.z or fim.z > metade.z + extensao_hall + 0.00001:
		return AABB()
	return AABB(inicio, fim - inicio)


func criar_material_elemento(tipo: String) -> StandardMaterial3D:
	var material := _material(CORES.get(tipo, CORES["parede"]))
	if tipo == "metal" or tipo == "vidro":
		material.roughness = 0.32
	elif tipo == "granito":
		var noise := FastNoiseLite.new()
		noise.frequency = 0.11
		var tons := Gradient.new()
		tons.offsets = PackedFloat32Array([0.23, 0.39, 0.51, 0.63, 0.77])
		tons.colors = PackedColorArray([Color("322b28"), Color("777064"), Color("b4a490"), Color("ddd0bd"), Color("eddfcf")])
		var textura := NoiseTexture2D.new()
		textura.noise = noise
		textura.color_ramp = tons
		textura.seamless = true
		textura.width = 256
		textura.height = 256
		material.albedo_texture = textura
		material.uv1_triplanar = true
		material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		material.uv1_scale = Vector3(1.6, 1.6, 1.6)
	return material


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
		var tipo := String(item.get("tipo", ""))
		if tipo in ["pia", "nichos", "cooktop", "panelas", "geladeira", "gaveteiro", "aereo_portas", "aereo_nichos"]:
			if minf(largura, minf(altura, profundidade)) <= 0:
				push_warning("Dimensões inválidas para: " + String(item.get("nome", tipo)))
				continue
			var movel := Mobiliario.new()
			movel.name = String(item.get("id", tipo))
			movel.position = origem
			movel.rotation_degrees.y = float(item.get("rotacao_y", 0))
			movel.adicionar_caixa = _adicionar_caixa
			add_child(movel)
			movel.montar(tipo, Vector3(largura, altura, profundidade) / MM)
			continue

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
	var menu := VBoxContainer.new()
	menu.position = Vector2(16, 16)
	menu.theme = Theme.new()
	menu.theme.default_font_size = 22
	camada.add_child(menu)
	var cabecalho := HBoxContainer.new()
	cabecalho.add_theme_constant_override("separation", 8)
	menu.add_child(cabecalho)
	var titulo := Button.new()
	titulo.text = "Armário da Cozinha ▾"
	titulo.custom_minimum_size.y = 48
	titulo.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	titulo.toggle_mode = true
	cabecalho.add_child(titulo)

	var painel := PanelContainer.new()
	painel.name = "Controles"
	painel.custom_minimum_size.x = 330
	menu.add_child(painel)
	painel.hide()
	titulo.toggled.connect(painel.set_visible)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 8)
	painel.add_child(coluna)

	var aviso := Label.new()
	aviso.text = String(dados.get("estado", "Dimensões provisórias"))
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso.add_theme_color_override("font_color", Color("f1bc83"))
	coluna.add_child(aviso)

	seletor = OptionButton.new()
	seletor.custom_minimum_size.y = 48
	for i in modulos.size():
		seletor.add_item(String(modulos[i]["dados"].get("nome", "Módulo %d" % (i + 1))), i)
	seletor.item_selected.connect(_ao_selecionar_modulo)
	coluna.add_child(seletor)

	var botao := Button.new()
	botao.text = "Abrir/fechar portas"
	botao.custom_minimum_size.y = 48
	botao.pressed.connect(_alternar_portas)
	coluna.add_child(botao)

	var ajuda := Label.new()
	ajuda.text = "Toque em portas, gavetas e interruptores. Arraste para girar ou use a pinça para dar zoom."
	ajuda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	coluna.add_child(ajuda)

	if modulos.is_empty():
		seletor.hide()
		botao.hide()
	if dados.has("elementos"):
		seletor_vistas = OptionButton.new()
		seletor_vistas.custom_minimum_size.y = 48
		seletor_vistas.add_item("Vista geral", Vista.GERAL)
		seletor_vistas.add_item("De dentro da cozinha", Vista.INTERIOR)
		if extensao_hall > 0:
			seletor_vistas.add_item("Da sala para a cozinha", Vista.SALA)
		seletor_vistas.add_item("Caminhar", Vista.CAMINHAR)
		if apartamento != null:
			seletor_vistas.add_item("Caminhar pelo apartamento", Vista.APARTAMENTO)
		seletor_vistas.select(seletor_vistas.get_item_index(vista))
		seletor_vistas.item_selected.connect(func(indice: int) -> void:
			var escolhida := seletor_vistas.get_item_id(indice) as Vista
			_selecionar_vista(escolhida)
			if escolhida == Vista.CAMINHAR:
				titulo.set_pressed_no_signal(false)
				painel.hide()
		)
		coluna.add_child(seletor_vistas)
		if apartamento != null:
			var atalho := Button.new()
			atalho.name = "AtalhoApartamento"
			atalho.text = "Ver apartamento"
			atalho.custom_minimum_size.y = 48
			atalho.focus_mode = Control.FOCUS_NONE
			cabecalho.add_child(atalho)
			apartamento.visibility_changed.connect(func() -> void:
				atalho.text = "Voltar à cozinha" if apartamento.visible else "Ver apartamento"
			)
			atalho.pressed.connect(func() -> void:
				_selecionar_vista(Vista.INTERIOR if apartamento.visible else Vista.APARTAMENTO)
				titulo.set_pressed_no_signal(false)
				painel.hide()
			)
	if not paredes.is_empty():
		var opcoes := OptionButton.new()
		opcoes.custom_minimum_size.y = 48
		for parede in paredes:
			opcoes.add_item(String(parede.name))
		coluna.add_child(opcoes)

		var alternar := Button.new()
		alternar.custom_minimum_size.y = 48
		coluna.add_child(alternar)
		alternar.text = "Ocultar parede selecionada"
		opcoes.item_selected.connect(func(indice: int) -> void:
			alternar.text = "Ocultar parede selecionada" if paredes[indice].visible else "Mostrar parede selecionada"
		)
		for parede in paredes:
			parede.visibility_changed.connect(func() -> void:
				if paredes[opcoes.selected] == parede:
					alternar.text = "Ocultar parede selecionada" if parede.visible else "Mostrar parede selecionada"
			)
		alternar.pressed.connect(func() -> void:
			var parede := paredes[opcoes.selected]
			parede.visible = not parede.visible
		)

	var zoom := HBoxContainer.new()
	coluna.add_child(zoom)
	for aproximar in [false, true]:
		var controle := Button.new()
		controle.text = "+ Aproximar" if aproximar else "− Afastar"
		controle.custom_minimum_size.y = 52
		controle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		controle.pressed.connect(_aplicar_zoom.bind(1.2 if aproximar else 1.0 / 1.2))
		zoom.add_child(controle)

	if dados.has("elementos"):
		criar_controles_caminhada(camada, coluna)


func criar_controles_caminhada(camada: CanvasLayer, coluna: VBoxContainer) -> void:
	var area := Control.new()
	camada.add_child(area)
	area.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	area.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var controles := HBoxContainer.new()
	controles.name = "ControlesCaminhada"
	area.add_child(controles)
	controles.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	controles.offset_top = -78
	controles.offset_bottom = -16
	controles.offset_left = 16
	controles.offset_right = -16
	controles.alignment = BoxContainer.ALIGNMENT_END
	controles.mouse_filter = Control.MOUSE_FILTER_IGNORE
	controles.add_theme_constant_override("separation", 10)

	var espaco := Control.new()
	espaco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	espaco.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controles.add_child(espaco)

	var altura := HBoxContainer.new()
	coluna.add_child(altura)
	var rotulos := ["↑ Frente", "↓ Trás", "+ Subir", "− Descer", "← Esquerda", "Direita →"]
	for indice in rotulos.size():
		var botao := Button.new()
		botao.text = rotulos[indice]
		botao.custom_minimum_size = Vector2(114, 56)
		botao.add_theme_font_size_override("font_size", 22)
		botao.focus_mode = Control.FOCUS_NONE
		if indice in [Movimento.SUBIR, Movimento.DESCER]:
			botao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			altura.add_child(botao)
		else:
			controles.add_child(botao)
			if indice == Movimento.ESQUERDA:
				controles.move_child(botao, 0)
		botoes_caminhada.append(botao)


func _selecionar_vista(escolhida: Vista) -> void:
	toques_caminhada.clear()
	if escolhida == Vista.CAMINHAR:
		_iniciar_caminhada()
		return
	vista = escolhida
	seletor_vistas.select(seletor_vistas.get_item_index(vista))
	if teto != null:
		teto.visible = vista != Vista.GERAL
	if apartamento != null:
		apartamento.visible = vista == Vista.APARTAMENTO
	if folha_porta_varanda != null:
		folha_porta_varanda.rotation_degrees.y = dados["porta_varanda"]["abertura_graus"] if vista == Vista.APARTAMENTO else 0.0
	if vista == Vista.APARTAMENTO:
		posicao_caminhada = _ponto_planta(341, 710, 1.65)
		rotacao_caminhada = Vector2(0.72, -0.09)
		zoom_caminhada = 1.0
	_atualizar_camera()


func _iniciar_caminhada() -> void:
	if vista in [Vista.CAMINHAR, Vista.APARTAMENTO]:
		return
	posicao_caminhada = camera.position
	rotacao_caminhada = Vector2(camera.rotation.y, camera.rotation.x)
	zoom_caminhada = 77.0 / camera.fov
	vista = Vista.CAMINHAR
	seletor_vistas.select(seletor_vistas.get_item_index(vista))
	_atualizar_camera()


func _process(delta: float) -> void:
	if botoes_caminhada.is_empty():
		return
	var frente := _movimento_ativo(Movimento.FRENTE, KEY_W) - _movimento_ativo(Movimento.TRAS, KEY_S)
	var vertical := _movimento_ativo(Movimento.SUBIR, KEY_E) - _movimento_ativo(Movimento.DESCER, KEY_Q)
	var lateral := _movimento_ativo(Movimento.DIREITA, KEY_D) - _movimento_ativo(Movimento.ESQUERDA, KEY_A)
	var direcao := Vector3(lateral, vertical * 0.65, -frente)
	if direcao.is_zero_approx():
		return
	_iniciar_caminhada()
	posicao_caminhada += direcao.limit_length().rotated(Vector3.UP, rotacao_caminhada.x) * delta * 1.2
	posicao_caminhada.y = maxf(posicao_caminhada.y, 0.3)
	_atualizar_camera()



func _movimento_ativo(indice: Movimento, tecla: Key) -> float:
	return float(toques_caminhada.find_key(indice) != null
		or botoes_caminhada[indice].button_pressed
		or Input.is_physical_key_pressed(tecla))


func criar_camera() -> void:
	camera = Camera3D.new()
	camera.current = true
	add_child(camera)
	get_viewport().size_changed.connect(_atualizar_camera)
	_atualizar_camera()


func _atualizar_camera() -> void:
	if camera == null:
		return
	if vista in [Vista.CAMINHAR, Vista.APARTAMENTO]:
		camera.position = posicao_caminhada
		camera.rotation = Vector3(rotacao_caminhada.y, rotacao_caminhada.x, 0)
		camera.fov = 77.0 / zoom_caminhada
		return
	if vista == Vista.SALA:
		var fim := tamanho_cozinha.z * 0.5 + extensao_hall
		camera.fov = 67.0 / zoom_sala
		camera.position = Vector3(tamanho_cozinha.x * 1.18, minf(1.65, tamanho_cozinha.y * 0.62), fim - extensao_hall * 0.30)
		camera.look_at(Vector3(-tamanho_cozinha.x * 0.24, minf(1.22, tamanho_cozinha.y * 0.47), fim - extensao_hall * 1.20), Vector3.UP)
		camera.rotation.x += rotacao_sala.y
		camera.rotation.y += rotacao_sala.x
		return
	if vista == Vista.INTERIOR:
		camera.fov = 77.0 / zoom_interno
		camera.position = Vector3(tamanho_cozinha.x * 0.04, minf(1.65, tamanho_cozinha.y * 0.60), tamanho_cozinha.z * 0.43)
		camera.rotation = Vector3(inclinacao_interna, yaw_interno, 0)
		return
	camera.fov = 65
	var altura_cozinha := float(dados.get("cozinha", {}).get("altura", 2500)) * MM
	var alvo := Vector3(0, altura_cozinha * 0.43, 0)
	var plano := cos(inclinacao) * distancia
	var deslocamento := Vector3(sin(yaw) * plano, sin(inclinacao) * distancia, cos(yaw) * plano)
	camera.position = alvo + deslocamento
	camera.look_at(alvo, Vector3.UP)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if not event.pressed and toques_caminhada.erase(event.index):
			get_viewport().set_input_as_handled()
			return
		if event.pressed:
			for indice in botoes_caminhada.size():
				var botao := botoes_caminhada[indice]
				if botao.is_visible_in_tree() and botao.get_global_rect().has_point(event.position):
					toques_caminhada[event.index] = indice
					get_viewport().set_input_as_handled()
					return
	# Mantenha o gesto ativo mesmo quando o dedo cruza um controle da interface.
	if event is InputEventScreenTouch and not event.pressed:
		toques.erase(event.index)
		if event.index == toque_para_abrir:
			toque_para_abrir = -1
			if not event.canceled and inicio_toque.distance_to(event.position) < LIMIAR_TOQUE:
				_interagir_na_cena(event.position)
	elif event is InputEventScreenDrag and toques.has(event.index):
		var anterior := _distancia_da_pinca() if toques.size() == 2 else 0.0
		toques[event.index] = event.position
		if toques.size() == 2:
			var atual := _distancia_da_pinca()
			if anterior > 1.0 and atual > 1.0:
				_aplicar_zoom(atual / anterior)
		elif toques.size() == 1:
			if event.index == toque_para_abrir and inicio_toque.distance_to(event.position) >= LIMIAR_TOQUE:
				toque_para_abrir = -1
			if toque_para_abrir == -1:
				_rotacionar_camera(event.relative)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.device != InputEvent.DEVICE_ID_EMULATION:
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed and arrastando:
			arrastando = false
			if clique_para_abrir and inicio_clique.distance_to(event.position) < LIMIAR_TOQUE:
				_interagir_na_cena(event.position)
			clique_para_abrir = false


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		toque_para_abrir = event.index if toques.is_empty() else -1
		inicio_toque = event.position
		toques[event.index] = event.position
	elif event is InputEventMouseButton and event.device != InputEvent.DEVICE_ID_EMULATION:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			arrastando = true
			clique_para_abrir = true
			inicio_clique = event.position
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_aplicar_zoom(1.12)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_aplicar_zoom(1.0 / 1.12)
	elif event is InputEventMouseMotion and event.device != InputEvent.DEVICE_ID_EMULATION:
		if arrastando and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			if inicio_clique.distance_to(event.position) >= LIMIAR_TOQUE:
				clique_para_abrir = false
			if not clique_para_abrir:
				_rotacionar_camera(event.relative)


func _interagir_na_cena(ponto: Vector2) -> void:
	var origem := camera.project_ray_origin(ponto)
	var fim := origem + camera.project_ray_normal(ponto) * 24.0
	var menor_distancia := INF
	var atingido: Node3D
	for no in find_children("*", "MeshInstance3D", true, false):
		var malha := no as MeshInstance3D
		if not malha.is_visible_in_tree():
			continue
		var intersecao: Variant = malha.get_aabb().intersects_segment(malha.to_local(origem), malha.to_local(fim))
		if intersecao == null:
			continue
		var alcance := origem.distance_squared_to(malha.to_global(intersecao))
		if alcance < menor_distancia:
			menor_distancia = alcance
			atingido = malha

	if atingido != null and atingido.has_meta("luz"):
		_alternar_luz(atingido.get_meta("luz"))
		return

	while atingido != null and atingido != self:
		if atingido.has_meta("movimento"):
			Mobiliario.alternar_frente(atingido)
			return
		atingido = atingido.get_parent_node_3d()


func _distancia_da_pinca() -> float:
	var pontos := toques.values()
	var primeiro: Vector2 = pontos[0]
	return primeiro.distance_to(pontos[1])


func _aplicar_zoom(fator: float) -> void:
	if vista in [Vista.CAMINHAR, Vista.APARTAMENTO]:
		zoom_caminhada = clampf(zoom_caminhada * fator, 1.0, 2.2)
	elif vista == Vista.SALA:
		zoom_sala = clampf(zoom_sala * fator, 1.0, 2.2)
	elif vista == Vista.INTERIOR:
		zoom_interno = clampf(zoom_interno * fator, 1.0, 2.2)
	else:
		distancia = clampf(distancia / fator, 2.0, 12.0)
	_atualizar_camera()


func _rotacionar_camera(delta: Vector2) -> void:
	if vista in [Vista.CAMINHAR, Vista.APARTAMENTO]:
		rotacao_caminhada.x = wrapf(rotacao_caminhada.x - delta.x * 0.006, -PI, PI)
		rotacao_caminhada.y = clampf(rotacao_caminhada.y - delta.y * 0.004, -1.45, 1.45)
	elif vista == Vista.SALA:
		rotacao_sala.x = clampf(rotacao_sala.x - delta.x * 0.006, -1.2, 1.2)
		rotacao_sala.y = clampf(rotacao_sala.y - delta.y * 0.004, -0.8, 0.8)
	elif vista == Vista.INTERIOR:
		yaw_interno = wrapf(yaw_interno - delta.x * 0.006, -PI, PI)
		inclinacao_interna = clampf(inclinacao_interna - delta.y * 0.004, -1.2, 1.2)
	else:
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
	_adicionar_caixa(self, nome, tamanho, posicao, cor)


func _adicionar_caixa(pai: Node3D, nome: String, tamanho: Vector3, posicao: Vector3, cor: Color,
		material: StandardMaterial3D = null) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.name = nome
	var caixa := BoxMesh.new()
	caixa.size = tamanho
	mesh.mesh = caixa
	mesh.position = posicao
	mesh.material_override = material if material != null else _material(cor)
	pai.add_child(mesh)
	return mesh


func _material(cor: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = cor
	material.roughness = 0.78
	if cor.a < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return material
