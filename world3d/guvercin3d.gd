extends Node3D
# v72 U3f: cami ve meydan önlerinde güvercin sürüleri (Eminönü Yeni Camii başta).
#  * Sürü yerleri: adında "Camii" geçen ya da birinci derece "Meydanı" mekânları; mekâna 5-15 karo uzaklıktaki
#    MEYDAN karolarına güvercinler dağılır (cami gövdesinin altına düşmesinler diye yakın halka boş).
#  * Yerde: küçük adımlarla dolaşır, gagalar (baş eğilip kalkar).
#  * Oyuncu 3 m'ye (araçla 9 m'ye) yaklaşınca sürü havalanır, meydanın üstünde birkaç tur atıp yerine konar.
#  * Her sürünün yanında yemci tezgâhı (şemsiye, yem tabakları, tabureli satıcı).
#  * Yalnız oyuncuya en yakın 3 sürü canlı (en fazla 3 × PER_SITE örnek, üç MultiMesh: yerde, kanat yukarı/aşağı).
#  * v74 U3h: yemcinin yanında E → bir tabak yem (10 ₺, en çok 3). Sürünün yanında E → yem at: sürü 15 sn
#    ayağının dibine toplanır, bu sırada ürkmez. main._interact / main HUD bu dosyanın key_e / hud_prompt'unu çağırır.
# KAPATMA: ENABLED = false → güvercin ve yemci çizilmez (E ve HUD da susar).

const ENABLED: bool = true
const TR = preload("res://world3d/terrain3d.gd")
const PLAZA: int = 2
const PER_SITE: int = 36
const ACTIVE_SITES: int = 3
const RANGE_M: float = 150.0
const SCARE_M: float = 3.0
const SCARE_CAR_M: float = 9.0

var _wd = null
var _region: String = ""
var _sites: Array = []                       # {c: Vector3, homes: Array[Vector3], birds: Array, stand: Node3D}
var _mm_ground: MultiMesh
var _mm_up: MultiMesh
var _mm_down: MultiMesh
var _stand_root: Node3D
var _mat: StandardMaterial3D
var _t: float = 0.0
var yem: int = 0                             # v74: eldeki yem tabağı
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(wd) -> void:
	_wd = wd
	if not ENABLED:
		set_process(false)
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.9
	_mm_ground = _make_mm(_bird_mesh(0))
	_mm_up = _make_mm(_bird_mesh(1))
	_mm_down = _make_mm(_bird_mesh(2))
	_stand_root = Node3D.new()
	_stand_root.name = "Yemciler"
	add_child(_stand_root)


func _make_mm(mesh: ArrayMesh) -> MultiMesh:
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = PER_SITE * ACTIVE_SITES
	for i in mm.instance_count:
		mm.set_instance_transform(i, _hidden())
	var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mm


func _hidden() -> Transform3D:
	return Transform3D(Basis().scaled(Vector3(0.001, 0.001, 0.001)), Vector3(0.0, -500.0, 0.0))


func _box(st: SurfaceTool, c: Vector3, s: Vector3, col: Color) -> void:
	var h: Vector3 = s * 0.5
	var faces: Array = [
		[Vector3(0, 0, -1), Vector3(-1, -1, -1), Vector3(1, -1, -1), Vector3(1, 1, -1), Vector3(-1, 1, -1)],
		[Vector3(0, 0, 1), Vector3(1, -1, 1), Vector3(-1, -1, 1), Vector3(-1, 1, 1), Vector3(1, 1, 1)],
		[Vector3(-1, 0, 0), Vector3(-1, -1, 1), Vector3(-1, -1, -1), Vector3(-1, 1, -1), Vector3(-1, 1, 1)],
		[Vector3(1, 0, 0), Vector3(1, -1, -1), Vector3(1, -1, 1), Vector3(1, 1, 1), Vector3(1, 1, -1)],
		[Vector3(0, 1, 0), Vector3(-1, 1, -1), Vector3(1, 1, -1), Vector3(1, 1, 1), Vector3(-1, 1, 1)],
		[Vector3(0, -1, 0), Vector3(-1, -1, 1), Vector3(1, -1, 1), Vector3(1, -1, -1), Vector3(-1, -1, -1)]]
	for f in faces:
		var n: Vector3 = f[0]
		var a: Vector3 = c + Vector3(f[1]) * h
		var b: Vector3 = c + Vector3(f[2]) * h
		var d: Vector3 = c + Vector3(f[3]) * h
		var e: Vector3 = c + Vector3(f[4]) * h
		for v in [a, d, b, a, e, d]:
			st.set_color(col)
			st.set_normal(n)
			st.add_vertex(v)


