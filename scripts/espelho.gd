extends MeshInstance3D

const CAMADA := 3
const ALTURA_REFLEXO := 256
const ALTURA_REFLEXO_DISTANTE := 160

var _vista: SubViewport
var _camera: Camera3D
var _tamanho: Vector2


func montar(tamanho: Vector2) -> void:
	_tamanho = tamanho
	var plano := QuadMesh.new()
	plano.size = tamanho
	mesh = plano
	layers = 1 << (CAMADA - 1)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# O SubViewport herda o World3D, incluindo as luzes e as folhas animadas.
	_vista = SubViewport.new()
	_vista.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_vista)

	_camera = Camera3D.new()
	_camera.set_cull_mask_value(CAMADA, false)
	_vista.add_child(_camera)

	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_texture = _vista.get_texture()
	material.texture_repeat = false
	material_override = material
	_ajustar_resolucao(ALTURA_REFLEXO)


func _ajustar_resolucao(altura: int) -> void:
	_vista.size = Vector2i(ceili(altura * _tamanho.aspect()), altura)
	# Inverta U e recorte a sobra causada pelo arredondamento da largura.
	var material := material_override as StandardMaterial3D
	var escala_u := _tamanho.aspect() / (float(_vista.size.x) / altura)
	material.uv1_scale.x = -escala_u
	material.uv1_offset.x = (1.0 + escala_u) * 0.5


func atualizar(camera_principal: Camera3D, frustum: Array[Plane]) -> void:
	var base := global_basis.orthonormalized()
	var centro := global_position
	var olho := camera_principal.get_camera_transform().origin
	var distancia := base.z.dot(olho - centro)
	if distancia <= 0.001 or not _no_campo_de_visao(frustum, base, centro):
		_vista.render_target_update_mode = SubViewport.UPDATE_DISABLED
		return

	# Use limiares distintos para evitar trocas seguidas de tamanho na transição.
	var limite := 3.0 if _vista.size.y == ALTURA_REFLEXO else 2.7
	var altura := ALTURA_REFLEXO_DISTANTE if olho.distance_squared_to(centro) > limite * limite else ALTURA_REFLEXO
	if _vista.size.y != altura:
		_ajustar_resolucao(altura)

	var olho_refletido := olho - 2.0 * distancia * base.z
	var base_refletida := Basis(-base.x, base.y, -base.z)
	_camera.global_transform = Transform3D(base_refletida, olho_refletido)
	var deslocamento := base_refletida.transposed() * (centro - olho_refletido)
	# O retângulo é a abertura da câmera. Usá-lo também como plano
	# próximo corta a parede e a geometria atrás do espelho.
	_camera.set_frustum(_tamanho.y, Vector2(deslocamento.x, deslocamento.y),
		distancia, distancia + camera_principal.far)
	_vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS


func _no_campo_de_visao(frustum: Array[Plane], base: Basis, centro: Vector3) -> bool:
	var x := base.x * _tamanho.x * 0.5
	var y := base.y * _tamanho.y * 0.5
	for plano in frustum:
		if plano.distance_to(centro) > absf(plano.normal.dot(x)) + absf(plano.normal.dot(y)):
			return false
	return true
