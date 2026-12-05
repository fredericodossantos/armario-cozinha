extends Node3D

const DATA_PATH := "res://dados/cozinha.json"
const MM := 0.001
const Espelho := preload("res://scripts/espelho.gd")
const Pia := preload("res://scripts/pia.gd")
const Mobiliario := preload("res://scripts/mobiliario.gd")
const Decoracao := preload("res://scripts/decoracao.gd")
const PaisagemExterior = preload("res://scripts/paisagem.gdshader")
const AssistenteLuzes := preload("res://scripts/assistente_luzes.gd")
const LIMIAR_TOQUE := 9.0
const CORES := {
	"parede": Color("f5f3ef"),
	"rodape": Color("c6beb0"),
	"granito": Color("ffffff"),
	"metal": Color("929a9c"),
	"aluminio": Color("c8c6bd"),
	"louca": Color("f4f2eb"),
	"vidro": Color("b8d1d83b"),
	"madeira": Color("805235"),
	"escuro": Color("26272a"),
}

var dados: Dictionary = {}
var modulos: Array[Dictionary] = []
var indice_selecionado := 0
var camera: Camera3D
var materiais_simples: Dictionary = {}
var avatar: CharacterBody3D
var espelhos: Array[Espelho] = []
var portas_moveis: Array[Dictionary] = []
var seletor: OptionButton
var arrastando := false
var toques: Dictionary = {}
var toque_para_abrir := -1
var inicio_toque := Vector2.ZERO
var clique_para_abrir := false
var inicio_clique := Vector2.ZERO
var paredes: Array[Node3D] = []
var luminarias: Dictionary = {}
var apartamento: Node3D
var decoracao: Node3D
var ajuda_navegacao: AcceptDialog
var paisagem_exterior: ShaderMaterial
var ambiente: Environment
var luz_natural: DirectionalLight3D
var assistente_luzes: AssistenteLuzes
enum Movimento { FRENTE, TRAS, SUBIR, DESCER, ESQUERDA, DIREITA }

var extensao_hall := 0.0
var tamanho_cozinha := Vector3(3.2, 2.5, 2.8)
var materiais: Dictionary = {}
var botoes_caminhada: Array[Button] = []
var toques_caminhada: Dictionary = {}
var posicao_caminhada := Vector3(0.0, 1.65, 1.75)
var rotacao_caminhada := Vector2(-0.12, -0.10)
var zoom_caminhada := 1.0


func _ready() -> void:
	carregar_dados()
	criar_ambiente()
	criar_modulos()
	criar_apartamento()
	criar_camera()
	criar_colisoes()
	decoracao = Decoracao.new()
	decoracao.name = "Modo mobiliado"
	add_child(decoracao)
	decoracao.montar(_ponto_planta, avatar)
	criar_interface()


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
	else:
		_criar_caixa("Parede de fundo", Vector3(largura, altura, 0.10), Vector3(0, altura * 0.5, -profundidade * 0.5), Color("eee9df"))
		_criar_caixa("Parede lateral", Vector3(0.10, altura, profundidade), Vector3(-largura * 0.5, altura * 0.5, 0), Color("e5e1d8"))

	luz_natural = DirectionalLight3D.new()
	luz_natural.rotation_degrees = Vector3(-48, -28, 0)
	luz_natural.light_energy = 0.175 if not luminarias.is_empty() else 1.15
	add_child(luz_natural)

	var mundo := WorldEnvironment.new()
	ambiente = Environment.new()
	# As aberturas usam a mesma paisagem, com fotos orientadas pelos eixos da planta.
	paisagem_exterior = ShaderMaterial.new()
	paisagem_exterior.shader = PaisagemExterior
	paisagem_exterior.set_shader_parameter("panorama", preload("res://assets/paisagem-provisoria.jpg"))
	paisagem_exterior.set_shader_parameter("vista_campos", preload("res://assets/vista-campos.jpg"))
	paisagem_exterior.set_shader_parameter("vista_piscina", preload("res://assets/vista-piscina.jpg"))
	var ceu := Sky.new()
	ceu.sky_material = paisagem_exterior
	ambiente.background_mode = Environment.BG_SKY
	ambiente.sky = ceu
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color("fffdf8")
	ambiente.ambient_light_energy = 0.46 if not luminarias.is_empty() else 0.7
	mundo.environment = ambiente
	add_child(mundo)