# Güvercin (ön -Z, metre). pose 0: yerde kanat kapalı, 1: kanat yukarı, 2: kanat aşağı.
func _bird_mesh(pose: int) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grey: Color = Color(0.52, 0.55, 0.62)
	var dark: Color = Color(0.32, 0.34, 0.4)
	_box(st, Vector3(0, 0.13, 0.0), Vector3(0.13, 0.13, 0.26), grey)                    # gövde
	_box(st, Vector3(0, 0.22, -0.12), Vector3(0.09, 0.09, 0.09), dark)                  # baş
	_box(st, Vector3(0, 0.19, -0.09), Vector3(0.1, 0.05, 0.05), Color(0.3, 0.45, 0.38))  # yanar döner boyun
	_box(st, Vector3(0, 0.215, -0.18), Vector3(0.025, 0.02, 0.04), Color(0.25, 0.22, 0.2))   # gaga
	_box(st, Vector3(0, 0.12, 0.18), Vector3(0.1, 0.03, 0.12), dark)                    # kuyruk
	if pose == 0:
		_box(st, Vector3(0, 0.035, -0.02), Vector3(0.08, 0.07, 0.03), Color(0.75, 0.35, 0.35))   # pembe ayaklar
		_box(st, Vector3(0, 0.16, 0.03), Vector3(0.15, 0.06, 0.2), Color(0.45, 0.48, 0.55))      # katlı kanat
	else:
		var wy: float = 0.26 if pose == 1 else 0.06
		for sx in [-1.0, 1.0]:
			_box(st, Vector3(0.2 * sx, (0.15 + wy) * 0.5 + 0.06, 0.0), Vector3(0.3, 0.025, 0.16), Color(0.48, 0.5, 0.58))
			_box(st, Vector3(0.38 * sx, wy + 0.04, 0.02), Vector3(0.12, 0.02, 0.12), dark)        # kanat ucu
	return st.commit()


# --- sürü yerleri ---
func _rebuild() -> void:
	_sites.clear()
	for c in _stand_root.get_children():
		c.queue_free()
	_rng.seed = 72
	for v in Game.venues:
		var n: String = String(v["n"])
		var ok: bool = n.contains("Camii") or (int(v["t"]) == 1 and n.contains("Meydanı"))
		if not ok:
			continue
		var pv: Vector2 = Game.venue_pos(v)
		var tc: Vector2i = Vector2i(int(pv.x / 48.0), int(pv.y / 48.0))
		var tiles: Array = []
		for dy in range(-15, 16):
			for dx in range(-15, 16):
				var dd: float = Vector2(float(dx), float(dy)).length()
				if dd < 5.0 or dd > 15.0:
					continue
				var tp: Vector2 = Vector2(float(tc.x + dx) + 0.5, float(tc.y + dy) + 0.5) * 48.0
				if Game.tile_type(tp) == PLAZA:
					tiles.append(tp)
		if tiles.size() < 6:
			continue
		# sürü merkezi: meydan karolarının ortalamasına en yakın karo; güvercinler ona 7 karo içindekilere
		var mean: Vector2 = Vector2.ZERO
		for q in tiles:
			mean += q as Vector2
		mean /= float(tiles.size())
		var core: Vector2 = tiles[0]
		for q2 in tiles:
			if (q2 as Vector2).distance_to(mean) < core.distance_to(mean):
				core = q2
		var near: Array = []
		for q3 in tiles:
			if (q3 as Vector2).distance_to(core) < 7.0 * 48.0:
				near.append(q3)
		var homes: Array = []
		for i in PER_SITE:
			var q4: Vector2 = near[_rng.randi() % near.size()]
			var hp: Vector2 = q4 + Vector2(_rng.randf_range(-20.0, 20.0), _rng.randf_range(-20.0, 20.0))
			var hm: Vector3 = Vector3(hp.x / 8.0, 0.0, hp.y / 8.0)
			hm.y = TR.at(hm.x, hm.z) + 0.02
			homes.append(hm)
		var cm: Vector3 = Vector3(core.x / 8.0, 0.0, core.y / 8.0)
		cm.y = TR.at(cm.x, cm.z)
		var birds: Array = []
		for hm2 in homes:
			birds.append({"pos": hm2, "tgt": hm2, "yaw": _rng.randf() * TAU, "st": 0, "t": _rng.randf() * 3.0,
				"ang": 0.0, "r": 5.0, "h": 7.0, "ph": _rng.randf() * 2.0, "peck": 0.0})
		var side: Vector2 = near[_rng.randi() % near.size()]
		var sp: Vector3 = Vector3(side.x / 8.0, 0.0, side.y / 8.0)
		sp.y = TR.at(sp.x, sp.z)
		_sites.append({"c": cm, "homes": homes, "birds": birds, "stand": _stand(sp, cm), "sp": sp, "feed": 0.0, "fp": cm})


