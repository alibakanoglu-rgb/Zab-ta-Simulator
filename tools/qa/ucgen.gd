extends Node
# Üçgen sayımı (v463): main'i açar, Galatasaray'da 12 sn bekler, sahnedeki üçgenleri sahibi betiğe göre toplar.
# Kullanım: godot --headless --path . res://tools/qa/ucgen.tscn
var m
var _t: int = 0
var _bekle: float = 0.0
var _tek: Array = []


func _ready() -> void:
	m = load("res://main.tscn").instantiate()
	add_child(m)


func _ucgen(mesh: Mesh) -> int:
	if mesh == null:
		return 0
	var t: int = 0
	if mesh is ArrayMesh:
		for i in mesh.get_surface_count():
			var il: int = (mesh as ArrayMesh).surface_get_array_index_len(i)
			t += (il if il > 0 else (mesh as ArrayMesh).surface_get_array_len(i)) / 3
		return t
	return mesh.get_faces().size() / 3


func _sahip(n: Node) -> String:
	var p: Node = n
	while p != null and p != m:
		if p.get_script() != null:
			return String(p.get_script().resource_path.get_file())
		p = p.get_parent()
	return "?"


func _process(d: float) -> void:
	_t += 1
	if _t > 30:
		if m.dialogue.active:
			m.dialogue.active = false
			m.dialogue.hide()
		Game.paused = false
	if _t == 30:
		m.title.close()
		var px: Vector2 = Vector2(31.35 / 100.0 * Game.world_size.x, 47.07 / 100.0 * Game.world_size.y)
		m.player.position = px
		return
	if _t < 30:
		return
	_bekle += d
	if _bekle < 12.0 and _t < 2000:
		return
	var top: Dictionary = {}
	var adet: Dictionary = {}
	var golge: Dictionary = {}
	var cam: Vector3 = m.w3d.cam.global_position
	var st: Array = [m]
	while not st.is_empty():
		var n: Node = st.pop_back()
		for c in n.get_children():
			st.append(c)
		if not (n is GeometryInstance3D) or not (n as Node3D).is_visible_in_tree():
			continue
		var gi: GeometryInstance3D = n
		var tri: int = 0
		if n is MeshInstance3D:
			tri = _ucgen((n as MeshInstance3D).mesh)
		elif n is MultiMeshInstance3D:
			var mm: MultiMesh = (n as MultiMeshInstance3D).multimesh
			if mm != null:
				var vc: int = mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
				tri = _ucgen(mm.mesh) * vc
		if tri == 0:
			continue
		if gi.visibility_range_end > 0.0 and gi.global_position.distance_to(cam) > gi.visibility_range_end + 200.0:
			continue
		var k: String = _sahip(n)
		_tek.append([tri, "%s/%s %s mat=%s" % [n.get_parent().name, n.name, str(Vector2i(int(gi.global_position.x), int(gi.global_position.z))), str(gi.material_override.get_class() if gi.material_override != null else "-")]])
		top[k] = int(top.get(k, 0)) + tri
		adet[k] = int(adet.get(k, 0)) + 1
		if gi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			golge[k] = int(golge.get(k, 0)) + tri
	var ks: Array = top.keys()
	ks.sort_custom(func(a, b): return top[a] > top[b])
	var toplam: int = 0
	var gtop: int = 0
	for k in ks:
		toplam += int(top[k])
		gtop += int(golge.get(k, 0))
	print("UCGEN toplam %d (gölge atan %d)" % [toplam, gtop])
	for i in mini(30, ks.size()):
		print("UCGEN %s %d düğüm %d üçgen, gölge %d" % [ks[i], int(adet[ks[i]]), int(top[ks[i]]), int(golge.get(ks[i], 0))])
	_tek.sort_custom(func(a, b): return int(a[0]) > int(b[0]))
	for i in mini(25, _tek.size()):
		print("UCGEN tek %d %s" % [int(_tek[i][0]), String(_tek[i][1])])
	get_tree().quit()