func criar_apartamento() -> void:
	var dados_planta = JSON.parse_string(FileAccess.get_file_as_string("res://dados/apartamento.json"))
	if not dados_planta is Dictionary:
		return
	apartamento = Node3D.new()
	apartamento.name = "Apartamento"
	add_child(apartamento)
	posicao_caminhada = _ponto_planta(341, 710, 1.65)
	rotacao_caminhada = Vector2(0.72, -0.09)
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
	var boxes: Dictionary = {}
	for caixa in dados_planta.get("caixas", []):
		var nome: String = caixa[0]
		if nome.begins_with("Vidro de correr do box"):
			var folha := Node3D.new()
			folha.name = "Folha móvel " + nome
			apartamento.add_child(folha)
			var vidro := _bloco_planta(nome, caixa[1], caixa[2], caixa[3], Color(caixa[4]))
			vidro.reparent(folha)
			var curso := -0.55 if nome.ends_with("suíte") else -0.49
			folha.set_meta("porta_indice", portas_moveis.size())
			portas_moveis.append({"no": folha, "tipo": "deslizar", "aberto": curso, "alvo": 0.0, "valor": 0.0, "malha": vidro})
			boxes["suite" if nome.ends_with("suíte") else "social"] = folha
		elif nome.begins_with("Puxador do box"):
			var puxador := _bloco_planta(nome, caixa[1], caixa[2], caixa[3], Color(caixa[4]))
			puxador.reparent(boxes["suite" if nome.ends_with("suíte") else "social"])
		else:
			var cor := Color(caixa[4])
			if nome.begins_with("Vidro fosco da janela"):
				cor.a = 1.0
				var vidro := _bloco_planta(nome, caixa[1], caixa[2], caixa[3], cor)
				var material: StandardMaterial3D = vidro.material_override
				material.emission_enabled = true
				material.emission = cor
				material.emission_energy_multiplier = 0.30
			else:
				_bloco_planta(nome, caixa[1], caixa[2], caixa[3], cor)
	for porta in dados_planta.get("portas", []):
		_criar_porta_interna(porta)
	for janela in dados_planta.get("janelas_quartos", []):
		_criar_janela_quarto(janela)
	for ponto in dados_planta.get("luminarias", []):
		var posicao: Array = ponto["planta"]
		_criar_luminaria(apartamento, ponto, _ponto_planta(posicao[0], posicao[1], 2.65))
	for interruptor in dados_planta.get("interruptores", []):
		var placa := _bloco_planta(interruptor[1], interruptor[2], interruptor[3], interruptor[4], CORES["escuro"])
		placa.set_meta("luz", interruptor[0])
	if dados_planta.has("guarda_corpo"):
		_criar_guarda_corpo(dados_planta["guarda_corpo"])
	if dados_planta.has("rede_janela_suite"):
		var janela: Dictionary = dados_planta["rede_janela_suite"]
		var trecho: Array = janela["trecho"]
		var inicio := _ponto_planta(trecho[0], trecho[1], janela["base"])
		var fim := _ponto_planta(trecho[2], trecho[3], janela["base"])
		_criar_rede(apartamento, "Rede da janela da suíte", inicio, inicio.direction_to(fim),
			inicio.distance_to(fim), janela["topo"] - janela["base"])
	# A face da parede está em x=273 na planta, do lado da sala.
	_criar_espelho(apartamento, "Espelho da sala", _ponto_planta(273.6, 713, 1.55),
		-PI * 0.5, Vector2(1.24, 0.60))
	for banheiro in dados_planta.get("banheiros", []):
		_criar_loucas_banheiro(banheiro)
	for trecho in dados_planta.get("paredes_azulejadas", []):
		var inicio := _ponto_planta(trecho[0], trecho[1], trecho[4])
		var fim := _ponto_planta(trecho[2], trecho[3], trecho[4])
		var painel := Node3D.new()
		painel.name = "Azulejos do box da suíte"
		painel.position = inicio
		painel.rotation.y = atan2(fim.x - inicio.x, fim.z - inicio.z)
		apartamento.add_child(painel)
		var limites := AABB(Vector3(-0.005, 0, 0), Vector3(0.005, trecho[5] - trecho[4], inicio.distance_to(fim)))
		_criar_painel_azulejos(painel, limites, Vector2(0.38, 0.30), Color("eeece7"))
	for item in dados_planta.get("moveis", []):
		var posicao: Array = item["planta"]
		var tamanho: Array = item["dimensoes_mm"]
		var movel := Mobiliario.new()
		movel.name = String(item["nome"])
		movel.position = _ponto_planta(posicao[0], posicao[1], 0.002)
		movel.rotation_degrees.y = float(item["rotacao_y"])
		movel.adicionar_caixa = _adicionar_caixa
		apartamento.add_child(movel)
		movel.montar(item["tipo"], Vector3(tamanho[0], tamanho[1], tamanho[2]))


func _ponto_planta(x: float, z: float, altura: float) -> Vector3:
	# A largura livre da cozinha e a medida B calibram os dois eixos da imagem.
	return Vector3((548.0 - x) * (1.78 / 94.0) - 0.89, altura,
		(z - 522.0) * (4.03 / 204.0) - 1.955)


func _bloco_planta(nome: String, limites: Array, base: float, topo: float, cor: Color) -> MeshInstance3D:
	var primeiro := _ponto_planta(limites[0], limites[1], base)
	var ultimo := _ponto_planta(limites[2], limites[3], topo)
	return _adicionar_caixa(apartamento, nome, (ultimo - primeiro).abs(), (primeiro + ultimo) * 0.5, cor)


