extends RefCounted

# Caixa com cantos arredondados: uma única malha leve, reutilizada por tamanho.
static var cache: Dictionary = {}

static func caixa(tamanho: Vector3, raio: float) -> ArrayMesh:
	var chave := "%s:%s" % [tamanho, raio]
	if cache.has(chave):
		return cache[chave]
	var meio := tamanho * 0.5
	var r := minf(raio, minf(meio.x, minf(meio.y, meio.z)))
	var interno := meio - Vector3.ONE * r
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Faces parametrizadas em uma grade, projetadas na caixa arredondada.
	for eixo in 3:
		for sinal in [-1.0, 1.0]:
			var u := (eixo + 1) % 3
			var v := (eixo + 2) % 3
			for i in 4:
				for j in 4:
					var indices := [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]
					var ordem := [0, 2, 1, 0, 3, 2] if sinal > 0 else [0, 1, 2, 0, 2, 3]
					for indice in ordem:
						var p := Vector3.ZERO
						p[eixo] = sinal * meio[eixo]
						p[u] = lerpf(-meio[u], meio[u], indices[indice][0] / 4.0)
						p[v] = lerpf(-meio[v], meio[v], indices[indice][1] / 4.0)
						var centro := p.clamp(-interno, interno)
						var normal := (p - centro).normalized()
						st.set_normal(normal)
						st.add_vertex(centro + normal * r)
	var mesh := st.commit()
	cache[chave] = mesh
	return mesh