# Yemci: şemsiyeli küçük tezgâh, yem tabakları, taburede satıcı.
func _stand(p: Vector3, look: Vector3) -> Node3D:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wood: Color = Color(0.5, 0.34, 0.2)
	_box(st, Vector3(0, 0.38, 0), Vector3(1.1, 0.76, 0.6), wood)
	_box(st, Vector3(0, 0.78, 0), Vector3(1.16, 0.04, 0.66), Color(0.85, 0.85, 0.82))
	for i in 4:
		_box(st, Vector3(-0.39 + float(i) * 0.26, 0.82, -0.1), Vector3(0.2, 0.04, 0.2), Color(0.95, 0.95, 0.93))   # tabak
		_box(st, Vector3(-0.39 + float(i) * 0.26, 0.85, -0.1), Vector3(0.15, 0.03, 0.15), Color(0.72, 0.6, 0.32))  # yem
	_box(st, Vector3(0.75, 1.1, 0.25), Vector3(0.05, 2.2, 0.05), Color(0.3, 0.3, 0.32))       # şemsiye direği
	_box(st, Vector3(0.75, 2.2, 0.25), Vector3(1.9, 0.08, 1.9), Color(0.78, 0.16, 0.14))       # şemsiye
	_box(st, Vector3(0.75, 2.27, 0.25), Vector3(1.3, 0.08, 1.3), Color(0.95, 0.95, 0.92))
	# taburede oturan satıcı (tezgâhın arkasında, yüzü tezgâha)
	_box(st, Vector3(0, 0.22, 0.75), Vector3(0.3, 0.44, 0.3), Color(0.2, 0.3, 0.6))           # tabure
	_box(st, Vector3(0, 0.72, 0.78), Vector3(0.42, 0.55, 0.26), Color(0.4, 0.3, 0.22))
	_box(st, Vector3(0, 0.5, 0.58), Vector3(0.38, 0.14, 0.42), Color(0.2, 0.2, 0.24))
	_box(st, Vector3(0, 1.12, 0.78), Vector3(0.22, 0.24, 0.22), Color(0.8, 0.6, 0.45))
	_box(st, Vector3(0, 1.27, 0.78), Vector3(0.26, 0.08, 0.26), Color(0.15, 0.15, 0.15))     # kasket
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.visibility_range_end = 160.0
	mi.position = p
	var d: Vector3 = look - p
	if Vector2(d.x, d.z).length() > 0.5:
		mi.rotation.y = atan2(-d.x, -d.z)                    # tezgâhın önü (-z) sürüye baksın
	_stand_root.add_child(mi)
	return mi