func _criar_porta_interna(descricao: Dictionary) -> void:
	var vao: Array = descricao["vao"]
	var inicio := _ponto_planta(vao[0], vao[1], 0)
	var fim := _ponto_planta(vao[2], vao[3], 0)
	var largura := inicio.distance_to(fim)
	var altura := 2.13
	var batente := Node3D.new()
	batente.name = "Porta do " + String(descricao["nome"])
	batente.position = (inicio + fim) * 0.5
	batente.rotation.y = -Vector2(fim.x - inicio.x, fim.z - inicio.z).angle()
	apartamento.add_child(batente)

	var madeira: Color = CORES["madeira"]
	_adicionar_caixa(batente, "Parede sobre a porta", Vector3(largura, 2.65 - altura, 0.12),
		Vector3(0, (2.65 + altura) * 0.5, 0), CORES["parede"])
	for lado in [-1.0, 1.0]:
		_adicionar_caixa(batente, "Marco vertical", Vector3(0.06, altura, 0.15),
			Vector3(lado * (largura * 0.5 - 0.026), altura * 0.5, 0), madeira)
	_adicionar_caixa(batente, "Marco superior", Vector3(largura, 0.06, 0.15),
		Vector3(0, altura - 0.03, 0), madeira)

	var largura_folha := largura - 0.115
	var dobradica := Node3D.new()
	dobradica.position.x = largura_folha * 0.5
	dobradica.rotation_degrees.y = float(descricao.get("abertura_graus", 0.0))
	batente.add_child(dobradica)
	var folha := _adicionar_caixa(dobradica, "Folha de madeira", Vector3(largura_folha, 2.05, 0.04),
		Vector3(-largura_folha * 0.5, 1.041, 0), Color("996b48"))
	var aberto := deg_to_rad(float(descricao.get("abertura_graus", 82.0)))
	dobradica.set_meta("porta_indice", portas_moveis.size())
	portas_moveis.append({"no": dobradica, "tipo": "girar", "aberto": aberto, "alvo": aberto, "valor": aberto, "malha": folha})
	_adicionar_caixa(dobradica, "Maçaneta", Vector3(0.12, 0.025, 0.105),
		Vector3(0.12 - largura_folha, 1.02, 0), CORES["metal"])


func _criar_janela_quarto(descricao: Dictionary) -> void:
	var vao: Array = descricao["vao"]
	var base := float(descricao["base"])
	var inicio := _ponto_planta(vao[0], vao[1], base)
	var fim := _ponto_planta(vao[2], vao[3], base)
	var largura := inicio.distance_to(fim)
	var altura := float(descricao["topo"]) - base
	var janela := Node3D.new()
	janela.name = "Janela do " + String(descricao["nome"])
	janela.position = inicio
	janela.rotation.y = -Vector2(fim.x - inicio.x, fim.z - inicio.z).angle()
	apartamento.add_child(janela)

	var aluminio: Color = CORES["aluminio"]
	var perfil := 0.043
	for x in [perfil * 0.5, largura * 0.5, largura - perfil * 0.5]:
		_adicionar_caixa(janela, "Montante", Vector3(perfil, altura - 2 * perfil, 0.08),
			Vector3(x, altura * 0.5, 0), aluminio)
	for y in [perfil * 0.5, altura - perfil * 0.5]:
		_adicionar_caixa(janela, "Travessa", Vector3(largura, perfil, 0.08),
			Vector3(largura * 0.5, y, 0), aluminio)
	for painel in 2:
		var lado := 2 * painel - 1
		var x := largura * (0.25 + painel * 0.5)
		_adicionar_caixa(janela, "Vidro de correr",
			Vector3(largura * 0.5 - 1.5 * perfil, altura - 2 * perfil, 0.007),
			Vector3(x - lado * perfil * 0.25, altura * 0.5, lado * 0.012), Color("a7c6cd34"))
		_adicionar_caixa(janela, "Puxador embutido", Vector3(0.018, 0.125, 0.012),
			Vector3(largura * 0.5 + lado * (largura * 0.5 - perfil * 0.5), altura * 0.5, 0.044), CORES["metal"])
	_criar_rede(janela, "Rede de proteção", Vector3(perfil, perfil, -0.055),
		Vector3.RIGHT, largura - 2 * perfil, altura - 2 * perfil)


