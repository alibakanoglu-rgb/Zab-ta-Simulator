extends Node3D
# v347 D10b kalan: "çöp kamyonu için görünür araç". Gece 01.30-03.30 arası oyuncu bir çöp konteynerine 70 m yakınken
# gecede bir kez gerçek bir çöp kamyonu gelir:
#  * Konteynerin yanına sokağın bir ucundan ağır ağır yanaşır (turuncu tepe lambası döner, gece etrafı yalar), durur;
#    iki turuncu yelekli görevli arkadan iner, biri konteyneri kamyona iter, öteki taşan poşetleri toplar; hidrolik ve
#    konteyner tangırtısı (sfx/cop_kamyonu.wav, 3D). Sonra görevliler basamağa atlar, kamyon öbür uçtan çıkıp gider.
#  * Durduğu sürece şeridi kapatır (vehicles.gd ek_engel; arkadaki araçlar bekler). O konteynerin "taşan çöp" ihlali
#    (world/cop_denetimi.gd) varsa toplanır, o gün temiz sayılır.
#  * E (kamyonun yanında, dururken): görevlilere selam / "kolay gelsin" çayı ısmarla.
# sehir_ritmi3d'nin eski sesli bildirimi aynı gece bayrağını görür ve tekrar çalmaz.
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const FLIFE = preload("res://world/furniture_life.gd")
const AC = preload("res://world3d/arac_cesit.gd")
const KR = preload("res://world3d/karakter3d.gd")
const PS = preload("res://world3d/ic_sablon/personel3d.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const PX: float = 8.0
const R_ARA: float = 70.0
const YOL_M: float = 40.0
const DUR_S: float = 24.0

var w = null
var _root: Node3D = null
var _mm: MultiMesh = null
var _lamba: OmniLight3D = null
var _lamba_g: MeshInstance3D = null
var _ses: AudioStreamPlayer3D = null
var _isci: Array = []                        # {d, n, p, kip}
var _k: Dictionary = {}                      # {c, s, along, a, b, asama, t, x, ses2}
var _t: float = 0.0
var _an: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(world) -> void:
	w = world
	if not ENABLED:
		set_process(false)
		return
	_rng.seed = 7307


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


func _karo(p_m: Vector2) -> int:
	return Game.tile_type(p_m * PX)


func _yol(t: int) -> bool:
	return t == 1 or t == 5 or t == 2


func _process(delta: float) -> void:
	if w == null or w.main == null:
		return
	_an += delta
	if not _k.is_empty():
		_adim(delta)
		return
	_t -= delta
	if _t > 0.0:
		return
	_t = 5.0
	var h: float = Game.hour()
	if h < 1.5 or h >= 3.5 or _icerde() or bool(w.main.car.driving):
		return
	var fk: String = "ritim_cop_%d" % Game.day
	if Game.flags.has(fk) or _rng.randf() > 0.15:
		return
	if _baslat():
		Game.flags[fk] = true


# ---------- kurulum ----------
func _baslat() -> bool:
	var me: Vector2 = w.main.player.position / PX
	var aday: Array = []
	for c in FLIFE.containers:
		var cp: Vector2 = (c[0] as Vector2) / PX
		var d: float = cp.distance_to(me)
		if d < R_ARA and d > 12.0:
			aday.append([d, c])
	aday.sort_custom(func(a, b) -> bool: return float(a[0]) < float(b[0]))
	for e in aday:
		var c2: Array = e[1]
		var cp2: Vector2 = (c2[0] as Vector2) / PX
		var out: Vector2 = (c2[1] as Vector2).normalized()
		var al: Vector2 = (c2[2] as Vector2).normalized()
		if out.length() < 0.5 or al.length() < 0.5:
			continue
		var s: Vector2 = cp2 + out * 2.6
		if not _yol(_karo(s)):
			continue
		if _rng.randf() < 0.5:
			al = -al
		var ga: float = _uzan(s, -al)
		var gb: float = _uzan(s, al)
		if ga < 15.0 or gb < 15.0:
			continue
		_kur(c2, s, al, s - al * ga, s + al * gb)
		return true
	return false


# s'den yön boyunca yol karosunda en çok YOL_M kadar ilerle (3 m adım)
func _uzan(s: Vector2, yon: Vector2) -> float:
	var m: float = 0.0
	while m + 3.0 <= YOL_M:
		if not _yol(_karo(s + yon * (m + 3.0))):
			break
		m += 3.0
	return m


func _kur(c: Array, s: Vector2, al: Vector2, a: Vector2, b: Vector2) -> void:
	_root = Node3D.new()
	_root.name = "CopKamyonu"
	add_child(_root)
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	_mm.mesh = AC.cop()
	_mm.instance_count = 1
	_mm.set_instance_custom_data(0, Color(0.93, 0.93, 0.92, 1.0))
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.multimesh = _mm
	if w.get("veh_mat") != null and w.veh_mat != null:
		mmi.material_override = w.veh_mat
	mmi.visibility_range_end = 220.0
	_root.add_child(mmi)
	# tepe lambası: turuncu parıltı + gece etrafı yalayan ışık
	var gs: SurfaceTool = SurfaceTool.new()
	gs.begin(Mesh.PRIMITIVE_TRIANGLES)
	preload("res://world3d/vehicle_mesh.gd").box(gs, Vector3(0.0, 2.64, -3.2), Vector3(0.34, 0.18, 0.34), Color(1.0, 0.55, 0.05))
	_lamba_g = MeshInstance3D.new()
	_lamba_g.mesh = gs.commit()
	var um: StandardMaterial3D = StandardMaterial3D.new()
	um.vertex_color_use_as_albedo = true
	um.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_lamba_g.material_override = um
	_lamba_g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(_lamba_g)
	_lamba = OmniLight3D.new()
	_lamba.light_color = Color(1.0, 0.55, 0.1)
	_lamba.omni_range = 11.0
	_lamba.light_energy = 0.0
	_lamba.shadow_enabled = false
	_root.add_child(_lamba)
	_ses = AudioStreamPlayer3D.new()
	var snd = load("res://sfx/cop_kamyonu.wav")
	if snd != null:
		_ses.stream = snd
	_ses.unit_size = 8.0
	_ses.max_distance = 70.0
	_root.add_child(_ses)
	_k = {"c": c, "s": s, "along": al, "a": a, "b": b, "asama": "gel", "t": 0.0, "x": a, "ses2": false}
	_yerles(a)


func _yerles(p: Vector2) -> void:
	_k["x"] = p
	var al: Vector2 = _k["along"]
	var bs: Basis = Basis(Vector3.UP, atan2(-al.x, -al.y))
	var o: Vector3 = Vector3(p.x, TR3.at(p.x, p.y), p.y)
	_mm.set_instance_transform(0, Transform3D(bs, o))
	_lamba_g.transform = Transform3D(bs, o)
	_lamba.position = o + bs * Vector3(0.0, 3.0, -3.2)
	_ses.position = o + Vector3(0.0, 1.5, 0.0)


# ---------- her kare ----------
func _adim(delta: float) -> void:
	if _root == null or not is_instance_valid(_root):
		_k = {}
		return
	_k["t"] = float(_k["t"]) + delta
	var t: float = float(_k["t"])
	var s: Vector2 = _k["s"]
	var al: Vector2 = _k["along"]
	# tepe lambası döner (yanıp söner)
	var faz: float = fmod(_an * 1.6, 1.0)
	var yan: bool = faz < 0.5
	_lamba_g.visible = yan or faz > 0.85
	var nk: float = float(w.get("night_k")) if w.get("night_k") != null else 1.0
	_lamba.light_energy = (1.6 * nk) if yan else 0.15 * nk
	match String(_k["asama"]):
		"gel":
			var a: Vector2 = _k["a"]
			var top: float = a.distance_to(s)
			# yavaşlayarak yanaşır: 5 m/s → 0
			var x: Vector2 = _k["x"]
			var kalan: float = x.distance_to(s)
			var hiz: float = clampf(kalan * 0.45, 0.8, 5.0)
			if kalan <= hiz * delta or t > 30.0 or top < 0.1:
				_yerles(s)
				_k["asama"] = "dur"
				_k["t"] = 0.0
				_engel(s, al)
				if _ses.stream != null:
					_ses.volume_db = -2.0 + float(Sfx.fx_db)
					_ses.play()
				_isci_kur()
			else:
				_yerles(x + al * hiz * delta)
		"dur":
			_isci_adim(t, delta)
			if t > 11.0 and not bool(_k["ses2"]) and _ses.stream != null:
				_k["ses2"] = true
				_ses.play()
			if t > DUR_S:
				_isci_bitir()
				_engel(Vector2.ZERO, Vector2.ZERO)
				_yigin_topla()
				_k["asama"] = "git"
				_k["t"] = 0.0
		"git":
			var x2: Vector2 = _k["x"]
			var b: Vector2 = _k["b"]
			var hz: float = minf(1.0 + t * 1.6, 6.0)
			var nx: Vector2 = x2 + al * hz * delta
			if (nx - s).length() >= b.distance_to(s) or t > 25.0:
				_bitir()
				return
			_yerles(nx)


# Kamyon arkasından konteynere iki görevli: A iter (gidiş-dönüş), B poşet toplar.
func _isci_kur() -> void:
	var c: Array = _k["c"]
	var cp: Vector2 = (c[0] as Vector2) / PX
	var s: Vector2 = _k["s"]
	var al: Vector2 = _k["along"]
	var arka: Vector2 = s - al * 4.6                 # kabin yönü al; arka kapak tersinde
	for i in range(2):
		var n: Node3D = KR.yukle(PS.ad("copcu", "yaya_esnaf_2"))
		if n == null:
			continue
		_root.add_child(n)
		var d: Dictionary = KR.hazirla(n)
		if d.get("sk") == null:
			n.queue_free()
			continue
		var p: Vector2 = arka + al.orthogonal() * (0.6 if i == 0 else -0.6)
		_isci.append({"d": d, "n": n, "p": p, "kip": "dur", "ev": p, "hedef": cp + (cp - s).normalized() * -0.6 + al * (0.5 if i == 0 else -0.8)})
		_koy(_isci[_isci.size() - 1], p, cp - p)


func _koy(e: Dictionary, p: Vector2, yon: Vector2) -> void:
	e["p"] = p
	var n: Node3D = e["n"]
	var yaw: float = atan2(-yon.x, -yon.y) if yon.length() > 0.01 else n.rotation.y
	n.transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, TR3.at(p.x, p.y), p.y))