func _process(delta: float) -> void:
	if _wd == null or _wd.main == null:
		return
	var key: String = "%s|%d" % [Game.region, Game.venues.size()]
	if key != _region:
		_rebuild()
		_region = key
	_t += delta
	var me: Vector3 = _wd.p3(_wd.main.player.position, 0.0)
	var driving: bool = _wd.main.car != null and bool(_wd.main.car.driving)
	if driving:
		me = _wd.p3(_wd.main.car.position, 0.0)
	# en yakın ACTIVE_SITES sürü
	var order: Array = []
	for i in _sites.size():
		var dist: float = Vector2(me.x - (_sites[i]["c"] as Vector3).x, me.z - (_sites[i]["c"] as Vector3).z).length()
		if dist < RANGE_M:
			order.append([dist, i])
	order.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	var ng: int = 0
	var nu: int = 0
	var nd: int = 0
	for k in mini(order.size(), ACTIVE_SITES):
		var site: Dictionary = _sites[int(order[k][1])]
		_step_site(site, me, driving, delta)
		for b in site["birds"]:
			var bd: Dictionary = b
			var pos: Vector3 = bd["pos"]
			var yaw: float = float(bd["yaw"])
			var bas: Basis = Basis(Vector3.UP, yaw)
			if int(bd["st"]) == 0:
				bas = bas * Basis(Vector3.RIGHT, -0.55 * float(bd["peck"]))
				_mm_ground.set_instance_transform(ng, Transform3D(bas, pos))
				ng += 1
			elif fmod(_t * 11.0 + float(bd["ph"]), 2.0) < 1.0:
				_mm_up.set_instance_transform(nu, Transform3D(bas, pos))
				nu += 1
			else:
				_mm_down.set_instance_transform(nd, Transform3D(bas, pos))
				nd += 1
	for i2 in range(ng, _mm_ground.instance_count):
		_mm_ground.set_instance_transform(i2, _hidden())
	for i3 in range(nu, _mm_up.instance_count):
		_mm_up.set_instance_transform(i3, _hidden())
	for i4 in range(nd, _mm_down.instance_count):
		_mm_down.set_instance_transform(i4, _hidden())


func _face(bd: Dictionary, dir: Vector3) -> void:
	if Vector2(dir.x, dir.z).length() > 0.001:
		bd["yaw"] = atan2(-dir.x, -dir.z)


func _step_site(site: Dictionary, me: Vector3, driving: bool, delta: float) -> void:
	var c: Vector3 = site["c"]
	var scare: bool = false
	var reach: float = SCARE_CAR_M if driving else SCARE_M
	var feed: float = float(site["feed"])
	if feed > 0.0:
		site["feed"] = feed - delta
	var fp: Vector3 = site["fp"]
	for b in ([] if feed > 0.0 else site["birds"]):
		var bd0: Dictionary = b
		if int(bd0["st"]) == 0 and Vector2(me.x - (bd0["pos"] as Vector3).x, me.z - (bd0["pos"] as Vector3).z).length() < reach:
			scare = true
			break
	var homes: Array = site["homes"]
	var birds: Array = site["birds"]
	for i in birds.size():
		var bd: Dictionary = birds[i]
		var pos: Vector3 = bd["pos"]
		var home: Vector3 = homes[i]
		var st: int = int(bd["st"])
		if scare and st != 1:
			bd["st"] = 1
			st = 1
			bd["t"] = _rng.randf_range(6.0, 11.0)
			bd["ang"] = atan2(pos.z - c.z, pos.x - c.x)
			bd["r"] = _rng.randf_range(4.0, 10.0)
			bd["h"] = _rng.randf_range(5.0, 12.0)
		if st == 0:
			# yerde: hedefe yürü, varınca gagala, sonra evin 0.9 m yakınında yeni hedef
			var tgt: Vector3 = bd["tgt"]
			var to: Vector3 = tgt - pos
			bd["t"] = float(bd["t"]) - delta
			if feed > 0.0 and Vector2(tgt.x - fp.x, tgt.z - fp.z).length() > 2.2:
				var fo: Vector2 = Vector2(_rng.randf_range(-1.6, 1.6), _rng.randf_range(-1.6, 1.6))
				tgt = Vector3(fp.x + fo.x, TR.at(fp.x + fo.x, fp.z + fo.y) + 0.02, fp.z + fo.y)
				bd["tgt"] = tgt
				to = tgt - pos
			if Vector2(to.x, to.z).length() > 0.03:
				pos = pos.move_toward(tgt, (1.3 if feed > 0.0 else 0.35) * delta)
				_face(bd, to)
				bd["peck"] = 0.0
			else:
				bd["peck"] = maxf(0.0, sin(_t * 9.0 + float(bd["ph"]) * 3.0))
				if float(bd["t"]) <= 0.0:
					bd["t"] = _rng.randf_range(1.5, 4.5)
					var off: Vector2 = Vector2(_rng.randf_range(-0.9, 0.9), _rng.randf_range(-0.9, 0.9))
					bd["tgt"] = Vector3(home.x + off.x, home.y, home.z + off.y)
		elif st == 1:
			# havada: meydanın üstünde tur, süre bitince ve oyuncu uzaklaşınca kon
			var r: float = float(bd["r"])
			bd["ang"] = float(bd["ang"]) + 7.0 / r * delta
			var a: float = float(bd["ang"])
			var tgt2: Vector3 = Vector3(c.x + cos(a) * r, c.y + float(bd["h"]), c.z + sin(a) * r)
			var mv: Vector3 = tgt2 - pos
			pos = pos.move_toward(tgt2, 9.0 * delta)
			_face(bd, mv)
			bd["t"] = float(bd["t"]) - delta
			if float(bd["t"]) <= 0.0:
				if Vector2(me.x - home.x, me.z - home.z).length() > reach + 4.0:
					bd["st"] = 2
				else:
					bd["t"] = 3.0
		else:
			var mv2: Vector3 = home - pos
			pos = pos.move_toward(home, 6.0 * delta)
			_face(bd, mv2)
			if pos.distance_to(home) < 0.05:
				pos = home
				bd["st"] = 0
				bd["tgt"] = home
				bd["t"] = _rng.randf_range(0.5, 3.0)
		bd["pos"] = pos