func _criar_loucas_banheiro(descricao: Dictionary) -> void:
	var bancada: Array = descricao["bancada"]
	var origem := _ponto_planta(bancada[2], bancada[1], 0)
	var canto := _ponto_planta(bancada[0], bancada[3], 0)
	var largura := origem.x - canto.x
	var profundidade := canto.z - origem.z
	var lavatorio := Pia.new()
	lavatorio.name = "Lavatório do " + String(descricao["nome"])
	lavatorio.position = origem
	lavatorio.rotation.y = -PI * 0.5
	apartamento.add_child(lavatorio)
	var granito: StandardMaterial3D = materiais.get("granito")
	if granito == null:
		granito = criar_material_elemento("granito")
	lavatorio.montar(AABB(Vector3(0, 0.825, 0), Vector3(profundidade, 0.05, largura)),
		AABB(Vector3(0.12, 0.72, 0.09), Vector3(profundidade - 0.18, 0.155, largura - 0.18)),
		0.13, granito,
		criar_material_elemento("metal"), _material(Color("f5f3ee")))
	_adicionar_caixa(lavatorio, "Rodabanca", Vector3(0.04, 0.085, largura),
		Vector3(0.02, 0.9175, largura * 0.5), Color.WHITE, granito)
	_criar_espelho(lavatorio, "Espelho do " + String(descricao["nome"]),
		Vector3(0.0205, 1.36, largura * 0.5), PI * 0.5, Vector2(largura, 0.82))

	var posicao: Array = descricao["vaso"]
	var vaso := Node3D.new()
	vaso.name = "Vaso sanitário do " + String(descricao["nome"])
	vaso.position = _ponto_planta(posicao[0], posicao[1], 0.002)
	apartamento.add_child(vaso)
	var louca := _material(CORES["louca"])
	_adicionar_caixa(vaso, "Caixa acoplada", Vector3(0.34, 0.42, 0.15),
		Vector3(0, 0.50, -0.145), Color.WHITE, louca)
	var pedestal := CylinderMesh.new()
	pedestal.top_radius = 0.145
	pedestal.bottom_radius = 0.115
	pedestal.height = 0.31
	_adicionar_malha(vaso, "Base do vaso", pedestal, louca, 0.155)
	var bacia := SphereMesh.new()
	bacia.radius = 0.155
	bacia.height = 0.19
	_adicionar_malha(vaso, "Bacia do vaso", bacia, louca, 0.275)
	var borda := TorusMesh.new()
	borda.inner_radius = 0.125
	borda.outer_radius = 0.175
	_adicionar_malha(vaso, "Borda do vaso", borda, louca, 0.38)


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

	var barreira := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(largura, float(detalhes["topo_rede"]) - base, 0.05)
	forma.shape = caixa
	forma.position = Vector3((primeiro.x + ultimo.x) * 0.5, (base + float(detalhes["topo_rede"])) * 0.5, primeiro.z)
	grade.add_child(barreira)
	barreira.add_child(forma)
	_criar_rede(grade, "Rede de proteção da varanda", primeiro + Vector3(0, 0, -0.04),
		Vector3.RIGHT, largura, float(detalhes["topo_rede"]) - base)


func _criar_rede(pai: Node3D, nome: String, canto: Vector3, eixo: Vector3, largura: float, altura_rede: float) -> void:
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
			malha.surface_add_vertex(canto + eixo * (borda + sentido * (x + inicio)) + Vector3.UP * inicio)
			malha.surface_add_vertex(canto + eixo * (borda + sentido * (x + fim)) + Vector3.UP * fim)
	malha.surface_end()
	var rede := MeshInstance3D.new()
	rede.name = nome
	rede.mesh = malha
	pai.add_child(rede)


func criar_luminarias() -> void:
	var pontos: Array = dados.get("luminarias", [])
	if pontos.is_empty():
		return

	var teto := Node3D.new()
	teto.name = "Teto"
	add_child(teto)
	paredes.append(teto)
	_adicionar_caixa(teto, "Forro", Vector3(tamanho_cozinha.x, 0.06, tamanho_cozinha.z + extensao_hall),
		Vector3(0, tamanho_cozinha.y + 0.03, extensao_hall * 0.5), CORES["parede"])

	for ponto in pontos:
		var posicao := Vector3(float(ponto["x"]) * MM, tamanho_cozinha.y, float(ponto["z"]) * MM)
		_criar_luminaria(self, ponto, posicao)


func _criar_luminaria(pai: Node3D, ponto: Dictionary, posicao: Vector3) -> void:
	var conjunto := Node3D.new()
	conjunto.name = String(ponto["nome"])
	conjunto.position = posicao
	pai.add_child(conjunto)

	var acesa := bool(ponto.get("acesa", true))
	var material_base := _material(Color("e4e0d7"))
	var descida := float(ponto["pendente"]) * MM
	var suporte := CylinderMesh.new()
	suporte.top_radius = 0.063
	suporte.bottom_radius = 0.050
	suporte.height = 0.025
	_adicionar_malha(conjunto, "Base no teto", suporte, material_base, -0.0125)
	var haste := CylinderMesh.new()
	haste.top_radius = 0.013
	haste.bottom_radius = 0.019
	haste.height = descida - 0.035
	_adicionar_malha(conjunto, "Haste e soquete", haste, material_base, -(descida + 0.015) * 0.5)

	var cor := Color(String(ponto["cor"]))
	var material_bulbo := _material(Color("e6e3dd")).duplicate() as StandardMaterial3D
	material_bulbo.emission_enabled = acesa
	material_bulbo.emission = cor
	material_bulbo.emission_energy_multiplier = 0.9
	var bulbo := SphereMesh.new()
	bulbo.radius = 0.032
	bulbo.height = 0.071
	_adicionar_malha(conjunto, "Bulbo", bulbo, material_bulbo, -descida)

	var luz := OmniLight3D.new()
	luz.name = "Luz"
	luz.position.y = -descida - 0.075
	luz.light_color = cor
	luz.light_energy = float(ponto["intensidade"])
	luz.omni_range = float(ponto.get("alcance", 4.65))
	luz.visible = acesa
	luz.omni_attenuation = float(ponto.get("atenuacao", 1.35))
	luz.shadow_enabled = bool(ponto.get("sombras", false))
	conjunto.add_child(luz)
	luminarias[String(ponto["id"])] = {"luz": luz, "bulbo": material_bulbo}


