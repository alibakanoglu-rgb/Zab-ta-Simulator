extends Node
# Parça kurulum süresi (v463): Galatasaray çevresinde birkaç dolu parçayı yeniden kurar, bina payını ayrı ölçer.
# Kullanım: godot --headless --path . res://tools/qa/parca.tscn
var m
var _t: int = 0
var _dk: Vector2i = Vector2i.ZERO
var _dt0: int = 0


func _ready() -> void:
	m = load("res://main.tscn").instantiate()
	add_child(m)


func _process(_d: float) -> void:
	_t += 1
	if _t > 30:
		if m.dialogue.active:
			m.dialogue.active = false
			m.dialogue.hide()
		Game.paused = false
	if _t == 30:
		m.title.close()
		m.player.position = Vector2(31.35 / 100.0 * Game.world_size.x, 47.07 / 100.0 * Game.world_size.y)
	if _dt0 > 0:
		var cc = m.w3d.city
		if cc._chunks.has(_dk) or _t - _dt0 > 600:
			print("PARCA dilimli %s %d karede kuruldu (var=%s, kuruluyor=%s)" % [str(_dk), _t - _dt0, str(cc._chunks.has(_dk)), str(cc._kuruluyor)])
			get_tree().quit()
		return
	if _t != 200:
		return
	var c = m.w3d.city
	var cx: int = int(floor(c.focus_px.x / 48.0)) / c.CHUNK
	var cy: int = int(floor(c.focus_px.y / 48.0)) / c.CHUNK
	for i in 6:
		var k: Vector2i = Vector2i(cx - 1 + i % 3, cy - 1 + i / 3)
		if c._chunks.has(k):
			(c._chunks[k] as Node).free()
			c._chunks.erase(k)
		var turler: Dictionary = {}
		for ty in range(k.y * c.CHUNK, k.y * c.CHUNK + c.CHUNK):
			for tx in range(k.x * c.CHUNK, k.x * c.CHUNK + c.CHUNK):
				var tt: int = c.t_at(tx, ty)
				turler[tt] = int(turler.get(tt, 0)) + 1
		var a: int = Time.get_ticks_usec()
		c._build_chunk(k)
		var toplam: float = (Time.get_ticks_usec() - a) / 1000.0
		# bina payı: aynı karoları ayrı SurfaceTool'a yeniden çiz
		var st: SurfaceTool = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_uv2(Vector2.ZERO)
		var sd: SurfaceTool = SurfaceTool.new()
		sd.begin(Mesh.PRIMITIVE_TRIANGLES)
		sd.set_uv2(Vector2.ZERO)
		c._bld.ads_begin()
		var b: int = Time.get_ticks_usec()
		for ty in range(k.y * c.CHUNK, k.y * c.CHUNK + c.CHUNK):
			for tx in range(k.x * c.CHUNK, k.x * c.CHUNK + c.CHUNK):
				if c.t_at(tx, ty) == c.BUILD:
					c._bld.build_tile(st, sd, tx, ty)
		var bina: float = (Time.get_ticks_usec() - b) / 1000.0
		var b2: int = Time.get_ticks_usec()
		st.commit()
		var commit_ms: float = (Time.get_ticks_usec() - b2) / 1000.0
		print("PARCA %s toplam=%.1f ms bina=%.1f ms bina_commit=%.1f ms karolar=%s" % [str(k), toplam, bina, commit_ms, str(turler)])
	# dilimli kurulum denemesi: bir parçayı sil, karelere bölünmüş kur, kaç karede bittiğini yaz
	_dk = Vector2i(cx + 2, cy + 2)
	if c._chunks.has(_dk):
		(c._chunks[_dk] as Node).free()
		c._chunks.erase(_dk)
	c._kuruluyor = false
	Game.paused = false
	_dt0 = _t
	c._build_chunk(_dk, true, false)
