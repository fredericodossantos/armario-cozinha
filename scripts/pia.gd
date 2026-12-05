extends Node3D

const PASSOS_CANTO := 8


func montar(tampo: AABB, cuba: AABB, raio: float,
		granito: StandardMaterial3D, metal: StandardMaterial3D, louca: StandardMaterial3D = null) -> void:
	var topo := tampo.end.y
	var borda := _contorno(tampo, topo, 0.004)
	var recorte := _contorno(cuba, topo, raio)
	var borda_inferior := _contorno(tampo, tampo.position.y, 0.004)
	var recorte_inferior := _contorno(cuba, tampo.position.y, raio)
	var pedra := SurfaceTool.new()
	pedra.begin(Mesh.PRIMITIVE_TRIANGLES)
	_faixa(pedra, borda, recorte, false)
	_faixa(pedra, borda_inferior, borda, true)
	_faixa(pedra, recorte, recorte_inferior, true)
	_faixa(pedra, recorte_inferior, borda_inferior, false)
	_finalizar(pedra, "Granito com recorte arredondado", granito)

	var superficie_cuba := SurfaceTool.new()
	superficie_cuba.begin(Mesh.PRIMITIVE_TRIANGLES)
	var labio := _contorno(cuba, topo - 0.006, raio)
	var curva := _contorno(cuba.grow(-0.010), topo - 0.023, raio - 0.010)
	var inicio_base := _contorno(cuba.grow(-0.027), cuba.position.y + 0.030, raio + 0.004)
	var base := _contorno(cuba.grow(-0.053), cuba.position.y, raio + 0.012)
	_faixa(superficie_cuba, labio, curva, true)
	_faixa(superficie_cuba, curva, inicio_base, true)
	_faixa(superficie_cuba, inicio_base, base, true)
	var centro := Vector3(cuba.get_center().x, cuba.position.y, cuba.get_center().z)
	for i in base.size():
		_triangulo(superficie_cuba, base[i], base[(i + 1) % base.size()], centro)
	var nome_cuba := "Cuba arredondada de inox" if louca == null else "Cuba de louça"
	_finalizar(superficie_cuba, nome_cuba, metal if louca == null else louca)

	var ralo := CylinderMesh.new()
	ralo.top_radius = 0.036
	ralo.bottom_radius = 0.036
	ralo.height = 0.005
	var escuro := StandardMaterial3D.new()
	escuro.albedo_color = Color("40494e")
	var centro_ralo := Vector3(centro.x, centro.y + 0.002, centro.z)
	_adicionar_malha("Ralo da cuba", ralo, escuro, centro_ralo)

	var x := cuba.position.x - 0.067
	var z := centro.z
	var base_torneira := CylinderMesh.new()
	base_torneira.top_radius = 0.026
	base_torneira.bottom_radius = 0.028
	base_torneira.height = 0.021
	_adicionar_malha("Base da torneira", base_torneira, metal, Vector3(x, topo + 0.01, z))

	var caminho := PackedVector3Array([Vector3(x, topo + 0.012, z)])
	for i in 13:
		var angulo := PI - PI * i / 12.0
		caminho.append(Vector3(x + 0.074 + 0.074 * cos(angulo), topo + 0.115 + 0.075 * sin(angulo), z))
	caminho.append(Vector3(x + 0.148, topo + 0.093, z))
	_tubo("Torneira curva", caminho, 0.011, metal)

	var sifao := CylinderMesh.new()
	sifao.top_radius = 0.024
	sifao.bottom_radius = 0.022
	sifao.height = 0.145
	_adicionar_malha("Copo do sifão", sifao, metal, centro - Vector3(0, 0.072, 0))
	_tubo("Ligação curva do sifão", PackedVector3Array([
		centro + Vector3(0, -0.100, 0),
		centro + Vector3(-0.045, -0.100, 0),
		centro + Vector3(-0.090, -0.072, 0),
		centro + Vector3(-0.135, -0.064, 0),
		Vector3(tampo.position.x, centro.y - 0.105, centro.z),
	]), 0.016, metal)


func _contorno(volume: AABB, y: float, raio: float) -> PackedVector3Array:
	var r := clampf(raio, 0.001, minf(volume.size.x, volume.size.z) * 0.49)
	var cantos := [
		Vector2(volume.end.x - r, volume.end.z - r),
		Vector2(volume.position.x + r, volume.end.z - r),
		Vector2(volume.position.x + r, volume.position.z + r),
		Vector2(volume.end.x - r, volume.position.z + r),
	]
	var pontos := PackedVector3Array()
	for canto in 4:
		for passo in (PASSOS_CANTO + 1):
			var angulo := PI * 0.5 * (canto + float(passo) / PASSOS_CANTO)
			pontos.append(Vector3(cantos[canto].x + r * cos(angulo), y, cantos[canto].y + r * sin(angulo)))
	return pontos


func _faixa(superficie: SurfaceTool, a: PackedVector3Array, b: PackedVector3Array, suave: bool) -> void:
	superficie.set_smooth_group(0 if suave else -1)
	for i in a.size():
		var j := (i + 1) % a.size()
		_triangulo(superficie, a[i], a[j], b[j])
		_triangulo(superficie, a[i], b[j], b[i])


func _triangulo(superficie: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	superficie.add_vertex(a)
	superficie.add_vertex(b)
	superficie.add_vertex(c)


func _tubo(nome_tubo: String, caminho: PackedVector3Array, raio: float, material: Material) -> void:
	var superficie := SurfaceTool.new()
	superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
	var anel_anterior := PackedVector3Array()
	for i in caminho.size():
		var tangente := (caminho[mini(i + 1, caminho.size() - 1)] - caminho[maxi(i - 1, 0)]).normalized()
		var eixo := Vector3(-tangente.y, tangente.x, 0)
		var anel := PackedVector3Array()
		for j in 12:
			var angulo := TAU * j / 12.0
			anel.append(caminho[i] + raio * (eixo * cos(angulo) + Vector3.BACK * sin(angulo)))
		if not anel_anterior.is_empty():
			_faixa(superficie, anel_anterior, anel, true)
		anel_anterior = anel
	_finalizar(superficie, nome_tubo, material)


func _finalizar(superficie: SurfaceTool, nome_malha: String, material: Material) -> void:
	superficie.generate_normals()
	_adicionar_malha(nome_malha, superficie.commit(), material)


func _adicionar_malha(nome_malha: String, malha: Mesh, material: Material,
		posicao := Vector3.ZERO) -> void:
	var instancia := MeshInstance3D.new()
	instancia.name = nome_malha
	instancia.mesh = malha
	instancia.material_override = material
	instancia.position = posicao
	add_child(instancia)