func _adicionar_malha(pai: Node3D, nome: String, malha: Mesh, material: Material, y: float) -> void:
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
	_definir_luz(id, not luz.visible)


func _definir_luz(id: String, acesa: bool) -> void:
	var luz: OmniLight3D = luminarias[id]["luz"]
	var bulbo: StandardMaterial3D = luminarias[id]["bulbo"]
	luz.visible = acesa
	bulbo.emission_enabled = acesa


func _aplicar_luzes_por_voz(ids: Array, acesa: bool) -> bool:
	for id: String in ids:
		if not luminarias.has(id):
			return false
	for id: String in ids:
		_definir_luz(id, acesa)
	return true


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
	var passo_z := float(azulejos.get("largura_peca", 445)) * MM
	var passo_y := float(azulejos.get("altura_peca", 300)) * MM
	_criar_painel_azulejos(parede, limites, Vector2(passo_z, passo_y), Color("e2ddd1"))


func _criar_painel_azulejos(pai: Node3D, limites: AABB, passo: Vector2, cor: Color) -> void:
	if passo.x <= 0.005 or passo.y <= 0.005:
		return
	var inicio := limites.position
	var fim := limites.end
	var material := _material(cor)
	_adicionar_caixa(pai, "Rejunte", limites.size, limites.get_center(), Color("c5beb0"))
	for linha in ceili(limites.size.y / passo.y):
		var y := inicio.y + linha * passo.y
		var altura := minf(passo.y, fim.y - y)
		for coluna in ceili(limites.size.z / passo.x):
			var z := inicio.z + coluna * passo.x
			var largura := minf(passo.x, fim.z - z)
			_adicionar_caixa(pai, "Azulejo", Vector3(0.002, maxf(altura - 0.003, 0.001), maxf(largura - 0.003, 0.001)),
				Vector3(fim.x, y + altura * 0.5, z + largura * 0.5), cor, material)


func criar_elementos() -> void:
	var grupos_de_parede: Array = dados.get("paredes", ["Parede direita"])
	var porta: Dictionary = dados.get("porta_varanda", {})
	for grupo in dados["elementos"]:
		var raiz := Node3D.new()
		raiz.name = grupo
		add_child(raiz)
		if grupo in grupos_de_parede:
			paredes.append(raiz)
		var folha_porta_varanda: Node3D
		if grupo == "Parede da porta de alumínio" and not porta.is_empty():
			var dobradica: Array = porta["dobradica"]
			folha_porta_varanda = Node3D.new()
			folha_porta_varanda.name = "Folha da porta da varanda"
			folha_porta_varanda.position = Vector3(dobradica[0], dobradica[1], dobradica[2]) * MM
			folha_porta_varanda.rotation_degrees.y = float(porta["abertura_graus"])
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
	_criar_ajuda_navegacao(camada)
	var menu := VBoxContainer.new()
	menu.position = Vector2(16, 16)
	menu.theme = Theme.new()
	menu.theme.default_font_size = 22
	camada.add_child(menu)
	var titulo := Button.new()
	titulo.text = "Armário da Cozinha" if OS.has_feature("web") else "Armário da Cozinha ▾"
	titulo.custom_minimum_size.y = 48
	titulo.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	titulo.toggle_mode = true
	menu.add_child(titulo)
	var mobiliado := Button.new()
	mobiliado.name = "AlternarMobiliado"
	mobiliado.toggle_mode = true
	mobiliado.custom_minimum_size = Vector2(210, 48)
	menu.add_child(mobiliado)
	mobiliado.toggled.connect(func(ligado: bool) -> void:
		mobiliado.text = "Mobiliado: sim" if ligado else "Mobiliado: não"
		decoracao.alternar(ligado)
	)
	mobiliado.button_pressed = true

	var exterior := OptionButton.new()
	exterior.name = "SelecionarExterior"
	exterior.accessibility_name = "Paisagem exterior"
	exterior.custom_minimum_size.y = 48
	exterior.add_item("Exterior: dia")
	exterior.add_item("Exterior: noite")
	exterior.item_selected.connect(func(indice: int) -> void:
		var noite := indice == 1
		paisagem_exterior.set_shader_parameter("noite", noite)
		ambiente.ambient_light_energy = 0.19 if noite else (0.46 if not luminarias.is_empty() else 0.7)
		luz_natural.light_energy = 0.035 if noite else (0.175 if not luminarias.is_empty() else 1.15)
	)
	menu.add_child(exterior)
	_criar_assistente_luzes(camada, menu)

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
		controle.text = "+ Aproximar" if aproximar else "- Afastar"
		controle.custom_minimum_size.y = 52
		controle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		controle.pressed.connect(_aplicar_zoom.bind(1.2 if aproximar else 1.0 / 1.2))
		zoom.add_child(controle)

	if dados.has("elementos"):
		criar_controles_caminhada(camada, coluna)