# --- v74: yem al / yem at (main çağırır) ---
func _me() -> Vector3:
	return _wd.p3(_wd.main.player.position, 0.0)


func _near_stand(me: Vector3) -> Dictionary:
	for s in _sites:
		var sp: Vector3 = (s as Dictionary)["sp"]
		if Vector2(me.x - sp.x, me.z - sp.z).length() < 2.8:
			return s
	return {}


func _near_flock(me: Vector3) -> Dictionary:
	for s in _sites:
		var c: Vector3 = (s as Dictionary)["c"]
		if Vector2(me.x - c.x, me.z - c.z).length() < 16.0:
			return s
	return {}


func key_e() -> bool:
	if not ENABLED or _wd == null or _wd.main == null or bool(_wd.main.car.driving):
		return false
	var me: Vector3 = _me()
	if not _near_stand(me).is_empty():
		if yem >= 3:
			Game.toast.emit("Yemci: \"Abi üç tabak yeter, güvercinler de diyette.\"")
		elif Game.money < 10:
			Game.toast.emit("Yemci: \"On lira abi.\" Cebinde on lira yok. Güvercinler de sana acıyarak baktı.")
		else:
			Game.eat(10, 0)
			yem += 1
			Game.toast.emit("Bir tabak yem aldın (elindeki: %d). Güvercinler tabağı senden önce fark etti." % yem)
		return true
	if yem > 0:
		var fl: Dictionary = _near_flock(me)
		if not fl.is_empty():
			yem -= 1
			fl["feed"] = 15.0
			fl["fp"] = Vector3(me.x, TR.at(me.x, me.z), me.z)
			Game.stat("guvercin_yem")
			var l: Array = ["Yemi serptin. Otuz güvercin aynı anda ayağının dibine indi; bir tanesi ayakkabına kondu.",
				"Yem attın, sürü etrafını sardı. Turistler fotoğraf çekiyor, sen de bir an ünlü oldun.",
				"Avucundan yem serptin. En şişman güvercin herkesi itip öne geçti; zabıta olarak not aldın."]
			Game.toast.emit(String(l[randi() % l.size()]))
			return true
	return false


func hud_prompt() -> Dictionary:
	if not ENABLED or _wd == null or _wd.main == null or bool(_wd.main.car.driving):
		return {}
	var me: Vector3 = _me()
	if not _near_stand(me).is_empty():
		return {"prompt": "Güvercin yemcisi", "prompt_sub": "E: bir tabak yem al (10 ₺) · elindeki: %d" % yem, "prompt_key": "E"}
	if yem > 0 and not _near_flock(me).is_empty():
		return {"prompt": "Güvercinler", "prompt_sub": "E: yem at (elindeki tabak: %d)" % yem, "prompt_key": "E"}
	return {}