func _isci_adim(t: float, delta: float) -> void:
	for i in _isci.size():
		var e: Dictionary = _isci[i]
		if not is_instance_valid(e["n"]):
			continue
		var ev: Vector2 = e["ev"]
		var hd: Vector2 = e["hedef"]
		# 0-2 s iner, 2-7 konteynere yürür, 7-12 iter/toplar, 12-18 kamyona döner, sonra arkada bekler
		var hedef: Vector2 = ev
		var kip: String = "dur"
		if t > 2.0 and t < 12.0:
			hedef = hd
			kip = "yuru"
		elif t >= 12.0 and t < 19.0:
			hedef = ev
			kip = "it" if i == 0 else "tasi"
		var p: Vector2 = e["p"]
		var f: Vector2 = hedef - p
		var adim: float = 1.2 * delta
		if f.length() > adim:
			_koy(e, p + f.normalized() * adim, f)
		else:
			_koy(e, hedef, (_k["s"] as Vector2) - hedef if t >= 12.0 else f)
			if t > 2.0 and t < 12.0:
				kip = "it" if i == 0 else "tasi"
			elif t >= 19.0 or t < 2.0:
				kip = "dur"
		e["kip"] = kip
		KR.poz(e["d"], kip, _an, float(i) * 1.7)


func _isci_bitir() -> void:
	for e in _isci:
		if is_instance_valid(e["n"]):
			(e["n"] as Node).queue_free()
	_isci.clear()