func _criar_assistente_luzes(camada: CanvasLayer, menu: VBoxContainer) -> void:
	assistente_luzes = AssistenteLuzes.new()
	assistente_luzes.montar(_aplicar_luzes_por_voz)
	camada.add_child(assistente_luzes)
	var botao := Button.new()
	botao.name = "AbrirAssistenteLuzes"
	botao.text = "Comando de voz"
	botao.custom_minimum_size.y = 48
	menu.add_child(botao)
	botao.pressed.connect(func() -> void:
		_limpar_gestos_navegacao()
		assistente_luzes.abrir()
	)


func _limpar_gestos_navegacao() -> void:
	toques.clear()
	toques_caminhada.clear()
	toque_para_abrir = -1
	arrastando = false
	clique_para_abrir = false


func _criar_ajuda_navegacao(camada: CanvasLayer) -> void:
	var area := Control.new()
	camada.add_child(area)
	area.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	area.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var botao := Button.new()
	botao.name = "AjudaNavegacao"
	botao.text = "?"
	botao.tooltip_text = "Ajuda de navegação"
	botao.accessibility_name = "Ajuda de navegação"
	botao.add_theme_font_size_override("font_size", 24)
	area.add_child(botao)
	botao.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	botao.offset_left = -64
	botao.offset_right = -16
	botao.offset_top = 16
	botao.offset_bottom = 64

	ajuda_navegacao = AcceptDialog.new()
	ajuda_navegacao.title = "Como usar o apartamento"
	ajuda_navegacao.ok_button_text = "Fechar"
	var rolagem := ScrollContainer.new()
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ajuda_navegacao.add_child(rolagem)

	var instrucoes := RichTextLabel.new()
	instrucoes.bbcode_enabled = true
	instrucoes.fit_content = true
	instrucoes.scroll_active = false
	instrucoes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	instrucoes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	instrucoes.text = (
		"[b]Andar e olhar[/b]\n"
		+ "Segure Frente, Trás, Esquerda ou Direita. No teclado, use W, A, S e D. "
		+ "Arraste a tela para olhar e faça a pinça para aproximar ou afastar. No mouse, use a roda para o zoom.\n\n"
		+ "[b]Portas e gavetas[/b]\n"
		+ "Olhe para a porta de frente e toque na folha ou na maçaneta para abrir. Toque de novo para fechar. "
		+ "A porta fechada bloqueia a passagem. No box, toque no vidro móvel ou no puxador para deslizar a porta. "
		+ "Nos armários e no guarda-roupa, toque na frente da porta ou gaveta.\n\n"
		+ "[b]Ligar e apagar luzes[/b]\n"
		+ "Toque no interruptor na parede para acender ou apagar a lâmpada correspondente. "
		+ "Na varanda, o interruptor fica na parede do fundo. Nos quartos, fica junto à porta.\nUse Comando de voz para controlar as luzes simuladas por fala ou texto.\n\n"
		+ "[b]Mobiliado[/b]\n"
		+ "O apartamento abre mobiliado. Use o botão Mobiliado para recolher ou mostrar a decoração. Os planejados da cozinha e o guarda-roupa da suíte ficam visíveis. Em Exterior, escolha dia ou noite."
	)
	rolagem.add_child(instrucoes)
	camada.add_child(ajuda_navegacao)
	botao.pressed.connect(func() -> void:
		_limpar_gestos_navegacao()
		ajuda_navegacao.popup_centered_clamped(Vector2i(560, 420), 0.9)
	)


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
	if OS.has_feature("web"):
		rotulos = ["Frente", "Trás", "+ Subir", "- Descer", "Esquerda", "Direita"]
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


func _criar_espelho(pai: Node3D, nome: String, posicao: Vector3, rotacao: float, tamanho: Vector2) -> void:
	var espelho := Espelho.new()
	espelho.name = nome
	espelho.position = posicao
	espelho.rotation.y = rotacao
	pai.add_child(espelho)
	espelho.montar(tamanho)
	espelhos.append(espelho)


func _process(_delta: float) -> void:
	if camera == null or espelhos.is_empty():
		return
	var frustum := camera.get_frustum()
	for espelho in espelhos:
		espelho.atualizar(camera, frustum)


