extends RefCounted

const CARVALHO = preload("res://assets/madeira-carvalho.jpg")
const TECIDO = preload("res://assets/trama-tecido.jpg")

static var materiais: Dictionary = {}


static func criar(tipo: String, tom: Color) -> StandardMaterial3D:
	var chave := tipo + tom.to_html()
	if not materiais.has(chave):
		var material := StandardMaterial3D.new()
		var madeira := tipo == "madeira"
		material.albedo_color = tom
		material.albedo_texture = CARVALHO if madeira else TECIDO
		material.roughness = 0.68 if madeira else 0.95
		material.uv1_triplanar = true
		material.uv1_scale = Vector3(1.3, 0.60, 1.3) if madeira else Vector3.ONE * (18.0 if tipo == "linho" else 5.0)
		material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		materiais[chave] = material
	return materiais[chave]