func _yigin_topla() -> void:
	var cd = w.main.get("copd")
	if cd == null:
		return
	var c: Array = _k["c"]
	var key: Vector2i = cd._key(c[0])
	if not cd._piles.has(key):
		return
	var e: Dictionary = cd._piles[key]
	if String(e.get("k", "")) != "tasan":
		return                                   # moloz / eski eşya çöp kamyonunun işi değil
	if is_instance_valid(e["n"]):
		(e["n"] as Node3D).queue_free()
	cd._piles.erase(key)
	cd._done[key] = true
	if (c[0] as Vector2).distance_to(w.main.player.position) < 40.0 * PX:
		Game.toast.emit("Görevliler konteynerin dibine taşan poşetleri de tek tek kamyona attı. Biri sana döndü: \"Saat dokuzdan önce çıkaranı yazsanız ya abi.\"")


func _engel(s: Vector2, al: Vector2) -> void:
	if w.main.get("traffic") == null or not ("ek_engel" in w.main.traffic):
		return
	if al == Vector2.ZERO:
		w.main.traffic.ek_engel.erase("cop_kamyonu")
		return
	w.main.traffic.ek_engel["cop_kamyonu"] = [(s - al * 4.0) * PX, s * PX, (s + al * 4.0) * PX]


func _bitir() -> void:
	_isci_bitir()
	_engel(Vector2.ZERO, Vector2.ZERO)
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null
	_k = {}


# ---------- etkileşim ----------
func _yakin() -> bool:
	if _k.is_empty() or String(_k["asama"]) != "dur" or bool(w.main.car.driving):
		return false
	return (w.main.player.position / PX).distance_to(_k["x"]) < 6.5


func hud_prompt() -> Dictionary:
	if not _yakin():
		return {}
	return {"prompt": "Çöp kamyonu", "prompt_sub": "E: görevlilere \"kolay gelsin\" de", "prompt_key": "E"}


func key_e() -> bool:
	if not _yakin():
		return false
	var k: String = "cop_selam_%d" % Game.day
	if Game.flags.has(k):
		Game.toast.emit("Görevliler bu gece seni ikinci kez gördü: \"Zabıta abi, sen de mi gece vardiyasındasın? Kolay gelsin bize de!\"")
		return true
	Game.flags[k] = true
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit("\"Kolay gelsin!\" dedin. Konteyneri iten görevli doğruldu: \"Sağ ol abi. Gece üçte kolay gelsin diyen ilk kişisin; geçen hafta bir kedi miyavlamıştı.\" Sabah çayını ısmarlamaya söz verdin. (Vicdan +1)")
	return true