func _physics_process(delta: float) -> void:
	_animar_portas(delta)
	if botoes_caminhada.is_empty() or avatar == null:
		return
	if ajuda_navegacao.visible or assistente_luzes.visible:
		avatar.velocity = Vector3.ZERO
		return
	var frente := _movimento_ativo(Movimento.FRENTE, KEY_W) - _movimento_ativo(Movimento.TRAS, KEY_S)
	var vertical := _movimento_ativo(Movimento.SUBIR, KEY_E) - _movimento_ativo(Movimento.DESCER, KEY_Q)
	var lateral := _movimento_ativo(Movimento.DIREITA, KEY_D) - _movimento_ativo(Movimento.ESQUERDA, KEY_A)
	var direcao := Vector3(lateral, vertical * 0.65, -frente).limit_length().rotated(Vector3.UP, rotacao_caminhada.x)
	avatar.velocity = direcao * 1.2
	avatar.move_and_slide()
	avatar.position.y = maxf(avatar.position.y, 0.0)
	posicao_caminhada = avatar.position + Vector3.UP * 1.65
	_atualizar_camera()


func _animar_portas(delta: float) -> void:
	for porta in portas_moveis:
		var no: Node3D = porta["no"]
		var atual: float = porta["valor"]
		var alvo: float = porta["alvo"]
		var proximo := move_toward(atual, alvo, delta * (2.5 if porta["tipo"] == "girar" else 1.0))
		if is_equal_approx(atual, proximo):
			continue
		if porta["tipo"] == "girar":
			no.rotation.y = proximo
		else:
			no.position.z = proximo
		if avatar != null and _folha_ocupa_avatar(porta["malha"]):
			if porta["tipo"] == "girar":
				no.rotation.y = atual
			else:
				no.position.z = atual
			# Reabrir ao encontrar o avatar durante o fechamento.
			if absf(alvo) < 0.001:
				porta["alvo"] = porta["aberto"]
		else:
			porta["valor"] = proximo


func _folha_ocupa_avatar(malha: MeshInstance3D) -> bool:
	var local := malha.to_local(avatar.global_position + Vector3.UP * 0.9)
	var caixa: AABB = malha.get_aabb()
	var x := clampf(local.x, caixa.position.x, caixa.end.x)
	var z := clampf(local.z, caixa.position.z, caixa.end.z)
	return Vector2(local.x - x, local.z - z).length() < 0.19 and local.y + 0.9 > caixa.position.y and local.y - 0.9 < caixa.end.y


func _movimento_ativo(indice: Movimento, tecla: Key) -> float:
	return float(toques_caminhada.find_key(indice) != null
		or botoes_caminhada[indice].button_pressed
		or Input.is_physical_key_pressed(tecla))


func criar_camera() -> void:
	camera = Camera3D.new()
	camera.current = true
	camera.set_cull_mask_value(2, false)
	add_child(camera)
	avatar = CharacterBody3D.new()
	avatar.name = "Avatar"
	avatar.position = posicao_caminhada - Vector3.UP * 1.65
	avatar.rotation.y = rotacao_caminhada.x
	avatar.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	add_child(avatar)
	var colisao := CollisionShape3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.radius = 0.17
	capsula.height = 1.8
	colisao.shape = capsula
	colisao.position.y = 0.9
	avatar.add_child(colisao)
	_criar_corpo_avatar()
	get_viewport().size_changed.connect(_atualizar_camera)
	_atualizar_camera()


func _atualizar_camera() -> void:
	camera.position = posicao_caminhada
	camera.rotation = Vector3(rotacao_caminhada.y, rotacao_caminhada.x, 0)
	camera.fov = 77.0 / zoom_caminhada


func _input(event: InputEvent) -> void:
	if ajuda_navegacao.visible or assistente_luzes.visible:
		return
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
	if ajuda_navegacao.visible or assistente_luzes.visible:
		return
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
		if avatar.is_ancestor_of(malha) or not malha.is_visible_in_tree():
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
		if atingido.has_meta("porta_indice"):
			var porta: Dictionary = portas_moveis[atingido.get_meta("porta_indice")]
			porta["alvo"] = porta["aberto"] if absf(float(porta["alvo"])) < 0.001 else 0.0
			return
		if atingido.has_meta("movimento"):
			Mobiliario.alternar_frente(atingido)
			return
		atingido = atingido.get_parent_node_3d()


func _distancia_da_pinca() -> float:
	var pontos := toques.values()
	var primeiro: Vector2 = pontos[0]
	return primeiro.distance_to(pontos[1])


func _aplicar_zoom(fator: float) -> void:
	zoom_caminhada = clampf(zoom_caminhada * fator, 1.0, 2.2)
	_atualizar_camera()


func _rotacionar_camera(delta: Vector2) -> void:
	rotacao_caminhada.x = wrapf(rotacao_caminhada.x - delta.x * 0.006, -PI, PI)
	rotacao_caminhada.y = clampf(rotacao_caminhada.y - delta.y * 0.004, -1.45, 1.45)
	avatar.rotation.y = rotacao_caminhada.x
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
	mesh.set_meta("nome_original", nome)
	var caixa := BoxMesh.new()
	caixa.size = tamanho
	mesh.mesh = caixa
	mesh.position = posicao
	mesh.material_override = material if material != null else _material(cor)
	pai.add_child(mesh)
	return mesh


func _material(cor: Color) -> StandardMaterial3D:
	if materiais_simples.has(cor):
		return materiais_simples[cor]
	var material := StandardMaterial3D.new()
	material.albedo_color = cor
	material.roughness = 0.78
	if cor.a < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiais_simples[cor] = material
	return material


func _criar_corpo_avatar() -> void:
	# O corpo ocupa apenas a camada de espelhos; a câmera não o desenha.
	var roupa := _material(Color("596c7a"))
	var calca := _material(Color("343d49"))
	var pele := _material(Color("c99b7c"))
	var cabelo := _material(Color("39312c"))
	var olhos := _material(Color("40342d"))
	_adicionar_parte_avatar("Pescoço", Vector3(0, 1.51, 0), 0.065, 0.15, pele)
	_adicionar_parte_avatar("Cabelo", Vector3(0, 1.77, 0.015), 0.112, 0.12, cabelo)
	_adicionar_parte_avatar("Tronco", Vector3(0, 1.25, 0), 0.20, 0.61, roupa)
	_adicionar_parte_avatar("Cabeça", Vector3(0, 1.68, 0), 0.115, 0.25, pele)
	_adicionar_parte_avatar("Nariz", Vector3(0, 1.68, -0.098), 0.014, 0.036, pele)
	for lado in [-1.0, 1.0]:
		_adicionar_parte_avatar("Olho", Vector3(lado * 0.043, 1.707, -0.094), 0.008, 0.017, olhos)
		_adicionar_parte_avatar("Orelha", Vector3(lado * 0.105, 1.68, -0.008), 0.018, 0.049, pele)
		_adicionar_parte_avatar("Braço", Vector3(lado * 0.25, 1.22, 0), 0.075, 0.55, roupa)
		_adicionar_parte_avatar("Mão", Vector3(lado * 0.25, 0.91, 0), 0.055, 0.12, pele)
		_adicionar_parte_avatar("Perna", Vector3(lado * 0.105, 0.46, 0), 0.09, 0.88, calca)
		var pe := _adicionar_caixa(avatar, "Pé", Vector3(0.16, 0.09, 0.26),
			Vector3(lado * 0.105, 0.045, -0.035), Color.WHITE, calca)
		pe.layers = 2


func _adicionar_parte_avatar(nome: String, posicao: Vector3, raio: float, altura: float, material: Material) -> void:
	var parte := MeshInstance3D.new()
	parte.name = nome
	var forma := CapsuleMesh.new()
	forma.radius = raio
	forma.height = altura
	parte.mesh = forma
	if nome == "Tronco":
		parte.scale.z = 0.65
	elif nome == "Cabeça":
		parte.scale.z = 0.88
	elif nome == "Braço":
		parte.rotation.z = -signf(posicao.x) * 0.055
	parte.position = posicao
	parte.material_override = material
	parte.layers = 2
	avatar.add_child(parte)


func criar_colisoes() -> void:
	for no in find_children("*", "MeshInstance3D", true, false):
		var malha := no as MeshInstance3D
		if avatar.is_ancestor_of(malha) or not malha.mesh is BoxMesh:
			continue
		var nome := String(malha.get_meta("nome_original", malha.name))
		var tamanho: Vector3 = (malha.mesh as BoxMesh).size
		var pai := malha.get_parent()
		var movel := false
		var ancestral := pai
		while ancestral != null and ancestral != self:
			if ancestral is Mobiliario:
				movel = true
				break
			ancestral = ancestral.get_parent()
		var estrutural := pai == apartamento or nome in ["Folha de madeira", "Marco vertical", "Marco superior", "Parede sobre a porta", "Vidro de correr do box", "Vidro de correr do box da suíte", "Vidro da porta lateral", "Painel inferior da porta lateral", "Vidro de correr", "Base do piso", "Forro"]
		if not estrutural and not movel and pai != self and pai.get_parent() != self:
			continue
		if nome.begins_with("Rodapé") or nome.begins_with("Soleira") or nome.begins_with("Trilho inferior") or nome.begins_with("Puxador") or nome.begins_with("Interruptor") or nome.begins_with("Tomada") or nome.begins_with("Placa"):
			continue
		if tamanho.y < 0.07 and nome not in ["Base do piso", "Forro", "Teto do apartamento", "Piso do apartamento"]:
			continue
		if minf(tamanho.x, tamanho.z) < 0.004 and not nome.begins_with("Vidro"):
			continue
		var corpo := StaticBody3D.new()
		var forma := CollisionShape3D.new()
		var caixa := BoxShape3D.new()
		caixa.size = tamanho
		forma.shape = caixa
		malha.add_child(corpo)
		corpo.add_child(forma)
